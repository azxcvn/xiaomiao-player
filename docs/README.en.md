# Meow Player

<p align="center">
  <a href="../README.md">简体中文</a> · <b>English</b> · <a href="README.zh-Hant.md">繁體中文</a>
</p>

<p align="center">
  <img src="Pictures/icon.png" width="140" alt="Meow Player icon">
</p>

<p align="center">
  <b>Meow Player</b> — a local video player for Android, built around local media library playback,<br>
  with online playback, the Bilibili ecosystem, network storage, danmaku &amp; subtitles, downloads and casting alongside it.
</p>

<p align="center">
  <a href="../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android-3DDC84.svg" alt="Platform: Android">
  <img src="https://img.shields.io/badge/Flutter-3.44%2B-02569B.svg" alt="Flutter">
</p>

---

## Screenshots

<p align="center">
  <img src="Pictures/screenshot-1.jpg" width="274" alt="Media library home">
  <img src="Pictures/screenshot-2.jpg" width="274" alt="My page">
  <img src="Pictures/screenshot-3.jpg" width="274" alt="About page">
</p>

<p align="center">
  <img src="Pictures/screenshot-4.jpg" width="831" alt="Player with progress preview">
</p>

<p align="center">
  <img src="Pictures/screenshot-5.jpg" width="413" alt="Outro skip and chapter segments">
  <img src="Pictures/screenshot-6.jpg" width="413" alt="More panel">
</p>

---

## Features

### Media library / Home
List and tree browsing modes · MediaStore scanning · Hidden and `.nomedia` directories — [must read](nomedia-scan-notice.md) · Configurable sorting and fields · Blacklist/whitelist filtering · Short-video and small-file filtering · Pinned folders · Multi-select batch operations · Search · Speed-dial entry · Playback history · Playback progress · Watched threshold · Secure folder · External video intake · Open link

### Player
Immersive landscape playback · Portrait player page · Seamless landscape/portrait switching · Rotate UI with gravity · Double-tap gestures · Horizontal swipe to seek · Vertical swipe gestures · Long-press speed · Pinch to zoom · Progress bar thumbnails · Progress bar styles · Chapter name chips · Chapter list · Chapter skip · Bookmarks · Intro/outro skipping · A-B Loop · Picture Flip · Anime4K super resolution · Picture enhancement · Frame generation · Aspect ratio · Decode mode · One-tap restart after changing profiles · Playback diagnostics · Volume boost · Screenshot · Lock · Picture-in-picture · Dolby Vision guidance · Top info · Sleep timer · Custom control bar · Control bar button size / spacing · Player settings

### Audio
Audio track switching · External audio tracks · Automatic audio track fallback · Audio channels · Audio processing · Audio delay · Equalizer · Equalizer presets · Listen to video · Background playback · Sleep timer · Random playback at a time mark · Speed playback

### Subtitles
Embedded subtitle tracks · Chinese track priority · External subtitle import · Automatic same-name subtitle loading · Subtitle delay · Subtitle styles · Background color and background box · Embedded style override · Custom subtitle fonts · External subtitle memory · Movie/TV subtitle downloads

### Danmaku
Local danmaku · Manual danmaku import · Online danmaku · Automatic matching · Automatic matching on episode switch · Danmaku search · Bilibili native danmaku · Danmaku server management · Search history · Danmaku styles · Danmaku colors · Display area and line height · Three visibility types · Massive danmaku and deduplication · Blocked words · Timeline offset · Danmaku fonts · Merge danmaku files

### Network storage
WebDAV / SMB / FTP · Directory browsing · Direct playback · Range and seek · Reconnect after disconnection · Timeouts and retries · FTP Chinese encoding · Encrypted password storage

### Bilibili
TV QR-code login · Cookie import · Encrypted credentials · Anime index · Anime search · Anime details · Fullscreen episode picker · Follow-list schedule · Recommendations · Online playback · Quality switching · UGC multi-part / collection playback · Anime episode list · Playlist sorting · Native danmaku · OP / ED chapters · Video downloads · Danmaku downloads

### Downloads
Task queue · Resumable transfers · Pause / resume / retry · Native merging · Failures never corrupt files · Task persistence · Download manager page

### Casting
DLNA device discovery · Stream playback · LAN media server

### File management
Copy / move · Rename · Delete · Pin / unpin · Multi-select batch operations · Transfer progress · Name conflict avoidance

### Appearance & fonts
23 theme colors · 21 palette styles · Dynamic color · Custom theme color · Light/dark mode · Global app font · Custom wallpaper · Card background opacity

### System & settings
System player registration · Device info · Decoder details · Cache management · Crash logs · Settings search · App updates · Privacy gate · Privacy policy and agreement · Licenses · Donation entry

### Languages
简体中文 / 繁體中文 / English UI · Language picker on first launch · Switch any time in Settings, effective immediately · Privacy policy and user agreement in all three languages

---

## Tech stack

| Item | Notes |
|---|---|
| Framework | Flutter 3.44+ / Dart 3.12+ |
| Playback core | media_kit + self-built libmpv |
| State management | `ChangeNotifier` + `ListenableBuilder` |
| Persistence | `shared_preferences`; secrets use `flutter_secure_storage` |
| Danmaku rendering | `canvas_danmaku` |
| Theming | `flex_seed_scheme` |
| Networking | `http` + `smb_connect` |
| Native | Kotlin: MethodChannel `moumou/video_info` + foreground service + crash handling |

**Full technical documentation**: [`docs/PROJECT.md`](PROJECT.md) — per-file responsibilities, module implementation notes, directory layout and layering conventions, native layer.

---

## Acknowledgements

This project stands on the shoulders of many open-source projects, and we thank them. They are listed below as "project foundations → reference projects → icon assets → other dependencies".

### 1. Project foundations

The project's foundational capabilities come from the following open-source projects:

- [media-kit](https://github.com/media-kit/media-kit) — Playback core
- [canvas_danmaku](https://github.com/Predidit/canvas_danmaku) — Danmaku rendering
- [Anime4K](https://github.com/bloc97/Anime4K) — Super resolution shaders
- [DandanPlay](https://www.dandanplay.com/) — Online danmaku API
- [libmpv-android-video-build-thumbnail](https://github.com/azxcvn/libmpv-android-video-build-thumbnail) — Android playback core built by this project
- [FFmpeg](https://ffmpeg.org/) · [mpv](https://mpv.io/) · [libass](https://github.com/libass/libass) · [libplacebo](https://code.videolan.org/videolan/libplacebo) · [dav1d](https://code.videolan.org/videolan/dav1d) · [libxml2](https://gitlab.gnome.org/GNOME/libxml2) · [mbedTLS](https://github.com/Mbed-TLS/mbedtls) · [MediaInfoLib](https://mediaarea.net/MediaInfo) — Upstream dependencies in the build chain
- [smb_connect](https://github.com/ikanamori/smb_connect) — SMB client
- [mediainfoAndroid](https://github.com/marlboro-advance/mediainfoAndroid) — Android bindings for MediaInfoLib

### 2. Reference projects

The design and implementation ideas of the following projects were referenced during development:

- [Kazumi](https://github.com/Predidit/Kazumi)
- [mpvRx](https://github.com/Riteshp2001/mpvRx)
- [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Bili23-Downloader](https://github.com/ScottSloan/Bili23-Downloader) — device fingerprint and WBI signing algorithm

### 3. Icon assets

- [InxLocker](https://github.com/Chimioo/InxLocker) — App icon, extracted with AI and redrawn for this app
- [Material Symbols](https://fonts.google.com/icons) — Google icons
- [Flutter Icons](https://api.flutter.dev/flutter/material/Icons-class.html) — Flutter's built-in icons

### 4. Other dependencies

- [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md) — Dependency and license list

---

## License

This project is open source under the **[GNU General Public License v3.0](../LICENSE)**:

- You are free to use, modify and distribute the code of this project;
- **Any derivative distribution must be open sourced under the same license**, must provide the complete corresponding source code, and must retain the original author's copyright notice.

The list of third-party components and their licenses is in [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md); the full text of every open-source license is also available in the app under "Settings → About → Licenses".
