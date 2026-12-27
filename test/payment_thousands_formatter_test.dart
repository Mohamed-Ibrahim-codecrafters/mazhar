import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:su_hesapey25/screens.dart/payment_decimal_input.dart';

TextEditingValue value(String text) =>
    TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));

void main() {
  const formatter = PaymentThousandsInputFormatter();
  test('groups thousands and preserves halalas', () {
    final result = formatter.formatEditUpdate(value('100'), value('1000'));
    expect(result.text, '1,000');
    expect(result.selection.baseOffset, 5);
    expect(formatter.formatEditUpdate(result, value('1,000.25')).text, '1,000.25');
  });
  test('normalizes Arabic digits and rejects extra decimals', () {
    expect(formatter.formatEditUpdate(value(''), value('١٠٠٠')).text, '1,000');
    expect(formatter.formatEditUpdate(value('1.25'), value('1.256')).text, '1.25');
  });
  test('keeps the caret near the edited digit', () {
    final result = formatter.formatEditUpdate(value('1,000'), const TextEditingValue(
      text: '1,2000', selection: TextSelection.collapsed(offset: 3)));
    expect(result.text, '12,000');
    expect(result.selection.baseOffset, 2);
  });
}
