> 与仓库根目录的 `LICENSE` 配套。
> 独立成文，便于 GitHub 正确识别仓库的 GPL-3.0 许可证。

## 第三方组件声明 / Third-Party Notices

小喵 Player / moumou 基于以下开源组件构建。各组件的版权归其作者所有，并在各自许可证下分发。应用内「设置 → 关于 → 许可证书」页面展示随包分发的许可证全文，本文件为概要。

### 本项目自身的许可

- 小喵 Player 自身代码以 GNU General Public License v3.0 发布，全文见仓库根目录 `LICENSE`。
- GPL-3.0 是 copyleft 许可：任何衍生分发必须以同一许可开源，提供对应源码，并保留原作者版权声明。
- 本项目含 Apache-2.0 组件，与 GPL-2.0 不兼容，因此不能改为 GPL-2.0。
- LGPL 组件的合规说明见「Android 播放内核」。

### Flutter / Dart 依赖

以下只列 pub 依赖；Flutter SDK 包不单列。版本取自 `pubspec.lock`；`-mk.N` 为本地 fork 版本号。

#### 运行时依赖

| 组件 | 版本 | 许可证 | 来源 |
| --- | --- | --- | --- |
| [canvas_danmaku](https://pub.dev/packages/canvas_danmaku) | 0.3.3 | MIT | pub.dev |
| [charset](https://pub.dev/packages/charset) | 2.0.1 | Apache-2.0 | pub.dev |
| [crypto](https://pub.dev/packages/crypto) | 3.0.7 | BSD-3-Clause | pub.dev |
| [dlna_dart](https://pub.dev/packages/dlna_dart) | 0.1.1 | BSD-3-Clause | pub.dev |
| [ffi](https://pub.dev/packages/ffi) | 2.2.0 | BSD-3-Clause | pub.dev |
| [flex_seed_scheme](https://pub.dev/packages/flex_seed_scheme) | 4.0.1 | BSD-3-Clause | pub.dev |
| [flutter_color_picker_plus](https://pub.dev/packages/flutter_color_picker_plus) | 2.2.1 | MIT | pub.dev |
| [flutter_markdown_plus](https://pub.dev/packages/flutter_markdown_plus) | 1.0.12 | BSD-3-Clause | pub.dev |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | 9.2.4 | BSD-3-Clause | pub.dev |
| [flutter_svg](https://pub.dev/packages/flutter_svg) | 2.3.0 | MIT | pub.dev |
| [http](https://pub.dev/packages/http) | 1.6.0 | BSD-3-Clause | pub.dev |
| [intl](https://pub.dev/packages/intl) | 0.20.3 | BSD-3-Clause | pub.dev |
| [media_kit](https://pub.dev/packages/media_kit) | 1.2.6 | MIT | 本地 fork |
| [media_kit_libs_android_video](https://pub.dev/packages/media_kit_libs_android_video) | 1.3.8-mk.1 | MIT | 本地 fork |
| [media_kit_libs_video](https://pub.dev/packages/media_kit_libs_video) | 1.0.7 | MIT | pub.dev |
| [media_kit_video](https://pub.dev/packages/media_kit_video) | 1.3.1 | MIT | pub.dev |
| [package_info_plus](https://pub.dev/packages/package_info_plus) | 9.0.1 | BSD-3-Clause | pub.dev |
| [path](https://pub.dev/packages/path) | 1.9.1 | BSD-3-Clause | pub.dev |
| [path_provider](https://pub.dev/packages/path_provider) | 2.1.6 | BSD-3-Clause | pub.dev |
| [permission_handler](https://pub.dev/packages/permission_handler) | 11.4.0 | MIT | pub.dev |
| [qr_flutter](https://pub.dev/packages/qr_flutter) | 4.1.0 | BSD-3-Clause | pub.dev |
| [saver_gallery](https://pub.dev/packages/saver_gallery) | 5.1.0 | MIT | pub.dev |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | 2.5.6 | BSD-3-Clause | pub.dev |
| [smb_connect](https://pub.dev/packages/smb_connect) | 0.0.9-mk.3 | Apache-2.0 | 本地 fork |
| [url_launcher](https://pub.dev/packages/url_launcher) | 6.3.3 | BSD-3-Clause | pub.dev |

#### 开发依赖

| 组件 | 版本 | 许可证 | 来源 |
| --- | --- | --- | --- |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) | 0.14.4 | MIT | pub.dev |
| [flutter_lints](https://pub.dev/packages/flutter_lints) | 6.0.0 | BSD-3-Clause | pub.dev |
| [permission_handler_platform_interface](https://pub.dev/packages/permission_handler_platform_interface) | 4.4.1 | MIT | pub.dev |

表中许可证为包本身；原生内核库的许可证见「Android 播放内核」。

#### 本地 fork

- `media_kit`：新增 `libassAndroidFontsDir`，支持运行时字体目录。说明见 [media_kit/FORK.md](third_party/media_kit/FORK.md)。
- `media_kit_libs_android_video`：使用自建 Android 内核，见「Android 播放内核」。
- `smb_connect`：去掉全局串行锁，支持并发请求；新增自定义 SMB 端口。说明见 [smb_connect/FORK.md](third_party/smb_connect/FORK.md)。

### Android 播放内核

内核由 [azxcvn/libmpv-android-video-build-thumbnail](https://github.com/azxcvn/libmpv-android-video-build-thumbnail) 构建，当前版本 [1.0.5](https://github.com/azxcvn/libmpv-android-video-build-thumbnail/releases/tag/1.0.5)，覆盖 arm64-v8a、armeabi-v7a、x86、x86_64 四个 ABI，每个 ABI 一个 jar。内核使用 FongMi 分叉：

| 组件 | 来源 | 版本 / 提交 | 许可证 |
| --- | --- | --- | --- |
| mpv | [FongMi/mpv](https://github.com/FongMi/mpv) | 0.42.0，commit `95ec8e9` | LGPL-2.1-or-later |
| libplacebo | [FongMi/libplacebo](https://github.com/FongMi/libplacebo) | commit `b922291` | LGPL-2.1-or-later |
| FFmpeg | [FongMi/FFmpeg](https://github.com/FongMi/FFmpeg) | 9.1，commit `a44e203` | LGPL-3.0-or-later |
| libass | 上游 | 0.17.1 | ISC |
| dav1d | 上游 | 1.2.0 | BSD-2-Clause |
| libxml2 | 上游 | 2.10.3 | MIT |
| mbedTLS | 上游 | 3.4.0 | Apache-2.0 |
| media-kit-android-helper | 上游 | commit `b768ce1` | MIT |

- 发布物使用 default flavor：FFmpeg 以 `--disable-gpl --disable-nonfree --enable-version3` 构建，mpv 以 `-Dgpl=false` 构建，未启用 GPL 组件；`encoders-gpl` flavor 未使用。
- `libmpv.so` 以独立动态库随包分发，未静态链接进应用自身代码。完整对应源码、构建脚本与补丁公开于上述内核仓库，可获取、重建并替换该库。
- 完整依赖版本见 [`buildscripts/include/depinfo.sh`](https://github.com/azxcvn/libmpv-android-video-build-thumbnail/blob/main/buildscripts/include/depinfo.sh)。

### Android 原生库

| 组件 | 版本 | 许可证 |
| --- | --- | --- |
| [mediainfoAndroid](https://github.com/marlboro-advance/mediainfoAndroid) | v1.1.0 | BSD-2-Clause |
| MediaInfoLib / ZenLib | — | BSD-2-Clause |

## 资源

### 着色器

| 资源 | 位置 | 用途 | 许可证 |
| --- | --- | --- | --- |
| [Anime4K](https://github.com/bloc97/Anime4K) | `assets/shaders/*.glsl` | 超分、恢复、降噪、线条加深、细化、去模糊 | MIT |
| [PPSSPP 后处理着色器](https://github.com/hrydgard/ppsspp) | `lib/utils/post_process_shaders.dart` | 暗角、扫描线、自然色彩、泛光、卡通 | GPL-2.0-or-later |

- Anime4K：每个 `.glsl` 文件头内嵌版权声明；后处理双边降噪移植自 v3.2 `Denoise_Bilateral_Mean.glsl`。
- PPSSPP：来源为 `vignette.fsh`、`scanlines.fsh`、`natural.fsh`、`bloom.fsh`、`cartoon.fsh`；文件头作者声明包括暗角 Henrik Rydgård，自然色彩 ShadX、PPSSPP 版 SimoneT，卡通 guest(r)。已按 mpv 用户着色器格式重写。

### 图标

- 应用图标：猫爪素材来自 [InxLocker](https://github.com/Chimioo/InxLocker)，经提取后用 AI 重绘。
- [Material Symbols](https://fonts.google.com/icons)：`assets/icons/material_*.svg`，Apache-2.0；许可证文件为 `assets/icons/LICENSE-Material-Symbols.txt`。
- Flutter 内置 Material Icons：随 Flutter SDK 分发，Apache-2.0。
- `assets/icons/github.svg`、`assets/icons/email.svg`：来自参考项目图标素材，仅用于界面展示。
- 其余图标素材遵循各自原许可证。

## 参考项目

开发过程中参考了以下项目的设计与实现思路：

| 项目 | 许可证 |
| --- | --- |
| [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) | GPL-3.0 |
| [Kazumi](https://github.com/Predidit/Kazumi) | GPL-3.0 |
| [mpvRx](https://github.com/Riteshp2001/mpvRx) | AGPL-3.0 |
| [Bili23-Downloader](https://github.com/ScottSloan/Bili23-Downloader) | GPL-3.0 |
| fam4k007 示例工程 | — |

以上项目仅作设计与思路参考，代码未以任何形式复制进本仓库；其许可证不适用于本项目。若后续引入其代码，将按原项目许可证处理。

各依赖包的 LICENSE 文件副本随包分发，也可在对应 pub.dev 页面查看。
