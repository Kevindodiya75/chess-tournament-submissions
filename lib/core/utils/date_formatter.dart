import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String format(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String databaseFormat(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static DateTime parse(String date) {
    return DateTime.parse(date);
  }
}