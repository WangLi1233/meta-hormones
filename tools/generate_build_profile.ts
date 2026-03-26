/**
 * 自动生成 build-profile.json5 和 entry/build-profile.json5
 *
 * 使用方式：
 *   npx ts-node tools/generate_build_profile.ts
 *   或
 *   node tools/generate_build_profile.js  (编译后)
 *
 * 扫描 variants/*/variant.json5，为每个变体生成对应的 product 和 target 配置。
 */

import * as fs from 'fs';
import * as path from 'path';

// ============ 类型定义 ============

interface SigningConfig {
  storeFile: string;
  storePassword: string;
  keyAlias: string;
  keyPassword: string;
  signAlg: string;
  debugProfile: string;
  debugCert: string;
  releaseProfile?: string;
  releaseCert?: string;
}

interface VariantConfig {
  name: string;
  bundleName: string;
  bundleType: string;
  versionCode: number;
  versionName: string;
  compatibleSdkVersion: string;
  signingConfig: SigningConfig;
  entrance?: string; // 默认 "page://TemplatePage"
}

// ============ 工具函数 ============

function readJson5(filePath: string): any {
  const content = fs.readFileSync(filePath, 'utf-8');
  // 简单的 JSON5 解析：去除注释和尾逗号
  const cleaned = content
    .replace(/\/\/.*$/gm, '')           // 去除单行注释
    .replace(/\/\*[\s\S]*?\*\//g, '')   // 去除多行注释
    .replace(/,\s*([}\]])/g, '$1');     // 去除尾逗号
  return JSON.parse(cleaned);
}

function writeJson5(filePath: string, content: string): void {
  fs.writeFileSync(filePath, content, 'utf-8');
  console.log(`  -> 已生成: ${filePath}`);
}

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

    // 验证必要字段
    if (!config.name || !config.bundleName || !config.signingConfig) {
      console.warn(`  跳过: ${dir}/ (variant.json5 缺少必要字段: name, bundleName, signingConfig)`);
      continue;
    }

    // 验证资源目录存在
    const entryResDir = path.join(variantsDir, dir, 'entry_resources', 'rawfile', 'templateJs.json');
    if (!fs.existsSync(entryResDir)) {
      console.warn(`  警告: ${dir}/ 缺少 entry_resources/rawfile/templateJs.json`);
    }

    variants.push(config);
    console.log(`  发现变体: ${config.name} (${config.bundleName})`);
  }

  return variants;
}

// ============ 辅助：获取 product 名称 ============
// 第一个变体作为 "default" product（HarmonyOS 要求必须有 default）
// 其余变体使用自身 name 作为 product 名称

function getProductName(variant: VariantConfig, index: number): string {
  return index === 0 ? 'default' : variant.name;
}

// ============ 生成根 build-profile.json5 ============

function generateRootBuildProfile(variants: VariantConfig[]): string {
  const allProductNames = variants.map((v, i) => getProductName(v, i));

  // 生成签名配置
  const signingConfigs = variants.flatMap((v, i) => {
    const configs: string[] = [];
    const sign = v.signingConfig;
    const productName = getProductName(v, i);

    // Debug 签名
    configs.push(`      {
        "name": "${productName}Debug",
        "type": "HarmonyOS",
        "material": {
          "storeFile": "${sign.storeFile}",
          "storePassword": "${sign.storePassword}",
          "keyAlias": "${sign.keyAlias}",
          "keyPassword": "${sign.keyPassword}",
          "signAlg": "${sign.signAlg}",
          "profile": "${sign.debugProfile}",
          "certpath": "${sign.debugCert}"
        }
      }`);

    // Release 签名（如果有）
    if (sign.releaseProfile && sign.releaseCert) {
      configs.push(`      {
        "name": "${productName}Release",
        "type": "HarmonyOS",
        "material": {
          "storeFile": "${sign.storeFile}",
          "storePassword": "${sign.storePassword}",
          "keyAlias": "${sign.keyAlias}",
          "keyPassword": "${sign.keyPassword}",
          "signAlg": "${sign.signAlg}",
          "profile": "${sign.releaseProfile}",
          "certpath": "${sign.releaseCert}"
        }
      }`);
    }

    return configs;
  });

  // 生成 products
  const products = variants.map((v, i) => {
    const entrance = v.entrance ?? "page://TemplatePage";
    const productName = getProductName(v, i);
    return `      {
        "name": "${productName}",
        "signingConfig": "${productName}Debug",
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

  // 生成 entry module targets（每个 product 一个 target）
  const entryTargets = variants.map((v, i) => {
    const productName = getProductName(v, i);
    return `        {
          "name": "target_${v.name}",
          "applyToProducts": [
            "${productName}"
          ]
        }`;
  });

  // dz_common 和 TemplateApp 共用 default target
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
  console.log(`扫描目录: ${variantsDir}\n`);

  // 扫描所有变体
  const variants = scanVariants(variantsDir);

  if (variants.length === 0) {
    console.error('\n错误: 未找到任何有效的变体配置');
    process.exit(1);
  }

  console.log(`\n共发现 ${variants.length} 个变体，开始生成配置...\n`);

  // 生成根 build-profile.json5
  const rootProfile = generateRootBuildProfile(variants);
  writeJson5(path.join(projectRoot, 'build-profile.json5'), rootProfile);

  // 生成 entry/build-profile.json5
  const entryProfile = generateEntryBuildProfile(variants);
  writeJson5(path.join(projectRoot, 'entry', 'build-profile.json5'), entryProfile);

  console.log(`\n=== 完成！共生成 ${variants.length} 个 product 配置 ===`);
  console.log('\n构建命令示例:');
  console.log(`  注意: 第一个变体 (${variants[0].name}) 的 product 名称为 "default"`);
  variants.forEach((v, i) => {
    const productName = getProductName(v, i);
    console.log(`  hvigorw assembleHap -p product=${productName} -p buildMode=release  # ${v.name}`);
  });
}

main();
