/// Money and billing cycles, shared by a person's care plan and by the
/// membership that covers the whole space.
library;

enum Term { monthly, yearly }

/// Indian grouping — ₹1,200 and ₹1,20,000.
String rupees(int amount) {
  final String s = amount.toString();
  if (s.length <= 3) return '₹$s';
  final List<String> parts = <String>[s.substring(s.length - 3)];
  String head = s.substring(0, s.length - 3);
  while (head.length > 2) {
    parts.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) parts.insert(0, head);
  return '₹${parts.join(',')}';
}

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// `4 October` — how every date in the billing flow is written.
String careDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// Where the next charge lands, from today.
DateTime nextCharge(Term term) {
  final DateTime n = DateTime.now();
  return term == Term.yearly
      ? DateTime(n.year + 1, n.month, n.day)
      : DateTime(n.year, n.month + 1, n.day);
}
