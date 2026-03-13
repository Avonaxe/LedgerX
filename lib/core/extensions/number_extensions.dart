import 'package:intl/intl.dart';

extension NumberExtensions on num {
  String toCurrency({String symbol = '₹'}) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
      locale: 'en_IN',
    );
    return formatter.format(this);
  }

  String toCompactCurrency({String symbol = '₹'}) {
    if (abs() >= 10000000) {
      return '$symbol${(this / 10000000).toStringAsFixed(1)}Cr';
    } else if (abs() >= 100000) {
      return '$symbol${(this / 100000).toStringAsFixed(1)}L';
    } else if (abs() >= 1000) {
      return '$symbol${(this / 1000).toStringAsFixed(1)}K';
    }
    return toCurrency(symbol: symbol);
  }

  String toPercentage({int decimals = 1}) {
    return '${toStringAsFixed(decimals)}%';
  }
}
