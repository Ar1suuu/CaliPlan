const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayShortNames = [
  'MON',
  'TUE',
  'WED',
  'THU',
  'FRI',
  'SAT',
  'SUN',
];

String weekdayLabel(int? weekday) {
  if (weekday == null || weekday < 1 || weekday > 7) {
    return 'Any day';
  }
  return weekdayNames[weekday - 1];
}

String weekdayShortLabel(int weekday) {
  if (weekday < 1 || weekday > 7) {
    return '—';
  }
  return weekdayShortNames[weekday - 1];
}
