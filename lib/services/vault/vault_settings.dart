import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 安全文件夹的门禁设置（工作.md：安全文件夹）。
///
/// - PIN：固定 4 位数字，`SHA-256(盐 + PIN)` 存进 Keystore（[VaultSecureStore]），
///   永远不落明文；
/// - 忘记密码：自定义安全问题 + 答案（答案 trim + 小写后同样加盐哈希）；
/// - 连错 [maxAttempts] 次冷却 [cooldown]，纯本地计时（重启 App 依然生效）；
/// - 开关类状态（PIN 长度、问题文本、失败计数）走 shared_preferences。
///
/// 单例 [instance] 供 App 使用；测试可 `VaultSettings(store: 内存实现)` 单独构造。
class VaultSettings extends ChangeNotifier {
  VaultSettings({VaultSecureStore? store})
      : _store = store ?? const FlutterVaultSecureStore();

  VaultSettings._() : _store = const FlutterVaultSecureStore();

  static final VaultSettings instance = VaultSettings._();

  /// PIN 位数（防小孩够用，4 位输起来也快）
  static const int pinLength = 4;

  /// 连续错误多少次触发冷却
  static const int maxAttempts = 5;

  /// 冷却时长
  static const Duration cooldown = Duration(seconds: 30);

  static const String _keyPinSalt = 'vault_pin_salt';
  static const String _keyPinHash = 'vault_pin_hash';
  static const String _keyAnswerSalt = 'vault_answer_salt';
  static const String _keyAnswerHash = 'vault_answer_hash';

  static const String _prefQuestion = 'vault_security_question';
  static const String _prefFailed = 'vault_failed_attempts';
  static const String _prefLockedUntil = 'vault_locked_until';

  final VaultSecureStore _store;

  Future<void>? _loadFuture;

  String _pinSalt = '';
  String _pinHash = '';
  String _answerSalt = '';
  String _answerHash = '';
  String _question = '';
  int _failedAttempts = 0;
  int _lockedUntilMs = 0;

  /// 是否已设置密码（= 安全文件夹已启用）
  bool get hasPin => _pinHash.isNotEmpty;

  /// 是否设过安全问题
  bool get hasSecurityQuestion =>
      _question.isNotEmpty && _answerHash.isNotEmpty;

  /// 安全问题文本（问题本身不保密，明文存）
  String get securityQuestion => _question;

  /// 剩余冷却时间（0 = 现在可以试）
  Duration get cooldownRemaining {
    final left = _lockedUntilMs - DateTime.now().millisecondsSinceEpoch;
    return left <= 0 ? Duration.zero : Duration(milliseconds: left);
  }

  /// 加载去重（同其他设置服务模式）
  Future<void> ensureLoaded() => _loadFuture ??= load();

  Future<void> load() async {
    // Keystore 读失败（部分 OEM 的 Keystore 会坏）不能让门禁页永远卡在默认步骤
    try {
      _pinSalt = await _store.read(key: _keyPinSalt) ?? '';
      _pinHash = await _store.read(key: _keyPinHash) ?? '';
      _answerSalt = await _store.read(key: _keyAnswerSalt) ?? '';
      _answerHash = await _store.read(key: _keyAnswerHash) ?? '';
    } catch (_) {
      _pinSalt = '';
      _pinHash = '';
      _answerSalt = '';
      _answerHash = '';
    }
    final prefs = await SharedPreferences.getInstance();
    _question = prefs.getString(_prefQuestion) ?? '';
    _failedAttempts = prefs.getInt(_prefFailed) ?? 0;
    _lockedUntilMs = prefs.getInt(_prefLockedUntil) ?? 0;
    notifyListeners();
  }

  /// 首次启用：一次性写入 PIN 与安全问题（不留下「设了一半」的中间态）。
  Future<void> setup({
    required String pin,
    required String question,
    required String answer,
  }) async {
    final pinSalt = _newSalt();
    final answerSalt = _newSalt();
    _pinSalt = pinSalt;
    _pinHash = _hash(pin, pinSalt);
    _answerSalt = answerSalt;
    _answerHash = _hash(_normalizeAnswer(answer), answerSalt);
    _question = question.trim();
    _failedAttempts = 0;
    _lockedUntilMs = 0;
    await _persistSecrets();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefQuestion, _question);
    await prefs.setInt(_prefFailed, 0);
    await prefs.setInt(_prefLockedUntil, 0);
    notifyListeners();
  }

  /// 校验 PIN。冷却期内直接返回 [PinVerifyResult.locked]，不消耗尝试次数。
  PinVerifyResult verifyPin(String pin) {
    if (cooldownRemaining > Duration.zero) return PinVerifyResult.locked;
    if (_pinHash.isEmpty) return PinVerifyResult.wrong;
    final ok = _constantTimeEquals(_hash(pin, _pinSalt), _pinHash);
    if (ok) {
      _resetAttempts();
      return PinVerifyResult.ok;
    }
    _registerFailure();
    return PinVerifyResult.wrong;
  }

  /// 校验安全问题答案（不参与 PIN 冷却：答案错了没有额外代价）
  bool verifyAnswer(String answer) {
    if (_answerHash.isEmpty) return false;
    return _constantTimeEquals(
      _hash(_normalizeAnswer(answer), _answerSalt),
      _answerHash,
    );
  }

  /// 改密码（调用方负责先校验旧密码）
  Future<void> changePin(String pin) async {
    final salt = _newSalt();
    _pinSalt = salt;
    _pinHash = _hash(pin, salt);
    _resetAttempts();
    await _persistSecrets();
    notifyListeners();
  }

  /// 改安全问题（调用方负责先校验旧密码）
  Future<void> changeSecurityQuestion(String question, String answer) async {
    final salt = _newSalt();
    _answerSalt = salt;
    _answerHash = _hash(_normalizeAnswer(answer), salt);
    _question = question.trim();
    await _persistSecrets();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefQuestion, _question);
    notifyListeners();
  }

  /// 彻底重置（销毁安全文件夹时用：文件已全部删干净才会走到这里）
  Future<void> resetAll() async {
    _pinSalt = '';
    _pinHash = '';
    _answerSalt = '';
    _answerHash = '';
    _question = '';
    _resetAttempts();
    for (final key in const [
      _keyPinSalt,
      _keyPinHash,
      _keyAnswerSalt,
      _keyAnswerHash,
    ]) {
      await _store.delete(key: key);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefQuestion);
    await prefs.remove(_prefFailed);
    await prefs.remove(_prefLockedUntil);
    notifyListeners();
  }

  Future<void> _persistSecrets() async {
    await _store.write(key: _keyPinSalt, value: _pinSalt);
    await _store.write(key: _keyPinHash, value: _pinHash);
    await _store.write(key: _keyAnswerSalt, value: _answerSalt);
    await _store.write(key: _keyAnswerHash, value: _answerHash);
  }

  void _registerFailure() {
    _failedAttempts++;
    if (_failedAttempts >= maxAttempts) {
      _failedAttempts = 0;
      _lockedUntilMs = DateTime.now().add(cooldown).millisecondsSinceEpoch;
    }
    _fireAndForget(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefFailed, _failedAttempts);
      await prefs.setInt(_prefLockedUntil, _lockedUntilMs);
    });
  }

  void _resetAttempts() {
    _failedAttempts = 0;
    _lockedUntilMs = 0;
    _fireAndForget(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefFailed, 0);
      await prefs.setInt(_prefLockedUntil, 0);
    });
  }

  /// 写盘不阻塞校验（丢一次计数不影响正确性，只是少记一次错）
  static void _fireAndForget(Future<void> Function() task) {
    task().catchError((Object _) {});
  }

  static String _normalizeAnswer(String answer) => answer.trim().toLowerCase();

  static String _newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  static String _hash(String value, String salt) {
    final bytes = utf8.encode('$salt$value');
    return base64Encode(sha256.convert(bytes).bytes);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// 测试用：恢复首次启用前的状态
  @visibleForTesting
  Future<void> resetForTest() async {
    _loadFuture = null;
    _pinSalt = '';
    _pinHash = '';
    _answerSalt = '';
    _answerHash = '';
    _question = '';
    _failedAttempts = 0;
    _lockedUntilMs = 0;
  }
}

/// PIN 校验结果
enum PinVerifyResult { ok, wrong, locked }

/// 密钥存储抽象：解耦 flutter_secure_storage，便于测试注入内存实现
/// （与 `bili_credential_store.dart` 同一模式）。
abstract class VaultSecureStore {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String? value});
  Future<void> delete({required String key});
}

/// 生产实现：Android 走 Keystore / EncryptedSharedPreferences
class FlutterVaultSecureStore implements VaultSecureStore {
  const FlutterVaultSecureStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String? value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}
