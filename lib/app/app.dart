import 'package:flutter/material.dart';

import '../auth/sign_in_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../setup/profile.dart';
import '../space/shell.dart';
import '../theme/theme.dart';
import 'fade_route.dart';

class CloseEyeApp extends StatelessWidget {
  const CloseEyeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Close Eye',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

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
  void _toSignIn(BuildContext context) {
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
    return OnboardingScreen(
      onDone: () => Navigator.of(context).push(
        FadeRoute<void>(
          child: Builder(
            builder: (BuildContext inner) =>
                SignInScreen(onDone: (Profile p) => _toHome(inner, p)),
          ),
        ),
      ),
    );
  }
}
