import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../countries.dart';

class CountryField extends StatelessWidget {
  const CountryField({super.key, required this.value, required this.onPick});

  final String value;
  final ValueChanged<String> onPick;

  Future<void> _open(BuildContext context) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Palette.canvas,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) => const _Sheet(),
    );
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    final bool empty = value.isEmpty;

    return Semantics(
      button: true,
      label: empty ? 'Select a country' : value,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _open(context),
        child: Container(
          height: Sizes.fieldH,
          padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.fieldRadius),
            border: Border.all(color: Palette.line),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.public,
                size: 18,
                color: empty ? Palette.inkFaint : Palette.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  empty ? 'Select a country' : value,
                  style: empty
                      ? Fonts.input.copyWith(color: Palette.inkFaint)
                      : Fonts.input,
                ),
              ),
              const Icon(Icons.expand_more, size: 18, color: Palette.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sheet extends StatefulWidget {
  const _Sheet();

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final TextEditingController _q = TextEditingController();
  List<String> _hits = Countries.all;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _filter(String v) {
    final String q = v.trim().toLowerCase();
    setState(() {
      _hits = q.isEmpty
          ? Countries.all
          : Countries.all
                .where((String c) => c.toLowerCase().contains(q))
                .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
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
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                18,
                Sizes.gutter,
                12,
              ),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: Palette.field,
                  borderRadius: BorderRadius.circular(Sizes.fieldRadius),
                  border: Border.all(color: Palette.line),
                ),
                child: TextField(
                  controller: _q,
                  autofocus: true,
                  style: Fonts.input,
                  cursorColor: Palette.ink,
                  onChanged: _filter,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'Search countries',
                    hintStyle: Fonts.input.copyWith(color: Palette.inkFaint),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: _hits.length,
                itemBuilder: (BuildContext context, int i) {
                  return ListTile(
                    title: Text(_hits[i], style: Fonts.input),
                    onTap: () => Navigator.of(context).pop(_hits[i]),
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
