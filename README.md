# 小喵 Player

<p align="center">
  <img src="docs/Pictures/icon.png" width="140" alt="小喵 Player 图标">
</p>

<p align="center">
  <b>小喵 Player</b> —— 面向 Android 的本地视频播放器，以本地媒体库播放为核心，<br>
  辅以在线播放、哔哩哔哩生态、网络存储、弹幕字幕、下载投屏等能力。
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android-3DDC84.svg" alt="Platform: Android">
  <img src="https://img.shields.io/badge/Flutter-3.44%2B-02569B.svg" alt="Flutter">
</p>

<!-- 语言入口：一进仓库就能看到另外两个语言的 README -->
<p align="center">
  <b>简体中文</b> · <a href="docs/README.en.md">English</a> · <a href="docs/README.zh-Hant.md">繁體中文</a>
</p>

---

## 应用截图

<p align="center">
  <img src="docs/Pictures/screenshot-1.jpg" width="274" alt="媒体库首页">
  <img src="docs/Pictures/screenshot-2.jpg" width="274" alt="我的页面">
  <img src="docs/Pictures/screenshot-3.jpg" width="274" alt="关于页面">
</p>

<p align="center">
  <img src="docs/Pictures/screenshot-4.jpg" width="831" alt="播放界面与进度预览">
</p>

<p align="center">
  <img src="docs/Pictures/screenshot-5.jpg" width="413" alt="片尾跳过与章节分段">
  <img src="docs/Pictures/screenshot-6.jpg" width="413" alt="更多功能面板">
</p>

---

## 功能

### 媒体库 / 首页
列表 / 树状两种浏览模式 · MediaStore 扫描 · 隐藏与 `.nomedia` 目录 —— [使用必看](docs/nomedia-scan-notice.md) · 排序与字段可配置 · 黑白名单过滤 · 短视频 / 小文件过滤 · 固定文件夹 · 多选批量 · 搜索 · 速拨入口 · 播放历史 · 播放进度 · 已观看阈值 · 安全文件夹 · 外部视频接入 · 打开链接

### 播放器
横屏沉浸式播放 · 竖屏播放页 · 横竖屏零中断切换 · 界面跟随重力旋转 · 双击手势 · 水平滑动 seek · 垂直滑动手势 · 长按倍速 · 双指缩放 · 进度条缩略图 · 进度条样式 · 章节名胶囊 · 章节列表 · 章节跳段 · 书签 · 片头片尾跳过 · AB 段循环 · 画面翻转 · Anime4K 超分辨率 · 画质增强 · 帧生成 · 画面比例 · 解码方式 · 改档一键重启 · 播放诊断 · 音量增强 · 截图 · 锁定 · 画中画 · 杜比视界引导 · 顶部信息 · 定时关闭 · 自定义控制栏 · 控制栏按钮大小 / 间距 · 播放器设置

### 音频
音轨切换 · 外部音轨 · 音轨自动回退 · 音频声道 · 音频处理 · 音频延迟 · 均衡器 · 均衡器预设 · 听视频 · 后台播放 · 定时关闭 · 时间刻随机播放 · 倍速播放

### 字幕
内嵌字幕轨 · 中文轨优先 · 外挂字幕导入 · 同名字幕自动加载 · 字幕延迟 · 字幕样式 · 背景色与背景框 · 内嵌样式覆盖 · 自定义字幕字体 · 外挂字幕记忆 · 影视字幕下载

### 弹幕
本地弹幕 · 手动导入弹幕 · 网络弹幕 · 自动匹配 · 切集自动匹配 · 弹幕搜索 · B 站原声弹幕 · 弹幕服务器管理 · 搜索历史 · 弹幕样式 · 弹幕颜色 · 显示区域与行高 · 三类显隐 · 海量弹幕与去重 · 屏蔽词 · 时间轴偏移 · 弹幕字体 · 弹幕文件合并

### 网络存储
WebDAV / SMB / FTP · 目录浏览 · 直连播放 · Range 与 seek · 断线重连 · 超时与重试 · FTP 中文编码 · 密码加密存储

### 哔哩哔哩
TV 扫码登录 · Cookie 导入 · 凭证加密 · 番剧索引 · 番剧搜索 · 番剧详情 · 全屏选集页 · 追番时间表 · 推荐 · 在线播放 · 清晰度切换 · UGC 多分 P / 合集播放 · 番剧剧集列表 · 播放列表排序 · 原声弹幕 · OP / ED 章节 · 视频下载 · 弹幕下载

### 下载
任务队列 · 断点续传 · 暂停 / 恢复 / 重试 · 原生合并 · 失败不损坏文件 · 任务持久化 · 下载管理页

### 投屏
DLNA 设备发现 · 推流播放 · 局域网媒体服务

### 文件管理
复制 / 移动 · 重命名 · 删除 · 固定 / 取消固定 · 多选批量 · 传输进度 · 重名避让

### 外观与字体
23 种主题色 · 21 种调色板风格 · 动态色 · 自定义主题色 · 明暗模式 · 全局 App 字体 · 自定义壁纸 · 卡片背景透明度

### 系统与设置
系统播放器注册 · 设备信息 · 解码器详情 · 缓存管理 · 崩溃日志 · 设置搜索 · 应用更新 · 隐私门禁 · 隐私政策与协议 · 许可证书 · 捐赠入口

### 多语言
简体中文 / 繁體中文 / English 三种界面语言 · 首启语言选择窗 · 设置页随时切换、立即生效 · 隐私政策与用户协议三语言全文

---

## 技术栈

| 项 | 说明 |
|---|---|
| 框架 | Flutter 3.44+ / Dart 3.12+ |
| 播放内核 | media_kit + 自建 libmpv |
| 状态管理 | `ChangeNotifier` + `ListenableBuilder` |
| 持久化 | `shared_preferences`；密钥类走 `flutter_secure_storage` |
| 弹幕渲染 | `canvas_danmaku` |
| 主题 | `flex_seed_scheme` |
| 网络 | `http` + `smb_connect` |
| 原生 | Kotlin：MethodChannel `moumou/video_info` + 前台服务 + 崩溃处理 |

**完整技术文档**：[`docs/PROJECT.md`](docs/PROJECT.md) —— 逐文件职责、各模块实现说明、目录结构与分层约定、原生层。

---

## 致谢

本项目站在众多开源项目的肩膀上，特此致谢。以下按「项目基础 → 参考项目 → 图标素材 → 其它依赖」列出。

### 一、项目基础

本项目的基础能力来自以下开源项目：

- [media-kit](https://github.com/media-kit/media-kit) —— 播放内核
- [canvas_danmaku](https://github.com/Predidit/canvas_danmaku) —— 弹幕渲染
- [Anime4K](https://github.com/bloc97/Anime4K) —— 超分辨率着色器
- [弹弹Play](https://www.dandanplay.com/) —— 网络弹幕 API
- [libmpv-android-video-build-thumbnail](https://github.com/azxcvn/libmpv-android-video-build-thumbnail) —— 自建 Android 播放内核
- [FFmpeg](https://ffmpeg.org/) · [mpv](https://mpv.io/) · [libass](https://github.com/libass/libass) · [libplacebo](https://code.videolan.org/videolan/libplacebo) · [dav1d](https://code.videolan.org/videolan/dav1d) · [libxml2](https://gitlab.gnome.org/GNOME/libxml2) · [mbedTLS](https://github.com/Mbed-TLS/mbedtls) · [MediaInfoLib](https://mediaarea.net/MediaInfo) —— 构建链路上游依赖
- [smb_connect](https://github.com/ikanamori/smb_connect) —— SMB 客户端
- [mediainfoAndroid](https://github.com/marlboro-advance/mediainfoAndroid) —— MediaInfoLib 的 Android 绑定

### 二、参考项目

开发过程中参考了以下项目的设计与实现思路：

- [Kazumi](https://github.com/Predidit/Kazumi)
- [mpvRx](https://github.com/Riteshp2001/mpvRx)
- [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Bili23-Downloader](https://github.com/ScottSloan/Bili23-Downloader) —— 设备指纹与 WBI 签名算法

### 三、图标素材

- [InxLocker](https://github.com/Chimioo/InxLocker) —— 应用图标经 AI 提取，重绘为本应用图标
- [Material Symbols](https://fonts.google.com/icons) —— Google 图标
- [Flutter Icons](https://api.flutter.dev/flutter/material/Icons-class.html) —— Flutter 自带图标

### 四、其它依赖

- [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) —— 依赖与许可证清单

---

## 许可证

本项目基于 **[GNU General Public License v3.0](LICENSE)** 开源：

- 你可以自由使用、修改、分发本项目的代码；
- **任何衍生分发必须以同一许可开源**，并提供完整对应源码，同时保留原作者版权声明。

第三方组件清单与各自许可证见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)；应用内「设置 → 关于 → 许可证书」页面亦可查看全部开源许可全文。
