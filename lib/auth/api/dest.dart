import 'package:flutter/foundation.dart';

enum Channel { sms, email }

/// Where a code is going. Carries the dial code separately so the number is
/// still the ten digits the field holds, and the server is the only place
/// that decides what `+91` and `9876543210` join into.
@immutable
class Dest {
  const Dest.sms({required this.dial, required this.value})
    : channel = Channel.sms;

  const Dest.mail(this.value) : channel = Channel.email, dial = '';

  final Channel channel;
  final String dial;
  final String value;

  bool get mail => channel == Channel.email;

  Map<String, dynamic> get json => mail
      ? <String, dynamic>{'channel': 'email', 'email': value}
      : <String, dynamic>{'channel': 'sms', 'dial': dial, 'phone': value};
}
