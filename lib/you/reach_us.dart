import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';

/// The support desk, and the ways out of the app to reach it.
abstract final class Desk {
  static const String number = '918045671200';
  static const String dial = '+91 80 4567 1200';
  static const String address = 'care@closeeye.in';
  static const String hours = '9 am to 9 pm';
  static const String waits = 'USUALLY 10 MIN';
  static const String subject = 'Close Eye — help';

  static Future<void> chat(BuildContext context) => _go(
    context,
    Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent('Hello — ')}'),
    'WhatsApp',
  );

  static Future<void> call(BuildContext context) =>
      _go(context, Uri(scheme: 'tel', path: '+$number'), 'the dialler');

  /// People reach their mail in different places, so ask rather than assume.
  static Future<void> mail(BuildContext context) async {
    final Uri app = Uri(
      scheme: 'mailto',
      path: address,
      query: 'subject=${Uri.encodeComponent(subject)}',
    );
    final Uri web = Uri.parse(
      'https://mail.google.com/mail/?view=cm&fs=1&to=$address'
      '&su=${Uri.encodeComponent(subject)}',
    );

    final List<_Way> ways = <_Way>[
      _Way(
        'Mail app',
        'Whichever app handles your mail',
        Icons.mail_outline_rounded,
        uri: app,
      ),
      _Way(
        'Gmail',
        'Opens a new message in the browser',
        Icons.open_in_new_rounded,
        uri: web,
      ),
      const _Way('Copy the address', address, Icons.content_copy_rounded),
    ];

    final _Way? picked = await showModalBottomSheet<_Way>(
      context: context,
      backgroundColor: Palette.canvas,
      barrierColor: Palette.ink.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext sheet) => _MailSheet(ways: ways),
    );
    if (picked == null || !context.mounted) return;

    final Uri? uri = picked.uri;
    if (uri == null) {
      await Clipboard.setData(const ClipboardData(text: address));
      if (!context.mounted) return;
      _say(context, 'Address copied.');
      return;
    }
    await _go(context, uri, picked.label);
  }

  static Future<void> _go(BuildContext context, Uri uri, String label) async {
    bool ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      ok = false;
    }
    if (ok || !context.mounted) return;
    _say(context, 'Could not open $label.');
  }

  static void _say(BuildContext context, String line) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(line)));
  }
}

@immutable
class _Way {
  const _Way(this.label, this.hint, this.icon, {this.uri});

  final String label;
  final String hint;
  final IconData icon;

  /// Null means the choice is handled in the app — copying, not launching.
  final Uri? uri;
}

class _MailSheet extends StatelessWidget {
  const _MailSheet({required this.ways});

  final List<_Way> ways;

  @override
  Widget build(BuildContext context) {
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;

    return Padding(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 12, Sizes.gutter, pad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: Sizes.blockGap),
          const Text('Write to us with', style: Fonts.sheetTitle),
          const SizedBox(height: 6),
          const Text(
            'A person reads every message, usually the same day.',
            style: Fonts.lead,
          ),
          const SizedBox(height: Sizes.blockGap - 6),
          for (final _Way w in ways) ...<Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(w),
              child: Container(
                height: Sizes.optionH + 8,
                padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
                decoration: BoxDecoration(
                  color: Palette.field,
                  borderRadius: BorderRadius.circular(Sizes.actRadius),
                  border: Border.all(color: Palette.line),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(w.icon, size: 20, color: Palette.accent),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(w.label, style: Fonts.rowTitle),
                          const SizedBox(height: 2),
                          Text(
                            w.hint,
                            style: Fonts.rowSub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Palette.inkFaint,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Sizes.stackGap - 2),
          ],
        ],
      ),
    );
  }
}
