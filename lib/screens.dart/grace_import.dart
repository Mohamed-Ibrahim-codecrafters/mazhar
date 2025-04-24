// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';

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

//   @override
//   void initState() {
//     super.initState();
//     _fetchPaymentData();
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

//             // تحويل التاريخ من dd/MM/yyyy إلى شهر وسنة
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

//       // ترتيب السنوات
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
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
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
//                               fontSize: 25,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                           Text(
//                             NumberFormat('#,###').format(totalOverall),
//                             style: const TextStyle(
//                               fontSize: 30,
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
//                         crossAxisAlignment: CrossAxisAlignment.start,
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
//                                     fontSize: 25,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.red,
//                                   ),
//                                   dataTextStyle: const TextStyle(
//                                     fontSize: 25,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.black,
//                                   ),
//                                   columns: const [
//                                     DataColumn(label: Text('العام')),
//                                     DataColumn(
//                                       label: Text('الإجمالي'),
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
//                                                         fontSize: 20,
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                       ),
//                                                     ),
//                                                     Text(
//                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                                                       style: const TextStyle(
//                                                         fontSize: 18,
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
//                                                         fontSize: 25,
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.red,
//                                                       ),
//                                                   dataTextStyle:
//                                                       const TextStyle(
//                                                         fontSize: 25,
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.black,
//                                                       ),
//                                                   columns: const [
//                                                     DataColumn(
//                                                       label: Text('الشهر'),
//                                                     ),
//                                                     DataColumn(
//                                                       label: Text('المبلغ'),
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
//                                                                 fontSize: 25,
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
//                                                                 fontSize: 25,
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
//       floatingActionButton: FloatingActionButton(
//         onPressed: _fetchPaymentData,
//         child: const Icon(Icons.refresh, size: 30),
//         backgroundColor: Colors.blue.shade800,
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
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // العنوان الرئيسي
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

                      // الإجمالي الكلي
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

                      // جدول إجمالي السنوات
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

                      // تفاصيل السنوات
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

          // عنوان السنة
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

          // جدول الأشهر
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

  Future<void> _fetchPaymentData() async {
    try {
      final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
      final Map<int, double> tempYearlyTotals = {};
      double tempOverallTotal = 0.0;

      final collections = ['grace_periods', 'ex_grace'];

      for (final collection in collections) {
        final customersSnapshot = await _firestore.collection(collection).get();

        for (final customerDoc in customersSnapshot.docs) {
          final paymentsSnapshot =
              await _firestore
                  .collection(collection)
                  .doc(customerDoc.id)
                  .collection('payments')
                  .where('paid_amount', isGreaterThan: 0)
                  .get();

          for (final paymentDoc in paymentsSnapshot.docs) {
            final paymentData = paymentDoc.data();
            final dateString = paymentData['month_name'] as String? ?? '';
            final paymentAmount =
                (paymentData['paid_amount'] as num?)?.toDouble() ?? 0.0;

            try {
              final parts = dateString.split('/');
              if (parts.length == 3) {
                final day = int.tryParse(parts[0]) ?? 0;
                final month = int.tryParse(parts[1]) ?? 0;
                final year = int.tryParse(parts[2]) ?? 0;

                if (month > 0 && month <= 12 && year > 0) {
                  if (!tempYearlyMonthlyPayments.containsKey(year)) {
                    tempYearlyMonthlyPayments[year] = {};
                    for (int m = 1; m <= 12; m++) {
                      tempYearlyMonthlyPayments[year]![m] = 0.0;
                    }
                    tempYearlyTotals[year] = 0.0;
                  }

                  tempYearlyMonthlyPayments[year]![month] =
                      (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
                      paymentAmount;
                  tempYearlyTotals[year] =
                      (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
                  tempOverallTotal += paymentAmount;
                }
              }
            } catch (e) {
              print('Error parsing date: $dateString');
            }
          }
        }
      }

      final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();

      final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
      final Map<int, double> sortedYearlyTotals = {};

      for (final year in sortedYears) {
        sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
        sortedYearlyTotals[year] = tempYearlyTotals[year]!;
      }

      setState(() {
        yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
        yearlyTotals = sortedYearlyTotals;
        totalOverall = tempOverallTotal;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الوارد من المهلة',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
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
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            NumberFormat('#,###').format(totalOverall),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // منطقة المحتوى الرئيسية
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // جدول إجمالي السنوات (الجانب الأيسر)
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
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                  dataTextStyle: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  columns: const [
                                    DataColumn(label: Text('العام')),
                                    DataColumn(
                                      label: Text('الإجمالي'),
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

                          // منطقة الجداول القابلة للتمرير (الجانب الأيمن)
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
                                    // جداول السنوات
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
                                              // عنوان السنة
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
                                                        fontSize: 20,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // جدول البيانات الشهرية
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
                                                        fontSize: 25,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                  dataTextStyle:
                                                      const TextStyle(
                                                        fontSize: 25,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black,
                                                      ),
                                                  columns: const [
                                                    DataColumn(
                                                      label: Text('الشهر'),
                                                    ),
                                                    DataColumn(
                                                      label: Text('المبلغ'),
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
                                                                fontSize: 25,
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
                                                                fontSize: 25,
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
          FloatingActionButton(
            onPressed: _fetchPaymentData,
            child: const Icon(Icons.refresh, size: 30),
            backgroundColor: Colors.blue.shade800,
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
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
