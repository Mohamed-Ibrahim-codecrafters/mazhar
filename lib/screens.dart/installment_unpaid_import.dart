// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// class InstallmentUnpaidImport extends StatefulWidget {
//   const InstallmentUnpaidImport({super.key});

//   @override
//   State<InstallmentUnpaidImport> createState() =>
//       _InstallmentUnpaidImportState();
// }

// class _InstallmentUnpaidImportState extends State<InstallmentUnpaidImport> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final Map<String, String> _customerNames = {};
//   List<_UnpaidInstallmentRow> _allRows = [];
//   List<_UnpaidInstallmentRow> _searchRows = [];
//   static List<_UnpaidInstallmentRow>? _cachedRows;

//   bool _isLoading = true;
//   bool _isSearching = false;
//   bool _isLoadingSearchNames = false;
//   int? _selectedYear;
//   int? _selectedMonth;

//   static const _installmentCollections = {
//     'installments',
//     'ex_installments',
//     'm_installments',
//   };
//   static const _monthNames = [
//     'يناير',
//     'فبراير',
//     'مارس',
//     'أبريل',
//     'مايو',
//     'يونيو',
//     'يوليو',
//     'أغسطس',
//     'سبتمبر',
//     'أكتوبر',
//     'نوفمبر',
//     'ديسمبر',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     final cachedRows = _cachedRows;
//     if (cachedRows != null) {
//       _allRows = List<_UnpaidInstallmentRow>.of(cachedRows);
//       _isLoading = false;
//     }
//     _loadUnpaidInstallments();
//   }

//   Future<void> _loadUnpaidInstallments() async {
//     try {
//       // month_name محفوظ بأكثر من صيغة، لذلك نقرأ السجلات المستحقة ثم
//       // نوحد الشهر داخل التطبيق قبل التجميع.
//       final snapshot =
//           await _firestore
//               .collectionGroup('payments')
//               .where('installment_amount', isGreaterThan: 0)
//               .get();

//       final grouped = <String, _UnpaidInstallmentRow>{};
//       final now = DateTime.now();
//       final todayStart = DateTime(now.year, now.month, now.day);

//       for (final doc in snapshot.docs) {
//         final path = doc.reference.path.split('/');
//         if (path.length < 4 || !_installmentCollections.contains(path[0])) {
//           continue;
//         }

//         final data = doc.data();
//         final period = _parseMonthYear(data['month_name']);
//         if (period == null || period.dueDate.isAfter(todayStart)) continue;

//         final expected =
//             (data['installment_amount'] as num?)?.toDouble() ?? 0.0;
//         if (expected <= 0) continue;

//         final paidValue = data['payment_amount'];
//         final double paid;
//         if (paidValue is num) {
//           if (paidValue < 0) continue;
//           paid = paidValue.toDouble();
//         } else if (paidValue == null) {
//           paid = 0.0;
//         } else {
//           continue;
//         }

//         final customerKey = '${path[0]}/${path[1]}';
//         final periodKey = '${period.year}-${period.month}';
//         final key = '$customerKey/$periodKey';
//         final row = grouped.putIfAbsent(
//           key,
//           () => _UnpaidInstallmentRow(
//             customerKey: customerKey,
//             year: period.year,
//             month: period.month,
//             expected: 0,
//             paid: 0,
//           ),
//         );
//         row.expected += expected;
//         row.paid += paid;
//       }

//       final rows =
//           grouped.values.where((row) => row.paid < row.expected).toList()
//             ..sort((a, b) {
//               final periodCompare = (a.year * 12 + a.month).compareTo(
//                 b.year * 12 + b.month,
//               );
//               if (periodCompare != 0) return periodCompare;
//               return a.customerKey.compareTo(b.customerKey);
//             });

//       if (!mounted) return;
//       _cachedRows = List<_UnpaidInstallmentRow>.of(rows);
//       setState(() {
//         _allRows = rows;
//         _isLoading = false;
//       });
//     } catch (e) {
//       debugPrint('Failed to load unpaid installment payments: $e');
//       if (!mounted) return;
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//     }
//   }

//   Future<void> _loadCustomerNamesForRows(
//     List<_UnpaidInstallmentRow> rows,
//   ) async {
//     final keys = rows.map((row) => row.customerKey).toSet().toList();
//     final keysToFetch =
//         keys.where((key) => !_customerNames.containsKey(key)).toList();
//     if (keysToFetch.isNotEmpty) {
//       final customerDocs = await Future.wait(
//         keysToFetch.map((key) {
//           final parts = key.split('/');
//           return _firestore.collection(parts[0]).doc(parts[1]).get();
//         }),
//       );
//       for (var i = 0; i < keysToFetch.length; i++) {
//         final doc = customerDocs[i];
//         final name = (doc.data()?['customer_name'] as String?)?.trim();
//         _customerNames[keysToFetch[i]] =
//             doc.exists && name != null && name.isNotEmpty ? name : 'غير معروف';
//       }
//     }

//     for (final row in rows) {
//       row.customerName = _customerNames[row.customerKey] ?? 'غير معروف';
//     }
//     rows.sort((a, b) => a.customerName.compareTo(b.customerName));
//   }

//   _InstallmentPeriod? _parseMonthYear(dynamic value) {
//     if (value is Timestamp) {
//       final date = value.toDate();
//       return _InstallmentPeriod(date.year, date.month, date);
//     }
//     if (value is DateTime) {
//       return _InstallmentPeriod(value.year, value.month, value);
//     }
//     if (value is! String || value.trim().isEmpty) return null;

//     final parts = value.trim().replaceAll(RegExp(r'[./-]'), '/').split('/');
//     final numbers = parts.map((part) => int.tryParse(part.trim())).toList();
//     if (numbers.any((part) => part == null)) return null;

//     if (numbers.length == 2) {
//       final first = numbers[0]!;
//       final second = numbers[1]!;
//       if (first > 12 && first >= 1000 && second >= 1 && second <= 12) {
//         return _InstallmentPeriod(
//           first,
//           second,
//           DateTime(first, second),
//         ); // yyyy/MM
//       }
//       if (first >= 1 && first <= 12 && second > 0) {
//         final year = second < 100 ? 2000 + second : second;
//         return _InstallmentPeriod(year, first, DateTime(year, first));
//       }
//       return null;
//     }

//     if (numbers.length == 3) {
//       final first = numbers[0]!;
//       final second = numbers[1]!;
//       final third = numbers[2]!;
//       if (first >= 1000 && second >= 1 && second <= 12) {
//         return _InstallmentPeriod(
//           first,
//           second,
//           DateTime(first, second, third),
//         ); // yyyy/MM/dd
//       }
//       if (second >= 1 && second <= 12 && third > 0) {
//         final year = third < 100 ? 2000 + third : third;
//         return _InstallmentPeriod(
//           year,
//           second,
//           DateTime(year, second, first),
//         ); // dd/MM/yyyy
//       }
//     }
//     return null;
//   }

//   String _periodLabel(int year, int month) => '${_monthNames[month - 1]} $year';

//   String _money(double amount) => NumberFormat('#,##0.##').format(amount);

//   double _total(
//     Iterable<_UnpaidInstallmentRow> rows,
//     double Function(_UnpaidInstallmentRow) value,
//   ) => rows.fold<double>(0, (total, row) => total + value(row));

//   Future<void> _openSearch() async {
//     if (_allRows.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('لا توجد مبالغ غير مسددة للبحث فيها')),
//       );
//       return;
//     }

//     final years = _allRows.map((row) => row.year).toSet().toList()..sort();
//     int? year = _selectedYear ?? years.last;
//     int? month = _selectedMonth ?? _allRows.first.month;

//     final selection = await showDialog<(int, int)>(
//       context: context,
//       builder:
//           (dialogContext) => StatefulBuilder(
//             builder: (context, setDialogState) {
//               final months =
//                   _allRows
//                       .where((row) => row.year == year)
//                       .map((row) => row.month)
//                       .toSet()
//                       .toList()
//                     ..sort();
//               if (months.isNotEmpty && !months.contains(month)) {
//                 month = months.first;
//               }

//               return AlertDialog(
//                 title: const Text('بحث عن أقساط غير مسددة'),
//                 content: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     DropdownButtonFormField<int>(
//                       value: year,
//                       decoration: const InputDecoration(labelText: 'السنة'),
//                       items:
//                           years
//                               .map(
//                                 (value) => DropdownMenuItem(
//                                   value: value,
//                                   child: Text(value.toString()),
//                                 ),
//                               )
//                               .toList(),
//                       onChanged:
//                           (value) => setDialogState(() {
//                             year = value;
//                             final available =
//                                 _allRows
//                                     .where((row) => row.year == value)
//                                     .map((row) => row.month)
//                                     .toSet()
//                                     .toList()
//                                   ..sort();
//                             month = available.isEmpty ? null : available.first;
//                           }),
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<int>(
//                       value: month,
//                       decoration: const InputDecoration(labelText: 'الشهر'),
//                       items:
//                           months
//                               .map(
//                                 (value) => DropdownMenuItem(
//                                   value: value,
//                                   child: Text(_monthNames[value - 1]),
//                                 ),
//                               )
//                               .toList(),
//                       onChanged: (value) => setDialogState(() => month = value),
//                     ),
//                   ],
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(dialogContext),
//                     child: const Text('إلغاء'),
//                   ),
//                   ElevatedButton.icon(
//                     onPressed:
//                         year == null || month == null
//                             ? null
//                             : () =>
//                                 Navigator.pop(dialogContext, (year!, month!)),
//                     icon: const Icon(Icons.search),
//                     label: const Text('بحث'),
//                   ),
//                 ],
//               );
//             },
//           ),
//     );

//     if (selection == null || !mounted) return;
//     final selectedRows =
//         _allRows
//             .where(
//               (row) => row.year == selection.$1 && row.month == selection.$2,
//             )
//             .toList();
//     setState(() {
//       _selectedYear = selection.$1;
//       _selectedMonth = selection.$2;
//       _searchRows = selectedRows;
//       _isLoadingSearchNames = true;
//       _isSearching = false;
//     });

//     try {
//       await _loadCustomerNamesForRows(selectedRows);
//     } catch (e) {
//       debugPrint('Failed to load installment customer names: $e');
//       for (final row in selectedRows) {
//         row.customerName = _customerNames[row.customerKey] ?? 'غير معروف';
//       }
//     }

//     if (!mounted) return;
//     setState(() {
//       _isLoadingSearchNames = false;
//       _isSearching = true;
//     });
//   }

//   Widget _buildSummaryTable() {
//     final totalsByPeriod = <String, _InstallmentTotals>{};
//     for (final row in _allRows) {
//       final key = '${row.year}-${row.month}';
//       final totals = totalsByPeriod.putIfAbsent(
//         key,
//         () => _InstallmentTotals(year: row.year, month: row.month),
//       );
//       totals.expected += row.expected;
//       totals.paid += row.paid;
//     }
//     final periods =
//         totalsByPeriod.values.toList()..sort(
//           (a, b) => (a.year * 12 + a.month).compareTo(b.year * 12 + b.month),
//         );

//     return _tableCard(
//       child: DataTable(
//         columns: const [
//           DataColumn(label: Text('الشهر')),
//           DataColumn(label: Text('إجمالي الأقساط'), numeric: true),
//           DataColumn(label: Text('إجمالي المدفوع'), numeric: true),
//           DataColumn(label: Text('المتبقي'), numeric: true),
//         ],
//         rows:
//             periods
//                 .map(
//                   (period) => DataRow(
//                     cells: [
//                       DataCell(Text(_periodLabel(period.year, period.month))),
//                       DataCell(Text(_money(period.expected))),
//                       DataCell(Text(_money(period.paid))),
//                       DataCell(
//                         Text(
//                           _money(period.expected - period.paid),
//                           style: const TextStyle(
//                             color: Colors.red,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//                 .toList(),
//       ),
//     );
//   }

//   Widget _buildSearchTable() {
//     final rows = _searchRows;
//     return _tableCard(
//       header: Row(
//         children: [
//           const Icon(Icons.search, color: Colors.white),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               'غير المسدد: ${_periodLabel(_selectedYear!, _selectedMonth!)}',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//               ),
//             ),
//           ),
//           IconButton(
//             tooltip: 'إغلاق النتائج',
//             onPressed:
//                 () => setState(() {
//                   _searchRows = [];
//                   _isSearching = false;
//                   _selectedYear = null;
//                   _selectedMonth = null;
//                 }),
//             icon: const Icon(Icons.close, color: Colors.white),
//           ),
//         ],
//       ),
//       child: DataTable(
//         columns: const [
//           DataColumn(label: Text('م')),
//           DataColumn(label: Text('اسم العميل')),
//           DataColumn(label: Text('شهر السداد')),
//           DataColumn(label: Text('مبلغ القسط'), numeric: true),
//           DataColumn(label: Text('المبلغ المسدد'), numeric: true),
//           DataColumn(label: Text('الفرق'), numeric: true),
//         ],
//         rows: List.generate(rows.length, (index) {
//           final row = rows[index];
//           return DataRow(
//             cells: [
//               DataCell(Text('${index + 1}')),
//               DataCell(Text(row.customerName)),
//               DataCell(Text(_periodLabel(row.year, row.month))),
//               DataCell(Text(_money(row.expected))),
//               DataCell(Text(_money(row.paid))),
//               DataCell(
//                 Text(
//                   _money(row.outstanding),
//                   style: const TextStyle(
//                     color: Colors.red,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           );
//         }),
//       ),
//     );
//   }

//   Widget _tableCard({required Widget child, Widget? header}) => Card(
//     clipBehavior: Clip.antiAlias,
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         if (header != null)
//           Container(
//             color: Colors.blue.shade800,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//             child: header,
//           ),
//         SingleChildScrollView(scrollDirection: Axis.horizontal, child: child),
//       ],
//     ),
//   );

//   @override
//   Widget build(BuildContext context) {
//     final expectedTotal = _total(_allRows, (row) => row.expected);
//     final paidTotal = _total(_allRows, (row) => row.paid);
//     final outstandingTotal = _total(_allRows, (row) => row.outstanding);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'الأقساط غير المسددة',
//           style: TextStyle(color: Colors.yellow, fontFamily: 'Amiri'),
//         ),
//         centerTitle: true,
//         backgroundColor: Colors.blue.shade800,
//         actions: [
//           IconButton(
//             tooltip: 'بحث عن شهر',
//             onPressed: _isLoading ? null : _openSearch,
//             icon: const Icon(Icons.search, color: Colors.white),
//           ),
//           IconButton(
//             tooltip: 'تحديث',
//             onPressed:
//                 _isLoading
//                     ? null
//                     : () {
//                       setState(() => _isLoading = true);
//                       _loadUnpaidInstallments();
//                     },
//             icon: const Icon(Icons.refresh, color: Colors.white),
//           ),
//         ],
//       ),
//       body:
//           _isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : RefreshIndicator(
//                 onRefresh: _loadUnpaidInstallments,
//                 child: ListView(
//                   padding: const EdgeInsets.all(16),
//                   children: [
//                     Card(
//                       color: Colors.blue.shade50,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Wrap(
//                           alignment: WrapAlignment.spaceAround,
//                           spacing: 24,
//                           runSpacing: 12,
//                           children: [
//                             _totalTile(
//                               'إجمالي الأقساط',
//                               expectedTotal,
//                               Colors.blue,
//                             ),
//                             _totalTile(
//                               'إجمالي المدفوع',
//                               paidTotal,
//                               Colors.green,
//                             ),
//                             _totalTile(
//                               'إجمالي المتبقي من الأقساط',
//                               outstandingTotal,
//                               Colors.red,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     if (_isLoadingSearchNames)
//                       const Padding(
//                         padding: EdgeInsets.all(16),
//                         child: Center(child: CircularProgressIndicator()),
//                       )
//                     else if (_isSearching)
//                       _buildSearchTable(),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8),
//                       child: Text(
//                         'إجمالي الأقساط غير المسددة لكل شهر',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.blue.shade900,
//                         ),
//                       ),
//                     ),
//                     if (_allRows.isEmpty)
//                       const Card(
//                         child: Padding(
//                           padding: EdgeInsets.all(20),
//                           child: Center(child: Text('لا توجد أقساط غير مسددة')),
//                         ),
//                       )
//                     else
//                       _buildSummaryTable(),
//                   ],
//                 ),
//               ),
//     );
//   }

//   Widget _totalTile(String label, double value, Color color) => SizedBox(
//     width: 180,
//     child: Column(
//       children: [
//         Text(
//           label,
//           style: TextStyle(fontWeight: FontWeight.bold, color: color),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           _money(value),
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// class _InstallmentPeriod {
//   const _InstallmentPeriod(this.year, this.month, this.dueDate);
//   final int year;
//   final int month;
//   final DateTime dueDate;
// }

// class _InstallmentTotals {
//   _InstallmentTotals({required this.year, required this.month});
//   final int year;
//   final int month;
//   double expected = 0;
//   double paid = 0;
// }

// class _UnpaidInstallmentRow {
//   _UnpaidInstallmentRow({
//     required this.customerKey,
//     required this.year,
//     required this.month,
//     required this.expected,
//     required this.paid,
//   });

//   final String customerKey;
//   final int year;
//   final int month;
//   double expected;
//   double paid;
//   String customerName = 'غير معروف';
//   double get outstanding => expected - paid;
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';

class InstallmentUnpaidImport extends StatefulWidget {
  const InstallmentUnpaidImport({super.key});

  @override
  State<InstallmentUnpaidImport> createState() =>
      _InstallmentUnpaidImportState();
}

class _InstallmentUnpaidImportState extends State<InstallmentUnpaidImport> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Map<String, String> _customerNames = {};
  final Map<String, Timestamp> _customerTimestamps = {};
  List<_UnpaidInstallmentRow> _allRows = [];
  List<_UnpaidInstallmentRow> _searchRows = [];
  static List<_UnpaidInstallmentRow>? _cachedRows;

  final Map<String, _InstallmentTotals> _monthlyTotals = {};

  bool _isLoading = true;
  bool _isSearching = false;
  bool _isLoadingSearchNames = false;
  bool _isGeneratingPdf = false;
  int? _selectedYear;
  int? _selectedMonth;

  pdfLib.Font? _arabicFont;

  static const _installmentCollections = {'installments'};
  static const _monthNames = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  void initState() {
    super.initState();
    final cachedRows = _cachedRows;
    if (cachedRows != null) {
      _allRows =
          cachedRows
              .where((row) => row.customerKey.startsWith('installments/'))
              .toList();
      _isLoading = false;
    }
    _loadArabicFont();
    _loadUnpaidInstallments();
  }

  // ============================ الخط العربي ============================
  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      if (!mounted) return;
      setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
    } catch (e) {
      debugPrint('Failed to load font: $e');
    }
  }

  // ============================ جلب البيانات ============================
  Future<void> _loadUnpaidInstallments() async {
    try {
      final snapshot =
          await _firestore
              .collectionGroup('payments')
              .where('installment_amount', isGreaterThan: 0)
              .get();

      final grouped = <String, _UnpaidInstallmentRow>{};
      final totalsByPeriod = <String, _InstallmentTotals>{};
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);

      for (final doc in snapshot.docs) {
        final path = doc.reference.path.split('/');
        if (path.length < 4 || !_installmentCollections.contains(path[0])) {
          continue;
        }

        final data = doc.data();
        final period = _parseMonthYear(data['month_name']);
        if (period == null || period.dueDate.isAfter(todayStart)) continue;

        final expected =
            (data['installment_amount'] as num?)?.toDouble() ?? 0.0;
        if (expected <= 0) continue;

        final paidValue = data['payment_amount'];
        final double paid;
        if (paidValue is num) {
          if (paidValue < 0) continue;
          paid = paidValue.toDouble();
        } else if (paidValue == null) {
          paid = 0.0;
        } else {
          continue;
        }

        final periodKey = '${period.year}-${period.month}';
        final totals = totalsByPeriod.putIfAbsent(
          periodKey,
          () => _InstallmentTotals(year: period.year, month: period.month),
        );
        totals.expected += expected;
        totals.paid += paid;

        if (paid >= expected) continue;

        final customerKey = '${path[0]}/${path[1]}';
        final key = '$customerKey/$periodKey';
        final row = grouped.putIfAbsent(
          key,
          () => _UnpaidInstallmentRow(
            customerKey: customerKey,
            year: period.year,
            month: period.month,
            expected: 0,
            paid: 0,
          ),
        );
        row.expected += expected;
        row.paid += paid;
      }

      final rows =
          grouped.values.toList()..sort((a, b) {
            final periodCompare = (a.year * 12 + a.month).compareTo(
              b.year * 12 + b.month,
            );
            if (periodCompare != 0) return periodCompare;
            return a.customerKey.compareTo(b.customerKey);
          });

      if (!mounted) return;
      _cachedRows = List<_UnpaidInstallmentRow>.of(rows);
      setState(() {
        _allRows = rows;
        _monthlyTotals
          ..clear()
          ..addAll(totalsByPeriod);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Failed to load unpaid installment payments: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
    }
  }

  Future<void> _loadCustomerNamesForRows(
    List<_UnpaidInstallmentRow> rows,
  ) async {
    final keys = rows.map((row) => row.customerKey).toSet().toList();
    final keysToFetch =
        keys.where((key) => !_customerNames.containsKey(key)).toList();
    if (keysToFetch.isNotEmpty) {
      final customerDocs = await Future.wait(
        keysToFetch.map((key) {
          final parts = key.split('/');
          return _firestore.collection(parts[0]).doc(parts[1]).get();
        }),
      );
      for (var i = 0; i < keysToFetch.length; i++) {
        final doc = customerDocs[i];
        final customerData = doc.data();
        final name = customerData?['customer_name']?.toString().trim();
        if (!doc.exists || name == null || name.isEmpty) {
          final parts = keysToFetch[i].split('/');
          final reason =
              doc.exists
                  ? 'customer_name فارغ أو غير صالح'
                  : 'المستند غير موجود';
          debugPrint(
            '[الأقساط غير المسددة] عميل غير معروف: '
            'collection=${parts.first}, id=${doc.id}, '
            'exists=${doc.exists}, reason=$reason',
          );
        }
        _customerNames[keysToFetch[i]] =
            doc.exists && name != null && name.isNotEmpty ? name : 'غير معروف';
        final timestamp = customerData?['timestamp'];
        _customerTimestamps[keysToFetch[i]] =
            timestamp is Timestamp ? timestamp : Timestamp(0, 0);
      }
    }

    for (final row in rows) {
      row.customerName = _customerNames[row.customerKey] ?? 'غير معروف';
      row.customerTimestamp =
          _customerTimestamps[row.customerKey] ?? row.customerTimestamp;
    }
    rows.sort((a, b) {
      final timestampCompare = a.customerTimestamp.compareTo(
        b.customerTimestamp,
      );
      if (timestampCompare != 0) return timestampCompare;
      return a.customerKey.compareTo(b.customerKey);
    });
  }

  _InstallmentPeriod? _parseMonthYear(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return _InstallmentPeriod(date.year, date.month, date);
    }
    if (value is DateTime) {
      return _InstallmentPeriod(value.year, value.month, value);
    }
    if (value is! String || value.trim().isEmpty) return null;

    final parts = value.trim().replaceAll(RegExp(r'[./-]'), '/').split('/');
    final numbers = parts.map((part) => int.tryParse(part.trim())).toList();
    if (numbers.any((part) => part == null)) return null;

    if (numbers.length == 2) {
      final first = numbers[0]!;
      final second = numbers[1]!;
      if (first > 12 && first >= 1000 && second >= 1 && second <= 12) {
        return _InstallmentPeriod(first, second, DateTime(first, second));
      }
      if (first >= 1 && first <= 12 && second > 0) {
        final year = second < 100 ? 2000 + second : second;
        return _InstallmentPeriod(year, first, DateTime(year, first));
      }
      return null;
    }

    if (numbers.length == 3) {
      final first = numbers[0]!;
      final second = numbers[1]!;
      final third = numbers[2]!;
      if (first >= 1000 && second >= 1 && second <= 12) {
        return _InstallmentPeriod(
          first,
          second,
          DateTime(first, second, third),
        );
      }
      if (second >= 1 && second <= 12 && third > 0) {
        final year = third < 100 ? 2000 + third : third;
        return _InstallmentPeriod(year, second, DateTime(year, second, first));
      }
    }
    return null;
  }

  String _periodLabel(int year, int month) => '${_monthNames[month - 1]} $year';

  String _money(double amount) => NumberFormat('#,##0.##').format(amount);

  double _total(
    Iterable<_UnpaidInstallmentRow> rows,
    double Function(_UnpaidInstallmentRow) value,
  ) => rows.fold<double>(0, (total, row) => total + value(row));

  // ============================ البحث ============================
  Future<void> _openSearch() async {
    if (_allRows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد مبالغ غير مسددة للبحث فيها')),
      );
      return;
    }

    final years = _allRows.map((row) => row.year).toSet().toList()..sort();
    int? year = _selectedYear ?? years.last;
    int? month = _selectedMonth ?? _allRows.first.month;

    final selection = await showDialog<(int, int)>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder: (context, setDialogState) {
              final months =
                  _allRows
                      .where((row) => row.year == year)
                      .map((row) => row.month)
                      .toSet()
                      .toList()
                    ..sort();
              if (months.isNotEmpty && !months.contains(month)) {
                month = months.first;
              }

              return AlertDialog(
                title: const Text(
                  'بحث عن أقساط غير مسددة',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: year,
                      decoration: const InputDecoration(
                        labelText: 'السنة',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      items:
                          years
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(
                                    value.toString(),
                                    style: const TextStyle(fontFamily: 'Amiri'),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => setDialogState(() {
                            year = value;
                            final available =
                                _allRows
                                    .where((row) => row.year == value)
                                    .map((row) => row.month)
                                    .toSet()
                                    .toList()
                                  ..sort();
                            month = available.isEmpty ? null : available.first;
                          }),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: month,
                      decoration: const InputDecoration(
                        labelText: 'الشهر',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.date_range),
                      ),
                      items:
                          months
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(
                                    _monthNames[value - 1],
                                    style: const TextStyle(fontFamily: 'Amiri'),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (value) => setDialogState(() => month = value),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed:
                        year == null || month == null
                            ? null
                            : () =>
                                Navigator.pop(dialogContext, (year!, month!)),
                    icon: const Icon(Icons.search),
                    label: const Text(
                      'بحث',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                    ),
                  ),
                ],
              );
            },
          ),
    );

    if (selection == null || !mounted) return;
    final selectedRows =
        _allRows
            .where(
              (row) => row.year == selection.$1 && row.month == selection.$2,
            )
            .toList();
    setState(() {
      _selectedYear = selection.$1;
      _selectedMonth = selection.$2;
      _searchRows = selectedRows;
      _isLoadingSearchNames = true;
      _isSearching = false;
    });

    try {
      await _loadCustomerNamesForRows(selectedRows);
    } catch (e) {
      debugPrint('Failed to load installment customer names: $e');
      for (final row in selectedRows) {
        row.customerName = _customerNames[row.customerKey] ?? 'غير معروف';
      }
    }

    if (!mounted) return;
    setState(() {
      _isLoadingSearchNames = false;
      _isSearching = true;
    });
  }

  // ============================================================
  // ✅ جدول قابل للسكرول مع هيدر ثابت + خطوط فاصلة + عرض الشاشة
  // ============================================================
  Widget _buildFixedHeaderTable({
    required List<String> headers,
    required List<List<Widget>> rows,
    required List<int> flexes,
    Color headerColor = const Color(0xFF1565C0),
    Color headerTextColor = Colors.white,
    double maxBodyHeight = 420,
    Widget? footer,
  }) {
    final borderColor = Colors.grey.shade400;

    // خلايا الهيدر (يتم بناؤها مرة واحدة وتبقى ثابتة)
    final headerRow = Container(
      decoration: BoxDecoration(
        color: headerColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1.5)),
      ),
      child: Row(
        children: List.generate(headers.length, (i) {
          return Expanded(
            flex: flexes[i],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  left:
                      i == 0
                          ? BorderSide.none
                          : BorderSide(color: borderColor, width: 1),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                headers[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                  color: headerTextColor,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }),
      ),
    );

    // خلايا الجسم
    final bodyRows = <Widget>[];
    for (var r = 0; r < rows.length; r++) {
      final cells = rows[r];
      bodyRows.add(
        Container(
          decoration: BoxDecoration(
            color: r.isEven ? Colors.white : Colors.grey.shade50,
            border: Border(bottom: BorderSide(color: borderColor, width: 0.7)),
          ),
          child: Row(
            children: List.generate(cells.length, (i) {
              return Expanded(
                flex: flexes[i],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      left:
                          i == 0
                              ? BorderSide.none
                              : BorderSide(color: borderColor, width: 0.7),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                    child: cells[i],
                  ),
                ),
              );
            }),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ✅ الهيدر ثابت هنا (لا يسكرول)
          headerRow,
          // ✅ الجسم فقط هو الذي يسكرول
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxBodyHeight),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: bodyRows,
              ),
            ),
          ),
          if (footer != null)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: borderColor, width: 1.5)),
              ),
              child: footer,
            ),
        ],
      ),
    );
  }

  // ============================ الملخص الشهري ============================
  Widget _buildSummaryTable() {
    final outstandingByPeriod = <String, double>{};
    for (final row in _allRows) {
      final key = '${row.year}-${row.month}';
      outstandingByPeriod.update(
        key,
        (total) => total + row.outstanding,
        ifAbsent: () => row.outstanding,
      );
    }
    final periods =
        _monthlyTotals.values.toList()..sort(
          (a, b) => (a.year * 12 + a.month).compareTo(b.year * 12 + b.month),
        );

    if (periods.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text('لا توجد أقساط مستحقة')),
        ),
      );
    }

    final totalExpected = periods.fold<double>(0, (t, e) => t + e.expected);
    final totalPaid = periods.fold<double>(0, (t, e) => t + e.paid);
    final totalOutstanding = outstandingByPeriod.values.fold<double>(
      0,
      (total, outstanding) => total + outstanding,
    );

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Colors.blue.shade800,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: const [
                Icon(Icons.calendar_month, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ملخص الأقساط الشهري (مسدد + غير مسدد)',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Amiri',
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildFixedHeaderTable(
            headers: const [
              'الشهر',
              'إجمالي الأقساط',
              'إجمالي المدفوع',
              'الفرق (غير مسدد)',
            ],
            flexes: const [3, 3, 3, 3],
            headerColor: Colors.blue.shade50,
            headerTextColor: Colors.blue.shade900,
            maxBodyHeight: 380,
            rows:
                periods.map((p) {
                  return <Widget>[
                    Text(
                      _periodLabel(p.year, p.month),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(_money(p.expected)),
                    Text(
                      _money(p.paid),
                      style: const TextStyle(color: Colors.green),
                    ),
                    Text(
                      _money(outstandingByPeriod['${p.year}-${p.month}'] ?? 0),
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ];
                }).toList(),
            footer: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              color: Colors.blue.shade50,
              child: Row(
                children: [
                  const Expanded(flex: 3, child: SizedBox()),
                  _buildFooterTotal(
                    _money(totalExpected),
                    3,
                    Colors.blue.shade900,
                  ),
                  _buildFooterTotal(_money(totalPaid), 3, Colors.blue.shade900),
                  _buildFooterTotal(
                    _money(totalOutstanding),
                    3,
                    Colors.blue.shade900,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================ جدول البحث ============================
  Widget _buildSearchTable() {
    final rows = _searchRows;
    final totalExpected = rows.fold<double>(
      0,
      (total, row) => total + row.expected,
    );
    final totalPaid = rows.fold<double>(0, (total, row) => total + row.paid);
    final totalOutstanding = rows.fold<double>(0, (t, r) => t + r.outstanding);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الهيدر الخاص بالبحث (لا يسكرول)
          Container(
            color: Colors.blue.shade800,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'غير المسدد: ${_periodLabel(_selectedYear!, _selectedMonth!)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Amiri',
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed:
                      _isGeneratingPdf ? null : _generateSearchResultsPDF,
                  icon:
                      _isGeneratingPdf
                          ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : const Icon(Icons.picture_as_pdf, size: 20),
                  label: const Text(
                    'PDF',
                    style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'إغلاق النتائج',
                  onPressed:
                      () => setState(() {
                        _searchRows = [];
                        _isSearching = false;
                        _selectedYear = null;
                        _selectedMonth = null;
                      }),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          // ✅ الجدول بهيدر ثابت وخطوط فاصلة وعرض الشاشة الكامل
          _buildFixedHeaderTable(
            headers: const [
              'م',
              'اسم العميل',
              'شهر السداد',
              'مبلغ القسط',
              'المبلغ المسدد',
              'الفرق',
            ],
            flexes: const [1, 4, 3, 2, 2, 2],
            headerColor: Colors.green.shade50,
            headerTextColor: Colors.green.shade900,
            maxBodyHeight: 400,
            rows: List.generate(rows.length, (index) {
              final row = rows[index];
              return <Widget>[
                Text('${index + 1}'),
                Text(
                  row.customerName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_periodLabel(row.year, row.month)),
                Text(_money(row.expected)),
                Text(
                  _money(row.paid),
                  style: const TextStyle(color: Colors.green),
                ),
                Text(
                  _money(row.outstanding),
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ];
            }),
            // ✅ صف الإجمالي أسفل الجدول (ثابت أيضاً)
            footer: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              color: Colors.red.shade50,
              child: Row(
                children: [
                  const Expanded(flex: 1, child: SizedBox()),
                  const Expanded(flex: 4, child: SizedBox()),
                  const Expanded(flex: 3, child: SizedBox()),
                  _buildFooterTotal(
                    _money(totalExpected),
                    2,
                    Colors.red.shade900,
                  ),
                  _buildFooterTotal(_money(totalPaid), 2, Colors.red.shade900),
                  _buildFooterTotal(
                    _money(totalOutstanding),
                    2,
                    Colors.red.shade900,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================ تجميع غير المسدد شهرياً ============================
  Widget _buildUnpaidByMonthTable() {
    final byPeriod = <String, _UnpaidSummary>{};
    for (final row in _allRows) {
      final key = '${row.year}-${row.month}';
      final s = byPeriod.putIfAbsent(
        key,
        () => _UnpaidSummary(year: row.year, month: row.month),
      );
      s.expected += row.expected;
      s.paid += row.paid;
      s.count += 1;
    }
    final periods =
        byPeriod.values.toList()..sort(
          (a, b) => (a.year * 12 + a.month).compareTo(b.year * 12 + b.month),
        );

    final totalExpected = periods.fold<double>(0, (t, e) => t + e.expected);
    final totalPaid = periods.fold<double>(0, (t, e) => t + e.paid);
    final totalOutstanding = totalExpected - totalPaid;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Colors.red.shade800,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: const [
                Icon(Icons.warning_amber, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تجميع الغير مسدد شهرياً',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Amiri',
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildFixedHeaderTable(
            headers: const [
              'الشهر',
              'عدد العملاء',
              'مبلغ القسط',
              'المدفوع',
              'الفرق',
            ],
            flexes: const [3, 2, 3, 3, 3],
            headerColor: Colors.red.shade50,
            headerTextColor: Colors.red.shade900,
            maxBodyHeight: 380,
            rows:
                periods.map((p) {
                  return <Widget>[
                    Text(
                      _periodLabel(p.year, p.month),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('${p.count}'),
                    Text(_money(p.expected)),
                    Text(
                      _money(p.paid),
                      style: const TextStyle(color: Colors.green),
                    ),
                    Text(
                      _money(p.expected - p.paid),
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ];
                }).toList(),
            footer: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              color: Colors.red.shade50,
              child: Row(
                children: [
                  const Expanded(flex: 3, child: SizedBox()),
                  const Expanded(flex: 2, child: SizedBox()),
                  _buildFooterTotal(
                    _money(totalExpected),
                    3,
                    Colors.red.shade900,
                  ),
                  _buildFooterTotal(_money(totalPaid), 3, Colors.red.shade900),
                  _buildFooterTotal(
                    _money(totalOutstanding),
                    3,
                    Colors.red.shade900,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================ PDF لنتائج البحث ============================
  Future<void> _generateSearchResultsPDF() async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
        ),
      );
      await _loadArabicFont();
      if (_arabicFont == null) return;
    }

    if (_searchRows.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا توجد نتائج لتصديرها')));
      return;
    }

    setState(() => _isGeneratingPdf = true);

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(
          base: _arabicFont!,
          bold: _arabicFont!,
        ),
      );

      final totalOutstanding = _searchRows.fold<double>(
        0,
        (t, r) => t + r.outstanding,
      );
      final totalExpected = _searchRows.fold<double>(
        0,
        (t, r) => t + r.expected,
      );
      final totalPaid = _searchRows.fold<double>(0, (t, r) => t + r.paid);

      const int rowsPerPage = 25;
      final int totalPages = (_searchRows.length / rowsPerPage).ceil();

      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        final startIndex = pageIndex * rowsPerPage;
        final endIndex = (startIndex + rowsPerPage).clamp(
          0,
          _searchRows.length,
        );
        final pageRows = _searchRows.sublist(startIndex, endIndex);

        pdf.addPage(
          pdfLib.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pdfLib.EdgeInsets.all(32),
            build: (context) {
              return pdfLib.Directionality(
                textDirection: pdfLib.TextDirection.rtl,
                child: pdfLib.Column(
                  crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
                  children: [
                    pdfLib.Center(
                      child: pdfLib.Text(
                        'تقرير الأقساط غير المسددة - ${_periodLabel(_selectedYear!, _selectedMonth!)}',
                        style: pdfLib.TextStyle(
                          fontSize: 20,
                          fontWeight: pdfLib.FontWeight.bold,
                          color: PdfColors.red800,
                        ),
                      ),
                    ),
                    pdfLib.SizedBox(height: 8),
                    pdfLib.Center(
                      child: pdfLib.Text(
                        'صفحة ${pageIndex + 1} من $totalPages',
                        style: pdfLib.TextStyle(
                          fontSize: 11,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ),
                    pdfLib.SizedBox(height: 12),
                    if (pageIndex == 0) ...[
                      pdfLib.Container(
                        padding: const pdfLib.EdgeInsets.all(10),
                        decoration: pdfLib.BoxDecoration(
                          color: PdfColors.red50,
                          border: pdfLib.Border.all(color: PdfColors.red),
                        ),
                        child: pdfLib.Row(
                          mainAxisAlignment:
                              pdfLib.MainAxisAlignment.spaceBetween,
                          children: [
                            pdfLib.Text(
                              'عدد العملاء: ${_searchRows.length}',
                              style: pdfLib.TextStyle(
                                fontSize: 12,
                                fontWeight: pdfLib.FontWeight.bold,
                              ),
                            ),
                            pdfLib.Text(
                              'إجمالي الأقساط: ${NumberFormat('#,###').format(totalExpected)}',
                              style: pdfLib.TextStyle(
                                fontSize: 12,
                                fontWeight: pdfLib.FontWeight.bold,
                              ),
                            ),
                            pdfLib.Text(
                              'المدفوع: ${NumberFormat('#,###').format(totalPaid)}',
                              style: pdfLib.TextStyle(
                                fontSize: 12,
                                fontWeight: pdfLib.FontWeight.bold,
                                color: PdfColors.green900,
                              ),
                            ),
                            pdfLib.Text(
                              'غير المسدد: ${NumberFormat('#,###').format(totalOutstanding)}',
                              style: pdfLib.TextStyle(
                                fontSize: 12,
                                fontWeight: pdfLib.FontWeight.bold,
                                color: PdfColors.red900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pdfLib.SizedBox(height: 12),
                    ],
                    pdfLib.Expanded(
                      child: pdfLib.Table(
                        border: pdfLib.TableBorder.all(
                          color: PdfColors.grey700,
                        ),
                        columnWidths: {
                          0: pdfLib.FlexColumnWidth(0.8),
                          1: pdfLib.FlexColumnWidth(4),
                          2: pdfLib.FlexColumnWidth(2.2),
                          3: pdfLib.FlexColumnWidth(2),
                          4: pdfLib.FlexColumnWidth(2),
                          5: pdfLib.FlexColumnWidth(2),
                        },
                        children: [
                          pdfLib.TableRow(
                            decoration: pdfLib.BoxDecoration(
                              color: PdfColors.blue100,
                            ),
                            children: [
                              _pdfHeaderCell('م'),
                              _pdfHeaderCell('اسم العميل'),
                              _pdfHeaderCell('شهر السداد'),
                              _pdfHeaderCell('مبلغ القسط'),
                              _pdfHeaderCell('المدفوع'),
                              _pdfHeaderCell('الفرق'),
                            ],
                          ),
                          ...List.generate(pageRows.length, (i) {
                            final row = pageRows[i];
                            final globalIndex = startIndex + i + 1;
                            return pdfLib.TableRow(
                              children: [
                                _pdfDataCell('$globalIndex', PdfColors.black),
                                _pdfDataCell(row.customerName, PdfColors.black),
                                _pdfDataCell(
                                  _periodLabel(row.year, row.month),
                                  PdfColors.black,
                                ),
                                _pdfDataCell(
                                  NumberFormat('#,###').format(row.expected),
                                  PdfColors.black,
                                ),
                                _pdfDataCell(
                                  NumberFormat('#,###').format(row.paid),
                                  PdfColors.green900,
                                ),
                                _pdfDataCell(
                                  NumberFormat('#,###').format(row.outstanding),
                                  PdfColors.red900,
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                    pdfLib.SizedBox(height: 8),
                    pdfLib.Container(
                      padding: const pdfLib.EdgeInsets.all(8),
                      decoration: pdfLib.BoxDecoration(
                        color: PdfColors.red50,
                        border: pdfLib.Border.all(color: PdfColors.red),
                      ),
                      child: pdfLib.Row(
                        mainAxisAlignment:
                            pdfLib.MainAxisAlignment.spaceBetween,
                        children: [
                          pdfLib.Text(
                            'إجمالي غير المسدد (الشهر كامل): ${NumberFormat('#,###').format(totalOutstanding)}',
                            style: pdfLib.TextStyle(
                              fontSize: 13,
                              fontWeight: pdfLib.FontWeight.bold,
                              color: PdfColors.red900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    pdfLib.SizedBox(height: 6),
                    pdfLib.Text(
                      'ولدك بمصر',
                      style: pdfLib.TextStyle(
                        fontSize: 9,
                        color: PdfColors.black,
                      ),
                      textAlign: pdfLib.TextAlign.center,
                    ),
                    pdfLib.SizedBox(height: 3),
                    pdfLib.Text(
                      'م. محمد ابراهيم - 01557069620',
                      style: pdfLib.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                      textAlign: pdfLib.TextAlign.center,
                    ),
                    pdfLib.SizedBox(height: 4),
                    pdfLib.Text(
                      'تم إنشاء التقرير بتاريخ: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())}',
                      style: pdfLib.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                      textAlign: pdfLib.TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }

      final bytes = await pdf.save();
      final suggestedFileName =
          'غير_مسدد_${_monthNames[_selectedMonth! - 1]}_$_selectedYear.pdf';

      String? outputFile;
      try {
        outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'اختر مكان حفظ ملف PDF',
          fileName: suggestedFileName,
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          bytes: bytes,
        );
      } catch (e) {
        debugPrint('⚠️ خطأ في FilePicker: $e');
        await Printing.sharePdf(bytes: bytes, filename: suggestedFileName);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم فتح نافذة المشاركة (الطريقة البديلة)'),
            backgroundColor: Colors.blue,
          ),
        );
        return;
      }

      if (!mounted) return;
      if (outputFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الملف بنجاح ✅'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في PDF: $e');
      debugPrint('📍 Stack: $stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ في إنشاء PDF: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() => _isGeneratingPdf = false);
    }
  }

  pdfLib.Widget _pdfHeaderCell(String text) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          fontSize: 11,
          color: PdfColors.blue900,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _pdfDataCell(String text, PdfColor color) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: pdfLib.FontWeight.bold,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  // ============================ الواجهة ============================
  @override
  Widget build(BuildContext context) {
    final grandExpected = _monthlyTotals.values.fold<double>(
      0,
      (t, e) => t + e.expected,
    );
    final grandPaid = _monthlyTotals.values.fold<double>(
      0,
      (t, e) => t + e.paid,
    );
    final grandOutstanding = grandExpected - grandPaid;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الأقساط غير المسددة',
          style: TextStyle(
            fontSize: 28,
            color: Colors.yellow,
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        actions: [
          IconButton(
            tooltip: 'بحث عن شهر',
            onPressed: _isLoading ? null : _openSearch,
            icon: const Icon(Icons.search, color: Colors.white, size: 28),
          ),
          IconButton(
            tooltip: 'تحديث',
            onPressed:
                _isLoading
                    ? null
                    : () {
                      setState(() => _isLoading = true);
                      _loadUnpaidInstallments();
                    },
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _loadUnpaidInstallments,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Colors.blue.shade50,
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          alignment: WrapAlignment.spaceAround,
                          spacing: 24,
                          runSpacing: 12,
                          children: [
                            _totalTile(
                              'إجمالي الأقساط الجارية (كل العملاء)',
                              grandExpected,
                              Colors.blue,
                            ),
                            _totalTile(
                              'إجمالي المدفوع',
                              grandPaid,
                              Colors.green,
                            ),
                            _totalTile(
                              'إجمالي المتبقي',
                              grandOutstanding,
                              Colors.red,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_isLoadingSearchNames)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_isSearching) ...[
                      _buildSearchTable(),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'ملخص الأقساط الشهري (مسدد + غير مسدد)',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                          fontFamily: 'Amiri',
                        ),
                      ),
                    ),
                    _buildSummaryTable(),
                    if (_allRows.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'إجمالي الأقساط غير المسددة لكل شهر',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                            fontFamily: 'Amiri',
                          ),
                        ),
                      ),
                      _buildUnpaidByMonthTable(),
                    ] else
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: Text(
                              'لا توجد أقساط غير مسددة',
                              style: TextStyle(fontFamily: 'Amiri'),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
    );
  }

  Widget _totalTile(String label, double value, Color color) => SizedBox(
    width: 200,
    child: Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'Amiri',
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _money(value),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'Amiri',
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildFooterTotal(String value, int flex, Color color) => Expanded(
    flex: flex,
    child: Text(
      value,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Amiri',
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: color,
      ),
    ),
  );
}

// ============================ نماذج البيانات ============================
class _InstallmentPeriod {
  const _InstallmentPeriod(this.year, this.month, this.dueDate);
  final int year;
  final int month;
  final DateTime dueDate;
}

class _InstallmentTotals {
  _InstallmentTotals({required this.year, required this.month});
  final int year;
  final int month;
  double expected = 0;
  double paid = 0;
}

class _UnpaidSummary {
  _UnpaidSummary({required this.year, required this.month});
  final int year;
  final int month;
  double expected = 0;
  double paid = 0;
  int count = 0;
}

class _UnpaidInstallmentRow {
  _UnpaidInstallmentRow({
    required this.customerKey,
    required this.year,
    required this.month,
    required this.expected,
    required this.paid,
  });

  final String customerKey;
  final int year;
  final int month;
  double expected;
  double paid;
  String customerName = 'غير معروف';
  Timestamp customerTimestamp = Timestamp(0, 0);
  double get outstanding => expected - paid;
}
