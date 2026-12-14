import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 解码设置：GPU-next / Vulkan 风险提示「不再提醒」标记的持久化。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DecodeSettings.instance.resetForTest();
  });

  test('风险提示「不再提醒」落盘并在重新加载后恢复', () async {
    final s = DecodeSettings.instance;
    await s.ensureLoaded();
    expect(s.gpuNextWarningDismissed, isFalse);
    expect(s.vulkanWarningDismissed, isFalse);

    await s.setGpuNextWarningDismissed(true);
    await s.setVulkanWarningDismissed(true);

    s.resetForTest();
    await s.ensureLoaded();
    expect(s.gpuNextWarningDismissed, isTrue);
    expect(s.vulkanWarningDismissed, isTrue);
  });
}
