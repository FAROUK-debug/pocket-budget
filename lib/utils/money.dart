import 'package:intl/intl.dart';

final _format = NumberFormat('#,##0.000', 'en');

/// 12500 -> "12.500 DT"
String formatMoney(int millimes) => '${_format.format(millimes / 1000)} DT';

/// "12.5" or "12,5" -> 12500. Returns null if it is not a positive amount.
int? parseMoney(String text) {
  final clean = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,6}(\.\d{1,3})?$').hasMatch(clean)) return null;
  final millimes = (double.parse(clean) * 1000).round();
  return millimes > 0 ? millimes : null;
}

/// Error message for an amount field, or null when the amount is valid.
String? validateMoney(String? text) => parseMoney(text ?? '') == null
    ? 'Enter a positive amount, like 12.500'
    : null;

/// The part of the total, as a percentage: "25 %".
String formatShare(int amount, int total) {
  final percent = amount / total * 100;
  return percent < 1 ? '< 1 %' : '${percent.round()} %';
}
