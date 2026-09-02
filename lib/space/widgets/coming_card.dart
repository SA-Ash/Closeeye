import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import 'dashed_box.dart';

class ComingCard extends StatelessWidget {
  const ComingCard({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return DashedBox(
      radius: Sizes.cardRadius,
      child: Padding(
        padding: const EdgeInsets.all(Sizes.cardPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Palette.inkFaint,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                const Text('COMING', style: Fonts.stamp),
              ],
            ),
            const SizedBox(height: Sizes.labelGap + 2),
            Text(title, style: Fonts.comingTitle),
            const SizedBox(height: 6),
            Text(body, style: Fonts.lead),
          ],
        ),
      ),
    );
  }
}
