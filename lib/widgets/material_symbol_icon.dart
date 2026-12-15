import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Material Symbols（Rounded、Filled）图标名。
///
/// 每个值对应 `assets/icons/material_<name>_rounded_filled.svg`，
/// 由 Google Fonts 的 Material Symbols 固定版本导出（Apache License 2.0，
/// 见 `assets/icons/LICENSE-Material-Symbols.txt`）。
enum MaterialSymbol {
  accountCircle('account_circle'),
  add('add'),
  addCircle('add_circle'),
  adsClick('ads_click'),
  allInclusive('all_inclusive'),
  animation('animation'),
  arrowBack('arrow_back'),
  arrowUpward('arrow_upward'),
  article('article'),
  audiotrack('audiotrack'),
  autoAwesome('auto_awesome'),
  autorenew('autorenew'),
  batteryFull('battery_full'),
  block('block'),
  bookmarks('bookmarks'),
  brightness6('brightness_6'),
  brightnessAuto('brightness_auto'),
  brokenImage('broken_image'),
  bugReport('bug_report'),
  check('check'),
  checkBox('check_box'),
  checkCircle('check_circle'),
  checklist('checklist'),
  chevronRight('chevron_right'),
  cleaningServices('cleaning_services'),
  clear('clear'),
  close('close'),
  closedCaption('closed_caption'),
  cloud('cloud'),
  cloudDownload('cloud_download'),
  cloudQueue('cloud_queue'),
  code('code'),
  contentCopy('content_copy'),
  createNewFolder('create_new_folder'),
  darkMode('dark_mode'),
  delete('delete'),
  deleteForever('delete_forever'),
  deleteSweep('delete_sweep'),
  description('description'),
  developerBoard('developer_board'),
  devicesOther('devices_other'),
  dns('dns'),
  download('download'),
  driveFileMove('drive_file_move'),
  driveFolderUpload('drive_folder_upload'),
  edit('edit'),
  equalizer('equalizer'),
  error('error'),
  fastForward('fast_forward'),
  filterAlt('filter_alt'),
  folder('folder'),
  folderManaged('folder_managed'),
  folderOff('folder_off'),
  folderSpecial('folder_special'),
  folderZip('folder_zip'),
  fontDownload('font_download'),
  gavel('gavel'),
  graphicEq('graphic_eq'),
  history('history'),
  historyToggleOff('history_toggle_off'),
  horizontalRule('horizontal_rule'),
  image('image'),
  info('info'),
  iosShare('ios_share'),
  keepOff('keep_off'),
  keyboardDoubleArrowRight('keyboard_double_arrow_right'),
  lightMode('light_mode'),
  linearScale('linear_scale'),
  link('link'),
  listAlt('list_alt'),
  liveTv('live_tv'),
  lock('lock'),
  lockOpen('lock_open'),
  logout('logout'),
  memory('memory'),
  moreVert('more_vert'),
  networkCheck('network_check'),
  nightsStay('nights_stay'),
  openInNew('open_in_new'),
  palette('palette'),
  pauseCircle('pause_circle'),
  person('person'),
  phoneAndroid('phone_android'),
  pinch('pinch'),
  playCircle('play_circle'),
  policy('policy'),
  pushPin('push_pin'),
  radioButtonChecked('radio_button_checked'),
  radioButtonUnchecked('radio_button_unchecked'),
  receiptLong('receipt_long'),
  refresh('refresh'),
  restartAlt('restart_alt'),
  restore('restore'),
  rocketLaunch('rocket_launch'),
  roundedCorner('rounded_corner'),
  save('save'),
  schedule('schedule'),
  screenLockLandscape('screen_lock_landscape'),
  screenLockPortrait('screen_lock_portrait'),
  screenRotation('screen_rotation'),
  screenRotationAlt('screen_rotation_alt'),
  sdCard('sd_card'),
  search('search'),
  searchOff('search_off'),
  settings('settings'),
  settingsBackupRestore('settings_backup_restore'),
  skipNext('skip_next'),
  smartphone('smartphone'),
  speed('speed'),
  subtitles('subtitles'),
  systemUpdate('system_update'),
  taskAlt('task_alt'),
  terminal('terminal'),
  touchApp('touch_app'),
  translate('translate'),
  tune('tune'),
  typeSpecimen('type_specimen'),
  update('update'),
  uploadFile('upload_file'),
  videocam('videocam'),
  videoLibrary('video_library'),
  viewWeek('view_week'),
  visibilityOff('visibility_off'),
  volumeUp('volume_up'),
  wallpaper('wallpaper'),
  wifi('wifi');

  final String assetName;

  const MaterialSymbol(this.assetName);

  String get assetPath => 'assets/icons/material_${assetName}_rounded_filled.svg';
}

/// Material Symbols（Rounded、Filled）图标。
///
/// 尺寸与着色对齐 Flutter 的 [Icon]：`size` / `color` 不传时从 [IconTheme] 取。
/// 内部用 [Align] 按自身尺寸居中，避免在 40×40 之类的紧约束容器里被
/// [SvgPicture] 拉伸到容器大小（[Icon] 只放大盒子，字形仍按字号绘制）。
class MaterialSymbolIcon extends StatelessWidget {
  final MaterialSymbol symbol;
  final double? size;
  final Color? color;

  const MaterialSymbolIcon(this.symbol, {super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? 24;
    final resolvedColor =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: SvgPicture.asset(
        symbol.assetPath,
        width: resolvedSize,
        height: resolvedSize,
        colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      ),
    );
  }
}
