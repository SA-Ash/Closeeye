import 'dart:async';

import 'package:flutter/widgets.dart';

/// Counts taps inside a short window so two and three taps can mean
/// different things.
///
/// Flutter's `onDoubleTap` fires as soon as the second tap lands, which
/// would swallow the first two taps of a triple. This waits for the window
/// to close before deciding, so a third tap still counts. The cost is that
/// a double tap acts one [window] late — fine for a demo gesture, not
/// something to put on a button people press for real.
class DemoTap extends StatefulWidget {
  const DemoTap({
    super.key,
    required this.child,
    required this.onDouble,
    required this.onTriple,
    this.window = const Duration(milliseconds: 320),
  });

  final Widget child;
  final VoidCallback onDouble;
  final VoidCallback onTriple;
  final Duration window;

  @override
  State<DemoTap> createState() => _DemoTapState();
}

class _DemoTapState extends State<DemoTap> {
  Timer? _timer;
  int _taps = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tap() {
    _taps++;
    _timer?.cancel();
    _timer = Timer(widget.window, _settle);
  }

  void _settle() {
    final int n = _taps;
    _taps = 0;
    if (!mounted) return;
    if (n == 2) widget.onDouble();
    if (n >= 3) widget.onTriple();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: widget.child,
    );
  }
}
