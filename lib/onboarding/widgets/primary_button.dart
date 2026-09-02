import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import 'fade_text.dart';

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.labels,
    required this.page,
    required this.onTap,
  });

  final List<String> labels;
  final double page;
  final VoidCallback onTap;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final int near = widget.page.round().clamp(0, widget.labels.length - 1);

    return Semantics(
      button: true,
      label: widget.labels[near],
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? Motion.pressScale : 1,
          duration: Motion.press,
          curve: Motion.pressCurve,
          child: Container(
            height: Sizes.btnH,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.ink,
              borderRadius: BorderRadius.circular(Sizes.btnRadius),
            ),
            child: FadeText(
              values: widget.labels,
              page: widget.page,
              style: Fonts.btn,
            ),
          ),
        ),
      ),
    );
  }
}
