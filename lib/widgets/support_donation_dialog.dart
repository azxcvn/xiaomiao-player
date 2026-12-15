import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:saver_gallery/saver_gallery.dart';

/// 微信收款码资源（640×640，裁去原海报边缘，白底保留扫码留白）
const String _wechatQrAsset = 'assets/support/wechat_pay_qr.png';

/// 支付宝收款码资源（640×640，裁去原海报边缘，白底保留扫码留白）
const String _alipayQrAsset = 'assets/support/alipay_pay_qr.png';

/// 收款码保存到相册时的相册名（与截图、B 站登录二维码一致）。
const String _albumName = '小喵Player';

/// 显示「请我喝咖啡」弹窗：微信 / 支付宝收款码并排，各自可保存到相册。
Future<void> showSupportDonationDialog(BuildContext context) {
  return showAppDialog<void>(
    context: context,
    builder: (_) => const SupportDonationDialog(),
  );
}

/// 捐赠弹窗。
///
/// 只展示与保存收款码，不做任何解锁、去广告之类的功能交换；
/// 二维码本身就是资源文件字节，保存时不重新绘制，避免二次压缩。
class SupportDonationDialog extends StatelessWidget {
  const SupportDonationDialog({super.key});

  Future<void> _saveQr(
    BuildContext context, {
    required String assetPath,
    required String fileName,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final result = await SaverGallery.saveImage(
        bytes,
        fileName: '${fileName}_${DateTime.now().millisecondsSinceEpoch}.png',
        albumPath: _albumName,
        skipIfExists: false,
      );
      message = result.isSuccess
          ? l10n.settingsSupportSaved
          : l10n.commonSaveFailedWith('${result.errorMessage}');
    } catch (e) {
      message = l10n.commonSaveFailedWith('$e');
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      title: Row(
        children: [
          MaterialSymbolIcon(
            MaterialSymbol.coffee,
            size: 22,
            color: scheme.onSurface,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.settingsSupportCoffee)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsSupportDialogNote,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _QrCard(
                    label: l10n.settingsSupportWechat,
                    assetPath: _wechatQrAsset,
                    onSave: () => _saveQr(
                      context,
                      assetPath: _wechatQrAsset,
                      fileName: 'moumou_wechat_pay_qr',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QrCard(
                    label: l10n.settingsSupportAlipay,
                    assetPath: _alipayQrAsset,
                    onSave: () => _saveQr(
                      context,
                      assetPath: _alipayQrAsset,
                      fileName: 'moumou_alipay_pay_qr',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const _AntiCounterfeitNote(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.settingsSupportClose),
        ),
      ],
    );
  }
}

/// 防伪提示：核对支付页头像与二维码中心一致，收款人姓名末位为「黔」。
class _AntiCounterfeitNote extends StatelessWidget {
  const _AntiCounterfeitNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MaterialSymbolIcon(
            MaterialSymbol.verified,
            size: 18,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsSupportAntiCounterfeitTitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.settingsSupportAntiCounterfeitDesc,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 单张收款码卡片：平台名 + 二维码 + 保存按钮。
class _QrCard extends StatelessWidget {
  final String label;
  final String assetPath;
  final VoidCallback onSave;

  const _QrCard({
    required this.label,
    required this.assetPath,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          const SizedBox(height: 2),
          TextButton.icon(
            onPressed: onSave,
            icon: MaterialSymbolIcon(MaterialSymbol.save, size: 18),
            label: Text(l10n.settingsSupportSave),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
