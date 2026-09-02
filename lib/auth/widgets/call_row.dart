import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import 'aside_row.dart';

class CallRow extends StatelessWidget {
  const CallRow({super.key});

  static const String prefix = "Can't read the code: ";
  static const String action = 'Prefer a call';

  Future<void> _dial(BuildContext context) async {
    final Uri uri = Uri(scheme: 'tel', path: Auth.voiceLine);
    final bool ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No dialer available on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AsideRow(
      prefix: prefix,
      action: action,
      onTap: () => _dial(context),
    );
  }
}
