import 'package:intl/intl.dart';

const _symbols = {
  'USD': r'$',
  'EUR': '€',
  'GBP': '£',
  'TND': 'DT ',
};

String formatMoney(double amount, String currency) {
  final symbol = _symbols[currency] ?? '$currency ';
  return '$symbol${NumberFormat('#,##0.##').format(amount)}';
}