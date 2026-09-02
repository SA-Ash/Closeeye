enum Kin {
  mother('Mother', 'She', 'Her', 'HER', false),
  father('Father', 'He', 'His', 'HIM', false),
  partner('Partner', 'They', 'Their', 'THEM', true),
  son('Son', 'He', 'His', 'HIM', false),
  daughter('Daughter', 'She', 'Her', 'HER', false),
  sister('Sister', 'She', 'Her', 'HER', false),
  brother('Brother', 'He', 'His', 'HIM', false),
  aunt('Aunt', 'She', 'Her', 'HER', false),
  uncle('Uncle', 'He', 'His', 'HIM', false),
  grandson('Grandson', 'He', 'His', 'HIM', false),
  granddaughter('Granddaughter', 'She', 'Her', 'HER', false),
  dear('Someone dear', 'They', 'Their', 'THEM', true);

  const Kin(this.label, this.they, this.their, this.them, this.plural);

  final String label;
  final String they;
  final String their;
  final String them;
  final bool plural;

  /// The people whose day you would notice if it changed — partner, parents,
  /// children, grandchildren, siblings. Everyone else is the wider circle.
  bool get close => switch (this) {
    Kin.partner ||
    Kin.mother ||
    Kin.father ||
    Kin.son ||
    Kin.daughter ||
    Kin.sister ||
    Kin.brother ||
    Kin.grandson ||
    Kin.granddaughter => true,
    Kin.aunt || Kin.uncle || Kin.dear => false,
  };

  String get accepts => plural ? 'accept' : 'accepts';
  String get willBe => "$they'll";
  String get hasnt => plural ? "haven't" : "hasn't";
  String get does => plural ? 'do' : 'does';
  String get wants => plural ? 'want' : 'wants';
  String get feels => plural ? 'feel' : 'feels';
  String get lower => they.toLowerCase();
  String get owns => their.toLowerCase();
  String get obj => them.toLowerCase();
  String get joins => plural ? 'join' : 'joins';
  String get holds => plural ? 'hold' : 'holds';
}
