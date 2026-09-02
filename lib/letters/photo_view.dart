import 'package:flutter/material.dart';

import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'letter.dart';

Future<void> openPhoto(
  BuildContext context,
  Letter post,
  ValueChanged<String> onDo,
) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Palette.disc,
      pageBuilder: (_, _, _) => _Viewer(post: post, onDo: onDo),
      transitionsBuilder: (_, Animation<double> a, _, Widget child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

class _Viewer extends StatefulWidget {
  const _Viewer({required this.post, required this.onDo});

  final Letter post;
  final ValueChanged<String> onDo;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  bool _menu = false;

  void _fire(String what) {
    setState(() => _menu = false);
    widget.onDo(what);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Letter p = widget.post;

    return Scaffold(
      backgroundColor: Palette.disc,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Sizes.gutter,
                    8,
                    Sizes.gutter,
                    0,
                  ),
                  child: Row(
                    children: <Widget>[
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 34,
                          height: 44,
                          child: Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: Palette.onDark,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              p.title ?? 'Photo',
                              style: Fonts.rowTitle.copyWith(
                                color: Palette.onDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Today, ${p.clock}',
                              style: Fonts.rowSub.copyWith(
                                color: Palette.onDarkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _fire('star'),
                        child: SizedBox(
                          width: 40,
                          height: 44,
                          child: Icon(
                            p.starred
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 22,
                            color: p.starred ? Palette.mint : Palette.onDark,
                          ),
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _menu = !_menu),
                        child: const SizedBox(
                          width: 40,
                          height: 44,
                          child: Icon(
                            Icons.more_horiz_rounded,
                            size: 22,
                            color: Palette.onDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.all(Sizes.gutter),
                      decoration: BoxDecoration(
                        color: Palette.plate,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Text(
                            p.title ?? 'photo',
                            style: Fonts.note,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (p.text != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Sizes.gutter,
                      0,
                      Sizes.gutter,
                      Sizes.blockGap,
                    ),
                    child: Text(
                      '"${p.text}"',
                      style: Fonts.body.copyWith(
                        fontSize: 16,
                        color: Palette.onDark,
                      ),
                    ),
                  ),
              ],
            ),
            if (_menu)
              Positioned(
                right: Sizes.gutter,
                top: 52,
                child: _Sheet(onDo: _fire),
              ),
          ],
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.onDo});

  final ValueChanged<String> onDo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.actRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Line(Icons.star_border_rounded, 'Memories', () => onDo('star')),
          _Line(Icons.reply_rounded, 'Reply the message', () => onDo('reply')),
          _Line(
            Icons.shortcut_rounded,
            'Forward to someone',
            () => onDo('forward'),
          ),
          _Line(Icons.push_pin_outlined, 'Pin in this chat', () => onDo('pin')),
          _Line(
            Icons.download_rounded,
            'Save to your phone',
            () => onDo('save'),
          ),
          _Line(
            Icons.delete_outline_rounded,
            'Delete for you',
            () => onDo('drop'),
            red: true,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.label, this.onTap, {this.red = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool red;

  @override
  Widget build(BuildContext context) {
    final Color tint = red ? Palette.rust : Palette.ink;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        color: red ? Palette.rust.withValues(alpha: 0.06) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 19, color: tint),
            const SizedBox(width: 14),
            Text(label, style: Fonts.option.copyWith(color: tint)),
          ],
        ),
      ),
    );
  }
}
