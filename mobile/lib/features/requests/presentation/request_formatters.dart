import 'package:intl/intl.dart';

/// Formats API timestamps in the device's local time.
String formatRequestDateTime(DateTime value) {
  return DateFormat.yMMMd().add_jm().format(value.toLocal());
}

String formatRequestDate(DateTime value) {
  return DateFormat.yMMMd().format(value.toLocal());
}
