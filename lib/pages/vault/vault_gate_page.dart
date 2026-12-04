import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/pages/vault/vault_page.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:moumou/widgets/pin_field.dart';

/// 门禁步骤（设置密码 → 确认 → 安全问题；或输密码 → 忘记密码找回）
enum _GateStep { enterPin, setupPin, confirmPin, question, forgotAnswer }

/// 安全文件夹门禁页（工作.md：安全文件夹）。
///
/// 首次进入 = 设密码 + 设安全问题；之后进入 = 输密码解锁（可走「忘记密码」
/// 用安全问题重设）。解锁成功默认跳 [VaultPage]；[openVaultOnUnlock] 为 false
/// 时改为 `pop(true)`，供「移入文件前先设密码」这类调用复用同一个门禁。
class VaultGatePage extends StatefulWidget {
  const VaultGatePage({super.key, this.openVaultOnUnlock = true});

  /// 解锁后是否进入保险箱列表（false = 直接 pop(true)）
  final bool openVaultOnUnlock;

  @override
  State<VaultGatePage> createState() => _VaultGatePageState();
}

class _VaultGatePageState extends State<VaultGatePage> {
  final VaultSettings _settings = VaultSettings.instance;

  _GateStep _step = _GateStep.enterPin;

  /// 「忘记密码 → 新密码」流程：确认密码后是改密码，不是设安全问题
  bool _resetting = false;

  /// 设置流程里暂存的第一遍密码
  String _pendingPin = '';

  String? _error;

  /// 提示是「出错」还是「已完成」：决定文案与格子描边的颜色（红色 = 错误）
  bool _errorIsError = true;
  int _pinRound = 0;
  Timer? _ticker;
  bool _busy = false;

  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final _recoveryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _settings.ensureLoaded();
    if (!mounted) return;
    setState(() {
      _step = _settings.hasPin ? _GateStep.enterPin : _GateStep.setupPin;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _questionController.dispose();
    _answerController.dispose();
    _recoveryController.dispose();
    super.dispose();
  }

  AppLocalizations get _l10n => AppLocalizations.of(context);

  void _clearPinField({String? error, String? info}) {
    setState(() {
      _error = error ?? info;
      _errorIsError = error != null;
      _pinRound++;
    });
  }

  // ───────────────────────── 输入回调 ─────────────────────────

  void _onPinCompleted(String pin) {
    switch (_step) {
      case _GateStep.enterPin:
        _verifyPin(pin);
        break;
      case _GateStep.setupPin:
        setState(() {
          _pendingPin = pin;
          _step = _GateStep.confirmPin;
          _error = null;
        });
        break;
      case _GateStep.confirmPin:
        _confirmPin(pin);
        break;
      case _GateStep.question:
      case _GateStep.forgotAnswer:
        break;
    }
  }

  void _verifyPin(String pin) {
    final result = _settings.verifyPin(pin);
    switch (result) {
      case PinVerifyResult.ok:
        _unlock();
        break;
      case PinVerifyResult.wrong:
        _clearPinField(error: _l10n.vaultPinWrong);
        break;
      case PinVerifyResult.locked:
        _startTickerIfNeeded();
        _clearPinField(error: _cooldownText());
        break;
    }
  }

  Future<void> _confirmPin(String pin) async {
    if (pin != _pendingPin) {
      setState(() {
        _pendingPin = '';
        _step = _GateStep.setupPin;
      });
      _clearPinField(error: _l10n.vaultPinMismatch);
      return;
    }
    if (_resetting) {
      await _settings.changePin(pin);
      if (!mounted) return;
      setState(() {
        _resetting = false;
        _pendingPin = '';
        _step = _GateStep.enterPin;
      });
      // 这是「已完成」而不是出错：别用红色，也别把格子描红
      _clearPinField(info: _l10n.vaultPinChanged);
      return;
    }
    setState(() {
      _step = _GateStep.question;
      _error = null;
    });
  }

  Future<void> _saveSetup() async {
    final l10n = _l10n;
    final question = _questionController.text.trim();
    final answer = _answerController.text.trim();
    if (question.isEmpty || answer.isEmpty) {
      setState(() {
        _error = l10n.vaultFillAll;
        _errorIsError = true;
      });
      return;
    }
    setState(() => _busy = true);
    await _settings.setup(pin: _pendingPin, question: question, answer: answer);
    if (!mounted) return;
    setState(() => _busy = false);
    _unlock();
  }

  Future<void> _submitRecovery() async {
    final l10n = _l10n;
    final answer = _recoveryController.text.trim();
    if (answer.isEmpty) {
      setState(() {
        _error = l10n.vaultFillAll;
        _errorIsError = true;
      });
      return;
    }
    if (!_settings.verifyAnswer(answer)) {
      setState(() {
        _error = l10n.vaultAnswerWrong;
        _errorIsError = true;
      });
      return;
    }
    setState(() {
      _error = null;
      _errorIsError = true;
      _resetting = true;
      _pendingPin = '';
      _step = _GateStep.setupPin;
    });
  }

  void _unlock() {
    if (!widget.openVaultOnUnlock) {
      Navigator.of(context).pop(true);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const VaultPage()),
    );
  }

  // ───────────────────────── 冷却计时 ─────────────────────────

  String _cooldownText() {
    final left = _settings.cooldownRemaining.inSeconds;
    return _l10n.vaultLocked(left <= 0 ? 1 : left);
  }

  void _startTickerIfNeeded() {
    if (_settings.cooldownRemaining <= Duration.zero) return;
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_settings.cooldownRemaining <= Duration.zero) {
        timer.cancel();
        _ticker = null;
        setState(() => _error = null);
        return;
      }
      setState(() {
        _error = _cooldownText();
        _errorIsError = true;
      });
    });
  }

  // ───────────────────────── UI ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: DecoratedBox(
        // 顶部一层很淡的主题色，避免整页死白（深浅色都成立）
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.32),
              scheme.surface,
            ],
            stops: const [0, 0.62],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // 键盘弹起只压缩可视高度，**不换组件结构**（换结构会重建输入框、
              // 焦点丢失 → 键盘一开一合反复）；内容不足一屏时靠 Center 居中
              final minHeight = constraints.maxHeight - _verticalPadding;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: minHeight < 0 ? 0 : minHeight,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: _buildBody(l10n, scheme),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// SingleChildScrollView 的上下内边距之和（算 minHeight 用）
  static const double _verticalPadding = 36;

  /// 主排版：图标 + 标题 + 说明成组，密码框/表单紧随其后，整组在屏内居中
  Widget _buildBody(AppLocalizations l10n, ColorScheme scheme) {
    final header = <Widget>[
      Center(
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(21),
          ),
          child: Icon(
            Icons.lock_outline,
            size: 28,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text(
        _title(l10n),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        _desc(l10n),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: scheme.onSurfaceVariant,
        ),
      ),
    ];

    final content = <Widget>[
      if (_step == _GateStep.question)
        _buildQuestionForm(l10n, scheme)
      else if (_step == _GateStep.forgotAnswer)
        _buildRecoveryForm(l10n, scheme)
      else ...[
        PinField(
          key: ValueKey(_pinRound),
          enabled: _settings.cooldownRemaining <= Duration.zero,
          hasError: _error != null && _errorIsError,
          onCompleted: _onPinCompleted,
        ),
        const SizedBox(height: 6),
        _buildMessageLine(scheme),
        if (_step == _GateStep.enterPin)
          TextButton(
            onPressed: () => setState(() {
              _step = _GateStep.forgotAnswer;
              _error = null;
            }),
            child: Text(
              l10n.vaultForgot,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [...header, const SizedBox(height: 30), _animated(content)],
    );
  }

  /// 步骤切换的淡入 + 上移（让换页不突兀）
  Widget _animated(List<Widget> content) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Column(
        key: ValueKey(_step),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: content,
      ),
    );
  }

  /// 提示行：出错走红色、已完成走绿色并带勾（固定高度，出现时页面不跳）
  Widget _buildMessageLine(ColorScheme scheme) {
    final isError = _errorIsError;
    final color = isError ? scheme.error : _successColor(context);
    return SizedBox(
      height: 24,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: _error == null ? 0 : 1,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_error != null && !isError) ...[
              Icon(Icons.check_circle_outline, size: 15, color: color),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                _error ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 「已完成」用绿色（主题色可能被用户改成红色，不能拿 primary 当成功色）
  Color _successColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF81C784)
          : const Color(0xFF2E7D32);

  String _title(AppLocalizations l10n) => switch (_step) {
        _GateStep.enterPin => l10n.vaultUnlockTitle,
        _GateStep.setupPin =>
          _resetting ? l10n.vaultNewPinTitle : l10n.vaultSetupTitle,
        _GateStep.confirmPin => l10n.vaultConfirmTitle,
        _GateStep.question => l10n.vaultQuestionTitle,
        _GateStep.forgotAnswer => l10n.vaultAnswerTitle,
      };

  String _desc(AppLocalizations l10n) => switch (_step) {
        _GateStep.enterPin => l10n.vaultUnlockDesc,
        _GateStep.setupPin =>
          _resetting ? l10n.vaultNewPinDesc : l10n.vaultSetupDesc,
        _GateStep.confirmPin => l10n.vaultConfirmDesc,
        _GateStep.question => l10n.vaultQuestionDesc,
        _GateStep.forgotAnswer => l10n.vaultAnswerDesc,
      };

  Widget _buildQuestionForm(AppLocalizations l10n, ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          scheme,
          controller: _questionController,
          label: l10n.vaultQuestionField,
          hint: l10n.vaultQuestionHint,
        ),
        const SizedBox(height: 12),
        _field(
          scheme,
          controller: _answerController,
          label: l10n.vaultAnswerField,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.vaultSetupWarning,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        _buildMessageLine(scheme),
        _primaryButton(l10n.vaultSave, _busy ? null : _saveSetup),
      ],
    );
  }

  Widget _buildRecoveryForm(AppLocalizations l10n, ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _settings.securityQuestion.isEmpty
                ? l10n.vaultNoQuestion
                : l10n.vaultYourQuestion(_settings.securityQuestion),
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 12),
        _field(
          scheme,
          controller: _recoveryController,
          label: l10n.vaultAnswerField,
        ),
        const SizedBox(height: 10),
        _buildMessageLine(scheme),
        _primaryButton(l10n.vaultConfirmAction, _submitRecovery),
        TextButton(
          onPressed: () => setState(() {
            _step = _GateStep.enterPin;
            _error = null;
          }),
          child: Text(
            l10n.commonCancel,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  /// 圆角填充输入框（问题 / 答案 / 找回答案共用一套样式）
  Widget _field(
    ColorScheme scheme, {
    required TextEditingController controller,
    required String label,
    String? hint,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: controller,
      maxLength: 60,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
