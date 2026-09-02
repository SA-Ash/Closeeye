import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget tests fall back to Ahem, where every glyph is a full em square, so
/// text measures far wider than it ever does on a device. Any test that
/// asserts on layout has to load the real faces first or it reports overflows
/// that do not exist — and misses the ones that do.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> files) async {
    final FontLoader fl = FontLoader(family);
    for (final String f in files) {
      final Uint8List bytes = File('assets/fonts/$f').readAsBytesSync();
      fl.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    }
    await fl.load();
  }

  await load('Figtree', <String>[
    'Figtree-Regular.ttf',
    'Figtree-Medium.ttf',
    'Figtree-SemiBold.ttf',
    'Figtree-Bold.ttf',
  ]);
  await load('PlexMono', <String>[
    'IBMPlexMono-Regular.ttf',
    'IBMPlexMono-Medium.ttf',
    'IBMPlexMono-SemiBold.ttf',
  ]);
}
