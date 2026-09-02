import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/cta_button.dart';
import '../auth/widgets/tappable.dart';
import '../setup/profile.dart';
import '../setup/widgets/progress_header.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'invite.dart';
import 'kin.dart';

class SentScreen extends StatelessWidget {
  const SentScreen({
    super.key,
    required this.profile,
    required this.member,
    required this.onDone,
  });

  final Profile profile;
  final Member member;
  final ValueChanged<Profile> onDone;

  /// Signing in by phone already proved the number; every other route
  /// still has to confirm it, which adds a step to the bar.
  bool get _verify => !profile.identity.lockedPhone;

  Future<void> _again() async {
    await Invite.send(name: member.name, kin: member.kin, link: member.link);
  }

  @override
  Widget build(BuildContext context) {
    final double pad = math.max(
      Sizes.bottomPad,
      MediaQuery.viewPaddingOf(context).bottom + 8,
    );
    final Kin kin = member.kin;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Palette.canvas,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Palette.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  8,
                  Sizes.gutter,
                  0,
                ),
                child: ProgressHeader(
                  from: Steps.at(SetupStep.reach, verify: _verify),
                  to: Steps.at(SetupStep.sent, verify: _verify),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Sizes.gutter,
                    Sizes.stepGapY,
                    Sizes.gutter,
                    Sizes.blockGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: Sizes.avatarD,
                          height: Sizes.avatarD,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Palette.plate,
                            shape: BoxShape.circle,
                          ),
                          child: Text(member.initial, style: Fonts.initial),
                        ),
                      ),
                      const SizedBox(height: Sizes.brandGap),
                      Text(
                        member.name,
                        style: Fonts.person,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${kin.label} · ${member.pretty}',
                        style: Fonts.lead,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: Sizes.blockGap - 6),
                      const Center(child: _Pill()),
                      const SizedBox(height: Sizes.blockGap),
                      _Waiting(kin: kin, onAgain: _again),
                      if (member.emergency) ...<Widget>[
                        const SizedBox(height: Sizes.stackGap),
                        _Urgent(name: member.name),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  0,
                  Sizes.gutter,
                  pad,
                ),
                child: Column(
                  children: <Widget>[
                    CtaButton(
                      label: 'Go to your space',
                      ready: true,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onDone(profile);
                      },
                    ),
                    const SizedBox(height: Sizes.footerGap),
                    SizedBox(
                      height: Sizes.footerH,
                      child: Text.rich(
                        const TextSpan(
                          style: Fonts.footer,
                          children: <InlineSpan>[
                            TextSpan(
                              text: 'Add more people any time from the ',
                            ),
                            TextSpan(
                              text: 'Family tab',
                              style: TextStyle(color: Palette.gold),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Urgent extends StatelessWidget {
  const _Urgent({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad - 4),
      decoration: BoxDecoration(
        color: Palette.mintWash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.mintEdge),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Palette.field,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.call_outlined,
              size: 17,
              color: Palette.accent,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Saved as an emergency contact', style: Fonts.rowTitle),
          ),
          Text('Call', style: Fonts.link.copyWith(color: Palette.accent)),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Sizes.pillH,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Palette.amber,
        borderRadius: BorderRadius.circular(Sizes.pillRadius),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Dot(),
          SizedBox(width: 7),
          Text('Invited · not joined yet', style: Fonts.pill),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Palette.gold,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.kin, required this.onAgain});

  final Kin kin;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad + 2),
      decoration: BoxDecoration(
        color: Palette.amber,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.amberEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Dot(),
              const SizedBox(width: 7),
              Text('WAITING FOR ${kin.them}', style: Fonts.eyebrow),
            ],
          ),
          const SizedBox(height: Sizes.labelGap + 2),
          Text('${kin.their} invitation is on its way', style: Fonts.cardTitle),
          const SizedBox(height: 8),
          Text(
            '${kin.willBe} appear in your space the moment '
            '${kin.lower} ${kin.accepts}. '
            'Nothing is shared until then.',
            style: Fonts.lead,
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          Tappable(
            onTap: onAgain,
            label: 'Invite again',
            child: Container(
              height: Sizes.fieldH,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.ink,
                borderRadius: BorderRadius.circular(Sizes.fieldRadius),
              ),
              child: const Text('Invite again', style: Fonts.btn),
            ),
          ),
          const SizedBox(height: Sizes.helperGap + 2),
          const Text(
            'One gentle reminder, never more',
            style: Fonts.footer,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
