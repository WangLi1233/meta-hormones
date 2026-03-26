/**
 * 自动生成 build-profile.json5 和 entry/build-profile.json5
 *
 * 使用方式：
 *   npx ts-node tools/generate_build_profile.ts
 *   或
 *   node tools/generate_build_profile.js  (编译后)
 *
 * 扫描 variants/*/variant.json5，为每个变体生成对应的 product 和 target 配置。
 *
 * 签名策略：
 *   - Debug: 所有变体共用一套测试证书（配置在 shared_debug_sign/ 目录）
 *   - Release: 每个变体可配置独立的 release 证书（在 variant.json5 的 releaseSigningConfig 中）
 */

import * as fs from 'fs';
import * as path from 'path';

// ============ 类型定义 ============

interface ReleaseSigningConfig {
  storeFile: string;
  storePassword: string;
  keyAlias: string;
  keyPassword: string;
  signAlg: string;
  profile: string;
  certpath: string;
}

interface VariantConfig {
  name: string;
  bundleName: string;
  bundleType: string;
  versionCode: number;
  versionName: string;
  compatibleSdkVersion: string;
  releaseSigningConfig?: ReleaseSigningConfig;
  entrance?: string;
}

interface SharedDebugSign {
  storeFile: string;
  storePassword: string;
  keyAlias: string;
  keyPassword: string;
  signAlg: string;
  profile: string;
  certpath: string;
}

// ============ 工具函数 ============

function readJson5(filePath: string): any {
  const content = fs.readFileSync(filePath, 'utf-8');
  const cleaned = content
    .replace(/\/\/.*$/gm, '')
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/,\s*([}\]])/g, '$1');
  return JSON.parse(cleaned);
}

function writeJson5(filePath: string, content: string): void {
  fs.writeFileSync(filePath, content, 'utf-8');
  console.log(`  -> 已生成: ${filePath}`);
}

// ============ 共享 Debug 签名配置 ============

const SHARED_DEBUG_SIGN: SharedDebugSign = {
  storeFile: "./keeta_abroad_sign/newSdkModel.p12",
  storePassword: "0000001BE0649CEF4CBCD2D7EBD2913079C220CCB59F37670A23AF32B49322EB139A8CB785C3782305DAFB",
  keyAlias: "DURIANBB",
  keyPassword: "0000001B8F2D39266F326BD205B90652D1C13F0DA8D67DB8963F883C3656467959AE43742E9721C829E15E",
  signAlg: "SHA256withECDSA",
  profile: "./keeta_abroad_sign/debug/newSdkModelDebugDebug.p7b",
  certpath: "./keeta_abroad_sign/debug/newSdkModeDebug.cer"
};

// ============ 扫描 variants ============

function scanVariants(variantsDir: string): VariantConfig[] {
  const variants: VariantConfig[] = [];

  if (!fs.existsSync(variantsDir)) {
    console.error(`错误: variants 目录不存在: ${variantsDir}`);
    process.exit(1);
  }

  const dirs = fs.readdirSync(variantsDir, { withFileTypes: true })
    .filter(d => d.isDirectory())
    .map(d => d.name)
    .sort();

  for (const dir of dirs) {
    const variantFile = path.join(variantsDir, dir, 'variant.json5');
    if (!fs.existsSync(variantFile)) {
      console.warn(`  跳过: ${dir}/ (缺少 variant.json5)`);
      continue;
    }

    const config = readJson5(variantFile) as VariantConfig;

    if (!config.name || !config.bundleName) {
      console.warn(`  跳过: ${dir}/ (variant.json5 缺少必要字段: name, bundleName)`);
      continue;
    }

    const entryResFile = path.join(variantsDir, dir, 'entry_resources', 'rawfile', 'templateJs.json');
    if (!fs.existsSync(entryResFile)) {
      console.warn(`  警告: ${dir}/ 缺少 entry_resources/rawfile/templateJs.json`);
    }

    const hasRelease = !!(config.releaseSigningConfig?.storeFile);
    variants.push(config);
    console.log(`  发现变体: ${config.name} (${config.bundleName})${hasRelease ? ' [含 release 签名]' : ''}`);
  }

  return variants;
}

// ============ 辅助函数 ============

// 第一个变体作为 "default" product（HarmonyOS 强制要求）
function getProductName(index: number, variant: VariantConfig): string {
  return index === 0 ? 'default' : variant.name;
}

// ============ 生成根 build-profile.json5 ============

function generateRootBuildProfile(variants: VariantConfig[]): string {
  const allProductNames = variants.map((v, i) => getProductName(i, v));
  const sign = SHARED_DEBUG_SIGN;

  // 签名配置：1 个共享 debug + 每个有 release 配置的变体各 1 个
  const signingConfigs: string[] = [];

  // 共享 debug 签名
  signingConfigs.push(`      {
        "name": "default",
        "type": "HarmonyOS",
        "material": {
          "storeFile": "${sign.storeFile}",
          "storePassword": "${sign.storePassword}",
          "keyAlias": "${sign.keyAlias}",
          "keyPassword": "${sign.keyPassword}",
          "signAlg": "${sign.signAlg}",
          "profile": "${sign.profile}",
          "certpath": "${sign.certpath}"
        }
      }`);

  // 各变体的 release 签名（如果有）
  variants.forEach((v, i) => {
    const rs = v.releaseSigningConfig;
    if (rs?.storeFile) {
      const productName = getProductName(i, v);
      signingConfigs.push(`      {
        "name": "${productName}Release",
        "type": "HarmonyOS",
        "material": {
          "storeFile": "${rs.storeFile}",
          "storePassword": "${rs.storePassword}",
          "keyAlias": "${rs.keyAlias}",
          "keyPassword": "${rs.keyPassword}",
          "signAlg": "${rs.signAlg}",
          "profile": "${rs.profile}",
          "certpath": "${rs.certpath}"
        }
      }`);
    }
  });

  // 生成 products（全部使用共享 debug 签名）
  const products = variants.map((v, i) => {
    const entrance = v.entrance ?? "page://TemplatePage";
    const productName = getProductName(i, v);
    return `      {
        "name": "${productName}",
        "signingConfig": "default",
        "compatibleSdkVersion": "${v.compatibleSdkVersion}",
        "runtimeOS": "HarmonyOS",
        "buildOption": {
          "strictMode": {
            "caseSensitiveCheck": true,
            "useNormalizedOHMUrl": true
          },
          "arkOptions": {
            "buildProfileFields": {
              "entrance": "${entrance}"
            }
          }
        },
        "resource": {
          "directories": [
            "./variants/${v.name}/appscope_resources"
          ]
        },
        "bundleName": "${v.bundleName}",
        "bundleType": "${v.bundleType}",
        "versionCode": ${v.versionCode},
        "versionName": "${v.versionName}"
      }`;
  });

  // entry module targets
  const entryTargets = variants.map((v, i) => {
    const productName = getProductName(i, v);
    return `        {
          "name": "target_${v.name}",
          "applyToProducts": [
            "${productName}"
          ]
        }`;
  });

  const allProductsJson = allProductNames.map(n => `            "${n}"`).join(',\n');

  return `{
  "app": {
    "signingConfigs": [
${signingConfigs.join(',\n')}
    ],
    "products": [
${products.join(',\n')}
    ],
    "buildModeSet": [
      {
        "name": "debug",
      },
      {
        "name": "release"
      }
    ]
  },
  "modules": [
    {
      "name": "entry",
      "srcPath": "./entry",
      "targets": [
${entryTargets.join(',\n')}
      ]
    },
    {
      "name": "dz_common",
      "srcPath": "./dz_common",
      "targets": [
        {
          "name": "default",
          "applyToProducts": [
${allProductsJson}
          ]
        }
      ]
    },
    {
      "name": "TemplateApp",
      "srcPath": "./features/TemplateApp",
      "targets": [
        {
          "name": "default",
          "applyToProducts": [
${allProductsJson}
          ]
        }
      ]
    }
  ]
}
`;
}

// ============ 生成 entry/build-profile.json5 ============

function generateEntryBuildProfile(variants: VariantConfig[]): string {
  const targets = variants.map((v) => {
    return `    {
      "name": "target_${v.name}",
      "resource": {
        "directories": [
          "./src/main/resources",
          "../variants/${v.name}/entry_resources"
        ]
      }
    }`;
  });

  return `{
  "apiType": "stageMode",
  "buildOption": {
  },
  "buildOptionSet": [
    {
      "name": "release",
      "arkOptions": {
        "obfuscation": {
          "ruleOptions": {
            "enable": false,
            "files": [
              "./obfuscation-rules.txt"
            ]
          }
        }
      }
    },
  ],
  "targets": [
${targets.join(',\n')},
    {
      "name": "ohosTest",
    }
  ]
}
`;
}

// ============ 主流程 ============

function main(): void {
  const projectRoot = path.resolve(__dirname, '..');
  const variantsDir = path.join(projectRoot, 'variants');

  console.log('=== 多 Product 构建配置生成器 ===\n');
  console.log(`项目根目录: ${projectRoot}`);
  console.log(`扫描目录: ${variantsDir}`);
  console.log(`共享 Debug 签名: ${SHARED_DEBUG_SIGN.storeFile}\n`);

  const variants = scanVariants(variantsDir);

  if (variants.length === 0) {
    console.error('\n错误: 未找到任何有效的变体配置');
    process.exit(1);
  }

  console.log(`\n共发现 ${variants.length} 个变体，开始生成配置...\n`);

  const rootProfile = generateRootBuildProfile(variants);
  writeJson5(path.join(projectRoot, 'build-profile.json5'), rootProfile);

  const entryProfile = generateEntryBuildProfile(variants);
  writeJson5(path.join(projectRoot, 'entry', 'build-profile.json5'), entryProfile);

  console.log(`\n=== 完成！共生成 ${variants.length} 个 product 配置 ===`);
  console.log('\n签名策略:');
  console.log(`  Debug (所有变体): ${SHARED_DEBUG_SIGN.storeFile}`);
  variants.forEach((v, i) => {
    if (v.releaseSigningConfig?.storeFile) {
      console.log(`  Release (${v.name}): ${v.releaseSigningConfig.storeFile}`);
    }
  });

  console.log('\n构建命令示例:');
  console.log(`  注意: 第一个变体 (${variants[0].name}) 的 product 名称为 "default"\n`);
  variants.forEach((v, i) => {
    const productName = getProductName(i, v);
    console.log(`  # ${v.name} (debug)`);
    console.log(`  hvigorw assembleHap -p product=${productName} -p buildMode=debug`);
    if (v.releaseSigningConfig?.storeFile) {
      console.log(`  # ${v.name} (release) - 需先在 DevEco 中切换签名为 ${productName}Release`);
      console.log(`  hvigorw assembleHap -p product=${productName} -p buildMode=release`);
    }
    console.log('');
  });
}

main();
