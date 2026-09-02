import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../theme/fonts.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'reach_us.dart';
import 'widgets/you_bits.dart';

/// Getting hold of a person. WhatsApp first because it is what people here
/// already have open.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, required this.pad, required this.onBack});

  final double pad;
  final VoidCallback onBack;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  int? _open;

  static const List<(String, String)> _faq = <(String, String)>[
    (
      'How do Guardian visits work?',
      'A Guardian is a trained companion, not a nurse. They visit, keep '
          'company, help with errands, and write you a note afterwards. Two '
          'visits a month come with a care plan, and more can be requested.',
    ),
    (
      "Can I pause someone's care?",
      'Yes. Open them from Family, choose Manage their care, then Pause. '
          'Nothing is charged while it is paused, and they are never told.',
    ),
    (
      'Who can see my letters?',
      'Only the people in your space. Voice letters, photos and messages are '
          'never sold, never mined, and never shown to anyone outside it.',
    ),
    (
      'What happens if I stop paying?',
      'Nothing is deleted. Guardian visits stop and daily check-ins pause, '
          'but everyone stays and every letter is kept until you renew.',
    ),
    (
      'How do I remove someone?',
      'Open them from Family and use the bin at the top of their screen. '
          'They are not told — they simply stop appearing.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, widget.pad),
      children: <Widget>[
        TopBack(label: 'Support', onBack: widget.onBack),
        const SizedBox(height: Sizes.blockGap - 8),
        Text.rich(
          TextSpan(
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
            children: <InlineSpan>[
              const TextSpan(text: 'A person reads every message. '),
              TextSpan(
                text: 'Usually within a few hours, always the same day.',
                style: TextStyle(color: Palette.gold),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sizes.blockGap),
        const Text('REACH US', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        _Way(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'WhatsApp',
          sub: 'The quickest way — chat with our team',
          badge: Desk.waits,
          lead: true,
          onTap: () => Desk.chat(context),
        ),
        const SizedBox(height: Sizes.stackGap - 2),
        _Way(
          icon: Icons.mail_outline_rounded,
          title: 'Email',
          sub: Desk.address,
          onTap: () => Desk.mail(context),
        ),
        const SizedBox(height: Sizes.stackGap - 2),
        _Way(
          icon: Icons.call_outlined,
          title: 'Call us',
          sub: '${Desk.dial} · ${Desk.hours}',
          onTap: () => Desk.call(context),
        ),
        const SizedBox(height: Sizes.blockGap + 2),
        const Text('COMMON QUESTIONS', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap - 6),
        for (int i = 0; i < _faq.length; i++) ...<Widget>[
          if (i > 0) const Rule(),
          _Question(
            ask: _faq[i].$1,
            answer: _faq[i].$2,
            open: _open == i,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _open = _open == i ? null : i);
            },
          ),
        ],
        const SizedBox(height: Sizes.blockGap),
        Panel(
          wash: Palette.amber,
          edge: Palette.amberEdge,
          children: <Widget>[
            Text(
              "IF IT'S URGENT",
              style: Fonts.eyebrow.copyWith(color: Palette.gold),
            ),
            const SizedBox(height: Sizes.labelGap + 2),
            Text(
              'For a medical emergency, call local services first. Then tell '
              "us — we'll reach the nearest Guardian.",
              style: Fonts.lead.copyWith(color: Palette.inkSoft),
            ),
          ],
        ),
      ],
    );
  }
}

class _Way extends StatelessWidget {
  const _Way({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.badge,
    this.lead = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final String? badge;

  /// The one we would rather you used.
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final String? tag = badge;

    return Tappable(
      onTap: onTap,
      label: title,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: lead ? Palette.mintWash : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: lead ? Palette.mintEdge : Palette.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: lead ? Palette.field : Palette.mintWash,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19, color: Palette.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Fonts.rowTitle.copyWith(fontSize: 17)),
                  const SizedBox(height: 3),
                  Text(sub, style: Fonts.rowSub),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: tag != null
                  ? Text(
                      tag,
                      style: Fonts.stamp.copyWith(color: Palette.accent),
                    )
                  : const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Palette.inkFaint,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    required this.ask,
    required this.answer,
    required this.open,
    required this.onTap,
  });

  final String ask;
  final String answer;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Motion.press,
      curve: Motion.pressCurve,
      alignment: Alignment.topCenter,
      child: Tappable(
        onTap: onTap,
        label: ask,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      ask,
                      style: Fonts.rowTitle.copyWith(fontSize: 16.5),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    open
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.chevron_right_rounded,
                    size: 20,
                    color: Palette.inkFaint,
                  ),
                ],
              ),
              if (open) ...<Widget>[
                const SizedBox(height: Sizes.labelGap),
                Text(answer, style: Fonts.lead),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
