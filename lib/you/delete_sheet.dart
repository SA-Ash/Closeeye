import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'widgets/you_bits.dart';

/// Closing the space for good. It says exactly what goes, names the people
/// it goes for, and makes you type the word.
Future<bool> openDeleteSheet(
  BuildContext context, {
  required String people,
  required int voice,
}) async {
  final bool? out = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.55),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext sheet) => _DeleteSheet(people: people, voice: voice),
  );
  return out ?? false;
}

class _DeleteSheet extends StatefulWidget {
  const _DeleteSheet({required this.people, required this.voice});

  final String people;
  final int voice;

  @override
  State<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends State<_DeleteSheet> {
  static const String _word = 'delete';

  final TextEditingController _typed = TextEditingController();

  @override
  void initState() {
    super.initState();
    _typed.addListener(_sync);
  }

  @override
  void dispose() {
    _typed
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() => setState(() {});

  bool get _ready => _typed.text.trim().toLowerCase() == _word;

  @override
  Widget build(BuildContext context) {
    final double keys = MediaQuery.viewInsetsOf(context).bottom;
    final double pad = keys > 0
        ? keys + 12
        : MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;

    return Padding(
      padding: EdgeInsets.only(bottom: pad),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Sizes.gutter, 12, Sizes.gutter, 0),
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
            const Text('Delete your account?', style: Fonts.sheetTitle),
            const SizedBox(height: 6),
            const Text(
              'Your circle closes for everyone in it.',
              style: Fonts.lead,
            ),
            const SizedBox(height: Sizes.blockGap - 6),
            _Loss(
              icon: Icons.people_outline_rounded,
              line: '${widget.people} lose this space',
            ),
            _Loss(
              icon: Icons.mic_none_rounded,
              line: widget.voice == 0
                  ? 'Every letter is erased and cannot be recovered'
                  : '${widget.voice} voice '
                        '${widget.voice == 1 ? 'letter is' : 'letters are'} '
                        'erased and cannot be recovered',
            ),
            const _Loss(
              icon: Icons.shield_outlined,
              line: 'Guardian visits stop immediately',
            ),
            const SizedBox(height: Sizes.blockGap - 6),
            Text.rich(
              TextSpan(
                style: Fonts.lead.copyWith(color: Palette.gold),
                children: const <InlineSpan>[
                  TextSpan(text: 'Type '),
                  TextSpan(
                    text: _word,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' to confirm'),
                ],
              ),
            ),
            const SizedBox(height: Sizes.labelGap),
            Container(
              height: Sizes.fieldH,
              padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: Palette.field,
                borderRadius: BorderRadius.circular(Sizes.fieldRadius),
                border: Border.all(
                  color: _ready ? Palette.rustSoft : Palette.line,
                  width: _ready ? 1.4 : 1,
                ),
              ),
              child: TextField(
                controller: _typed,
                style: Fonts.input,
                cursorColor: Palette.ink,
                autocorrect: false,
                textCapitalization: TextCapitalization.none,
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: _word,
                  hintStyle: Fonts.input.copyWith(color: Palette.inkFaint),
                ),
              ),
            ),
            const SizedBox(height: Sizes.blockGap - 6),
            WideButton(
              label: 'Delete account',
              filled: false,
              tone: Palette.rust,
              ready: _ready,
              onTap: () {
                HapticFeedback.heavyImpact();
                Navigator.of(context).pop(true);
              },
            ),
            const SizedBox(height: Sizes.stackGap - 4),
            Center(
              child: Tappable(
                onTap: () => Navigator.of(context).pop(false),
                label: 'Keep my account',
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  child: Text(
                    'Keep my account',
                    style: Fonts.option.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Loss extends StatelessWidget {
  const _Loss({required this.icon, required this.line});

  final IconData icon;
  final String line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 17, color: Palette.rust),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              line,
              style: Fonts.rowTitle.copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.w500,
                color: Palette.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
