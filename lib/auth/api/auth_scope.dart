import 'package:flutter/widgets.dart';

import 'auth_api.dart';

/// Hands the one [AuthApi] down the tree so no screen has to construct it,
/// and a test can put a fake in its place at the root.
class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.api, required super.child});

  final AuthApi api;

  static AuthApi of(BuildContext context) {
    final AuthScope? found = context
        .dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(found != null, 'No AuthScope above this widget');
    return found!.api;
  }

  @override
  bool updateShouldNotify(AuthScope old) => api != old.api;
}
