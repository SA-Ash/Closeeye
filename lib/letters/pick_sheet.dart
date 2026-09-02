import 'package:flutter/material.dart';

import '../space/member.dart';
import '../space/presence.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';

class PickResult {
  const PickResult.person(this.member) : fresh = false;

  const PickResult.fresh() : member = null, fresh = true;

  final Member? member;
  final bool fresh;
}

Future<PickResult?> openPickSheet(BuildContext context, List<Member> people) {
  return showModalBottomSheet<PickResult>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext context) => _Sheet(people: people),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.people});

  final List<Member> people;

  @override
  Widget build(BuildContext context) {
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;

    return Padding(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 12, Sizes.gutter, pad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: Sizes.blockGap),
          const Text('Who is the letter for?', style: Fonts.sheetTitle),
          const SizedBox(height: 8),
          const Text(
            'Anyone in your space, joined or still invited.',
            style: Fonts.lead,
          ),
          const SizedBox(height: Sizes.blockGap),
          const Text('IN YOUR FAMILY', style: Fonts.stamp),
          const SizedBox(height: Sizes.stackGap - 4),
          for (int i = 0; i < people.length; i++)
            _Row(
              member: people[i],
              index: i,
              onTap: () =>
                  Navigator.of(context).pop(PickResult.person(people[i])),
            ),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(const PickResult.fresh()),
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
                    child: const Icon(
                      Icons.add,
                      size: 20,
                      color: Palette.accent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Add someone new', style: Fonts.rowTitle),
                        SizedBox(height: 3),
                        Text('Invite them, then write', style: Fonts.rowSub),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.member, required this.index, required this.onTap});

  final Member member;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool joined = member.joined;
    final Tint tint = Tints.of(index, member.presence);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: <Widget>[
            Opacity(
              opacity: joined ? 1 : 0.6,
              child: Container(
                width: Sizes.rowFace,
                height: Sizes.rowFace,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.face,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  member.initial,
                  style: Fonts.person.copyWith(fontSize: 16, color: tint.ink),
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
                    style: joined
                        ? Fonts.rowTitle
                        : Fonts.rowTitle.copyWith(color: Palette.inkMuted),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    joined
                        ? member.place
                        : '${member.kin.label} · one letter only until '
                              '${member.kin.lower} joins',
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              joined ? 'JOINED' : 'INVITED',
              style: Fonts.badge.copyWith(
                color: joined ? Palette.accent : Palette.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
