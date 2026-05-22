import 'package:intl/intl.dart';

class DateFormatter {
  static final _day = DateFormat('EEE, MMM d');
  static final _time = DateFormat('HH:mm');
  static final _month = DateFormat('MMMM yyyy');

  static String day(DateTime date) => _day.format(date);
  static String time(DateTime date) => _time.format(date);
  static String month(DateTime date) => _month.format(date);

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
