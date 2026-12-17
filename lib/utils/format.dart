/// $1,099.99
String money(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '\$$whole.${parts[1]}';
}

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Fri, Dec 19"
String shortDate(DateTime date) =>
    '${_days[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

/// Delivery estimate a few days from today.
String deliveryDate(int daysFromNow) =>
    shortDate(DateTime.now().add(Duration(days: daysFromNow)));

/// "Good morning" / "Good afternoon" / "Good evening"
String greeting([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return 'Good morning';
  if (hour < 18) return 'Good afternoon';
  return 'Good evening';
}
