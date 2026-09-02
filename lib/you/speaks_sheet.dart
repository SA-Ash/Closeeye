import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../theme/fonts.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import '../voice/wave_painter.dart';
import 'prefs.dart';
import 'widgets/you_bits.dart';

/// Tone and pace for every answer Close Eye gives. Opened from "How it
/// speaks"; changes apply the moment they are made.
Future<void> openSpeaksSheet(
  BuildContext context,
  Prefs prefs,
  VoidCallback onChanged,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext sheet) =>
        _SpeaksSheet(prefs: prefs, onChanged: onChanged),
  );
}

class _SpeaksSheet extends StatefulWidget {
  const _SpeaksSheet({required this.prefs, required this.onChanged});

  final Prefs prefs;
  final VoidCallback onChanged;

  @override
  State<_SpeaksSheet> createState() => _SpeaksSheetState();
}

class _SpeaksSheetState extends State<_SpeaksSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play =
      AnimationController(vsync: this, duration: widget.prefs.sampleLength)
        ..addStatusListener((AnimationStatus s) {
          if (s == AnimationStatus.completed && mounted) {
            setState(() => _play.reset());
          }
        });

  bool _open = false;

  Prefs get _p => widget.prefs;

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  void _change(VoidCallback edit) {
    HapticFeedback.selectionClick();
    setState(() {
      _play
        ..stop()
        ..reset();
      edit();
      _play.duration = _p.sampleLength;
    });
    widget.onChanged();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_play.isAnimating) {
        _play.stop();
      } else {
        _play
          ..duration = _p.sampleLength
          ..forward(from: _play.value >= 1 ? 0 : _play.value);
      }
    });
  }

  /// A stable shape per tone, so switching tone visibly changes the line.
  List<double> get _levels {
    final math.Random r = math.Random(_p.tone.index * 97 + 13);
    return List<double>.generate(58, (int i) {
      final double swell = 0.55 + 0.45 * math.sin(i / 5.5);
      return (0.22 + r.nextDouble() * 0.78) * swell;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;
    final double roof = MediaQuery.sizeOf(context).height * 0.86;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: roof),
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
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'How Close Eye speaks',
                        style: Fonts.sheetTitle,
                      ),
                    ),
                    Tappable(
                      onTap: () => Navigator.of(context).pop(),
                      label: 'Done',
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          'Done',
                          style: Fonts.link.copyWith(
                            fontSize: 16,
                            color: Palette.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Changes the wording. Never the facts.',
                  style: Fonts.lead.copyWith(color: Palette.gold),
                ),
                const SizedBox(height: Sizes.blockGap - 4),
                _HearIt(
                  sample: _p.tone.sample,
                  clock: _p.sampleClock,
                  play: _play,
                  levels: _levels,
                  onToggle: _toggle,
                ),
                const SizedBox(height: Sizes.blockGap - 2),
                const Text('TONE', style: Fonts.stamp),
                const SizedBox(height: Sizes.labelGap),
                _ToneBox(
                  tone: _p.tone,
                  open: _open,
                  onHead: () {
                    HapticFeedback.selectionClick();
                    setState(() => _open = !_open);
                  },
                  onPick: (Tone t) {
                    _change(() {
                      _p.tone = t;
                      _open = false;
                    });
                  },
                ),
                const SizedBox(height: Sizes.blockGap - 4),
                const Text('SPEAKING PACE', style: Fonts.stamp),
                const SizedBox(height: Sizes.labelGap),
                Segmented(
                  labels: Pace.values.map((Pace p) => p.label).toList(),
                  index: _p.pace.index,
                  onPick: (int i) => _change(() => _p.pace = Pace.values[i]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The sample line, and a way to listen to it.
class _HearIt extends StatelessWidget {
  const _HearIt({
    required this.sample,
    required this.clock,
    required this.play,
    required this.levels,
    required this.onToggle,
  });

  final String sample;
  final String clock;
  final AnimationController play;
  final List<double> levels;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad),
      decoration: BoxDecoration(
        color: Palette.mintWash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.mintEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('HEAR IT', style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap),
          Text(
            '“$sample”',
            style: Fonts.rowTitle.copyWith(fontSize: 16.5, height: 1.45),
          ),
          const SizedBox(height: Sizes.blockGap - 6),
          Row(
            children: <Widget>[
              Tappable(
                onTap: onToggle,
                label: 'Play the sample',
                child: AnimatedBuilder(
                  animation: play,
                  builder: (BuildContext context, _) => Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.mint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      play.isAnimating
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 22,
                      color: Palette.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedBuilder(
                  animation: play,
                  builder: (BuildContext context, _) => WaveView(
                    levels: levels,
                    beat: play,
                    height: 30,
                    played: play.value,
                    tone: Palette.accent,
                    rest: Palette.ink.withValues(alpha: 0.16),
                    metrics: const WaveMetrics(bar: 2.6, gap: 2.6),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(clock, style: Fonts.waveTime),
            ],
          ),
        ],
      ),
    );
  }
}

/// Closed it reads as a value; open it becomes the list, with the two
/// situational tones under their own heading.
class _ToneBox extends StatelessWidget {
  const _ToneBox({
    required this.tone,
    required this.open,
    required this.onHead,
    required this.onPick,
  });

  final Tone tone;
  final bool open;
  final VoidCallback onHead;
  final ValueChanged<Tone> onPick;

  @override
  Widget build(BuildContext context) {
    final List<Tone> everyday = Tone.values
        .where((Tone t) => !t.situational)
        .toList();
    final List<Tone> asked = Tone.values
        .where((Tone t) => t.situational)
        .toList();

    return AnimatedSize(
      duration: Motion.press,
      curve: Motion.pressCurve,
      alignment: Alignment.topCenter,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: Border.all(color: Palette.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Tappable(
              onTap: onHead,
              label: 'Tone, ${tone.label}',
              child: Container(
                height: Sizes.optionH,
                padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        tone.label,
                        style: Fonts.rowTitle.copyWith(fontSize: 17),
                      ),
                    ),
                    Icon(
                      open
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: Palette.inkFaint,
                    ),
                  ],
                ),
              ),
            ),
            if (open) ...<Widget>[
              for (final Tone t in everyday)
                if (t != tone) _Line(tone: t, onTap: () => onPick(t)),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(Sizes.fieldPad, 12, 0, 6),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Palette.line)),
                ),
                child: const Text('WHEN YOU NEED IT', style: Fonts.stamp),
              ),
              for (final Tone t in asked)
                if (t != tone) _Line(tone: t, onTap: () => onPick(t)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.tone, required this.onTap});

  final Tone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: tone.label,
      child: Container(
        height: Sizes.optionH,
        padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
        alignment: Alignment.centerLeft,
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Palette.line)),
        ),
        child: Text(
          tone.label,
          style: Fonts.rowTitle.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
