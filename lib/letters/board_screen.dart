import 'package:flutter/material.dart';

import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'letter.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({
    super.key,
    required this.member,
    required this.thread,
    required this.pad,
    required this.onBack,
    this.reports = false,
  });

  final Member member;
  final Thread thread;
  final double pad;
  final VoidCallback onBack;
  final bool reports;

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  late bool _docs = widget.reports;

  @override
  Widget build(BuildContext context) {
    final Member m = widget.member;
    final List<Letter> kept = widget.thread.memories;
    final List<Letter> files = widget.thread.docs;

    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, widget.pad),
      children: <Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onBack,
          child: SizedBox(
            height: Sizes.backH,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.arrow_back, size: 18, color: Palette.inkSoft),
                const SizedBox(width: 8),
                Text(m.name, style: Fonts.back),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sizes.stepGapY),
        Text("${m.name}'s board", style: Fonts.title),
        const SizedBox(height: Sizes.titleGap),
        Text(
          'Everything kept from ${m.kin.owns} moments on one side, '
          'paperwork on the other.',
          style: Fonts.lead,
        ),
        const SizedBox(height: Sizes.blockGap),
        Row(
          children: <Widget>[
            _Tab(
              label: 'Memories',
              on: !_docs,
              onTap: () => setState(() => _docs = false),
            ),
            _Tab(
              label: 'Reports',
              on: _docs,
              onTap: () => setState(() => _docs = true),
            ),
          ],
        ),
        const SizedBox(height: Sizes.blockGap),
        if (_docs) ..._files(files) else ..._kept(kept),
      ],
    );
  }

  List<Widget> _kept(List<Letter> kept) {
    if (kept.isEmpty) {
      return <Widget>[
        const Text('Nothing starred yet.', style: Fonts.comingTitle),
        const SizedBox(height: 8),
        const Text(
          'Hold any photo in a conversation to star it.',
          style: Fonts.lead,
        ),
      ];
    }
    return <Widget>[
      const Text('THIS MONTH', style: Fonts.stamp),
      const SizedBox(height: Sizes.stackGap),
      GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: Sizes.rowGap,
        crossAxisSpacing: Sizes.rowGap,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[for (final Letter l in kept) _Card(post: l)],
      ),
      const SizedBox(height: Sizes.blockGap),
      const Text(
        'Only starred photos live here. Hold any photo in a conversation '
        'to star it.',
        style: Fonts.footer,
      ),
    ];
  }

  List<Widget> _files(List<Letter> files) {
    if (files.isEmpty) {
      return <Widget>[
        const Text('No paperwork yet.', style: Fonts.comingTitle),
        const SizedBox(height: 8),
        const Text(
          'Prescriptions and reports shared here land on this side.',
          style: Fonts.lead,
        ),
      ];
    }
    return <Widget>[
      for (final Letter l in files) ...<Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.sand.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.description_outlined,
                size: 20,
                color: Palette.inkMuted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l.title ?? 'Document',
                    style: Fonts.rowTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(l.meta ?? '', style: Fonts.rowSub),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Palette.inkFaint,
            ),
          ],
        ),
        const SizedBox(height: Sizes.blockGap - 4),
      ],
    ];
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: on ? Palette.ink : Palette.line,
                width: on ? 2 : 1,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: on
                ? Fonts.rowTitle
                : Fonts.rowTitle.copyWith(
                    color: Palette.inkFaint,
                    fontWeight: FontWeight.w400,
                  ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.post});

  final Letter post;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Palette.plate,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Palette.line),
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                post.title ?? 'photo',
                style: Fonts.note,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Positioned(
            right: 6,
            top: 6,
            child: Icon(Icons.star_rounded, size: 17, color: Palette.dot),
          ),
        ],
      ),
    );
  }
}
