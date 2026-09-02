import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../space/member.dart';
import '../space/presence.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';

/// Who a letter is for. A null [member] means the whole family thread.
@immutable
class Chosen {
  const Chosen(this.member);

  const Chosen.everyone() : member = null;

  final Member? member;

  bool get everyone => member == null;

  String get name => member?.name ?? 'Whole Family';
}

/// The overlay for choosing who a letter goes to. Whole Family sits first
/// because it is the answer most often wanted.
Future<Chosen?> openChooseSheet(
  BuildContext context, {
  required List<Member> people,
  Chosen? current,
  String label = 'WHO IS IT FOR',
}) {
  return showModalBottomSheet<Chosen>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Palette.ink.withValues(alpha: 0.4),
    isScrollControlled: true,
    builder: (BuildContext sheet) =>
        _Choose(people: people, current: current, label: label),
  );
}

class _Choose extends StatelessWidget {
  const _Choose({
    required this.people,
    required this.current,
    required this.label,
  });

  final List<Member> people;
  final Chosen? current;
  final String label;

  @override
  Widget build(BuildContext context) {
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.stackGap;

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, pad),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.panelRadius),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.cardPad + 2,
                  Sizes.blockGap - 2,
                  Sizes.cardPad,
                  Sizes.stackGap,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: Fonts.stamp),
                    const SizedBox(height: Sizes.helperGap),
                    const Text('Choose someone', style: Fonts.sheetTitle),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: <Widget>[
                    _Row(
                      chosen: const Chosen.everyone(),
                      on: current?.everyone ?? false,
                      index: -1,
                      onTap: () =>
                          Navigator.of(context).pop(const Chosen.everyone()),
                    ),
                    for (int i = 0; i < people.length; i++)
                      _Row(
                        chosen: Chosen(people[i]),
                        on: current?.member == people[i],
                        index: i,
                        onTap: () =>
                            Navigator.of(context).pop(Chosen(people[i])),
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

class _Row extends StatelessWidget {
  const _Row({
    required this.chosen,
    required this.on,
    required this.index,
    required this.onTap,
  });

  final Chosen chosen;
  final bool on;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Member? m = chosen.member;
    final bool waiting = m != null && !m.joined;
    final Tint tint = m == null ? Tints.mint : Tints.of(index, m.presence);

    return Tappable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      label: chosen.name,
      child: Container(
        color: on ? Palette.mintWash : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.cardPad,
          vertical: 12,
        ),
        child: Row(
          children: <Widget>[
            Opacity(
              opacity: waiting ? 0.55 : 1,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: m == null ? Palette.halo : tint.face,
                  shape: BoxShape.circle,
                ),
                child: m == null
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Palette.accent,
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
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    chosen.name,
                    style: waiting
                        ? Fonts.rowTitle.copyWith(color: Palette.inkMuted)
                        : Fonts.rowTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    m == null
                        ? 'Everyone who has joined'
                        : waiting
                        ? '${m.kin.label} · invite pending'
                        : m.place,
                    style: waiting
                        ? Fonts.rowSub.copyWith(color: Palette.gold)
                        : Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (on) ...<Widget>[
              const SizedBox(width: 10),
              const Icon(Icons.check, size: 19, color: Palette.accent),
            ],
          ],
        ),
      ),
    );
  }
}
