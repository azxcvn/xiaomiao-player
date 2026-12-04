import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 密码输入（安全文件夹解锁 / 设置密码共用）。
///
/// 视觉是 4 个圆角格子 + 圆点，**真正接收键盘输入的是一个透明输入框**：
/// 点任意位置都能唤起数字键盘，格子只负责好看。输满即回调 [onCompleted]
/// 并收起键盘；输满后不清空（第 4 个圆点要能被看见），需要重来时由调用方
/// 换 `key` 给它一个空实例。
class PinField extends StatefulWidget {
  const PinField({
    super.key,
    this.length = 4,
    required this.onCompleted,
    this.enabled = true,
    this.hasError = false,
  });

  /// 密码位数
  final int length;

  /// 输满后回调一次
  final ValueChanged<String> onCompleted;

  /// 冷却期内置 false（格子变灰、输入无效）
  final bool enabled;

  /// 出错时格子描边转成错误色
  final bool hasError;

  @override
  State<PinField> createState() => _PinFieldState();
}

class _PinFieldState extends State<PinField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _value = '';
  bool _fired = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _value = value);
    if (value.length < widget.length) {
      _fired = false;
      return;
    }
    if (_fired) return;
    _fired = true;
    _focus.unfocus();
    widget.onCompleted(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 刻意**不自动呼出键盘**：用户可能只是误入这一页，强行弹键盘会让人退不出去
    // （返回键先收键盘、焦点还在输入框上又被重新唤起）。点一下才聚焦。
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled ? () => _focus.requestFocus() : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 真实输入框：只接键盘与焦点，视觉上完全透明
          Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: _onChanged,
              onSubmitted: _onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(height: 1),
            ),
          ),
          IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.length; i++) _slot(i, scheme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _slot(int index, ColorScheme scheme) {
    final filled = index < _value.length;
    // 光标所在的那个格子（还没输入的下一个）
    final active = widget.enabled && index == _value.length;
    final borderColor = widget.hasError
        ? scheme.error
        : active
            ? scheme.primary
            : scheme.outlineVariant;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      width: 60,
      height: 72,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: filled || active
            ? scheme.surfaceContainerHighest
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: active || widget.hasError ? 1.6 : 1,
        ),
      ),
      child: Center(
        child: AnimatedScale(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutBack,
          scale: filled ? 1 : 0,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.hasError ? scheme.error : scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
