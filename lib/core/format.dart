import 'package:intl/intl.dart';

const _units = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];

/// „5,59 TB“. Gerechnet wird wie in DSM mit 1024.
String formatBytes(num bytes, String locale, {int digits = 2}) {
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < _units.length - 1) {
    value /= 1024;
    unit++;
  }
  final number = NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: unit == 0 ? 0 : digits);
  return '${number.format(value)} ${_units[unit]}';
}

/// „18,6 MB/s“
String formatRate(int bytesPerSecond, String locale) => '${formatBytes(bytesPerSecond, locale, digits: 1)}/s';

/// „94,7 %“
String formatPercent(double percent, String locale) =>
    '${NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 1).format(percent)} %';

String _two(int n) => '$n'.padLeft(2, '0');

/// „24.12.2026“
String formatDate(DateTime t) => '${_two(t.day)}.${_two(t.month)}.${t.year}';

/// „24.12.2026 18:53“
String formatTime(DateTime t) => '${formatDate(t)} ${_two(t.hour)}:${_two(t.minute)}';

/// „1,55“
String formatNumber(num value, String locale) =>
    NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2).format(value);
