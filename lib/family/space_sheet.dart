import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../setup/profile.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'space.dart';

/// What came back from the switcher: a space to move to, or a request to
/// join a new one.
@immutable
class SpacePick {
  const SpacePick.at(this.index) : join = false;
  const SpacePick.join() : index = -1, join = true;

  final int index;
  final bool join;
}

/// The space switcher. It also carries the rule that makes the whole model
/// make sense — you can be looked after in one space only.
Future<SpacePick?> openSpaceSheet(BuildContext context, Profile profile) {
  return showModalBottomSheet<SpacePick>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext sheet) => _SpaceSheet(profile: profile),
  );
}

class _SpaceSheet extends StatelessWidget {
  const _SpaceSheet({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;
    final List<Space> all = profile.spaces;
    final List<int> mine = <int>[];
    final List<int> joined = <int>[];
    for (int i = 0; i < all.length; i++) {
      (all[i].mine ? mine : joined).add(i);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(height: 12),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: Palette.track,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(
                Sizes.gutter,
                Sizes.blockGap,
                Sizes.gutter,
                pad,
              ),
              children: <Widget>[
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Palette.field,
                    borderRadius: BorderRadius.circular(Sizes.cardRadius),
                    border: Border.all(color: Palette.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _Label(text: 'YOU LOOK AFTER', first: true),
                      for (final int i in mine)
                        _Row(
                          space: all[i],
                          on: i == profile.spaceAt,
                          onTap: () =>
                              Navigator.of(context).pop(SpacePick.at(i)),
                        ),
                      _Label(
                        text: joined.isEmpty
                            ? 'YOU HAVE NOT JOINED ANY'
                            : "YOU'VE JOINED · ${joined.length} OF "
                                  '${Space.joinCap}',
                      ),
                      for (final int i in joined)
                        _Row(
                          space: all[i],
                          on: i == profile.spaceAt,
                          onTap: () =>
                              Navigator.of(context).pop(SpacePick.at(i)),
                        ),
                      _Join(
                        on: profile.canJoin,
                        onTap: () =>
                            Navigator.of(context).pop(const SpacePick.join()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Sizes.stackGap + 2),
                Container(
                  padding: const EdgeInsets.all(Sizes.cardPad),
                  decoration: BoxDecoration(
                    color: Palette.field,
                    borderRadius: BorderRadius.circular(Sizes.cardRadius),
                    border: Border.all(color: Palette.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'You can be looked after in one space only.',
                        style: Fonts.rowTitle.copyWith(
                          fontSize: 16.5,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: Sizes.helperGap),
                      Text(
                        'Joining another space lets you write and see who is '
                        'present — care stays where it began. You can join up '
                        'to ${Space.joinCap}.',
                        style: Fonts.lead,
                      ),
                    ],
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

class _Label extends StatelessWidget {
  const _Label({required this.text, this.first = false});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(Sizes.fieldPad, first ? 14 : 16, 14, 8),
      decoration: first
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: Palette.line)),
            ),
      child: Text(text, style: Fonts.stamp),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.space, required this.on, required this.onTap});

  final Space space;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: "${space.owner}'s space",
      child: Container(
        color: on ? Palette.mintWash : Colors.transparent,
        padding: const EdgeInsets.fromLTRB(Sizes.fieldPad, 12, 14, 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? Palette.accent : Palette.mute,
                shape: BoxShape.circle,
              ),
              child: Text(
                space.initial,
                style: Fonts.face.copyWith(
                  fontSize: 15,
                  color: on ? Palette.onInk : Palette.inkSoft,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "${space.owner}'s space",
                    style: Fonts.rowTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    space.line,
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              on ? Icons.check_rounded : Icons.chevron_right_rounded,
              size: 20,
              color: on ? Palette.accent : Palette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}

class _Join extends StatelessWidget {
  const _Join({required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: on ? onTap : null,
      label: 'Join with a code',
      child: Container(
        padding: const EdgeInsets.fromLTRB(Sizes.fieldPad, 14, 14, 16),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Palette.line)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: on ? Palette.line : Palette.line),
              ),
              child: Icon(
                Icons.add,
                size: 18,
                color: on ? Palette.accent : Palette.inkFaint,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                on ? 'Join with a code' : 'You have joined the most you can',
                style: Fonts.rowTitle.copyWith(
                  color: on ? Palette.ink : Palette.inkFaint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The pill in the header. Tapping it opens the switcher.
class SpacePill extends StatelessWidget {
  const SpacePill({
    super.key,
    required this.space,
    required this.open,
    required this.onTap,
  });

  final Space space;

  /// True while the switcher is showing, so the pill reads as the thing that
  /// opened it.
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      label: '${space.short} space, switch space',
      child: Container(
        height: Sizes.pillH + 4,
        padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
        decoration: BoxDecoration(
          color: open ? Palette.mint : Palette.field,
          borderRadius: BorderRadius.circular((Sizes.pillH + 4) / 2),
          border: Border.all(color: open ? Palette.mint : Palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              space.short,
              style: Fonts.option.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: open ? Palette.accent : Palette.ink,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: open ? Palette.accent : Palette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}
