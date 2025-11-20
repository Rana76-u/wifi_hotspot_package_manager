import 'package:intl/intl.dart';

class DatetimeFormatter {
  String format(String dateTimeString) {
    DateTime dt = DateTime.parse(dateTimeString);

    // Example output: Thursday, 25 Sep, 2025 at 12:20 pm
    final formatter = DateFormat("EEEE, dd MMM, yyyy 'at' hh:mm a");

    return formatter.format(dt);
  }
}
