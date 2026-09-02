import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../space/billing.dart';
import '../space/widgets/pay_bits.dart';
import '../theme/fonts.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'membership.dart';
import 'widgets/you_bits.dart';

/// The few seconds after the space is paid for again. It names the people
/// coming back, because that is what was actually bought.
class RestoringScreen extends StatefulWidget {
  const RestoringScreen({
    super.key,
    required this.names,
    required this.paid,
    required this.way,
    required this.pad,
    required this.email,
    required this.onDone,
  });

  final String names;
  final int paid;
  final PayWay way;
  final double pad;
  final String? email;
  final VoidCallback onDone;

  @override
  State<RestoringScreen> createState() => _RestoringScreenState();
}

class _RestoringScreenState extends State<RestoringScreen> {
  static const List<Duration> _beats = <Duration>[
    Duration(milliseconds: 1200),
    Duration(milliseconds: 2500),
    Duration(milliseconds: 3500),
  ];

  final List<Timer> _timers = <Timer>[];
  int _step = 1;

  bool get _done => _step > 3;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _beats.length; i++) {
      _timers.add(
        Timer(_beats[i], () {
          if (!mounted) return;
          HapticFeedback.selectionClick();
          setState(() => _step = i + 2);
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final Timer t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? mail = widget.email;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        Sizes.gutter,
        Sizes.headlineGap,
        Sizes.gutter,
        widget.pad,
      ),
      children: <Widget>[
        Center(
          child: Container(
            width: Sizes.bigFace,
            height: Sizes.bigFace,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.mintWash,
              shape: BoxShape.circle,
              border: Border.all(color: Palette.mintEdge, width: 1.4),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 32,
              color: Palette.accent,
            ),
          ),
        ),
        const SizedBox(height: Sizes.blockGap),
        Text(
          'Bringing your space back',
          style: Fonts.title,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Sizes.stackGap - 4),
        Text(
          _done
              ? 'Everything is back. Nothing was lost.'
              : 'This takes a few seconds. You can stay on this screen.',
          style: Fonts.lead,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Sizes.blockGap + 6),
        Container(
          padding: const EdgeInsets.all(Sizes.cardPad + 4),
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.cardRadius + 2),
            border: Border.all(color: Palette.line),
          ),
          child: Column(
            children: <Widget>[
              StepLine(
                at: 1,
                step: _step,
                title: 'Payment received',
                sub:
                    '${rupees(widget.paid)} · ${widget.way.label} · '
                    '${widget.way.sub.split(', ').first}',
              ),
              StepLine(
                at: 2,
                step: _step,
                title: 'Restoring your circle',
                sub: widget.names,
              ),
              StepLine(
                at: 3,
                step: _step,
                title: 'Guardian visits resume',
                sub: 'Two a month, from today',
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: Sizes.blockGap),
        if (mail != null)
          Center(
            child: Text(
              'A receipt is on its way to $mail',
              style: Fonts.footer,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: Sizes.blockGap),
        AnimatedOpacity(
          opacity: _done ? 1 : 0,
          duration: Motion.handoff,
          child: IgnorePointer(
            ignoring: !_done,
            child: WideButton(
              label: 'Back to your space',
              onTap: widget.onDone,
            ),
          ),
        ),
      ],
    );
  }
}
