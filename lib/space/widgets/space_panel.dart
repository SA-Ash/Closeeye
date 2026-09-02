import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../member.dart';

class SpacePanel extends StatelessWidget {
  const SpacePanel({
    super.key,
    required this.crown,
    required this.title,
    required this.sub,
    required this.body,
    required this.action,
    required this.foot,
    required this.onAction,
    this.mintCrown = false,
  });

  final String crown;
  final String title;
  final String sub;
  final String body;
  final String action;
  final String foot;
  final VoidCallback onAction;
  final bool mintCrown;

  factory SpacePanel.blank({required VoidCallback onAdd}) {
    return SpacePanel(
      crown: '+',
      title: 'Add your first person',
      sub: 'One person is enough to start',
      body:
          "Choose someone you'd like to stay close to. Their check-ins "
          'and letters will land right here.',
      action: 'Add someone',
      foot: 'You can add more any time',
      onAction: onAdd,
    );
  }

  factory SpacePanel.letter({
    required Member m,
    required VoidCallback onListen,
  }) {
    return SpacePanel(
      crown: m.initial,
      mintCrown: true,
      title: m.name,
      sub: '${m.kin.label} · ${m.note ?? m.status(DateTime.now())}',
      body: m.brief ?? '',
      action: 'Listen to ${m.kin.owns} letter',
      foot: 'Or plan ${m.kin.owns} birthday first',
      onAction: onListen,
    );
  }

  factory SpacePanel.waiting({
    required Member m,
    required DateTime now,
    required VoidCallback onInvite,
  }) {
    return SpacePanel(
      crown: m.initial,
      mintCrown: true,
      title: m.name,
      sub: '${m.kin.label} · invited ${m.ago(now)}',
      body:
          '${m.kin.they} ${m.kin.hasnt} joined yet. Once ${m.kin.lower} '
          '${m.kin.does}, ${m.kin.owns} check-ins and voice letters will '
          'appear right here.',
      action: 'Send ${m.name} the invite again',
      foot: 'Or share a link instead',
      onAction: onInvite,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Sizes.panelRadius),
      child: ColoredBox(
        color: Palette.disc,
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -Sizes.glowD * 0.27,
              top: -Sizes.glowD * 0.5,
              child: Container(
                width: Sizes.glowD,
                height: Sizes.glowD,
                decoration: const BoxDecoration(
                  color: Palette.discGlow,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Sizes.panelPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: Sizes.crownD,
                        height: Sizes.crownD,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: mintCrown
                              ? Palette.mintFace
                              : Palette.discSoft,
                          shape: BoxShape.circle,
                        ),
                        child: crown == '+'
                            ? const Icon(
                                Icons.add,
                                size: 20,
                                color: Palette.plusGlyph,
                              )
                            : Text(
                                crown,
                                style: Fonts.person.copyWith(
                                  fontSize: 19,
                                  color: mintCrown
                                      ? Palette.disc
                                      : Palette.onDarkSoft,
                                ),
                              ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title,
                              style: Fonts.panelTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(sub, style: Fonts.panelSub),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sizes.blockGap - 4),
                  Text(body, style: Fonts.panelBody),
                  const SizedBox(height: Sizes.blockGap),
                  Tappable(
                    onTap: onAction,
                    label: action,
                    child: Container(
                      height: Sizes.fieldH,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Palette.mintBtn,
                        borderRadius: BorderRadius.circular(Sizes.fieldRadius),
                      ),
                      child: Text(
                        action,
                        style: Fonts.panelBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(height: Sizes.helperGap + 4),
                  Text(
                    foot,
                    style: Fonts.panelFoot,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
