import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/screens.dart/installment_periods.dart';
import 'package:su_hesapey25/screens.dart/payment_decimal_input.dart';

class PeriodEditor extends StatefulWidget {
  final List<Map<String, dynamic>> periods;
  final double target;
  const PeriodEditor({super.key, required this.periods, required this.target});
  @override
  State<PeriodEditor> createState() => _PeriodEditorState();
}

class _PeriodEditorState extends State<PeriodEditor> {
  late final List<Map<String, dynamic>> rows =
      widget.periods.map((p) => Map<String, dynamic>.from(p)).toList();
  int get total => rows.fold(0, (sum, p) =>
      sum + (p['months'] as int? ?? 0) * installmentHalalas(p['amount'] as num? ?? 0));

  @override
  Widget build(BuildContext context) {
    final remaining = installmentHalalas(widget.target) - total;
    return AlertDialog(
      title: const Text('تعديل الفترات'),
      content: SizedBox(width: 480, child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (int i = 0; i < rows.length; i++)
            Row(key: ObjectKey(rows[i]), children: [
              Expanded(child: TextFormField(
                initialValue: rows[i]['months']?.toString(),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'عدد الشهور'),
                onChanged: (v) => setState(() => rows[i]['months'] = int.tryParse(v) ?? 0),
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                initialValue: rows[i]['amount']?.toString(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [PaymentDecimalInputFormatter()],
                decoration: const InputDecoration(labelText: 'قيمة القسط'),
                onChanged: (v) => setState(() => rows[i]['amount'] = double.tryParse(v.replaceAll(',', '').replaceAll('٬', '')) ?? 0),
              )),
              IconButton(onPressed: rows.length <= 1 ? null : () => setState(() => rows.removeAt(i)), icon: const Icon(Icons.delete)),
            ]),
          TextButton.icon(onPressed: () => setState(() => rows.add({'months': 0, 'amount': 0})),
            icon: const Icon(Icons.add), label: const Text('إضافة فترة')),
          Text('المتبقي ${formatPaymentAmount(remaining / 100)}'),
        ]),
      )),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        TextButton(
          onPressed: remaining == 0 && rows.every((p) => (p['months'] as int? ?? 0) > 0 && (p['amount'] as num? ?? 0) > 0)
              && rows.fold<int>(0, (sum, p) => sum + (p['months'] as int? ?? 0)) <= 499
              ? () => Navigator.pop(context, rows) : null,
          child: const Text('اعتماد الفترات'),
        ),
      ],
    );
  }
}
