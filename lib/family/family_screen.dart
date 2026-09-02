import 'package:flutter/material.dart';

import '../auth/widgets/tappable.dart';
import '../space/member.dart';
import '../elder/invitation.dart';
import '../space/presence.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'care.dart';
import 'kin.dart';
import 'space.dart';
import 'space_sheet.dart';
import 'widgets/bits.dart';
import 'widgets/care_bits.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({
    super.key,
    required this.space,
    required this.pad,
    required this.onAdd,
    required this.onOpen,
    required this.onListen,
    required this.onReply,
    required this.onSwitch,
    this.switching = false,
    this.elder = false,
    this.invite,
    this.onClearNote,
  });

  final Space space;
  final double pad;
  final VoidCallback onAdd;
  final ValueChanged<int> onOpen;
  final ValueChanged<Member> onListen;
  final ValueChanged<Member> onReply;
  final VoidCallback onSwitch;
  final bool switching;

  /// The person being looked after sees their people plainly: no care, no
  /// sections, nothing to arrange.
  final bool elder;
  final Invitation? invite;
  final VoidCallback? onClearNote;

  List<Member> get _people => space.people;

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
        if (elder)
          const Text('YOUR FAMILY', style: Fonts.stamp)
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(space.stamp, style: Fonts.stamp),
                ),
              ),
              SpacePill(space: space, open: switching, onTap: onSwitch),
            ],
          ),
        const SizedBox(height: Sizes.labelGap + 2),
        Text(elder ? 'Your people' : space.title, style: Fonts.title),
        const SizedBox(height: Sizes.blockGap),
        if (elder)
          _Plain(
            people: _people,
            invite: invite,
            onOpen: onOpen,
            onClearNote: onClearNote,
          )
        else if (!space.mine)
          _Guest(space: space, onOpen: onOpen)
        else if (_people.isEmpty)
          _Empty(onAdd: onAdd)
        else if (_people.length == 1)
          _Solo(
            member: _people.first,
            onAdd: onAdd,
            onListen: () => onListen(_people.first),
            onReply: () => onReply(_people.first),
          )
        else
          _Split(members: _people, onOpen: onOpen, onAdd: onAdd),
      ],
    );
  }
}

/// The family as the person being looked after sees it. Divided the same
/// way as the family side, but by closeness rather than by who pays — a
/// partner and grandchildren sit apart from neighbours. No plans, no money,
/// nothing to decide.
class _Plain extends StatelessWidget {
  const _Plain({
    required this.people,
    required this.invite,
    required this.onOpen,
    required this.onClearNote,
  });

  final List<Member> people;
  final Invitation? invite;
  final ValueChanged<int> onOpen;
  final VoidCallback? onClearNote;

  @override
  Widget build(BuildContext context) {
    final Invitation? ask = invite;
    final bool note = ask != null && ask.state == Asked.declined && !ask.noted;

    // Closeness comes from the relationship, not from how the row is
    // labelled — a husband is a husband however his line reads.
    final List<int> near = <int>[];
    final List<int> wider = <int>[];
    for (int i = 0; i < people.length; i++) {
      (people[i].kin.close ? near : wider).add(i);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (note) ...<Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            decoration: BoxDecoration(
              color: Palette.field,
              borderRadius: BorderRadius.circular(Sizes.cardRadius),
              border: Border.all(color: Palette.line),
            ),
            child: Row(
              children: <Widget>[
                Tappable(
                  onTap: onClearNote,
                  label: 'Clear this note',
                  child: const SizedBox(
                    width: 26,
                    height: 26,
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Palette.inkFaint,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(ask.declinedNote, style: Fonts.lead)),
              ],
            ),
          ),
          const SizedBox(height: Sizes.blockGap - 4),
        ],
        if (near.isNotEmpty) ...<Widget>[
          const Text('CLOSEST TO YOU', style: Fonts.stamp),
          const SizedBox(height: Sizes.helperGap),
          for (final int i in near)
            _Kin(member: people[i], index: i, onTap: () => onOpen(i)),
          const SizedBox(height: Sizes.blockGap - 4),
        ],
        if (wider.isNotEmpty) ...<Widget>[
          const Text('ALSO IN YOUR SPACE', style: Fonts.stamp),
          const SizedBox(height: Sizes.helperGap),
          for (final int i in wider)
            _Kin(member: people[i], index: i, onTap: () => onOpen(i)),
        ],
      ],
    );
  }
}

/// A person as the elder sees them: who they are, where they are, and
/// whether they are about. Never anything about a plan.
class _Kin extends StatelessWidget {
  const _Kin({required this.member, required this.index, required this.onTap});

  final Member member;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool here = member.joined && member.presence.isLive;

    return Tappable(
      onTap: onTap,
      label: member.name,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: <Widget>[
            Face(member: member, index: index, size: Sizes.rowFace),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.name,
                    style: Fonts.rowTitle.copyWith(fontSize: 18),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    member.place,
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (here) ...<Widget>[
              const SizedBox(width: 10),
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Palette.dot,
                  shape: BoxShape.circle,
                ),
              ),
            ],
            const SizedBox(width: 8),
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

/// A space someone else opened. You can write and see who is about. Their
/// check-ins and their care are not yours, and the screen says so plainly
/// rather than showing you doors that do not open.
class _Guest extends StatelessWidget {
  const _Guest({required this.space, required this.onOpen});

  final Space space;
  final ValueChanged<int> onOpen;

  static const List<String> _cannot = <String>[
    'See their check-ins or visit notes',
    'Arrange care or add someone new',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(Sizes.cardPad),
          decoration: BoxDecoration(
            color: Palette.amber,
            borderRadius: BorderRadius.circular(Sizes.cardRadius),
            border: Border.all(color: Palette.amberEdge),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: Palette.gold,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  "You're here as a ${space.role.label.toLowerCase()}. You "
                  "can write and see who's present — not their check-ins or "
                  'care.',
                  style: Fonts.lead.copyWith(color: Palette.inkSoft),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sizes.blockGap),
        const Text('PEOPLE HERE', style: Fonts.stamp),
        const SizedBox(height: Sizes.helperGap),
        for (int i = 0; i < space.people.length; i++)
          _Row(
            member: space.people[i],
            index: i,
            showCare: false,
            guest: true,
            onTap: () => onOpen(i),
          ),
        const SizedBox(height: Sizes.blockGap),
        const Text('WHAT YOU CANNOT DO HERE', style: Fonts.stamp),
        const SizedBox(height: Sizes.helperGap + 2),
        for (final String line in _cannot) ...<Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: Sizes.fieldPad,
              vertical: 15,
            ),
            decoration: BoxDecoration(
              color: Palette.field,
              borderRadius: BorderRadius.circular(Sizes.actRadius),
              border: Border.all(color: Palette.line),
            ),
            child: Text(
              line,
              style: Fonts.rowTitle.copyWith(
                fontWeight: FontWeight.w500,
                color: Palette.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: Sizes.stackGap - 2),
        ],
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const SizedBox(height: Sizes.headlineGap),
        const SizedBox(
          width: Sizes.emptyD,
          height: Sizes.emptyD * 0.62,
          child: CustomPaint(painter: _Rings()),
        ),
        const SizedBox(height: Sizes.blockGap + 4),
        const Text(
          'No one here yet.',
          style: Fonts.comingTitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Sizes.stackGap - 4),
        const Text(
          "Add the first person you'd like to stay close to. "
          'Their letters and check-ins will land here.',
          style: Fonts.lead,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Sizes.blockGap + 4),
        _AddPill(onTap: onAdd),
      ],
    );
  }
}

class _Rings extends CustomPainter {
  const _Rings();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = Palette.inkFaint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final double r = size.height / 2 - 1;
    canvas
      ..drawCircle(Offset(size.width / 2 - r * 0.55, size.height / 2), r, p)
      ..drawCircle(Offset(size.width / 2 + r * 0.55, size.height / 2), r, p);
  }

  @override
  bool shouldRepaint(_Rings old) => false;
}

class _AddPill extends StatelessWidget {
  const _AddPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Tappable(
        onTap: onTap,
        label: 'Add someone',
        child: Container(
          height: Sizes.actH,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.actH / 2),
            border: Border.all(color: Palette.line),
          ),
          child: const Text('+ Add someone', style: Fonts.option),
        ),
      ),
    );
  }
}

class _Solo extends StatelessWidget {
  const _Solo({
    required this.member,
    required this.onAdd,
    required this.onListen,
    required this.onReply,
  });

  final Member member;
  final VoidCallback onAdd;
  final VoidCallback onListen;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    final bool fresh = member.share == Share.fresh;
    final Kin kin = member.kin;

    return Column(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(
            Sizes.cardPad,
            Sizes.blockGap + 4,
            Sizes.cardPad,
            Sizes.blockGap,
          ),
          decoration: BoxDecoration(
            color: fresh ? Palette.mintWash : Palette.field,
            borderRadius: BorderRadius.circular(Sizes.panelRadius),
            border: Border.all(color: fresh ? Palette.mintEdge : Palette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Face(
                  member: member,
                  index: 0,
                  size: Sizes.bigFace * 0.72,
                ),
              ),
              const SizedBox(height: Sizes.stackGap + 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    member.name,
                    style: Fonts.comingTitle.copyWith(fontSize: 19),
                  ),
                  if (fresh) ...<Widget>[
                    const SizedBox(width: 8),
                    const NewTag(),
                  ],
                ],
              ),
              const SizedBox(height: 5),
              Text(
                fresh
                    ? 'Left a voice letter this afternoon · '
                          '${member.letterLen ?? ''}'
                    : member.place,
                style: Fonts.lead,
                textAlign: TextAlign.center,
              ),
              if (!fresh) ...<Widget>[
                const SizedBox(height: Sizes.stackGap),
                Center(
                  child: Pill(label: 'Added ${member.since ?? 'just now'}'),
                ),
                const SizedBox(height: Sizes.blockGap - 4),
                Text(
                  'Nothing from ${kin.obj} yet. ${kin.their} check-ins and '
                  'voice letters will appear here.',
                  style: Fonts.lead,
                  textAlign: TextAlign.center,
                ),
              ] else ...<Widget>[
                const SizedBox(height: Sizes.blockGap),
                _Wide(
                  label: 'Listen to ${kin.owns} letter',
                  icon: Icons.play_arrow_rounded,
                  filled: true,
                  onTap: onListen,
                ),
                const SizedBox(height: Sizes.stackGap - 2),
                _Wide(
                  label: 'Write or record back',
                  filled: false,
                  onTap: onReply,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Sizes.blockGap + 4),
        _AddPill(onTap: onAdd),
      ],
    );
  }
}

class _Wide extends StatelessWidget {
  const _Wide({
    required this.label,
    required this.filled,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.fieldH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Palette.ink : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled ? null : Border.all(color: Palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20, color: Palette.onInk),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: filled
                  ? Fonts.btn
                  : Fonts.option.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// The whole point of your own space: the people you look after sit apart
/// from the people who are simply in the circle with you.
class _Split extends StatelessWidget {
  const _Split({
    required this.members,
    required this.onOpen,
    required this.onAdd,
  });

  final List<Member> members;
  final ValueChanged<int> onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final List<int> care = <int>[];
    final List<int> circle = <int>[];
    for (int i = 0; i < members.length; i++) {
      (members[i].care.mine ? care : circle).add(i);
    }
    // A plan that needs a card rises to the top of its own section.
    care.sort((int a, int b) {
      final int sa = members[a].care.stuck ? 0 : 1;
      final int sb = members[b].care.stuck ? 0 : 1;
      return sa == sb ? a - b : sa - sb;
    });
    // People still to accept an invite sit at the bottom of the circle.
    circle.sort((int a, int b) {
      final int ja = members[a].joined ? 0 : 1;
      final int jb = members[b].joined ? 0 : 1;
      return ja == jb ? a - b : ja - jb;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (care.isNotEmpty) ...<Widget>[
          _Header(
            label: 'LOOKING AFTER',
            trailing: _PlanCount(count: care.length),
          ),
          for (final int i in care)
            _Row(
              member: members[i],
              index: i,
              showCare: true,
              onTap: () => onOpen(i),
            ),
          const SizedBox(height: Sizes.stackGap),
          _Standing(members: <Member>[for (final int i in care) members[i]]),
          const SizedBox(height: Sizes.blockGap),
        ],
        if (circle.isNotEmpty) ...<Widget>[
          const _Header(label: 'IN THE CIRCLE WITH YOU'),
          for (final int i in circle)
            _Row(
              member: members[i],
              index: i,
              showCare: false,
              onTap: () => onOpen(i),
            ),
        ],
        const SizedBox(height: Sizes.stackGap - 4),
        Tappable(
          onTap: onAdd,
          label: 'Add someone dear',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: Sizes.rowFace,
                  height: Sizes.rowFace,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Palette.mintWash,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 20, color: Palette.accent),
                ),
                const SizedBox(width: 14),
                const Text('Add someone dear', style: Fonts.rowTitle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Every plan in one glance — what is running, what is resting, what needs a
/// card. Saves opening three people to find out.
class _Standing extends StatelessWidget {
  const _Standing({required this.members});

  final List<Member> members;

  @override
  Widget build(BuildContext context) {
    final List<Member> live = members
        .where((Member m) => m.care.standing != null)
        .toList();
    if (live.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.cardPad,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        children: <Widget>[
          for (final Member m in live)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: m.care.state.tone,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: Fonts.rowSub.copyWith(fontSize: 14),
                        children: <InlineSpan>[
                          TextSpan(
                            text: m.name,
                            style: const TextStyle(
                              color: Palette.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(text: ' · ${m.care.standing}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.label, this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Widget? side = trailing;

    return Padding(
      padding: const EdgeInsets.only(bottom: Sizes.helperGap),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: Fonts.stamp)),
          ?side,
        ],
      ),
    );
  }
}

class _PlanCount extends StatelessWidget {
  const _PlanCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Sizes.badgeH + 6,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular((Sizes.badgeH + 6) / 2),
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.shield_outlined, size: 12, color: Palette.inkMuted),
          const SizedBox(width: 6),
          Text(
            count == 1 ? '1 CARE PLAN' : '$count CARE PLANS',
            style: Fonts.stamp.copyWith(color: Palette.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.member,
    required this.index,
    required this.showCare,
    required this.onTap,
    this.guest = false,
  });

  final Member member;
  final int index;
  final bool showCare;
  final VoidCallback onTap;

  /// In someone else's space presence is all you get, so it leads.
  final bool guest;

  @override
  Widget build(BuildContext context) {
    final bool waiting = member.share == Share.pending;
    final bool live = member.presence.isLive && member.share == Share.fresh;

    return Opacity(
      opacity: waiting ? 0.55 : 1,
      child: Tappable(
        onTap: onTap,
        label: member.name,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: <Widget>[
              Face(member: member, index: index, size: Sizes.rowFace),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      member.name,
                      style: Fonts.rowTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      guest
                          ? member.here ?? member.place
                          : member.line ?? member.place,
                      style: waiting
                          ? Fonts.rowSub.copyWith(color: Palette.gold)
                          : Fonts.rowSub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (live) ...<Widget>[
                const SizedBox(width: 10),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Palette.dot,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
              if (showCare) ...<Widget>[
                const SizedBox(width: 10),
                CareMark(state: member.care.state),
              ] else ...<Widget>[
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Palette.inkFaint,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
