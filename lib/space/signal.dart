import 'package:flutter/widgets.dart';

import '../theme/palette.dart';
import 'member.dart';

enum Origin { person, assistant }

enum SignalKind { reminder, observation }

@immutable
class PlanStep {
  const PlanStep(this.label);

  final String label;
}

@immutable
class Plan {
  const Plan({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.steps,
    required this.commit,
  });

  final String eyebrow;
  final String title;
  final String body;
  final List<PlanStep> steps;
  final String commit;
}

@immutable
class Signal {
  const Signal({
    required this.kind,
    required this.title,
    required this.body,
    this.accept,
    this.dismiss,
    this.link,
    this.plan,
    this.about,
  });

  final SignalKind kind;
  final String title;
  final String body;
  final String? accept;
  final String? dismiss;
  final String? link;
  final Plan? plan;
  final Member? about;

  Origin get origin => Origin.assistant;

  String get eyebrow =>
      kind == SignalKind.reminder ? 'REMINDER' : 'OBSERVATION';

  Color get tone => kind == SignalKind.reminder ? Palette.gold : Palette.dot;
}

@immutable
class Note {
  const Note({required this.icon, required this.text, required this.when});

  final IconData icon;
  final String text;
  final String when;

  Origin get origin => Origin.person;
}
