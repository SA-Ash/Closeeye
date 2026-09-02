import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../config.dart';
import '../dial_codes.dart';
import 'country_code_sheet.dart';

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.ctrl,
    required this.onSubmit,
    required this.code,
    required this.onCode,
    this.label = 'YOUR PHONE NUMBER',
    this.helper,
  });

  final TextEditingController ctrl;
  final VoidCallback onSubmit;
  final DialCode code;
  final ValueChanged<DialCode> onCode;
  final String label;
  final String? helper;

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final DialCode? next = await pickDialCode(context, code);
    if (next != null) onCode(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Fonts.label),
        const SizedBox(height: Sizes.labelGap),
        Row(
          children: <Widget>[
            Semantics(
              button: true,
              label: 'Country code ${code.dial}, ${code.name}',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _pick(context),
                child: Container(
                  height: Sizes.fieldH,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: _box,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flag(iso: code.iso),
                      const SizedBox(width: 8),
                      Text(code.dial, style: Fonts.dial),
                      const Icon(
                        Icons.expand_more,
                        size: 18,
                        color: Palette.inkFaint,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: Sizes.rowGap),
            Expanded(
              child: Container(
                height: Sizes.fieldH,
                padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
                alignment: Alignment.centerLeft,
                decoration: _box,
                child: TextField(
                  controller: ctrl,
                  style: Fonts.input,
                  cursorColor: Palette.ink,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[
                    AutofillHints.telephoneNumberNational,
                  ],
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(Auth.phoneLen),
                  ],
                  onSubmitted: (_) => onSubmit(),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: Auth.sample,
                    hintStyle: Fonts.input.copyWith(color: Palette.inkFaint),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (helper != null) ...<Widget>[
          const SizedBox(height: Sizes.helperGap),
          Text(helper!, style: Fonts.footer),
        ],
      ],
    );
  }

  static BoxDecoration get _box => BoxDecoration(
    color: Palette.field,
    borderRadius: BorderRadius.circular(Sizes.fieldRadius),
    border: Border.all(color: Palette.line),
  );
}
