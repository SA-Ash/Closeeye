import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';

@immutable
class Route {
  const Route(this.label, this.hint, this.icon, this.uri);

  final String label;
  final String hint;
  final IconData icon;
  final Uri uri;
}

abstract final class Reach {
  static String _digits(Member m) =>
      '${m.dial}${m.phone}'.replaceAll(RegExp(r'[^0-9+]'), '');

  static List<Route> routes(Member m) {
    final String n = _digits(m);
    return <Route>[
      Route(
        'Phone',
        'Dialler, or whichever app you use for calls',
        Icons.call_outlined,
        Uri(scheme: 'tel', path: n),
      ),
      Route(
        'WhatsApp',
        'Opens the chat if they are on WhatsApp',
        Icons.chat_bubble_outline_rounded,
        Uri.parse('https://wa.me/${n.replaceAll('+', '')}'),
      ),
    ];
  }

  static Future<void> open(BuildContext context, Member m) async {
    final List<Route> all = routes(m);
    final List<Route> live = <Route>[];
    for (final Route r in all) {
      if (await canLaunchUrl(r.uri)) live.add(r);
    }
    if (!context.mounted) return;

    final Route? picked = live.length == 1
        ? live.first
        : await showModalBottomSheet<Route>(
            context: context,
            backgroundColor: Palette.canvas,
            barrierColor: Palette.ink.withValues(alpha: 0.45),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            builder: (BuildContext context) =>
                _Sheet(name: m.name, routes: live.isEmpty ? all : live),
          );
    if (picked == null) return;

    final bool ok = await launchUrl(
      picked.uri,
      mode: LaunchMode.externalApplication,
    );
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Could not open ${picked.label}.')));
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.name, required this.routes});

  final String name;
  final List<Route> routes;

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
          Text('Call $name with', style: Fonts.sheetTitle),
          const SizedBox(height: Sizes.blockGap - 6),
          for (final Route r in routes) ...<Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(r),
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
                    Icon(r.icon, size: 20, color: Palette.accent),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(r.label, style: Fonts.rowTitle),
                          const SizedBox(height: 2),
                          Text(
                            r.hint,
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
