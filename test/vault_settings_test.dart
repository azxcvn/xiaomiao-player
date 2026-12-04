import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 内存版密钥存储（替代 flutter_secure_storage 的平台通道）
class _MemoryStore implements VaultSecureStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

/// 安全文件夹门禁：PIN 哈希、防爆破冷却、安全问题找回、改密码
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MemoryStore store;
  late VaultSettings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = _MemoryStore();
    settings = VaultSettings(store: store);
    await settings.load();
  });

  test('未启用时没有密码', () {
    expect(settings.hasPin, isFalse);
    expect(settings.hasSecurityQuestion, isFalse);
  });

  test('设置密码后可校验；明文不落盘', () async {
    await settings.setup(pin: '1234', question: '老家的狗叫什么', answer: ' 黑豆 ');

    expect(settings.hasPin, isTrue);
    expect(settings.hasSecurityQuestion, isTrue);
    expect(settings.securityQuestion, '老家的狗叫什么');
    expect(settings.verifyPin('1234'), PinVerifyResult.ok);
    expect(settings.verifyPin('0000'), PinVerifyResult.wrong);

    // 存的是盐 + 哈希，不含明文
    expect(store.values.values.join(), isNot(contains('1234')));
    expect(store.values.values.join(), isNot(contains('黑豆')));
  });

  test('安全问题答案忽略首尾空格与大小写', () async {
    await settings.setup(pin: '1234', question: 'q', answer: 'BlackBean');

    expect(settings.verifyAnswer('blackbean'), isTrue);
    expect(settings.verifyAnswer('  BLACKBEAN  '), isTrue);
    expect(settings.verifyAnswer('black beans'), isFalse);
  });

  test('连错 5 次进入冷却，冷却期内直接返回 locked', () async {
    await settings.setup(pin: '1234', question: 'q', answer: 'a');

    for (var i = 0; i < VaultSettings.maxAttempts; i++) {
      expect(settings.verifyPin('9999'), PinVerifyResult.wrong);
    }
    expect(settings.cooldownRemaining, greaterThan(Duration.zero));
    // 冷却期内即使输对也先报 locked（不消耗尝试次数）
    expect(settings.verifyPin('1234'), PinVerifyResult.locked);
  });

  test('改密码后旧密码失效、新密码可用', () async {
    await settings.setup(pin: '1234', question: 'q', answer: 'a');
    await settings.changePin('4321');

    expect(settings.verifyPin('1234'), PinVerifyResult.wrong);
    expect(settings.verifyPin('4321'), PinVerifyResult.ok);
  });

  test('改安全问题后旧答案失效', () async {
    await settings.setup(pin: '1234', question: 'q1', answer: 'a1');
    await settings.changeSecurityQuestion('q2', 'a2');

    expect(settings.securityQuestion, 'q2');
    expect(settings.verifyAnswer('a1'), isFalse);
    expect(settings.verifyAnswer('a2'), isTrue);
  });

  test('resetAll 后回到未启用状态，密钥被清空', () async {
    await settings.setup(pin: '1234', question: 'q', answer: 'a');
    await settings.resetAll();

    expect(settings.hasPin, isFalse);
    expect(settings.hasSecurityQuestion, isFalse);
    expect(store.values.isEmpty, isTrue);
  });

  test('重新加载后仍能校验（密钥持久化生效）', () async {
    await settings.setup(pin: '1234', question: 'q', answer: 'a');

    final reloaded = VaultSettings(store: store);
    await reloaded.load();

    expect(reloaded.hasPin, isTrue);
    expect(reloaded.verifyPin('1234'), PinVerifyResult.ok);
    expect(reloaded.verifyAnswer('a'), isTrue);
  });
}
