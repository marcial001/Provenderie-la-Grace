/// Lightweight date helpers.
///
/// Kept dependency-free (no `intl`) so the app builds and runs offline without
/// extra packages.

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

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

/// e.g. `Wednesday, 1 October 2026`.
String formatLongDate(DateTime date) {
  final String weekday = _weekdays[date.weekday - 1];
  final String month = _months[date.month - 1];
  return '$weekday, ${date.day} $month ${date.year}';
}

/// e.g. `11:42`.
String formatHourMinute(DateTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
