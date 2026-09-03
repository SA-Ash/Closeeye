import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/fade_route.dart';
import '../auth/api/auth_api.dart';
import '../auth/api/auth_scope.dart';
import '../auth/api/dest.dart';
import '../auth/config.dart';
import '../auth/dial_codes.dart';
import '../auth/identity.dart';
import '../auth/otp_screen.dart';
import '../auth/widgets/cta_button.dart';
import '../auth/widgets/notice.dart';
import '../auth/widgets/phone_field.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'place_screen.dart';
import 'profile.dart';
import 'widgets/field_block.dart';
import 'widgets/locked_phone.dart';
import 'widgets/plain_field.dart';
import 'widgets/progress_header.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.profile, required this.onDone});

  final Profile profile;
  final ValueChanged<Profile> onDone;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.profile.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.profile.phone,
  );
  late DialCode _code = DialCodes.byDial(widget.profile.dial);

  bool _busy = false;
  String? _error;

  Identity get _id => widget.profile.identity;

  /// Signing in by phone already proved the number; every other route
  /// still has to.
  bool get _verify => !_id.lockedPhone;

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

  bool get _namedOk => _name.text.trim().isNotEmpty;
  bool get _phoneOk => _id.lockedPhone || _phone.text.length == Auth.phoneLen;
  bool get _ready => _namedOk && _phoneOk;

  String get _hint {
    if (!_namedOk) return 'Enter your name to continue';
    if (!_phoneOk) return 'Add your number to continue';
    return _verify ? 'We will text you a six-digit code' : '';
  }

  /// Signing in by phone already sent a code; every other route sends one
  /// here, once there is a name and a number to send it about.
  String get _cta => _verify ? 'Send me a code' : 'Continue';

  Future<void> _next() async {
    if (!_ready || _busy) return;
    final AuthApi api = AuthScope.of(context);
    final NavigatorState nav = Navigator.of(context);
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    widget.profile
      ..name = _name.text.trim()
      ..phone = _id.lockedPhone ? widget.profile.phone : _phone.text
      ..dial = _id.lockedPhone ? widget.profile.dial : _code.dial;

    if (!_verify) {
      _toPlace();
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final Dest to = Dest.sms(dial: _code.dial, value: _phone.text);
      await api.sendCode(to);
      if (!mounted) return;
      nav.push(
        FadeRoute<void>(
          child: OtpScreen(
            dest: to,
            step: SetupStep.verify,
            onVerified: (_) => _toPlace(),
          ),
        ),
      );
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.quiet ? null : e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toPlace() {
    Navigator.of(context).push(
      FadeRoute<void>(
        child: PlaceScreen(profile: widget.profile, onDone: widget.onDone),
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
          child: AutofillGroup(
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
                    from: Steps.start,
                    to: Steps.at(SetupStep.details, verify: _verify),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Text('Your details', style: Fonts.title),
                        const SizedBox(height: Sizes.titleGap),
                        const Text(
                          'This is how your family will see you.',
                          style: Fonts.lead,
                        ),
                        const SizedBox(height: Sizes.headlineGap - 8),
                        FieldBlock(
                          label: 'YOUR NAME',
                          helper: _id.nameHint,
                          child: PlainField(
                            ctrl: _name,
                            hint: 'e.g. Sarah',
                            hints: const <String>[AutofillHints.name],
                          ),
                        ),
                        const SizedBox(height: Sizes.blockGap),
                        if (_id.lockedPhone)
                          FieldBlock(
                            label: 'PHONE NUMBER',
                            helper: _id.phoneHint,
                            child: LockedPhone(
                              phone: widget.profile.phone,
                              dial: widget.profile.dial,
                            ),
                          )
                        else
                          PhoneField(
                            ctrl: _phone,
                            label: 'PHONE NUMBER',
                            helper: _id.phoneHint,
                            onSubmit: _next,
                            code: _code,
                            onCode: (DialCode c) => setState(() => _code = c),
                          ),
                      ],
                    ),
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
                        label: _cta,
                        ready: _ready,
                        busy: _busy,
                        onTap: _next,
                      ),
                      Notice(text: _error),
                      const SizedBox(height: Sizes.footerGap),
                      SizedBox(
                        height: Sizes.footerH,
                        child: Text(_hint, style: Fonts.footer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
