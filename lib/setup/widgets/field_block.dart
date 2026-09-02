import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/sizes.dart';

class FieldBlock extends StatelessWidget {
  const FieldBlock({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  final String label;
  final Widget child;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Fonts.label),
        const SizedBox(height: Sizes.labelGap),
        child,
        if (helper != null) ...<Widget>[
          const SizedBox(height: Sizes.helperGap),
          Text(helper!, style: Fonts.footer),
        ],
      ],
    );
  }
}
