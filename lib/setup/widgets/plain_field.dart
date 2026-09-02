import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class PlainField extends StatelessWidget {
  const PlainField({
    super.key,
    required this.ctrl,
    required this.hint,
    this.keyboard = TextInputType.text,
    this.caps = TextCapitalization.words,
    this.hints,
    this.formatters,
    this.onSubmit,
  });

  final TextEditingController ctrl;
  final String hint;
  final TextInputType keyboard;
  final TextCapitalization caps;
  final List<String>? hints;
  final List<TextInputFormatter>? formatters;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Sizes.fieldH,
      padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.fieldRadius),
        border: Border.all(color: Palette.line),
      ),
      child: TextField(
        controller: ctrl,
        style: Fonts.input,
        cursorColor: Palette.ink,
        keyboardType: keyboard,
        textCapitalization: caps,
        textInputAction: TextInputAction.next,
        autofillHints: hints,
        inputFormatters: formatters,
        onSubmitted: (_) => onSubmit?.call(),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: Fonts.input.copyWith(color: Palette.inkFaint),
        ),
      ),
    );
  }
}
