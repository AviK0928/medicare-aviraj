import 'package:intl/intl.dart';

final _apiDate = DateFormat('yyyy-MM-dd');
final _day = DateFormat('EEE, d MMM');
final _time = DateFormat('h:mm a');
final _hhmm = DateFormat('HH:mm');
final _money = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String apiDate(DateTime d) => _apiDate.format(d);

String dayLabel(DateTime d) => _day.format(d);

String timeLabel(String hhmm) => _time.format(_hhmm.parse(hhmm));

String money(num value) => _money.format(value);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String slotLabel(DateTime t) {
  final days = dateOnly(t).difference(dateOnly(DateTime.now())).inDays;
  final time = _time.format(t);
  if (days == 0) return 'Today, $time';
  if (days == 1) return 'Tomorrow, $time';
  return '${_day.format(t)}, $time';
}

final _full = DateFormat('d MMM yyyy');
String fullDate(DateTime d) => _full.format(d);
