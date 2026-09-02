import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/config.dart';
import '../auth/dial_codes.dart';
import '../auth/widgets/cta_button.dart';
import '../auth/widgets/phone_field.dart';
import '../setup/widgets/field_block.dart';
import '../setup/widgets/plain_field.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'invite.dart';
import 'kin.dart';
import 'widgets/role_chips.dart';
import 'widgets/urgent_card.dart';

Future<Member?> openAddSheet(BuildContext context, String dial) {
  return showModalBottomSheet<Member>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.55),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext context) => _AddSheet(dial: dial),
  );
}

class _AddSheet extends StatefulWidget {
  const _AddSheet({required this.dial});

  final String dial;

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late DialCode _code = DialCodes.byDial(widget.dial);
  Kin? _kin;
  bool _second = false;
  bool _urgent = true;

  static const int _noteCap = 140;

  @override
  void initState() {
    super.initState();
    _name.addListener(_sync);
    _phone.addListener(_sync);
    _note.addListener(_sync);
  }

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _name,
      _phone,
      _note,
    ]) {
      c
        ..removeListener(_sync)
        ..dispose();
    }
    super.dispose();
  }

  void _sync() => setState(() {});

  bool get _oneOk => _kin != null && _name.text.trim().isNotEmpty;
  bool get _twoOk => _phone.text.length == Auth.phoneLen;

  Future<void> _send() async {
    if (!_twoOk) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();

    final String name = _name.text.trim();
    final Kin kin = _kin!;
    final String note = _note.text.trim();
    final String link = Invite.base + Invite.token();

    await Invite.send(name: name, kin: kin, link: link);
    if (!mounted) return;

    Navigator.of(context).pop(
      Member(
          name: name,
          kin: kin,
          dial: _code.dial,
          phone: _phone.text,
          link: link,
          invitedAt: DateTime.now(),
        )
        ..emergency = _urgent
        ..note = note.isEmpty ? null : note,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double keys = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keys),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: (MediaQuery.sizeOf(context).height - keys) * 0.92,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                18,
                Sizes.gutter,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('ADD SOMEONE', style: Fonts.stamp),
                        SizedBox(height: Sizes.labelGap),
                        Text(
                          'Who are you\nbringing closer?',
                          style: Fonts.title,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _second
                        ? setState(() => _second = false)
                        : Navigator.of(context).pop(),
                    child: Container(
                      width: Sizes.closeD,
                      height: Sizes.closeD,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Palette.line),
                      ),
                      child: Icon(
                        _second ? Icons.arrow_back : Icons.close,
                        size: 16,
                        color: Palette.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  Sizes.blockGap,
                  Sizes.gutter,
                  Sizes.blockGap,
                ),
                child: _second ? _two() : _one(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                0,
                Sizes.gutter,
                Sizes.bottomPad,
              ),
              child: Column(
                children: <Widget>[
                  CtaButton(
                    label: _second ? 'Send invitation' : 'Continue',
                    ready: _second ? _twoOk : _oneOk,
                    onTap: _second
                        ? _send
                        : () => setState(() => _second = true),
                  ),
                  const SizedBox(height: Sizes.footerGap),
                  SizedBox(
                    height: Sizes.footerH,
                    child: Text(
                      _second
                          ? (_twoOk
                                ? "They'll be asked to accept before anything "
                                      'is shared'
                                : 'Add their number to continue')
                          : 'Pick a role and give their name',
                      style: Fonts.footer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _one() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('THEIR ROLE', style: Fonts.label),
        const SizedBox(height: Sizes.labelGap + 2),
        RoleChips(
          value: _kin,
          onPick: (Kin k) {
            HapticFeedback.selectionClick();
            setState(() => _kin = k);
          },
        ),
        const SizedBox(height: Sizes.blockGap),
        FieldBlock(
          label: 'THEIR NAME',
          child: PlainField(ctrl: _name, hint: 'e.g. Amma'),
        ),
      ],
    );
  }

  Widget _two() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PhoneField(
          ctrl: _phone,
          label: 'THEIR PHONE NUMBER',
          helper:
              'Used only to send the invite. Never shared with anyone '
              'else in the space.',
          onSubmit: _send,
          code: _code,
          onCode: (DialCode c) => setState(() => _code = c),
        ),
        const SizedBox(height: Sizes.blockGap),
        UrgentCard(
          on: _urgent,
          onFlip: (bool v) => setState(() => _urgent = v),
          who: (_kin?.obj ?? 'them'),
        ),
        const SizedBox(height: Sizes.blockGap),
        Row(
          children: <Widget>[
            const Expanded(
              child: Text('A NOTE WITH THE INVITE', style: Fonts.label),
            ),
            Text(
              'OPTIONAL · ${_note.text.length}/$_noteCap',
              style: Fonts.count,
            ),
          ],
        ),
        const SizedBox(height: Sizes.labelGap),
        Container(
          padding: const EdgeInsets.all(Sizes.fieldPad),
          decoration: BoxDecoration(
            color: Palette.field,
            borderRadius: BorderRadius.circular(Sizes.fieldRadius),
            border: Border.all(color: Palette.line),
          ),
          child: TextField(
            controller: _note,
            style: Fonts.input,
            cursorColor: Palette.ink,
            minLines: 3,
            maxLines: 4,
            maxLength: _noteCap,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              counterText: '',
              hintText:
                  "Why you'd like them here — a reason travels better "
                  'than a code.',
              hintStyle: Fonts.input.copyWith(color: Palette.inkFaint),
            ),
          ),
        ),
      ],
    );
  }
}
