import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../setup/profile.dart';
import '../space/member.dart';
import '../space/presence.dart';
import '../space/widgets/demo_tap.dart';
import '../space/widgets/people_row.dart';
import '../theme/fonts.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'invitation.dart';

/// Home as the person being looked after sees it. The same shape as the
/// family side — greeting, the people in your space, then what is waiting —
/// with the one question that is theirs to answer, and nothing about money.
class ElderHome extends StatelessWidget {
  const ElderHome({
    super.key,
    required this.profile,
    required this.pad,
    required this.onCheckIn,
    required this.onSpeak,
    required this.onOpenInvite,
    required this.onListen,
    required this.onWrite,
    required this.onSeedUser,
    required this.onSeedElder,
  });

  final Profile profile;
  final double pad;

  /// 'well' or 'not so good' — their own words are the third option.
  final ValueChanged<String> onCheckIn;
  final VoidCallback onSpeak;
  final VoidCallback onOpenInvite;
  final ValueChanged<Member> onListen;
  final ValueChanged<Member> onWrite;

  /// The same demo gestures as the family side, so the way back is the way
  /// you came: two taps for the family side, three for this one.
  final VoidCallback onSeedUser;
  final VoidCallback onSeedElder;

  static const List<String> _days = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String get _first {
    final String n = profile.name.trim();
    return n.isEmpty ? 'there' : n.split(' ').first;
  }

  String get _part {
    final int h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  /// Whoever sent something that has not been heard yet.
  List<Member> get _waiting =>
      profile.members.where((Member m) => m.hasLetter && !m.read).toList();

  /// Who is about today. Presence only — never where they are.
  List<Member> get _here => profile.members
      .where((Member m) => m.joined && m.presence.isLive)
      .toList();

  String get _summary {
    final int n = _here.length;
    if (profile.members.isEmpty) return 'Your family will appear here.';
    if (n == 0) return 'Nobody has checked in yet today.';
    if (n == 1) return '${_here.first.name} is about today.';
    return '$n of your family are about today.';
  }

  @override
  Widget build(BuildContext context) {
    final Invitation? ask = profile.invite;
    final List<Member> waiting = _waiting;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        Sizes.gutter,
        Sizes.stepGapY,
        Sizes.gutter,
        pad,
      ),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${_days[DateTime.now().weekday - 1]} $_part',
                    style: Fonts.lead.copyWith(color: Palette.inkSoft),
                  ),
                  const SizedBox(height: Sizes.labelGap),
                  Text('Good $_part,\n$_first.', style: Fonts.hello),
                ],
              ),
            ),
            DemoTap(
              onDouble: onSeedUser,
              onTriple: onSeedElder,
              child: Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.disc,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _first[0].toUpperCase(),
                  style: Fonts.person.copyWith(
                    fontSize: 19,
                    color: Palette.orb,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sizes.titleGap + 6),
        Text(_summary, style: Fonts.lead),
        const SizedBox(height: Sizes.blockGap),
        if (ask != null && ask.pending) ...<Widget>[
          _Banner(invite: ask, onOpen: onOpenInvite),
          const SizedBox(height: Sizes.blockGap),
        ],
        PeopleRow(you: _first, members: profile.members, onAdd: onSpeak),
        const SizedBox(height: Sizes.blockGap),
        _Ask(answered: profile.checkedIn, onPick: onCheckIn, onSpeak: onSpeak),
        if (waiting.isNotEmpty) ...<Widget>[
          const SizedBox(height: Sizes.blockGap + 2),
          const Text('WAITING FOR YOU', style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap + 2),
          for (final Member m in waiting) ...<Widget>[
            _Waiting(member: m, onTap: () => onListen(m)),
            const SizedBox(height: Sizes.stackGap - 2),
          ],
        ],
        const SizedBox(height: Sizes.blockGap),
        const Text('SAY SOMETHING', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        // Writing to the people they are closest to, without going looking
        // for a thread first.
        for (final Member m
            in profile.members
                .where((Member m) => m.joined && m.kin.close)
                .take(3))
          _Write(member: m, onTap: () => onWrite(m)),
      ],
    );
  }
}

/// The one question of the day. Dark so it is the only thing on the screen
/// that looks like it wants an answer.
class _Ask extends StatelessWidget {
  const _Ask({
    required this.answered,
    required this.onPick,
    required this.onSpeak,
  });

  final String? answered;
  final ValueChanged<String> onPick;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final String? said = answered;

    return AnimatedSize(
      duration: Motion.press,
      curve: Motion.pressCurve,
      alignment: Alignment.topCenter,
      child: Container(
        padding: const EdgeInsets.all(Sizes.panelPad),
        decoration: BoxDecoration(
          color: Palette.disc,
          borderRadius: BorderRadius.circular(Sizes.panelRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: said == null
              ? <Widget>[
                  const Text('How are you today?', style: Fonts.panelTitle),
                  const SizedBox(height: Sizes.blockGap - 4),
                  _Answer(
                    label: "I'm well",
                    filled: true,
                    onTap: () => onPick('well'),
                  ),
                  const SizedBox(height: Sizes.stackGap - 2),
                  _Answer(
                    label: 'Not so good',
                    filled: false,
                    onTap: () => onPick('not so good'),
                  ),
                  const SizedBox(height: Sizes.stackGap + 2),
                  _Speak(onTap: onSpeak),
                ]
              : <Widget>[
                  Text(
                    said == 'well'
                        ? "You said you're well today."
                        : 'You said today is not so good.',
                    style: Fonts.panelTitle,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your family has been told. Nothing else is shared.',
                    style: Fonts.panelSub,
                  ),
                  const SizedBox(height: Sizes.blockGap - 6),
                  _Speak(label: 'Say something instead', onTap: onSpeak),
                ],
        ),
      ),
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
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      label: label,
      child: Container(
        height: Sizes.btnH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Palette.mintBtn : Colors.transparent,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled
              ? null
              : Border.all(color: Palette.onDark.withValues(alpha: 0.35)),
        ),
        child: Text(
          label,
          style: Fonts.panelBtn.copyWith(
            fontSize: 19,
            color: filled ? Palette.disc : Palette.onDark,
          ),
        ),
      ),
    );
  }
}

class _Speak extends StatelessWidget {
  const _Speak({required this.onTap, this.label = 'Or tell them yourself'});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.mic_none_rounded,
              size: 17,
              color: Palette.onDarkSoft,
            ),
            const SizedBox(width: 8),
            Text(label, style: Fonts.panelFoot.copyWith(fontSize: 14.5)),
          ],
        ),
      ),
    );
  }
}

/// Someone has sent something. One tap plays it — no thread to find first.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: 'Play the letter from ${member.name}',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Palette.mintWash,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: Palette.mintEdge),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: Sizes.rowFace,
              height: Sizes.rowFace,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.field,
                shape: BoxShape.circle,
              ),
              child: Text(
                member.initial,
                style: Fonts.person.copyWith(
                  fontSize: 17,
                  color: Palette.accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.name,
                    style: Fonts.rowTitle.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Sent you a letter · ${member.letterLen ?? ''}',
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.disc,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                size: 24,
                color: Palette.onInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tap to say something to the people closest to them.
class _Write extends StatelessWidget {
  const _Write({required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: 'Write to ${member.name}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: <Widget>[
            Container(
              width: Sizes.rowFace - 4,
              height: Sizes.rowFace - 4,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.mintWash,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic_none_rounded,
                size: 19,
                color: Palette.accent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Send ${member.name} a letter',
                style: Fonts.rowTitle.copyWith(fontSize: 17),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Palette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}

/// An invitation waiting to be understood. It never decides anything on the
/// home screen — it only offers to explain itself.
class _Banner extends StatelessWidget {
  const _Banner({required this.invite, required this.onOpen});

  final Invitation invite;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Palette.mintWash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.mintEdge),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Palette.field,
              shape: BoxShape.circle,
            ),
            child: Text(
              invite.initial,
              style: Fonts.face.copyWith(fontSize: 15, color: Palette.accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  invite.title,
                  style: Fonts.rowTitle.copyWith(fontSize: 15.5),
                  maxLines: 2,
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap to see what it means',
                  style: Fonts.rowSub.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Tappable(
            onTap: onOpen,
            label: 'Open the invitation',
            child: Container(
              height: Sizes.pillH + 2,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.disc,
                borderRadius: BorderRadius.circular((Sizes.pillH + 2) / 2),
              ),
              child: Text('Open', style: Fonts.btn.copyWith(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
