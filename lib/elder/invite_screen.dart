import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'invitation.dart';

/// The whole of an invitation on one screen: who, what it means, what
/// changes if you say yes, and two answers of equal weight.
class InviteScreen extends StatelessWidget {
  const InviteScreen({
    super.key,
    required this.invite,
    required this.pad,
    required this.onAccept,
    required this.onDecline,
  });

  final Invitation invite;
  final double pad;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        Sizes.gutter,
        Sizes.stepGapY,
        Sizes.gutter,
        pad,
      ),
      children: <Widget>[
        const Text('AN INVITATION', style: Fonts.stamp),
        const SizedBox(height: Sizes.blockGap),
        Center(
          child: Container(
            width: Sizes.bigFace,
            height: Sizes.bigFace,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Palette.tanFace,
              shape: BoxShape.circle,
            ),
            child: Text(
              invite.initial,
              style: Fonts.initial.copyWith(color: Palette.gold),
            ),
          ),
        ),
        const SizedBox(height: Sizes.brandGap),
        Text(
          invite.title,
          style: Fonts.headline.copyWith(fontSize: 27),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Sizes.stackGap - 4),
        Text(invite.line, style: Fonts.lead, textAlign: TextAlign.center),
        const SizedBox(height: Sizes.blockGap),
        Container(
          padding: const EdgeInsets.all(Sizes.cardPad + 2),
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.cardRadius),
            border: Border.all(color: Palette.line),
          ),
          child: Text(invite.body, style: Fonts.body.copyWith(fontSize: 17)),
        ),
        const SizedBox(height: Sizes.blockGap),
        const Text('IF YOU SAY YES', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        for (final String gain in invite.gains)
          Padding(
            padding: const EdgeInsets.only(bottom: Sizes.stackGap - 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: Palette.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    gain,
                    style: Fonts.body.copyWith(
                      fontSize: 16,
                      color: Palette.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: Sizes.blockGap),
        _Answer(
          label: 'Yes, accept',
          filled: true,
          onTap: () {
            HapticFeedback.mediumImpact();
            onAccept();
          },
        ),
        const SizedBox(height: Sizes.stackGap),
        _Answer(
          label: 'No, thank you',
          filled: false,
          onTap: () {
            HapticFeedback.selectionClick();
            onDecline();
          },
        ),
        const SizedBox(height: Sizes.helperGap + 6),
        Center(
          child: Text(
            invite.foot,
            style: Fonts.footer,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.btnH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Palette.ink : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled ? null : Border.all(color: Palette.line),
        ),
        child: Text(
          label,
          style: filled
              ? Fonts.btn.copyWith(fontSize: 19)
              : Fonts.option.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
        ),
      ),
    );
  }
}
