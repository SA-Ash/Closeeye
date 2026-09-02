import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../auth/config.dart';
import '../auth/dial_codes.dart';
import '../auth/identity.dart';
import '../auth/widgets/phone_field.dart';
import '../auth/widgets/tappable.dart';
import '../setup/profile.dart';
import '../setup/widgets/field_block.dart';
import '../setup/widgets/locked_phone.dart';
import '../setup/widgets/plain_field.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'widgets/you_bits.dart';

/// Editing the three things about you the app actually uses: the name your
/// family sees, the number a Guardian would ring, and the address you signed
/// in with — that last one is not yours to change here.
class EditScreen extends StatefulWidget {
  const EditScreen({
    super.key,
    required this.profile,
    required this.pad,
    required this.onBack,
    required this.onSaved,
  });

  final Profile profile;
  final double pad;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.profile.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.profile.phone,
  );
  late DialCode _code = DialCodes.byDial(widget.profile.dial);
  late String? _photo = widget.profile.photo;

  Profile get _p => widget.profile;
  Identity get _id => _p.identity;

  @override
  void initState() {
    super.initState();
    _name.addListener(_sync);
    _phone.addListener(_sync);
  }

  @override
  void dispose() {
    _name
      ..removeListener(_sync)
      ..dispose();
    _phone
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() => setState(() {});

  bool get _phoneOk => _id.lockedPhone || _phone.text.length == Auth.phoneLen;

  bool get _changed =>
      _name.text.trim() != _p.name ||
      _phone.text != _p.phone ||
      _code.dial != _p.dial ||
      _photo != _p.photo;

  bool get _ready => _name.text.trim().isNotEmpty && _phoneOk && _changed;

  void _save() {
    if (!_ready) return;
    HapticFeedback.mediumImpact();
    FocusScope.of(context).unfocus();
    _p
      ..name = _name.text.trim()
      ..phone = _phone.text
      ..dial = _code.dial
      ..photo = _photo;
    widget.onSaved();
  }

  Future<void> _pickPhoto() async {
    HapticFeedback.selectionClick();
    try {
      final XFile? shot = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        imageQuality: 88,
      );
      if (shot == null || !mounted) return;
      setState(() => _photo = shot.path);
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open your photos.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String letter = _name.text.trim().isEmpty
        ? '?'
        : _name.text.trim()[0].toUpperCase();
    final String? shot = _photo;
    final String? mail = _p.email;

    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, widget.pad),
      children: <Widget>[
        TopBack(
          label: 'Edit profile',
          onBack: widget.onBack,
          action: 'Save',
          actionOn: _ready,
          onAction: _save,
        ),
        const SizedBox(height: Sizes.blockGap),
        Center(
          child: Tappable(
            onTap: _pickPhoto,
            label: 'Change photo',
            child: Column(
              children: <Widget>[
                Container(
                  width: Sizes.bigFace,
                  height: Sizes.bigFace,
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(
                    color: Palette.mintWash,
                    shape: BoxShape.circle,
                  ),
                  child: shot == null
                      ? Text(
                          letter,
                          style: Fonts.person.copyWith(
                            fontSize: 38,
                            color: Palette.accent,
                          ),
                        )
                      : Image.file(
                          File(shot),
                          width: Sizes.bigFace,
                          height: Sizes.bigFace,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Text(
                            letter,
                            style: Fonts.person.copyWith(
                              fontSize: 38,
                              color: Palette.accent,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: Sizes.stackGap),
                Text(
                  'Change photo',
                  style: Fonts.link.copyWith(
                    fontSize: 15,
                    color: Palette.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sizes.blockGap + 6),
        FieldBlock(
          label: 'NAME',
          helper: 'This is how your family sees you.',
          child: PlainField(
            ctrl: _name,
            hint: 'Your name',
            hints: const <String>[AutofillHints.name],
          ),
        ),
        const SizedBox(height: Sizes.blockGap),
        if (_id.lockedPhone)
          FieldBlock(
            label: 'PHONE',
            helper: 'Verified when you signed in.',
            child: LockedPhone(phone: _p.phone, dial: _p.dial),
          )
        else
          PhoneField(
            ctrl: _phone,
            label: 'PHONE',
            helper: 'Used if a Guardian needs to reach you.',
            onSubmit: _save,
            code: _code,
            onCode: (DialCode c) => setState(() => _code = c),
          ),
        if (mail != null) ...<Widget>[
          const SizedBox(height: Sizes.blockGap),
          FieldBlock(
            label: 'EMAIL',
            helper: 'Signed in with ${_route(_id)}.',
            child: _Locked(value: mail),
          ),
        ],
      ],
    );
  }

  static String _route(Identity id) => switch (id.route) {
    AuthRoute.google => 'Google',
    AuthRoute.apple => 'Apple',
    AuthRoute.email => 'your email',
    AuthRoute.phone => 'your phone',
  };
}

/// A field you can read but not change.
class _Locked extends StatelessWidget {
  const _Locked({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      readOnly: true,
      label: '$value, locked',
      excludeSemantics: true,
      child: Container(
        height: Sizes.fieldH,
        padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
        decoration: BoxDecoration(
          color: Palette.mute,
          borderRadius: BorderRadius.circular(Sizes.fieldRadius),
          border: Border.all(color: Palette.line),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                value,
                style: Fonts.input.copyWith(color: Palette.inkMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.lock_outline, size: 16, color: Palette.inkFaint),
          ],
        ),
      ),
    );
  }
}
