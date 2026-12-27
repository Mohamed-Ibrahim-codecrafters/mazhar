import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/screens.dart/installment_periods.dart';
import 'package:su_hesapey25/screens.dart/payment_decimal_input.dart';

class RescheduleInstallmentsDialog extends StatefulWidget {
  const RescheduleInstallmentsDialog({super.key, required this.installments});
  final List<Map<String, dynamic>> installments;

  @override
  State<RescheduleInstallmentsDialog> createState() => _RescheduleState();
}

class _RescheduleState extends State<RescheduleInstallmentsDialog> {
  int? start;
  int? end;
  final rows = <Map<String, dynamic>>[
    {'months': 1, 'amount': 0.0},
  ];

  bool available(int i) {
    final row = widget.installments[i];
    return row['payment_amount'] == null &&
        row['payment_status'] != 'مسدد' &&
        (row['payment_date']?.toString().isEmpty ?? true) &&
        (row['payment_note']?.toString().isEmpty ?? true);
  }

  bool validRange(int a, int b) =>
      a <= b && List.generate(b - a + 1, (i) => a + i).every(available);

  int get target =>
      start == null || end == null
          ? 0
          : widget.installments
              .sublist(start!, end! + 1)
              .fold<int>(
                0,
                (sum, row) =>
                    sum +
                    installmentHalalas(row['installment_amount'] as num? ?? 0),
              );
  int get count =>
      rows.fold<int>(0, (sum, row) => sum + (row['months'] as int));
  int get total => rows.fold<int>(
    0,
    (sum, row) =>
        sum + (row['months'] as int) * installmentHalalas(row['amount'] as num),
  );
  bool get valid =>
      start != null &&
      end != null &&
      target == total &&
      rows.every((r) => (r['months'] as int) > 0 && (r['amount'] as num) > 0) &&
      count <= 499 &&
      (end == widget.installments.length - 1 || count == end! - start! + 1) &&
      widget.installments.length - (end! - start! + 1) + count <= 499;

  @override
  Widget build(BuildContext context) {
    final indices = List.generate(widget.installments.length, (i) => i);
    final starts = indices.where(available).toList();
    final ends =
        start == null
            ? <int>[]
            : indices.where((i) => validRange(start!, i)).toList();
    String label(int i) =>
        '${widget.installments[i]['month_number']} · ${widget.installments[i]['month_name']}';
    return AlertDialog(
      title: const Text('إعادة تقسيم الفترات'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: start,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'من مسلسل'),
                items: [
                  for (final i in starts)
                    DropdownMenuItem(value: i, child: Text(label(i))),
                ],
                onChanged:
                    (v) => setState(() {
                      start = v;
                      end = v;
                    }),
              ),
              DropdownButtonFormField<int>(
                key: ValueKey(start),
                value: end,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'إلى مسلسل'),
                items: [
                  for (final i in ends)
                    DropdownMenuItem(value: i, child: Text(label(i))),
                ],
                onChanged:
                    start == null ? null : (v) => setState(() => end = v),
              ),
              if (start != null && end != null) ...[
                const SizedBox(height: 12),
                Text(
                  'الشهور المختارة ${end! - start! + 1}  ·  الإجمالي ${formatPaymentAmount(target / 100)} ر.س',
                ),
                if (end != widget.installments.length - 1)
                  const Text(
                    'لإبقاء مواعيد الأقساط التالية، حافظ على عدد الشهور المختارة.',
                  ),
                for (int i = 0; i < rows.length; i++)
                  Row(
                    key: ObjectKey(rows[i]),
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: rows[i]['months'].toString(),
                          decoration: const InputDecoration(
                            labelText: 'عدد الشهور',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged:
                              (v) => setState(
                                () => rows[i]['months'] = int.tryParse(v) ?? 0,
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          initialValue: rows[i]['amount'].toString(),
                          decoration: const InputDecoration(
                            labelText: 'قيمة القسط',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: const [
                            PaymentDecimalInputFormatter(),
                          ],
                          onChanged:
                              (v) => setState(
                                () =>
                                    rows[i]['amount'] =
                                        double.tryParse(
                                          v
                                              .replaceAll(',', '')
                                              .replaceAll('٬', ''),
                                        ) ??
                                        0.0,
                              ),
                        ),
                      ),
                      IconButton(
                        onPressed:
                            rows.length == 1
                                ? null
                                : () => setState(() => rows.removeAt(i)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                TextButton.icon(
                  onPressed:
                      () => setState(
                        () => rows.add({'months': 1, 'amount': 0.0}),
                      ),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة فترة'),
                ),
                Text('إجمالي التقسيم ${formatPaymentAmount(total / 100)} ر.س'),
                Text(
                  'المتبقي للتقسيم ${formatPaymentAmount((target - total) / 100)} ر.س',
                ),
              ],
              if (starts.isEmpty)
                const Text('لا توجد أقساط متاحة لإعادة التقسيم.'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed:
              valid
                  ? () => Navigator.pop(context, {
                    'start': start,
                    'end': end,
                    'rows':
                        rows.map((r) => Map<String, dynamic>.from(r)).toList(),
                  })
                  : null,
          child: const Text('حفظ التقسيم'),
        ),
      ],
    );
  }
}
