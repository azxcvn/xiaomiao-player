/// 更新包下载链接纯函数（工作.md：更新功能）。
///
/// 三个分包（64 位 / 32 位 / 模拟器）在 Release 资产里靠文件名关键字认领，
/// 下载通道（镜像 / 直连 / 自定义加速）靠前缀拼接或 `{url}` 模板生成。
/// 全部是纯函数，不碰网络与平台通道，便于单测。
library;

import 'package:moumou/models/update_info.dart';

/// 安装包槽位：Release 里三个分包各对应一个。
enum UpdateAbiSlot {
  /// 64 位 ARM（`arm64-v8a`）—— 绝大多数 2016 年后的手机
  arm64,

  /// 32 位 ARM（`armeabi-v7a`）—— 老手机 / 电视盒子 / 车机
  armv7,

  /// x86_64 —— 安卓模拟器 / Windows 子系统
  x86,
}

/// 槽位 → 资产文件名里应出现的关键字（全小写，任一命中即认领）。
const Map<UpdateAbiSlot, List<String>> kUpdateSlotKeywords = {
  UpdateAbiSlot.arm64: ['arm64', 'aarch64'],
  UpdateAbiSlot.armv7: ['armeabi-v7a', 'armv7', 'v7a'],
  UpdateAbiSlot.x86: ['x86_64', 'x86-64'],
};

/// 设备 ABI 字符串（原生 `Build.SUPPORTED_ABIS[0]`，如 `arm64-v8a`）→ 槽位。
///
/// 认不出（空串 / 未收录的 ABI）返回 null：调用方据此不标「推荐」，不猜。
UpdateAbiSlot? slotFromAbiString(String abi) {
  final value = abi.toLowerCase().trim();
  if (value.isEmpty) return null;
  for (final slot in UpdateAbiSlot.values) {
    for (final keyword in kUpdateSlotKeywords[slot]!) {
      if (value.contains(keyword)) return slot;
    }
  }
  return null;
}

/// 从 Release 资产里挑出 [slot] 对应的那个 APK；没有则返回 null。
///
/// 只认 `.apk` 结尾的资产，`source` / `debug` 之类的旁支文件不会误命中。
UpdateAsset? pickAsset(List<UpdateAsset> assets, UpdateAbiSlot slot) {
  final keywords = kUpdateSlotKeywords[slot]!;
  for (final asset in assets) {
    final name = asset.name.toLowerCase();
    if (!name.endsWith('.apk')) continue;
    for (final keyword in keywords) {
      if (name.contains(keyword)) return asset;
    }
  }
  return null;
}

/// 按通道前缀拼出最终下载链接。
///
/// - 空前缀 → 原样返回（= 直连）；
/// - 前缀含 `{url}` → 按模板替换（兼容 `?q=<url>` 型加速站）；
/// - 其余 → 前缀 + 原链，自动补一个尾部 `/`。
String applyMirrorPrefix(String directUrl, String prefix) {
  final value = prefix.trim();
  if (value.isEmpty) return directUrl;
  if (value.contains('{url}')) return value.replaceAll('{url}', directUrl);
  return value.endsWith('/') ? '$value$directUrl' : '$value/$directUrl';
}

/// 校验自定义加速地址：空串合法（= 不用加速），其余必须带 http(s) 协议头。
bool isValidMirrorPrefix(String prefix) {
  final value = prefix.trim();
  if (value.isEmpty) return true;
  if (!value.startsWith('http://') && !value.startsWith('https://')) {
    return false;
  }
  return Uri.tryParse(value.replaceAll('{url}', 'x')) != null;
}
