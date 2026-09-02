import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

enum Take { idle, recording, paused, playing, stopped }

class VoiceFault implements Exception {
  const VoiceFault(this.message, {this.settings = false});

  final String message;
  final bool settings;

  @override
  String toString() => message;
}

class VoiceTake extends ChangeNotifier {
  VoiceTake({this.cap = 220, this.floor = -45});

  static const Duration _poll = Duration(milliseconds: 33);

  final int cap;
  final double floor;

  final AudioRecorder _rec = AudioRecorder();
  final AudioPlayer _play = AudioPlayer();
  final List<double> _levels = <double>[];
  final ValueNotifier<int> beat = ValueNotifier<int>(0);

  Timer? _tick;
  StreamSubscription<Duration>? _pos;
  StreamSubscription<void>? _end;

  Take _take = Take.idle;
  Duration _length = Duration.zero;
  Duration _at = Duration.zero;
  String? _path;
  String? _fault;

  Take get take => _take;
  Duration get length => _length;
  Duration get at => _at;
  String? get path => _path;
  String? get fault => _fault;
  List<double> get levels => _levels;

  bool get live => _take == Take.recording;
  bool get playing => _take == Take.playing;
  bool get has => _path != null && _levels.isNotEmpty;

  double get progress => _length.inMilliseconds == 0
      ? 0
      : (_at.inMilliseconds / _length.inMilliseconds).clamp(0.0, 1.0);

  Future<void> attach(String file, Duration len) async {
    _path = file;
    _length = len;
    _at = Duration.zero;
    _take = Take.stopped;
    notifyListeners();
  }

  void seed(List<double> shape) {
    _levels
      ..clear()
      ..addAll(shape);
    beat.value++;
  }

  Future<bool> _allowed() async {
    try {
      if (await _rec.hasPermission()) return true;
      _fault =
          'Close Eye needs the microphone to record a voice note. '
          'Allow it in Settings, then try again.';
    } on Object {
      _fault = 'The microphone is not available on this device.';
    }
    notifyListeners();
    return false;
  }

  Future<void> start() async {
    _fault = null;
    if (!await _allowed()) return;

    try {
      final Directory dir = await getTemporaryDirectory();
      final String file =
          '${dir.path}/note_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _rec.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          numChannels: 1,
          bitRate: 96000,
        ),
        path: file,
      );

      _path = file;
      _levels.clear();
      _at = Duration.zero;
      _length = Duration.zero;
      _take = Take.recording;
      notifyListeners();
      _listen();
    } on Object catch (e) {
      _fault = 'Could not start recording. $e';
      _take = Take.idle;
      notifyListeners();
    }
  }

  void _listen() {
    _tick?.cancel();
    _tick = Timer.periodic(_poll, (_) async {
      if (_take != Take.recording) return;
      try {
        final Amplitude a = await _rec.getAmplitude();
        _push(_norm(a.current));
      } on Object {
        _push(0);
      }
      _length += _poll;
      beat.value++;
    });
  }

  double _norm(double db) {
    if (db.isNaN || db.isInfinite) return 0;
    final double clamped = db.clamp(floor, 0.0);
    return ((clamped - floor) / -floor).clamp(0.0, 1.0);
  }

  void _push(double v) {
    _levels.add(v);
    if (_levels.length > cap) _levels.removeRange(0, _levels.length - cap);
  }

  Future<void> pause() async {
    if (_take != Take.recording) return;
    _tick?.cancel();
    try {
      await _rec.pause();
    } on Object {
      // keep the take; the file already holds what was captured
    }
    _take = Take.paused;
    notifyListeners();
  }

  Future<void> resume() async {
    if (_take != Take.paused) return;
    try {
      await _rec.resume();
      _take = Take.recording;
      notifyListeners();
      _listen();
    } on Object catch (e) {
      _fault = 'Could not resume. $e';
      notifyListeners();
    }
  }

  Future<void> stop() async {
    if (_take != Take.recording && _take != Take.paused) return;
    _tick?.cancel();
    _tick = null;
    try {
      _path = await _rec.stop() ?? _path;
    } on Object catch (e) {
      _fault = 'Could not save the recording. $e';
    }
    _at = Duration.zero;
    _take = Take.stopped;
    notifyListeners();
  }

  Future<void> playPause() async {
    if (_take == Take.playing) {
      await _play.pause();
      _take = Take.stopped;
      notifyListeners();
      return;
    }
    final String? file = _path;
    if (file == null) {
      _fault = 'There is no recording to play yet.';
      notifyListeners();
      return;
    }

    try {
      await _pos?.cancel();
      await _end?.cancel();
      _pos = _play.onPositionChanged.listen((Duration d) {
        _at = d;
        beat.value++;
      });
      _end = _play.onPlayerComplete.listen((void _) {
        _at = _length;
        _take = Take.stopped;
        notifyListeners();
      });
      await _play.play(DeviceFileSource(file), position: _at);
      _take = Take.playing;
      notifyListeners();
    } on Object catch (e) {
      _fault = 'Could not play this recording. $e';
      _take = Take.stopped;
      notifyListeners();
    }
  }

  Future<void> seek(double fraction) async {
    if (_length == Duration.zero) return;
    _at = _length * fraction.clamp(0.0, 1.0);
    beat.value++;
    if (_take == Take.playing) await _play.seek(_at);
    notifyListeners();
  }

  Future<void> nudge(int seconds) async {
    final int ms = (_at.inMilliseconds + seconds * 1000).clamp(
      0,
      _length.inMilliseconds,
    );
    await seek(_length.inMilliseconds == 0 ? 0 : ms / _length.inMilliseconds);
  }

  Future<void> trimToCursor() async {
    if (_levels.isEmpty || _length == Duration.zero) return;
    final int keep = (_levels.length * progress).floor().clamp(
      0,
      _levels.length,
    );
    _levels.removeRange(keep, _levels.length);
    _length = _at;
    beat.value++;
    notifyListeners();
  }

  Future<void> reset() async {
    _tick?.cancel();
    _tick = null;
    try {
      if (await _rec.isRecording() || await _rec.isPaused()) await _rec.stop();
    } on Object {
      // nothing to stop
    }
    await _play.stop();
    _levels.clear();
    _path = null;
    _at = Duration.zero;
    _length = Duration.zero;
    _fault = null;
    _take = Take.idle;
    beat.value++;
    notifyListeners();
  }

  static double shape(int i) {
    final double a = math.sin(i * 0.7).abs();
    final double b = math.cos(i * 0.31).abs();
    return (0.18 + 0.55 * a * b + 0.25 * math.sin(i * 0.13).abs()).clamp(
      0.06,
      1.0,
    );
  }

  void clearFault() {
    _fault = null;
    notifyListeners();
  }

  @override
  Future<void> dispose() async {
    _tick?.cancel();
    await _pos?.cancel();
    await _end?.cancel();
    await _rec.dispose();
    await _play.dispose();
    beat.dispose();
    super.dispose();
  }
}
