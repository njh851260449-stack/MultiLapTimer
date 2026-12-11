# 多秒表圈速计时器 iOS 版 v2.1.0

这是 Android **多秒表圈速计时器 v2.1.0** 的 iOS / SwiftUI 对应实现，功能、配色和交互按 Android 版对齐。

> **重要：当前构建环境是 Windows，无法编译或签名 iOS `.ipa`。** 本目录提供完整 SwiftUI 源码、XcodeGen 工程描述、图标和构建说明；需要在 macOS + Xcode 15 上生成 `.xcodeproj` 并运行 / 归档。

## 已实现功能

- 多秒表 + 圈速计时，最多 **10 个**独立秒表。
- **1/1000 秒**显示：`HH:MM:SS.mmm`，使用持续单调时钟。
- 应用在前台时保持屏幕常亮（`UIApplication.shared.isIdleTimerDisabled`）。
- 开始 / 暂停 / 继续 / 复位；每表独立。
- 单圈记录、累计、最佳圈、最慢圈；圈速表、分享圈速。
- 每个秒表独立字体颜色：12 个预设色 + 任意 `#RRGGBB`。
- 显示设置：应用标题、时间字体（七段数码 / 等宽 / 圆润）、字体大小 80%–130%、按钮大小 80%–130%，带实时预览和恢复默认。
- 每个秒表上移 / 下移排序，编号自动重排。
- **简体中文 / 繁體中文 / English** 三语言，应用内即时切换并持久化；首次启动跟随系统。
- 全部开始 / 全部单圈 / 全部停止 / 全部复位 / 分享全部圈速。
- 深色 UI、自绘七段数码管、原生 SwiftUI，无第三方依赖。
- 数据通过 `UserDefaults` + JSON 保存；进程重建、语言切换、字体/颜色/顺序调整后保留。
- 运行中每 10 秒写入检查点；设备重启后按检查点暂停，避免错误累计。

## 环境要求

- macOS 13 或更新版本
- Xcode 15 或更新版本（iOS 16.0 deployment target）
- XcodeGen（用于从 `project.yml` 生成工程）

安装 XcodeGen：

```bash
brew install xcodegen
```

## 生成并运行

```bash
cd ios
chmod +x generate.sh
./generate.sh
open MultiLapTimer.xcodeproj
```

在 Xcode 中：

1. 选择 `MultiLapTimer` target → **Signing & Capabilities**。
2. 选择自己的 Apple Developer Team，必要时把 Bundle Identifier 从 `com.multilap.stopwatch.ios` 改成自己的唯一 ID。
3. 选择 iPhone 模拟器或真机，点击 Run。
4. 真机首次运行需在 iPhone「设置 → 通用 → VPN 与设备管理」中信任开发者证书。

也可以不安装 XcodeGen：新建一个 iOS App（SwiftUI，iOS 16），把 `MultiLapTimer/Sources` 下的 `.swift`、`Assets.xcassets` 和 `Resources` 拖入工程，并将 `Info.plist` 的显示名称设为 `Multi Lap Stopwatch`。

## 打包 IPA

Xcode 中：

1. 选择 **Any iOS Device (arm64)**。
2. **Product → Archive**。
3. 在 Organizer 中选择 **Distribute App → Development / Ad Hoc / App Store**，按向导导出 `.ipa`。

命令行（配置好 Team 和签名后）：

```bash
xcodebuild -project MultiLapTimer.xcodeproj \
  -scheme MultiLapTimer \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  archive -archivePath build/MultiLapTimer.xcarchive
```

然后使用 Xcode Organizer 或 `xcodebuild -exportArchive` 导出。iOS 的 IPA 必须用 Apple 开发者证书签名，不能像 Android APK 一样在 Windows 上直接生成可安装包。

## 没有 macOS 时怎么生成可安装 IPA

先明确一个前提：**IPA 必须由 Apple 证书签名才能安装到非越狱 iPhone**。没有 macOS 也能做到，但需要借助云端 macOS 或云构建服务，最后用 Windows 工具完成签名/安装。

### 路线 A：GitHub Actions 生成未签名 IPA + Sideloadly 免费签名（个人测试，零 Mac）

这是最简单、成本最低的路线。

1. 注册 GitHub，新建一个仓库。
2. 把本目录（`ios/` 里面的内容，包含 `.github/`）作为仓库根目录上传。
3. 打开仓库的 **Actions** → **Build unsigned iOS IPA** → **Run workflow**。
4. 等待 macOS runner 完成，下载 artifact：`MultiLapTimer-unsigned-ipa`。
5. 解压后得到 `MultiLapTimer-unsigned.ipa`。这是**未签名 IPA**，不能直接双击安装。

> 如果 Actions 报 `The configuration 'macos-14-arm64-us-default' is not supported`，说明 GitHub 已经退役 `macos-14` 镜像（2026-10）。本仓库 workflow 使用标准的 `macos-15`；`macos-15-intel` 标签并非所有账号/套餐都可用。
>
> 如果看到 `Due to capacity constraints, jobs targeting macOS arm64 runners may experience longer queue times`，这是 GitHub 的容量提示，不是构建失败。`macos-15` 是 arm64 镜像，免费公共仓库高峰期可能排队很久；不想等可以走下面的 Codemagic 或云 Mac。

6. 在 Windows 安装：
   - [Sideloadly](https://sideloadly.io/)
   - Apple 的 **iTunes** 或 **Apple Devices**（用于 iPhone 驱动）
7. iPhone 连接电脑，信任电脑；iOS 16+ 还需在 **设置 → 隐私与安全性 → 开发者模式** 打开并重启。
8. 把未签名 IPA 拖入 Sideloadly，输入自己的 Apple ID 和密码（建议使用 App 专用密码），点击 Start。
9. 安装完成后，在 iPhone **设置 → 通用 → VPN 与设备管理** 中信任对应开发者证书。

限制：

- 免费 Apple ID 签名的 App **7 天后失效**，需要重新用 Sideloadly 签一次。
- 免费账号同时最多 3 个自签 App。
- 如果 Bundle ID 冲突，在 Sideloadly 的 Advanced 选项里改成唯一 ID（例如 `com.yourname.multilap`）。
- GitHub 公共仓库的 macOS Actions 免费；私有仓库会消耗 macOS 分钟数。
- 这条路线只适合个人测试，不适合上架或长期分发。

对应文件：

- 工作流：`.github/workflows/build-unsigned-ipa.yml`
- 本地/云端构建脚本：`scripts/build-unsigned-ipa.sh`

### 路线 A2：GitHub 排队太久，用 Codemagic

工程根目录已经包含 [`codemagic.yaml`](codemagic.yaml)，会在 Codemagic 的 macOS 机器上生成同样的未签名 IPA。

1. 注册 [Codemagic](https://codemagic.io/)，连接同一个 GitHub 仓库。
2. 添加应用，选择仓库，构建配置选择 `codemagic.yaml`。
3. 选择 **iOS unsigned IPA** workflow，点击 Start new build。
4. 构建完成后在 Artifacts 下载 `MultiLapTimer-unsigned.ipa`。
5. 后续按上面的 Sideloadly 步骤签名安装。

Codemagic 提供免费额度（具体分钟数/机型以官网当前套餐为准），但免费 macOS 实例也可能排队；如果也很慢，直接走云 Mac。

### 路线 B：付费 Apple Developer + 云 Mac / CI 导出 Ad Hoc IPA（长期安装）

如果有 **Apple Developer Program**（约 99 美元/年）：

1. 在 Apple Developer 后台注册 App ID：`com.multilap.stopwatch.ios`。
2. 收集目标 iPhone 的 UDID，注册设备。
3. 创建 **Ad Hoc Provisioning Profile**，下载 `.mobileprovision`。
4. 创建 Apple Development / Distribution 证书，导出 `.p12`。
5. 在云 Mac（MacinCloud、AWS EC2 Mac、Scaleway Mac）或带签名密钥的 GitHub Actions 上：
   - 安装证书到临时 Keychain；
   - 安装 provisioning profile；
   - 使用 `xcodebuild archive` 归档；
   - 用 `ExportOptions-adhoc.plist` 和 `xcodebuild -exportArchive` 导出 Ad Hoc IPA。
6. 导出的 IPA 已签名，可通过 Sideloadly 安装到已注册 UDID 的 iPhone；有效期通常 1 年，最多 100 台设备。

`ExportOptions-adhoc.plist` 是本项目附带的导出模板，需要把 `YOUR_TEAM_ID`、`YOUR_AD_HOC_PROFILE_NAME` 换成自己的值。

### 路线 C：直接租用云 Mac

如果不熟悉 CI，最省事的是按小时租用云 Mac：

- MacinCloud
- AWS EC2 Mac
- Scaleway Mac mini
- MacStadium

在云 Mac 上安装 Xcode 15，用 Xcode 打开工程，选择自己的 Team，直接 Run 或 Archive。Xcode 的 Organizer 可以导出 Development / Ad Hoc / App Store IPA。你只需要在 Windows 上用 Sideloadly 安装导出的 IPA（或直接上传 TestFlight）。

### 不建议的路线

- 在 Windows 上用 VMware/VirtualBox 安装 macOS 虚拟机：Apple 的 macOS 授权只允许在 Apple 硬件上虚拟化，且 Xcode 在非 Apple 硬件上不稳定，不建议用于正式构建。
- 购买所谓“企业证书”签名：违反 Apple 协议，证书随时可能被吊销，安装后可能立即失效。
- TrollStore：只支持特定 iOS 版本，不是通用方案。

### 一句话总结

- **想零成本个人安装**：GitHub Actions 编译未签名 IPA → Windows 上 Sideloadly 用免费 Apple ID 签名 → 7 天有效期。
- **想长期安装/分发**：加入 Apple Developer Program，用云 Mac 或 CI 导出 Ad Hoc IPA；或走 TestFlight / App Store。

## 文件结构

```
ios/
  project.yml                       XcodeGen 工程描述
  codemagic.yaml                    Codemagic 云端构建配置
  generate.sh                       生成 Xcode 工程
  MultiLapTimer/
    Sources/
      MultiLapTimerApp.swift        @main / 应用入口
      AppLanguage.swift             三语言枚举与系统默认语言
      AppSettings.swift             标题 / 字体 / 字号 / 按钮缩放
      L10n.swift                    由 Android 三语 strings.xml 生成的三语字符串表
      Models.swift                  Stopwatch / Lap 模型
      TimeFormat.swift              HH:MM:SS.mmm
      MonotonicClock.swift          mach_continuous_time 单调时钟 + boot ID
      StopwatchStore.swift          JSON 持久化、增删排序、全局操作、分享文本
      Theme.swift                   颜色、渐变、卡片表面
      TimeDisplayView.swift         七段 / 等宽 / 圆润时间显示
      StopwatchCardView.swift       秒表单卡
      ContentView.swift             主界面、菜单、弹窗、分享、常亮
      LapListView.swift             圈速明细
      ColorPickerView.swift         每表颜色选择
      SettingsView.swift            显示设置
      LanguageView.swift            语言选择
      Assets.xcassets/              AppIcon
      Resources/*.lproj/            本地化 App 名称
  tools/
    generate_l10n.py                从 Android strings.xml 生成 L10n.swift（仅开发用）
    make_ios_icon.py                生成 iOS AppIcon（仅开发用）
```

## 实现说明

### 计时精度

- `MonotonicClock.now()` 使用 `mach_continuous_time()`，设备休眠期间继续前进，不受系统时间调整影响。
- 暂停时把已运行时长固化到 `accumulated`；继续时重新记录单调起点。
- 单圈时间 = 当前累计 − 上一圈累计；暂停区间不会计入单圈。
- UI 以 30 fps 刷新，但显示值来自单调时钟并截断到毫秒，不是按帧累计。

### 屏幕常亮

`ContentView` 在 `onAppear` / `scenePhase == .active` 时设置：

```swift
UIApplication.shared.isIdleTimerDisabled = true
```

进入后台 / 离开界面时恢复为 `false`。

### 语言

`L10n.swift` 内含 122 个键 × 3 种语言的字符串表。语言切换只改变 `settings.language`，所有界面重新计算字符串，不重启应用；选择写入 `UserDefaults`。

### 图标

`Assets.xcassets/AppIcon.appiconset` 包含 iPhone / iPad / App Store 所需尺寸。图标为不透明 RGB PNG，无水印、无原 APK 图片素材。

## 与 Android 版的差异

- iOS 版使用原生 SwiftUI / Canvas，而不是 Android View。
- 分享使用 iOS 系统 Share Sheet。
- IPA 必须由 macOS + Xcode 签名导出；本仓库不包含已签名 IPA。
- 未包含 Android 参考应用中的广告、Firebase、倒计时 / 重复计时器 / 音乐定时器等附加模块；本项目专注多秒表 + 圈速，并保持 10 个上限。

## 待验证

由于当前环境没有 macOS/Xcode，Swift 代码尚未在 Xcode 中编译。请在 Mac 上首次 `xcodegen generate` 后按以下顺序检查：

1. Debug 模拟器构建通过；
2. 添加 10 个秒表，第 11 个被拒绝；
3. 开始 / 暂停 / 继续 / 单圈 / 复位 / 圈速表 / 分享；
4. 每个秒表颜色、标题、三种字体、字号、按钮大小；
5. 上移 / 下移排序；
6. 三语言切换并重启保持；
7. 前台常亮、后台计时、进程重启后的恢复；
8. Archive 导出 IPA。

如构建时遇到 Swift 版本或 API 可用性问题，优先确认 Xcode 15+、iOS 16 deployment target，并在 Xcode 中查看具体编译错误行。
