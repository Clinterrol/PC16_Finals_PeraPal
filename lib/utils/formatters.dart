// Small helpers that turn numbers and dates into friendly text.

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _monthsFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// 1234.5 -> "₱1,234.50"
String peso(double value, {bool decimals = true}) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals ? 2 : 0);
  final parts = fixed.split('.');
  // Insert a comma every three digits.
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  final cents = parts.length > 1 ? '.${parts[1]}' : '';
  return '${negative ? '-' : ''}₱$whole$cents';
}

String monthName(DateTime d) => _monthsFull[d.month - 1];

String shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

// "Today", "Yesterday", or "Mon, Dec 1".
String dayLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';
}

// One-letter weekday used under the weekly bars: M T W T F S S.
String weekdayLetter(DateTime d) => 'MTWTFSS'[d.weekday - 1];
