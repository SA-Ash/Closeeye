/// Everything on the You tab that is a choice rather than a fact.
library;

enum Mode {
  light('Light'),
  dark('Dark'),
  system('System');

  const Mode(this.label);

  final String label;
}

/// How an answer is worded. Never what it says — the facts are the facts.
enum Tone {
  warm(
    'Warm',
    "She's had a gentle morning and sounded content. Her doctor's visit is "
        'Friday at 4:30.',
    4,
  ),
  plain(
    'Plain',
    "She had a settled morning. Her doctor's visit is Friday at 4:30.",
    3,
  ),
  brief('Brief', 'Well. Doctor Friday 4:30.', 2, situational: true),
  detailed(
    'Detailed',
    'She checked in at eight and again after lunch, and sounded content both '
        "times. Her doctor's visit is Friday at 4:30, and a Guardian is going "
        'with her.',
    8,
    situational: true,
  );

  const Tone(this.label, this.sample, this.seconds, {this.situational = false});

  final String label;
  final String sample;
  final int seconds;

  /// Brief and Detailed are things you reach for in a moment, not a voice you
  /// live in — the sheet groups them under their own heading.
  final bool situational;
}

enum Pace {
  slower('Slower', 1.35),
  normal('Normal', 1),
  faster('Faster', 0.75);

  const Pace(this.label, this.factor);

  final String label;
  final double factor;
}

class Prefs {
  Mode mode = Mode.light;

  /// Multiplies every text size in the app. Held between [minText] and
  /// [maxText] so nothing in a card can be squeezed out of reach.
  double textScale = 1;

  Tone tone = Tone.warm;
  Pace pace = Pace.normal;
  bool readAloud = false;

  static const double minText = 0.9;
  static const double maxText = 1.35;

  /// `Warm · normal pace` — the line under "How it speaks".
  String get speaks => '${tone.label} · ${pace.label.toLowerCase()} pace';

  /// How long the sample takes to read at the chosen pace.
  Duration get sampleLength =>
      Duration(milliseconds: (tone.seconds * pace.factor * 1000).round());

  String get sampleClock {
    final int s = sampleLength.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}
