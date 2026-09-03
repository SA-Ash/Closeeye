import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../setup/widgets/progress_header.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'api/auth_api.dart';
import 'api/auth_scope.dart';
import 'api/dest.dart';
import 'api/session.dart';
import 'config.dart';
import 'identity.dart';
import 'widgets/aside_row.dart';
import 'widgets/call_row.dart';
import 'widgets/cta_button.dart';
import 'widgets/otp_boxes.dart';
import 'widgets/resend_row.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.dest,
    required this.onVerified,
    this.step,
  });

  final Dest dest;
  final ValueChanged<Identity> onVerified;

  /// Set when this sits inside setup rather than sign-in, so the screen
  /// carries the same progress bar as the steps either side of it.
  final SetupStep? step;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _node = FocusNode();
  final GlobalKey<ResendRowState> _resend = GlobalKey<ResendRowState>();
  bool _busy = false;
  String? _error;
  String _bad = '';

  bool get _mail => widget.dest.mail;

  @override
  void initState() {
    super.initState();
    _code.addListener(_sync);
    _node.addListener(_sync);
  }

  @override
  void dispose() {
    _code
      ..removeListener(_sync)
      ..dispose();
    _node
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() {
    if (_error != null && _code.text != _bad) _error = null;
    setState(() {});
  }

  /// `STEP 2 OF 2` on the way in, `STEP 2 OF 6` inside setup.
  String get _step {
    final SetupStep? at = widget.step;
    if (at == null) return 'STEP 2 OF 2';
    final List<SetupStep> flow = Steps.flow(verify: true);
    return 'STEP ${flow.indexOf(at) + 1} OF ${flow.length}';
  }

  int get _left => Auth.codeLen - _code.text.length;
  bool get _full => _left == 0;
  bool get _ready => _full && _error == null;

  String get _pretty {
    if (_mail) return widget.dest.value;
    final String p = widget.dest.value;
    final String d = widget.dest.dial;
    if (p.length != Auth.phoneLen) return '$d $p';
    return '$d ${p.substring(0, 5)} ${p.substring(5)}';
  }

  String get _arrival => _mail
      ? '. Check spam if it is not there in a minute.'
      : '. It arrives within a minute.';

  String get _status {
    final String? wrong = _error;
    if (wrong != null) return wrong;
    if (_busy) return 'Checking that code';
    if (_full) return 'All six in. Ready to verify.';
    if (_left == Auth.codeLen) return 'Waiting for all six digits';
    if (_left == 1) return 'Waiting for the last digit';
    return 'Waiting for the last $_left digits';
  }

  Identity _identity(Account who) => _mail
      ? Identity(
          route: AuthRoute.email,
          email: who.email ?? widget.dest.value,
          name: who.name ?? Identity.nameFromEmail(widget.dest.value),
        )
      : Identity(
          route: AuthRoute.phone,
          phone: widget.dest.value,
          dial: widget.dest.dial,
          name: who.name,
        );

  Future<void> _verify() async {
    if (!_ready || _busy) return;
    final AuthApi api = AuthScope.of(context);
    setState(() => _busy = true);

    try {
      final Session got = await api.checkCode(widget.dest, _code.text);
      if (!mounted) return;
      HapticFeedback.selectionClick();
      _node.unfocus();
      TextInput.finishAutofillContext();
      widget.onVerified(_identity(got.account));
    } on AuthFailure catch (e) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _bad = _code.text;
        _error = e.message;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Resending asks the server for a new code, which retires the old one.
  Future<void> _again() async {
    if (_busy) return;
    final AuthApi api = AuthScope.of(context);
    HapticFeedback.selectionClick();
    setState(() {
      _error = null;
      _bad = '';
      _busy = true;
    });
    _code.clear();

    try {
      await api.sendCode(widget.dest);
      if (mounted) _node.requestFocus();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (widget.step != null)
                    ProgressHeader(
                      from: Steps.before(widget.step!, verify: true),
                      to: Steps.at(widget.step!, verify: true),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: Navigator.of(context).pop,
                        child: const SizedBox(
                          height: Sizes.backH,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.arrow_back,
                                size: 18,
                                color: Palette.inkSoft,
                              ),
                              SizedBox(width: 8),
                              Text('Back', style: Fonts.back),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: Sizes.stepGapY),
                  Text(_step, style: Fonts.step),
                  const SizedBox(height: Sizes.labelGap + 4),
                  const Text(
                    'Enter the code\nwe sent you.',
                    style: Fonts.headline,
                  ),
                  const SizedBox(height: Sizes.bodyGap),
                  Text.rich(
                    TextSpan(
                      style: Fonts.hint,
                      children: <InlineSpan>[
                        const TextSpan(text: 'Six digits, sent to '),
                        TextSpan(
                          text: _pretty,
                          style: Fonts.link.copyWith(height: 1.4),
                        ),
                        TextSpan(text: _arrival),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sizes.otpGroupGap),
                  OtpBoxes(
                    ctrl: _code,
                    node: _node,
                    error: _error != null,
                    onFilled: (_) => HapticFeedback.selectionClick(),
                  ),
                  const SizedBox(height: Sizes.labelGap + 4),
                  Text(
                    _status,
                    style: _error != null
                        ? Fonts.hint.copyWith(color: Palette.danger)
                        : Fonts.hint,
                  ),
                  const SizedBox(height: Sizes.otpGroupGap),
                  CtaButton(
                    label: 'Verify and continue',
                    ready: _ready,
                    busy: _busy,
                    onTap: _verify,
                  ),
                  const SizedBox(height: Sizes.linkGap),
                  Center(
                    child: ResendRow(key: _resend, onResend: _again),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: _mail
                        ? AsideRow(
                            prefix: "Can't find the code: ",
                            action: 'Change your address',
                            onTap: Navigator.of(context).pop,
                          )
                        : const CallRow(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
