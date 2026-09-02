import '../space/member.dart';

/// What you are in a space you did not open. Your own space is always
/// [owner]; everywhere else you are a guest with a named relationship.
enum SpaceRole {
  owner('Owner'),
  neighbour('Neighbour'),
  relative('Relative'),
  friend('Friend');

  const SpaceRole(this.label);

  final String label;
}

/// One family's space. You keep exactly one of your own, and may join up to
/// [Space.joinCap] others.
///
/// The rule the whole screen exists to express: **a person is looked after in
/// one space only.** Joining another space lets you write and see who is
/// present. It never moves anyone's care.
class Space {
  Space({
    required this.owner,
    required this.people,
    this.note,
    this.mine = false,
    this.role = SpaceRole.neighbour,
  });

  /// First name of whoever opened it — 'Sarah', 'Ramesh'.
  final String owner;

  /// How you know them, shown in the switcher.
  final String? note;

  final bool mine;
  final SpaceRole role;
  final List<Member> people;

  static const int joinCap = 5;

  String get initial => owner.isEmpty ? '?' : owner[0].toUpperCase();

  /// `Sarah's` — the switcher pill.
  String get short => "$owner's";

  /// `Your people` / `Ramesh's people`
  String get title => mine ? 'Your people' : "$owner's people";

  String get stamp => mine ? 'YOUR SPACE' : 'JOINED SPACE';

  /// `4 people · you pay` / `Lakshmi aunty's family`
  String get line {
    if (!mine) return note ?? 'Joined space';
    final int n = people.length;
    return '$n ${n == 1 ? 'person' : 'people'} · you pay';
  }
}
