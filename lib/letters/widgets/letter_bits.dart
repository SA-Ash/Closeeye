import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../../voice/recorder.dart';
import '../../voice/wave_painter.dart';
import '../letter.dart';

class VoiceBubble extends StatelessWidget {
  const VoiceBubble({
    super.key,
    required this.post,
    required this.playing,
    required this.onPlay,
  });

  final Letter post;
  final bool playing;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
      decoration: BoxDecoration(
        color: post.mine ? Palette.disc : Palette.field,
        borderRadius: BorderRadius.circular(18),
        border: post.mine ? null : Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPlay,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: post.mine ? Palette.mint : Palette.deep,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 22,
                    color: post.mine ? Palette.disc : Palette.onInk,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 150,
                child: WaveView(
                  levels: _shape(post),
                  beat: _still,
                  height: 30,
                  tone: post.mine ? Palette.mint : Palette.deep,
                  rest: post.mine ? Palette.discSoft : Palette.wave,
                  played: playing ? 0.45 : 0.28,
                  metrics: const WaveMetrics(bar: 2.4, gap: 2.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                Letter.span(post.length),
                style: post.mine
                    ? Fonts.waveTime.copyWith(color: Palette.mint)
                    : Fonts.waveTime,
              ),
              const SizedBox(width: 14),
              Text(
                post.clock,
                style: post.mine
                    ? Fonts.count.copyWith(color: Palette.onDarkSoft)
                    : Fonts.count,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static final ValueNotifier<int> _still = ValueNotifier<int>(0);

  static List<double> _shape(Letter l) {
    final int seed = l.at.millisecondsSinceEpoch % 9000;
    return List<double>.generate(64, (int i) => VoiceTake.shape(seed + i));
  }
}

class TextBubble extends StatelessWidget {
  const TextBubble({super.key, required this.post});

  final Letter post;

  @override
  Widget build(BuildContext context) {
    final bool mine = post.mine;

    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.74,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: mine ? Palette.disc : Palette.mintWash,
        borderRadius: BorderRadius.circular(16),
        border: mine ? null : Border.all(color: Palette.mintEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (post.reply != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: mine
                    ? Palette.discSoft
                    : Palette.field.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(
                    color: mine ? Palette.mint : Palette.accent,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                post.reply!.preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: mine
                    ? Fonts.rowSub.copyWith(color: Palette.onDarkSoft)
                    : Fonts.rowSub,
              ),
            ),
          ],
          Text(
            post.text ?? '',
            style: mine
                ? Fonts.panelBody.copyWith(fontSize: 16)
                : Fonts.body.copyWith(fontSize: 16, color: Palette.accent),
          ),
        ],
      ),
    );
  }
}

class PhotoBubble extends StatelessWidget {
  const PhotoBubble({super.key, required this.post, required this.onOpen});

  final Letter post;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Container(
        width: 190,
        height: 210,
        decoration: BoxDecoration(
          color: Palette.plate,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Palette.line),
        ),
        child: Stack(
          children: <Widget>[
            Center(
              child: Text(
                post.title ?? 'photo',
                style: Fonts.note,
                textAlign: TextAlign.center,
              ),
            ),
            if (post.starred)
              const Positioned(
                right: 10,
                top: 10,
                child: Icon(Icons.star_rounded, size: 20, color: Palette.dot),
              ),
          ],
        ),
      ),
    );
  }
}

class DocBubble extends StatelessWidget {
  const DocBubble({super.key, required this.post});

  final Letter post;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: post.mine ? Palette.disc : Palette.field,
        borderRadius: BorderRadius.circular(14),
        border: post.mine ? null : Border.all(color: Palette.line),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: post.mine ? Palette.discSoft : Palette.sand,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.description_outlined,
              size: 19,
              color: post.mine ? Palette.onDarkSoft : Palette.inkMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  post.title ?? 'Document',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: post.mine
                      ? Fonts.rowTitle.copyWith(
                          fontSize: 15,
                          color: Palette.onDark,
                        )
                      : Fonts.rowTitle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  post.meta ?? '',
                  style: post.mine
                      ? Fonts.rowSub.copyWith(color: Palette.onDarkSoft)
                      : Fonts.rowSub,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DayMark extends StatelessWidget {
  const DayMark({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sizes.stackGap),
      child: Center(child: Text(label, style: Fonts.stamp)),
    );
  }
}
