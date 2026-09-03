import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';

/// Whatever went wrong, said once, under the control that caused it. Holds
/// no height when there is nothing to say, so a screen with no error looks
/// exactly as it did before there was a server to fail.
class Notice extends StatelessWidget {
  const Notice({super.key, required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Motion.press,
      curve: Motion.pressCurve,
      alignment: Alignment.topCenter,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                text!,
                style: Fonts.hint.copyWith(color: Palette.danger),
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}
