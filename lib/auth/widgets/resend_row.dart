import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../config.dart';

class ResendRow extends StatefulWidget {
  const ResendRow({super.key, required this.onResend});

  final VoidCallback onResend;

  @override
  State<ResendRow> createState() => ResendRowState();
}

class ResendRowState extends State<ResendRow> {
  Timer? _tick;
  int _left = 0;

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void start() {
    _tick?.cancel();
    setState(() => _left = Auth.resend.inSeconds);
    _tick = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  String get _clock {
    final int m = _left ~/ 60;
    final int s = _left % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  void _tap() {
    if (_left > 0) return;
    widget.onResend();
    start();
  }

  @override
  Widget build(BuildContext context) {
    final bool ready = _left <= 0;

    return Semantics(
      button: true,
      enabled: ready,
      label: ready ? 'Send again' : 'Send again in $_clock',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ready ? _tap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text.rich(
            TextSpan(
              style: Fonts.aside,
              children: <InlineSpan>[
                const TextSpan(text: "Didn't get it? "),
                TextSpan(
                  text: 'Send again',
                  style: ready ? Fonts.link : Fonts.linkOff,
                ),
                if (!ready) TextSpan(text: ' in $_clock', style: Fonts.timer),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
