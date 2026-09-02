/// Where an invitation has got to. It is only ever asked once.
enum Asked { pending, accepted, declined }

/// Someone asking to have you in their space. Written from the elder's side,
/// because they are the one who has to understand it and answer it.
class Invitation {
  Invitation({
    required this.from,
    required this.relation,
    required this.they,
    this.city,
    this.state = Asked.pending,
  });

  /// First name of whoever asked — 'Ramesh'.
  final String from;

  /// How you know them — "Lakshmi aunty's son".
  final String relation;

  /// 'He' / 'She' / 'They', so every line reads naturally.
  final String they;

  final String? city;

  Asked state;

  /// Whether the note about declining has been cleared from the family list.
  bool noted = false;

  String get initial => from.isEmpty ? '?' : from[0].toUpperCase();

  bool get pending => state == Asked.pending;

  /// `Lakshmi aunty's son · Chennai`
  String get line => city == null ? relation : '$relation · $city';

  String get title => '$from has invited you';

  String get body =>
      "$they would like you in $owns family's space, so you can write to "
      'each other.';

  /// What saying yes actually gives you. Nothing about care — an invitation
  /// to a space is not an invitation to be looked after.
  List<String> get gains => <String>[
    'You can send and hear letters from $owns family',
    'You can see who is present, and they can see you',
  ];

  String get foot => 'Saying no is fine. $from is only told you declined.';

  String get declinedNote =>
      "You declined $from's invitation. Nothing more will be asked.";

  String get owns => switch (they) {
    'She' => 'her',
    'They' => 'their',
    _ => 'his',
  };
}
