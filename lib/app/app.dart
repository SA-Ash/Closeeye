import 'dart:async';

import 'package:flutter/material.dart';

import '../auth/api/auth_api.dart';
import '../auth/api/auth_scope.dart';
import '../auth/api/http_auth_api.dart';
import '../auth/api/session.dart';
import '../auth/dial_codes.dart';
import '../auth/identity.dart';
import '../auth/sign_in_screen.dart';
import '../auth/widgets/brand_marks.dart';
import '../auth/widgets/cta_button.dart';
import '../onboarding/onboarding_screen.dart';
import '../setup/details_screen.dart';
import '../setup/profile.dart';
import '../space/shell.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import '../theme/theme.dart';
import 'fade_route.dart';

class CloseEyeApp extends StatefulWidget {
  const CloseEyeApp({super.key, this.api});

  /// Left null in the app itself, which talks to the real server. Tests pass
  /// a [FakeAuthApi] so the whole flow can run without one.
  final AuthApi? api;

  @override
  State<CloseEyeApp> createState() => _CloseEyeAppState();
}

class _CloseEyeAppState extends State<CloseEyeApp> {
  late final AuthApi _api = widget.api ?? HttpAuthApi();

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      api: _api,
      child: MaterialApp(
        title: 'Close Eye',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _Root(),
      ),
    );
  }
}

enum _Phase { checking, out, resumed, unreachable }

/// Decides what the app opens on, once, from whether there is a session on
/// the device.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  _Phase _phase = _Phase.checking;
  Session? _found;
  String _why = '';
  bool _asked = false;

  /// The lookup needs [AuthScope], which is not reachable from `initState`.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    unawaited(_look());
  }

  Future<void> _look() async {
    setState(() => _phase = _Phase.checking);
    final AuthApi api = AuthScope.of(context);
    try {
      final Session? found = await api.restore();
      if (!mounted) return;
      setState(() {
        _found = found;
        _phase = found == null ? _Phase.out : _Phase.resumed;
      });
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _why = e.message;
        _phase = _Phase.unreachable;
      });
    }
  }

  /// Everything auth knows about a returning account. The rest of [Profile] —
  /// their space, their people, their letters — is not stored anywhere yet,
  /// so it comes back empty exactly as it does on a first run.
  Profile _profile(Session s) {
    final String? e164 = s.account.phone;
    final (DialCode code, String local) = e164 == null
        ? (DialCodes.initial, '')
        : DialCodes.split(e164);

    return Profile(
      identity: Identity.resumed(
        name: s.account.name,
        email: s.account.email,
        dial: e164 == null ? null : code.dial,
        phone: e164 == null ? null : local,
      ),
    );
  }

  void _toHome(BuildContext context, Profile p) {
    Navigator.of(context).pushAndRemoveUntil(
      FadeRoute<void>(
        child: Builder(
          builder: (BuildContext inner) =>
              SpaceShell(profile: p, onSignOut: () => _toSignIn(inner)),
        ),
      ),
      (_) => false,
    );
  }

  /// Signing out or closing the account drops back to the sign-in screen —
  /// not to onboarding, which they have already been through.
  ///
  /// The server is told to revoke the session, but the screen does not wait
  /// on it: the tokens are gone from the device either way, and an
  /// unreachable server must not leave someone stuck inside the app.
  void _toSignIn(BuildContext context) {
    unawaited(AuthScope.of(context).signOut());
    Navigator.of(context).pushAndRemoveUntil(
      FadeRoute<void>(
        child: Builder(
          builder: (BuildContext inner) =>
              SignInScreen(onDone: (Profile p) => _toHome(inner, p)),
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (_phase) {
      _Phase.checking => const _Splash(),
      _Phase.unreachable => _Unreachable(why: _why, onRetry: _look),
      _Phase.out => OnboardingScreen(
        onDone: () => Navigator.of(context).push(
          FadeRoute<void>(
            child: Builder(
              builder: (BuildContext inner) =>
                  SignInScreen(onDone: (Profile p) => _toHome(inner, p)),
            ),
          ),
        ),
      ),
      _Phase.resumed => _resume(),
    };
  }

  /// Someone who never got as far as giving a name is put back on the step
  /// they stopped at, rather than into a space that would greet them by a
  /// name nobody has.
  Widget _resume() {
    final Profile p = _profile(_found!);
    if (p.name.trim().isEmpty) {
      return Builder(
        builder: (BuildContext inner) => DetailsScreen(
          profile: p,
          onDone: (Profile done) => _toHome(inner, done),
        ),
      );
    }
    return Builder(
      builder: (BuildContext inner) =>
          SpaceShell(profile: p, onSignOut: () => _toSignIn(inner)),
    );
  }
}

/// Held for as long as the Keychain takes to answer, which is normally a
/// frame or two. Carries the mark rather than a spinner so a cold start
/// reads as the app opening, not as the app working.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Palette.canvas,
      body: Center(child: LogoMark()),
    );
  }
}

/// Shown only when there is a session on the device that could not be
/// confirmed. Offering sign-in here would be wrong: they are signed in, the
/// server just could not be asked.
class _Unreachable extends StatelessWidget {
  const _Unreachable({required this.why, required this.onRetry});

  final String why;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sizes.gutter),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: LogoMark()),
              const SizedBox(height: Sizes.brandGap),
              Text(why, style: Fonts.hint, textAlign: TextAlign.center),
              const SizedBox(height: Sizes.headlineGap),
              CtaButton(label: 'Try again', ready: true, onTap: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
