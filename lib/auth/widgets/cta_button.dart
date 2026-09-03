import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import 'spinner.dart';
import 'tappable.dart';

class CtaButton extends StatelessWidget {
  const CtaButton({
    super.key,
    required this.label,
    required this.ready,
    required this.onTap,
    this.busy = false,
  });

  final String label;
  final bool ready;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: ready && !busy ? onTap : null,
      label: label,
      child: AnimatedContainer(
        duration: Motion.press,
        curve: Motion.pressCurve,
        height: Sizes.btnH,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ready ? Palette.ink : Palette.mute,
          borderRadius: BorderRadius.circular(Sizes.btnRadius),
        ),
        child: busy
            ? const Spinner()
            : Text(label, style: ready ? Fonts.btn : Fonts.dim),
      ),
    );
  }
}
