import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import 'spinner.dart';
import 'tappable.dart';

class ProviderButton extends StatelessWidget {
  const ProviderButton({
    super.key,
    required this.label,
    required this.mark,
    this.filled = false,
    this.onTap,
    this.busy = false,
  });

  final String label;
  final Widget mark;
  final bool filled;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: busy ? null : onTap,
      label: label,
      child: Container(
        height: Sizes.fieldH,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Palette.ink : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.fieldRadius),
          border: filled ? null : Border.all(color: Palette.line),
        ),
        child: busy
            ? Spinner(dark: filled)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  mark,
                  const SizedBox(width: Sizes.glyphGap),
                  Text(
                    label,
                    style: filled ? Fonts.providerOn : Fonts.provider,
                  ),
                ],
              ),
      ),
    );
  }
}
