import '../auth/config.dart';
import '../family/care.dart';
import '../family/kin.dart';
import 'presence.dart';

enum Share { fresh, none, read, pending }

class Member {
  Member({
    required this.name,
    required this.kin,
    required this.dial,
    required this.phone,
    required this.link,
    required this.invitedAt,
  });

  final String name;
  final Kin kin;
  final String dial;
  final String phone;
  final String link;
  final DateTime invitedAt;

  Presence presence = Presence.invited;
  String? seen;
  String? letterAgo;
  Duration letter = Duration.zero;
  String? note;
  String? brief;
  String? city;
  String? since;
  String? headline;
  String? detail;
  String? stamp;
  String? line;
  String? recent;
  String? letterLen;
  String? letterPath;
  bool read = false;
  bool emergency = false;
  bool letterSpent = false;
  String? rhythm;
  String? area;

  /// Whether you pay for their care, and what shape that plan is in.
  Care care = Care();

  /// How far their clock sits from yours. Null when it is the same clock.
  Duration? shift;

  /// How they are related when [Kin] has no word for it — "Amma's neighbour".
  String? relation;

  /// What to show under their name in a joined space, where check-ins are
  /// not yours to see — "Present today", "London · owner".
  String? here;

  bool get joined => presence != Presence.invited;
  bool get hasLetter => letter > Duration.zero;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  String get place {
    final String who = relation ?? kin.label;
    return city == null ? who : '$who · $city';
  }

  /// `Mother · Chennai · with you since May`
  String get story {
    if (!joined || since == null) return place;
    return '$place · with you since $since';
  }

  /// `7:30 am` where they are, or null when they share your clock.
  String? get theirClock {
    final Duration? s = shift;
    if (s == null || s == Duration.zero) return null;
    final DateTime t = DateTime.now().add(s);
    final int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final String m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'am' : 'pm'}';
  }

  Share get share {
    if (presence == Presence.invited) return Share.pending;
    if (hasLetter) return Share.fresh;
    if (headline != null) return Share.read;
    return Share.none;
  }

  String get pretty => phone.length == Auth.phoneLen
      ? '$dial ${phone.substring(0, 5)} ${phone.substring(5)}'
      : '$dial $phone';

  String status(DateTime now) => switch (presence) {
    Presence.active => 'Active',
    Presence.recent || Presence.idle => seen ?? 'Recently',
    Presence.invited => 'Invited',
  };

  String ago(DateTime now) {
    final Duration d = now.difference(invitedAt);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }
}
