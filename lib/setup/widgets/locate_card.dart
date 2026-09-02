import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class LocateCard extends StatelessWidget {
  const LocateCard({
    super.key,
    required this.busy,
    required this.filled,
    required this.onTap,
  });

  final bool busy;
  final bool filled;
  final VoidCallback onTap;

  String get _label {
    if (busy) return 'Reading your location…';
    if (filled) return 'Filled from your location';
    return 'Use my current location';
  }

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: busy ? null : onTap,
      label: _label,
      child: Container(
        height: Sizes.cardH,
        padding: const EdgeInsets.symmetric(horizontal: Sizes.cardPad),
        decoration: BoxDecoration(
          color: filled ? Palette.mint : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: filled ? Palette.mintEdge : Palette.line),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: Sizes.cardIcon,
              height: Sizes.cardIcon,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: filled ? Palette.mintIcon : Palette.badge,
                shape: BoxShape.circle,
              ),
              child: busy
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Palette.inkMuted,
                      ),
                    )
                  : Icon(
                      Icons.location_on_outlined,
                      size: 19,
                      color: filled ? Palette.dot : Palette.inkMuted,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(_label, style: Fonts.card)),
          ],
        ),
      ),
    );
  }
}
