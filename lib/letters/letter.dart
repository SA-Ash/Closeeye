import 'package:flutter/foundation.dart';

import '../space/member.dart';

enum Post { voice, text, photo, doc }

class Letter {
  Letter({
    required this.kind,
    required this.mine,
    required this.at,
    this.text,
    this.path,
    this.title,
    this.meta,
    this.length = Duration.zero,
    this.reply,
  });

  final Post kind;
  final bool mine;
  final DateTime at;
  final String? text;
  final String? path;
  final String? title;
  final String? meta;
  final Duration length;

  Letter? reply;
  bool starred = false;
  bool pinned = false;

  String get clock {
    final int h = at.hour % 12 == 0 ? 12 : at.hour % 12;
    return '$h:${at.minute.toString().padLeft(2, '0')} '
        '${at.hour < 12 ? 'am' : 'pm'}';
  }

  String get preview => switch (kind) {
    Post.voice => 'Voice letter · ${span(length)}',
    Post.photo => 'Photo',
    Post.doc => title ?? 'Document',
    Post.text => text ?? '',
  };

  static String span(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

class Thread {
  Thread({this.member, this.opened});

  final Member? member;
  final DateTime? opened;
  final List<Letter> posts = <Letter>[];

  bool muted = false;
  int unread = 0;

  bool get inviteUsed => member?.letterSpent ?? false;

  set inviteUsed(bool v) => member?.letterSpent = v;

  bool get everyone => member == null;
  bool get waiting => member != null && !member!.joined;
  String get name => member?.name ?? 'Everyone';
  String get initial => member?.initial ?? '';

  Letter? get last => posts.isEmpty ? null : posts.last;

  List<Letter> get photos =>
      posts.where((Letter l) => l.kind == Post.photo).toList();
  List<Letter> get memories => photos.where((Letter l) => l.starred).toList();
  List<Letter> get docs =>
      posts.where((Letter l) => l.kind == Post.doc).toList();
  List<Letter> get voices =>
      posts.where((Letter l) => l.kind == Post.voice).toList();

  String get line {
    if (waiting && posts.isEmpty) return "Hasn't joined yet";
    final Letter? l = last;
    if (l == null) return 'No letters yet';
    final String who = l.mine ? 'You: ' : (everyone ? '${_from(l)}: ' : '');
    return '$who${l.preview}';
  }

  String _from(Letter l) => l.title ?? 'Someone';

  String get when {
    final Letter? l = last;
    if (l == null) return '';
    final Duration d = DateTime.now().difference(l.at);
    if (d.inHours < 24) return '${d.inHours}h';
    if (d.inDays == 1) return 'Yest';
    return '${d.inDays}d';
  }
}

@immutable
class Visit {
  const Visit({
    required this.who,
    required this.when,
    required this.note,
    required this.done,
  });

  final String who;
  final String when;
  final String note;
  final bool done;
}
