import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

Future<bool> askConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String keep,
  required String go,
  String? foot,
}) async {
  final bool? out = await showDialog<bool>(
    context: context,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    builder: (BuildContext context) =>
        _Confirm(title: title, body: body, keep: keep, go: go, foot: foot),
  );
  return out ?? false;
}

class _Confirm extends StatelessWidget {
  const _Confirm({
    required this.title,
    required this.body,
    required this.keep,
    required this.go,
    this.foot,
  });

  final String title;
  final String body;
  final String keep;
  final String go;
  final String? foot;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Palette.field,
      insetPadding: const EdgeInsets.symmetric(horizontal: Sizes.gutter),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.panelRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.rust.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 22,
                color: Palette.rust,
              ),
            ),
            const SizedBox(height: Sizes.blockGap - 6),
            Text(
              title,
              style: Fonts.comingTitle.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(body, style: Fonts.lead, textAlign: TextAlign.center),
            const SizedBox(height: Sizes.blockGap),
            Row(
              children: <Widget>[
                Expanded(
                  child: _Btn(
                    label: keep,
                    fill: Palette.field,
                    ink: Palette.ink,
                    edge: Palette.line,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: Sizes.rowGap),
                Expanded(
                  child: _Btn(
                    label: go,
                    fill: Palette.rust,
                    ink: Palette.onInk,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
            if (foot != null) ...<Widget>[
              const SizedBox(height: Sizes.stackGap),
              Text(foot!, style: Fonts.footer, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.fill,
    required this.ink,
    required this.onTap,
    this.edge,
  });

  final String label;
  final Color fill;
  final Color ink;
  final VoidCallback onTap;
  final Color? edge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: Sizes.actH + 6,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: edge == null ? null : Border.all(color: edge!),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Fonts.option.copyWith(fontWeight: FontWeight.w600, color: ink),
        ),
      ),
    );
  }
}
