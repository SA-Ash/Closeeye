import 'package:flutter/material.dart';
import 'package:world_flags/world_flags.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../dial_codes.dart';

class Flag extends StatelessWidget {
  const Flag({super.key, required this.iso});

  final String iso;

  @override
  Widget build(BuildContext context) {
    WorldCountry? c;
    try {
      c = WorldCountry.fromCodeShort(iso);
    } catch (_) {
      c = null;
    }

    return SizedBox(
      width: Sizes.flagW,
      height: Sizes.flagH,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.flagRadius),
        child: c == null
            ? const ColoredBox(color: Palette.mute)
            : CountryFlag.simplified(
                c,
                width: Sizes.flagW,
                height: Sizes.flagH,
              ),
      ),
    );
  }
}

Future<DialCode?> pickDialCode(BuildContext context, DialCode current) {
  return showModalBottomSheet<DialCode>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext context) => _Sheet(current: current),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.current});

  final DialCode current;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final TextEditingController _q = TextEditingController();
  List<DialCode> _hits = DialCodes.all;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _filter(String v) {
    final String q = v.trim().toLowerCase();
    setState(() {
      _hits = q.isEmpty
          ? DialCodes.all
          : DialCodes.all.where((DialCode c) => c.matches(q)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final DialCode current = widget.current;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height:
            (MediaQuery.sizeOf(context).height -
                MediaQuery.viewInsetsOf(context).bottom) *
            0.82,
        child: Column(
          children: <Widget>[
            const SizedBox(height: 12),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                20,
                Sizes.gutter,
                0,
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text('Country code', style: Fonts.title),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: Navigator.of(context).pop,
                    child: Container(
                      width: Sizes.closeD,
                      height: Sizes.closeD,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Palette.line),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Palette.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                16,
                Sizes.gutter,
                10,
              ),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: Palette.field,
                  borderRadius: BorderRadius.circular(Sizes.fieldRadius),
                  border: Border.all(color: Palette.line),
                ),
                child: TextField(
                  controller: _q,
                  style: Fonts.input,
                  cursorColor: Palette.ink,
                  onChanged: _filter,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'Search country or code',
                    hintStyle: Fonts.input.copyWith(color: Palette.inkFaint),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                4,
                Sizes.gutter,
                8,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${_hits.length} countries', style: Fonts.count),
              ),
            ),
            Expanded(
              child: ListView.separated(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: _hits.length,
                separatorBuilder: (BuildContext context, int i) =>
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: Sizes.gutter),
                      child: ColoredBox(
                        color: Palette.line,
                        child: SizedBox(height: 0.6, width: double.infinity),
                      ),
                    ),
                itemBuilder: (BuildContext context, int i) {
                  final DialCode c = _hits[i];
                  final bool on =
                      c.iso == current.iso && c.dial == current.dial;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(c),
                    child: SizedBox(
                      height: Sizes.sheetRow,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sizes.gutter,
                        ),
                        child: Row(
                          children: <Widget>[
                            Flag(iso: c.iso),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                c.name,
                                style: on ? Fonts.rowOn : Fonts.row,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              c.dial,
                              style: on ? Fonts.dialOn : Fonts.dialOff,
                            ),
                            SizedBox(
                              width: 26,
                              child: on
                                  ? const Align(
                                      alignment: Alignment.centerRight,
                                      child: Icon(
                                        Icons.check,
                                        size: 17,
                                        color: Palette.ink,
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
