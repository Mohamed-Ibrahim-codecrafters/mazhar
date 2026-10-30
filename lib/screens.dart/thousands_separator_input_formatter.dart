import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Keeps entered prices readable with comma separated thousands.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _numberFormat = NumberFormat('#,##0.##', 'en_US');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll(',', '').replaceAll('٬', '').trim();
    if (raw.isEmpty) return newValue.copyWith(text: '');

    final parts = raw.split('.');
    if (parts.length > 2 || !RegExp(r'^\d*\.?\d*$').hasMatch(raw)) {
      return oldValue;
    }

    final integerPart = parts.first;
    final parsedInteger = int.tryParse(integerPart.isEmpty ? '0' : integerPart);
    if (parsedInteger == null) return oldValue;

    final formattedInteger = _numberFormat.format(parsedInteger);
    final formatted = parts.length == 2 ? '$formattedInteger.${parts[1]}' : formattedInteger;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

double parseFormattedNumber(String? value) {
  final normalized = (value ?? '').replaceAll(',', '').replaceAll('٬', '').trim();
  return double.tryParse(normalized) ?? 0;
}
