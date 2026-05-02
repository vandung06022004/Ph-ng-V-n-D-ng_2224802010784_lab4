// lib/utils/date_formatter.dart

import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDay(DateTime dateTime) {
    return DateFormat('EEEE, d MMMM', 'vi').format(dateTime);
  }

  static String formatDayShort(DateTime dateTime) {
    return DateFormat('EEE', 'vi').format(dateTime);
  }

  static String formatTime(DateTime dateTime, {bool is24h = true}) {
    if (is24h) {
      return DateFormat('HH:mm').format(dateTime);
    }
    return DateFormat('h:mm a').format(dateTime);
  }

  static String formatSunTime(int unixTimestamp) {
    final dt = DateTime.fromMillisecondsSinceEpoch(unixTimestamp * 1000);
    return DateFormat('HH:mm').format(dt);
  }

  static String formatDate(DateTime dateTime) {
    return DateFormat('dd/MM').format(dateTime);
  }

  static bool isNight(int? sunrise, int? sunset) {
    if (sunrise == null || sunset == null) return false;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return now < sunrise || now > sunset;
  }
}
