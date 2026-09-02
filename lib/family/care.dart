import 'package:flutter/widgets.dart';

import '../space/billing.dart';
import '../theme/palette.dart';

/// Where a person stands in relation to *your* care.
///
/// [none] and [elsewhere] mean they sit in your circle. Everything else is a
/// plan you pay for, and puts them under "Looking after".
enum CareState { none, active, overdue, paused, ended, elsewhere }

/// Why the pay screen opened. Drives its banner, its heading and its button —
/// the choices underneath are the same four either way.
enum PayMode { start, renew, payment, resume }

class Care {
  Care({
    this.state = CareState.none,
    this.renews,
    this.until,
    this.by,
    this.byRole,
    this.note,
    this.pausedSince,
    this.guardian,
    this.guardianSince,
    this.lastVisit,
    this.visits = 2,
    this.nextVisit,
    this.graceDays = 3,
    this.inSpace,
    this.monthly = 1200,
    this.term = Term.monthly,
    this.auto = true,
  });

  CareState state;

  /// Full date the next charge lands on, e.g. `4 October`.
  String? renews;

  /// Full date a pause lifts on, e.g. `1 November`.
  String? until;

  /// Who arranges it, when someone else does, and how they are related to you.
  String? by;
  String? byRole;

  /// Why it is paused, in their own circumstances.
  String? note;

  /// When the pause began, e.g. `2 September`.
  String? pausedSince;

  /// The Guardian who actually visits, and when they started.
  String? guardian;
  String? guardianSince;
  String? lastVisit;

  /// Visits included each month, and the next one that is booked.
  int visits;
  String? nextVisit;

  /// Days left before a failed payment stops the visits.
  int graceDays;

  /// Whose space arranges it, when it is arranged somewhere else entirely.
  String? inSpace;

  int monthly;
  Term term;
  bool auto;

  /// Two months free — the yearly line in every plan sheet.
  int get yearly => monthly * 10;

  int get priceOf => term == Term.yearly ? yearly : monthly;

  /// True while you are the one paying, whatever shape the plan is in.
  bool get mine =>
      state == CareState.active ||
      state == CareState.overdue ||
      state == CareState.paused ||
      state == CareState.ended;

  /// Needs a card, a tap, a decision.
  bool get stuck => state == CareState.overdue || state == CareState.ended;

  /// One line for the summary card on the family list — what is true about
  /// this plan right now, without a pronoun in it.
  String? get standing => switch (state) {
    CareState.active => 'care active, next visit ${nextVisit ?? 'this week'}',
    CareState.paused => 'care paused by you, resume anytime',
    CareState.overdue =>
      'payment failed, visits stop in $graceDays '
          '${graceDays == 1 ? 'day' : 'days'}',
    CareState.ended => 'care ended, renew anytime',
    _ => null,
  };

  /// `4 October` → `4 Oct`, for the tight card corner.
  String? get renewsShort => _short(renews);

  String? get untilShort => _short(until);

  static String? _short(String? date) {
    if (date == null) return null;
    final List<String> parts = date.split(' ');
    if (parts.length < 2 || parts[1].length <= 3) return date;
    return '${parts[0]} ${parts[1].substring(0, 3)}';
  }
}

extension CareLook on CareState {
  Color get tone => switch (this) {
    CareState.active || CareState.elsewhere => Palette.dot,
    CareState.overdue || CareState.ended => Palette.rust,
    CareState.paused => Palette.gold,
    CareState.none => Palette.inkFaint,
  };

  Color get wash => switch (this) {
    CareState.active => Palette.mintWash,
    CareState.paused => Palette.amber,
    _ => Palette.field,
  };

  Color get edge => switch (this) {
    CareState.active => Palette.mintEdge,
    CareState.paused => Palette.amberEdge,
    CareState.overdue || CareState.ended => Palette.rustSoft,
    _ => Palette.line,
  };
}

/// What the money buys. Shown on the manage screen, summarised elsewhere.
const List<String> carePerks = <String>[
  'Two Guardian visits a month',
  'Daily check-ins, gently prompted',
  'Hospital accompaniment on request',
  'Prescription and report keeping',
];
