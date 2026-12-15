import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/device_decoder.dart';
import 'package:moumou/pages/settings/decoder_detail_page.dart';
import 'package:moumou/services/build_info_service.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/media_runtime_versions.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 设备硬件与编解码能力检测页（工作.md 迁移功能）。
///
/// 展示信息（对齐参考项目 mpvRx 的设备/系统信息）：
/// 1. **软件版本**：App 版本与 MPV / FFmpeg / libplacebo 运行时版本；
/// 2. **系统规格**：品牌、设备代号、CPU ABI / 核心数、内存、OpenGL ES、
///    mpv 渲染后端、Vulkan、GPU 渲染器、主板与内核；
/// 3. **屏幕 HDR 能力**：HDR10 / HDR10+ / HLG / 杜比视界；
/// 4. **关键视频编码器**：H.264/H.265/AV1/VP9/杜比视界的硬解/软解支持；
/// 5. **系统解码器清单**：全部硬解/软解解码器（筛选胶囊两行布局——
///   第一行 音频/硬解/软解/视频 等宽均分，第二行「全部」独占整行对齐）。
///
/// 数据一次从原生读取（[DeviceServices.getDeviceCapabilities]），
/// 页面内做筛选/搜索，无二次跨进程调用。
class DeviceInfoPage extends StatefulWidget {
  /// 测试注入：默认走 [MediaRuntimeVersions.load]（真机从 libmpv 读取版本）。
  final Future<MediaRuntimeVersions> Function()? runtimeVersionsLoader;

  const DeviceInfoPage({super.key, this.runtimeVersionsLoader});

  @override
  State<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends State<DeviceInfoPage> {
  bool _loading = true;

  /// 原生通道读失败（**只存状态，不存文案**）：错误文案在 build 里用 l10n 取。
  ///
  /// 不能在 [_load] 里取 `AppLocalizations.of(context)`——[_load] 是从
  /// `initState` 调的，而 initState 期间查 InheritedWidget 是非法的（会断言失败、
  /// 页面永远停在 loading，测试里表现为 `pumpAndSettle` 超时）。
  bool _failed = false;

  String _manufacturer = '';
  String _model = '';
  String _brand = '';
  String _device = '';
  String _release = '';
  int _sdkInt = 0;
  List<String> _supportedAbis = const [];
  int _cores = 0;
  int _ramBytes = 0;
  String _glEsVersion = '';
  String _vulkan = '';
  String _gpuRenderer = '';
  String _board = '';
  String _kernel = '';
  BuildInfo? _buildInfo;
  MediaRuntimeVersions? _runtimeVersions;
  List<String> _hdrTypes = const [];

  final List<_KeyCodec> _keyCodecs = [];
  final List<DeviceDecoderEntry> _decoders = [];

  _DecoderFilter _filter = _DecoderFilter.all;
  String _query = '';

  // ── 筛选结果缓存（P2-38）──────────────────────────────────────────
  // 原来 `_filtered` 每次调用都 `where().toList()` 全量过一遍，而它一帧内会被调用
  // 两次（清单 + 空态判断），搜索框每击键又整页 rebuild → O(n) × 每击键。
  // 这里按「查询词 + 筛选档」缓存：输入没变直接复用（解码器清单几百条）。
  List<DeviceDecoderEntry>? _filteredCache;
  String? _filteredCacheQuery;
  _DecoderFilter? _filteredCacheFilter;

  @override
  void initState() {
    super.initState();
    _load();
    _loadBuildInfo();
    _loadRuntimeVersions();
  }

  Future<void> _loadBuildInfo() async {
    BuildInfo info;
    try {
      info = await BuildInfo.load();
    } catch (_) {
      info = const BuildInfo();
    }
    if (!mounted) return;
    setState(() => _buildInfo = info);
  }

  Future<void> _loadRuntimeVersions() async {
    final loader = widget.runtimeVersionsLoader ?? MediaRuntimeVersions.load;
    MediaRuntimeVersions versions;
    try {
      versions = await loader();
    } catch (_) {
      versions = const MediaRuntimeVersions();
    }
    if (!mounted) return;
    setState(() => _runtimeVersions = versions);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final caps = await DeviceServices.getDeviceCapabilities();
    if (!mounted) return;
    if (caps == null) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    setState(() {
      _loading = false;
      final device = caps['device'];
      if (device is Map) {
        _manufacturer = _stringOf(device['manufacturer']);
        _model = _stringOf(device['model']);
        _brand = _stringOf(device['brand']);
        _device = _stringOf(device['device']);
        _release = _stringOf(device['release']);
        _sdkInt = int.tryParse(_stringOf(device['sdkInt'])) ?? 0;
        final abis = device['supportedAbis'];
        _supportedAbis = abis is List
            ? [
                for (final a in abis)
                  if (a is String) a,
              ]
            : const [];
        _cores = _intOf(device['cores']);
        _ramBytes = _intOf(device['ramBytes']);
        _glEsVersion = _stringOf(device['glEsVersion']);
        _vulkan = _stringOf(device['vulkan']);
        _gpuRenderer = _stringOf(device['gpuRenderer']);
        _board = _stringOf(device['board']);
        _kernel = _stringOf(device['kernel']);
      }
      final hdr = caps['hdrCapabilities'];
      _hdrTypes = (hdr is List)
          ? [
              for (final h in hdr)
                if (h is String) h,
            ]
          : const [];

      _keyCodecs.clear();
      final key = caps['keyCodecs'];
      if (key is List) {
        for (final k in key) {
          if (k is Map) _keyCodecs.add(_KeyCodec.fromMap(k));
        }
      }

      _decoders.clear();
      final decoders = caps['decoders'];
      if (decoders is List) {
        for (final d in decoders) {
          if (d is Map) _decoders.add(DeviceDecoderEntry.fromMap(d));
        }
      }
      // 数据源变了：作废筛选缓存（键只覆盖 query/filter，覆盖不到 _decoders 内容）
      _filteredCache = null;
    });
  }

  List<DeviceDecoderEntry> get _filtered {
    // P2-38：缓存命中直接复用（同一查询词一帧内会被问两次；击键重建也不重复全量过滤）
    final cached = _filteredCache;
    if (cached != null &&
        _filteredCacheQuery == _query &&
        _filteredCacheFilter == _filter) {
      return cached;
    }
    final q = _query.trim().toLowerCase();
    final result = _decoders.where((d) {
      final matchFilter = switch (_filter) {
        _DecoderFilter.all => true,
        _DecoderFilter.hardware => d.isHardware,
        _DecoderFilter.software => !d.isHardware,
        _DecoderFilter.video => d.mediaType == 'video',
        _DecoderFilter.audio => d.mediaType == 'audio',
      };
      if (!matchFilter) return false;
      if (q.isEmpty) return true;
      return d.name.toLowerCase().contains(q) ||
          d.mimeType.toLowerCase().contains(q) ||
          d.formatName.toLowerCase().contains(q) ||
          d.profiles.any((p) => p.toLowerCase().contains(q));
    }).toList();
    _filteredCache = result;
    _filteredCacheQuery = _query;
    _filteredCacheFilter = _filter;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsDeviceInfo)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _failed
          ? _errorView(scheme)
          // CustomScrollView：卡片区 + 解码器清单表头是固定几块，清单本体走
          // SliverList 懒构建（P2-38）
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  sliver: SliverList.list(
                    children: [
                      _deviceCard(scheme),
                      const SizedBox(height: 16),
                      _softwareVersionsSection(),
                      const SizedBox(height: 16),
                      _systemSpecsSection(),
                      const SizedBox(height: 16),
                      _hdrCard(scheme),
                      const SizedBox(height: 16),
                      _keyCodecCard(scheme),
                      const SizedBox(height: 16),
                      _decoderListBody(scheme),
                    ],
                  ),
                ),
                // 清单本体：懒构建（只 build 可见项），左右内边距沿用页面 12
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  sliver: _decoderListSliver(scheme),
                ),
              ],
            ),
    );
  }

  Widget _errorView(ColorScheme scheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MaterialSymbolIcon(
            MaterialSymbol.error,
            size: 48,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).settingsDeviceCapabilityError,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _load,
            child: Text(AppLocalizations.of(context).commonRetry),
          ),
        ],
      ),
    );
  }

  Widget _deviceCard(ColorScheme scheme) {
    final l10n = AppLocalizations.of(context);
    final deviceName =
        '${_manufacturer.isNotEmpty ? '$_manufacturer ' : ''}$_model';
    final name = deviceName.trim().isEmpty
        ? l10n.settingsDeviceUnknown
        : deviceName.trim();
    final release = _release.trim();
    final androidLabel = release.isEmpty ? null : 'Android $release';
    final apiLabel = _sdkInt > 0 ? 'API $_sdkInt' : null;
    return SettingsCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: MaterialSymbolIcon(
                MaterialSymbol.smartphone,
                size: 28,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  if (androidLabel != null || apiLabel != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (androidLabel != null)
                          _metaChip(
                            androidLabel,
                            background: scheme.secondaryContainer,
                            foreground: scheme.onSecondaryContainer,
                          ),
                        if (apiLabel != null)
                          _metaChip(
                            apiLabel,
                            background: scheme.surfaceContainerHighest,
                            foreground: scheme.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaChip(
    String label, {
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }

  /// 本内核的编译期渲染后端能力（与 mpvRx 的 `mpv Renderer Build` 对应）。
  static const String _mpvRendererBackend = 'OpenGL + Vulkan';

  Widget _softwareVersionsSection() {
    final l10n = AppLocalizations.of(context);
    final versions = _runtimeVersions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroupTitle(title: l10n.settingsDeviceGroupSoftware),
        SettingsTileGroup(
          children: [
            _specRow(l10n.settingsDeviceAppVersion, _appVersionText()),
            _specRow(l10n.settingsDeviceMpvVersion, _dash(versions?.mpv)),
            _specRow(l10n.settingsDeviceFfmpegVersion, _dash(versions?.ffmpeg)),
            _specRow(
              l10n.settingsDeviceLibplaceboVersion,
              _dash(versions?.libplacebo),
            ),
          ],
        ),
      ],
    );
  }

  Widget _systemSpecsSection() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroupTitle(title: l10n.settingsDeviceGroupSystem),
        SettingsTileGroup(
          children: [
            _specRow(l10n.settingsDeviceBrand, _dash(_brand)),
            _specRow(l10n.settingsDeviceCodename, _dash(_device)),
            _specRow(
              l10n.settingsDeviceCpuAbi,
              _dash(_supportedAbis.join(', ')),
            ),
            _specRow(
              l10n.settingsDeviceCpuCores,
              _cores > 0 ? '$_cores' : '—',
            ),
            _specRow(
              l10n.settingsDeviceRam,
              _ramBytes > 0 ? formatFileSize(_ramBytes) : '—',
            ),
            _specRow(l10n.settingsDeviceOpenGlEs, _dash(_glEsVersion)),
            _specRow(l10n.settingsDeviceMpvRendererBuild, _mpvRendererBackend),
            _specRow(l10n.settingsDeviceVulkan, _dash(_vulkan)),
            _specRow(l10n.settingsDeviceGpuRenderer, _dash(_gpuRenderer)),
            _specRow(l10n.settingsDeviceBoard, _dash(_board)),
            _specRow(l10n.settingsDeviceKernel, _dash(_kernel)),
          ],
        ),
      ],
    );
  }

  /// 设备信息页的「标签 + 值」行（标签在左、值在右）。
  Widget _specRow(String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  String _appVersionText() {
    final info = _buildInfo;
    if (info == null || !info.hasVersion) return '—';
    return info.hasRevision
        ? '${info.versionLabel} (${info.revisionLabel})'
        : info.versionLabel;
  }

  static String _dash(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? '—' : text;
  }

  static String _stringOf(Object? value) =>
      value == null ? '' : value.toString();

  static int _intOf(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Widget _hdrCard(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsGroupTitle(
          title: AppLocalizations.of(context).settingsDeviceHdrCapability,
        ),
        SettingsCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _hdrTypes.isEmpty
                ? Text(
                    AppLocalizations.of(context).settingsDeviceHdrUnsupported,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final h in _hdrTypes) _tagChip(scheme, h, hl: true),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _keyCodecCard(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsGroupTitle(
          title: AppLocalizations.of(context).settingsDeviceKeyVideoEncoders,
        ),
        SettingsTileGroup(
          children: [
            for (final k in _keyCodecs) _keyCodecTile(scheme, k),
          ],
        ),
      ],
    );
  }

  Widget _keyCodecTile(ColorScheme scheme, _KeyCodec k) {
    final l10n = AppLocalizations.of(context);
    final String label;
    final Color color;
    if (k.hasHardware) {
      label = l10n.decodeModeHwCopy;
      color = scheme.primary;
    } else if (k.hasSoftware) {
      label = l10n.decodeModeSw;
      color = scheme.tertiary;
    } else {
      label = l10n.settingsDeviceUnsupported;
      color = scheme.error;
    }
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: MaterialSymbolIcon(
          MaterialSymbol.videocam,
          size: 22,
          color: color,
        ),
      ),
      title: Text(
        k.formatName,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        k.decoderName?.isNotEmpty == true
            ? '${k.decoderName} · ${k.maxResolution ?? '—'}'
            : (k.maxResolution ?? '—'),
        style: const TextStyle(fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (k.isHdrSupported)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'HDR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: k.hasHardware
                    ? scheme.onPrimary
                    : k.hasSoftware
                    ? scheme.onTertiary
                    : scheme.onError,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 解码器清单**表头**（标题徽标 + 搜索框 + 筛选胶囊）：固定几行，随页面
  /// `SliverList.list` 的常规 children 一起构建（P2-38）。
  Widget _decoderListBody(ColorScheme scheme) {
    final hwCount = _decoders.where((d) => d.isHardware).length;
    final swCount = _decoders.length - hwCount;
    final videoCount = _decoders.where((d) => d.mediaType == 'video').length;
    final audioCount = _decoders.where((d) => d.mediaType == 'audio').length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SettingsGroupTitle(
              title: AppLocalizations.of(context).settingsDeviceDecoderList,
            ),
            Text(
              AppLocalizations.of(context).settingsDeviceDecoderSummary(
                hwCount,
                swCount,
                videoCount,
                audioCount,
              ),
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        SettingsCard(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 搜索
                TextField(
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(
                      context,
                    ).settingsDeviceSearchHint,
                    prefixIcon: const MaterialSymbolIcon(
                      MaterialSymbol.search,
                      size: 20,
                    ),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 12),
                // 筛选胶囊（两行布局：第一行 音频/硬解/软解/视频 等宽均分，
                // 第二行「全部」独占整行，宽度与第一行四个胶囊总长对齐）
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _filterChip(
                            scheme,
                            _DecoderFilter.audio,
                            AppLocalizations.of(context).playerActionAudio,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _filterChip(
                            scheme,
                            _DecoderFilter.hardware,
                            AppLocalizations.of(context).decodeModeHwCopy,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _filterChip(
                            scheme,
                            _DecoderFilter.software,
                            AppLocalizations.of(context).decodeModeSw,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _filterChip(
                            scheme,
                            _DecoderFilter.video,
                            AppLocalizations.of(context).commonVideo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: _filterChip(
                        scheme,
                        _DecoderFilter.all,
                        AppLocalizations.of(context).commonAll,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 解码器清单**本体**（懒构建 sliver，P2-38）：空态用 `SliverToBoxAdapter`，
  /// 有数据走 [SliverList.builder]——只构建可见项，不再一次性 `for` 全量构建
  /// （解码器清单几百条，原来是整页每击键都重建全部 tile）。
  Widget _decoderListSliver(ColorScheme scheme) {
    final filtered = _filtered;
    if (filtered.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              AppLocalizations.of(context).settingsDeviceNoMatchingDecoder,
              style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: filtered.length,
      itemBuilder: (context, i) => _decoderTile(scheme, filtered[i]),
    );
  }

  Widget _decoderTile(ColorScheme scheme, DeviceDecoderEntry d) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openDecoderDetail(d),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: (d.isHardware ? scheme.primary : scheme.tertiary)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: MaterialSymbolIcon(
                d.mediaType == 'video'
                    ? MaterialSymbol.videocam
                    : MaterialSymbol.audiotrack,
                size: 16,
                color: d.isHardware ? scheme.primary : scheme.tertiary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          d.formatName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (d.isHardware
                              ? scheme.primaryContainer
                              : scheme.tertiaryContainer),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          d.isHardware ? 'HW' : 'SW',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: d.isHardware
                                ? scheme.onPrimaryContainer
                                : scheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    d.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                      fontFamily: 'monospace',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (d.maxResolution.isNotEmpty ||
                      d.maxChannels > 0 ||
                      d.profiles.isNotEmpty)
                    Text(
                      [
                        if (d.maxResolution.isNotEmpty) d.maxResolution,
                        if (d.maxChannels > 0)
                          AppLocalizations.of(
                            context,
                          ).settingsDeviceChannels(d.maxChannels),
                        if (d.profiles.isNotEmpty) d.profiles.join(' / '),
                        if (d.isHdrSupported) 'HDR',
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            MaterialSymbolIcon(
              MaterialSymbol.chevronRight,
              size: 20,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  void _openDecoderDetail(DeviceDecoderEntry d) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => DecoderDetailPage(decoder: d)));
  }

  Widget _filterChip(ColorScheme scheme, _DecoderFilter f, String label) {
    final selected = _filter == f;
    return ChoiceChip(
      label: SizedBox(
        width: double.infinity,
        child: Text(label, textAlign: TextAlign.center, softWrap: false),
      ),
      selected: selected,
      onSelected: (_) => setState(() => _filter = f),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
      ),
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerHighest,
      side: BorderSide(
        color: selected
            ? scheme.primaryContainer
            : scheme.outlineVariant.withValues(alpha: 0.4),
      ),
      shape: const StadiumBorder(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _tagChip(ColorScheme scheme, String text, {bool hl = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: hl ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: hl ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

enum _DecoderFilter { all, hardware, software, video, audio }

class _KeyCodec {
  final String formatName;
  final String mimeType;
  final bool hasHardware;
  final bool hasSoftware;
  final String? decoderName;
  final String? maxResolution;
  final bool isHdrSupported;

  _KeyCodec({
    required this.formatName,
    required this.mimeType,
    required this.hasHardware,
    required this.hasSoftware,
    this.decoderName,
    this.maxResolution,
    this.isHdrSupported = false,
  });

  factory _KeyCodec.fromMap(Map<dynamic, dynamic> m) => _KeyCodec(
    formatName: (m['formatName'] as String?) ?? '',
    mimeType: (m['mimeType'] as String?) ?? '',
    hasHardware: (m['hasHardware'] as bool?) ?? false,
    hasSoftware: (m['hasSoftware'] as bool?) ?? false,
    decoderName: m['decoderName'] as String?,
    maxResolution: m['maxResolution'] as String?,
    isHdrSupported: (m['isHdrSupported'] as bool?) ?? false,
  );
}
