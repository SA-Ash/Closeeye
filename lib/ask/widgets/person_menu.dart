import 'package:flutter/material.dart';

import '../../space/member.dart';
import '../../space/presence.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../conversation.dart';

Future<Subject?> openPersonMenu(
  BuildContext context, {
  required List<Member> people,
  required Subject current,
}) {
  return showModalBottomSheet<Subject>(
    context: context,
    backgroundColor: Palette.canvas,
    barrierColor: Palette.ink.withValues(alpha: 0.4),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext context) => _Menu(people: people, current: current),
  );
}

class _Menu extends StatelessWidget {
  const _Menu({required this.people, required this.current});

  final List<Member> people;
  final Subject current;

  @override
  Widget build(BuildContext context) {
    final List<Member> joined = people.where((Member m) => m.joined).toList();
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
          const SizedBox(height: Sizes.blockGap - 4),
          _Row(
            subject: const Subject.family(),
            on: current.family,
            index: -1,
            onTap: () => Navigator.of(context).pop(const Subject.family()),
          ),
          for (int i = 0; i < joined.length; i++)
            _Row(
              subject: Subject(joined[i]),
              on: current.member == joined[i],
              index: i,
              onTap: () => Navigator.of(context).pop(Subject(joined[i])),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.subject,
    required this.on,
    required this.index,
    required this.onTap,
  });

  final Subject subject;
  final bool on;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Member? m = subject.member;
    final Tint tint = m == null ? Tints.mint : Tints.of(index, m.presence);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: on ? Palette.mintWash : Colors.transparent,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: m == null ? Palette.disc : tint.face,
                shape: BoxShape.circle,
              ),
              child: m == null
                  ? Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Palette.orb,
                        shape: BoxShape.circle,
                      ),
                    )
                  : Text(
                      m.initial,
                      style: Fonts.person.copyWith(
                        fontSize: 16,
                        color: tint.ink,
                      ),
                    ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(subject.name, style: Fonts.rowTitle),
                  const SizedBox(height: 2),
                  Text(
                    subject.line,
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (on) const Icon(Icons.check, size: 18, color: Palette.accent),
          ],
        ),
      ),
    );
  }
}
