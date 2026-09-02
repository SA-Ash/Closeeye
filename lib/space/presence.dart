import 'package:flutter/widgets.dart';

import '../theme/palette.dart';

enum Presence { active, recent, idle, invited }

@immutable
class Tint {
  const Tint(this.face, this.ink);

  final Color face;
  final Color ink;
}

abstract final class Tints {
  static const Tint mint = Tint(Palette.mintFace, Palette.ink);
  static const Tint sand = Tint(Color(0xFFE3DCC9), Palette.ink);
  static const Tint lilac = Tint(Color(0xFFDCDCEC), Color(0xFF3E3A5C));
  static const Tint tan = Tint(Palette.tanFace, Color(0xFF5A4A2E));

  static const List<Tint> ring = <Tint>[mint, sand, lilac];

  static Tint of(int i, Presence p) =>
      p == Presence.invited ? tan : ring[i % ring.length];
}

extension PresenceLook on Presence {
  Color get dot => switch (this) {
    Presence.active || Presence.recent => Palette.dot,
    Presence.idle => Palette.inkFaint,
    Presence.invited => Palette.gold,
  };

  Color? get tone => this == Presence.invited ? Palette.gold : null;

  bool get isLive => this == Presence.active || this == Presence.recent;
}
