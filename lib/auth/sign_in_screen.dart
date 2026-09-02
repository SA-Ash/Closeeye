import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/fade_route.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import '../setup/details_screen.dart';
import '../setup/profile.dart';
import 'config.dart';
import 'dial_codes.dart';
import 'identity.dart';
import 'otp_screen.dart';
import 'widgets/brand_marks.dart';
import 'widgets/cta_button.dart';
import 'widgets/phone_field.dart';
import 'widgets/provider_button.dart';
import 'widgets/rule.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.onDone});

  final ValueChanged<Profile> onDone;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _phone = TextEditingController();
  DialCode _code = DialCodes.initial;

  @override
  void initState() {
    super.initState();
    _phone.addListener(_sync);
  }

  @override
  void dispose() {
    _phone
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() => setState(() {});

  bool get _ready => _phone.text.length == Auth.phoneLen;

  void _toDetails(Identity id) {
    Navigator.of(context).push(
      FadeRoute<void>(
        child: DetailsScreen(
          profile: Profile(identity: id),
          onDone: widget.onDone,
        ),
      ),
    );
  }

  void _send() {
    if (!_ready) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      FadeRoute<void>(
        child: OtpScreen(
          channel: OtpChannel.sms,
          dest: _phone.text,
          dial: _code.dial,
          onVerified: _toDetails,
        ),
      ),
    );
  }

  void _oauth(AuthRoute route) {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    _toDetails(Identity(route: route, name: Auth.stubName));
  }

  @override
  Widget build(BuildContext context) {
    final bool apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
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
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: AutofillGroup(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    Sizes.gutter,
                    Sizes.plateGap,
                    Sizes.gutter,
                    pad,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: c.maxHeight - Sizes.plateGap - pad,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const Center(child: LogoMark()),
                          const SizedBox(height: Sizes.brandGap),
                          const Text(
                            'Close Eye',
                            style: Fonts.brand,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: Sizes.tagGap),
                          const Text(
                            'Stay close to the people you love.',
                            style: Fonts.tag,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: Sizes.headlineGap),
                          if (apple) ...<Widget>[
                            ProviderButton(
                              label: 'Continue with Apple',
                              mark: const AppleMark(),
                              filled: true,
                              onTap: () => _oauth(AuthRoute.apple),
                            ),
                            const SizedBox(height: Sizes.stackGap),
                          ],
                          ProviderButton(
                            label: 'Continue with Google',
                            mark: const GoogleMark(),
                            onTap: () => _oauth(AuthRoute.google),
                          ),

                          const SizedBox(height: Sizes.ruleGap),
                          const Rule(),
                          const SizedBox(height: Sizes.ruleGap),
                          PhoneField(
                            ctrl: _phone,
                            onSubmit: _send,
                            code: _code,
                            onCode: (DialCode c) => setState(() => _code = c),
                          ),
                          const SizedBox(height: Sizes.stackGap + 6),
                          CtaButton(
                            label: 'Send me a code',
                            ready: _ready,
                            onTap: _send,
                          ),
                          const SizedBox(height: Sizes.ruleGap),
                          const Spacer(),
                          const Text(
                            'By continuing you agree to our Terms and Privacy Notice.',
                            style: Fonts.footer,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Private by principle · Yours by right.',
                            style: Fonts.footer,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
