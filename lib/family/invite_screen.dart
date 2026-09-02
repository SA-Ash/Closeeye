import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/fade_route.dart';
import '../auth/config.dart';
import '../auth/dial_codes.dart';
import '../auth/widgets/cta_button.dart';
import '../auth/widgets/phone_field.dart';
import '../setup/profile.dart';
import '../setup/widgets/field_block.dart';
import '../setup/widgets/plain_field.dart';
import '../setup/widgets/progress_header.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'invite.dart';
import 'kin.dart';
import 'sent_screen.dart';
import 'widgets/role_chips.dart';
import 'widgets/urgent_card.dart';

class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key, required this.profile, required this.onDone});

  final Profile profile;
  final ValueChanged<Profile> onDone;

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  /// Signing in by phone already proved the number; every other route
  /// still has to confirm it, which adds a step to the bar.
  bool get _verify => !widget.profile.identity.lockedPhone;

  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  late DialCode _code = DialCodes.byDial(widget.profile.dial);
  Kin? _kin;
  bool _reach = false;
  bool _urgent = true;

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

  String get _who => _name.text.trim();
  Kin get _role => _kin ?? Kin.dear;

  bool get _oneOk => _kin != null && _who.isNotEmpty;
  bool get _twoOk => _phone.text.length == Auth.phoneLen;

  String get _hint {
    if (!_reach) {
      return _oneOk
          ? 'Next: how to reach ${_role.obj}'
          : 'Pick a role and give their name';
    }
    return _twoOk
        ? "${_role.they}'ll be asked to accept before anything is shared"
        : 'Add their number to continue';
  }

  Future<void> _send() async {
    if (!_twoOk) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();

    final String link = Invite.base + Invite.token();
    final Member m = Member(
      name: _who,
      kin: _role,
      dial: _code.dial,
      phone: _phone.text,
      link: link,
      invitedAt: DateTime.now(),
    )..emergency = _urgent;

    await Invite.send(name: _who, kin: _role, link: link);
    if (!mounted) return;

    widget.profile.members.add(m);
    Navigator.of(context).push(
      FadeRoute<void>(
        child: SentScreen(
          profile: widget.profile,
          member: m,
          onDone: widget.onDone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double pad = math.max(
      Sizes.bottomPad,
      MediaQuery.viewPaddingOf(context).bottom + 8,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Palette.canvas,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Palette.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  8,
                  Sizes.gutter,
                  0,
                ),
                child: ProgressHeader(
                  from: _reach
                      ? Steps.at(SetupStep.invite, verify: _verify)
                      : Steps.before(SetupStep.invite, verify: _verify),
                  to: _reach
                      ? Steps.at(SetupStep.reach, verify: _verify)
                      : Steps.at(SetupStep.invite, verify: _verify),
                  onBack: _reach ? () => setState(() => _reach = false) : null,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Sizes.gutter,
                    Sizes.stepGapY,
                    Sizes.gutter,
                    Sizes.blockGap,
                  ),
                  child: _reach ? _two() : _one(),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  0,
                  Sizes.gutter,
                  pad,
                ),
                child: Column(
                  children: <Widget>[
                    CtaButton(
                      label: _reach ? 'Send invitation' : 'Continue',
                      ready: _reach ? _twoOk : _oneOk,
                      onTap: _reach
                          ? _send
                          : () => setState(() => _reach = true),
                    ),
                    const SizedBox(height: Sizes.footerGap),
                    SizedBox(
                      height: Sizes.footerH,
                      child: Text(_hint, style: Fonts.footer),
                    ),
                    if (!_reach) ...<Widget>[
                      const SizedBox(height: Sizes.helperGap),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onDone(widget.profile),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'I will add someone later',
                            style: Fonts.linkOff,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _one() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('Who are you\nbringing closer?', style: Fonts.title),
        const SizedBox(height: Sizes.titleGap),
        const Text(
          'One person is enough to begin. You can add more whenever you like.',
          style: Fonts.lead,
        ),
        const SizedBox(height: Sizes.headlineGap - 8),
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
        Text('How do you\nreach $_who?', style: Fonts.title),
        const SizedBox(height: Sizes.titleGap),
        Text(
          '${_role.their} number sends the invitation, and lets you call '
          '${_role.obj} when it matters.',
          style: Fonts.lead,
        ),
        const SizedBox(height: Sizes.headlineGap - 8),
        PhoneField(
          ctrl: _phone,
          label: 'THEIR PHONE NUMBER',
          helper:
              'Used only to send the invitation. Never shared with '
              'anyone else in your space.',
          onSubmit: _send,
          code: _code,
          onCode: (DialCode c) => setState(() => _code = c),
        ),
        const SizedBox(height: Sizes.blockGap),
        UrgentCard(
          on: _urgent,
          onFlip: (bool v) => setState(() => _urgent = v),
          who: _role.obj,
        ),
      ],
    );
  }
}
