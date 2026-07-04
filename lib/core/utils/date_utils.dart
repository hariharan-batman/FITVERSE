import 'package:intl/intl.dart';

class FitDateUtils {
  FitDateUtils._();

  static String formatDate(DateTime date) => DateFormat('EEE, dd MMM yyyy').format(date);

  static String formatShort(DateTime date) => DateFormat('dd MMM').format(date);

  static String formatWeekRange(DateTime date) {
    final start = date.subtract(Duration(days: date.weekday - 1));
    final end = start.add(const Duration(days: 6));
    return '${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM').format(end)}';
  }

  static String partOfDay(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String dateKey(DateTime date) => DateFormat('yyyyMMdd').format(date);
}
