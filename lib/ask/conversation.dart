import 'package:flutter/foundation.dart';

import '../space/member.dart';

@immutable
class Subject {
  const Subject(this.member);

  const Subject.family() : member = null;

  final Member? member;

  bool get family => member == null;
  String get name => member?.name ?? 'Whole Family';
  String get title => family ? 'Ask the family' : 'Ask about ${member!.name}';
  String get initial => member?.initial ?? '';

  String get line => family
      ? 'Everyone who has joined'
      : '${member!.kin.label} · ${member!.city ?? ''} · connected';

  bool same(Subject other) => other.member == member;
}

enum Kind { image, doc, clip, bad }

@immutable
class Attachment {
  const Attachment({
    required this.name,
    required this.kind,
    required this.meta,
    this.why,
    this.path,
  });

  final String name;
  final Kind kind;
  final String meta;
  final String? why;
  final String? path;

  bool get ok => kind != Kind.bad;
}

@immutable
class Answer {
  const Answer({
    required this.text,
    required this.source,
    this.call,
    this.share,
  });

  final String text;
  final String source;
  final String? call;
  final String? share;
}

class Turn {
  Turn.mine({required this.text, this.file})
    : mine = true,
      answer = null,
      at = DateTime.now();

  Turn.theirs(this.answer)
    : mine = false,
      text = '',
      file = null,
      at = DateTime.now();

  final bool mine;
  final String text;
  final Attachment? file;
  final Answer? answer;
  final DateTime at;
}

class Chat {
  Chat({required this.subject, required this.opened, this.origin});

  final Subject subject;
  final DateTime opened;
  final String? origin;
  final List<Turn> turns = <Turn>[];

  String? seedText;
  Attachment? seedFile;

  String get title => turns.isEmpty
      ? 'New conversation'
      : turns.firstWhere((Turn t) => t.mine, orElse: () => turns.first).text;
}
