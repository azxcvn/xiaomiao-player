import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/update_info.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/update/update_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/update_download.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:url_launcher/url_launcher.dart';

/// 更新弹窗动作（底部三按钮）
enum _UpdateAction { ignore, remindLater, update }

/// 下载方式（主 / 备用下载站）
enum _DownloadSource { primary, backup }

/// 分包弹窗里「走了非分包出口」的结果标记（点「其他下载方式」/「下载方式设置」）。
class _OtherWaysToken {
  const _OtherWaysToken();
}

/// 同上：点「下载方式设置」
class _ChangeChannelToken {
  const _ChangeChannelToken();
}

/// 显示更新弹窗（工作.md：更新功能）。
///
/// 布局：固定尺寸弹窗，标题 + 可滚动 Markdown 更新内容 + 底部三按钮
/// （忽略本版本 / 稍后提醒 / 立即更新）。点「立即更新」：
/// - Release 里有可分包的资产 → 弹三分包（64 位 / 32 位 / 模拟器），
///   选中后再选下载通道（镜像 / 直连 / 自定义），最后交给浏览器直接下载；
/// - 没有资产 → 回落原来的「主 / 备用下载站」（在线文档）。
///
/// [deviceAbi] 与 [onOpenUrl] 仅测试注入（生产走原生通道与 url_launcher）。
Future<void> showUpdateDialog(
  BuildContext context, {
  required UpdateInfo info,
  required UpdateSettings settings,
  String? deviceAbi,
  Future<void> Function(Uri uri)? onOpenUrl,
}) async {
  final action = await showAppDialog<_UpdateAction>(
    context: context,
    builder: (_) => UpdateDialog(info: info),
  );
  if (action == null) return;
  if (!context.mounted) return;
  switch (action) {
    case _UpdateAction.ignore:
      await settings.ignoreVersion(info.version);
      break;
    case _UpdateAction.update:
      await _startUpdate(
        context,
        info: info,
        settings: settings,
        deviceAbi: deviceAbi,
        onOpenUrl: onOpenUrl,
      );
      break;
    case _UpdateAction.remindLater:
      break;
  }
}

/// 「立即更新」后的主流程：分包 → 通道 → 打开浏览器。
Future<void> _startUpdate(
  BuildContext context, {
  required UpdateInfo info,
  required UpdateSettings settings,
  String? deviceAbi,
  Future<void> Function(Uri uri)? onOpenUrl,
}) async {
  final assets = _pickAllAssets(info.assets);
  if (assets.isEmpty) {
    // 本版本没挂分包资产：回落到在线文档（主 / 备用下载站）
    await _chooseDownloadSource(context, info, onOpenUrl);
    return;
  }
  final abi = deviceAbi ?? await DeviceServices.getPrimaryAbi();
  if (!context.mounted) return;
  final recommended = slotFromAbiString(abi);
  // 「下载方式设置」改完回到分包列表继续选，不用重新点「立即更新」
  late UpdateAsset asset;
  while (true) {
    final picked = await showAppDialog<Object>(
      context: context,
      builder: (_) => _UpdateAssetDialog(
        assets: assets,
        recommended: recommended,
        channelRemembered: settings.hasPreferredChannel,
      ),
    );
    if (picked == null || !context.mounted) return;
    if (picked is _OtherWaysToken) {
      await _chooseDownloadSource(context, info, onOpenUrl);
      return;
    }
    if (picked is _ChangeChannelToken) {
      await _editChannel(context, settings);
      if (!context.mounted) return;
      continue;
    }
    if (picked is UpdateAbiSlot && assets[picked] != null) {
      asset = assets[picked]!;
      break;
    }
    return;
  }

  // 记住过通道：不再询问，直接开浏览器
  if (settings.hasPreferredChannel) {
    await _openAsset(
      context,
      asset: asset,
      channel: settings.preferredChannel,
      prefix: settings.mirrorPrefix,
      onOpenUrl: onOpenUrl,
    );
    return;
  }

  final choice = await showAppDialog<_ChannelChoice>(
    context: context,
    builder: (_) => _DownloadChannelDialog(initialPrefix: settings.mirrorPrefix),
  );
  if (choice == null || !context.mounted) return;
  // 自定义前缀本身是设置项：不管记不记住通道都落盘
  if (choice.channel == UpdateSettings.channelCustom) {
    await settings.setMirrorPrefix(choice.prefix);
  }
  if (choice.remember) {
    await settings.setPreferredChannel(choice.channel);
  }
  if (!context.mounted) return;
  await _openAsset(
    context,
    asset: asset,
    channel: choice.channel,
    prefix: choice.prefix,
    onOpenUrl: onOpenUrl,
  );
}

/// 单独改下载通道（分包弹窗底部的「下载方式设置」）：不下载，只落盘选择。
Future<void> _editChannel(
  BuildContext context,
  UpdateSettings settings,
) async {
  final choice = await showAppDialog<_ChannelChoice>(
    context: context,
    builder: (_) => _DownloadChannelDialog(initialPrefix: settings.mirrorPrefix),
  );
  if (choice == null) return;
  if (choice.channel == UpdateSettings.channelCustom) {
    await settings.setMirrorPrefix(choice.prefix);
  }
  if (choice.remember) {
    await settings.setPreferredChannel(choice.channel);
  } else {
    await settings.clearPreferredChannel();
  }
}

/// 三个槽位 → 资产映射（缺的那个不放进来，UI 显示「本版本未提供」）。
Map<UpdateAbiSlot, UpdateAsset> _pickAllAssets(List<UpdateAsset> assets) {
  final map = <UpdateAbiSlot, UpdateAsset>{};
  for (final slot in UpdateAbiSlot.values) {
    final asset = pickAsset(assets, slot);
    if (asset != null) map[slot] = asset;
  }
  return map;
}

/// 按通道拼出最终链接并交给浏览器（`Content-Disposition: attachment` → 直接下载）。
Future<void> _openAsset(
  BuildContext context, {
  required UpdateAsset asset,
  required String channel,
  required String prefix,
  Future<void> Function(Uri uri)? onOpenUrl,
}) async {
  final l10n = AppLocalizations.of(context);
  final url = channel == UpdateSettings.channelDirect
      ? asset.url
      : applyMirrorPrefix(asset.url, prefix);
  final uri = Uri.tryParse(url);
  if (uri == null) {
    _toast(context, l10n.updateOpenLinkFailed(l10n.updateInstallPackage));
    return;
  }
  if (onOpenUrl != null) {
    await onOpenUrl(uri);
    return;
  }
  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      _toast(context, l10n.updateOpenLinkFailed(l10n.updateInstallPackage));
    }
  } catch (_) {
    if (context.mounted) {
      _toast(context, l10n.updateOpenLinkFailed(l10n.updateInstallPackage));
    }
  }
}

/// 「立即更新」兜底子菜单：选择主 / 备用下载站（在线文档）
Future<void> _chooseDownloadSource(
  BuildContext context,
  UpdateInfo info,
  Future<void> Function(Uri uri)? onOpenUrl,
) async {
  final source = await showAppDialog<_DownloadSource>(
    context: context,
    builder: (_) => _DownloadSourceDialog(info: info),
  );
  if (source == null || !context.mounted) return;
  _openDownloadSource(context, source, info, onOpenUrl);
}

/// 打开下载站链接（待接入时 Toast 提示）
Future<void> _openDownloadSource(
  BuildContext context,
  _DownloadSource source,
  UpdateInfo info,
  Future<void> Function(Uri uri)? onOpenUrl,
) async {
  final l10n = AppLocalizations.of(context);
  final isPrimary = source == _DownloadSource.primary;
  final url = isPrimary ? info.primaryDownloadUrl : info.backupDownloadUrl;
  final label = isPrimary ? l10n.updatePrimarySource : l10n.updateBackupSource;
  if (url.isEmpty) {
    _toast(context, l10n.updateLinkPending(label));
    return;
  }
  final uri = Uri.tryParse(url);
  if (uri == null) {
    _toast(context, l10n.updateOpenLinkFailed(label));
    return;
  }
  if (onOpenUrl != null) {
    await onOpenUrl(uri);
    return;
  }
  final canOpen = await canLaunchUrl(uri);
  if (!context.mounted) return;
  if (canOpen) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    _toast(context, l10n.updateOpenLinkFailed(label));
  }
}

/// 打开 Markdown 正文里的链接（外部浏览器）。
///
/// 正文链接不是主流程：解析不出 URL / 系统没有可处理的应用时**静默返回**，
/// 不弹错误打断用户看更新说明。
Future<void> _openMarkdownLink(
  String href, {
  Future<void> Function(Uri uri)? override,
}) async {
  final uri = Uri.tryParse(href.trim());
  if (uri == null) return;
  if (override != null) {
    await override(uri);
    return;
  }
  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (_) {
    // 平台无对应应用 / 通道异常：忽略
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// 体积文案（`26.7 MB`）；未知返回空串，不显示 0 B。
String _formatSize(int bytes) {
  if (bytes <= 0) return '';
  return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}

/// 更新弹窗内容：固定尺寸 + 可滚动 Markdown + 三按钮。
class UpdateDialog extends StatelessWidget {
  const UpdateDialog({super.key, required this.info, this.onOpenLink});

  final UpdateInfo info;

  /// 打开正文链接的实现（测试注入，避免真实 url_launcher 平台通道）；
  /// 默认外部浏览器打开。
  final Future<void> Function(Uri uri)? onOpenLink;

  /// 忽略本版本按钮（测试定位用）
  static const ignoreButtonKey = Key('updateIgnoreButton');

  /// 稍后提醒按钮（测试定位用）
  static const remindButtonKey = Key('updateRemindButton');

  /// 立即更新按钮（测试定位用）
  static const updateButtonKey = Key('updateUpdateButton');

  /// 分包：64 位（测试定位用）
  static const assetArm64Key = Key('updateAssetArm64');

  /// 分包：32 位（测试定位用）
  static const assetArmv7Key = Key('updateAssetArmv7');

  /// 分包：模拟器（测试定位用）
  static const assetX86Key = Key('updateAssetX86');

  /// 分包弹窗底部「其他下载方式」（测试定位用）
  static const otherWaysKey = Key('updateOtherWays');

  /// 分包弹窗底部「下载方式设置」（测试定位用）
  static const channelSettingsKey = Key('updateChannelSettings');

  /// 通道：镜像加速（测试定位用）
  static const channelMirrorKey = Key('updateChannelMirror');

  /// 通道：直连 GitHub（测试定位用）
  static const channelDirectKey = Key('updateChannelDirect');

  /// 通道：自定义加速（测试定位用）
  static const channelCustomKey = Key('updateChannelCustom');

  /// 通道：「记住我的选择」（测试定位用）
  static const channelRememberKey = Key('updateChannelRemember');

  /// 通道：确认下载（测试定位用）
  static const channelConfirmKey = Key('updateChannelConfirm');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final markdownStyle = MarkdownStyleSheet.fromTheme(Theme.of(context))
        .copyWith(
          p: TextStyle(fontSize: 14, height: 1.6, color: scheme.onSurface),
          h2: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
          h3: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
          listBullet: TextStyle(fontSize: 14, color: scheme.onSurface),
          blockquoteDecoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
          ),
          blockquotePadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        );
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 标题
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                l10n.updateNewVersion(info.version),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            // Markdown 更新内容（可滚动，按钮固定在外）
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: MarkdownBody(
                  data: info.body.isEmpty ? l10n.updateNoNotes : info.body,
                  styleSheet: markdownStyle,
                  // ⚠️ 不传 onTapLink 时 flutter_markdown_plus 只把链接渲染成高亮文本，
                  // 点上去毫无反应（P3）：更新说明里带 release / 下载页链接是常态。
                  onTapLink: (text, href, title) {
                    if (href == null || href.isEmpty) return;
                    _openMarkdownLink(href, override: onOpenLink);
                  },
                ),
              ),
            ),
            const Divider(height: 1),
            // 底部三按钮：忽略 / 稍后提醒 / 立即更新
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      key: UpdateDialog.ignoreButtonKey,
                      onPressed: () =>
                          Navigator.of(context).pop(_UpdateAction.ignore),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.updateIgnore),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextButton(
                      key: UpdateDialog.remindButtonKey,
                      onPressed: () =>
                          Navigator.of(context).pop(_UpdateAction.remindLater),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.updateLater),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton(
                      key: UpdateDialog.updateButtonKey,
                      onPressed: () =>
                          Navigator.of(context).pop(_UpdateAction.update),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.updateNow),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 分包选择弹窗：64 位 / 32 位 / 模拟器，本机 ABI 那项标「推荐」。
///
/// 弹窗本身不下载，只 `pop` 出选择结果（[UpdateAbiSlot] 或出路标记）。
class _UpdateAssetDialog extends StatelessWidget {
  const _UpdateAssetDialog({
    required this.assets,
    required this.recommended,
    required this.channelRemembered,
  });

  final Map<UpdateAbiSlot, UpdateAsset> assets;

  /// 本机 ABI 对应的槽位（null = 认不出，不标推荐）
  final UpdateAbiSlot? recommended;

  /// 是否已记住下载通道（是则显示「下载方式设置」入口，供改回去）
  final bool channelRemembered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // 推荐项排第一，其余按槽位固定顺序
    final order = <UpdateAbiSlot>[
      if (recommended != null && assets.containsKey(recommended)) recommended!,
      ...UpdateAbiSlot.values.where((s) => s != recommended),
    ];
    return AlertDialog(
      title: Text(l10n.updateChooseAsset),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final slot in order) _tile(context, slot),
            const SizedBox(height: 4),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  TextButton(
                    key: UpdateDialog.otherWaysKey,
                    onPressed: () =>
                        Navigator.of(context).pop(const _OtherWaysToken()),
                    child: Text(
                      l10n.updateOtherWays,
                      style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                    ),
                  ),
                  if (channelRemembered)
                    TextButton(
                      key: UpdateDialog.channelSettingsKey,
                      onPressed: () =>
                          Navigator.of(context).pop(const _ChangeChannelToken()),
                      child: Text(
                        l10n.updateChannelSettings,
                        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, UpdateAbiSlot slot) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final asset = assets[slot];
    final isRecommended = recommended == slot;
    final (title, hint, icon, key) = switch (slot) {
      UpdateAbiSlot.arm64 => (
        l10n.updateAssetArm64,
        l10n.updateAssetArm64Hint,
        MaterialSymbol.phoneAndroid,
        UpdateDialog.assetArm64Key,
      ),
      UpdateAbiSlot.armv7 => (
        l10n.updateAssetArmv7,
        l10n.updateAssetArmv7Hint,
        MaterialSymbol.devicesOther,
        UpdateDialog.assetArmv7Key,
      ),
      UpdateAbiSlot.x86 => (
        l10n.updateAssetX86,
        l10n.updateAssetX86Hint,
        MaterialSymbol.terminal,
        UpdateDialog.assetX86Key,
      ),
    };
    final sizeText = asset == null ? '' : _formatSize(asset.size);
    final subtitle = asset == null
        ? l10n.updateAssetUnavailable
        : (sizeText.isEmpty ? hint : '$hint · $sizeText');
    return ListTile(
      key: key,
      enabled: asset != null,
      leading: MaterialSymbolIcon(
        icon,
        color: asset == null ? scheme.onSurfaceVariant : scheme.primary,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          if (isRecommended && asset != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l10n.updateAssetRecommended,
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: asset == null
          ? null
          : const MaterialSymbolIcon(MaterialSymbol.openInNew, size: 18),
      onTap: asset == null ? null : () => Navigator.of(context).pop(slot),
    );
  }
}

/// 下载方式选择结果
class _ChannelChoice {
  const _ChannelChoice({
    required this.channel,
    required this.prefix,
    required this.remember,
  });

  /// 见 [UpdateSettings.channelMirror] / [UpdateSettings.channelDirect] / [UpdateSettings.channelCustom]
  final String channel;

  /// 自定义加速前缀（镜像 / 直连时无意义，原样带回）
  final String prefix;

  /// 是否记住本次选择
  final bool remember;
}

/// 下载方式弹窗：镜像加速 / 直连 GitHub / 自定义加速网址 + 记住选择。
class _DownloadChannelDialog extends StatefulWidget {
  const _DownloadChannelDialog({required this.initialPrefix});

  final String initialPrefix;

  @override
  State<_DownloadChannelDialog> createState() => _DownloadChannelDialogState();
}

class _DownloadChannelDialogState extends State<_DownloadChannelDialog> {
  late String _channel = UpdateSettings.channelMirror;
  late final TextEditingController _prefixController = TextEditingController(
    text: widget.initialPrefix,
  );
  bool _remember = false;

  @override
  void dispose() {
    _prefixController.dispose();
    super.dispose();
  }

  bool get _prefixValid => isValidMirrorPrefix(_prefixController.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.updateChannelTitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _option(
              context,
              key: UpdateDialog.channelMirrorKey,
              value: UpdateSettings.channelMirror,
              title: l10n.updateChannelMirror,
              subtitle: l10n.updateChannelMirrorHint,
              icon: MaterialSymbol.cloudDownload,
            ),
            _option(
              context,
              key: UpdateDialog.channelDirectKey,
              value: UpdateSettings.channelDirect,
              title: l10n.updateChannelDirect,
              subtitle: l10n.updateChannelDirectHint,
              icon: MaterialSymbol.link,
            ),
            _option(
              context,
              key: UpdateDialog.channelCustomKey,
              value: UpdateSettings.channelCustom,
              title: l10n.updateChannelCustom,
              subtitle: l10n.updateChannelCustomHint,
              icon: MaterialSymbol.tune,
            ),
            if (_channel == UpdateSettings.channelCustom)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: TextField(
                  controller: _prefixController,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: UpdateSettings.defaultMirrorPrefix,
                    errorText: _prefixValid ? null : l10n.updateChannelInvalid,
                  ),
                ),
              ),
            const Divider(height: 12),
            CheckboxListTile(
              key: UpdateDialog.channelRememberKey,
              value: _remember,
              onChanged: (v) => setState(() => _remember = v ?? false),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                l10n.updateChannelRemember,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l10n.updateBrowserTip,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: UpdateDialog.channelConfirmKey,
          onPressed: !_prefixValid
              ? null
              : () => Navigator.of(context).pop(
                  _ChannelChoice(
                    channel: _channel,
                    prefix: _channel == UpdateSettings.channelMirror
                        ? widget.initialPrefix
                        : _prefixController.text.trim(),
                    remember: _remember,
                  ),
                ),
          child: Text(l10n.updateChannelConfirm),
        ),
      ],
    );
  }

  Widget _option(
    BuildContext context, {
    required Key key,
    required String value,
    required String title,
    required String subtitle,
    required MaterialSymbol icon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _channel == value;
    return ListTile(
      key: key,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: MaterialSymbolIcon(
        selected
            ? MaterialSymbol.radioButtonChecked
            : MaterialSymbol.radioButtonUnchecked,
        size: 20,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Row(
        children: [
          MaterialSymbolIcon(
            icon,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      onTap: () => setState(() => _channel = value),
    );
  }
}

/// 下载方式子菜单（主 / 备用下载站）
class _DownloadSourceDialog extends StatelessWidget {
  const _DownloadSourceDialog({required this.info});

  final UpdateInfo info;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.updateChooseMethod),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sourceTile(
            context,
            icon: MaterialSymbol.cloudDownload,
            title: l10n.updatePrimarySource,
            url: info.primaryDownloadUrl,
            source: _DownloadSource.primary,
          ),
          _sourceTile(
            context,
            icon: MaterialSymbol.cloudQueue,
            title: l10n.updateBackupSource,
            url: info.backupDownloadUrl,
            source: _DownloadSource.backup,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
      ],
    );
  }

  Widget _sourceTile(
    BuildContext context, {
    required MaterialSymbol icon,
    required String title,
    required String url,
    required _DownloadSource source,
  }) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: MaterialSymbolIcon(icon, color: scheme.primary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        url.isEmpty ? l10n.updatePending : url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
      ),
      trailing: const MaterialSymbolIcon(MaterialSymbol.openInNew, size: 18),
      onTap: () => Navigator.of(context).pop(source),
    );
  }
}
