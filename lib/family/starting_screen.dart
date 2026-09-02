import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../space/billing.dart';
import '../space/member.dart';
import '../space/widgets/pay_bits.dart';
import '../theme/fonts.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'care.dart';
import 'kin.dart';
import 'widgets/care_bits.dart';

/// The few seconds after paying. Nothing here asks anything of the user —
/// it says what is happening, and that the person it is for sees none of it.
class StartingScreen extends StatefulWidget {
  const StartingScreen({
    super.key,
    required this.member,
    required this.mode,
    required this.paid,
    required this.pad,
    required this.email,
    required this.onDone,
  });

  final Member member;
  final PayMode mode;
  final int paid;
  final double pad;
  final String? email;
  final VoidCallback onDone;

  @override
  State<StartingScreen> createState() => _StartingScreenState();
}

class _StartingScreenState extends State<StartingScreen> {
  static const List<Duration> _beats = <Duration>[
    Duration(milliseconds: 1150),
    Duration(milliseconds: 2450),
    Duration(milliseconds: 3400),
  ];

  final List<Timer> _timers = <Timer>[];
  int _step = 1;

  Member get _m => widget.member;
  Kin get _kin => _m.kin;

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

  String get _title => switch (widget.mode) {
    PayMode.start => "Starting ${_m.name}'s care",
    PayMode.payment => "Keeping ${_m.name}'s visits going",
    _ => "Starting ${_m.name}'s care again",
  };

  /// The next Thursday — Guardian visits are booked on a weekday, and saying
  /// which one is the difference between a promise and a plan.
  String get _firstVisit {
    final DateTime now = DateTime.now();
    final int ahead = (DateTime.thursday - now.weekday + 7) % 7;
    return switch (ahead) {
      0 => 'today',
      1 => 'tomorrow',
      _ => 'Thursday',
    };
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
              Icons.shield_outlined,
              size: 34,
              color: Palette.accent,
            ),
          ),
        ),
        const SizedBox(height: Sizes.blockGap),
        Text(_title, style: Fonts.title, textAlign: TextAlign.center),
        const SizedBox(height: Sizes.stackGap - 4),
        Text(
          _done
              ? 'All set. ${_kin.they} sees none of this.'
              : "A few seconds. ${_kin.they} won't see any of this.",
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
                sub: '${rupees(widget.paid)} · UPI · Google Pay',
              ),
              StepLine(
                at: 2,
                step: _step,
                title: 'Booking ${_kin.owns} Guardian visits',
                sub: 'Two a month · first one $_firstVisit',
              ),
              StepLine(
                at: 3,
                step: _step,
                title: 'Daily check-ins resume',
                sub: 'From tomorrow morning',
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
            child: CareButton(
              label: 'Back to ${_m.name}',
              onTap: widget.onDone,
            ),
          ),
        ),
      ],
    );
  }
}
