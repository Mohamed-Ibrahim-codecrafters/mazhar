/// Amounts are rounded to halalas at schedule boundaries.
int installmentHalalas(num amount) => (amount * 100).round();

List<Map<String, dynamic>> buildPeriodPayments({
  required List<Map<String, dynamic>> periods,
  required DateTime firstMonth,
  required double advance,
  required double netBill,
  required double totalProfit,
}) {
  final ratio = netBill == 0 ? 0.0 : totalProfit / netBill;
  var cumulative = installmentHalalas(advance);
  var previousProfit = (cumulative * ratio).round();
  final payments = <Map<String, dynamic>>[];
  for (final period in periods) {
    final months = period['months'] as int;
    final amount = period['amount'] as num;
    for (var i = 0; i < months; i++) {
      final index = payments.length;
      final date = DateTime(firstMonth.year, firstMonth.month + index, 1);
      cumulative += installmentHalalas(amount);
      final cumulativeProfit = (cumulative * ratio).round();
      payments.add({
        'month_number': index + 1,
        'month_name': '${date.month.toString().padLeft(2, '0')}/${date.year}',
        'installment_amount': installmentHalalas(amount) / 100,
        'expected_profit': (cumulativeProfit - previousProfit) / 100,
        'payment_amount': null,
        'payment_status': 'غير مسدد',
        'amount_paid': advance,
        'remaining_amount': netBill - advance,
        'due_amount': 0.0,
        'payment_date': '',
        'payment_note': '',
      });
      previousProfit = cumulativeProfit;
    }
  }
  return payments;
}
