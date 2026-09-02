import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';

class Rule extends StatelessWidget {
  const Rule({super.key, this.label = 'OR'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(
          child: ColoredBox(color: Palette.line, child: SizedBox(height: 1)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: Fonts.rule),
        ),
        const Expanded(
          child: ColoredBox(color: Palette.line, child: SizedBox(height: 1)),
        ),
      ],
    );
  }
}
