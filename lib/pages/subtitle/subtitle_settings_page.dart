import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/pages/subtitle/views/subtitle_settings_section.dart';
import 'package:moumou/services/subtitle/custom_subtitle_api.dart';
import 'package:moumou/services/subtitle/subtitle_source_settings.dart';

/// 字幕设置页：WYZIE API 密钥、字幕来源、字幕语言、首选格式、首选编码。
///
/// 由字幕下载页的「字幕设置」入口进入，五项设置集中在独立子页，避免把
/// 下载主页占得太长。
class SubtitleSettingsPage extends StatelessWidget {
  const SubtitleSettingsPage({super.key, this.customApi});

  /// 测试注入的自定义源客户端（不传则由设置页右下角速拨按钮自建）
  final CustomSubtitleApi? customApi;

  @override
  Widget build(BuildContext context) {
    final source = SubtitleSourceSettings.instance;
    return ListenableBuilder(
      listenable: source,
      builder: (context, _) {
        final custom = source.kind == SubtitleSourceKind.custom;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).playerSubtitleSettings),
          ),
          floatingActionButton: custom
              ? SubtitleCustomSourceFab(customApi: customApi)
              : null,
          body: ListView(
            padding: EdgeInsets.fromLTRB(12, 8, 12, custom ? 96 : 24),
            children: const [SubtitleSettingsSection()],
          ),
        );
      },
    );
  }
}
