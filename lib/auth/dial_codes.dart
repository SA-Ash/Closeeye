import 'package:flutter/foundation.dart';

@immutable
class DialCode {
  const DialCode(this.name, this.iso, this.dial);

  final String name;
  final String iso;
  final String dial;

  bool matches(String q) =>
      name.toLowerCase().contains(q) ||
      iso.toLowerCase().contains(q) ||
      dial.replaceFirst('+', '').startsWith(q.replaceFirst('+', ''));
}

abstract final class DialCodes {
  static const List<DialCode> all = <DialCode>[
    DialCode('India', 'IN', '+91'),
    DialCode('United States', 'US', '+1'),
    DialCode('Canada', 'CA', '+1'),
    DialCode('United Kingdom', 'GB', '+44'),
    DialCode('United Arab Emirates', 'AE', '+971'),
    DialCode('Saudi Arabia', 'SA', '+966'),
    DialCode('Australia', 'AU', '+61'),
    DialCode('Singapore', 'SG', '+65'),
    DialCode('Malaysia', 'MY', '+60'),
    DialCode('Germany', 'DE', '+49'),
    DialCode('France', 'FR', '+33'),
    DialCode('Netherlands', 'NL', '+31'),
    DialCode('Ireland', 'IE', '+353'),
    DialCode('Italy', 'IT', '+39'),
    DialCode('Spain', 'ES', '+34'),
    DialCode('Switzerland', 'CH', '+41'),
    DialCode('Sweden', 'SE', '+46'),
    DialCode('Norway', 'NO', '+47'),
    DialCode('Denmark', 'DK', '+45'),
    DialCode('New Zealand', 'NZ', '+64'),
    DialCode('Japan', 'JP', '+81'),
    DialCode('South Korea', 'KR', '+82'),
    DialCode('China', 'CN', '+86'),
    DialCode('Hong Kong', 'HK', '+852'),
    DialCode('Thailand', 'TH', '+66'),
    DialCode('Indonesia', 'ID', '+62'),
    DialCode('Philippines', 'PH', '+63'),
    DialCode('Vietnam', 'VN', '+84'),
    DialCode('Bangladesh', 'BD', '+880'),
    DialCode('Sri Lanka', 'LK', '+94'),
    DialCode('Nepal', 'NP', '+977'),
    DialCode('Pakistan', 'PK', '+92'),
    DialCode('Qatar', 'QA', '+974'),
    DialCode('Kuwait', 'KW', '+965'),
    DialCode('Oman', 'OM', '+968'),
    DialCode('Bahrain', 'BH', '+973'),
    DialCode('South Africa', 'ZA', '+27'),
    DialCode('Kenya', 'KE', '+254'),
    DialCode('Nigeria', 'NG', '+234'),
    DialCode('Brazil', 'BR', '+55'),
    DialCode('Mexico', 'MX', '+52'),
    DialCode('Argentina', 'AR', '+54'),
    DialCode('Portugal', 'PT', '+351'),
    DialCode('Poland', 'PL', '+48'),
    DialCode('Turkey', 'TR', '+90'),
    DialCode('Israel', 'IL', '+972'),
    DialCode('Russia', 'RU', '+7'),
  ];

  static const DialCode initial = DialCode('India', 'IN', '+91');

  static DialCode byDial(String dial) =>
      all.firstWhere((DialCode c) => c.dial == dial, orElse: () => initial);
}
