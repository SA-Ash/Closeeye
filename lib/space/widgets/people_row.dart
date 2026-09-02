import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../member.dart';
import '../presence.dart';
import 'dashed_box.dart';

class PeopleRow extends StatelessWidget {
  const PeopleRow({
    super.key,
    required this.you,
    required this.members,
    required this.onAdd,
  });

  final String you;
  final List<Member> members;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          if (members.isEmpty)
            _Face(
              letter: you.isEmpty ? '?' : you[0].toUpperCase(),
              face: Palette.disc,
              letterColor: Palette.orb,
              dot: Palette.dot,
              name: 'You',
              sub: "That's you",
            )
          else
            for (int i = 0; i < members.length; i++)
              _Face(
                letter: members[i].initial,
                face: Tints.of(i, members[i].presence).face,
                letterColor: Tints.of(i, members[i].presence).ink,
                dot: members[i].presence.dot,
                name: members[i].name,
                sub: members[i].status(DateTime.now()),
                subColor: members[i].presence.tone,
              ),
          _AddFace(onTap: onAdd),
        ],
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({
    required this.letter,
    required this.face,
    required this.letterColor,
    required this.dot,
    required this.name,
    required this.sub,
    this.subColor,
  });

  final String letter;
  final Color face;
  final Color letterColor;
  final Color dot;
  final String name;
  final String sub;
  final Color? subColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Sizes.faceGap),
      child: SizedBox(
        width: 84,
        child: Column(
          children: <Widget>[
            SizedBox(
              width: Sizes.faceD,
              height: Sizes.faceD,
              child: Stack(
                children: <Widget>[
                  Container(
                    width: Sizes.faceD,
                    height: Sizes.faceD,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: face,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      letter,
                      style: Fonts.person.copyWith(
                        fontSize: 24,
                        color: letterColor,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 1,
                    bottom: 3,
                    child: Container(
                      width: Sizes.liveD,
                      height: Sizes.liveD,
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                        border: Border.all(color: Palette.canvas, width: 2.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              name,
              style: Fonts.face,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              sub,
              style: subColor == null
                  ? Fonts.faceSub
                  : Fonts.faceSub.copyWith(color: subColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddFace extends StatelessWidget {
  const _AddFace({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add someone else',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 84,
          child: Column(
            children: <Widget>[
              DashedBox(
                radius: Sizes.faceD / 2,
                child: const SizedBox(
                  width: Sizes.faceD,
                  height: Sizes.faceD,
                  child: Icon(Icons.add, size: 22, color: Palette.inkFaint),
                ),
              ),
              const SizedBox(height: 9),
              const Text('Add', style: Fonts.face),
              const SizedBox(height: 3),
              const Text('Someone dear', style: Fonts.faceSub),
            ],
          ),
        ),
      ),
    );
  }
}
