import 'package:flutter/material.dart';

import '../../auth/config.dart';
import '../../auth/dial_codes.dart';
import '../../auth/widgets/country_code_sheet.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class LockedPhone extends StatelessWidget {
  const LockedPhone({super.key, required this.phone, required this.dial});

  final String phone;
  final String dial;

  String get _pretty => phone.length == Auth.phoneLen
      ? '${phone.substring(0, 5)} ${phone.substring(5)}'
      : phone;

  @override
  Widget build(BuildContext context) {
    final DialCode code = DialCodes.byDial(dial);

    return Semantics(
      readOnly: true,
      label: 'Phone number $dial $_pretty, verified and locked',
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          Container(
            height: Sizes.fieldH,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: _box,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Opacity(opacity: 0.55, child: Flag(iso: code.iso)),
                const SizedBox(width: 8),
                Text(dial, style: Fonts.dial.copyWith(color: Palette.inkMuted)),
              ],
            ),
          ),
          const SizedBox(width: Sizes.rowGap),
          Expanded(
            child: Container(
              height: Sizes.fieldH,
              padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
              alignment: Alignment.centerLeft,
              decoration: _box,
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(_pretty, style: _off)),
                  const Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: Palette.inkFaint,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static TextStyle get _off => Fonts.input.copyWith(color: Palette.inkMuted);

  static BoxDecoration get _box => BoxDecoration(
    color: Palette.mute,
    borderRadius: BorderRadius.circular(Sizes.fieldRadius),
    border: Border.all(color: Palette.line),
  );
}
