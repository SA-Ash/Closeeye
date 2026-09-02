import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../conversation.dart';

class MineBubble extends StatelessWidget {
  const MineBubble({super.key, required this.turn});

  final Turn turn;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: Palette.disc,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            if (turn.file != null) ...<Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.description_outlined,
                    size: 15,
                    color: Palette.onDarkSoft,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      turn.file!.name,
                      style: Fonts.panelFoot,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Text(turn.text, style: Fonts.panelBody.copyWith(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class Thinking extends StatefulWidget {
  const Thinking({super.key, required this.note});

  final String note;

  @override
  State<Thinking> createState() => _ThinkingState();
}

class _ThinkingState extends State<Thinking>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.disc,
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Palette.orb,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                color: Palette.field,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Palette.line),
              ),
              child: AnimatedBuilder(
                animation: _c,
                builder: (BuildContext context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < 3; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 5),
                        Opacity(
                          opacity: 0.3 + 0.7 * _pulse(i),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Palette.inkMuted,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: Sizes.stackGap),
        Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Text(widget.note, style: Fonts.lead),
        ),
      ],
    );
  }

  double _pulse(int i) {
    final double t = (_c.value * 3 - i) % 3;
    return t < 1 ? 1 - (t - 0.5).abs() * 2 : 0;
  }
}

class AnswerBlock extends StatelessWidget {
  const AnswerBlock({
    super.key,
    required this.answer,
    required this.onCall,
    required this.onShare,
  });

  final Answer answer;
  final VoidCallback onCall;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 14,
              height: 14,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.disc,
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Palette.orb,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 9),
            const Text('CLOSE EYE', style: Fonts.stamp),
          ],
        ),
        const SizedBox(height: Sizes.stackGap),
        Text(answer.text, style: Fonts.body.copyWith(fontSize: 16.5)),
        const SizedBox(height: Sizes.blockGap - 6),
        Container(
          padding: const EdgeInsets.all(Sizes.cardPad - 2),
          decoration: BoxDecoration(
            color: Palette.mintWash,
            borderRadius: BorderRadius.circular(Sizes.cardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Palette.dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'WHERE THIS CAME FROM',
                    style: Fonts.eyebrow.copyWith(color: Palette.accent),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                answer.source,
                style: Fonts.lead.copyWith(color: Palette.accent),
              ),
            ],
          ),
        ),
        if (answer.call != null || answer.share != null) ...<Widget>[
          const SizedBox(height: Sizes.blockGap - 6),
          Row(
            children: <Widget>[
              if (answer.call != null)
                _Chip(
                  label: answer.call!,
                  icon: Icons.call_outlined,
                  onTap: onCall,
                ),
              if (answer.call != null && answer.share != null)
                const SizedBox(width: Sizes.rowGap),
              if (answer.share != null)
                _Chip(label: answer.share!, dot: true, onTap: onShare),
            ],
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.onTap,
    this.icon,
    this.dot = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.actH,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actH / 2),
          border: Border.all(color: Palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (dot)
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Palette.dot,
                  shape: BoxShape.circle,
                ),
              )
            else if (icon != null)
              Icon(icon, size: 17, color: Palette.inkMuted),
            const SizedBox(width: 9),
            Text(label, style: Fonts.chip),
          ],
        ),
      ),
    );
  }
}

class AskNext extends StatelessWidget {
  const AskNext({super.key, required this.items, required this.onPick});

  final List<String> items;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: Sizes.gutter),
          child: Row(
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Palette.dot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text('ASK NEXT', style: Fonts.stamp),
            ],
          ),
        ),
        const SizedBox(height: Sizes.stackGap - 2),
        SizedBox(
          height: Sizes.actH,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Sizes.gutter),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: Sizes.rowGap),
            itemBuilder: (BuildContext context, int i) {
              return Tappable(
                onTap: () => onPick(items[i]),
                label: items[i],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Palette.mintWash,
                    borderRadius: BorderRadius.circular(Sizes.actH / 2),
                    border: Border.all(color: Palette.mintEdge),
                  ),
                  child: Text(
                    items[i],
                    style: Fonts.chip.copyWith(color: Palette.accent),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class JumpButton extends StatelessWidget {
  const JumpButton({super.key, required this.fresh, required this.onTap});

  final int fresh;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 52,
        height: 52,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.only(top: 6, left: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.field,
                shape: BoxShape.circle,
                border: Border.all(color: Palette.line),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Palette.ink.withValues(alpha: 0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_downward_rounded,
                size: 20,
                color: Palette.ink,
              ),
            ),
            if (fresh > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Palette.dot,
                    shape: BoxShape.circle,
                    border: Border.all(color: Palette.canvas, width: 2),
                  ),
                  child: Text(
                    '$fresh',
                    style: Fonts.badge.copyWith(color: Palette.onInk),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
