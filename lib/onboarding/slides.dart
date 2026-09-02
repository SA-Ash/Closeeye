import 'package:flutter/foundation.dart';

@immutable
class Slide {
  const Slide({
    required this.headline,
    required this.body,
    required this.note,
    required this.footer,
    required this.cta,
  });

  final String headline;
  final String body;
  final String note;
  final String footer;
  final String cta;
}

const List<Slide> slides = <Slide>[
  Slide(
    headline: "Families don't live in one place anymore.",
    body:
        'We’re spread across cities and timezones. '
        'Close Eye draws all those separate orbits into one circle.',
    note: 'illustration — scattered\nhomes drawn into one circle',
    footer: 'End-to-end encrypted family space',
    cta: 'Continue',
  ),
  Slide(
    headline: 'Care begins with understanding.',
    body:
        'Real closeness is built on noticing. Close Eye gently surfaces '
        'what matters to the people you love.',
    note: 'illustration — small daily\nmoments becoming a thread',
    footer: 'Only what your family chooses to share',
    cta: 'Continue',
  ),
  Slide(
    headline: 'What you share stays yours.',
    body:
        'You decide what to share, one thing at a time. Change your mind '
        'whenever you wish no explanation needed.',
    note: 'illustration — a hand closing\na circle around a home',
    footer: 'Private by principle · Yours by right',
    cta: 'Get Started',
  ),
];
