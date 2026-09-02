import 'package:flutter/material.dart';

import '../auth/widgets/tappable.dart';
import '../family/widgets/bits.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'letter.dart';

class LettersScreen extends StatelessWidget {
  const LettersScreen({
    super.key,
    required this.threads,
    required this.people,
    required this.pad,
    required this.onOpen,
    required this.onStart,
    required this.onRecord,
  });

  final List<Thread> threads;
  final List<Member> people;
  final double pad;
  final ValueChanged<Thread> onOpen;
  final VoidCallback onStart;

  /// Straight into recording, with no thread chosen yet.
  final VoidCallback onRecord;

  int get _unread => threads.where((Thread t) => t.unread > 0).length;

  @override
  Widget build(BuildContext context) {
    final bool bare = threads.every((Thread t) => t.posts.isEmpty);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        Sizes.gutter,
        Sizes.stepGapY,
        Sizes.gutter,
        pad,
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: Text('LETTERS', style: Fonts.stamp)),
            if (_unread > 0) Pill(label: '$_unread unread', tone: Palette.dot),
          ],
        ),
        const SizedBox(height: Sizes.labelGap + 2),
        const Text('Your letters', style: Fonts.title),
        const SizedBox(height: Sizes.blockGap + 4),
        if (bare) _Blank(onStart: onStart) else ..._rows(),
        const SizedBox(height: Sizes.blockGap + 6),
        _Record(onTap: onRecord),
      ],
    );
  }

  List<Widget> _rows() {
    final List<Thread> shown = <Thread>[
      ...threads.where((Thread t) => t.everyone),
      ...threads.where((Thread t) => !t.everyone),
    ];

    return <Widget>[
      for (int i = 0; i < shown.length; i++)
        _Row(thread: shown[i], index: i, onTap: () => onOpen(shown[i])),
      const SizedBox(height: Sizes.blockGap),
      const Text(
        'A thread counts once, however many letters it holds — and stays '
        'counted until you open it.',
        style: Fonts.footer,
      ),
    ];
  }
}

/// The one thing an elder is most likely to want, kept at arm's reach and
/// large enough to hit without aiming.
class _Record extends StatelessWidget {
  const _Record({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: 'Record a letter',
      child: Container(
        height: Sizes.btnH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Palette.ink,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.mic_none_rounded, size: 21, color: Palette.onInk),
            const SizedBox(width: 10),
            Text('Record a letter', style: Fonts.btn.copyWith(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

class _Blank extends StatelessWidget {
  const _Blank({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const SizedBox(height: Sizes.headlineGap),
        Container(
          width: 74,
          height: 74,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Palette.mintWash,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mail_outline_rounded,
            size: 28,
            color: Palette.accent,
          ),
        ),
        const SizedBox(height: Sizes.blockGap + 2),
        const Text('No letters yet', style: Fonts.comingTitle),
        const SizedBox(height: Sizes.stackGap - 4),
        const Text(
          'Write or record the first one. A letter waits for them — '
          'it never rings.',
          style: Fonts.lead,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Sizes.blockGap + 4),
        Tappable(
          onTap: onStart,
          label: 'Start a letter',
          child: Container(
            height: Sizes.actH + 6,
            padding: const EdgeInsets.symmetric(horizontal: 26),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.ink,
              borderRadius: BorderRadius.circular((Sizes.actH + 6) / 2),
            ),
            child: const Text('Start a letter', style: Fonts.btn),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.thread, required this.index, required this.onTap});

  final Thread thread;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Member? m = thread.member;
    final bool waiting = thread.waiting;

    return Tappable(
      onTap: onTap,
      label: thread.name,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: <Widget>[
            Opacity(
              opacity: waiting ? 0.6 : 1,
              child: m == null
                  ? Container(
                      width: Sizes.rowFace,
                      height: Sizes.rowFace,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Palette.disc,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Palette.orb,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : Face(member: m, index: index - 1, size: Sizes.rowFace),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    thread.name,
                    style: waiting
                        ? Fonts.rowTitle.copyWith(color: Palette.inkFaint)
                        : Fonts.rowTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    thread.line,
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(thread.when, style: Fonts.count),
                const SizedBox(height: 6),
                if (thread.unread > 0)
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.disc,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${thread.unread}',
                      style: Fonts.badge.copyWith(color: Palette.onInk),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
