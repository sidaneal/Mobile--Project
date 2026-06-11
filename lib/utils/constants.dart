import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

final money =
NumberFormat.currency(
  symbol: 'RM ',
  decimalDigits: 2,
);

final dateFormat =
DateFormat('dd MMM yyyy');

final timeFormat =
DateFormat('hh:mm a');