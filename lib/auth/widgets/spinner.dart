import 'package:flutter/material.dart';

import '../../theme/palette.dart';

/// Sits inside a button while it waits, at the same height as the label it
/// replaces so the button never changes size mid-tap.
class Spinner extends StatelessWidget {
  const Spinner({super.key, this.dark = true});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      width: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          dark ? Palette.canvas : Palette.ink,
        ),
      ),
    );
  }
}
