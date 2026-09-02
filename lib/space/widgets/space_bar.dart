import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class AskBar extends StatelessWidget {
  const AskBar({super.key, required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hint,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: Sizes.askH,
          padding: const EdgeInsets.fromLTRB(20, 0, 6, 0),
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.askRadius),
            border: Border.all(color: Palette.line),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  hint,
                  style: Fonts.ask,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Orb(size: Sizes.askOrb),
            ],
          ),
        ),
      ),
    );
  }
}

class Orb extends StatelessWidget {
  const Orb({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Palette.disc,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: size * 0.3,
        height: size * 0.3,
        decoration: const BoxDecoration(
          color: Palette.orb,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

enum SpaceTab { home, family, ask, letters, you }

class SpaceNav extends StatelessWidget {
  const SpaceNav({
    super.key,
    required this.tab,
    required this.onTab,
    this.unread = 0,
  });

  final SpaceTab tab;
  final ValueChanged<SpaceTab> onTab;
  final int unread;

  static const Map<SpaceTab, IconData> _icons = <SpaceTab, IconData>{
    SpaceTab.home: Icons.home_outlined,
    SpaceTab.family: Icons.people_outline_rounded,
    SpaceTab.letters: Icons.mail_outline_rounded,
    SpaceTab.you: Icons.person_outline_rounded,
  };

  static const Map<SpaceTab, IconData> _iconsOn = <SpaceTab, IconData>{
    SpaceTab.home: Icons.home_rounded,
    SpaceTab.family: Icons.people_rounded,
    SpaceTab.letters: Icons.mail_rounded,
    SpaceTab.you: Icons.person_rounded,
  };

  static const Map<SpaceTab, String> _labels = <SpaceTab, String>{
    SpaceTab.home: 'Home',
    SpaceTab.family: 'Family',
    SpaceTab.ask: 'Ask',
    SpaceTab.letters: 'Letters',
    SpaceTab.you: 'You',
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Sizes.navH + Sizes.orbRise,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: Sizes.navH,
              decoration: BoxDecoration(
                color: Palette.tabPill,
                borderRadius: BorderRadius.circular(Sizes.navRadius),
                border: Border.all(color: Palette.line),
              ),
              child: Row(
                children: <Widget>[
                  for (final SpaceTab t in SpaceTab.values)
                    Expanded(
                      child: _Tab(
                        label: _labels[t]!,
                        on: tab == t,
                        onTap: () => onTab(t),
                        top: t == SpaceTab.ask
                            ? const _AskOrb()
                            : _Glyph(
                                icon: (tab == t ? _iconsOn[t] : _icons[t])!,
                                on: tab == t,
                                badge: t == SpaceTab.letters ? unread : 0,
                              ),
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

class _Glyph extends StatelessWidget {
  const _Glyph({required this.icon, required this.on, required this.badge});

  final IconData icon;
  final bool on;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(icon, size: 22, color: on ? Palette.accent : Palette.inkMuted),
        if (badge > 0)
          Positioned(
            right: -7,
            top: -5,
            child: Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.disc,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$badge',
                style: Fonts.badge.copyWith(
                  fontSize: 8.5,
                  color: Palette.onInk,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.on,
    required this.onTap,
    required this.top,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final Widget top;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              height: Sizes.navSlot,
              child: Center(child: top),
            ),
            const SizedBox(height: Sizes.navGap),
            Text(label, style: on ? Fonts.navOn : Fonts.nav),
          ],
        ),
      ),
    );
  }
}

class _AskOrb extends StatelessWidget {
  const _AskOrb();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Sizes.orbHalo,
      height: Sizes.navSlot,
      child: OverflowBox(
        maxWidth: Sizes.orbHalo,
        maxHeight: Sizes.orbHalo,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: Sizes.orbHalo,
          height: Sizes.orbHalo,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Palette.halo,
            shape: BoxShape.circle,
          ),
          child: Container(
            width: Sizes.orbDisc,
            height: Sizes.orbDisc,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Palette.disc,
              shape: BoxShape.circle,
            ),
            child: Container(
              width: Sizes.orbDot,
              height: Sizes.orbDot,
              decoration: const BoxDecoration(
                color: Palette.orb,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
