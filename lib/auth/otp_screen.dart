import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../setup/widgets/progress_header.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'config.dart';
import 'identity.dart';
import 'widgets/aside_row.dart';
import 'widgets/call_row.dart';
import 'widgets/cta_button.dart';
import 'widgets/otp_boxes.dart';
import 'widgets/resend_row.dart';

enum OtpChannel { sms, email }

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.channel,
    required this.dest,
    required this.onVerified,
    this.dial = Auth.dialCode,
    this.step,
  });

  final OtpChannel channel;
  final String dest;
  final String dial;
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
  bool _error = false;
  String _bad = '';

  bool get _mail => widget.channel == OtpChannel.email;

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
    if (_error && _code.text != _bad) _error = false;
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
  bool get _ready => _full && !_error;

  String get _pretty {
    if (_mail) return widget.dest;
    final String p = widget.dest;
    if (p.length != Auth.phoneLen) return '${widget.dial} $p';
    return '${widget.dial} ${p.substring(0, 5)} ${p.substring(5)}';
  }

  String get _arrival => _mail
      ? '. Check spam if it is not there in a minute.'
      : '. It arrives within a minute.';

  String get _status {
    if (_error) return "The code doesn't match. Try again";
    if (_full) return 'All six in. Ready to verify.';
    if (_left == Auth.codeLen) return 'Waiting for all six digits';
    if (_left == 1) return 'Waiting for the last digit';
    return 'Waiting for the last $_left digits';
  }

  Identity get _identity => _mail
      ? Identity(
          route: AuthRoute.email,
          email: widget.dest,
          name: Identity.nameFromEmail(widget.dest),
        )
      : Identity(route: AuthRoute.phone, phone: widget.dest, dial: widget.dial);

  void _verify() {
    if (!_ready) return;
    if (_code.text != Auth.devCode) {
      HapticFeedback.heavyImpact();
      setState(() {
        _bad = _code.text;
        _error = true;
      });
      return;
    }
    HapticFeedback.selectionClick();
    _node.unfocus();
    TextInput.finishAutofillContext();
    widget.onVerified(_identity);
  }

  void _again() {
    HapticFeedback.selectionClick();
    setState(() {
      _error = false;
      _bad = '';
    });
    _code.clear();
    _node.requestFocus();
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
                    error: _error,
                    onFilled: (_) => HapticFeedback.selectionClick(),
                  ),
                  const SizedBox(height: Sizes.labelGap + 4),
                  Text(
                    _status,
                    style: _error
                        ? Fonts.hint.copyWith(color: Palette.danger)
                        : Fonts.hint,
                  ),
                  const SizedBox(height: Sizes.otpGroupGap),
                  CtaButton(
                    label: 'Verify and continue',
                    ready: _ready,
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
