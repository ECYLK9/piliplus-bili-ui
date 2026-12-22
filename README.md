# PiliPlus · 官方 B 站 UI 定制版

本项目是基于开源跨平台 B 站第三方客户端 **[PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)** 修改的 UI 定制版本，保留原版全部功能与纯净无广告内核，仅对 **Windows PC** 和 **Android** 双端界面进行了仿官方 B 站视觉重构。

## 原项目简介

**[PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)** 是一款基于 Flutter 开发的轻量化 B 站第三方客户端，支持视频播放、弹幕、评论、动态、收藏、关注、SponsorBlock 空降助手（自动跳过恰饭片段）、后台播放等功能，天然无广告且内存占用低。

## 本项目做了什么

原版 PiliPlus 采用 Flutter 默认的 Material Design 3（MD3）风格（大圆角、莫奈动态取色、胶囊底栏、抽屉式侧栏）。本项目在**不改动核心播放与接口逻辑**的前提下，将其重构为更接近官方 B 站的观感与布局：

### 全局视觉
- 默认关闭壁纸动态取色与 MD3 表面泛光染色（`surfaceTint`），锁定官方品牌粉 **`#FB7299`**。
- 浅色模式还原官方纯白/浅灰中性色阶（`#FFFFFF` / `#F1F2F3`），深色模式采用 `#0F1012` / `#17181A` / `#1E2022` 层级。
- 分类标签改为粉色加粗文字 + 短圆角底部指示条；`已关注` / `万点赞` 等标签还原为浅橙底暖橙字。

### Windows PC 端
- **5 列大留白无边框画布**：默认卡片宽度 `310dp`（全屏约 5 列、小窗约 4 列），纯白底色、四角 `8px` 圆角封面，标题与 UP 主信息与封面齐平。
- **悬停菜单**：视频卡片的 `⋮` 按钮平时隐藏，鼠标悬停时才显示（右键菜单仍直接可用）。
- **左侧窄导航栏（`64px`）**：导航项置于顶部，选中态仅粉色图标与文字高亮；头像下移至底部功能区（消息、搜索、深浅色切换、设置）上方。
- **一体式顶栏**：加高至 `56px`，去掉底部分割线与搜索框描边，搜索放大镜图标置于右侧。
- **标题栏配色修复**：通过 Windows `DWMWA_CAPTION_COLOR` 将原生标题栏锁定为纯白（深色模式为 `#17181A`），不再被系统强调色染色。

### Android 端
- **扁平底栏与经典顶栏**：关闭 MD3 胶囊选中框，改为白底扁平底栏；首页顶栏还原为「左头像 + 中间胶囊搜索框 + 右侧私信」。
- **紧凑双列卡片与播放页**：`6px` 圆角白底卡片，播放量/弹幕/时长移入封面底部黑透渐变遮罩内；播放页采用实心粉底 `+ 关注` 按钮与 `点我发弹幕 | 弹` 一体式胶囊条。

## 下载与安装

通过 GitHub Actions 自动编译发布，前往 **[Releases 页面](https://github.com/ECYLK9/piliplus-bili-ui/releases)** 直接下载：

- **Android**：`PiliPlus_android_*_arm64-v8a.apk`（主流手机通用；若已安装原版 PiliPlus，因签名不同需先卸载旧版）
- **Windows**：
  - `PiliPlus_windows_*_x64_portable.zip`（绿色便携版，解压即用）
  - `PiliPlus_windows_*_x64_setup.exe`（安装版）

> **提示**：PC 端升级后若仍显示旧的 7 列布局，可前往 `设置 → 外观设置 → 列表宽度（dp）限制` 手动改为 `310`。

## 致谢与协议

- 上游项目：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- 开发方式：使用 **Google Antigravity** 搭配 **Gemini 4** 系列模型协助开发改造。
- 开源协议：遵循原项目 **[GPL-3.0](LICENSE)** 协议。本项目仅作界面学习与个人使用，与哔哩哔哩官方无关。
