import 'package:flutter/foundation.dart';

@immutable
class Account {
  const Account({required this.id, this.name, this.email, this.phone});

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    id: j['id'] as String,
    name: j['name'] as String?,
    email: j['email'] as String?,
    phone: j['phone'] as String?,
  );

  final String id;
  final String? name;
  final String? email;
  final String? phone;
}

/// What the app holds after signing in. [access] is sent with every request;
/// [refresh] is only ever sent to `/auth/refresh`, and is replaced each time
/// it is used.
@immutable
class Session {
  const Session({
    required this.account,
    required this.access,
    required this.refresh,
    required this.expiry,
  });

  factory Session.fromJson(Map<String, dynamic> j) => Session(
    account: Account.fromJson(j['user'] as Map<String, dynamic>),
    access: j['access'] as String,
    refresh: j['refresh'] as String,
    expiry: DateTime.now().add(Duration(seconds: j['expiresIn'] as int)),
  );

  final Account account;
  final String access;
  final String refresh;
  final DateTime expiry;

  /// Treated as spent a minute early so a request cannot leave with a token
  /// that expires while it is still in flight.
  bool get stale => DateTime.now().isAfter(
    expiry.subtract(const Duration(minutes: 1)),
  );
}
