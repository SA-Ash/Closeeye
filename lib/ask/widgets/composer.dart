import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../../voice/recorder.dart';
import '../../voice/wave_painter.dart';

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.ctrl,
    required this.hint,
    required this.blocked,
    required this.busy,
    required this.onSend,
    required this.onAttach,
    required this.onClip,
    this.showAttach = true,
  });

  final TextEditingController ctrl;
  final String hint;
  final bool blocked;
  final bool busy;
  final VoidCallback onSend;
  final Future<void> Function() onAttach;
  final void Function(String path, Duration length) onClip;
  final bool showAttach;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final VoiceTake _take = VoiceTake(cap: 140);

  @override
  void initState() {
    super.initState();
    _take.addListener(_sync);
  }

  @override
  void dispose() {
    _take
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() {
    if (mounted) setState(() {});
  }

  bool get _typed => widget.ctrl.text.trim().isNotEmpty;

  Future<void> _stopMic() async {
    HapticFeedback.selectionClick();
    await _take.stop();
    final String? file = _take.path;
    final Duration len = _take.length;
    await _take.reset();
    if (file != null) widget.onClip(file, len);
  }

  @override
  Widget build(BuildContext context) {
    final bool live = _take.live;
    final bool arrow = _typed && !live;
    final bool ready = arrow && !widget.blocked && !widget.busy;

    return Container(
      padding: EdgeInsets.fromLTRB(widget.showAttach ? 8 : 20, 6, 6, 6),
      constraints: const BoxConstraints(minHeight: Sizes.askH),
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.askRadius),
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          if (widget.showAttach)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: live ? null : widget.onAttach,
              child: const SizedBox(
                width: 40,
                height: 44,
                child: Icon(Icons.add, size: 22, color: Palette.inkMuted),
              ),
            ),
          Expanded(
            child: live
                ? WaveView(
                    levels: _take.levels,
                    beat: _take.beat,
                    height: 44,
                    tone: Palette.rust,
                    rest: Palette.wave,
                    metrics: const WaveMetrics(bar: 2.6, gap: 2.6),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: TextField(
                      controller: widget.ctrl,
                      style: Fonts.option,
                      cursorColor: Palette.ink,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: widget.hint,
                        hintStyle: Fonts.ask,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 6),
          _Orb(
            arrow: arrow,
            live: live,
            enabled: arrow ? ready : true,
            onTap: () {
              if (live) {
                _stopMic();
              } else if (arrow) {
                if (ready) widget.onSend();
              } else {
                _take.start();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    required this.arrow,
    required this.live,
    required this.enabled,
    required this.onTap,
  });

  final bool arrow;
  final bool live;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.press,
        curve: Motion.pressCurve,
        width: Sizes.askOrb,
        height: Sizes.askOrb,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? Palette.disc : Palette.sand,
          shape: BoxShape.circle,
        ),
        child: arrow
            ? Icon(
                Icons.arrow_upward_rounded,
                size: 21,
                color: enabled ? Palette.onInk : Palette.inkFaint,
              )
            : AnimatedContainer(
                duration: Motion.press,
                width: live ? 15 : Sizes.askOrb * 0.3,
                height: live ? 15 : Sizes.askOrb * 0.3,
                decoration: BoxDecoration(
                  color: Palette.orb,
                  borderRadius: BorderRadius.circular(live ? 3 : 40),
                ),
              ),
      ),
    );
  }
}
