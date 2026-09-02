import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../kin.dart';

class RoleChips extends StatelessWidget {
  const RoleChips({super.key, required this.value, required this.onPick});

  final Kin? value;
  final ValueChanged<Kin> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Sizes.chipGap,
      runSpacing: Sizes.chipGap,
      children: <Widget>[
        for (final Kin k in Kin.values)
          _Chip(kin: k, on: k == value, onTap: () => onPick(k)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.kin, required this.on, required this.onTap});

  final Kin kin;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      label: kin.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.press,
          curve: Motion.pressCurve,
          height: Sizes.chipH,
          padding: const EdgeInsets.symmetric(horizontal: Sizes.chipPad),
          decoration: BoxDecoration(
            color: on ? Palette.mint : Palette.field,
            borderRadius: BorderRadius.circular(Sizes.chipRadius),
            border: Border.all(
              color: on ? Palette.mintEdge : Palette.line,
              width: on ? 1.5 : 1,
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(kin.label, style: on ? Fonts.chipOn : Fonts.chip),
          ),
        ),
      ),
    );
  }
}
