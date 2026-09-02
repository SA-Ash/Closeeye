import 'package:flutter/material.dart';

import '../space/billing.dart';
import '../theme/palette.dart';

/// The membership covers the whole space — every person, every letter. It is
/// separate from a care plan, which covers one person's Guardian visits.
enum Standing {
  /// Free through the founding window. Nothing charged yet.
  founding,

  /// Paid and running.
  active,

  /// Lapsed. Nothing is deleted — the space is resting.
  ended,
}

class Membership {
  Membership({
    this.standing = Standing.founding,
    this.freeUntil = '12 October',
    this.monthly = 1500,
    this.term = Term.monthly,
    this.renews,
    this.paidBy,
  });

  Standing standing;

  /// Who pays, when it is not you. An elder never sees a price or a way to
  /// cancel — it is not their arrangement to change.
  String? paidBy;

  /// The date the founding window closes, or the date it ended.
  String freeUntil;

  int monthly;
  Term term;
  String? renews;

  int get yearly => monthly * 10;

  int get priceOf => term == Term.yearly ? yearly : monthly;

  bool get running => standing != Standing.ended;
}

extension StandingLook on Standing {
  Color get tone => switch (this) {
    Standing.founding || Standing.active => Palette.dot,
    Standing.ended => Palette.gold,
  };

  Color get wash => switch (this) {
    Standing.ended => Palette.amber,
    _ => Palette.mintWash,
  };

  Color get edge => switch (this) {
    Standing.ended => Palette.amberEdge,
    _ => Palette.mintEdge,
  };
}

@immutable
class Perk {
  const Perk(this.title, {this.sub, this.icon, this.extra = false});

  final String title;
  final String? sub;
  final IconData? icon;

  /// Available on request rather than part of the plan — shown with a `+`.
  final bool extra;
}

const List<Perk> included = <Perk>[
  Perk('Daily check-ins from everyone'),
  Perk('Unlimited letters and voice letters'),
  Perk('Ask Close Eye, unlimited'),
  Perk('Two Guardian visits a month'),
  Perk('Extra visits, on request', extra: true),
];

const List<Perk> paused = <Perk>[
  Perk(
    'Daily check-ins',
    sub: 'You will not be told how their day went',
    icon: Icons.pause_rounded,
  ),
  Perk(
    'Ask Close Eye',
    sub: 'Locked until the membership resumes',
    icon: Icons.lock_outline_rounded,
  ),
  Perk(
    'Guardian visits',
    sub: 'No visits are scheduled while paused',
    icon: Icons.schedule_rounded,
  ),
];

const List<Perk> kept = <Perk>[
  Perk(
    'Every voice letter and photo',
    sub: 'Nothing is deleted while the space rests',
    icon: Icons.graphic_eq_rounded,
  ),
  Perk(
    'Everyone in your circle',
    sub: 'No one is removed and no one is told',
    icon: Icons.people_outline_rounded,
  ),
  Perk(
    'Reports and prescriptions',
    sub: 'Still here, still only yours',
    icon: Icons.description_outlined,
  ),
];

/// How the money leaves your hands. Ordered the way people in India reach
/// for them.
enum PayWay {
  upi('UPI', 'Google Pay, PhonePe, Paytm', Icons.qr_code_rounded),
  card('Card', 'Visa, Mastercard, RuPay', Icons.credit_card_rounded),
  netBanking('Net banking', 'All major banks', Icons.account_balance_outlined);

  const PayWay(this.label, this.sub, this.icon);

  final String label;
  final String sub;
  final IconData icon;
}
