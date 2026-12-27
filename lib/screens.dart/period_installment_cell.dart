import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

TableCell buildPeriodInstallmentCell(Map<String, dynamic> data) {
  final months = data['duration_months'] as num? ?? 0;
  final net = data['net_promissory_note'] as num? ?? 0;
  final amount = months > 0 ? net / months : 0;
  final formatted = NumberFormat('#,##0.##', 'en_US').format(amount);
  return TableCell(
    verticalAlignment: TableCellVerticalAlignment.middle,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(formatted,
          maxLines: 1, style: const TextStyle(fontSize: 14, color: Colors.black))),
        const SizedBox(height: 3),
        const Text('أقساط مختلفة', maxLines: 1, softWrap: false,
          style: TextStyle(fontFamily: 'Amiri', fontSize: 13, color: Color(0xFF1E3A8A))),
      ]),
    ),
  );
}
