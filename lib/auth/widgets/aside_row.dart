import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';

class AsideRow extends StatelessWidget {
  const AsideRow({
    super.key,
    required this.prefix,
    required this.action,
    required this.onTap,
  });

  final String prefix;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$prefix$action',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text.rich(
            TextSpan(
              style: Fonts.aside,
              children: <InlineSpan>[
                TextSpan(text: prefix),
                TextSpan(text: action, style: Fonts.link),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
