import 'package:flutter/foundation.dart';

enum AuthRoute { phone, email, google, apple }

@immutable
class Identity {
  const Identity({
    required this.route,
    this.name,
    this.phone,
    this.email,
    this.dial,
  });

  /// Rebuilt from an account that was already signed in, where the route
  /// they originally used is not recorded and does not matter.
  ///
  /// A number on the account is treated as proved, because the server only
  /// ever writes one there from a route that verified it — either an SMS
  /// code, or the code sent during setup. So the phone field stays locked on
  /// the way back in, exactly as it would have been on the way through.
  factory Identity.resumed({
    required String? name,
    required String? email,
    required String? dial,
    required String? phone,
  }) => Identity(
    route: phone != null
        ? AuthRoute.phone
        : (email != null ? AuthRoute.email : AuthRoute.google),
    name: name,
    email: email,
    dial: dial,
    phone: phone,
  );

  final AuthRoute route;
  final String? name;
  final String? phone;
  final String? email;
  final String? dial;

  bool get lockedPhone => route == AuthRoute.phone;

  String get nameHint => switch (route) {
    AuthRoute.google =>
      'From your Google account. Edit if you prefer another name.',
    AuthRoute.apple =>
      'From your Apple account. Edit if you prefer another name.',
    AuthRoute.email =>
      'From your email address. Edit if you prefer another name.',
    AuthRoute.phone => 'Use the name your family calls you.',
  };

  String get phoneHint => lockedPhone
      ? 'Verified during sign-in. Cannot be changed here.'
      : 'Used only so your family can reach you.';

  static String nameFromEmail(String email) {
    final String local = email.split('@').first;
    final List<String> parts = local
        .split(RegExp(r'[._\-+]+'))
        .where((String p) => p.isNotEmpty && !RegExp(r'^\d+$').hasMatch(p))
        .toList();
    if (parts.isEmpty) return '';
    return parts
        .map((String p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join(' ');
  }
}
