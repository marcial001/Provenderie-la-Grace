/// Date and time formatting helpers.
///
/// The wireframe renders dates with `toLocaleDateString('fr-FR', …)`. The app
/// keeps English copy, so these helpers produce the same *shape* of output —
/// short weekday, day, short month, year — in English, without adding `intl`.
const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthShort = <String>[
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

/// Formats the header date, e.g. `"Sat, 3 Oct 2026"`.
String formatHeaderDate(DateTime date) {
  final String weekday = _weekdayShort[date.weekday - 1];
  final String month = _monthShort[date.month - 1];
  return '$weekday, ${date.day} $month ${date.year}';
}

/// Formats a log timestamp, e.g. `"14:28:10"`.
String formatClockTime(DateTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  final String second = time.second.toString().padLeft(2, '0');
  return '$hour:$minute:$second';
}

/// Formats a log timestamp without seconds, e.g. `"14:28"`.
String formatShortClockTime(DateTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
