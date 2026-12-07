import 'package:intl/intl.dart';

const currencySymbol = r'$';
final _money = NumberFormat('#,##0.00');
final _date = DateFormat('dd MMM yyyy');
final _dateTime = DateFormat('dd MMM yyyy, hh:mm a');

String money(num value) => '$currencySymbol${_money.format(value)}';
String formatDate(DateTime value) => _date.format(value);
String formatDateTime(DateTime value) => _dateTime.format(value);
