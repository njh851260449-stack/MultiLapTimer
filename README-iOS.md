# 多秒表圈速计时器 iOS 版 v2.1.2

这是 Android **多秒表圈速计时器 v2.1.2**（含后续定制修改）的 iOS / SwiftUI 对应实现。
功能、配色、交互按 Android 版对齐；本项目不包含 Android 参考应用里的广告、Firebase、
倒计时/音乐定时器等附加模块，只做「多秒表 + 圈速」。

> **构建环境说明**：本目录在 Windows 上生成，没有 macOS/Xcode，因此**不包含已编译的 IPA**。
> 推荐用下面的「Codemagic → 未签名 IPA → Windows Sideloadly 签名安装」路线，全程不需要 Mac。
> 仓库里同时带了 GitHub Actions 工作流，两条云端构建路线任选其一。

---

## 一、本版相对 Android v2.1.2 的对应改动

| # | 改动 | 实现位置 |
|---|------|----------|
| 1 | 改字体颜色时，秒表标题（如「秒表 1」）跟随变色 | `StopwatchCardView.swift`：标题使用与时间数字相同的 `timeColor`（运行中=主题色，暂停=82%，未开始=55%） |
| 2 | 左下角「1/1000 秒精度」改为「Support by Nie」 | `L10n.swift` 的 `footer_precision`（简中/繁中/英文三份） |
| 3 | 去掉右上角「屏幕常亮」四个字 | `ContentView.swift`：空闲时不再显示该徽标；有秒表在计时时仍显示「N 个计时中」 |
| 4 | 切换语言时，秒表标题跟着变 | 模型不再把默认名写死：自动命名的秒表 `name` 存空串，显示时用 `Stopwatch.displayName(language)` 现算；旧数据在 `StopwatchStore.load()` 里自动还原成自动命名 |
| 5 | 每个秒表更紧凑，一屏放 3–4 个 | `StopwatchCardView.swift`：内边距 15/14→10/9、时间高度 62→50（40–96 区间）、标题 16.5→13.5、状态 10.5→9.5、序号圈 34→26、右上按钮 36→28、操作按钮 44→34、间距 7/11→4/8；`ContentView.swift`：卡片间距 11→7 |
| 6 | 版本号 v2.1.2 | `project.yml`（`CFBundleShortVersionString` / `MARKETING_VERSION` = 2.1.2，`CFBundleVersion` / `CURRENT_PROJECT_VERSION` = 6）、关于页文案、底部版本号 |

自定义命名（比如「A 车」）不受语言切换影响；把名字清空保存即恢复为「跟着语言自动命名」。

---

## 二、推荐路线：Codemagic 生成未签名 IPA（零 Mac）

### 1. 把代码放到 Git 仓库

把**本目录的全部内容**作为仓库根目录（注意 `codemagic.yaml`、`project.yml`、`generate.sh`、
`MultiLapTimer/`、`scripts/` 必须在根目录，不要多套一层文件夹）。

```bash
git init
git add .
git commit -m "MultiLapTimer iOS v2.1.2"
git remote add origin https://github.com/<你的账号>/<仓库名>.git
git push -u origin main
```

### 2. 在 Codemagic 建应用

1. 打开 <https://codemagic.io/> 注册并登录（可用 GitHub 账号）。
2. **Add application** → 选择刚推上去的仓库。
3. 项目类型选 **iOS App**（或 Other），构建配置选择 **codemagic.yaml**（仓库里已有）。
4. 进入应用 → 选择 workflow **iOS unsigned IPA** → **Start new build**。
5. 等待 macOS 机器构建完成（免费额度可能需要排队）。
6. 在 **Artifacts** 里下载 `MultiLapTimer-unsigned.ipa`。

`codemagic.yaml` 做的事（可自行核对/修改）：

```yaml
workflows:
  ios-unsigned:
    name: iOS unsigned IPA
    instance_type: mac_mini_m2
    max_build_duration: 60
    environment:
      xcode: latest
    scripts:
      - brew install xcodegen
      - xcodegen generate
      - xcodebuild ... CODE_SIGNING_ALLOWED=NO build
      - 打包 Payload/ 为 MultiLapTimer-unsigned.ipa
    artifacts:
      - build/MultiLapTimer-unsigned.ipa
```

> 该 IPA 是**未签名**的，不能直接装到 iPhone，下一步必须用 Sideloadly 用你自己的 Apple ID 签名。

### 3. 备选：GitHub Actions

仓库里已带 `.github/workflows/build-unsigned-ipa.yml`：

1. 把仓库推到 GitHub。
2. 打开 **Actions → Build unsigned iOS IPA → Run workflow**。
3. 完成后下载 artifact `MultiLapTimer-unsigned-ipa`，解压得到 `MultiLapTimer-unsigned.ipa`。

两条路线产物相同，哪边排队长就用另一边。

---

## 三、Windows + Sideloadly 签名安装

### 准备

- [Sideloadly](https://sideloadly.io/)（Windows 版）
- Apple 驱动：iTunes（微软商店版或苹果官网版）或 **Apple Devices**
- 一根能传数据的 Lightning / USB-C 线
- 一个 Apple ID（免费账号即可；建议在 <https://appleid.apple.com> 生成「App 专用密码」）

### 步骤

1. iPhone 连接电脑，手机上点「信任此电脑」。
2. iOS 16 及以上：手机 **设置 → 隐私与安全性 → 开发者模式** 打开，重启手机。
3. 打开 Sideloadly，把 `MultiLapTimer-unsigned.ipa` 拖进去。
4. **Apple ID** 填你的账号；若启用了双重认证，密码处填「App 专用密码」。
5. 如提示 Bundle ID 冲突，在 **Advanced Options** 里把 `com.multilap.stopwatch.ios`
   改成唯一值，例如 `com.你的名字.multilap212`。
6. 点 **Start**，等待签名并安装。
7. 首次运行前：手机 **设置 → 通用 → VPN 与设备管理** → 选中你的开发者证书 → **信任**。
8. 回桌面打开 App。

### 免费账号的限制

- 签名 **7 天** 后失效，到期用 Sideloadly 重新签一次即可（数据保留）。
- 同一个 Apple ID 最多同时自签 3 个 App。
- 想长期使用：加入 Apple Developer Program（99 美元/年），或在 Xcode 里用付费账号的
  7 天/1 年证书重签；也可以直接上传 TestFlight。

---

## 四、在 macOS 上本地构建（有 Mac 时）

```bash
brew install xcodegen
./generate.sh            # 生成 MultiLapTimer.xcodeproj
open MultiLapTimer.xcodeproj
```

Xcode 中选择自己的 Team（Bundle Identifier 可改成唯一值）→ 选模拟器或真机 → Run。
本地出未签名 IPA 也可以直接跑：

```bash
./scripts/build-unsigned-ipa.sh
# 产物：build/MultiLapTimer-unsigned.ipa
```

需要归档正式 IPA 时：

```bash
xcodebuild -project MultiLapTimer.xcodeproj -scheme MultiLapTimer \
  -configuration Release -destination 'generic/platform=iOS' \
  archive -archivePath build/MultiLapTimer.xcarchive
# 再用 Organizer 或 xcodebuild -exportArchive 导出
```

`ExportOptions-adhoc.plist` 是 Ad Hoc 导出模板，把 `YOUR_TEAM_ID`、
`YOUR_AD_HOC_PROFILE_NAME` 换成自己的值即可。

---

## 五、功能清单

- 最多 **10 个**独立秒表；`HH:MM:SS.mmm`（1/1000 秒），单调时钟计时。
- 开始 / 暂停 / 继续 / 复位；单圈、累计、最佳圈、最慢圈；圈速明细与分享。
- 每个秒表独立字体颜色：12 个预设 + 任意 `#RRGGBB`。
- 显示设置：应用标题、时间字体（七段 / 等宽 / 圆润）、字号 80%–130%、按钮大小 80%–130%，
  实时预览与恢复默认。
- 每个秒表上移 / 下移排序；全部开始 / 全部单圈 / 全部停止 / 全部复位 / 分享全部圈速。
- 简中 / 繁中 / English 即时切换并持久化；**自动命名的秒表标题随语言变化**。
- 前台保持屏幕常亮（`isIdleTimerDisabled`），进入后台自动恢复。
- 数据存 `UserDefaults`（JSON），进程重建、语言切换、改字号/颜色/顺序后保留；
  每 10 秒写入检查点，设备重启后按检查点暂停。

## 六、文件结构

```
MultiLapTimer-iOS-v2.1.2/
  project.yml                  XcodeGen 工程描述（版本 2.1.2 / build 6）
  codemagic.yaml               Codemagic 云端构建（未签名 IPA）
  generate.sh                  本地生成 .xcodeproj
  scripts/build-unsigned-ipa.sh  本地命令行构建未签名 IPA
  .github/workflows/build-unsigned-ipa.yml  GitHub Actions 备选
  ExportOptions-adhoc.plist    Ad Hoc 导出模板
  MultiLapTimer/Sources/
    MultiLapTimerApp.swift     入口
    AppLanguage.swift          三语言枚举
    AppSettings.swift          标题 / 字体 / 缩放设置
    L10n.swift                 三语言文案表
    Models.swift               Stopwatch / Lap 模型（含 displayName）
    StopwatchStore.swift       持久化、增删排序、全局操作、分享文本
    TimeFormat.swift           HH:MM:SS.mmm
    MonotonicClock.swift       mach_continuous_time 单调时钟
    Theme.swift                配色、卡片背景、Color(hex:)
    TimeDisplayView.swift      七段 / 等宽 / 圆润时间显示
    StopwatchCardView.swift    秒表卡片（紧凑版）
    ContentView.swift          主界面、菜单、弹窗、分享
    LapListView.swift          圈速明细
    ColorPickerView.swift      单表颜色
    SettingsView.swift         显示设置
    LanguageView.swift         语言选择
    Assets.xcassets/           AppIcon
    Resources/*.lproj/         本地化 App 名称
  tools/                       开发辅助脚本（生成文案/图标、静态检查）
```

## 七、待验证（没有 Mac 无法本地编译）

首次在 Codemagic / Mac 上构建后，建议按顺序确认：

1. 编译通过（Swift 5、iOS 16 deployment target）。
2. 添加 10 个秒表，第 11 个提示已达上限。
3. 开始 / 暂停 / 继续 / 单圈 / 复位 / 圈速表 / 分享。
4. 改某个秒表的字体颜色 → 时间数字和标题一起变色。
5. 切到 English → 未改过名的秒表标题变成 Stopwatch 1/2…，改过名的不变。
6. 底部左侧显示「Support by Nie」，右上角空闲时没有「屏幕常亮」。
7. 一屏能看到 3–4 个秒表；显示设置里可再微调字号/按钮大小。
8. 前台常亮、后台继续计时、杀进程后恢复。

若 Codemagic 报错，优先看构建日志里的 Swift 编译错误行；如提示
`xcodegen: command not found` 说明 `brew install xcodegen` 步骤没执行成功。
