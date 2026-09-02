import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../space/member.dart';
import '../../space/presence.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class Face extends StatelessWidget {
  const Face({
    super.key,
    required this.member,
    required this.index,
    required this.size,
  });

  final Member member;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Tint t = Tints.of(index, member.presence);
    final bool waiting = member.presence == Presence.invited;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: waiting ? _Ring(size / 2) : null,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: waiting ? Colors.transparent : t.face,
            shape: BoxShape.circle,
          ),
          child: Text(
            member.initial,
            style: Fonts.person.copyWith(
              fontSize: size * 0.4,
              color: waiting ? Palette.gold : t.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  const _Ring(this.r);

  final double r;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = Palette.gold.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    const double dash = 7;
    const double gap = 5;
    final double c = 2 * 3.1415926 * r;
    final int n = (c / (dash + gap)).round();
    for (int i = 0; i < n; i++) {
      final double a = i * 2 * 3.1415926 / n;
      final double b = a + dash / r;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(r, r), radius: r - 1),
        a,
        b - a,
        false,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) => false;
}

class NewTag extends StatelessWidget {
  const NewTag({super.key, this.label = 'NEW'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Sizes.badgeH,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Palette.mint,
        borderRadius: BorderRadius.circular(Sizes.badgeH / 2),
      ),
      child: Text(label, style: Fonts.badge),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.tone = Palette.dot,
    this.wash = Palette.mintWash,
    this.ink = Palette.accent,
  });

  final String label;
  final Color tone;
  final Color wash;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Sizes.pillH,
      padding: const EdgeInsets.symmetric(horizontal: Sizes.pillGap),
      decoration: BoxDecoration(
        color: wash,
        borderRadius: BorderRadius.circular(Sizes.pillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(label, style: Fonts.pill.copyWith(color: ink)),
        ],
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow({super.key, required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: Fonts.eyebrow.copyWith(color: tone)),
      ],
    );
  }
}

class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.enabled = true,
    this.tone,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool enabled;

  /// Set on the one row that takes something away.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final Color tint = enabled ? (tone ?? Palette.ink) : Palette.inkFaint;

    return Tappable(
      onTap: enabled ? onTap : null,
      label: title,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                icon,
                size: 18,
                color: enabled ? (tone ?? Palette.inkMuted) : Palette.inkFaint,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Fonts.rowTitle.copyWith(color: tint)),
                  const SizedBox(height: 3),
                  Text(sub, style: Fonts.rowSub),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: enabled ? Palette.inkFaint : Palette.line,
            ),
          ],
        ),
      ),
    );
  }
}

class Hair extends StatelessWidget {
  const Hair({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Palette.line,
      child: SizedBox(height: 1, width: double.infinity),
    );
  }
}
