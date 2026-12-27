import 'dart:async';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Accepts halalas without rewriting the field on each keystroke.
class PaymentDecimalInputFormatter extends TextInputFormatter {
  const PaymentDecimalInputFormatter();

  static final _valid = RegExp(r'^\d*(?:\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final normalized = String.fromCharCodes(newValue.text.runes.map((code) {
      if (code >= 0x660 && code <= 0x669) return code - 0x660 + 48;
      if (code >= 0x6f0 && code <= 0x6f9) return code - 0x6f0 + 48;
      if (code == 0x66b) return 46;
      return code;
    }));
    final numeric = normalized.replaceAll(',', '').replaceAll('٬', '');
    if (!_valid.hasMatch(numeric)) return oldValue;
    return newValue.copyWith(text: normalized);
  }
}

/// Groups the integer part while keeping the caret beside the same digit.
class PaymentThousandsInputFormatter extends TextInputFormatter {
  const PaymentThousandsInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final checked = const PaymentDecimalInputFormatter().formatEditUpdate(oldValue, newValue);
    if (checked == oldValue && newValue != oldValue) return oldValue;
    final raw = checked.text.replaceAll(',', '').replaceAll('٬', '');
    final dot = raw.indexOf('.');
    final integer = dot < 0 ? raw : raw.substring(0, dot);
    final buffer = StringBuffer();
    for (int i = 0; i < integer.length; i++) {
      if (i > 0 && (integer.length - i) % 3 == 0) buffer.write(',');
      buffer.write(integer[i]);
    }
    if (dot >= 0) buffer.write(raw.substring(dot));
    final formatted = buffer.toString();
    int mapOffset(int offset) {
      if (offset < 0) return formatted.length;
      final before = checked.text.substring(0, offset.clamp(0, checked.text.length))
          .replaceAll(',', '').replaceAll('٬', '').length;
      int seen = 0;
      int pos = 0;
      while (pos < formatted.length && seen < before) {
        if (formatted[pos] != ',') seen++;
        pos++;
      }
      return pos;
    }
    return checked.copyWith(
      text: formatted,
      selection: TextSelection(
        baseOffset: mapOffset(checked.selection.baseOffset),
        extentOffset: mapOffset(checked.selection.extentOffset),
        affinity: checked.selection.affinity,
        isDirectional: checked.selection.isDirectional,
      ),
      composing: TextRange.empty,
    );
  }
}

final _paymentNumberFormat = NumberFormat('#,##0.##', 'en_US');

String formatPaymentAmount(num amount) => _paymentNumberFormat.format(amount);

/// Coalesces table updates while the text field handles keystrokes immediately.
class PaymentEditScheduler {
  Timer? _timer;
  final Map<Object, void Function()> _pending = {};

  void schedule(Object field, void Function() update) {
    _pending[field] = update;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 150), flush);
  }

  void flush() {
    _timer?.cancel();
    _timer = null;
    final updates = _pending.values.toList();
    _pending.clear();
    for (final update in updates) {
      update();
    }
  }

  void dispose() {
    _timer?.cancel();
    _pending.clear();
  }
}
