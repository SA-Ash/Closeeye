import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../conversation.dart';

class AttachChip extends StatelessWidget {
  const AttachChip({
    super.key,
    required this.file,
    required this.onDrop,
    required this.onSwap,
  });

  final Attachment file;
  final VoidCallback onDrop;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final bool bad = !file.ok;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.actRadius),
            border: Border.all(color: bad ? Palette.rustSoft : Palette.line),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bad
                      ? Palette.rust.withValues(alpha: 0.10)
                      : Palette.sand.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  bad
                      ? Icons.videocam_off_outlined
                      : file.kind == Kind.image
                      ? Icons.image_outlined
                      : file.kind == Kind.clip
                      ? Icons.graphic_eq_rounded
                      : Icons.description_outlined,
                  size: 19,
                  color: bad ? Palette.rust : Palette.inkMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      file.name,
                      style: Fonts.rowTitle.copyWith(
                        fontSize: 15,
                        color: bad ? Palette.inkMuted : Palette.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      file.meta,
                      style: bad
                          ? Fonts.rowSub.copyWith(color: Palette.rust)
                          : Fonts.rowSub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDrop,
                child: const SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: Palette.inkFaint,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (bad) ...<Widget>[
          const SizedBox(height: Sizes.stackGap - 4),
          Container(
            padding: const EdgeInsets.all(Sizes.cardPad - 2),
            decoration: BoxDecoration(
              color: Palette.rust.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(Sizes.actRadius),
              border: Border.all(color: Palette.rustSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  file.why ?? "Close Eye can't read this file",
                  style: Fonts.rowTitle.copyWith(
                    fontSize: 15,
                    color: Palette.rust,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Photos and documents work today. For a recording, use the '
                  'voice reply instead.',
                  style: Fonts.rowSub,
                ),
                const SizedBox(height: Sizes.stackGap + 2),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _Btn(
                        label: 'Choose another file',
                        filled: true,
                        onTap: onSwap,
                      ),
                    ),
                    const SizedBox(width: Sizes.rowGap),
                    _Btn(label: 'Remove', filled: false, onTap: onDrop),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.label, required this.filled, required this.onTap});

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.actH,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Palette.ink : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled ? null : Border.all(color: Palette.line),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: filled
              ? Fonts.chip.copyWith(
                  color: Palette.onInk,
                  fontWeight: FontWeight.w600,
                )
              : Fonts.chip,
        ),
      ),
    );
  }
}
