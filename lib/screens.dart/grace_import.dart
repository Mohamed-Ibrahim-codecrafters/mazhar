// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class GraceImport extends StatefulWidget {
//   const GraceImport({super.key});

//   @override
//   _GraceImportState createState() => _GraceImportState();
// }

// class _GraceImportState extends State<GraceImport> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
//   Map<int, double> yearlyTotals = {};
//   bool isLoading = true;
//   double totalOverall = 0.0;
//   pw.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchPaymentData();
//     _loadArabicFont();
//   }

//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       setState(() => _arabicFont = pw.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   Future<void> generateGracePDF() async {
//     if (_arabicFont == null) return;

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pw.Document(
//         theme: pw.ThemeData.withFont(base: _arabicFont!, bold: _arabicFont!),
//       );

//       pdf.addPage(
//         pw.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           build:
//               (context) => [
//                 pw.Directionality(
//                   textDirection: pw.TextDirection.rtl,
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.center,
//                     children: [
//                       // العنوان الرئيسي
//                       pw.Center(
//                         child: pw.Text(
//                           'الوارد من المهلة',
//                           style: pw.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pw.FontWeight.bold,
//                             color: PdfColors.green,
//                           ),
//                         ),
//                       ),

//                       pw.SizedBox(height: 20),

//                       // الإجمالي الكلي
//                       pw.Center(
//                         child: pw.Text(
//                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
//                           style: pw.TextStyle(
//                             fontSize: 20,
//                             fontWeight: pw.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                         ),
//                       ),

//                       pw.SizedBox(height: 30),

//                       // جدول إجمالي السنوات
//                       pw.Text(
//                         'إجمالي الأعوام',
//                         style: pw.TextStyle(
//                           fontSize: 18,
//                           fontWeight: pw.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),

//                       pw.SizedBox(height: 10),

//                       _buildYearlyTotalsTable(),

//                       pw.SizedBox(height: 30),

//                       // تفاصيل السنوات
//                       ..._buildYearlyDetailsTables(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name:
//             'تقرير_الوارد_من_المهلة_${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pw.Widget _buildYearlyTotalsTable() {
//     return pw.Table(
//       border: pw.TableBorder.all(color: PdfColors.blue800),
//       columnWidths: {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
//       children: [
//         pw.TableRow(
//           decoration: pw.BoxDecoration(color: PdfColors.blue50),
//           children: [
//             _buildPdfHeaderCell('العام', PdfColors.blue800),
//             _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
//           ],
//         ),
//         ...yearlyTotals.entries.map((entry) {
//           return pw.TableRow(
//             children: [
//               _buildPdfDataCell(entry.key.toString(), PdfColors.black),
//               _buildPdfDataCell(
//                 NumberFormat('#,###').format(entry.value),
//                 PdfColors.black,
//               ),
//             ],
//           );
//         }).toList(),
//       ],
//     );
//   }

//   List<pw.Widget> _buildYearlyDetailsTables() {
//     return yearlyMonthlyPayments.entries.map((yearEntry) {
//       return pw.Column(
//         children: [
//           pw.SizedBox(height: 20),

//           // عنوان السنة
//           pw.Container(
//             padding: const pw.EdgeInsets.all(8),
//             decoration: pw.BoxDecoration(
//               color: PdfColors.blue50,
//               border: pw.Border.all(color: PdfColors.blue800),
//             ),
//             child: pw.Row(
//               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//               children: [
//                 pw.Text(
//                   'سنة ${yearEntry.key}',
//                   style: pw.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pw.FontWeight.bold,
//                   ),
//                 ),
//                 pw.Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                   style: pw.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pw.FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // جدول الأشهر
//           pw.Table(
//             border: pw.TableBorder.all(color: PdfColors.grey),
//             columnWidths: {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
//             children: [
//               pw.TableRow(
//                 decoration: pw.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   _buildPdfHeaderCell('الشهر', PdfColors.red),
//                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
//                 ],
//               ),
//               for (int month = 1; month <= 12; month++)
//                 pw.TableRow(
//                   children: [
//                     _buildPdfDataCell(month.toString(), PdfColors.black),
//                     _buildPdfDataCell(
//                       NumberFormat('#,###').format(yearEntry.value[month] ?? 0),
//                       yearEntry.value[month] != null &&
//                               yearEntry.value[month]! > 0
//                           ? PdfColors.green
//                           : PdfColors.black,
//                     ),
//                   ],
//                 ),
//             ],
//           ),
//         ],
//       );
//     }).toList();
//   }

//   pw.Widget _buildPdfHeaderCell(String text, PdfColor color) {
//     return pw.Container(
//       padding: const pw.EdgeInsets.all(8),
//       child: pw.Text(
//         text,
//         style: pw.TextStyle(
//           fontWeight: pw.FontWeight.bold,
//           fontSize: 14,
//           color: color,
//         ),
//         textAlign: pw.TextAlign.center,
//       ),
//     );
//   }

//   pw.Widget _buildPdfDataCell(String text, PdfColor color) {
//     return pw.Container(
//       padding: const pw.EdgeInsets.all(6),
//       child: pw.Text(
//         text,
//         style: pw.TextStyle(
//           fontSize: 12,
//           color: color,
//           fontWeight: pw.FontWeight.bold,
//         ),
//         textAlign: pw.TextAlign.center,
//       ),
//     );
//   }

//   Future<void> _fetchPaymentData() async {
//     try {
//       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//       final Map<int, double> tempYearlyTotals = {};
//       double tempOverallTotal = 0.0;

//       final collections = ['grace_periods', 'ex_grace'];

//       for (final collection in collections) {
//         final customersSnapshot = await _firestore.collection(collection).get();

//         for (final customerDoc in customersSnapshot.docs) {
//           final paymentsSnapshot =
//               await _firestore
//                   .collection(collection)
//                   .doc(customerDoc.id)
//                   .collection('payments')
//                   .where('paid_amount', isGreaterThan: 0)
//                   .get();

//           for (final paymentDoc in paymentsSnapshot.docs) {
//             final paymentData = paymentDoc.data();
//             final dateString = paymentData['month_name'] as String? ?? '';
//             final paymentAmount =
//                 (paymentData['paid_amount'] as num?)?.toDouble() ?? 0.0;

//             try {
//               final parts = dateString.split('/');
//               if (parts.length == 3) {
//                 final day = int.tryParse(parts[0]) ?? 0;
//                 final month = int.tryParse(parts[1]) ?? 0;
//                 final year = int.tryParse(parts[2]) ?? 0;

//                 if (month > 0 && month <= 12 && year > 0) {
//                   if (!tempYearlyMonthlyPayments.containsKey(year)) {
//                     tempYearlyMonthlyPayments[year] = {};
//                     for (int m = 1; m <= 12; m++) {
//                       tempYearlyMonthlyPayments[year]![m] = 0.0;
//                     }
//                     tempYearlyTotals[year] = 0.0;
//                   }

//                   tempYearlyMonthlyPayments[year]![month] =
//                       (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//                       paymentAmount;
//                   tempYearlyTotals[year] =
//                       (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//                   tempOverallTotal += paymentAmount;
//                 }
//               }
//             } catch (e) {
//               print('Error parsing date: $dateString');
//             }
//           }
//         }
//       }

//       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();

//       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
//       final Map<int, double> sortedYearlyTotals = {};

//       for (final year in sortedYears) {
//         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
//         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
//       }

//       setState(() {
//         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//         yearlyTotals = sortedYearlyTotals;
//         totalOverall = tempOverallTotal;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'الوارد من المهلة',
//           style: TextStyle(
//             fontSize: 30,
//             fontWeight: FontWeight.bold,
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//       ),
//       body: Container(
//         padding: const EdgeInsets.all(16),
//         child:
//             isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : Column(
//                   children: [
//                     // بطاقة الإجمالي الكلي
//                     Container(
//                       decoration: BoxDecoration(
//                         border: Border.all(
//                           color: Colors.blue.shade800,
//                           width: 2,
//                         ),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       padding: const EdgeInsets.all(16),
//                       margin: const EdgeInsets.only(bottom: 16),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           const Text(
//                             'الإجمالي الكلي',
//                             style: TextStyle(
//                               fontSize: 20,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                           Text(
//                             NumberFormat('#,###').format(totalOverall),
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     // منطقة المحتوى الرئيسية
//                     Expanded(
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           // جدول إجمالي السنوات (الجانب الأيسر)
//                           Expanded(
//                             flex: 3,
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: Colors.grey.shade400,
//                                   width: 1,
//                                 ),
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: SingleChildScrollView(
//                                 child: DataTable(
//                                   columnSpacing: 20,
//                                   horizontalMargin: 10,
//                                   headingRowHeight: 60,
//                                   dataRowHeight: 50,
//                                   headingTextStyle: const TextStyle(
//                                     fontSize: 16,
//                                     fontFamily: 'Amiri',
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.red,
//                                   ),
//                                   dataTextStyle: const TextStyle(
//                                     fontSize: 16,
//                                     fontFamily: 'Amiri',
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.black,
//                                   ),
//                                   columns: const [
//                                     DataColumn(
//                                       label: Text(
//                                         'العام',
//                                         style: TextStyle(
//                                           fontSize: 16,
//                                           fontFamily: 'Amiri',
//                                         ),
//                                       ),
//                                     ),
//                                     DataColumn(
//                                       label: Text(
//                                         'الإجمالي',
//                                         style: TextStyle(
//                                           fontSize: 16,
//                                           fontFamily: 'Amiri',
//                                         ),
//                                       ),
//                                       numeric: true,
//                                     ),
//                                   ],
//                                   rows:
//                                       yearlyTotals.entries.map((entry) {
//                                         return DataRow(
//                                           cells: [
//                                             DataCell(
//                                               Text(entry.key.toString()),
//                                             ),
//                                             DataCell(
//                                               Text(
//                                                 NumberFormat(
//                                                   '#,###',
//                                                 ).format(entry.value),
//                                               ),
//                                             ),
//                                           ],
//                                         );
//                                       }).toList(),
//                                 ),
//                               ),
//                             ),
//                           ),

//                           const SizedBox(width: 16),

//                           // منطقة الجداول القابلة للتمرير (الجانب الأيمن)
//                           Expanded(
//                             flex: 7,
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: Colors.grey.shade400,
//                                   width: 1,
//                                 ),
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: SingleChildScrollView(
//                                 child: Column(
//                                   children: [
//                                     // جداول السنوات
//                                     ...yearlyMonthlyPayments.entries.map((
//                                       yearEntry,
//                                     ) {
//                                       return Padding(
//                                         padding: const EdgeInsets.only(
//                                           bottom: 16.0,
//                                         ),
//                                         child: Container(
//                                           decoration: BoxDecoration(
//                                             border: Border.all(
//                                               color: Colors.grey.shade300,
//                                               width: 1,
//                                             ),
//                                             borderRadius: BorderRadius.circular(
//                                               8,
//                                             ),
//                                           ),
//                                           child: Column(
//                                             children: [
//                                               // عنوان السنة
//                                               Container(
//                                                 padding: const EdgeInsets.all(
//                                                   8,
//                                                 ),
//                                                 decoration: BoxDecoration(
//                                                   color: Colors.blue.shade50,
//                                                   borderRadius:
//                                                       const BorderRadius.only(
//                                                         topLeft:
//                                                             Radius.circular(8),
//                                                         topRight:
//                                                             Radius.circular(8),
//                                                       ),
//                                                 ),
//                                                 child: Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment
//                                                           .spaceBetween,
//                                                   children: [
//                                                     Text(
//                                                       'سنة ${yearEntry.key}',
//                                                       style: const TextStyle(
//                                                         fontSize: 16,
//                                                         fontFamily: 'Amiri',
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                       ),
//                                                     ),
//                                                     Text(
//                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                                                       style: const TextStyle(
//                                                         fontSize: 16,
//                                                         fontFamily: 'Amiri',
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),

//                                               // جدول البيانات الشهرية
//                                               SingleChildScrollView(
//                                                 scrollDirection:
//                                                     Axis.horizontal,
//                                                 child: DataTable(
//                                                   columnSpacing: 40,
//                                                   horizontalMargin: 10,
//                                                   headingRowHeight: 60,
//                                                   dataRowHeight: 50,
//                                                   headingTextStyle:
//                                                       const TextStyle(
//                                                         fontSize: 16,
//                                                         fontFamily: 'Amiri',
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.red,
//                                                       ),
//                                                   dataTextStyle:
//                                                       const TextStyle(
//                                                         fontSize: 16,
//                                                         fontFamily: 'Amiri',
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.black,
//                                                       ),
//                                                   columns: const [
//                                                     DataColumn(
//                                                       label: Text(
//                                                         'الشهر',
//                                                         style: TextStyle(
//                                                           fontSize: 16,
//                                                           fontFamily: 'Amiri',
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     DataColumn(
//                                                       label: Text(
//                                                         'المبلغ',
//                                                         style: TextStyle(
//                                                           fontSize: 16,
//                                                           fontFamily: 'Amiri',
//                                                         ),
//                                                       ),
//                                                       numeric: true,
//                                                     ),
//                                                   ],
//                                                   rows: [
//                                                     for (
//                                                       int month = 1;
//                                                       month <= 12;
//                                                       month++
//                                                     )
//                                                       DataRow(
//                                                         cells: [
//                                                           DataCell(
//                                                             Text(
//                                                               month.toString(),
//                                                               style: const TextStyle(
//                                                                 fontSize: 16,
//                                                                 fontFamily:
//                                                                     'Amiri',
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .bold,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                           DataCell(
//                                                             Text(
//                                                               NumberFormat(
//                                                                 '#,###',
//                                                               ).format(
//                                                                 yearEntry
//                                                                         .value[month] ??
//                                                                     0,
//                                                               ),
//                                                               style: TextStyle(
//                                                                 fontSize: 16,
//                                                                 fontFamily:
//                                                                     'Amiri',
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .bold,
//                                                                 color:
//                                                                     yearEntry.value[month] !=
//                                                                                 null &&
//                                                                             yearEntry.value[month]! >
//                                                                                 0
//                                                                         ? Colors
//                                                                             .green
//                                                                             .shade900
//                                                                         : Colors
//                                                                             .black,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       );
//                                     }).toList(),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//       ),
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           // FloatingActionButton(
//           //   onPressed: _fetchPaymentData,
//           //   child: const Icon(Icons.refresh, size: 30),
//           //   backgroundColor: Colors.blue.shade800,
//           // ),
//           const SizedBox(height: 10),
//           FloatingActionButton(
//             mini: true,
//             heroTag: 'pdf_button',
//             onPressed: generateGracePDF,
//             child: const Icon(Icons.picture_as_pdf, size: 30),
//             backgroundColor: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class GraceImport extends StatefulWidget {
  const GraceImport({super.key});

  @override
  _GraceImportState createState() => _GraceImportState();
}

class _GraceImportState extends State<GraceImport> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Map<int, Map<int, double>> yearlyMonthlyPayments = {};
  Map<int, double> yearlyTotals = {};
  bool isLoading = true;
  double totalOverall = 0.0;
  pw.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  // ✅ متغيرات البحث
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];
  int? _selectedYear;
  int? _selectedMonth;
  final Map<String, String> _customerNamesCache = {};

  @override
  void initState() {
    super.initState();
    _fetchPaymentData();
    _loadArabicFont();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() => _arabicFont = pw.Font.ttf(fontData));
    } catch (e) {
      debugPrint('Failed to load font: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
    }
  }

  // ============================================================
  // ✅ دوال البحث
  // ============================================================
  Future<void> _openSearchDialog() async {
    if (yearlyTotals.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا توجد بيانات للبحث')));
      return;
    }

    final years = yearlyTotals.keys.toList()..sort();
    int? tempYear = _selectedYear ?? years.last;
    int? tempMonth = _selectedMonth ?? 1;

    final result = await showDialog<Map<String, int>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final availableMonths = <int>[];
            final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
            for (int m = 1; m <= 12; m++) {
              if ((yearMonths[m] ?? 0) > 0) availableMonths.add(m);
            }
            if (availableMonths.isNotEmpty &&
                !availableMonths.contains(tempMonth)) {
              tempMonth = availableMonths.first;
            }

            return AlertDialog(
              title: const Text(
                'بحث عن دفعات شهر',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: tempYear,
                    decoration: const InputDecoration(
                      labelText: 'السنة',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    items:
                        years
                            .map(
                              (y) => DropdownMenuItem(
                                value: y,
                                child: Text(
                                  y.toString(),
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      setDialogState(() {
                        tempYear = v;
                        final newMonths = <int>[];
                        final yMonths = yearlyMonthlyPayments[tempYear] ?? {};
                        for (int m = 1; m <= 12; m++) {
                          if ((yMonths[m] ?? 0) > 0) newMonths.add(m);
                        }
                        tempMonth = newMonths.isNotEmpty ? newMonths.first : 1;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: tempMonth,
                    decoration: const InputDecoration(
                      labelText: 'الشهر',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.date_range),
                    ),
                    items:
                        availableMonths
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  _monthNameAr(m),
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setDialogState(() => tempMonth = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(fontFamily: 'Amiri'),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed:
                      (tempYear != null && tempMonth != null)
                          ? () => Navigator.pop(context, {
                            'year': tempYear!,
                            'month': tempMonth!,
                          })
                          : null,
                  icon: const Icon(Icons.search),
                  label: const Text(
                    'بحث',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontWeight: FontWeight.bold,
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
        );
      },
    );

    if (result == null) return;
    setState(() {
      _selectedYear = result['year'];
      _selectedMonth = result['month'];
    });
    await _searchMonthPayments(result['year']!, result['month']!);
  }

  // Future<void> _searchMonthPayments(int year, int month) async {
  //   setState(() {
  //     _isSearching = true;
  //     _searchResults = [];
  //   });

  //   try {
  //     final paddedMonthName = '${month.toString().padLeft(2, '0')}/$year';
  //     final normalMonthName = '$month/$year';

  //     debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

  //     final snapshots = await Future.wait([
  //       _firestore
  //           .collectionGroup('payments')
  //           .where('month_name', isEqualTo: paddedMonthName)
  //           .get(),
  //       _firestore
  //           .collectionGroup('payments')
  //           .where('month_name', isEqualTo: normalMonthName)
  //           .get(),
  //     ]);

  //     final allDocs = <QueryDocumentSnapshot>[
  //       ...snapshots[0].docs,
  //       ...snapshots[1].docs,
  //     ];

  //     debugPrint('📦 نتائج خام: ${allDocs.length}');

  //     final Set<String> uniqueCustomerKeys = {};
  //     final List<Map<String, dynamic>> rawPayments = [];

  //     for (final paymentDoc in allDocs) {
  //       final pathSegments = paymentDoc.reference.path.split('/');
  //       if (pathSegments.length < 4) continue;

  //       final parentCollection = pathSegments[0];
  //       if (parentCollection != 'grace_periods' &&
  //           parentCollection != 'ex_grace') {
  //         continue;
  //       }

  //       final customerId = pathSegments[1];
  //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

  //       final paymentAmount =
  //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
  //       final paidAmount =
  //           (paymentData['paid_amount'] as num?)?.toDouble() ?? 0.0;

  //       if (paidAmount <= 0) continue;

  //       final monthName = paymentData['month_name'] as String? ?? '-';
  //       final customerKey = '$parentCollection/$customerId';
  //       uniqueCustomerKeys.add(customerKey);

  //       rawPayments.add({
  //         'customer_key': customerKey,
  //         'payment_amount': paymentAmount,
  //         'paid_amount': paidAmount,
  //         'month_name': monthName,
  //       });
  //     }

  //     debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
  //     debugPrint('✅ عملاء: ${uniqueCustomerKeys.length}');

  //     // جلب الأسماء بالتوازي
  //     final customerKeysList = uniqueCustomerKeys.toList();
  //     final keysToFetch =
  //         customerKeysList
  //             .where((key) => !_customerNamesCache.containsKey(key))
  //             .toList();

  //     if (keysToFetch.isNotEmpty) {
  //       debugPrint('📦 جلب ${keysToFetch.length} اسم');
  //       final customerDocs = await Future.wait(
  //         keysToFetch.map((key) {
  //           final parts = key.split('/');
  //           return _firestore.collection(parts[0]).doc(parts[1]).get();
  //         }),
  //       );

  //       for (int i = 0; i < keysToFetch.length; i++) {
  //         final doc = customerDocs[i];
  //         if (doc.exists) {
  //           final name = (doc.data()?['customer_name'] as String?)?.trim();
  //           _customerNamesCache[keysToFetch[i]] =
  //               (name != null && name.isNotEmpty) ? name : 'غير معروف';
  //         } else {
  //           _customerNamesCache[keysToFetch[i]] = 'غير معروف';
  //         }
  //       }
  //     }

  //     final results =
  //         rawPayments.map((raw) {
  //           return {
  //             'customer_name':
  //                 _customerNamesCache[raw['customer_key']] ?? 'غير معروف',
  //             'payment_amount': raw['payment_amount'],
  //             'paid_amount': raw['paid_amount'],
  //             'month_name': raw['month_name'],
  //           };
  //         }).toList();

  //     results.sort((a, b) {
  //       final na = (a['customer_name'] as String).toLowerCase();
  //       final nb = (b['customer_name'] as String).toLowerCase();
  //       return na.compareTo(nb);
  //     });

  //     if (!mounted) return;
  //     setState(() {
  //       _searchResults = results;
  //       _isSearching = false;
  //     });

  //     if (results.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('لا توجد دفعات لشهر ${_monthNameAr(month)} $year'),
  //         ),
  //       );
  //     } else {
  //       debugPrint('🎉 تم العثور على ${results.length} دفعة');
  //     }
  //   } catch (e, stackTrace) {
  //     debugPrint('❌ خطأ: $e');
  //     debugPrint('📍 Stack: $stackTrace');
  //     if (!mounted) return;
  //     setState(() => _isSearching = false);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
  //   }
  // }
  Future<void> _searchMonthPayments(int year, int month) async {
    setState(() {
      _isSearching = true;
      _searchResults = [];
    });

    try {
      // اجلب الدفعات المسددة فقط؛ لا تنفذ طلبات صفحات غير مستخدمة.
      final snapshot =
          await _firestore
              .collectionGroup('payments')
              .where('paid_amount', isGreaterThan: 0)
              .get();

      final Set<String> uniqueCustomerKeys = {};
      final List<Map<String, dynamic>> rawPayments = [];

      for (final paymentDoc in snapshot.docs) {
        final pathSegments = paymentDoc.reference.path.split('/');
        if (pathSegments.length < 4) continue;

        final parentCollection = pathSegments[0];
        if (parentCollection != 'grace_periods' &&
            parentCollection != 'ex_grace') {
          continue;
        }

        final data = paymentDoc.data() as Map<String, dynamic>;
        final monthName = data['month_name'] as String? ?? '';
        final parsed = _parseMonthYearInline(monthName);
        if (parsed == null || parsed[0] != year || parsed[1] != month) {
          continue;
        }

        final paidAmount = (data['paid_amount'] as num?)?.toDouble() ?? 0.0;
        if (paidAmount <= 0) continue;

        final customerKey = '$parentCollection/${pathSegments[1]}';
        uniqueCustomerKeys.add(customerKey);
        rawPayments.add({
          'customer_key': customerKey,
          'payment_amount': (data['payment_amount'] as num?)?.toDouble() ?? 0.0,
          'paid_amount': paidAmount,
          'month_name': monthName,
        });
      }

      final keysToFetch =
          uniqueCustomerKeys
              .where((key) => !_customerNamesCache.containsKey(key))
              .toList();
      if (keysToFetch.isNotEmpty) {
        final customerDocs = await Future.wait(
          keysToFetch.map((key) {
            final parts = key.split('/');
            return _firestore.collection(parts[0]).doc(parts[1]).get();
          }),
        );

        for (int i = 0; i < keysToFetch.length; i++) {
          final doc = customerDocs[i];
          final name = (doc.data()?['customer_name'] as String?)?.trim();
          _customerNamesCache[keysToFetch[i]] =
              doc.exists && name != null && name.isNotEmpty
                  ? name
                  : 'غير معروف';
        }
      }

      final results =
          rawPayments
              .map(
                (raw) => <String, dynamic>{
                  'customer_name':
                      _customerNamesCache[raw['customer_key']] ?? 'غير معروف',
                  'payment_amount': raw['payment_amount'],
                  'paid_amount': raw['paid_amount'],
                  'month_name': raw['month_name'],
                },
              )
              .toList();

      results.sort(
        (a, b) => (a['customer_name'] as String).toLowerCase().compareTo(
          (b['customer_name'] as String).toLowerCase(),
        ),
      );

      if (!mounted) return;
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });

      if (results.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('لا توجد دفعات لشهر ${_monthNameAr(month)} $year'),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ: $e');
      debugPrint('📍 Stack: $stackTrace');
      if (!mounted) return;
      setState(() => _isSearching = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    }
  }

  // ✅ دالة مساعدة صغيرة لتحليل التاريخ (inline)
  List<int>? _parseMonthYearInline(String dateStr) {
    if (dateStr.isEmpty) return null;

    final normalized = dateStr.replaceAll(RegExp(r'[.\-]'), '/');
    final parts = normalized.split('/');

    try {
      if (parts.length == 2) {
        final p1 = int.tryParse(parts[0].trim()) ?? 0;
        final p2 = int.tryParse(parts[1].trim()) ?? 0;
        if (p1 > 0 && p1 <= 12) {
          final year = p2 < 100 ? 2000 + p2 : p2;
          return [year, p1];
        }
      }

      if (parts.length == 3) {
        final p1 = int.tryParse(parts[0].trim()) ?? 0;
        final p2 = int.tryParse(parts[1].trim()) ?? 0;
        final p3 = int.tryParse(parts[2].trim()) ?? 0;

        if (p1 > 31) {
          if (p2 > 0 && p2 <= 12) return [p1, p2];
        } else {
          if (p2 > 0 && p2 <= 12 && p3 > 0) {
            final year = p3 < 100 ? 2000 + p3 : p3;
            return [year, p2];
          }
        }
      }
    } catch (_) {}

    return null;
  }

  String _monthNameAr(int month) {
    const names = [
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
    return (month >= 1 && month <= 12) ? names[month - 1] : month.toString();
  }

  // ============================================================
  // ✅ قسم عرض نتائج البحث
  // ============================================================
  Widget _buildSearchResultsSection() {
    final totalPaidAmount = _searchResults.fold<double>(
      0.0,
      (sum, item) => sum + (item['paid_amount'] as double),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.green.shade700, width: 2),
        borderRadius: BorderRadius.circular(8),
        color: Colors.green.shade50,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'نتائج البحث: ${_monthNameAr(_selectedMonth!)} $_selectedYear',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Amiri',
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _searchResults = [];
                      _selectedYear = null;
                      _selectedMonth = null;
                    });
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.green.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'عدد الدفعات: ${_searchResults.length}',
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'إجمالي المسدد: ${NumberFormat('#,###').format(totalPaidAmount)}',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.green.shade900,
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: SingleChildScrollView(
              child: SizedBox(
                width: double.infinity,
                child: DataTable(
                  columnSpacing: 20,
                  horizontalMargin: 12,
                  headingRowHeight: 55,
                  dataRowHeight: 45,
                  headingRowColor: WidgetStateProperty.all(
                    Colors.green.shade100,
                  ),
                  columns: const [
                    DataColumn(
                      label: Text(
                        'م',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'اسم العميل',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'مبلغ الدفعة',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue,
                        ),
                      ),
                      numeric: true,
                    ),
                    DataColumn(
                      label: Text(
                        'المسدد',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                      numeric: true,
                    ),
                    DataColumn(
                      label: Text(
                        'شهر السداد',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                  ],
                  rows: List.generate(_searchResults.length, (index) {
                    final item = _searchResults[index];
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            '${index + 1}',
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            item['customer_name'] as String,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            NumberFormat(
                              '#,###',
                            ).format(item['payment_amount'] as double),
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            NumberFormat(
                              '#,###',
                            ).format(item['paid_amount'] as double),
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade900,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            item['month_name'] as String,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade900,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PDF (زي ما هو)
  // ============================================================
  Future<void> generateGracePDF() async {
    if (_arabicFont == null) return;

    setState(() => _isGeneratingPdf = true);

    try {
      final pdf = pw.Document(
        theme: pw.ThemeData.withFont(base: _arabicFont!, bold: _arabicFont!),
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build:
              (context) => [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Center(
                        child: pw.Text(
                          'الوارد من المهلة',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 20),
                      pw.Center(
                        child: pw.Text(
                          'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
                          style: pw.TextStyle(
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 30),
                      pw.Text(
                        'إجمالي الأعوام',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      _buildYearlyTotalsTable(),
                      pw.SizedBox(height: 30),
                      ..._buildYearlyDetailsTables(),
                    ],
                  ),
                ),
              ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name:
            'تقرير_الوارد_من_المهلة_${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  pw.Widget _buildYearlyTotalsTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.blue800),
      columnWidths: {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blue50),
          children: [
            _buildPdfHeaderCell('العام', PdfColors.blue800),
            _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
          ],
        ),
        ...yearlyTotals.entries.map((entry) {
          return pw.TableRow(
            children: [
              _buildPdfDataCell(entry.key.toString(), PdfColors.black),
              _buildPdfDataCell(
                NumberFormat('#,###').format(entry.value),
                PdfColors.black,
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  List<pw.Widget> _buildYearlyDetailsTables() {
    return yearlyMonthlyPayments.entries.map((yearEntry) {
      return pw.Column(
        children: [
          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue50,
              border: pw.Border.all(color: PdfColors.blue800),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'سنة ${yearEntry.key}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            columnWidths: {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildPdfHeaderCell('الشهر', PdfColors.red),
                  _buildPdfHeaderCell('المبلغ', PdfColors.green),
                ],
              ),
              for (int month = 1; month <= 12; month++)
                pw.TableRow(
                  children: [
                    _buildPdfDataCell(month.toString(), PdfColors.black),
                    _buildPdfDataCell(
                      NumberFormat('#,###').format(yearEntry.value[month] ?? 0),
                      yearEntry.value[month] != null &&
                              yearEntry.value[month]! > 0
                          ? PdfColors.green
                          : PdfColors.black,
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
    }).toList();
  }

  pw.Widget _buildPdfHeaderCell(String text, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 14,
          color: color,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _buildPdfDataCell(String text, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: pw.FontWeight.bold,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  // ============================================================
  // جلب البيانات (زي ما هو)
  // ============================================================
  Future<void> _fetchPaymentData() async {
    try {
      final tempYearlyMonthlyPayments = <int, Map<int, double>>{};
      final tempYearlyTotals = <int, double>{};
      double tempOverallTotal = 0.0;

      // استعلام واحد بدلاً من طلب payments لكل عميل بالتتابع.
      final paymentsSnapshot =
          await _firestore
              .collectionGroup('payments')
              .where('paid_amount', isGreaterThan: 0)
              .get();

      for (final paymentDoc in paymentsSnapshot.docs) {
        final pathSegments = paymentDoc.reference.path.split('/');
        if (pathSegments.length < 4) continue;

        final parentCollection = pathSegments[0];
        if (parentCollection != 'grace_periods' &&
            parentCollection != 'ex_grace') {
          continue;
        }

        final paymentData = paymentDoc.data() as Map<String, dynamic>;
        final dateString = paymentData['month_name'] as String? ?? '';
        final parsed = _parseMonthYearInline(dateString);
        if (parsed == null) continue;

        final year = parsed[0];
        final month = parsed[1];
        if (month < 1 || month > 12 || year < 1) continue;

        final paymentAmount =
            (paymentData['paid_amount'] as num?)?.toDouble() ?? 0.0;
        if (!tempYearlyMonthlyPayments.containsKey(year)) {
          tempYearlyMonthlyPayments[year] = {
            for (int m = 1; m <= 12; m++) m: 0.0,
          };
          tempYearlyTotals[year] = 0.0;
        }

        tempYearlyMonthlyPayments[year]![month] =
            (tempYearlyMonthlyPayments[year]![month] ?? 0.0) + paymentAmount;
        tempYearlyTotals[year] =
            (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
        tempOverallTotal += paymentAmount;
      }

      final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
      final sortedYearlyMonthlyPayments = <int, Map<int, double>>{};
      final sortedYearlyTotals = <int, double>{};
      for (final year in sortedYears) {
        sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
        sortedYearlyTotals[year] = tempYearlyTotals[year]!;
      }

      if (!mounted) return;
      setState(() {
        yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
        yearlyTotals = sortedYearlyTotals;
        totalOverall = tempOverallTotal;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('❌ خطأ أثناء جلب بيانات المهلة: $e');
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
    }
  }

  // ============================================================
  // واجهة المستخدم
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الوارد من المهلة',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        // ✅ زر البحث
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white, size: 28),
            tooltip: 'بحث عن دفعات شهر',
            onPressed: _openSearchDialog,
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  children: [
                    // بطاقة الإجمالي الكلي
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.blue.shade800,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الإجمالي الكلي',
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'Amiri',
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            NumberFormat('#,###').format(totalOverall),
                            style: const TextStyle(
                              fontSize: 18,
                              fontFamily: 'Amiri',
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✅ قسم نتائج البحث
                    if (_isSearching)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      )
                    else if (_searchResults.isNotEmpty)
                      _buildSearchResultsSection(),

                    // منطقة المحتوى الرئيسية
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // جدول إجمالي السنوات
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: SingleChildScrollView(
                                child: DataTable(
                                  columnSpacing: 20,
                                  horizontalMargin: 10,
                                  headingRowHeight: 60,
                                  dataRowHeight: 50,
                                  headingTextStyle: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Amiri',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                  dataTextStyle: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Amiri',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  columns: const [
                                    DataColumn(
                                      label: Text(
                                        'العام',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: 'Amiri',
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'الإجمالي',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: 'Amiri',
                                        ),
                                      ),
                                      numeric: true,
                                    ),
                                  ],
                                  rows:
                                      yearlyTotals.entries.map((entry) {
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              Text(entry.key.toString()),
                                            ),
                                            DataCell(
                                              Text(
                                                NumberFormat(
                                                  '#,###',
                                                ).format(entry.value),
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // منطقة جداول الشهور
                          Expanded(
                            flex: 7,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    ...yearlyMonthlyPayments.entries.map((
                                      yearEntry,
                                    ) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 16.0,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey.shade300,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                        topLeft:
                                                            Radius.circular(8),
                                                        topRight:
                                                            Radius.circular(8),
                                                      ),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'سنة ${yearEntry.key}',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontFamily: 'Amiri',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontFamily: 'Amiri',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SingleChildScrollView(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                child: DataTable(
                                                  columnSpacing: 40,
                                                  horizontalMargin: 10,
                                                  headingRowHeight: 60,
                                                  dataRowHeight: 50,
                                                  headingTextStyle:
                                                      const TextStyle(
                                                        fontSize: 16,
                                                        fontFamily: 'Amiri',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                  dataTextStyle:
                                                      const TextStyle(
                                                        fontSize: 16,
                                                        fontFamily: 'Amiri',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black,
                                                      ),
                                                  columns: const [
                                                    DataColumn(
                                                      label: Text(
                                                        'الشهر',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontFamily: 'Amiri',
                                                        ),
                                                      ),
                                                    ),
                                                    DataColumn(
                                                      label: Text(
                                                        'المبلغ',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontFamily: 'Amiri',
                                                        ),
                                                      ),
                                                      numeric: true,
                                                    ),
                                                  ],
                                                  rows: [
                                                    for (
                                                      int month = 1;
                                                      month <= 12;
                                                      month++
                                                    )
                                                      DataRow(
                                                        cells: [
                                                          DataCell(
                                                            Text(
                                                              month.toString(),
                                                              style: const TextStyle(
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                          ),
                                                          DataCell(
                                                            Text(
                                                              NumberFormat(
                                                                '#,###',
                                                              ).format(
                                                                yearEntry
                                                                        .value[month] ??
                                                                    0,
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color:
                                                                    yearEntry.value[month] !=
                                                                                null &&
                                                                            yearEntry.value[month]! >
                                                                                0
                                                                        ? Colors
                                                                            .green
                                                                            .shade900
                                                                        : Colors
                                                                            .black,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const SizedBox(height: 10),
          FloatingActionButton(
            mini: true,
            heroTag: 'pdf_button',
            onPressed: generateGracePDF,
            child: const Icon(Icons.picture_as_pdf, size: 30),
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }
}
