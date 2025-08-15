import 'package:intl/intl.dart';

final _fmtCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
final _fmtDate = DateFormat('dd MMM, hh:mm a');

String formatPrice(double v) => _fmtCurrency.format(v);
String formatDate(DateTime d) => _fmtDate.format(d);
