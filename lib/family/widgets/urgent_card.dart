import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class UrgentCard extends StatelessWidget {
  const UrgentCard({
    super.key,
    required this.on,
    required this.onFlip,
    required this.who,
  });

  final bool on;
  final ValueChanged<bool> onFlip;
  final String who;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onFlip(!on);
      },
      child: Container(
        padding: const EdgeInsets.all(Sizes.cardPad - 2),
        decoration: BoxDecoration(
          color: on ? Palette.mintWash : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: on ? Palette.mintEdge : Palette.line),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.field,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.call_outlined,
                size: 18,
                color: Palette.accent,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Save as an emergency contact',
                    style: Fonts.rowTitle,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Kept on this phone so you can reach $who in one tap, '
                    'even offline.',
                    style: Fonts.rowSub,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _Switch(on: on),
          ],
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 48,
      height: 28,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? Palette.disc : Palette.track,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Palette.field,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
