# 多 Product 构建改造说明

> 更新日期：2026-03-26
> 分支：feature/gitex_sdk

---

## 一、背景与问题

项目当前有 90+ 个 git 分支，每个分支对应一个应用变体（Gitex、DurianBB、Keeta、VisitDubai 等）。每次新增应用需要：

1. 基于某个分支创建新分支
2. 替换 `entry/src/main/resources/rawfile/templateJs.json`
3. 替换签名证书
4. 修改 `build-profile.json5` 中的 bundleName、版本号、签名配置
5. 修改 AppScope 资源（app_name、app_icon）

**痛点**：维护成本高，公共代码更新需要逐分支合并，容易遗漏。

---

## 二、改造方案

利用 HarmonyOS 原生的 **多 Product + 资源目录覆盖（Resource Overlay）** 机制，将所有应用变体统一到一个分支管理。

**核心原理**：

1. 根 `build-profile.json5` 中定义多个 product，每个 product 有独立的 bundleName、版本、签名和 AppScope 资源目录
2. `entry/build-profile.json5` 中为每个 product 定义独立的 target，指定不同的资源覆盖目录
3. 构建时资源覆盖机制自动将变体的 `templateJs.json` 替换默认资源
4. 代码中 `FileUtil.getRawFileContentStrSync("templateJs.json")` **无需任何改动**

**重要约束**（改造中发现）：

- HarmonyOS 构建系统要求 products 中**必须存在**一个 `name` 为 `"default"` 的 product
- `applyToProducts` 字段**只能**写在根 `build-profile.json5` 的 modules 部分，**不能**写在模块级 `entry/build-profile.json5` 中
- 签名目录中的 `material/` 子目录（含密钥材料文件）必须和 `.p12` 文件在同一目录下，否则签名失败

---

## 三、目录结构变更

### 3.1 新增 `variants/` 目录

每个应用变体拥有独立子目录，包含该应用的所有差异化文件：

```
variants/
  gitex/                                     # 变体名称
    variant.json5                            # 变体元信息（bundleName、版本、签名等）
    sign/                                    # 签名证书（完整目录）
      newSdkModel.p12                        # 密钥库
      newSdkModel.csr                        # 证书请求
      material/                              # ⚠️ 密钥材料（必须包含）
        ac/caf920a270e84afcb49ffaa3bacd7e84
        ce/f9f88fd2da7843db944a99910da4dee9
        fd/0/2bbce8fa464c4f82aa463180cd704ad0
        fd/1/cf52a2a10df84b03bd50734639748ca3
        fd/2/fd58d46d99324780949492507203c7df
      debug/                                 # Debug 签名
        newSdkModelDebugDebug.p7b
        newSdkModeDebug.cer
    entry_resources/                         # 覆盖 entry 模块资源
      rawfile/
        templateJs.json                      # 该应用的 Web 配置
    appscope_resources/                      # 覆盖 AppScope 资源
      base/
        element/
          string.json                        # app_name 等字符串
        media/
          app_icon.png                       # 应用图标
          startIcon.png                      # 启动图标
```

### 3.2 新增 `tools/` 目录

```
tools/
  generate_build_profile.ts                  # 自动生成构建配置的脚本
```

---

## 四、文件变更清单

| 文件路径 | 操作 | 说明 |
|---------|------|------|
| `variants/gitex/variant.json5` | 新增 | Gitex 变体元信息 |
| `variants/gitex/sign/` | 新增 | 从 `keeta_abroad_sign/` 迁移，含 material 目录 |
| `variants/gitex/entry_resources/rawfile/templateJs.json` | 新增 | 从 `entry/src/main/resources/rawfile/` 迁移 |
| `variants/gitex/appscope_resources/` | 新增 | 从 `AppScope/templateResources/` 迁移 |
| `tools/generate_build_profile.ts` | 新增 | 自动化配置生成脚本 |
| `build-profile.json5` | 修改 | 重构为多 Product 架构 |
| `entry/build-profile.json5` | 修改 | 新增 `target_gitex` 资源覆盖 |
| `features/TemplateApp/src/main/ets/pages/TemplatePage.ets` | 修改 | 修复 2 处硬编码 |
| `entry/src/main/resources/rawfile/templateJs.json` | 删除 | 已迁移至 variants |

---

## 五、代码变更详情

### 5.1 build-profile.json5（根目录）

**改造前**：

```json5
{
  "app": {
    "signingConfigs": [
      { "name": "default", "material": { "storeFile": "./keeta_abroad_sign/newSdkModel.p12", ... } },
      { "name": "durianbbRelease", "material": { "storeFile": "./keeta_abroad_sign/durianbb.p12", ... } }
    ],
    "products": [
      { "name": "default", "bundleName": "com.atomicservice.6917576733400044433", ... },
      { "name": "durianbb_abroad_test_release", "bundleName": "com.atomicservice.6917582502792795374", ... }
    ]
  },
  "modules": [
    { "name": "entry", "targets": [{ "name": "default", "applyToProducts": ["default", "durianbb_abroad_test_release"] }] },
    ...
  ]
}
```

**改造后**：

```json5
{
  "app": {
    "signingConfigs": [
      {
        "name": "gitexDebug",
        "type": "HarmonyOS",
        "material": {
          "storeFile": "./variants/gitex/sign/newSdkModel.p12",  // 路径指向 variants
          ...
        }
      }
    ],
    "products": [
      {
        "name": "default",           // ⚠️ 必须为 "default"
        "signingConfig": "gitexDebug",
        "resource": { "directories": ["./variants/gitex/appscope_resources"] },
        "bundleName": "com.atomicservice.6917576733400044433",
        ...
      }
    ]
  },
  "modules": [
    {
      "name": "entry",
      "targets": [{ "name": "target_gitex", "applyToProducts": ["default"] }]
      //                                                         ↑ 对应 product name
    },
    {
      "name": "dz_common",
      "targets": [{ "name": "default", "applyToProducts": ["default"] }]
    },
    {
      "name": "TemplateApp",
      "targets": [{ "name": "default", "applyToProducts": ["default"] }]
    }
  ]
}
```

**关键变更**：
- 签名路径从 `keeta_abroad_sign/` 改为 `variants/gitex/sign/`
- AppScope 资源目录从 `AppScope/templateResources` 改为 `variants/gitex/appscope_resources`
- entry 模块使用独立 target `target_gitex`（用于绑定资源覆盖）

### 5.2 entry/build-profile.json5

**改造前**：

```json5
{
  "targets": [
    { "name": "default" },
    { "name": "ohosTest" }
  ]
}
```

**改造后**：

```json5
{
  "targets": [
    {
      "name": "target_gitex",
      "resource": {
        "directories": [
          "./src/main/resources",              // 基础资源
          "../variants/gitex/entry_resources"   // 变体覆盖（templateJs.json）
        ]
      }
    },
    { "name": "ohosTest" }
  ]
}
```

> **注意**：模块级 build-profile.json5 中 **不能** 使用 `applyToProducts`，target 与 product 的绑定关系在根 `build-profile.json5` 的 modules 部分定义。

### 5.3 TemplatePage.ets

修复 2 处硬编码值，使其从 `templateJs.json` 动态读取：

```typescript
// -------- 修改前 --------
.setFrom("durianbb")                                          // 第 37 行
this.helper?.getController()?.loadUrl("https://durianbbworld.com/zh")  // 第 46 行

// -------- 修改后 --------
.setFrom(this.info.title?.toLowerCase() ?? "app")             // 第 37 行
this.helper?.getController()?.loadUrl(this.info.url)           // 第 46 行
```

`this.info` 来自 `templateJs.json` 的解析结果，每个变体有各自的 `title` 和 `url`，无需再为不同应用修改代码。

---

## 六、variant.json5 字段说明

每个变体目录下的 `variant.json5` 定义该应用的构建元信息，供自动化脚本读取：

```json5
{
  "name": "gitex",                             // 变体名称，用于目录和 target 命名
  "bundleName": "com.atomicservice.xxx",       // 应用包名
  "bundleType": "atomicService",               // 包类型
  "versionCode": 1000100,                      // 版本号（整数）
  "versionName": "1.0.1",                      // 版本名（字符串）
  "compatibleSdkVersion": "5.0.2(14)",         // 最低兼容 SDK 版本
  "signingConfig": {
    "storeFile": "./variants/gitex/sign/xxx.p12",         // 密钥库文件路径
    "storePassword": "...",                                // 密钥库密码（加密后的十六进制）
    "keyAlias": "DURIANBB",                                // 密钥别名
    "keyPassword": "...",                                  // 密钥密码（加密后的十六进制）
    "signAlg": "SHA256withECDSA",                          // 签名算法
    "debugProfile": "./variants/gitex/sign/debug/xxx.p7b", // Debug 描述文件
    "debugCert": "./variants/gitex/sign/debug/xxx.cer",    // Debug 证书
    "releaseProfile": "...",                               // Release 描述文件（可选）
    "releaseCert": "..."                                   // Release 证书（可选）
  }
}
```

---

## 七、自动化脚本

### 7.1 功能说明

`tools/generate_build_profile.ts` 扫描 `variants/*/variant.json5`，自动生成：
- 根 `build-profile.json5`（所有 product、签名配置、模块映射）
- `entry/build-profile.json5`（所有 target 和资源覆盖目录）

**自动处理**：
- 第一个变体的 product 名自动设为 `"default"`（HarmonyOS 强制要求）
- 后续变体使用自身 `name` 作为 product 名称

### 7.2 运行方式

```bash
npx ts-node tools/generate_build_profile.ts
```

### 7.3 输出示例

```
=== 多 Product 构建配置生成器 ===

项目根目录: D:\Project\XNHZ\AtomicService_ZenHotel
扫描目录: D:\Project\XNHZ\AtomicService_ZenHotel\variants

  发现变体: gitex (com.atomicservice.6917576733400044433)

共发现 1 个变体，开始生成配置...

  -> 已生成: build-profile.json5
  -> 已生成: entry/build-profile.json5

=== 完成！共生成 1 个 product 配置 ===

构建命令示例:
  注意: 第一个变体 (gitex) 的 product 名称为 "default"
  hvigorw assembleHap -p product=default -p buildMode=release  # gitex
```

---

## 八、构建方式

### DevEco Studio

项目 Sync 后，在 Product 下拉列表中选择对应的 product 即可构建。

### 命令行

```bash
# 构建 gitex（第一个变体 = default）
hvigorw assembleHap -p product=default -p buildMode=release

# 未来新增的其他变体使用自身名称
hvigorw assembleHap -p product=durianbb -p buildMode=release
```

---

## 九、构建流程对比

| 环节 | 改造前（多分支） | 改造后（多 Product） |
|------|----------------|---------------------|
| 新增应用 | 创建分支 → 改模板 → 改签名 → 改配置 | 添加 variants 目录 → 运行脚本 |
| 公共代码更新 | 逐分支 merge/rebase | 改一次，所有应用生效 |
| 签名管理 | 散落在不同分支 | 统一在 `variants/<app>/sign/` |
| 模板管理 | 同一文件不同分支不同内容 | 各自独立目录，互不干扰 |
| 构建方式 | 切换分支 → 构建 | 切换 Product → 构建 |
| CI/CD | 需要 checkout 不同分支 | 一条命令指定 `-p product=xxx` |

---

## 十、注意事项与踩坑记录

### 10.1 Product 命名

HarmonyOS 构建系统**强制要求**必须存在一个名为 `"default"` 的 product，否则报错：

> Unable to find the default product. Add one to the build-profile.json5 file.

生成脚本已自动将第一个变体设为 `"default"`。

### 10.2 applyToProducts 位置

`applyToProducts` **只能**出现在根 `build-profile.json5` → `modules` → `targets` 中。
写在模块级 `entry/build-profile.json5` 会报 Schema 校验错误：

> ERROR: 00303038 Configuration Error - Schema validate failed

### 10.3 签名 material 目录

`.p12` 密钥库文件依赖同目录下的 `material/` 子目录（含密钥材料碎片文件）。
迁移签名文件时**必须完整复制** `material/` 目录，否则签名阶段报错：

> ENOENT: no such file or directory, stat '...variants/gitex/sign/material'

### 10.4 rawfile overlay

如果资源覆盖机制对 rawfile 不生效，备选方案是在 `entry/hvigorfile.ts` 中添加构建前钩子，根据 productName 复制对应的 templateJs.json。

### 10.5 旧分支迁移

其他应用分支可逐步迁移：提取各分支的 templateJs.json、签名文件（含 material）和 AppScope 资源到对应的 `variants/<app>/` 目录。

### 10.6 旧目录清理

`AppScope/templateResources/`、`AppScope/keeta/`、`keeta_abroad_sign/`、`durianbb_sign/`、`sign/` 等旧目录在所有应用迁移完成后可统一清理。

---

## 附录：新增应用操作指南

以新增 `visitdubai` 应用为例：

### 步骤 1：创建变体目录

```bash
mkdir -p variants/visitdubai/{sign/debug,entry_resources/rawfile,appscope_resources/base/{element,media}}
```

### 步骤 2：准备差异化文件

| 文件 | 来源 | 说明 |
|------|------|------|
| `entry_resources/rawfile/templateJs.json` | 业务方 | Web 应用配置 |
| `appscope_resources/base/element/string.json` | 手动创建 | app_name 等字符串 |
| `appscope_resources/base/media/app_icon.png` | 设计 | 应用图标 |
| `appscope_resources/base/media/startIcon.png` | 设计 | 启动图标 |
| `sign/*.p12` + `sign/material/` | 证书管理 | 密钥库 + 密钥材料 |
| `sign/debug/*.p7b, *.cer` | 证书管理 | Debug 签名 |
| `sign/release/*.p7b, *.cer`（可选） | 证书管理 | Release 签名 |

**string.json 模板**：

```json
{
  "string": [
    { "name": "app_name", "value": "Visit Dubai" },
    { "name": "widget_desc", "value": "Visit Dubai" },
    { "name": "widget_display_name", "value": "Visit Dubai" },
    { "name": "CAMERA", "value": "获取相机权限，用于应用内服务使用" },
    { "name": "MICROPHONE", "value": "获取麦克风权限，用于应用内服务使用" }
  ]
}
```

### 步骤 3：创建 variant.json5

复制 `variants/gitex/variant.json5`，修改以下字段：

```json5
{
  "name": "visitdubai",                              // 变体名称
  "bundleName": "com.atomicservice.xxxxxxxxxxxx",    // 新的包名
  "versionCode": 1000000,                            // 版本号
  "versionName": "1.0.0",                            // 版本名
  "signingConfig": {
    "storeFile": "./variants/visitdubai/sign/xxx.p12",  // 新的密钥库路径
    // ... 其他签名字段
  }
}
```

### 步骤 4：生成构建配置

```bash
npx ts-node tools/generate_build_profile.ts
```

### 步骤 5：Sync & 构建

```bash
# DevEco Studio: Sync 项目后在 Product 下拉选择 visitdubai
# 命令行:
hvigorw assembleHap -p product=visitdubai -p buildMode=release
```
