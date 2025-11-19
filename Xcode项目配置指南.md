# Xcode 项目配置指南

本指南帮助你在 macOS 上为 WorkingCopyApp 项目创建和配置一个可运行的 Xcode 工程。由于仓库中目前只包含 SwiftUI/Combine 源码，你需要在 Xcode 中手动创建 Target 并将文件加入工程。

## 1. 环境准备

1. macOS 13 或更新版本。
2. Xcode 15 及以上版本（包含 Swift 5.9 工具链）。
3. 一个有效的 Apple Developer 账户（如需在真机上调试）。
4. Git 命令行工具（Xcode Command Line Tools 自带）。

## 2. 创建 Xcode 工程

1. 打开 Xcode, 选择 **File ▸ New ▸ Project...**。
2. 在 iOS 分类下选择 **App** 模板, 点击 **Next**。
3. 填写项目信息：
   - **Product Name**：WorkingCopyApp
   - **Team**：选择你的 Apple ID（或使用 `None` 仅限模拟器）。
   - **Organization Identifier**：例如 `com.example`。
   - **Interface**：SwiftUI
   - **Language**：Swift
4. 选择保存路径为当前仓库根目录 (`/workspace/Freecode`) 并勾选 “Create Git repository on my Mac” 为 **未选中**，避免覆盖现有 git 历史。

## 3. 导入现有源文件

1. 在 Xcode 的项目导航栏右键 `WorkingCopyApp` 组，选择 **Add Files to "WorkingCopyApp"...**。
2. 选中仓库中的 `WorkingCopyApp/` 文件夹，保持 **Copy items if needed** 未勾选，**Add to targets** 选择 `WorkingCopyApp`。
3. 确认 `Models/`, `Services/`, `ViewModels/`, `Views/`, `WorkingCopyApp.swift` 均已加入工程。

## 4. 配置依赖与能力

- **沙盒权限**：默认的 App Sandbox 足以访问应用沙盒内的 `Documents` 目录，可满足示例的仓库克隆逻辑。
- **网络访问**：如果需要访问 GitHub API，可在 `Info.plist` 中添加 `NSAppTransportSecurity` → `NSAllowsArbitraryLoads = YES`（仅限调试）或配置更精细的 HTTPS 例外。
- **本地 git**：示例的 `GitService` 使用 Foundation 的 `Process` 运行系统 git，确保 `Run Script` 或 `Bundle Resources` 中不移除 `usr/bin/git`。

## 5. 构建与运行

1. 在 `Signing & Capabilities` 中为 Debug/Release 选择有效的 Team。如果只在模拟器运行，可选择 `None`。
2. 选择任意 iOS 17 模拟器（例如 iPhone 15），点击 **Run** (`⌘R`) 进行编译。
3. 如需在真机调试，连接设备后在 Xcode 设备列表选择对应设备并满足开发者信任流程。

## 6. 可选：设置 Scheme 环境变量

为演示 GitHub 认证，可在 Scheme 的 **Arguments Passed On Launch** 中加入：

```
GITHUB_TOKEN=ghp_yourtoken
```

随后在 `GitHubService` 中读取 `ProcessInfo.processInfo.environment["GITHUB_TOKEN"]` 用于默认授权（仅供调试，正式环境请使用安全的凭证管理方案）。

完成以上步骤后，即可在 Xcode 中运行和调试 WorkingCopyApp 的 SwiftUI 原型。
