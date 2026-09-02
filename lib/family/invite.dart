import 'dart:math';

import 'package:share_plus/share_plus.dart';

import 'kin.dart';

abstract final class Invite {
  static const String base = 'https://closeeye.app/i/';
  static const String _pool = 'abcdefghjkmnpqrstuvwxyz23456789';

  static String token() {
    final Random r = Random.secure();
    return String.fromCharCodes(
      List<int>.generate(10, (_) => _pool.codeUnitAt(r.nextInt(_pool.length))),
    );
  }

  static String message({
    required String name,
    required Kin kin,
    required String link,
  }) {
    return '$name, I would like to keep you close on Close Eye. '
        'Accept here and nothing is shared until you do: $link';
  }

  static Future<ShareResult> send({
    required String name,
    required Kin kin,
    required String link,
  }) {
    return SharePlus.instance.share(
      ShareParams(
        text: message(name: name, kin: kin, link: link),
        subject: 'Close Eye invitation',
      ),
    );
  }
}
