import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(int amount) {
    return _formatter.format(amount);
  }

  static String formatWithoutSymbol(int amount) {
    final format = NumberFormat.decimalPattern('id_ID');
    return format.format(amount);
  }
}
