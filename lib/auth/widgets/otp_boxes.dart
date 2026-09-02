import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../config.dart';

class OtpBoxes extends StatelessWidget {
  const OtpBoxes({
    super.key,
    required this.ctrl,
    required this.node,
    required this.error,
    required this.onFilled,
  });

  final TextEditingController ctrl;
  final FocusNode node;
  final bool error;
  final ValueChanged<String> onFilled;

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final String digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;
    final String code = digits.length > Auth.codeLen
        ? digits.substring(0, Auth.codeLen)
        : digits;
    ctrl.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
    if (code.length == Auth.codeLen) onFilled(code);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double span = c.maxWidth - Sizes.otpGap * (Auth.codeLen - 1);
        final double w = (span / Auth.codeLen).clamp(36.0, Sizes.otpBox);
        final double h = w * 1.08;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: node.requestFocus,
          onLongPress: _paste,
          child: SizedBox(
            height: h,
            child: Stack(
              children: <Widget>[
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: ctrl,
                  builder: (BuildContext context, TextEditingValue v, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        for (int i = 0; i < Auth.codeLen; i++) ...<Widget>[
                          if (i > 0) const SizedBox(width: Sizes.otpGap),
                          _Box(
                            w: w,
                            h: h,
                            digit: i < v.text.length ? v.text[i] : '',
                            active: i == v.text.length && node.hasFocus,
                            error: error,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: ctrl,
                        focusNode: node,
                        showCursor: false,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[
                          AutofillHints.oneTimeCode,
                        ],
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(Auth.codeLen),
                        ],
                        enableInteractiveSelection: false,
                        onChanged: (String v) {
                          if (v.length == Auth.codeLen) onFilled(v);
                        },
                        decoration: const InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.w,
    required this.h,
    required this.digit,
    required this.active,
    required this.error,
  });

  final double w;
  final double h;
  final String digit;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final Color edge = error
        ? Palette.danger
        : active
        ? Palette.ink
        : Palette.line;

    return AnimatedContainer(
      duration: Motion.press,
      curve: Motion.pressCurve,
      width: w,
      height: h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.otpRadius),
        border: Border.all(color: edge, width: active || error ? 1.8 : 1),
      ),
      child: Text(
        digit,
        style: error ? Fonts.code.copyWith(color: Palette.danger) : Fonts.code,
      ),
    );
  }
}
