import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../signal.dart';

class SignalCard extends StatelessWidget {
  const SignalCard({
    super.key,
    required this.signal,
    required this.onAccept,
    required this.onDismiss,
  });

  final Signal signal;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad),
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: signal.tone,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                signal.eyebrow,
                style: Fonts.eyebrow.copyWith(color: signal.tone),
              ),
            ],
          ),
          const SizedBox(height: Sizes.labelGap + 2),
          Text(signal.title, style: Fonts.comingTitle),
          const SizedBox(height: 5),
          Text(signal.body, style: Fonts.lead),
          if (signal.accept != null) ...<Widget>[
            const SizedBox(height: Sizes.blockGap - 6),
            // Wraps rather than a Row: at the larger text sizes, or on a
            // narrow phone, the two labels stop fitting side by side.
            Wrap(
              spacing: Sizes.rowGap,
              runSpacing: Sizes.rowGap,
              children: <Widget>[
                _Act(label: signal.accept!, filled: true, onTap: onAccept),
                if (signal.dismiss != null)
                  _Act(label: signal.dismiss!, filled: false, onTap: onDismiss),
              ],
            ),
          ],
          if (signal.link != null) ...<Widget>[
            const SizedBox(height: Sizes.blockGap - 8),
            Tappable(
              onTap: onAccept,
              label: signal.link,
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      signal.link!,
                      style: Fonts.link.copyWith(color: Palette.accent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: Palette.accent,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Act extends StatelessWidget {
  const _Act({required this.label, required this.filled, required this.onTap});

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
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: filled ? Palette.ink : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled ? null : Border.all(color: Palette.line),
        ),
        // widthFactor keeps the pill hugging its label inside the Wrap,
        // which would otherwise stretch it across the whole line.
        child: Center(
          widthFactor: 1,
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
      ),
    );
  }
}

class NoteRow extends StatelessWidget {
  const NoteRow({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Icon(note.icon, size: 17, color: Palette.inkMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              note.text,
              style: Fonts.lead.copyWith(color: Palette.inkSoft),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Text(note.when, style: Fonts.count),
        ],
      ),
    );
  }
}
