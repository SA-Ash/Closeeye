import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../letters/choose_sheet.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'recorder.dart';
import 'wave_painter.dart';

/// [listen] plays what they sent, [reply] answers it, and [compose] starts
/// a letter with no one chosen yet.
enum VoiceMode { listen, reply, compose }

class VoiceResult {
  const VoiceResult({required this.path, required this.length, this.to});

  final String path;
  final Duration length;

  /// Who it is for. Null means the whole family thread.
  final Chosen? to;
}

Future<VoiceResult?> openVoiceSheet(
  BuildContext context, {
  Member? member,
  required String you,
  VoiceMode start = VoiceMode.listen,
  List<Member> people = const <Member>[],
}) {
  return showModalBottomSheet<VoiceResult>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    isDismissible: false,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext context) =>
        _VoiceSheet(member: member, you: you, start: start, people: people),
  );
}

class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet({
    required this.member,
    required this.you,
    required this.start,
    required this.people,
  });

  final Member? member;
  final String you;
  final VoiceMode start;
  final List<Member> people;

  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet> {
  final VoiceTake _take = VoiceTake();
  late VoiceMode _mode = widget.start;

  /// Only set in compose — reply and listen already know who they are for.
  late Chosen? _to = widget.member == null ? null : Chosen(widget.member);

  @override
  void initState() {
    super.initState();
    _take.addListener(_sync);
    if (_mode == VoiceMode.listen) _loadLetter();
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

  void _loadLetter() {
    final Member? m = widget.member;
    final String? file = m?.letterPath;
    if (file != null) _take.attach(file, m!.letter);
  }

  bool get _compose => _mode == VoiceMode.compose;

  /// Both recording modes share every control; only the header and the
  /// send button differ.
  bool get _reply => _mode == VoiceMode.reply || _compose;
  bool get _empty => _reply && !_take.has && !_take.live;
  bool get _canPlay => !_reply && widget.member?.letterPath != null;

  String get _sub {
    if (!_reply) {
      return _canPlay
          ? 'Recorded ${widget.member?.letterAgo ?? 'today'} · '
                '${_fmt(_take.length)}'
          : 'Recorded ${widget.member?.letterAgo ?? 'today'} · '
                'no audio attached';
    }
    return switch (_take.take) {
      Take.recording => 'Recording',
      Take.paused => 'Paused',
      Take.playing => 'Playing back',
      Take.stopped => 'Ready to send · ${_fmt(_take.length)}',
      Take.idle => 'Nothing recorded yet',
    };
  }

  String get _helper {
    if (!_reply) {
      return _canPlay
          ? 'Drag the cursor to move through '
                '${widget.member?.kin.owns ?? 'the'} letter'
          : 'This letter has no audio yet';
    }
    return switch (_take.take) {
      Take.recording => 'Speak freely, then stop when you are done',
      Take.paused => 'Play it back, or record on to replace from the cursor',
      Take.playing => 'Listening back to your reply',
      Take.stopped => 'Play it back, or send it as it is',
      Take.idle => 'Tap record to begin',
    };
  }

  Color get _tone => switch (_take.take) {
    Take.recording => Palette.rust,
    Take.playing => Palette.accent,
    _ => _reply ? Palette.ink : Palette.accent,
  };

  static String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  bool get _canHear => _reply && !_take.live && _take.levels.isNotEmpty;

  Future<void> _hear() async {
    if (!_canHear) return;
    if (_take.take == Take.paused) await _take.stop();
    await _take.playPause();
  }

  Future<void> _big() async {
    if (!_reply) {
      if (_canPlay) await _take.playPause();
      return;
    }
    switch (_take.take) {
      case Take.recording:
        await _take.pause();
      case Take.paused:
        await _take.trimToCursor();
        await _take.resume();
      case Take.idle:
        await _take.start();
      case Take.stopped:
      case Take.playing:
        await _take.playPause();
    }
  }

  void _toReply() {
    HapticFeedback.selectionClick();
    _take.reset();
    setState(() => _mode = VoiceMode.reply);
  }

  void _send() {
    final String? file = _take.path;
    if (file == null) return;
    HapticFeedback.selectionClick();
    Navigator.of(
      context,
    ).pop(VoiceResult(path: file, length: _take.length, to: _to));
  }

  /// In compose, who it goes to is a decision of its own.
  Future<void> _pickTo() async {
    final Chosen? picked = await openChooseSheet(
      context,
      people: widget.people,
      current: _to,
    );
    if (picked == null || !mounted) return;
    setState(() => _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final Member? m = widget.member;
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;
    final bool live = _take.live;
    final bool sendable =
        _reply && _take.has && !live && (!_compose || _to != null);

    return Padding(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 12, Sizes.gutter, pad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: Sizes.blockGap),
          Row(
            children: <Widget>[
              Container(
                width: Sizes.sheetAvatar,
                height: Sizes.sheetAvatar,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.mintFace,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _reply
                      ? (widget.you.isEmpty ? '?' : widget.you[0].toUpperCase())
                      : (m?.initial ?? '?'),
                  style: Fonts.person.copyWith(fontSize: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _compose
                          ? 'Record a letter'
                          : _reply
                          ? 'Replying to ${m?.name ?? 'them'}'
                          : "${m?.name ?? 'Their'}'s voice letter",
                      style: Fonts.sheetTitle.copyWith(fontSize: 19),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _sub,
                      style: live
                          ? Fonts.lead.copyWith(color: Palette.rust)
                          : Fonts.lead,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: Sizes.closeD,
                  height: Sizes.closeD,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Palette.line),
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 16,
                    color: Palette.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          if (_compose) ...<Widget>[
            const SizedBox(height: Sizes.blockGap - 6),
            _SendTo(to: _to, onTap: _pickTo),
          ],
          const SizedBox(height: Sizes.blockGap),
          if (_take.fault != null) ...<Widget>[
            _Fault(text: _take.fault!, onGo: _take.clearFault),
            const SizedBox(height: Sizes.blockGap),
          ],
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (DragUpdateDetails d) {
              final RenderBox b = context.findRenderObject()! as RenderBox;
              final double w = b.size.width - Sizes.gutter * 2;
              _take.seek((d.localPosition.dx - Sizes.gutter) / w);
            },
            onTapDown: (TapDownDetails d) {
              final RenderBox b = context.findRenderObject()! as RenderBox;
              final double w = b.size.width - Sizes.gutter * 2;
              _take.seek((d.localPosition.dx - Sizes.gutter) / w);
            },
            child: WaveView(
              levels: _take.levels,
              beat: _take.beat,
              height: Sizes.waveH,
              tone: _tone,
              played: live ? 1 : _take.progress,
              cursor: !_empty,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(_fmt(_take.at), style: Fonts.waveTime),
              Text(_fmt(_take.length), style: Fonts.waveTime),
            ],
          ),
          const SizedBox(height: Sizes.blockGap),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _Round(
                back: true,
                enabled: !_empty && !live,
                onTap: () => _take.nudge(-15),
              ),
              SizedBox(width: _reply ? Sizes.rowGap + 4 : Sizes.blockGap),
              _Big(
                reply: _reply,
                take: _take.take,
                enabled: _reply || _canPlay,
                onTap: _big,
              ),
              SizedBox(width: _reply ? Sizes.rowGap + 4 : Sizes.blockGap),
              if (_reply) ...<Widget>[
                _Hear(
                  playing: _take.take == Take.playing,
                  enabled: _canHear,
                  onTap: _hear,
                ),
                const SizedBox(width: Sizes.rowGap + 4),
                _Square(
                  enabled: live || _take.take == Take.paused,
                  onTap: _take.stop,
                ),
              ] else
                _Round(
                  back: false,
                  enabled: _canPlay,
                  onTap: () => _take.nudge(15),
                ),
            ],
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          Text(_helper, style: Fonts.helper, textAlign: TextAlign.center),
          const SizedBox(height: Sizes.blockGap),
          Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: _Wide(
                  label: _compose
                      ? (_to == null
                            ? 'Choose someone'
                            : 'Send to ${_to!.name}')
                      : _reply
                      ? 'Send to ${m?.name ?? 'them'}'
                      : 'Reply with your voice',
                  filled: true,
                  enabled: _reply ? sendable : true,
                  onTap: _compose && _to == null
                      ? _pickTo
                      : _reply
                      ? _send
                      : _toReply,
                ),
              ),
              const SizedBox(width: Sizes.rowGap),
              Expanded(
                flex: 2,
                child: _Wide(
                  label: _reply ? 'Start over' : 'Later',
                  filled: false,
                  enabled: true,
                  onTap: _reply
                      ? () {
                          HapticFeedback.selectionClick();
                          _take.reset();
                        }
                      : () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Who the letter is for, chosen before or after recording it.
class _SendTo extends StatelessWidget {
  const _SendTo({required this.to, required this.onTap});

  final Chosen? to;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Chosen? who = to;

    return Tappable(
      onTap: onTap,
      label: who == null ? 'Choose who it is for' : 'Sending to ${who.name}',
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: who == null ? Palette.field : Palette.mintWash,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: Border.all(
            color: who == null ? Palette.line : Palette.mintEdge,
          ),
        ),
        child: Row(
          children: <Widget>[
            Text('SEND TO', style: Fonts.stamp),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                who?.name ?? 'Choose someone',
                style: Fonts.rowTitle.copyWith(
                  color: who == null ? Palette.inkMuted : Palette.ink,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: who == null ? Palette.inkFaint : Palette.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _Fault extends StatelessWidget {
  const _Fault({required this.text, required this.onGo});

  final String text;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad - 2),
      decoration: BoxDecoration(
        color: Palette.rust.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(Sizes.actRadius),
        border: Border.all(color: Palette.rustSoft),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.mic_off_outlined, size: 19, color: Palette.rust),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: Fonts.rowSub)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onGo,
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: Palette.inkFaint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.back,
    required this.enabled,
    required this.onTap,
  });

  final bool back;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color tint = enabled ? Palette.ink : Palette.inkFaint;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: Sizes.ctlSmall,
        height: Sizes.ctlSmall,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Palette.line),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Transform.scale(
              scaleX: back ? 1 : -1,
              child: Icon(Icons.replay_rounded, size: 26, color: tint),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '15',
                style: Fonts.count.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: tint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big({
    required this.reply,
    required this.take,
    required this.enabled,
    required this.onTap,
  });

  final bool reply;
  final Take take;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool recording = take == Take.recording;
    final bool playing = take == Take.playing;
    final bool blank = reply && take == Take.idle;
    final Color fill = !enabled
        ? Palette.sand
        : reply && (recording || blank || take == Take.paused)
        ? Palette.rust
        : Palette.deep;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: Sizes.ctlBig,
        height: Sizes.ctlBig,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(
            color: fill == Palette.rust ? Palette.rustSoft : fill,
            width: 3,
          ),
        ),
        child: recording
            ? Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Palette.onInk,
                  borderRadius: BorderRadius.circular(3),
                ),
              )
            : blank
            ? Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Palette.onInk,
                  borderRadius: BorderRadius.circular(3),
                ),
              )
            : Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 28,
                color: enabled ? Palette.onInk : Palette.inkFaint,
              ),
      ),
    );
  }
}

class _Hear extends StatelessWidget {
  const _Hear({
    required this.playing,
    required this.enabled,
    required this.onTap,
  });

  final bool playing;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: playing ? 'Pause playback' : 'Play what you recorded',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Container(
          width: Sizes.ctlSmall,
          height: Sizes.ctlSmall,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? Palette.mintWash : Palette.canvas,
            shape: BoxShape.circle,
            border: Border.all(
              color: enabled ? Palette.mintEdge : Palette.line,
            ),
          ),
          child: Icon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 22,
            color: enabled ? Palette.accent : Palette.inkFaint,
          ),
        ),
      ),
    );
  }
}

class _Square extends StatelessWidget {
  const _Square({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: Sizes.ctlSmall,
        height: Sizes.ctlSmall,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? Palette.ink : Palette.sand,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
        ),
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: enabled ? Palette.onInk : Palette.inkFaint,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _Wide extends StatelessWidget {
  const _Wide({
    required this.label,
    required this.filled,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        height: Sizes.fieldH,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: filled
              ? (enabled ? Palette.ink : Palette.sand)
              : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled ? null : Border.all(color: Palette.line),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Fonts.option.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: filled
                ? (enabled ? Palette.onInk : Palette.inkFaint)
                : Palette.ink,
          ),
        ),
      ),
    );
  }
}
