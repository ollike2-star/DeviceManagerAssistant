# 设备管理助手（iOS）

SwiftUI 原生 iOS app，iOS 16+，中文界面。未签名 IPA 交付，配合 LiveContainer 导入签名运行（也可其他侧载方式）。

## 功能

- **主菜单**：Mask共缺管理、设备宕机管理；右上角设置。
- **Mask共缺管理**
  - 列表显示所有共缺信息（历史记录，最新在前），带图片缩略图。
  - 新增 / 编辑 / 删除（左滑或详情页删除），必填校验：共缺线别、制程、Mask ID。
  - 字段：共缺线别、制程、Mask ID、共缺位置、首枚基板ID、GPIS检出信息、共缺图片、备注。
  - 共缺图片：拍照或相册选取，存 app 沙盒 `Documents/Images/`，列表缩略图、详情大图、点击全屏。
  - 搜索（线别/制程/Mask ID/基板ID 等）+ 按线别、制程筛选。
  - 数据本地持久化：沙盒 `Documents/records.json`，带 schema 版本号；覆盖安装更新 app 后记录与图片保留。
- **设备宕机管理**：暂时不开发，菜单入口保留，点进去是「功能开发中」占位页（`App/Views/DowntimePlaceholderView.swift`，后续在此扩展）。
- **软件更新**：启动时静默检查 + 设置页手动检查。从远程 `version.json` 读取最新版本号、更新说明、下载链接，有新版弹窗并跳转下载；下载新 IPA 覆盖安装即可，数据不丢。检查地址在代码常量 `UpdateChecker.defaultVersionJSONURL`，也可在 app 设置页修改。

## 工程结构

```
DeviceManagerAssistant/
├── project.yml                  # XcodeGen 工程定义（版本号 MARKETING_VERSION 在此统一管理）
├── version.json                 # 远程更新信息示例，发布时放到服务器/GitHub 并改 downloadURL
├── .github/workflows/build.yml  # GitHub Actions：构建未签名 IPA
└── App/
    ├── DeviceManagerAssistantApp.swift
    ├── Models/MaskDefectRecord.swift
    ├── Services/
    │   ├── RecordStore.swift    # 记录持久化（JSON + schema 版本）
    │   ├── ImageStore.swift     # 图片沙盒存储
    │   └── UpdateChecker.swift  # 更新检查
    ├── Views/
    │   ├── ContentView.swift            # 主菜单
    │   ├── MaskDefectListView.swift     # 共缺列表/搜索/筛选
    │   ├── MaskDefectDetailView.swift   # 详情/大图/删除
    │   ├── MaskDefectEditView.swift     # 新增/编辑
    │   ├── ImagePicker.swift            # 拍照/相册
    │   ├── DowntimePlaceholderView.swift# 设备宕机占位
    │   └── SettingsView.swift           # 设置/关于/检查更新
    └── Assets.xcassets/                 # AppIcon
```

## 如何出 IPA（GitHub Actions，无需 Mac）

1. 把本工程推到一个 GitHub 仓库（公开或私有均可；私有仓库 Actions 有免费额度）。
2. 推送到 `main` 分支、打 `v*` tag，或在仓库 Actions 页手动运行 **Build unsigned IPA** 工作流。
3. 工作流在 macOS runner 上：安装 XcodeGen → 生成 `.xcodeproj` → `xcodebuild` 无签名构建 → 打包 `Payload/` 成 `DeviceManagerAssistant.ipa` 并上传为 artifact。
4. 在该次运行页面下载 artifact `DeviceManagerAssistant-ipa`，解压得到 IPA。打 tag 时 IPA 还会附到 GitHub Release 上。

本地有 Mac 时也可：`brew install xcodegen && xcodegen generate` 后用 Xcode 打开工程运行。

## 如何导入 LiveContainer

1. 把 IPA 传到 iPhone（隔空投送 / 文件 App / 网盘均可）。
2. 打开 LiveContainer → 右上角 `+`（或「导入」）→ 选择该 IPA，等待签名安装完成。
3. 在 LiveContainer 里点「设备管理助手」运行；也可转成 Shared App 放到桌面。
4. 首次拍照/选图会弹相机、相册权限，允许即可。

注意：Bundle ID 目前是 `com.taylor.devicemanagerassistant`（`project.yml` 里可改）。**更新覆盖安装时 Bundle ID 必须与旧版一致**，否则会被当成另一个 app，数据不互通。

## 如何发布新版本（软件更新）

1. 改 `project.yml` 里的 `MARKETING_VERSION`（如 `1.0.0` → `1.1.0`），`CURRENT_PROJECT_VERSION` 递增。
2. 提交并打 tag：`git tag v1.1.0 && git push --tags`，等 Actions 出 IPA（Release 附件）。
3. 把新 IPA 放到可下载地址（GitHub Release 附件链接即可），更新服务器上的 `version.json`：

```json
{
  "latestVersion": "1.1.0",
  "releaseNotes": "本次更新说明…",
  "downloadURL": "https://github.com/<你的账号>/<仓库>/releases/download/v1.1.0/DeviceManagerAssistant.ipa"
}
```

4. `version.json` 本身也要放在一个可公开访问的固定地址（如 GitHub 仓库 raw 链接、自己的服务器）。把该地址填到 `App/Services/UpdateChecker.swift` 的 `defaultVersionJSONURL`（发首版前改好），或在 app 设置页里手动填。
5. 用户打开 app 会自动检查并弹窗提示；点「下载更新」下载新 IPA，在 LiveContainer 里覆盖导入即可，历史记录与图片保留。

## 说明

- 本工程在 Linux 环境编写，本地无 Xcode，未能实际编译 IPA；已做静态校验（YAML/JSON 合法性、文件完整性、Swift 代码人工复核）。首次 Actions 构建如有报错，把日志发回即可修复。
- 数据只存本机，不联网（更新检查除外）。换手机/删 app 会丢数据，后续可加导出/备份功能。
