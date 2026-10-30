// // import 'package:file_picker/file_picker.dart';
// // import 'package:flutter/material.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:pdf/pdf.dart';
// // // import 'package:pdf/widgets.dart' as pdfLib;
// // // import 'package:printing/printing.dart';
// // // import 'package:flutter/services.dart';

// // // class InstallmentImport extends StatefulWidget {
// // //   const InstallmentImport({super.key});

// // //   @override
// // //   _InstallmentImportState createState() => _InstallmentImportState();
// // // }

// // // class _InstallmentImportState extends State<InstallmentImport> {
// // //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// // //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// // //   Map<int, double> yearlyTotals = {};
// // //   bool isLoading = true;
// // //   double totalOverall = 0.0;
// // //   pdfLib.Font? _arabicFont;
// // //   bool _isGeneratingPdf = false;
// // //   Future? _fetchDataFuture;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _fetchDataFuture = _fetchPaymentData();
// // //     _loadArabicFont();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _fetchDataFuture?.ignore();
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadArabicFont() async {
// // //     try {
// // //       final fontData = await rootBundle.load(
// // //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// // //       );
// // //       if (!mounted) return;
// // //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// // //     } catch (e) {
// // //       debugPrint('Failed to load font: $e');
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// // //     }
// // //   }

// // //   Future<void> generateInstallmentPDF() async {
// // //     if (_arabicFont == null) {
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// // //       return;
// // //     }

// // //     if (!mounted) return;
// // //     setState(() => _isGeneratingPdf = true);

// // //     try {
// // //       final pdf = pdfLib.Document(
// // //         theme: pdfLib.ThemeData.withFont(
// // //           base: _arabicFont!,
// // //           bold: _arabicFont!,
// // //         ),
// // //       );

// // //       pdf.addPage(
// // //         pdfLib.MultiPage(
// // //           pageFormat: PdfPageFormat.a4,
// // //           build:
// // //               (context) => [
// // //                 pdfLib.Directionality(
// // //                   textDirection: pdfLib.TextDirection.rtl,
// // //                   child: pdfLib.Column(
// // //                     children: [
// // //                       pdfLib.Center(
// // //                         child: pdfLib.Text(
// // //                           'الوارد من الاقساط',
// // //                           style: pdfLib.TextStyle(
// // //                             fontSize: 24,
// // //                             fontWeight: pdfLib.FontWeight.bold,
// // //                             color: PdfColors.green,
// // //                           ),
// // //                         ),
// // //                       ),
// // //                       pdfLib.SizedBox(height: 20),
// // //                       pdfLib.Center(
// // //                         child: pdfLib.Text(
// // //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// // //                           style: pdfLib.TextStyle(
// // //                             fontSize: 20,
// // //                             fontWeight: pdfLib.FontWeight.bold,
// // //                             color: PdfColors.black,
// // //                           ),
// // //                         ),
// // //                       ),
// // //                       pdfLib.SizedBox(height: 30),
// // //                       pdfLib.Text(
// // //                         'اجمالي الأعوام',
// // //                         style: pdfLib.TextStyle(
// // //                           fontSize: 18,
// // //                           fontWeight: pdfLib.FontWeight.bold,
// // //                           color: PdfColors.blue800,
// // //                         ),
// // //                       ),
// // //                       pdfLib.SizedBox(height: 10),
// // //                       _buildYearlyTotalsTablePdf(),
// // //                       pdfLib.SizedBox(height: 30),
// // //                       ..._buildYearlyDetailsTablesPdf(),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ],
// // //         ),
// // //       );

// // //       await Printing.layoutPdf(
// // //         onLayout: (PdfPageFormat format) async => pdf.save(),
// // //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// // //       );
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// // //     } finally {
// // //       if (!mounted) return;
// // //       setState(() => _isGeneratingPdf = false);
// // //     }
// // //   }

// // //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// // //     return pdfLib.Container(
// // //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// // //       child: pdfLib.Table(
// // //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// // //         columnWidths: {
// // //           0: pdfLib.FlexColumnWidth(2),
// // //           1: pdfLib.FlexColumnWidth(3),
// // //         },
// // //         children: [
// // //           pdfLib.TableRow(
// // //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// // //             children: [
// // //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// // //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// // //             ],
// // //           ),
// // //           ...yearlyTotals.entries.map((entry) {
// // //             return pdfLib.TableRow(
// // //               children: [
// // //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// // //                 _buildPdfDataCell(
// // //                   NumberFormat('#,###').format(entry.value),
// // //                   PdfColors.black,
// // //                 ),
// // //               ],
// // //             );
// // //           }).toList(),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// // //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// // //       return pdfLib.Column(
// // //         children: [
// // //           pdfLib.SizedBox(height: 20),
// // //           pdfLib.Container(
// // //             padding: const pdfLib.EdgeInsets.all(8),
// // //             decoration: pdfLib.BoxDecoration(
// // //               color: PdfColors.blue50,
// // //               border: pdfLib.Border.all(color: PdfColors.blue800),
// // //             ),
// // //             child: pdfLib.Row(
// // //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// // //               children: [
// // //                 pdfLib.Text(
// // //                   'سنة ${yearEntry.key}',
// // //                   style: pdfLib.TextStyle(
// // //                     fontSize: 16,
// // //                     fontWeight: pdfLib.FontWeight.bold,
// // //                   ),
// // //                 ),
// // //                 pdfLib.Text(
// // //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// // //                   style: pdfLib.TextStyle(
// // //                     fontSize: 16,
// // //                     fontWeight: pdfLib.FontWeight.bold,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           pdfLib.Table(
// // //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// // //             columnWidths: {
// // //               0: pdfLib.FlexColumnWidth(2),
// // //               1: pdfLib.FlexColumnWidth(3),
// // //             },
// // //             children: [
// // //               pdfLib.TableRow(
// // //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// // //                 children: [
// // //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// // //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// // //                 ],
// // //               ),
// // //               ...yearEntry.value.entries.map((monthEntry) {
// // //                 return pdfLib.TableRow(
// // //                   children: [
// // //                     _buildPdfDataCell(
// // //                       monthEntry.key.toString(),
// // //                       PdfColors.purple900,
// // //                     ),
// // //                     _buildPdfDataCell(
// // //                       NumberFormat('#,###').format(monthEntry.value),
// // //                       PdfColors.green900,
// // //                     ),
// // //                   ],
// // //                 );
// // //               }).toList(),
// // //             ],
// // //           ),
// // //         ],
// // //       );
// // //     }).toList();
// // //   }

// // //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// // //     return pdfLib.Container(
// // //       padding: const pdfLib.EdgeInsets.all(8),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(
// // //           fontWeight: pdfLib.FontWeight.bold,
// // //           fontSize: 14,
// // //           color: color,
// // //         ),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// // //     return pdfLib.Container(
// // //       padding: const pdfLib.EdgeInsets.all(6),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(
// // //           fontSize: 12,
// // //           color: color,
// // //           fontWeight: pdfLib.FontWeight.bold,
// // //         ),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _fetchPaymentData() async {
// // //     try {
// // //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// // //       final Map<int, double> tempYearlyTotals = {};
// // //       double tempOverallTotal = 0.0;

// // //       final collections = ['installments', 'ex_installments'];

// // //       for (final collection in collections) {
// // //         final customersSnapshot = await _firestore.collection(collection).get();

// // //         for (final customerDoc in customersSnapshot.docs) {
// // //           final paymentsSnapshot =
// // //               await _firestore
// // //                   .collection(collection)
// // //                   .doc(customerDoc.id)
// // //                   .collection('payments')
// // //                   .where('payment_amount', isGreaterThan: 0)
// // //                   .get();

// // //           for (final paymentDoc in paymentsSnapshot.docs) {
// // //             final paymentData = paymentDoc.data();
// // //             final monthName = paymentData['month_name'] as String? ?? '';
// // //             final paymentAmount =
// // //                 (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// // //             final parts = monthName.split('/');
// // //             if (parts.length == 2) {
// // //               final month = int.tryParse(parts[0]) ?? 0;
// // //               final year = int.tryParse(parts[1]) ?? 0;

// // //               if (month > 0 && month <= 12 && year > 0) {
// // //                 if (!tempYearlyMonthlyPayments.containsKey(year)) {
// // //                   tempYearlyMonthlyPayments[year] = {};
// // //                   for (int m = 1; m <= 12; m++) {
// // //                     tempYearlyMonthlyPayments[year]![m] = 0.0;
// // //                   }
// // //                   tempYearlyTotals[year] = 0.0;
// // //                 }

// // //                 tempYearlyMonthlyPayments[year]![month] =
// // //                     (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// // //                     paymentAmount;
// // //                 tempYearlyTotals[year] =
// // //                     (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// // //                 tempOverallTotal += paymentAmount;
// // //               }
// // //             }
// // //           }
// // //         }
// // //       }

// // //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// // //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// // //       final Map<int, double> sortedYearlyTotals = {};

// // //       for (final year in sortedYears) {
// // //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// // //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// // //       }

// // //       if (!mounted) return;

// // //       setState(() {
// // //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// // //         yearlyTotals = sortedYearlyTotals;
// // //         totalOverall = tempOverallTotal;
// // //         isLoading = false;
// // //       });
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       setState(() => isLoading = false);
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: const Text(
// // //           'الوارد من الأقساط',
// // //           style: TextStyle(
// // //             fontSize: 30,
// // //             fontWeight: FontWeight.bold,
// // //             color: Colors.yellow,
// // //             fontFamily: 'Amiri',
// // //           ),
// // //         ),
// // //         backgroundColor: Colors.blue.shade800,
// // //         centerTitle: true,
// // //       ),
// // //       body: Container(
// // //         padding: const EdgeInsets.all(16),
// // //         child:
// // //             isLoading
// // //                 ? const Center(child: CircularProgressIndicator())
// // //                 : Column(
// // //                   children: [
// // //                     Container(
// // //                       decoration: BoxDecoration(
// // //                         border: Border.all(
// // //                           color: Colors.blue.shade800,
// // //                           width: 2,
// // //                         ),
// // //                         borderRadius: BorderRadius.circular(8),
// // //                       ),
// // //                       padding: const EdgeInsets.all(16),
// // //                       margin: const EdgeInsets.only(bottom: 16),
// // //                       child: Row(
// // //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                         children: [
// // //                           const Text(
// // //                             'الإجمالي الكلي',
// // //                             style: TextStyle(
// // //                               fontSize: 16,
// // //                               fontFamily: 'Amiri',
// // //                               fontWeight: FontWeight.bold,
// // //                               color: Colors.blue,
// // //                             ),
// // //                           ),
// // //                           Text(
// // //                             NumberFormat('#,###').format(totalOverall),
// // //                             style: const TextStyle(
// // //                               fontSize: 16,
// // //                               fontFamily: 'Amiri',
// // //                               fontWeight: FontWeight.bold,
// // //                               color: Colors.blue,
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                     Expanded(
// // //                       child: Row(
// // //                         crossAxisAlignment: CrossAxisAlignment.center,
// // //                         children: [
// // //                           Expanded(
// // //                             flex: 3,
// // //                             child: Container(
// // //                               decoration: BoxDecoration(
// // //                                 border: Border.all(
// // //                                   color: Colors.grey.shade400,
// // //                                   width: 1,
// // //                                 ),
// // //                                 borderRadius: BorderRadius.circular(8),
// // //                               ),
// // //                               child: SingleChildScrollView(
// // //                                 child: DataTable(
// // //                                   columnSpacing: 20,
// // //                                   horizontalMargin: 10,
// // //                                   headingRowHeight: 60,
// // //                                   dataRowHeight: 50,
// // //                                   headingTextStyle: const TextStyle(
// // //                                     fontSize: 25,
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color: Colors.red,
// // //                                   ),
// // //                                   dataTextStyle: const TextStyle(
// // //                                     fontSize: 16,
// // //                                     fontFamily: 'Amiri',
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color: Colors.black,
// // //                                   ),
// // //                                   columns: const [
// // //                                     DataColumn(
// // //                                       label: Text(
// // //                                         'العام',
// // //                                         style: TextStyle(
// // //                                           fontSize: 18,
// // //                                           fontFamily: 'Amiri',
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                     DataColumn(
// // //                                       label: Text(
// // //                                         'الإجمالي',
// // //                                         style: TextStyle(
// // //                                           fontSize: 18,
// // //                                           color: Colors.green,
// // //                                           fontFamily: 'Amiri',
// // //                                         ),
// // //                                       ),
// // //                                       numeric: true,
// // //                                     ),
// // //                                   ],
// // //                                   rows:
// // //                                       yearlyTotals.entries.map((entry) {
// // //                                         return DataRow(
// // //                                           cells: [
// // //                                             DataCell(
// // //                                               Text(
// // //                                                 entry.key.toString(),
// // //                                                 style: TextStyle(
// // //                                                   fontSize: 16,
// // //                                                   fontFamily: 'Amiri',
// // //                                                 ),
// // //                                               ),
// // //                                             ),
// // //                                             DataCell(
// // //                                               Text(
// // //                                                 NumberFormat(
// // //                                                   '#,###',
// // //                                                 ).format(entry.value),
// // //                                                 style: TextStyle(
// // //                                                   fontSize: 16,
// // //                                                   fontFamily: 'Amiri',
// // //                                                 ),
// // //                                               ),
// // //                                             ),
// // //                                           ],
// // //                                         );
// // //                                       }).toList(),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                           const SizedBox(width: 16),
// // //                           Expanded(
// // //                             flex: 7,
// // //                             child: Container(
// // //                               decoration: BoxDecoration(
// // //                                 border: Border.all(
// // //                                   color: Colors.grey.shade400,
// // //                                   width: 1,
// // //                                 ),
// // //                                 borderRadius: BorderRadius.circular(8),
// // //                               ),
// // //                               child: SingleChildScrollView(
// // //                                 child: Column(
// // //                                   children: [
// // //                                     ...yearlyMonthlyPayments.entries.map((
// // //                                       yearEntry,
// // //                                     ) {
// // //                                       return Padding(
// // //                                         padding: const EdgeInsets.only(
// // //                                           bottom: 16.0,
// // //                                         ),
// // //                                         child: Container(
// // //                                           decoration: BoxDecoration(
// // //                                             border: Border.all(
// // //                                               color: Colors.grey.shade300,
// // //                                               width: 1,
// // //                                             ),
// // //                                             borderRadius: BorderRadius.circular(
// // //                                               8,
// // //                                             ),
// // //                                           ),
// // //                                           child: Column(
// // //                                             children: [
// // //                                               Container(
// // //                                                 padding: const EdgeInsets.all(
// // //                                                   8,
// // //                                                 ),
// // //                                                 decoration: BoxDecoration(
// // //                                                   color: Colors.blue.shade50,
// // //                                                   borderRadius:
// // //                                                       const BorderRadius.only(
// // //                                                         topLeft:
// // //                                                             Radius.circular(8),
// // //                                                         topRight:
// // //                                                             Radius.circular(8),
// // //                                                       ),
// // //                                                 ),
// // //                                                 child: Row(
// // //                                                   mainAxisAlignment:
// // //                                                       MainAxisAlignment
// // //                                                           .spaceBetween,
// // //                                                   children: [
// // //                                                     Text(
// // //                                                       'سنة ${yearEntry.key}',
// // //                                                       style: const TextStyle(
// // //                                                         fontSize: 16,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         fontWeight:
// // //                                                             FontWeight.bold,
// // //                                                       ),
// // //                                                     ),
// // //                                                     Text(
// // //                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// // //                                                       style: const TextStyle(
// // //                                                         fontSize: 16,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         fontWeight:
// // //                                                             FontWeight.bold,
// // //                                                       ),
// // //                                                     ),
// // //                                                   ],
// // //                                                 ),
// // //                                               ),
// // //                                               SingleChildScrollView(
// // //                                                 scrollDirection:
// // //                                                     Axis.horizontal,
// // //                                                 child: DataTable(
// // //                                                   columnSpacing: 100,
// // //                                                   horizontalMargin: 10,
// // //                                                   headingRowHeight: 100,
// // //                                                   dataRowHeight: 40,
// // //                                                   headingTextStyle:
// // //                                                       const TextStyle(
// // //                                                         fontSize: 20,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         fontWeight:
// // //                                                             FontWeight.bold,
// // //                                                         color: Colors.red,
// // //                                                       ),
// // //                                                   dataTextStyle:
// // //                                                       const TextStyle(
// // //                                                         fontSize: 20,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         color: Colors.green,
// // //                                                       ),
// // //                                                   columns: const [
// // //                                                     DataColumn(
// // //                                                       label: Text(
// // //                                                         'الشهر',
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           fontFamily: 'Amiri',
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                           color: Colors.red,
// // //                                                         ),
// // //                                                       ),
// // //                                                     ),
// // //                                                     DataColumn(
// // //                                                       label: Text(
// // //                                                         'المبلغ',
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           fontFamily: 'Amiri',
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                           color: Colors.green,
// // //                                                         ),
// // //                                                       ),
// // //                                                       numeric: true,
// // //                                                     ),
// // //                                                   ],
// // //                                                   rows:
// // //                                                       yearEntry.value.entries.map((
// // //                                                         monthEntry,
// // //                                                       ) {
// // //                                                         return DataRow(
// // //                                                           cells: [
// // //                                                             DataCell(
// // //                                                               Text(
// // //                                                                 monthEntry.key
// // //                                                                     .toString(),
// // //                                                                 style: TextStyle(
// // //                                                                   fontSize: 16,
// // //                                                                   fontFamily:
// // //                                                                       'Amiri',
// // //                                                                   fontWeight:
// // //                                                                       FontWeight
// // //                                                                           .bold,
// // //                                                                   color:
// // //                                                                       Colors
// // //                                                                           .purple
// // //                                                                           .shade900,
// // //                                                                 ),
// // //                                                               ),
// // //                                                             ),
// // //                                                             DataCell(
// // //                                                               Text(
// // //                                                                 NumberFormat(
// // //                                                                   '#,###',
// // //                                                                 ).format(
// // //                                                                   monthEntry
// // //                                                                       .value,
// // //                                                                 ),
// // //                                                                 style: TextStyle(
// // //                                                                   fontSize: 16,
// // //                                                                   fontFamily:
// // //                                                                       'Amiri',
// // //                                                                   fontWeight:
// // //                                                                       FontWeight
// // //                                                                           .bold,
// // //                                                                   color:
// // //                                                                       Colors
// // //                                                                           .green
// // //                                                                           .shade900,
// // //                                                                 ),
// // //                                                               ),
// // //                                                             ),
// // //                                                           ],
// // //                                                         );
// // //                                                       }).toList(),
// // //                                                 ),
// // //                                               ),
// // //                                             ],
// // //                                           ),
// // //                                         ),
// // //                                       );
// // //                                     }).toList(),
// // //                                   ],
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //       ),
// // //       floatingActionButton: Column(
// // //         mainAxisAlignment: MainAxisAlignment.end,
// // //         children: [
// // //           // FloatingActionButton(mini: true,
// // //           //   onPressed: _fetchPaymentData,
// // //           //   child: const Icon(Icons.refresh, size: 30),
// // //           //   backgroundColor: Colors.blue.shade800,
// // //           // ),
// // //           // const SizedBox(height: 10),
// // //           FloatingActionButton(
// // //             mini: true,
// // //             heroTag: 'pdf_button',
// // //             onPressed: generateInstallmentPDF,
// // //             child: const Icon(Icons.picture_as_pdf, size: 30),
// // //             backgroundColor: Colors.red,
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class InstallmentImport extends StatefulWidget {
// //   const InstallmentImport({super.key});

// //   @override
// //   _InstallmentImportState createState() => _InstallmentImportState();
// // }

// // class _InstallmentImportState extends State<InstallmentImport> {
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

// //   // بيانات الصفحة الرئيسية
// //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// //   Map<int, double> yearlyTotals = {};
// //   bool isLoading = true;
// //   double totalOverall = 0.0;

// //   // الخط العربي
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;

// //   // البحث
// //   bool _isSearching = false;
// //   List<Map<String, dynamic>> _searchResults = [];
// //   int? _selectedYear;
// //   int? _selectedMonth;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchPaymentData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     super.dispose();
// //   }

// //   // ============================ الخط العربي ============================
// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       if (!mounted) return;
// //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// //     }
// //   }

// //   // // ============================ جلب البيانات الرئيسية ============================
// //   // Future<void> _fetchPaymentData() async {
// //   //   try {
// //   //     final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //   //     final Map<int, double> tempYearlyTotals = {};
// //   //     double tempOverallTotal = 0.0;

// //   //     // ✅ استعلام واحد يجيب كل المدفوعات من كل الفروع
// //   //     final paymentsSnapshot =
// //   //         await _firestore
// //   //             .collectionGroup('payments')
// //   //             .where('payment_amount', isGreaterThan: 0)
// //   //             .get();

// //   //     debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

// //   //     for (final paymentDoc in paymentsSnapshot.docs) {
// //   //       // التأكد من أن المستند ينتمي للمجموعات المطلوبة فقط
// //   //       final pathSegments = paymentDoc.reference.path.split('/');
// //   //       if (pathSegments.length < 4) continue;

// //   //       final parentCollection = pathSegments[pathSegments.length - 3];
// //   //       if (parentCollection != 'installments' &&
// //   //           parentCollection != 'ex_installments') {
// //   //         continue;
// //   //       }

// //   //       final paymentData = paymentDoc.data();
// //   //       final monthName = paymentData['month_name'] as String? ?? '';
// //   //       final paymentAmount =
// //   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //   //       final parts = monthName.split('/');
// //   //       if (parts.length == 2) {
// //   //         final month = int.tryParse(parts[0]) ?? 0;
// //   //         final year = int.tryParse(parts[1]) ?? 0;

// //   //         if (month > 0 && month <= 12 && year > 0) {
// //   //           if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //   //             tempYearlyMonthlyPayments[year] = {};
// //   //             for (int m = 1; m <= 12; m++) {
// //   //               tempYearlyMonthlyPayments[year]![m] = 0.0;
// //   //             }
// //   //             tempYearlyTotals[year] = 0.0;
// //   //           }

// //   //           tempYearlyMonthlyPayments[year]![month] =
// //   //               (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //   //               paymentAmount;
// //   //           tempYearlyTotals[year] =
// //   //               (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //   //           tempOverallTotal += paymentAmount;
// //   //         }
// //   //       }
// //   //     }

// //   //     final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //   //     final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //   //     final Map<int, double> sortedYearlyTotals = {};

// //   //     for (final year in sortedYears) {
// //   //       sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //   //       sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //   //     }

// //   //     if (!mounted) return;

// //   //     setState(() {
// //   //       yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //   //       yearlyTotals = sortedYearlyTotals;
// //   //       totalOverall = tempOverallTotal;
// //   //       isLoading = false;
// //   //     });
// //   //   } catch (e) {
// //   //     if (!mounted) return;
// //   //     setState(() => isLoading = false);
// //   //     ScaffoldMessenger.of(
// //   //       context,
// //   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //   //   }
// //   // }
// //   Future<void> _fetchPaymentData() async {
// //     try {
// //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //       final Map<int, double> tempYearlyTotals = {};
// //       double tempOverallTotal = 0.0;

// //       final paymentsSnapshot =
// //           await _firestore
// //               .collectionGroup('payments')
// //               .where('payment_amount', isGreaterThan: 0)
// //               .get();

// //       debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

// //       for (final paymentDoc in paymentsSnapshot.docs) {
// //         final pathSegments = paymentDoc.reference.path.split('/');
// //         if (pathSegments.length < 4) continue;

// //         // ✅ التصحيح هنا: اسم المجموعة الأصلي موجود في [0]
// //         final parentCollection = pathSegments[0];
// //         if (parentCollection != 'installments' &&
// //             parentCollection != 'ex_installments') {
// //           continue;
// //         }

// //         final paymentData = paymentDoc.data();
// //         final monthName = paymentData['month_name'] as String? ?? '';
// //         final paymentAmount =
// //             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //         final parts = monthName.split('/');
// //         if (parts.length == 2) {
// //           final month = int.tryParse(parts[0]) ?? 0;
// //           final year = int.tryParse(parts[1]) ?? 0;

// //           if (month > 0 && month <= 12 && year > 0) {
// //             if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //               tempYearlyMonthlyPayments[year] = {};
// //               for (int m = 1; m <= 12; m++) {
// //                 tempYearlyMonthlyPayments[year]![m] = 0.0;
// //               }
// //               tempYearlyTotals[year] = 0.0;
// //             }

// //             tempYearlyMonthlyPayments[year]![month] =
// //                 (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //                 paymentAmount;
// //             tempYearlyTotals[year] =
// //                 (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //             tempOverallTotal += paymentAmount;
// //           }
// //         }
// //       }

// //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //       final Map<int, double> sortedYearlyTotals = {};

// //       for (final year in sortedYears) {
// //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //       }

// //       if (!mounted) return;

// //       setState(() {
// //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //         yearlyTotals = sortedYearlyTotals;
// //         totalOverall = tempOverallTotal;
// //         isLoading = false;
// //       });
// //     } catch (e) {
// //       debugPrint('❌ خطأ: $e');
// //       if (!mounted) return;
// //       setState(() => isLoading = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //     }
// //   }

// //   // ============================ البحث بالشهر ============================
// //   Future<void> _openSearchDialog() async {
// //     // لو مفيش سنوات، اعرض رسالة
// //     if (yearlyTotals.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('لا توجد بيانات للبحث فيها')),
// //       );
// //       return;
// //     }

// //     final years = yearlyTotals.keys.toList()..sort();

// //     int? tempYear = _selectedYear ?? years.last;
// //     int? tempMonth = _selectedMonth ?? 1;

// //     final result = await showDialog<Map<String, int>>(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setDialogState) {
// //             // الشهور المتاحة للسنة المختارة (اللي فيها مبالغ > 0)
// //             final availableMonths = <int>[];
// //             final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
// //             for (int m = 1; m <= 12; m++) {
// //               if ((yearMonths[m] ?? 0) > 0) {
// //                 availableMonths.add(m);
// //               }
// //             }

// //             // لو الشهر الحالي مش متاح، اختر أول شهر متاح
// //             if (availableMonths.isNotEmpty &&
// //                 !availableMonths.contains(tempMonth)) {
// //               tempMonth = availableMonths.first;
// //             }

// //             return AlertDialog(
// //               title: const Text(
// //                 'بحث عن مدفوعات شهر',
// //                 style: TextStyle(
// //                   fontFamily: 'Amiri',
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //               content: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   // اختيار السنة
// //                   DropdownButtonFormField<int>(
// //                     value: tempYear,
// //                     decoration: const InputDecoration(
// //                       labelText: 'السنة',
// //                       border: OutlineInputBorder(),
// //                       prefixIcon: Icon(Icons.calendar_today),
// //                     ),
// //                     items:
// //                         years
// //                             .map(
// //                               (y) => DropdownMenuItem(
// //                                 value: y,
// //                                 child: Text(
// //                                   y.toString(),
// //                                   style: const TextStyle(fontFamily: 'Amiri'),
// //                                 ),
// //                               ),
// //                             )
// //                             .toList(),
// //                     onChanged: (value) {
// //                       setDialogState(() {
// //                         tempYear = value;
// //                         // إعادة تعيين الشهر لأول شهر متاح
// //                         final newMonths = <int>[];
// //                         final yMonths = yearlyMonthlyPayments[tempYear] ?? {};
// //                         for (int m = 1; m <= 12; m++) {
// //                           if ((yMonths[m] ?? 0) > 0) newMonths.add(m);
// //                         }
// //                         tempMonth = newMonths.isNotEmpty ? newMonths.first : 1;
// //                       });
// //                     },
// //                   ),
// //                   const SizedBox(height: 16),
// //                   // اختيار الشهر
// //                   DropdownButtonFormField<int>(
// //                     value: tempMonth,
// //                     decoration: const InputDecoration(
// //                       labelText: 'الشهر',
// //                       border: OutlineInputBorder(),
// //                       prefixIcon: Icon(Icons.date_range),
// //                     ),
// //                     items:
// //                         availableMonths
// //                             .map(
// //                               (m) => DropdownMenuItem(
// //                                 value: m,
// //                                 child: Text(
// //                                   _monthNameAr(m),
// //                                   style: const TextStyle(fontFamily: 'Amiri'),
// //                                 ),
// //                               ),
// //                             )
// //                             .toList(),
// //                     onChanged: (value) {
// //                       setDialogState(() => tempMonth = value);
// //                     },
// //                   ),
// //                 ],
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context),
// //                   child: const Text(
// //                     'إلغاء',
// //                     style: TextStyle(fontFamily: 'Amiri'),
// //                   ),
// //                 ),
// //                 ElevatedButton.icon(
// //                   onPressed:
// //                       (tempYear != null && tempMonth != null)
// //                           ? () => Navigator.pop(context, {
// //                             'year': tempYear!,
// //                             'month': tempMonth!,
// //                           })
// //                           : null,
// //                   icon: const Icon(Icons.search),
// //                   label: const Text(
// //                     'بحث',
// //                     style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
// //                   ),
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: Colors.blue.shade800,
// //                   ),
// //                 ),
// //               ],
// //             );
// //           },
// //         );
// //       },
// //     );

// //     if (result == null) return;

// //     setState(() {
// //       _selectedYear = result['year'];
// //       _selectedMonth = result['month'];
// //     });

// //     await _searchMonthPayments(result['year']!, result['month']!);
// //   }

// //   // Future<void> _searchMonthPayments(int year, int month) async {
// //   //   setState(() {
// //   //     _isSearching = true;
// //   //     _searchResults = [];
// //   //   });

// //   //   try {
// //   //     // ✅ نبحث عن الصيغتين المحتملتين
// //   //     final paddedMonthName =
// //   //         '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
// //   //     final normalMonthName = '$month/$year'; // 7/2018

// //   //     debugPrint('🔍 نبحث عن: "$paddedMonthName" و "$normalMonthName"');

// //   //     // ✅ استعلامين بالتوازي (أسرع من التسلسل)
// //   //     final snapshots = await Future.wait([
// //   //       _firestore
// //   //           .collectionGroup('payments')
// //   //           .where('month_name', isEqualTo: paddedMonthName)
// //   //           .where('payment_amount', isGreaterThan: 0)
// //   //           .get(),
// //   //       _firestore
// //   //           .collectionGroup('payments')
// //   //           .where('month_name', isEqualTo: normalMonthName)
// //   //           .where('payment_amount', isGreaterThan: 0)
// //   //           .get(),
// //   //     ]);

// //   //     // ✅ دمج النتائج
// //   //     final allDocs = <QueryDocumentSnapshot>[
// //   //       ...snapshots[0].docs,
// //   //       ...snapshots[1].docs,
// //   //     ];

// //   //     debugPrint('✅ نتائج البحث: ${allDocs.length}');

// //   //     final List<Map<String, dynamic>> results = [];

// //   //     for (final paymentDoc in allDocs) {
// //   //       final pathSegments = paymentDoc.reference.path.split('/');
// //   //       if (pathSegments.length < 4) continue;

// //   //       // ✅ التصحيح: اسم المجموعة الأصلي في [0]
// //   //       final parentCollection = pathSegments[0];
// //   //       if (parentCollection != 'installments' &&
// //   //           parentCollection != 'ex_installments') {
// //   //         continue;
// //   //       }

// //   //       // ✅ التصحيح: customerId في [1]
// //   //       final customerId = pathSegments[1];

// //   //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

// //   //       // ✅ نستخدم amount_paid (المبلغ المدفوع فعلاً)
// //   //       final amountPaid =
// //   //           (paymentData['amount_paid'] as num?)?.toDouble() ??
// //   //           (paymentData['payment_amount'] as num?)?.toDouble() ??
// //   //           0.0;

// //   //       final paymentDate = paymentData['payment_date'];

// //   //       // ✅ جلب اسم العميل
// //   //       String customerName = 'غير معروف';
// //   //       try {
// //   //         final customerDoc =
// //   //             await _firestore
// //   //                 .collection(parentCollection)
// //   //                 .doc(customerId)
// //   //                 .get();

// //   //         if (customerDoc.exists) {
// //   //           final cData = customerDoc.data();
// //   //           final name = cData?['customer_name'] as String?;
// //   //           if (name != null && name.trim().isNotEmpty) {
// //   //             customerName = name.trim();
// //   //           }
// //   //         }
// //   //       } catch (e) {
// //   //         debugPrint('⚠️ خطأ في جلب اسم العميل: $e');
// //   //       }

// //   //       // ✅ تحويل التاريخ (يدعم Timestamp و String)
// //   //       String dateStr = '-';
// //   //       DateTime? dateObj;
// //   //       if (paymentDate is Timestamp) {
// //   //         dateObj = paymentDate.toDate();
// //   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
// //   //         try {
// //   //           dateObj = DateTime.parse(paymentDate);
// //   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //         } catch (_) {
// //   //           dateStr = paymentDate;
// //   //         }
// //   //       }

// //   //       results.add({
// //   //         'customer_name': customerName,
// //   //         'amount_paid': amountPaid,
// //   //         'payment_date_str': dateStr,
// //   //         'payment_date_obj': dateObj,
// //   //         'customer_id': customerId,
// //   //         'source': parentCollection,
// //   //       });
// //   //     }

// //   //     // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
// //   //     results.sort((a, b) {
// //   //       final da = a['payment_date_obj'] as DateTime?;
// //   //       final db = b['payment_date_obj'] as DateTime?;
// //   //       if (da == null && db == null) return 0;
// //   //       if (da == null) return 1;
// //   //       if (db == null) return -1;
// //   //       return da.compareTo(db);
// //   //     });

// //   //     if (!mounted) return;
// //   //     setState(() {
// //   //       _searchResults = results;
// //   //       _isSearching = false;
// //   //     });

// //   //     if (results.isEmpty) {
// //   //       ScaffoldMessenger.of(context).showSnackBar(
// //   //         SnackBar(
// //   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
// //   //         ),
// //   //       );
// //   //     }
// //   //   } catch (e) {
// //   //     debugPrint('❌ خطأ في البحث: $e');
// //   //     if (!mounted) return;
// //   //     setState(() => _isSearching = false);
// //   //     ScaffoldMessenger.of(
// //   //       context,
// //   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
// //   //   }
// //   // }
// //   Future<void> _searchMonthPayments(int year, int month) async {
// //     setState(() {
// //       _isSearching = true;
// //       _searchResults = [];
// //     });

// //     try {
// //       // ✅ الصيغتين المحتملتين للشهر
// //       final paddedMonthName =
// //           '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
// //       final normalMonthName = '$month/$year'; // 7/2018

// //       debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

// //       // ✅ استعلامين بالتوازي
// //       final snapshots = await Future.wait([
// //         _firestore
// //             .collectionGroup('payments')
// //             .where('month_name', isEqualTo: paddedMonthName)
// //             .get(),
// //         _firestore
// //             .collectionGroup('payments')
// //             .where('month_name', isEqualTo: normalMonthName)
// //             .get(),
// //       ]);

// //       final allDocs = <QueryDocumentSnapshot>[
// //         ...snapshots[0].docs,
// //         ...snapshots[1].docs,
// //       ];

// //       debugPrint('✅ نتائج البحث الخام: ${allDocs.length}');

// //       // ============================================================
// //       // ✅ الخطوة 1: جمع الـ customerIds الفريدة + raw payments
// //       // ============================================================
// //       final Set<String> uniqueCustomerKeys = {};
// //       final List<Map<String, dynamic>> rawPayments = [];

// //       for (final paymentDoc in allDocs) {
// //         final pathSegments = paymentDoc.reference.path.split('/');
// //         if (pathSegments.length < 4) continue;

// //         final parentCollection = pathSegments[0];
// //         if (parentCollection != 'installments' &&
// //             parentCollection != 'ex_installments') {
// //           continue;
// //         }

// //         final customerId = pathSegments[1];
// //         final paymentData = paymentDoc.data() as Map<String, dynamic>;

// //         // ✅ تصحيح: نستخدم payment_amount مش amount_paid
// //         final paymentAmount =
// //             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //         // فلترة المدفوعات اللي مبلغها <= 0
// //         if (paymentAmount <= 0) continue;

// //         final customerKey = '$parentCollection/$customerId';
// //         uniqueCustomerKeys.add(customerKey);

// //         rawPayments.add({
// //           'customer_key': customerKey,
// //           'customer_id': customerId,
// //           'parent_collection': parentCollection,
// //           'payment_amount': paymentAmount,
// //           'payment_date': paymentData['payment_date'],
// //         });
// //       }

// //       debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
// //       debugPrint('✅ عملاء فريدين: ${uniqueCustomerKeys.length}');

// //       // ============================================================
// //       // ✅ الخطوة 2: جيب كل أسماء العملاء بالتوازي
// //       // ============================================================
// //       final customerKeysList = uniqueCustomerKeys.toList();

// //       final customerDocs = await Future.wait(
// //         customerKeysList.map((key) {
// //           final parts = key.split('/');
// //           return _firestore.collection(parts[0]).doc(parts[1]).get();
// //         }),
// //       );

// //       // ابني Map للأسماء
// //       final Map<String, String> customerNamesMap = {};
// //       for (int i = 0; i < customerKeysList.length; i++) {
// //         final doc = customerDocs[i];
// //         if (doc.exists) {
// //           final name = (doc.data()?['customer_name'] as String?)?.trim();
// //           customerNamesMap[customerKeysList[i]] =
// //               (name != null && name.isNotEmpty) ? name : 'غير معروف';
// //         } else {
// //           customerNamesMap[customerKeysList[i]] = 'غير معروف';
// //         }
// //       }

// //       // ============================================================
// //       // ✅ الخطوة 3: ابني النتائج النهائية
// //       // ============================================================
// //       final List<Map<String, dynamic>> results = [];

// //       for (final raw in rawPayments) {
// //         final paymentDate = raw['payment_date'];

// //         String dateStr = '-';
// //         DateTime? dateObj;
// //         if (paymentDate is Timestamp) {
// //           dateObj = paymentDate.toDate();
// //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //         } else if (paymentDate is String && paymentDate.isNotEmpty) {
// //           try {
// //             dateObj = DateTime.parse(paymentDate);
// //             dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //           } catch (_) {
// //             dateStr = paymentDate;
// //           }
// //         }

// //         results.add({
// //           'customer_name': customerNamesMap[raw['customer_key']] ?? 'غير معروف',
// //           'amount_paid': raw['payment_amount'], // ✅ الاسم هنا للعرض فقط
// //           'payment_date_str': dateStr,
// //           'payment_date_obj': dateObj,
// //         });
// //       }

// //       // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
// //       results.sort((a, b) {
// //         final da = a['payment_date_obj'] as DateTime?;
// //         final db = b['payment_date_obj'] as DateTime?;
// //         if (da == null && db == null) return 0;
// //         if (da == null) return 1;
// //         if (db == null) return -1;
// //         return da.compareTo(db);
// //       });

// //       if (!mounted) return;
// //       setState(() {
// //         _searchResults = results;
// //         _isSearching = false;
// //       });

// //       if (results.isEmpty) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
// //           ),
// //         );
// //       } else {
// //         debugPrint('🎉 تم العثور على ${results.length} مدفوعة');
// //       }
// //     } catch (e) {
// //       debugPrint('❌ خطأ في البحث: $e');
// //       if (!mounted) return;
// //       setState(() => _isSearching = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
// //     }
// //   }
// //   // Future<void> _searchMonthPayments(int year, int month) async {
// //   //   setState(() {
// //   //     _isSearching = true;
// //   //     _searchResults = [];
// //   //   });

// //   //   try {
// //   //     final monthName = '$month/$year';

// //   //     // ✅ استعلام Collection Group مع فلترة بالشهر
// //   //     final paymentsSnapshot =
// //   //         await _firestore
// //   //             .collectionGroup('payments')
// //   //             .where('month_name', isEqualTo: monthName)
// //   //             .where('payment_amount', isGreaterThan: 0)
// //   //             .orderBy('payment_amount')
// //   //             .orderBy('payment_date', descending: false)
// //   //             .get();

// //   //     debugPrint('✅ نتائج البحث: ${paymentsSnapshot.docs.length}');

// //   //     final List<Map<String, dynamic>> results = [];

// //   //     for (final paymentDoc in paymentsSnapshot.docs) {
// //   //       final pathSegments = paymentDoc.reference.path.split('/');
// //   //       if (pathSegments.length < 4) continue;

// //   //       // final parentCollection = pathSegments[pathSegments.length - 3];
// //   //       final parentCollection = pathSegments[0];
// //   //       if (parentCollection != 'installments' &&
// //   //           parentCollection != 'ex_installments') {
// //   //         continue;
// //   //       }

// //   //       // customerId موجود في المسار: collection/{customerId}/payments/{paymentId}
// //   //       final customerId = pathSegments[pathSegments.length - 2];

// //   //       final paymentData = paymentDoc.data();
// //   //       final paymentAmount =
// //   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
// //   //       final paymentDate = paymentData['payment_date'];

// //   //       // جلب اسم العميل
// //   //       String customerName = 'غير معروف';
// //   //       try {
// //   //         final customerDoc =
// //   //             await _firestore
// //   //                 .collection(parentCollection)
// //   //                 .doc(customerId)
// //   //                 .get();

// //   //         if (customerDoc.exists) {
// //   //           final cData = customerDoc.data();
// //   //           customerName =
// //   //               (cData?['customer_name'] as String?)?.trim().isNotEmpty == true
// //   //                   ? cData!['customer_name'] as String
// //   //                   : 'غير معروف';
// //   //         }
// //   //       } catch (e) {
// //   //         debugPrint('خطأ في جلب اسم العميل: $e');
// //   //       }

// //   //       // تحويل التاريخ
// //   //       String dateStr = '-';
// //   //       DateTime? dateObj;
// //   //       if (paymentDate is Timestamp) {
// //   //         dateObj = paymentDate.toDate();
// //   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
// //   //         try {
// //   //           dateObj = DateTime.parse(paymentDate);
// //   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //         } catch (_) {
// //   //           dateStr = paymentDate;
// //   //         }
// //   //       }

// //   //       results.add({
// //   //         'customer_name': customerName,
// //   //         'amount_paid': paymentAmount,
// //   //         'payment_date_str': dateStr,
// //   //         'payment_date_obj': dateObj,
// //   //         'customer_id': customerId,
// //   //         'source': parentCollection,
// //   //       });
// //   //     }

// //   //     // ترتيب حسب التاريخ (من الأقدم للأحدث) - في حالة payment_date مش موجود
// //   //     results.sort((a, b) {
// //   //       final da = a['payment_date_obj'] as DateTime?;
// //   //       final db = b['payment_date_obj'] as DateTime?;
// //   //       if (da == null && db == null) return 0;
// //   //       if (da == null) return 1;
// //   //       if (db == null) return -1;
// //   //       return da.compareTo(db);
// //   //     });

// //   //     if (!mounted) return;
// //   //     setState(() {
// //   //       _searchResults = results;
// //   //       _isSearching = false;
// //   //     });

// //   //     if (results.isEmpty) {
// //   //       ScaffoldMessenger.of(context).showSnackBar(
// //   //         SnackBar(
// //   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
// //   //         ),
// //   //       );
// //   //     }
// //   //   } catch (e) {
// //   //     debugPrint('❌ خطأ في البحث: $e');
// //   //     if (!mounted) return;
// //   //     setState(() => _isSearching = false);
// //   //     ScaffoldMessenger.of(
// //   //       context,
// //   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
// //   //   }
// //   // }

// //   String _monthNameAr(int month) {
// //     const names = [
// //       'يناير',
// //       'فبراير',
// //       'مارس',
// //       'أبريل',
// //       'مايو',
// //       'يونيو',
// //       'يوليو',
// //       'أغسطس',
// //       'سبتمبر',
// //       'أكتوبر',
// //       'نوفمبر',
// //       'ديسمبر',
// //     ];
// //     if (month >= 1 && month <= 12) return names[month - 1];
// //     return month.toString();
// //   }

// //   // ============================ PDF الجدول ============================
// //   Future<void> _generateSearchResultsPDF() async {
// //     debugPrint('🚀 بدء إنشاء PDF...');

// //     // ✅ التحقق 1: الخط العربي
// //     if (_arabicFont == null) {
// //       debugPrint('❌ الخط العربي غير محمل');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
// //           backgroundColor: Colors.orange,
// //         ),
// //       );
// //       await _loadArabicFont();
// //       if (_arabicFont == null) return;
// //     }

// //     // ✅ التحقق 2: وجود نتائج
// //     if (_searchResults.isEmpty) {
// //       debugPrint('❌ لا توجد نتائج');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('لا توجد نتائج لتصديرها'),
// //           backgroundColor: Colors.orange,
// //         ),
// //       );
// //       return;
// //     }

// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //         // maxPages: 1000,
// //       );

// //       final totalAmount = _searchResults.fold<double>(
// //         0.0,
// //         (sum, item) => sum + (item['amount_paid'] as double),
// //       );

// //       // ✅ تقسيم النتائج على صفحات
// //       const int rowsPerPage = 25;
// //       final int totalPages = (_searchResults.length / rowsPerPage).ceil();

// //       debugPrint('📄 عدد النتائج: ${_searchResults.length}');
// //       debugPrint('📄 عدد الصفحات المتوقعة: $totalPages');

// //       for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
// //         final startIndex = pageIndex * rowsPerPage;
// //         final endIndex = (startIndex + rowsPerPage).clamp(
// //           0,
// //           _searchResults.length,
// //         );
// //         final pageRows = _searchResults.sublist(startIndex, endIndex);

// //         pdf.addPage(
// //           pdfLib.Page(
// //             pageFormat: PdfPageFormat.a4,
// //             margin: const pdfLib.EdgeInsets.all(32),
// //             build: (context) {
// //               return pdfLib.Directionality(
// //                 textDirection: pdfLib.TextDirection.rtl,
// //                 child: pdfLib.Column(
// //                   crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
// //                   children: [
// //                     // ===== رأس الصفحة =====
// //                     pdfLib.Center(
// //                       child: pdfLib.Text(
// //                         'تقرير مدفوعات شهر ${_monthNameAr(_selectedMonth!)} $_selectedYear',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 20,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                     ),
// //                     pdfLib.SizedBox(height: 8),
// //                     pdfLib.Center(
// //                       child: pdfLib.Text(
// //                         'صفحة ${pageIndex + 1} من $totalPages',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 11,
// //                           color: PdfColors.grey700,
// //                         ),
// //                       ),
// //                     ),
// //                     pdfLib.SizedBox(height: 12),

// //                     // ===== ملخص في الصفحة الأولى =====
// //                     if (pageIndex == 0) ...[
// //                       pdfLib.Container(
// //                         padding: const pdfLib.EdgeInsets.all(10),
// //                         decoration: pdfLib.BoxDecoration(
// //                           color: PdfColors.green50,
// //                           border: pdfLib.Border.all(color: PdfColors.green),
// //                         ),
// //                         child: pdfLib.Row(
// //                           mainAxisAlignment:
// //                               pdfLib.MainAxisAlignment.spaceBetween,
// //                           children: [
// //                             pdfLib.Text(
// //                               'عدد المدفوعات: ${_searchResults.length}',
// //                               style: pdfLib.TextStyle(
// //                                 fontSize: 13,
// //                                 fontWeight: pdfLib.FontWeight.bold,
// //                               ),
// //                             ),
// //                             pdfLib.Text(
// //                               'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
// //                               style: pdfLib.TextStyle(
// //                                 fontSize: 13,
// //                                 fontWeight: pdfLib.FontWeight.bold,
// //                                 color: PdfColors.green900,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 12),
// //                     ],

// //                     // ===== الجدول =====
// //                     pdfLib.Expanded(
// //                       child: pdfLib.Table(
// //                         border: pdfLib.TableBorder.all(
// //                           color: PdfColors.grey700,
// //                         ),
// //                         columnWidths: {
// //                           0: pdfLib.FlexColumnWidth(1),
// //                           1: pdfLib.FlexColumnWidth(4),
// //                           2: pdfLib.FlexColumnWidth(2),
// //                           3: pdfLib.FlexColumnWidth(2.5),
// //                         },
// //                         children: [
// //                           pdfLib.TableRow(
// //                             decoration: pdfLib.BoxDecoration(
// //                               color: PdfColors.blue100,
// //                             ),
// //                             children: [
// //                               _pdfHeaderCell('م'),
// //                               _pdfHeaderCell('اسم العميل'),
// //                               _pdfHeaderCell('المبلغ'),
// //                               _pdfHeaderCell('تاريخ السداد'),
// //                             ],
// //                           ),
// //                           ...List.generate(pageRows.length, (i) {
// //                             final item = pageRows[i];
// //                             final globalIndex = startIndex + i + 1;
// //                             return pdfLib.TableRow(
// //                               children: [
// //                                 _pdfDataCell('$globalIndex', PdfColors.black),
// //                                 _pdfDataCell(
// //                                   item['customer_name'] as String,
// //                                   PdfColors.black,
// //                                 ),
// //                                 _pdfDataCell(
// //                                   NumberFormat(
// //                                     '#,###',
// //                                   ).format(item['amount_paid'] as double),
// //                                   PdfColors.green900,
// //                                 ),
// //                                 _pdfDataCell(
// //                                   item['payment_date_str'] as String,
// //                                   PdfColors.black,
// //                                 ),
// //                               ],
// //                             );
// //                           }),
// //                         ],
// //                       ),
// //                     ),

// //                     // ===== تذييل الصفحة =====
// //                     pdfLib.SizedBox(height: 8),
// //                     pdfLib.Text(
// //                       ' م. محمد ابراهيم - 20 1557069620',
// //                       style: pdfLib.TextStyle(
// //                         fontSize: 9,
// //                         color: PdfColors.grey700,
// //                       ),
// //                       textAlign: pdfLib.TextAlign.center,
// //                     ),
// //                     pdfLib.SizedBox(height: 4),
// //                     pdfLib.Text(
// //                       'تم إنشاء التقرير بتاريخ: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())}',
// //                       style: pdfLib.TextStyle(
// //                         fontSize: 9,
// //                         color: PdfColors.grey700,
// //                       ),
// //                       textAlign: pdfLib.TextAlign.center,
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             },
// //           ),
// //         );
// //       }

// //       debugPrint('✅ تم إنشاء PDF بعدد صفحات: $totalPages');

// //       final bytes = await pdf.save();
// //       debugPrint('✅ حجم الـ PDF: ${bytes.length} bytes');

// //       // ============================================================
// //       // ✅ الحفظ: استخدام FilePicker لاختيار مكان الحفظ
// //       // ============================================================
// //       final suggestedFileName =
// //           'مدفوعات_${_monthNameAr(_selectedMonth!)}_$_selectedYear.pdf';

// //       String? outputFile;

// //       try {
// //         // ⚠️ ملاحظة: على الويب، FilePicker.saveFile بيرجع null دايماً
// //         // لكن بيقوم بتنزيل الملف تلقائياً
// //         outputFile = await FilePicker.platform.saveFile(
// //           dialogTitle: 'اختر مكان حفظ ملف PDF',
// //           fileName: suggestedFileName,
// //           type: FileType.custom,
// //           allowedExtensions: ['pdf'],
// //           bytes: bytes, // ✅ تمرير البايتات للحفظ المباشر
// //         );
// //       } catch (e) {
// //         debugPrint('⚠️ خطأ في FilePicker: $e');
// //         // لو فشل FilePicker، نرجع لـ Printing.sharePdf كخطة بديلة
// //         await Printing.sharePdf(bytes: bytes, filename: suggestedFileName);
// //         if (!mounted) return;
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('تم فتح نافذة المشاركة (الطريقة البديلة)'),
// //             backgroundColor: Colors.blue,
// //           ),
// //         );
// //         return;
// //       }

// //       if (!mounted) return;

// //       if (outputFile == null) {
// //         // المستخدم ألغى الحفظ أو إحنا على الويب
// //         debugPrint('ℹ️ لم يتم إرجاع مسار (إلغاء أو ويب)');
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
// //             backgroundColor: Colors.orange,
// //           ),
// //         );
// //       } else {
// //         // ✅ تم الحفظ بنجاح في المسار المحدد
// //         debugPrint('✅ تم حفظ الملف في: $outputFile');
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('تم حفظ الملف بنجاح ✅'),
// //             backgroundColor: Colors.green,
// //             duration: const Duration(seconds: 3),
// //           ),
// //         );
// //       }
// //     } catch (e, stackTrace) {
// //       debugPrint('❌ خطأ في PDF: $e');
// //       debugPrint('📍 Stack: $stackTrace');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text('حدث خطأ في إنشاء PDF: $e'),
// //           backgroundColor: Colors.red,
// //           duration: const Duration(seconds: 5),
// //         ),
// //       );
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _pdfHeaderCell(String text) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 13,
// //           color: PdfColors.blue900,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _pdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 11,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   // ============================ PDF الصفحة الرئيسية ============================
// //   Future<void> generateInstallmentPDF() async {
// //     if (_arabicFont == null) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //       );

// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           build:
// //               (context) => [
// //                 pdfLib.Directionality(
// //                   textDirection: pdfLib.TextDirection.rtl,
// //                   child: pdfLib.Column(
// //                     children: [
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الوارد من الاقساط',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 24,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.green,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 20),
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.black,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 30),
// //                       pdfLib.Text(
// //                         'اجمالي الأعوام',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 18,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 10),
// //                       _buildYearlyTotalsTablePdf(),
// //                       pdfLib.SizedBox(height: 30),
// //                       ..._buildYearlyDetailsTablesPdf(),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// //     return pdfLib.Container(
// //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(3),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// //             ],
// //           ),
// //           ...yearlyTotals.entries.map((entry) {
// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// //                 _buildPdfDataCell(
// //                   NumberFormat('#,###').format(entry.value),
// //                   PdfColors.black,
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// //       return pdfLib.Column(
// //         children: [
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Container(
// //             padding: const pdfLib.EdgeInsets.all(8),
// //             decoration: pdfLib.BoxDecoration(
// //               color: PdfColors.blue50,
// //               border: pdfLib.Border.all(color: PdfColors.blue800),
// //             ),
// //             child: pdfLib.Row(
// //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// //               children: [
// //                 pdfLib.Text(
// //                   'سنة ${yearEntry.key}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //                 pdfLib.Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(2),
// //               1: pdfLib.FlexColumnWidth(3),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// //                 children: [
// //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// //                 ],
// //               ),
// //               ...yearEntry.value.entries.map((monthEntry) {
// //                 return pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(
// //                       monthEntry.key.toString(),
// //                       PdfColors.purple900,
// //                     ),
// //                     _buildPdfDataCell(
// //                       NumberFormat('#,###').format(monthEntry.value),
// //                       PdfColors.green900,
// //                     ),
// //                   ],
// //                 );
// //               }).toList(),
// //             ],
// //           ),
// //         ],
// //       );
// //     }).toList();
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 14,
// //           color: color,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 12,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   // ============================ واجهة المستخدم ============================
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'الوارد من الأقساط',
// //           style: TextStyle(
// //             fontSize: 30,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.yellow,
// //             fontFamily: 'Amiri',
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         centerTitle: true,
// //         actions: [
// //           // زر البحث
// //           IconButton(
// //             icon: const Icon(Icons.search, color: Colors.white, size: 28),
// //             tooltip: 'بحث عن مدفوعات شهر',
// //             onPressed: _openSearchDialog,
// //           ),
// //         ],
// //       ),
// //       body: Container(
// //         padding: const EdgeInsets.all(16),
// //         child:
// //             isLoading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : Column(
// //                   children: [
// //                     // شريط الإجمالي الكلي
// //                     Container(
// //                       decoration: BoxDecoration(
// //                         border: Border.all(
// //                           color: Colors.blue.shade800,
// //                           width: 2,
// //                         ),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       padding: const EdgeInsets.all(16),
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           const Text(
// //                             'الإجمالي الكلي',
// //                             style: TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                           Text(
// //                             NumberFormat('#,###').format(totalOverall),
// //                             style: const TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     // شريط نتائج البحث (لو موجود)
// //                     if (_isSearching)
// //                       const Padding(
// //                         padding: EdgeInsets.all(16),
// //                         child: CircularProgressIndicator(),
// //                       )
// //                     else if (_searchResults.isNotEmpty)
// //                       _buildSearchResultsSection(),
// //                     // الجدول الرئيسي
// //                     Expanded(child: _buildMainContent()),
// //                   ],
// //                 ),
// //       ),
// //       floatingActionButton: FloatingActionButton(
// //         mini: true,
// //         heroTag: 'pdf_button',
// //         onPressed: generateInstallmentPDF,
// //         child:
// //             _isGeneratingPdf
// //                 ? const CircularProgressIndicator(color: Colors.white)
// //                 : const Icon(Icons.picture_as_pdf, size: 30),
// //         backgroundColor: Colors.red,
// //       ),
// //     );
// //   }

// //   Widget _buildSearchResultsSection() {
// //     final totalAmount = _searchResults.fold<double>(
// //       0.0,
// //       (sum, item) => sum + (item['amount_paid'] as double),
// //     );

// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 16),
// //       decoration: BoxDecoration(
// //         border: Border.all(color: Colors.green.shade700, width: 2),
// //         borderRadius: BorderRadius.circular(8),
// //         color: Colors.green.shade50,
// //       ),
// //       child: Column(
// //         children: [
// //           // رأس القسم
// //           Container(
// //             padding: const EdgeInsets.all(12),
// //             decoration: BoxDecoration(
// //               color: Colors.green.shade700,
// //               borderRadius: const BorderRadius.only(
// //                 topLeft: Radius.circular(6),
// //                 topRight: Radius.circular(6),
// //               ),
// //             ),
// //             child: Row(
// //               children: [
// //                 const Icon(Icons.search, color: Colors.white),
// //                 const SizedBox(width: 8),
// //                 Expanded(
// //                   child: Text(
// //                     'نتائج البحث: ${_monthNameAr(_selectedMonth!)} $_selectedYear',
// //                     style: const TextStyle(
// //                       fontSize: 18,
// //                       fontFamily: 'Amiri',
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //                 // زر PDF للجدول
// //                 ElevatedButton.icon(
// //                   onPressed:
// //                       _isGeneratingPdf ? null : _generateSearchResultsPDF,
// //                   icon: const Icon(Icons.picture_as_pdf, size: 20),
// //                   label: const Text(
// //                     'PDF',
// //                     style: TextStyle(fontFamily: 'Amiri'),
// //                   ),
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: Colors.red,
// //                     foregroundColor: Colors.white,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 // زر إغلاق
// //                 IconButton(
// //                   icon: const Icon(Icons.close, color: Colors.white),
// //                   onPressed: () {
// //                     setState(() {
// //                       _searchResults = [];
// //                       _selectedYear = null;
// //                       _selectedMonth = null;
// //                     });
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // ملخص
// //           Container(
// //             padding: const EdgeInsets.all(10),
// //             color: Colors.green.shade100,
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// //               children: [
// //                 Text(
// //                   'عدد المدفوعات: ${_searchResults.length}',
// //                   style: const TextStyle(
// //                     fontFamily: 'Amiri',
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 14,
// //                   ),
// //                 ),
// //                 Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
// //                   style: TextStyle(
// //                     fontFamily: 'Amiri',
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 14,
// //                     color: Colors.green.shade900,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // الجدول
// //           ConstrainedBox(
// //             constraints: const BoxConstraints(maxHeight: 400),
// //             child: SingleChildScrollView(
// //               child: SizedBox(
// //                 width: double.infinity,
// //                 child: DataTable(
// //                   columnSpacing: 20,
// //                   horizontalMargin: 12,
// //                   headingRowHeight: 50,
// //                   dataRowHeight: 45,
// //                   headingRowColor: WidgetStateProperty.all(
// //                     Colors.green.shade100,
// //                   ),
// //                   columns: const [
// //                     DataColumn(
// //                       label: Text(
// //                         'م',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Text(
// //                         'اسم العميل',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Text(
// //                         'المبلغ',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                           color: Colors.green,
// //                         ),
// //                       ),
// //                       numeric: true,
// //                     ),
// //                     DataColumn(
// //                       label: Text(
// //                         'تاريخ السداد',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                           color: Colors.blue,
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                   rows: List.generate(_searchResults.length, (index) {
// //                     final item = _searchResults[index];
// //                     return DataRow(
// //                       cells: [
// //                         DataCell(
// //                           Text(
// //                             '${index + 1}',
// //                             style: const TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Text(
// //                             item['customer_name'] as String,
// //                             style: const TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Text(
// //                             NumberFormat(
// //                               '#,###',
// //                             ).format(item['amount_paid'] as double),
// //                             style: TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.green.shade900,
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Text(
// //                             item['payment_date_str'] as String,
// //                             style: const TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   }),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildMainContent() {
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.center,
// //       children: [
// //         // عمود الإجماليات
// //         Expanded(
// //           flex: 3,
// //           child: Container(
// //             decoration: BoxDecoration(
// //               border: Border.all(color: Colors.grey.shade400, width: 1),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: SingleChildScrollView(
// //               child: DataTable(
// //                 columnSpacing: 20,
// //                 horizontalMargin: 10,
// //                 headingRowHeight: 60,
// //                 dataRowHeight: 50,
// //                 headingTextStyle: const TextStyle(
// //                   fontSize: 25,
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.red,
// //                 ),
// //                 dataTextStyle: const TextStyle(
// //                   fontSize: 16,
// //                   fontFamily: 'Amiri',
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.black,
// //                 ),
// //                 columns: const [
// //                   DataColumn(
// //                     label: Text(
// //                       'العام',
// //                       style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
// //                     ),
// //                   ),
// //                   DataColumn(
// //                     label: Text(
// //                       'الإجمالي',
// //                       style: TextStyle(
// //                         fontSize: 18,
// //                         color: Colors.green,
// //                         fontFamily: 'Amiri',
// //                       ),
// //                     ),
// //                     numeric: true,
// //                   ),
// //                 ],
// //                 rows:
// //                     yearlyTotals.entries.map((entry) {
// //                       return DataRow(
// //                         cells: [
// //                           DataCell(
// //                             Text(
// //                               entry.key.toString(),
// //                               style: const TextStyle(
// //                                 fontSize: 16,
// //                                 fontFamily: 'Amiri',
// //                               ),
// //                             ),
// //                           ),
// //                           DataCell(
// //                             Text(
// //                               NumberFormat('#,###').format(entry.value),
// //                               style: const TextStyle(
// //                                 fontSize: 16,
// //                                 fontFamily: 'Amiri',
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       );
// //                     }).toList(),
// //               ),
// //             ),
// //           ),
// //         ),
// //         const SizedBox(width: 16),
// //         // عمود تفاصيل الشهور
// //         Expanded(
// //           flex: 7,
// //           child: Container(
// //             decoration: BoxDecoration(
// //               border: Border.all(color: Colors.grey.shade400, width: 1),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: SingleChildScrollView(
// //               child: Column(
// //                 children: [
// //                   ...yearlyMonthlyPayments.entries.map((yearEntry) {
// //                     return Padding(
// //                       padding: const EdgeInsets.only(bottom: 16.0),
// //                       child: Container(
// //                         decoration: BoxDecoration(
// //                           border: Border.all(
// //                             color: Colors.grey.shade300,
// //                             width: 1,
// //                           ),
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                         child: Column(
// //                           children: [
// //                             Container(
// //                               padding: const EdgeInsets.all(8),
// //                               decoration: BoxDecoration(
// //                                 color: Colors.blue.shade50,
// //                                 borderRadius: const BorderRadius.only(
// //                                   topLeft: Radius.circular(8),
// //                                   topRight: Radius.circular(8),
// //                                 ),
// //                               ),
// //                               child: Row(
// //                                 mainAxisAlignment:
// //                                     MainAxisAlignment.spaceBetween,
// //                                 children: [
// //                                   Text(
// //                                     'سنة ${yearEntry.key}',
// //                                     style: const TextStyle(
// //                                       fontSize: 16,
// //                                       fontFamily: 'Amiri',
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                   Text(
// //                                     'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                                     style: const TextStyle(
// //                                       fontSize: 16,
// //                                       fontFamily: 'Amiri',
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                             SingleChildScrollView(
// //                               scrollDirection: Axis.horizontal,
// //                               child: DataTable(
// //                                 columnSpacing: 100,
// //                                 horizontalMargin: 10,
// //                                 headingRowHeight: 100,
// //                                 dataRowHeight: 40,
// //                                 headingTextStyle: const TextStyle(
// //                                   fontSize: 20,
// //                                   fontFamily: 'Amiri',
// //                                   fontWeight: FontWeight.bold,
// //                                   color: Colors.red,
// //                                 ),
// //                                 dataTextStyle: const TextStyle(
// //                                   fontSize: 20,
// //                                   fontFamily: 'Amiri',
// //                                   color: Colors.green,
// //                                 ),
// //                                 columns: const [
// //                                   DataColumn(
// //                                     label: Text(
// //                                       'الشهر',
// //                                       style: TextStyle(
// //                                         fontSize: 20,
// //                                         fontFamily: 'Amiri',
// //                                         fontWeight: FontWeight.bold,
// //                                         color: Colors.red,
// //                                       ),
// //                                     ),
// //                                   ),
// //                                   DataColumn(
// //                                     label: Text(
// //                                       'المبلغ',
// //                                       style: TextStyle(
// //                                         fontSize: 20,
// //                                         fontFamily: 'Amiri',
// //                                         fontWeight: FontWeight.bold,
// //                                         color: Colors.green,
// //                                       ),
// //                                     ),
// //                                     numeric: true,
// //                                   ),
// //                                 ],
// //                                 rows:
// //                                     yearEntry.value.entries.map((monthEntry) {
// //                                       return DataRow(
// //                                         cells: [
// //                                           DataCell(
// //                                             Text(
// //                                               monthEntry.key.toString(),
// //                                               style: TextStyle(
// //                                                 fontSize: 16,
// //                                                 fontFamily: 'Amiri',
// //                                                 fontWeight: FontWeight.bold,
// //                                                 color: Colors.purple.shade900,
// //                                               ),
// //                                             ),
// //                                           ),
// //                                           DataCell(
// //                                             Text(
// //                                               NumberFormat(
// //                                                 '#,###',
// //                                               ).format(monthEntry.value),
// //                                               style: TextStyle(
// //                                                 fontSize: 16,
// //                                                 fontFamily: 'Amiri',
// //                                                 fontWeight: FontWeight.bold,
// //                                                 color: Colors.green.shade900,
// //                                               ),
// //                                             ),
// //                                           ),
// //                                         ],
// //                                       );
// //                                     }).toList(),
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     );
// //                   }).toList(),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:pdf/pdf.dart';
// // // import 'package:pdf/widgets.dart' as pdfLib;
// // // import 'package:printing/printing.dart';
// // // import 'package:flutter/services.dart';

// // // class InstallmentImport extends StatefulWidget {
// // //   const InstallmentImport({super.key});

// // //   @override
// // //   _InstallmentImportState createState() => _InstallmentImportState();
// // // }

// // // class _InstallmentImportState extends State<InstallmentImport> {
// // //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// // //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// // //   Map<int, double> yearlyTotals = {};
// // //   bool isLoading = true;
// // //   double totalOverall = 0.0;
// // //   pdfLib.Font? _arabicFont;
// // //   bool _isGeneratingPdf = false;
// // //   Future? _fetchDataFuture;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _fetchDataFuture = _fetchPaymentData();
// // //     _loadArabicFont();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _fetchDataFuture?.ignore();
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadArabicFont() async {
// // //     try {
// // //       final fontData = await rootBundle.load(
// // //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// // //       );
// // //       if (!mounted) return;
// // //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// // //     } catch (e) {
// // //       debugPrint('Failed to load font: $e');
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// // //     }
// // //   }

// // //   Future<void> generateInstallmentPDF() async {
// // //     if (_arabicFont == null) {
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// // //       return;
// // //     }

// // //     if (!mounted) return;
// // //     setState(() => _isGeneratingPdf = true);

// // //     try {
// // //       final pdf = pdfLib.Document(
// // //         theme: pdfLib.ThemeData.withFont(
// // //           base: _arabicFont!,
// // //           bold: _arabicFont!,
// // //         ),
// // //       );

// // //       pdf.addPage(
// // //         pdfLib.MultiPage(
// // //           pageFormat: PdfPageFormat.a4,
// // //           build:
// // //               (context) => [
// // //                 pdfLib.Directionality(
// // //                   textDirection: pdfLib.TextDirection.rtl,
// // //                   child: pdfLib.Column(
// // //                     children: [
// // //                       pdfLib.Center(
// // //                         child: pdfLib.Text(
// // //                           'الوارد من الاقساط',
// // //                           style: pdfLib.TextStyle(
// // //                             fontSize: 24,
// // //                             fontWeight: pdfLib.FontWeight.bold,
// // //                             color: PdfColors.green,
// // //                           ),
// // //                         ),
// // //                       ),
// // //                       pdfLib.SizedBox(height: 20),
// // //                       pdfLib.Center(
// // //                         child: pdfLib.Text(
// // //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// // //                           style: pdfLib.TextStyle(
// // //                             fontSize: 20,
// // //                             fontWeight: pdfLib.FontWeight.bold,
// // //                             color: PdfColors.black,
// // //                           ),
// // //                         ),
// // //                       ),
// // //                       pdfLib.SizedBox(height: 30),
// // //                       pdfLib.Text(
// // //                         'اجمالي الأعوام',
// // //                         style: pdfLib.TextStyle(
// // //                           fontSize: 18,
// // //                           fontWeight: pdfLib.FontWeight.bold,
// // //                           color: PdfColors.blue800,
// // //                         ),
// // //                       ),
// // //                       pdfLib.SizedBox(height: 10),
// // //                       _buildYearlyTotalsTablePdf(),
// // //                       pdfLib.SizedBox(height: 30),
// // //                       ..._buildYearlyDetailsTablesPdf(),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ],
// // //         ),
// // //       );

// // //       await Printing.layoutPdf(
// // //         onLayout: (PdfPageFormat format) async => pdf.save(),
// // //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// // //       );
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// // //     } finally {
// // //       if (!mounted) return;
// // //       setState(() => _isGeneratingPdf = false);
// // //     }
// // //   }

// // //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// // //     return pdfLib.Container(
// // //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// // //       child: pdfLib.Table(
// // //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// // //         columnWidths: {
// // //           0: pdfLib.FlexColumnWidth(2),
// // //           1: pdfLib.FlexColumnWidth(3),
// // //         },
// // //         children: [
// // //           pdfLib.TableRow(
// // //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// // //             children: [
// // //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// // //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// // //             ],
// // //           ),
// // //           ...yearlyTotals.entries.map((entry) {
// // //             return pdfLib.TableRow(
// // //               children: [
// // //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// // //                 _buildPdfDataCell(
// // //                   NumberFormat('#,###').format(entry.value),
// // //                   PdfColors.black,
// // //                 ),
// // //               ],
// // //             );
// // //           }).toList(),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// // //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// // //       return pdfLib.Column(
// // //         children: [
// // //           pdfLib.SizedBox(height: 20),
// // //           pdfLib.Container(
// // //             padding: const pdfLib.EdgeInsets.all(8),
// // //             decoration: pdfLib.BoxDecoration(
// // //               color: PdfColors.blue50,
// // //               border: pdfLib.Border.all(color: PdfColors.blue800),
// // //             ),
// // //             child: pdfLib.Row(
// // //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// // //               children: [
// // //                 pdfLib.Text(
// // //                   'سنة ${yearEntry.key}',
// // //                   style: pdfLib.TextStyle(
// // //                     fontSize: 16,
// // //                     fontWeight: pdfLib.FontWeight.bold,
// // //                   ),
// // //                 ),
// // //                 pdfLib.Text(
// // //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// // //                   style: pdfLib.TextStyle(
// // //                     fontSize: 16,
// // //                     fontWeight: pdfLib.FontWeight.bold,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           pdfLib.Table(
// // //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// // //             columnWidths: {
// // //               0: pdfLib.FlexColumnWidth(2),
// // //               1: pdfLib.FlexColumnWidth(3),
// // //             },
// // //             children: [
// // //               pdfLib.TableRow(
// // //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// // //                 children: [
// // //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// // //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// // //                 ],
// // //               ),
// // //               ...yearEntry.value.entries.map((monthEntry) {
// // //                 return pdfLib.TableRow(
// // //                   children: [
// // //                     _buildPdfDataCell(
// // //                       monthEntry.key.toString(),
// // //                       PdfColors.purple900,
// // //                     ),
// // //                     _buildPdfDataCell(
// // //                       NumberFormat('#,###').format(monthEntry.value),
// // //                       PdfColors.green900,
// // //                     ),
// // //                   ],
// // //                 );
// // //               }).toList(),
// // //             ],
// // //           ),
// // //         ],
// // //       );
// // //     }).toList();
// // //   }

// // //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// // //     return pdfLib.Container(
// // //       padding: const pdfLib.EdgeInsets.all(8),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(
// // //           fontWeight: pdfLib.FontWeight.bold,
// // //           fontSize: 14,
// // //           color: color,
// // //         ),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// // //     return pdfLib.Container(
// // //       padding: const pdfLib.EdgeInsets.all(6),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(
// // //           fontSize: 12,
// // //           color: color,
// // //           fontWeight: pdfLib.FontWeight.bold,
// // //         ),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _fetchPaymentData() async {
// // //     try {
// // //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// // //       final Map<int, double> tempYearlyTotals = {};
// // //       double tempOverallTotal = 0.0;

// // //       final collections = ['installments', 'ex_installments'];

// // //       for (final collection in collections) {
// // //         final customersSnapshot = await _firestore.collection(collection).get();

// // //         for (final customerDoc in customersSnapshot.docs) {
// // //           final paymentsSnapshot =
// // //               await _firestore
// // //                   .collection(collection)
// // //                   .doc(customerDoc.id)
// // //                   .collection('payments')
// // //                   .where('payment_amount', isGreaterThan: 0)
// // //                   .get();

// // //           for (final paymentDoc in paymentsSnapshot.docs) {
// // //             final paymentData = paymentDoc.data();
// // //             final monthName = paymentData['month_name'] as String? ?? '';
// // //             final paymentAmount =
// // //                 (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// // //             final parts = monthName.split('/');
// // //             if (parts.length == 2) {
// // //               final month = int.tryParse(parts[0]) ?? 0;
// // //               final year = int.tryParse(parts[1]) ?? 0;

// // //               if (month > 0 && month <= 12 && year > 0) {
// // //                 if (!tempYearlyMonthlyPayments.containsKey(year)) {
// // //                   tempYearlyMonthlyPayments[year] = {};
// // //                   for (int m = 1; m <= 12; m++) {
// // //                     tempYearlyMonthlyPayments[year]![m] = 0.0;
// // //                   }
// // //                   tempYearlyTotals[year] = 0.0;
// // //                 }

// // //                 tempYearlyMonthlyPayments[year]![month] =
// // //                     (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// // //                     paymentAmount;
// // //                 tempYearlyTotals[year] =
// // //                     (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// // //                 tempOverallTotal += paymentAmount;
// // //               }
// // //             }
// // //           }
// // //         }
// // //       }

// // //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// // //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// // //       final Map<int, double> sortedYearlyTotals = {};

// // //       for (final year in sortedYears) {
// // //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// // //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// // //       }

// // //       if (!mounted) return;

// // //       setState(() {
// // //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// // //         yearlyTotals = sortedYearlyTotals;
// // //         totalOverall = tempOverallTotal;
// // //         isLoading = false;
// // //       });
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       setState(() => isLoading = false);
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: const Text(
// // //           'الوارد من الأقساط',
// // //           style: TextStyle(
// // //             fontSize: 30,
// // //             fontWeight: FontWeight.bold,
// // //             color: Colors.yellow,
// // //             fontFamily: 'Amiri',
// // //           ),
// // //         ),
// // //         backgroundColor: Colors.blue.shade800,
// // //         centerTitle: true,
// // //       ),
// // //       body: Container(
// // //         padding: const EdgeInsets.all(16),
// // //         child:
// // //             isLoading
// // //                 ? const Center(child: CircularProgressIndicator())
// // //                 : Column(
// // //                   children: [
// // //                     Container(
// // //                       decoration: BoxDecoration(
// // //                         border: Border.all(
// // //                           color: Colors.blue.shade800,
// // //                           width: 2,
// // //                         ),
// // //                         borderRadius: BorderRadius.circular(8),
// // //                       ),
// // //                       padding: const EdgeInsets.all(16),
// // //                       margin: const EdgeInsets.only(bottom: 16),
// // //                       child: Row(
// // //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                         children: [
// // //                           const Text(
// // //                             'الإجمالي الكلي',
// // //                             style: TextStyle(
// // //                               fontSize: 16,
// // //                               fontFamily: 'Amiri',
// // //                               fontWeight: FontWeight.bold,
// // //                               color: Colors.blue,
// // //                             ),
// // //                           ),
// // //                           Text(
// // //                             NumberFormat('#,###').format(totalOverall),
// // //                             style: const TextStyle(
// // //                               fontSize: 16,
// // //                               fontFamily: 'Amiri',
// // //                               fontWeight: FontWeight.bold,
// // //                               color: Colors.blue,
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                     Expanded(
// // //                       child: Row(
// // //                         crossAxisAlignment: CrossAxisAlignment.center,
// // //                         children: [
// // //                           Expanded(
// // //                             flex: 3,
// // //                             child: Container(
// // //                               decoration: BoxDecoration(
// // //                                 border: Border.all(
// // //                                   color: Colors.grey.shade400,
// // //                                   width: 1,
// // //                                 ),
// // //                                 borderRadius: BorderRadius.circular(8),
// // //                               ),
// // //                               child: SingleChildScrollView(
// // //                                 child: DataTable(
// // //                                   columnSpacing: 20,
// // //                                   horizontalMargin: 10,
// // //                                   headingRowHeight: 60,
// // //                                   dataRowHeight: 50,
// // //                                   headingTextStyle: const TextStyle(
// // //                                     fontSize: 25,
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color: Colors.red,
// // //                                   ),
// // //                                   dataTextStyle: const TextStyle(
// // //                                     fontSize: 16,
// // //                                     fontFamily: 'Amiri',
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color: Colors.black,
// // //                                   ),
// // //                                   columns: const [
// // //                                     DataColumn(
// // //                                       label: Text(
// // //                                         'العام',
// // //                                         style: TextStyle(
// // //                                           fontSize: 18,
// // //                                           fontFamily: 'Amiri',
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                     DataColumn(
// // //                                       label: Text(
// // //                                         'الإجمالي',
// // //                                         style: TextStyle(
// // //                                           fontSize: 18,
// // //                                           color: Colors.green,
// // //                                           fontFamily: 'Amiri',
// // //                                         ),
// // //                                       ),
// // //                                       numeric: true,
// // //                                     ),
// // //                                   ],
// // //                                   rows:
// // //                                       yearlyTotals.entries.map((entry) {
// // //                                         return DataRow(
// // //                                           cells: [
// // //                                             DataCell(
// // //                                               Text(
// // //                                                 entry.key.toString(),
// // //                                                 style: TextStyle(
// // //                                                   fontSize: 16,
// // //                                                   fontFamily: 'Amiri',
// // //                                                 ),
// // //                                               ),
// // //                                             ),
// // //                                             DataCell(
// // //                                               Text(
// // //                                                 NumberFormat(
// // //                                                   '#,###',
// // //                                                 ).format(entry.value),
// // //                                                 style: TextStyle(
// // //                                                   fontSize: 16,
// // //                                                   fontFamily: 'Amiri',
// // //                                                 ),
// // //                                               ),
// // //                                             ),
// // //                                           ],
// // //                                         );
// // //                                       }).toList(),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                           const SizedBox(width: 16),
// // //                           Expanded(
// // //                             flex: 7,
// // //                             child: Container(
// // //                               decoration: BoxDecoration(
// // //                                 border: Border.all(
// // //                                   color: Colors.grey.shade400,
// // //                                   width: 1,
// // //                                 ),
// // //                                 borderRadius: BorderRadius.circular(8),
// // //                               ),
// // //                               child: SingleChildScrollView(
// // //                                 child: Column(
// // //                                   children: [
// // //                                     ...yearlyMonthlyPayments.entries.map((
// // //                                       yearEntry,
// // //                                     ) {
// // //                                       return Padding(
// // //                                         padding: const EdgeInsets.only(
// // //                                           bottom: 16.0,
// // //                                         ),
// // //                                         child: Container(
// // //                                           decoration: BoxDecoration(
// // //                                             border: Border.all(
// // //                                               color: Colors.grey.shade300,
// // //                                               width: 1,
// // //                                             ),
// // //                                             borderRadius: BorderRadius.circular(
// // //                                               8,
// // //                                             ),
// // //                                           ),
// // //                                           child: Column(
// // //                                             children: [
// // //                                               Container(
// // //                                                 padding: const EdgeInsets.all(
// // //                                                   8,
// // //                                                 ),
// // //                                                 decoration: BoxDecoration(
// // //                                                   color: Colors.blue.shade50,
// // //                                                   borderRadius:
// // //                                                       const BorderRadius.only(
// // //                                                         topLeft:
// // //                                                             Radius.circular(8),
// // //                                                         topRight:
// // //                                                             Radius.circular(8),
// // //                                                       ),
// // //                                                 ),
// // //                                                 child: Row(
// // //                                                   mainAxisAlignment:
// // //                                                       MainAxisAlignment
// // //                                                           .spaceBetween,
// // //                                                   children: [
// // //                                                     Text(
// // //                                                       'سنة ${yearEntry.key}',
// // //                                                       style: const TextStyle(
// // //                                                         fontSize: 16,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         fontWeight:
// // //                                                             FontWeight.bold,
// // //                                                       ),
// // //                                                     ),
// // //                                                     Text(
// // //                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// // //                                                       style: const TextStyle(
// // //                                                         fontSize: 16,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         fontWeight:
// // //                                                             FontWeight.bold,
// // //                                                       ),
// // //                                                     ),
// // //                                                   ],
// // //                                                 ),
// // //                                               ),
// // //                                               SingleChildScrollView(
// // //                                                 scrollDirection:
// // //                                                     Axis.horizontal,
// // //                                                 child: DataTable(
// // //                                                   columnSpacing: 100,
// // //                                                   horizontalMargin: 10,
// // //                                                   headingRowHeight: 100,
// // //                                                   dataRowHeight: 40,
// // //                                                   headingTextStyle:
// // //                                                       const TextStyle(
// // //                                                         fontSize: 20,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         fontWeight:
// // //                                                             FontWeight.bold,
// // //                                                         color: Colors.red,
// // //                                                       ),
// // //                                                   dataTextStyle:
// // //                                                       const TextStyle(
// // //                                                         fontSize: 20,
// // //                                                         fontFamily: 'Amiri',
// // //                                                         color: Colors.green,
// // //                                                       ),
// // //                                                   columns: const [
// // //                                                     DataColumn(
// // //                                                       label: Text(
// // //                                                         'الشهر',
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           fontFamily: 'Amiri',
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                           color: Colors.red,
// // //                                                         ),
// // //                                                       ),
// // //                                                     ),
// // //                                                     DataColumn(
// // //                                                       label: Text(
// // //                                                         'المبلغ',
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           fontFamily: 'Amiri',
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                           color: Colors.green,
// // //                                                         ),
// // //                                                       ),
// // //                                                       numeric: true,
// // //                                                     ),
// // //                                                   ],
// // //                                                   rows:
// // //                                                       yearEntry.value.entries.map((
// // //                                                         monthEntry,
// // //                                                       ) {
// // //                                                         return DataRow(
// // //                                                           cells: [
// // //                                                             DataCell(
// // //                                                               Text(
// // //                                                                 monthEntry.key
// // //                                                                     .toString(),
// // //                                                                 style: TextStyle(
// // //                                                                   fontSize: 16,
// // //                                                                   fontFamily:
// // //                                                                       'Amiri',
// // //                                                                   fontWeight:
// // //                                                                       FontWeight
// // //                                                                           .bold,
// // //                                                                   color:
// // //                                                                       Colors
// // //                                                                           .purple
// // //                                                                           .shade900,
// // //                                                                 ),
// // //                                                               ),
// // //                                                             ),
// // //                                                             DataCell(
// // //                                                               Text(
// // //                                                                 NumberFormat(
// // //                                                                   '#,###',
// // //                                                                 ).format(
// // //                                                                   monthEntry
// // //                                                                       .value,
// // //                                                                 ),
// // //                                                                 style: TextStyle(
// // //                                                                   fontSize: 16,
// // //                                                                   fontFamily:
// // //                                                                       'Amiri',
// // //                                                                   fontWeight:
// // //                                                                       FontWeight
// // //                                                                           .bold,
// // //                                                                   color:
// // //                                                                       Colors
// // //                                                                           .green
// // //                                                                           .shade900,
// // //                                                                 ),
// // //                                                               ),
// // //                                                             ),
// // //                                                           ],
// // //                                                         );
// // //                                                       }).toList(),
// // //                                                 ),
// // //                                               ),
// // //                                             ],
// // //                                           ),
// // //                                         ),
// // //                                       );
// // //                                     }).toList(),
// // //                                   ],
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //       ),
// // //       floatingActionButton: Column(
// // //         mainAxisAlignment: MainAxisAlignment.end,
// // //         children: [
// // //           // FloatingActionButton(mini: true,
// // //           //   onPressed: _fetchPaymentData,
// // //           //   child: const Icon(Icons.refresh, size: 30),
// // //           //   backgroundColor: Colors.blue.shade800,
// // //           // ),
// // //           // const SizedBox(height: 10),
// // //           FloatingActionButton(
// // //             mini: true,
// // //             heroTag: 'pdf_button',
// // //             onPressed: generateInstallmentPDF,
// // //             child: const Icon(Icons.picture_as_pdf, size: 30),
// // //             backgroundColor: Colors.red,
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:file_picker/file_picker.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class InstallmentImport extends StatefulWidget {
// //   const InstallmentImport({super.key});

// //   @override
// //   _InstallmentImportState createState() => _InstallmentImportState();
// // }

// // class _InstallmentImportState extends State<InstallmentImport> {
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

// //   // بيانات الصفحة الرئيسية
// //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// //   Map<int, double> yearlyTotals = {};
// //   bool isLoading = true;
// //   double totalOverall = 0.0;

// //   // الخط العربي
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;

// //   // البحث
// //   bool _isSearching = false;
// //   List<Map<String, dynamic>> _searchResults = [];
// //   int? _selectedYear;
// //   int? _selectedMonth;
// //   final Map<String, String> _customerNameCache = {};

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchPaymentData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     super.dispose();
// //   }

// //   // ============================ الخط العربي ============================
// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       if (!mounted) return;
// //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// //     }
// //   }

// //   // // ============================ جلب البيانات الرئيسية ============================
// //   // Future<void> _fetchPaymentData() async {
// //   //   try {
// //   //     final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //   //     final Map<int, double> tempYearlyTotals = {};
// //   //     double tempOverallTotal = 0.0;

// //   //     // ✅ استعلام واحد يجيب كل المدفوعات من كل الفروع
// //   //     final paymentsSnapshot =
// //   //         await _firestore
// //   //             .collectionGroup('payments')
// //   //             .where('payment_amount', isGreaterThan: 0)
// //   //             .get();

// //   //     debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

// //   //     for (final paymentDoc in paymentsSnapshot.docs) {
// //   //       // التأكد من أن المستند ينتمي للمجموعات المطلوبة فقط
// //   //       final pathSegments = paymentDoc.reference.path.split('/');
// //   //       if (pathSegments.length < 4) continue;

// //   //       final parentCollection = pathSegments[pathSegments.length - 3];
// //   //       if (parentCollection != 'installments' &&
// //   //           parentCollection != 'ex_installments') {
// //   //         continue;
// //   //       }

// //   //       final paymentData = paymentDoc.data();
// //   //       final monthName = paymentData['month_name'] as String? ?? '';
// //   //       final paymentAmount =
// //   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //   //       final parts = monthName.split('/');
// //   //       if (parts.length == 2) {
// //   //         final month = int.tryParse(parts[0]) ?? 0;
// //   //         final year = int.tryParse(parts[1]) ?? 0;

// //   //         if (month > 0 && month <= 12 && year > 0) {
// //   //           if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //   //             tempYearlyMonthlyPayments[year] = {};
// //   //             for (int m = 1; m <= 12; m++) {
// //   //               tempYearlyMonthlyPayments[year]![m] = 0.0;
// //   //             }
// //   //             tempYearlyTotals[year] = 0.0;
// //   //           }

// //   //           tempYearlyMonthlyPayments[year]![month] =
// //   //               (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //   //               paymentAmount;
// //   //           tempYearlyTotals[year] =
// //   //               (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //   //           tempOverallTotal += paymentAmount;
// //   //         }
// //   //       }
// //   //     }

// //   //     final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //   //     final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //   //     final Map<int, double> sortedYearlyTotals = {};

// //   //     for (final year in sortedYears) {
// //   //       sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //   //       sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //   //     }

// //   //     if (!mounted) return;

// //   //     setState(() {
// //   //       yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //   //       yearlyTotals = sortedYearlyTotals;
// //   //       totalOverall = tempOverallTotal;
// //   //       isLoading = false;
// //   //     });
// //   //   } catch (e) {
// //   //     if (!mounted) return;
// //   //     setState(() => isLoading = false);
// //   //     ScaffoldMessenger.of(
// //   //       context,
// //   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //   //   }
// //   // }
// //   Future<void> _fetchPaymentData() async {
// //     try {
// //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //       final Map<int, double> tempYearlyTotals = {};
// //       double tempOverallTotal = 0.0;

// //       final paymentsSnapshot =
// //           await _firestore
// //               .collectionGroup('payments')
// //               .where('payment_amount', isGreaterThan: 0)
// //               .get();

// //       debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

// //       for (final paymentDoc in paymentsSnapshot.docs) {
// //         final pathSegments = paymentDoc.reference.path.split('/');
// //         if (pathSegments.length < 4) continue;

// //         // ✅ التصحيح هنا: اسم المجموعة الأصلي موجود في [0]
// //         final parentCollection = pathSegments[0];
// //         if (parentCollection != 'installments' &&
// //             parentCollection != 'ex_installments') {
// //           continue;
// //         }

// //         final paymentData = paymentDoc.data();
// //         final monthName = paymentData['month_name'] as String? ?? '';
// //         final paymentAmount =
// //             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //         final parts = monthName.split('/');
// //         if (parts.length == 2) {
// //           final month = int.tryParse(parts[0]) ?? 0;
// //           final year = int.tryParse(parts[1]) ?? 0;

// //           if (month > 0 && month <= 12 && year > 0) {
// //             if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //               tempYearlyMonthlyPayments[year] = {};
// //               for (int m = 1; m <= 12; m++) {
// //                 tempYearlyMonthlyPayments[year]![m] = 0.0;
// //               }
// //               tempYearlyTotals[year] = 0.0;
// //             }

// //             tempYearlyMonthlyPayments[year]![month] =
// //                 (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //                 paymentAmount;
// //             tempYearlyTotals[year] =
// //                 (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //             tempOverallTotal += paymentAmount;
// //           }
// //         }
// //       }

// //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //       final Map<int, double> sortedYearlyTotals = {};

// //       for (final year in sortedYears) {
// //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //       }

// //       if (!mounted) return;

// //       setState(() {
// //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //         yearlyTotals = sortedYearlyTotals;
// //         totalOverall = tempOverallTotal;
// //         isLoading = false;
// //       });
// //     } catch (e) {
// //       debugPrint('❌ خطأ: $e');
// //       if (!mounted) return;
// //       setState(() => isLoading = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //     }
// //   }

// //   // ============================ البحث بالشهر ============================
// //   Future<void> _openSearchDialog() async {
// //     // لو مفيش سنوات، اعرض رسالة
// //     if (yearlyTotals.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('لا توجد بيانات للبحث فيها')),
// //       );
// //       return;
// //     }

// //     final years = yearlyTotals.keys.toList()..sort();

// //     int? tempYear = _selectedYear ?? years.last;
// //     int? tempMonth = _selectedMonth ?? 1;

// //     final result = await showDialog<Map<String, int>>(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setDialogState) {
// //             // الشهور المتاحة للسنة المختارة (اللي فيها مبالغ > 0)
// //             final availableMonths = <int>[];
// //             final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
// //             for (int m = 1; m <= 12; m++) {
// //               if ((yearMonths[m] ?? 0) > 0) {
// //                 availableMonths.add(m);
// //               }
// //             }

// //             // لو الشهر الحالي مش متاح، اختر أول شهر متاح
// //             if (availableMonths.isNotEmpty &&
// //                 !availableMonths.contains(tempMonth)) {
// //               tempMonth = availableMonths.first;
// //             }

// //             return AlertDialog(
// //               title: const Text(
// //                 'بحث عن مدفوعات شهر',
// //                 style: TextStyle(
// //                   fontFamily: 'Amiri',
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //               content: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   // اختيار السنة
// //                   DropdownButtonFormField<int>(
// //                     value: tempYear,
// //                     decoration: const InputDecoration(
// //                       labelText: 'السنة',
// //                       border: OutlineInputBorder(),
// //                       prefixIcon: Icon(Icons.calendar_today),
// //                     ),
// //                     items:
// //                         years
// //                             .map(
// //                               (y) => DropdownMenuItem(
// //                                 value: y,
// //                                 child: Text(
// //                                   y.toString(),
// //                                   style: const TextStyle(fontFamily: 'Amiri'),
// //                                 ),
// //                               ),
// //                             )
// //                             .toList(),
// //                     onChanged: (value) {
// //                       setDialogState(() {
// //                         tempYear = value;
// //                         // إعادة تعيين الشهر لأول شهر متاح
// //                         final newMonths = <int>[];
// //                         final yMonths = yearlyMonthlyPayments[tempYear] ?? {};
// //                         for (int m = 1; m <= 12; m++) {
// //                           if ((yMonths[m] ?? 0) > 0) newMonths.add(m);
// //                         }
// //                         tempMonth = newMonths.isNotEmpty ? newMonths.first : 1;
// //                       });
// //                     },
// //                   ),
// //                   const SizedBox(height: 16),
// //                   // اختيار الشهر
// //                   DropdownButtonFormField<int>(
// //                     value: tempMonth,
// //                     decoration: const InputDecoration(
// //                       labelText: 'الشهر',
// //                       border: OutlineInputBorder(),
// //                       prefixIcon: Icon(Icons.date_range),
// //                     ),
// //                     items:
// //                         availableMonths
// //                             .map(
// //                               (m) => DropdownMenuItem(
// //                                 value: m,
// //                                 child: Text(
// //                                   _monthNameAr(m),
// //                                   style: const TextStyle(fontFamily: 'Amiri'),
// //                                 ),
// //                               ),
// //                             )
// //                             .toList(),
// //                     onChanged: (value) {
// //                       setDialogState(() => tempMonth = value);
// //                     },
// //                   ),
// //                 ],
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context),
// //                   child: const Text(
// //                     'إلغاء',
// //                     style: TextStyle(fontFamily: 'Amiri'),
// //                   ),
// //                 ),
// //                 ElevatedButton.icon(
// //                   onPressed:
// //                       (tempYear != null && tempMonth != null)
// //                           ? () => Navigator.pop(context, {
// //                             'year': tempYear!,
// //                             'month': tempMonth!,
// //                           })
// //                           : null,
// //                   icon: const Icon(Icons.search),
// //                   label: const Text(
// //                     'بحث',
// //                     style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
// //                   ),
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: Colors.blue.shade800,
// //                   ),
// //                 ),
// //               ],
// //             );
// //           },
// //         );
// //       },
// //     );

// //     if (result == null) return;

// //     setState(() {
// //       _selectedYear = result['year'];
// //       _selectedMonth = result['month'];
// //     });

// //     await _searchMonthPayments(result['year']!, result['month']!);
// //   }

// //   // Future<void> _searchMonthPayments(int year, int month) async {
// //   //   setState(() {
// //   //     _isSearching = true;
// //   //     _searchResults = [];
// //   //   });

// //   //   try {
// //   //     // ✅ نبحث عن الصيغتين المحتملتين
// //   //     final paddedMonthName =
// //   //         '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
// //   //     final normalMonthName = '$month/$year'; // 7/2018

// //   //     debugPrint('🔍 نبحث عن: "$paddedMonthName" و "$normalMonthName"');

// //   //     // ✅ استعلامين بالتوازي (أسرع من التسلسل)
// //   //     final snapshots = await Future.wait([
// //   //       _firestore
// //   //           .collectionGroup('payments')
// //   //           .where('month_name', isEqualTo: paddedMonthName)
// //   //           .where('payment_amount', isGreaterThan: 0)
// //   //           .get(),
// //   //       _firestore
// //   //           .collectionGroup('payments')
// //   //           .where('month_name', isEqualTo: normalMonthName)
// //   //           .where('payment_amount', isGreaterThan: 0)
// //   //           .get(),
// //   //     ]);

// //   //     // ✅ دمج النتائج
// //   //     final allDocs = <QueryDocumentSnapshot>[
// //   //       ...snapshots[0].docs,
// //   //       ...snapshots[1].docs,
// //   //     ];

// //   //     debugPrint('✅ نتائج البحث: ${allDocs.length}');

// //   //     final List<Map<String, dynamic>> results = [];

// //   //     for (final paymentDoc in allDocs) {
// //   //       final pathSegments = paymentDoc.reference.path.split('/');
// //   //       if (pathSegments.length < 4) continue;

// //   //       // ✅ التصحيح: اسم المجموعة الأصلي في [0]
// //   //       final parentCollection = pathSegments[0];
// //   //       if (parentCollection != 'installments' &&
// //   //           parentCollection != 'ex_installments') {
// //   //         continue;
// //   //       }

// //   //       // ✅ التصحيح: customerId في [1]
// //   //       final customerId = pathSegments[1];

// //   //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

// //   //       // ✅ نستخدم amount_paid (المبلغ المدفوع فعلاً)
// //   //       final amountPaid =
// //   //           (paymentData['amount_paid'] as num?)?.toDouble() ??
// //   //           (paymentData['payment_amount'] as num?)?.toDouble() ??
// //   //           0.0;

// //   //       final paymentDate = paymentData['payment_date'];

// //   //       // ✅ جلب اسم العميل
// //   //       String customerName = 'غير معروف';
// //   //       try {
// //   //         final customerDoc =
// //   //             await _firestore
// //   //                 .collection(parentCollection)
// //   //                 .doc(customerId)
// //   //                 .get();

// //   //         if (customerDoc.exists) {
// //   //           final cData = customerDoc.data();
// //   //           final name = cData?['customer_name'] as String?;
// //   //           if (name != null && name.trim().isNotEmpty) {
// //   //             customerName = name.trim();
// //   //           }
// //   //         }
// //   //       } catch (e) {
// //   //         debugPrint('⚠️ خطأ في جلب اسم العميل: $e');
// //   //       }

// //   //       // ✅ تحويل التاريخ (يدعم Timestamp و String)
// //   //       String dateStr = '-';
// //   //       DateTime? dateObj;
// //   //       if (paymentDate is Timestamp) {
// //   //         dateObj = paymentDate.toDate();
// //   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
// //   //         try {
// //   //           dateObj = DateTime.parse(paymentDate);
// //   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //         } catch (_) {
// //   //           dateStr = paymentDate;
// //   //         }
// //   //       }

// //   //       results.add({
// //   //         'customer_name': customerName,
// //   //         'amount_paid': amountPaid,
// //   //         'payment_date_str': dateStr,
// //   //         'payment_date_obj': dateObj,
// //   //         'customer_id': customerId,
// //   //         'source': parentCollection,
// //   //       });
// //   //     }

// //   //     // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
// //   //     results.sort((a, b) {
// //   //       final da = a['payment_date_obj'] as DateTime?;
// //   //       final db = b['payment_date_obj'] as DateTime?;
// //   //       if (da == null && db == null) return 0;
// //   //       if (da == null) return 1;
// //   //       if (db == null) return -1;
// //   //       return da.compareTo(db);
// //   //     });

// //   //     if (!mounted) return;
// //   //     setState(() {
// //   //       _searchResults = results;
// //   //       _isSearching = false;
// //   //     });

// //   //     if (results.isEmpty) {
// //   //       ScaffoldMessenger.of(context).showSnackBar(
// //   //         SnackBar(
// //   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
// //   //         ),
// //   //       );
// //   //     }
// //   //   } catch (e) {
// //   //     debugPrint('❌ خطأ في البحث: $e');
// //   //     if (!mounted) return;
// //   //     setState(() => _isSearching = false);
// //   //     ScaffoldMessenger.of(
// //   //       context,
// //   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
// //   //   }
// //   // }
// //   Future<void> _searchMonthPayments(int year, int month) async {
// //     setState(() {
// //       _isSearching = true;
// //       _searchResults = [];
// //     });

// //     try {
// //       // ✅ الصيغتين المحتملتين للشهر
// //       final paddedMonthName =
// //           '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
// //       final normalMonthName = '$month/$year'; // 7/2018

// //       debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

// //       // ✅ استعلامين بالتوازي
// //       final snapshots = await Future.wait([
// //         _firestore
// //             .collectionGroup('payments')
// //             .where('month_name', isEqualTo: paddedMonthName)
// //             .where('payment_amount', isGreaterThan: 0)
// //             .get(),
// //         _firestore
// //             .collectionGroup('payments')
// //             .where('month_name', isEqualTo: normalMonthName)
// //             .where('payment_amount', isGreaterThan: 0)
// //             .get(),
// //       ]);

// //       final allDocs = <QueryDocumentSnapshot>[
// //         ...snapshots[0].docs,
// //         ...snapshots[1].docs,
// //       ];

// //       debugPrint('✅ نتائج البحث الخام: ${allDocs.length}');

// //       // ============================================================
// //       // ✅ الخطوة 1: جمع الـ customerIds الفريدة + raw payments
// //       // ============================================================
// //       final Set<String> uniqueCustomerKeys = {};
// //       final List<Map<String, dynamic>> rawPayments = [];

// //       for (final paymentDoc in allDocs) {
// //         final pathSegments = paymentDoc.reference.path.split('/');
// //         if (pathSegments.length < 4) continue;

// //         final parentCollection = pathSegments[0];
// //         if (parentCollection != 'installments' &&
// //             parentCollection != 'ex_installments') {
// //           continue;
// //         }

// //         final customerId = pathSegments[1];
// //         final paymentData = paymentDoc.data() as Map<String, dynamic>;

// //         // ✅ تصحيح: نستخدم payment_amount مش amount_paid
// //         final paymentAmount =
// //             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //         // فلترة المدفوعات اللي مبلغها <= 0
// //         if (paymentAmount <= 0) continue;

// //         final customerKey = '$parentCollection/$customerId';
// //         uniqueCustomerKeys.add(customerKey);

// //         rawPayments.add({
// //           'customer_key': customerKey,
// //           'customer_id': customerId,
// //           'parent_collection': parentCollection,
// //           'payment_amount': paymentAmount,
// //           'payment_date': paymentData['payment_date'],
// //         });
// //       }

// //       debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
// //       debugPrint('✅ عملاء فريدين: ${uniqueCustomerKeys.length}');

// //       // ============================================================
// //       // ✅ الخطوة 2: جيب كل أسماء العملاء بالتوازي
// //       // ============================================================
// //       final customerKeysList = uniqueCustomerKeys.toList();

// //       final keysToFetch = customerKeysList
// //           .where((key) => !_customerNameCache.containsKey(key))
// //           .toList();
// //       final customerDocs = await Future.wait(
// //         keysToFetch.map((key) {
// //           final parts = key.split('/');
// //           return _firestore.collection(parts[0]).doc(parts[1]).get();
// //         }),
// //       );

// //       for (int i = 0; i < keysToFetch.length; i++) {
// //         final doc = customerDocs[i];
// //         final name = (doc.data()?['customer_name'] as String?)?.trim();
// //         _customerNameCache[keysToFetch[i]] =
// //             doc.exists && name != null && name.isNotEmpty ? name : 'غير معروف';
// //       }
// //       final customerNamesMap = _customerNameCache;

// //       // ============================================================
// //       // ✅ الخطوة 3: ابني النتائج النهائية
// //       // ============================================================
// //       final List<Map<String, dynamic>> results = [];

// //       for (final raw in rawPayments) {
// //         final paymentDate = raw['payment_date'];

// //         String dateStr = '-';
// //         DateTime? dateObj;
// //         if (paymentDate is Timestamp) {
// //           dateObj = paymentDate.toDate();
// //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //         } else if (paymentDate is String && paymentDate.isNotEmpty) {
// //           try {
// //             dateObj = DateTime.parse(paymentDate);
// //             dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //           } catch (_) {
// //             dateStr = paymentDate;
// //           }
// //         }

// //         results.add({
// //           'customer_name': customerNamesMap[raw['customer_key']] ?? 'غير معروف',
// //           'amount_paid': raw['payment_amount'], // ✅ الاسم هنا للعرض فقط
// //           'payment_date_str': dateStr,
// //           'payment_date_obj': dateObj,
// //         });
// //       }

// //       // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
// //       results.sort((a, b) {
// //         final da = a['payment_date_obj'] as DateTime?;
// //         final db = b['payment_date_obj'] as DateTime?;
// //         if (da == null && db == null) return 0;
// //         if (da == null) return 1;
// //         if (db == null) return -1;
// //         return da.compareTo(db);
// //       });

// //       if (!mounted) return;
// //       setState(() {
// //         _searchResults = results;
// //         _isSearching = false;
// //       });

// //       if (results.isEmpty) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
// //           ),
// //         );
// //       } else {
// //         debugPrint('🎉 تم العثور على ${results.length} مدفوعة');
// //       }
// //     } catch (e) {
// //       debugPrint('❌ خطأ في البحث: $e');
// //       if (!mounted) return;
// //       setState(() => _isSearching = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
// //     }
// //   }
// //   // Future<void> _searchMonthPayments(int year, int month) async {
// //   //   setState(() {
// //   //     _isSearching = true;
// //   //     _searchResults = [];
// //   //   });

// //   //   try {
// //   //     final monthName = '$month/$year';

// //   //     // ✅ استعلام Collection Group مع فلترة بالشهر
// //   //     final paymentsSnapshot =
// //   //         await _firestore
// //   //             .collectionGroup('payments')
// //   //             .where('month_name', isEqualTo: monthName)
// //   //             .where('payment_amount', isGreaterThan: 0)
// //   //             .orderBy('payment_amount')
// //   //             .orderBy('payment_date', descending: false)
// //   //             .get();

// //   //     debugPrint('✅ نتائج البحث: ${paymentsSnapshot.docs.length}');

// //   //     final List<Map<String, dynamic>> results = [];

// //   //     for (final paymentDoc in paymentsSnapshot.docs) {
// //   //       final pathSegments = paymentDoc.reference.path.split('/');
// //   //       if (pathSegments.length < 4) continue;

// //   //       // final parentCollection = pathSegments[pathSegments.length - 3];
// //   //       final parentCollection = pathSegments[0];
// //   //       if (parentCollection != 'installments' &&
// //   //           parentCollection != 'ex_installments') {
// //   //         continue;
// //   //       }

// //   //       // customerId موجود في المسار: collection/{customerId}/payments/{paymentId}
// //   //       final customerId = pathSegments[pathSegments.length - 2];

// //   //       final paymentData = paymentDoc.data();
// //   //       final paymentAmount =
// //   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
// //   //       final paymentDate = paymentData['payment_date'];

// //   //       // جلب اسم العميل
// //   //       String customerName = 'غير معروف';
// //   //       try {
// //   //         final customerDoc =
// //   //             await _firestore
// //   //                 .collection(parentCollection)
// //   //                 .doc(customerId)
// //   //                 .get();

// //   //         if (customerDoc.exists) {
// //   //           final cData = customerDoc.data();
// //   //           customerName =
// //   //               (cData?['customer_name'] as String?)?.trim().isNotEmpty == true
// //   //                   ? cData!['customer_name'] as String
// //   //                   : 'غير معروف';
// //   //         }
// //   //       } catch (e) {
// //   //         debugPrint('خطأ في جلب اسم العميل: $e');
// //   //       }

// //   //       // تحويل التاريخ
// //   //       String dateStr = '-';
// //   //       DateTime? dateObj;
// //   //       if (paymentDate is Timestamp) {
// //   //         dateObj = paymentDate.toDate();
// //   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
// //   //         try {
// //   //           dateObj = DateTime.parse(paymentDate);
// //   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
// //   //         } catch (_) {
// //   //           dateStr = paymentDate;
// //   //         }
// //   //       }

// //   //       results.add({
// //   //         'customer_name': customerName,
// //   //         'amount_paid': paymentAmount,
// //   //         'payment_date_str': dateStr,
// //   //         'payment_date_obj': dateObj,
// //   //         'customer_id': customerId,
// //   //         'source': parentCollection,
// //   //       });
// //   //     }

// //   //     // ترتيب حسب التاريخ (من الأقدم للأحدث) - في حالة payment_date مش موجود
// //   //     results.sort((a, b) {
// //   //       final da = a['payment_date_obj'] as DateTime?;
// //   //       final db = b['payment_date_obj'] as DateTime?;
// //   //       if (da == null && db == null) return 0;
// //   //       if (da == null) return 1;
// //   //       if (db == null) return -1;
// //   //       return da.compareTo(db);
// //   //     });

// //   //     if (!mounted) return;
// //   //     setState(() {
// //   //       _searchResults = results;
// //   //       _isSearching = false;
// //   //     });

// //   //     if (results.isEmpty) {
// //   //       ScaffoldMessenger.of(context).showSnackBar(
// //   //         SnackBar(
// //   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
// //   //         ),
// //   //       );
// //   //     }
// //   //   } catch (e) {
// //   //     debugPrint('❌ خطأ في البحث: $e');
// //   //     if (!mounted) return;
// //   //     setState(() => _isSearching = false);
// //   //     ScaffoldMessenger.of(
// //   //       context,
// //   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
// //   //   }
// //   // }

// //   String _monthNameAr(int month) {
// //     const names = [
// //       'يناير',
// //       'فبراير',
// //       'مارس',
// //       'أبريل',
// //       'مايو',
// //       'يونيو',
// //       'يوليو',
// //       'أغسطس',
// //       'سبتمبر',
// //       'أكتوبر',
// //       'نوفمبر',
// //       'ديسمبر',
// //     ];
// //     if (month >= 1 && month <= 12) return names[month - 1];
// //     return month.toString();
// //   }

// //   // ============================ PDF الجدول ============================
// //   Future<void> _generateSearchResultsPDF() async {
// //     debugPrint('🚀 بدء إنشاء PDF...');

// //     // ✅ التحقق 1: الخط العربي
// //     if (_arabicFont == null) {
// //       debugPrint('❌ الخط العربي غير محمل');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
// //           backgroundColor: Colors.orange,
// //         ),
// //       );
// //       await _loadArabicFont();
// //       if (_arabicFont == null) return;
// //     }

// //     // ✅ التحقق 2: وجود نتائج
// //     if (_searchResults.isEmpty) {
// //       debugPrint('❌ لا توجد نتائج');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('لا توجد نتائج لتصديرها'),
// //           backgroundColor: Colors.orange,
// //         ),
// //       );
// //       return;
// //     }

// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //         // maxPages: 1000,
// //       );

// //       final totalAmount = _searchResults.fold<double>(
// //         0.0,
// //         (sum, item) => sum + (item['amount_paid'] as double),
// //       );

// //       // ✅ تقسيم النتائج على صفحات
// //       const int rowsPerPage = 25;
// //       final int totalPages = (_searchResults.length / rowsPerPage).ceil();

// //       debugPrint('📄 عدد النتائج: ${_searchResults.length}');
// //       debugPrint('📄 عدد الصفحات المتوقعة: $totalPages');

// //       for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
// //         final startIndex = pageIndex * rowsPerPage;
// //         final endIndex = (startIndex + rowsPerPage).clamp(
// //           0,
// //           _searchResults.length,
// //         );
// //         final pageRows = _searchResults.sublist(startIndex, endIndex);

// //         pdf.addPage(
// //           pdfLib.Page(
// //             pageFormat: PdfPageFormat.a4,
// //             margin: const pdfLib.EdgeInsets.all(32),
// //             build: (context) {
// //               return pdfLib.Directionality(
// //                 textDirection: pdfLib.TextDirection.rtl,
// //                 child: pdfLib.Column(
// //                   crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
// //                   children: [
// //                     // ===== رأس الصفحة =====
// //                     pdfLib.Center(
// //                       child: pdfLib.Text(
// //                         'تقرير مدفوعات شهر ${_monthNameAr(_selectedMonth!)} $_selectedYear',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 20,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                     ),
// //                     pdfLib.SizedBox(height: 8),
// //                     pdfLib.Center(
// //                       child: pdfLib.Text(
// //                         'صفحة ${pageIndex + 1} من $totalPages',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 11,
// //                           color: PdfColors.grey700,
// //                         ),
// //                       ),
// //                     ),
// //                     pdfLib.SizedBox(height: 12),

// //                     // ===== ملخص في الصفحة الأولى =====
// //                     if (pageIndex == 0) ...[
// //                       pdfLib.Container(
// //                         padding: const pdfLib.EdgeInsets.all(10),
// //                         decoration: pdfLib.BoxDecoration(
// //                           color: PdfColors.green50,
// //                           border: pdfLib.Border.all(color: PdfColors.green),
// //                         ),
// //                         child: pdfLib.Row(
// //                           mainAxisAlignment:
// //                               pdfLib.MainAxisAlignment.spaceBetween,
// //                           children: [
// //                             pdfLib.Text(
// //                               'عدد المدفوعات: ${_searchResults.length}',
// //                               style: pdfLib.TextStyle(
// //                                 fontSize: 13,
// //                                 fontWeight: pdfLib.FontWeight.bold,
// //                               ),
// //                             ),
// //                             pdfLib.Text(
// //                               'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
// //                               style: pdfLib.TextStyle(
// //                                 fontSize: 13,
// //                                 fontWeight: pdfLib.FontWeight.bold,
// //                                 color: PdfColors.green900,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 12),
// //                     ],

// //                     // ===== الجدول =====
// //                     pdfLib.Expanded(
// //                       child: pdfLib.Table(
// //                         border: pdfLib.TableBorder.all(
// //                           color: PdfColors.grey700,
// //                         ),
// //                         columnWidths: {
// //                           0: pdfLib.FlexColumnWidth(1),
// //                           1: pdfLib.FlexColumnWidth(4),
// //                           2: pdfLib.FlexColumnWidth(2),
// //                           3: pdfLib.FlexColumnWidth(2.5),
// //                         },
// //                         children: [
// //                           pdfLib.TableRow(
// //                             decoration: pdfLib.BoxDecoration(
// //                               color: PdfColors.blue100,
// //                             ),
// //                             children: [
// //                               _pdfHeaderCell('م'),
// //                               _pdfHeaderCell('اسم العميل'),
// //                               _pdfHeaderCell('المبلغ'),
// //                               _pdfHeaderCell('تاريخ السداد'),
// //                             ],
// //                           ),
// //                           ...List.generate(pageRows.length, (i) {
// //                             final item = pageRows[i];
// //                             final globalIndex = startIndex + i + 1;
// //                             return pdfLib.TableRow(
// //                               children: [
// //                                 _pdfDataCell('$globalIndex', PdfColors.black),
// //                                 _pdfDataCell(
// //                                   item['customer_name'] as String,
// //                                   PdfColors.black,
// //                                 ),
// //                                 _pdfDataCell(
// //                                   NumberFormat(
// //                                     '#,###',
// //                                   ).format(item['amount_paid'] as double),
// //                                   PdfColors.green900,
// //                                 ),
// //                                 _pdfDataCell(
// //                                   item['payment_date_str'] as String,
// //                                   PdfColors.black,
// //                                 ),
// //                               ],
// //                             );
// //                           }),
// //                         ],
// //                       ),
// //                     ),

// //                     // ===== تذييل الصفحة =====
// //                     pdfLib.SizedBox(height: 8),
// //                     pdfLib.Text(
// //                       ' م. محمد ابراهيم - 20 1557069620',
// //                       style: pdfLib.TextStyle(
// //                         fontSize: 9,
// //                         color: PdfColors.grey700,
// //                       ),
// //                       textAlign: pdfLib.TextAlign.center,
// //                     ),
// //                     pdfLib.SizedBox(height: 4),
// //                     pdfLib.Text(
// //                       'تم إنشاء التقرير بتاريخ: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())}',
// //                       style: pdfLib.TextStyle(
// //                         fontSize: 9,
// //                         color: PdfColors.grey700,
// //                       ),
// //                       textAlign: pdfLib.TextAlign.center,
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             },
// //           ),
// //         );
// //       }

// //       debugPrint('✅ تم إنشاء PDF بعدد صفحات: $totalPages');

// //       final bytes = await pdf.save();
// //       debugPrint('✅ حجم الـ PDF: ${bytes.length} bytes');

// //       // ============================================================
// //       // ✅ الحفظ: استخدام FilePicker لاختيار مكان الحفظ
// //       // ============================================================
// //       final suggestedFileName =
// //           'مدفوعات_${_monthNameAr(_selectedMonth!)}_$_selectedYear.pdf';

// //       String? outputFile;

// //       try {
// //         // ⚠️ ملاحظة: على الويب، FilePicker.saveFile بيرجع null دايماً
// //         // لكن بيقوم بتنزيل الملف تلقائياً
// //         outputFile = await FilePicker.platform.saveFile(
// //           dialogTitle: 'اختر مكان حفظ ملف PDF',
// //           fileName: suggestedFileName,
// //           type: FileType.custom,
// //           allowedExtensions: ['pdf'],
// //           bytes: bytes, // ✅ تمرير البايتات للحفظ المباشر
// //         );
// //       } catch (e) {
// //         debugPrint('⚠️ خطأ في FilePicker: $e');
// //         // لو فشل FilePicker، نرجع لـ Printing.sharePdf كخطة بديلة
// //         await Printing.sharePdf(bytes: bytes, filename: suggestedFileName);
// //         if (!mounted) return;
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('تم فتح نافذة المشاركة (الطريقة البديلة)'),
// //             backgroundColor: Colors.blue,
// //           ),
// //         );
// //         return;
// //       }

// //       if (!mounted) return;

// //       if (outputFile == null) {
// //         // المستخدم ألغى الحفظ أو إحنا على الويب
// //         debugPrint('ℹ️ لم يتم إرجاع مسار (إلغاء أو ويب)');
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
// //             backgroundColor: Colors.orange,
// //           ),
// //         );
// //       } else {
// //         // ✅ تم الحفظ بنجاح في المسار المحدد
// //         debugPrint('✅ تم حفظ الملف في: $outputFile');
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('تم حفظ الملف بنجاح ✅'),
// //             backgroundColor: Colors.green,
// //             duration: const Duration(seconds: 3),
// //           ),
// //         );
// //       }
// //     } catch (e, stackTrace) {
// //       debugPrint('❌ خطأ في PDF: $e');
// //       debugPrint('📍 Stack: $stackTrace');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text('حدث خطأ في إنشاء PDF: $e'),
// //           backgroundColor: Colors.red,
// //           duration: const Duration(seconds: 5),
// //         ),
// //       );
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _pdfHeaderCell(String text) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 13,
// //           color: PdfColors.blue900,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _pdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 11,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   // ============================ PDF الصفحة الرئيسية ============================
// //   Future<void> generateInstallmentPDF() async {
// //     if (_arabicFont == null) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //       );

// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           build:
// //               (context) => [
// //                 pdfLib.Directionality(
// //                   textDirection: pdfLib.TextDirection.rtl,
// //                   child: pdfLib.Column(
// //                     children: [
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الوارد من الاقساط',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 24,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.green,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 20),
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.black,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 30),
// //                       pdfLib.Text(
// //                         'اجمالي الأعوام',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 18,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 10),
// //                       _buildYearlyTotalsTablePdf(),
// //                       pdfLib.SizedBox(height: 30),
// //                       ..._buildYearlyDetailsTablesPdf(),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// //     return pdfLib.Container(
// //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(3),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// //             ],
// //           ),
// //           ...yearlyTotals.entries.map((entry) {
// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// //                 _buildPdfDataCell(
// //                   NumberFormat('#,###').format(entry.value),
// //                   PdfColors.black,
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// //       return pdfLib.Column(
// //         children: [
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Container(
// //             padding: const pdfLib.EdgeInsets.all(8),
// //             decoration: pdfLib.BoxDecoration(
// //               color: PdfColors.blue50,
// //               border: pdfLib.Border.all(color: PdfColors.blue800),
// //             ),
// //             child: pdfLib.Row(
// //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// //               children: [
// //                 pdfLib.Text(
// //                   'سنة ${yearEntry.key}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //                 pdfLib.Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(2),
// //               1: pdfLib.FlexColumnWidth(3),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// //                 children: [
// //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// //                 ],
// //               ),
// //               ...yearEntry.value.entries.map((monthEntry) {
// //                 return pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(
// //                       monthEntry.key.toString(),
// //                       PdfColors.purple900,
// //                     ),
// //                     _buildPdfDataCell(
// //                       NumberFormat('#,###').format(monthEntry.value),
// //                       PdfColors.green900,
// //                     ),
// //                   ],
// //                 );
// //               }).toList(),
// //             ],
// //           ),
// //         ],
// //       );
// //     }).toList();
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 14,
// //           color: color,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 12,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   // ============================ واجهة المستخدم ============================
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'الوارد من الأقساط',
// //           style: TextStyle(
// //             fontSize: 30,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.yellow,
// //             fontFamily: 'Amiri',
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         centerTitle: true,
// //         actions: [
// //           // زر البحث
// //           IconButton(
// //             icon: const Icon(Icons.search, color: Colors.white, size: 28),
// //             tooltip: 'بحث عن مدفوعات شهر',
// //             onPressed: _openSearchDialog,
// //           ),
// //         ],
// //       ),
// //       body: Container(
// //         padding: const EdgeInsets.all(16),
// //         child:
// //             isLoading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : Column(
// //                   children: [
// //                     // شريط الإجمالي الكلي
// //                     Container(
// //                       decoration: BoxDecoration(
// //                         border: Border.all(
// //                           color: Colors.blue.shade800,
// //                           width: 2,
// //                         ),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       padding: const EdgeInsets.all(16),
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           const Text(
// //                             'الإجمالي الكلي',
// //                             style: TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                           Text(
// //                             NumberFormat('#,###').format(totalOverall),
// //                             style: const TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     // شريط نتائج البحث (لو موجود)
// //                     if (_isSearching)
// //                       const Padding(
// //                         padding: EdgeInsets.all(16),
// //                         child: CircularProgressIndicator(),
// //                       )
// //                     else if (_searchResults.isNotEmpty)
// //                       _buildSearchResultsSection(),
// //                     // الجدول الرئيسي
// //                     Expanded(child: _buildMainContent()),
// //                   ],
// //                 ),
// //       ),
// //       floatingActionButton: FloatingActionButton(
// //         mini: true,
// //         heroTag: 'pdf_button',
// //         onPressed: generateInstallmentPDF,
// //         child:
// //             _isGeneratingPdf
// //                 ? const CircularProgressIndicator(color: Colors.white)
// //                 : const Icon(Icons.picture_as_pdf, size: 30),
// //         backgroundColor: Colors.red,
// //       ),
// //     );
// //   }

// //   Widget _buildSearchResultsSection() {
// //     final totalAmount = _searchResults.fold<double>(
// //       0.0,
// //       (sum, item) => sum + (item['amount_paid'] as double),
// //     );

// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 16),
// //       decoration: BoxDecoration(
// //         border: Border.all(color: Colors.green.shade700, width: 2),
// //         borderRadius: BorderRadius.circular(8),
// //         color: Colors.green.shade50,
// //       ),
// //       child: Column(
// //         children: [
// //           // رأس القسم
// //           Container(
// //             padding: const EdgeInsets.all(12),
// //             decoration: BoxDecoration(
// //               color: Colors.green.shade700,
// //               borderRadius: const BorderRadius.only(
// //                 topLeft: Radius.circular(6),
// //                 topRight: Radius.circular(6),
// //               ),
// //             ),
// //             child: Row(
// //               children: [
// //                 const Icon(Icons.search, color: Colors.white),
// //                 const SizedBox(width: 8),
// //                 Expanded(
// //                   child: Text(
// //                     'نتائج البحث: ${_monthNameAr(_selectedMonth!)} $_selectedYear',
// //                     style: const TextStyle(
// //                       fontSize: 18,
// //                       fontFamily: 'Amiri',
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //                 // زر PDF للجدول
// //                 ElevatedButton.icon(
// //                   onPressed:
// //                       _isGeneratingPdf ? null : _generateSearchResultsPDF,
// //                   icon: const Icon(Icons.picture_as_pdf, size: 20),
// //                   label: const Text(
// //                     'PDF',
// //                     style: TextStyle(fontFamily: 'Amiri'),
// //                   ),
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: Colors.red,
// //                     foregroundColor: Colors.white,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 // زر إغلاق
// //                 IconButton(
// //                   icon: const Icon(Icons.close, color: Colors.white),
// //                   onPressed: () {
// //                     setState(() {
// //                       _searchResults = [];
// //                       _selectedYear = null;
// //                       _selectedMonth = null;
// //                     });
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // ملخص
// //           Container(
// //             padding: const EdgeInsets.all(10),
// //             color: Colors.green.shade100,
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// //               children: [
// //                 Text(
// //                   'عدد المدفوعات: ${_searchResults.length}',
// //                   style: const TextStyle(
// //                     fontFamily: 'Amiri',
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 14,
// //                   ),
// //                 ),
// //                 Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
// //                   style: TextStyle(
// //                     fontFamily: 'Amiri',
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 14,
// //                     color: Colors.green.shade900,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // الجدول
// //           ConstrainedBox(
// //             constraints: const BoxConstraints(maxHeight: 400),
// //             child: SingleChildScrollView(
// //               child: SizedBox(
// //                 width: double.infinity,
// //                 child: DataTable(
// //                   columnSpacing: 20,
// //                   horizontalMargin: 12,
// //                   headingRowHeight: 50,
// //                   dataRowHeight: 45,
// //                   headingRowColor: WidgetStateProperty.all(
// //                     Colors.green.shade100,
// //                   ),
// //                   columns: const [
// //                     DataColumn(
// //                       label: Text(
// //                         'م',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Text(
// //                         'اسم العميل',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Text(
// //                         'المبلغ',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                           color: Colors.green,
// //                         ),
// //                       ),
// //                       numeric: true,
// //                     ),
// //                     DataColumn(
// //                       label: Text(
// //                         'تاريخ السداد',
// //                         style: TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                           color: Colors.blue,
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                   rows: List.generate(_searchResults.length, (index) {
// //                     final item = _searchResults[index];
// //                     return DataRow(
// //                       cells: [
// //                         DataCell(
// //                           Text(
// //                             '${index + 1}',
// //                             style: const TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Text(
// //                             item['customer_name'] as String,
// //                             style: const TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Text(
// //                             NumberFormat(
// //                               '#,###',
// //                             ).format(item['amount_paid'] as double),
// //                             style: TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.green.shade900,
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Text(
// //                             item['payment_date_str'] as String,
// //                             style: const TextStyle(
// //                               fontFamily: 'Amiri',
// //                               fontSize: 14,
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   }),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildMainContent() {
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.center,
// //       children: [
// //         // عمود الإجماليات
// //         Expanded(
// //           flex: 3,
// //           child: Container(
// //             decoration: BoxDecoration(
// //               border: Border.all(color: Colors.grey.shade400, width: 1),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: SingleChildScrollView(
// //               child: DataTable(
// //                 columnSpacing: 20,
// //                 horizontalMargin: 10,
// //                 headingRowHeight: 60,
// //                 dataRowHeight: 50,
// //                 headingTextStyle: const TextStyle(
// //                   fontSize: 25,
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.red,
// //                 ),
// //                 dataTextStyle: const TextStyle(
// //                   fontSize: 16,
// //                   fontFamily: 'Amiri',
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.black,
// //                 ),
// //                 columns: const [
// //                   DataColumn(
// //                     label: Text(
// //                       'العام',
// //                       style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
// //                     ),
// //                   ),
// //                   DataColumn(
// //                     label: Text(
// //                       'الإجمالي',
// //                       style: TextStyle(
// //                         fontSize: 18,
// //                         color: Colors.green,
// //                         fontFamily: 'Amiri',
// //                       ),
// //                     ),
// //                     numeric: true,
// //                   ),
// //                 ],
// //                 rows:
// //                     yearlyTotals.entries.map((entry) {
// //                       return DataRow(
// //                         cells: [
// //                           DataCell(
// //                             Text(
// //                               entry.key.toString(),
// //                               style: const TextStyle(
// //                                 fontSize: 16,
// //                                 fontFamily: 'Amiri',
// //                               ),
// //                             ),
// //                           ),
// //                           DataCell(
// //                             Text(
// //                               NumberFormat('#,###').format(entry.value),
// //                               style: const TextStyle(
// //                                 fontSize: 16,
// //                                 fontFamily: 'Amiri',
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       );
// //                     }).toList(),
// //               ),
// //             ),
// //           ),
// //         ),
// //         const SizedBox(width: 16),
// //         // عمود تفاصيل الشهور
// //         Expanded(
// //           flex: 7,
// //           child: Container(
// //             decoration: BoxDecoration(
// //               border: Border.all(color: Colors.grey.shade400, width: 1),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: SingleChildScrollView(
// //               child: Column(
// //                 children: [
// //                   ...yearlyMonthlyPayments.entries.map((yearEntry) {
// //                     return Padding(
// //                       padding: const EdgeInsets.only(bottom: 16.0),
// //                       child: Container(
// //                         decoration: BoxDecoration(
// //                           border: Border.all(
// //                             color: Colors.grey.shade300,
// //                             width: 1,
// //                           ),
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                         child: Column(
// //                           children: [
// //                             Container(
// //                               padding: const EdgeInsets.all(8),
// //                               decoration: BoxDecoration(
// //                                 color: Colors.blue.shade50,
// //                                 borderRadius: const BorderRadius.only(
// //                                   topLeft: Radius.circular(8),
// //                                   topRight: Radius.circular(8),
// //                                 ),
// //                               ),
// //                               child: Row(
// //                                 mainAxisAlignment:
// //                                     MainAxisAlignment.spaceBetween,
// //                                 children: [
// //                                   Text(
// //                                     'سنة ${yearEntry.key}',
// //                                     style: const TextStyle(
// //                                       fontSize: 16,
// //                                       fontFamily: 'Amiri',
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                   Text(
// //                                     'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                                     style: const TextStyle(
// //                                       fontSize: 16,
// //                                       fontFamily: 'Amiri',
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                             SingleChildScrollView(
// //                               scrollDirection: Axis.horizontal,
// //                               child: DataTable(
// //                                 columnSpacing: 100,
// //                                 horizontalMargin: 10,
// //                                 headingRowHeight: 100,
// //                                 dataRowHeight: 40,
// //                                 headingTextStyle: const TextStyle(
// //                                   fontSize: 20,
// //                                   fontFamily: 'Amiri',
// //                                   fontWeight: FontWeight.bold,
// //                                   color: Colors.red,
// //                                 ),
// //                                 dataTextStyle: const TextStyle(
// //                                   fontSize: 20,
// //                                   fontFamily: 'Amiri',
// //                                   color: Colors.green,
// //                                 ),
// //                                 columns: const [
// //                                   DataColumn(
// //                                     label: Text(
// //                                       'الشهر',
// //                                       style: TextStyle(
// //                                         fontSize: 20,
// //                                         fontFamily: 'Amiri',
// //                                         fontWeight: FontWeight.bold,
// //                                         color: Colors.red,
// //                                       ),
// //                                     ),
// //                                   ),
// //                                   DataColumn(
// //                                     label: Text(
// //                                       'المبلغ',
// //                                       style: TextStyle(
// //                                         fontSize: 20,
// //                                         fontFamily: 'Amiri',
// //                                         fontWeight: FontWeight.bold,
// //                                         color: Colors.green,
// //                                       ),
// //                                     ),
// //                                     numeric: true,
// //                                   ),
// //                                 ],
// //                                 rows:
// //                                     yearEntry.value.entries.map((monthEntry) {
// //                                       return DataRow(
// //                                         cells: [
// //                                           DataCell(
// //                                             Text(
// //                                               monthEntry.key.toString(),
// //                                               style: TextStyle(
// //                                                 fontSize: 16,
// //                                                 fontFamily: 'Amiri',
// //                                                 fontWeight: FontWeight.bold,
// //                                                 color: Colors.purple.shade900,
// //                                               ),
// //                                             ),
// //                                           ),
// //                                           DataCell(
// //                                             Text(
// //                                               NumberFormat(
// //                                                 '#,###',
// //                                               ).format(monthEntry.value),
// //                                               style: TextStyle(
// //                                                 fontSize: 16,
// //                                                 fontFamily: 'Amiri',
// //                                                 fontWeight: FontWeight.bold,
// //                                                 color: Colors.green.shade900,
// //                                               ),
// //                                             ),
// //                                           ),
// //                                         ],
// //                                       );
// //                                     }).toList(),
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     );
// //                   }).toList(),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class InstallmentImport extends StatefulWidget {
// //   const InstallmentImport({super.key});

// //   @override
// //   _InstallmentImportState createState() => _InstallmentImportState();
// // }

// // class _InstallmentImportState extends State<InstallmentImport> {
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// //   Map<int, double> yearlyTotals = {};
// //   bool isLoading = true;
// //   double totalOverall = 0.0;
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;
// //   Future? _fetchDataFuture;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchDataFuture = _fetchPaymentData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     _fetchDataFuture?.ignore();
// //     super.dispose();
// //   }

// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       if (!mounted) return;
// //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// //     }
// //   }

// //   Future<void> generateInstallmentPDF() async {
// //     if (_arabicFont == null) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     if (!mounted) return;
// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //       );

// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           build:
// //               (context) => [
// //                 pdfLib.Directionality(
// //                   textDirection: pdfLib.TextDirection.rtl,
// //                   child: pdfLib.Column(
// //                     children: [
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الوارد من الاقساط',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 24,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.green,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 20),
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.black,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 30),
// //                       pdfLib.Text(
// //                         'اجمالي الأعوام',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 18,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 10),
// //                       _buildYearlyTotalsTablePdf(),
// //                       pdfLib.SizedBox(height: 30),
// //                       ..._buildYearlyDetailsTablesPdf(),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// //     return pdfLib.Container(
// //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(3),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// //             ],
// //           ),
// //           ...yearlyTotals.entries.map((entry) {
// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// //                 _buildPdfDataCell(
// //                   NumberFormat('#,###').format(entry.value),
// //                   PdfColors.black,
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// //       return pdfLib.Column(
// //         children: [
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Container(
// //             padding: const pdfLib.EdgeInsets.all(8),
// //             decoration: pdfLib.BoxDecoration(
// //               color: PdfColors.blue50,
// //               border: pdfLib.Border.all(color: PdfColors.blue800),
// //             ),
// //             child: pdfLib.Row(
// //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// //               children: [
// //                 pdfLib.Text(
// //                   'سنة ${yearEntry.key}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //                 pdfLib.Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(2),
// //               1: pdfLib.FlexColumnWidth(3),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// //                 children: [
// //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// //                 ],
// //               ),
// //               ...yearEntry.value.entries.map((monthEntry) {
// //                 return pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(
// //                       monthEntry.key.toString(),
// //                       PdfColors.purple900,
// //                     ),
// //                     _buildPdfDataCell(
// //                       NumberFormat('#,###').format(monthEntry.value),
// //                       PdfColors.green900,
// //                     ),
// //                   ],
// //                 );
// //               }).toList(),
// //             ],
// //           ),
// //         ],
// //       );
// //     }).toList();
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 14,
// //           color: color,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 12,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   Future<void> _fetchPaymentData() async {
// //     try {
// //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //       final Map<int, double> tempYearlyTotals = {};
// //       double tempOverallTotal = 0.0;

// //       final collections = ['installments', 'ex_installments'];

// //       for (final collection in collections) {
// //         final customersSnapshot = await _firestore.collection(collection).get();

// //         for (final customerDoc in customersSnapshot.docs) {
// //           final paymentsSnapshot =
// //               await _firestore
// //                   .collection(collection)
// //                   .doc(customerDoc.id)
// //                   .collection('payments')
// //                   .where('payment_amount', isGreaterThan: 0)
// //                   .get();

// //           for (final paymentDoc in paymentsSnapshot.docs) {
// //             final paymentData = paymentDoc.data();
// //             final monthName = paymentData['month_name'] as String? ?? '';
// //             final paymentAmount =
// //                 (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //             final parts = monthName.split('/');
// //             if (parts.length == 2) {
// //               final month = int.tryParse(parts[0]) ?? 0;
// //               final year = int.tryParse(parts[1]) ?? 0;

// //               if (month > 0 && month <= 12 && year > 0) {
// //                 if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //                   tempYearlyMonthlyPayments[year] = {};
// //                   for (int m = 1; m <= 12; m++) {
// //                     tempYearlyMonthlyPayments[year]![m] = 0.0;
// //                   }
// //                   tempYearlyTotals[year] = 0.0;
// //                 }

// //                 tempYearlyMonthlyPayments[year]![month] =
// //                     (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //                     paymentAmount;
// //                 tempYearlyTotals[year] =
// //                     (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //                 tempOverallTotal += paymentAmount;
// //               }
// //             }
// //           }
// //         }
// //       }

// //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //       final Map<int, double> sortedYearlyTotals = {};

// //       for (final year in sortedYears) {
// //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //       }

// //       if (!mounted) return;

// //       setState(() {
// //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //         yearlyTotals = sortedYearlyTotals;
// //         totalOverall = tempOverallTotal;
// //         isLoading = false;
// //       });
// //     } catch (e) {
// //       if (!mounted) return;
// //       setState(() => isLoading = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'الوارد من الأقساط',
// //           style: TextStyle(
// //             fontSize: 30,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.yellow,
// //             fontFamily: 'Amiri',
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         centerTitle: true,
// //       ),
// //       body: Container(
// //         padding: const EdgeInsets.all(16),
// //         child:
// //             isLoading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : Column(
// //                   children: [
// //                     Container(
// //                       decoration: BoxDecoration(
// //                         border: Border.all(
// //                           color: Colors.blue.shade800,
// //                           width: 2,
// //                         ),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       padding: const EdgeInsets.all(16),
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           const Text(
// //                             'الإجمالي الكلي',
// //                             style: TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                           Text(
// //                             NumberFormat('#,###').format(totalOverall),
// //                             style: const TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     Expanded(
// //                       child: Row(
// //                         crossAxisAlignment: CrossAxisAlignment.center,
// //                         children: [
// //                           Expanded(
// //                             flex: 3,
// //                             child: Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(
// //                                   color: Colors.grey.shade400,
// //                                   width: 1,
// //                                 ),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: SingleChildScrollView(
// //                                 child: DataTable(
// //                                   columnSpacing: 20,
// //                                   horizontalMargin: 10,
// //                                   headingRowHeight: 60,
// //                                   dataRowHeight: 50,
// //                                   headingTextStyle: const TextStyle(
// //                                     fontSize: 25,
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.red,
// //                                   ),
// //                                   dataTextStyle: const TextStyle(
// //                                     fontSize: 16,
// //                                     fontFamily: 'Amiri',
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.black,
// //                                   ),
// //                                   columns: const [
// //                                     DataColumn(
// //                                       label: Text(
// //                                         'العام',
// //                                         style: TextStyle(
// //                                           fontSize: 18,
// //                                           fontFamily: 'Amiri',
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataColumn(
// //                                       label: Text(
// //                                         'الإجمالي',
// //                                         style: TextStyle(
// //                                           fontSize: 18,
// //                                           color: Colors.green,
// //                                           fontFamily: 'Amiri',
// //                                         ),
// //                                       ),
// //                                       numeric: true,
// //                                     ),
// //                                   ],
// //                                   rows:
// //                                       yearlyTotals.entries.map((entry) {
// //                                         return DataRow(
// //                                           cells: [
// //                                             DataCell(
// //                                               Text(
// //                                                 entry.key.toString(),
// //                                                 style: TextStyle(
// //                                                   fontSize: 16,
// //                                                   fontFamily: 'Amiri',
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                             DataCell(
// //                                               Text(
// //                                                 NumberFormat(
// //                                                   '#,###',
// //                                                 ).format(entry.value),
// //                                                 style: TextStyle(
// //                                                   fontSize: 16,
// //                                                   fontFamily: 'Amiri',
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                           ],
// //                                         );
// //                                       }).toList(),
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 16),
// //                           Expanded(
// //                             flex: 7,
// //                             child: Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(
// //                                   color: Colors.grey.shade400,
// //                                   width: 1,
// //                                 ),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: SingleChildScrollView(
// //                                 child: Column(
// //                                   children: [
// //                                     ...yearlyMonthlyPayments.entries.map((
// //                                       yearEntry,
// //                                     ) {
// //                                       return Padding(
// //                                         padding: const EdgeInsets.only(
// //                                           bottom: 16.0,
// //                                         ),
// //                                         child: Container(
// //                                           decoration: BoxDecoration(
// //                                             border: Border.all(
// //                                               color: Colors.grey.shade300,
// //                                               width: 1,
// //                                             ),
// //                                             borderRadius: BorderRadius.circular(
// //                                               8,
// //                                             ),
// //                                           ),
// //                                           child: Column(
// //                                             children: [
// //                                               Container(
// //                                                 padding: const EdgeInsets.all(
// //                                                   8,
// //                                                 ),
// //                                                 decoration: BoxDecoration(
// //                                                   color: Colors.blue.shade50,
// //                                                   borderRadius:
// //                                                       const BorderRadius.only(
// //                                                         topLeft:
// //                                                             Radius.circular(8),
// //                                                         topRight:
// //                                                             Radius.circular(8),
// //                                                       ),
// //                                                 ),
// //                                                 child: Row(
// //                                                   mainAxisAlignment:
// //                                                       MainAxisAlignment
// //                                                           .spaceBetween,
// //                                                   children: [
// //                                                     Text(
// //                                                       'سنة ${yearEntry.key}',
// //                                                       style: const TextStyle(
// //                                                         fontSize: 16,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                       ),
// //                                                     ),
// //                                                     Text(
// //                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                                                       style: const TextStyle(
// //                                                         fontSize: 16,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                       ),
// //                                                     ),
// //                                                   ],
// //                                                 ),
// //                                               ),
// //                                               SingleChildScrollView(
// //                                                 scrollDirection:
// //                                                     Axis.horizontal,
// //                                                 child: DataTable(
// //                                                   columnSpacing: 100,
// //                                                   horizontalMargin: 10,
// //                                                   headingRowHeight: 100,
// //                                                   dataRowHeight: 40,
// //                                                   headingTextStyle:
// //                                                       const TextStyle(
// //                                                         fontSize: 20,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                         color: Colors.red,
// //                                                       ),
// //                                                   dataTextStyle:
// //                                                       const TextStyle(
// //                                                         fontSize: 20,
// //                                                         fontFamily: 'Amiri',
// //                                                         color: Colors.green,
// //                                                       ),
// //                                                   columns: const [
// //                                                     DataColumn(
// //                                                       label: Text(
// //                                                         'الشهر',
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           fontFamily: 'Amiri',
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           color: Colors.red,
// //                                                         ),
// //                                                       ),
// //                                                     ),
// //                                                     DataColumn(
// //                                                       label: Text(
// //                                                         'المبلغ',
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           fontFamily: 'Amiri',
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           color: Colors.green,
// //                                                         ),
// //                                                       ),
// //                                                       numeric: true,
// //                                                     ),
// //                                                   ],
// //                                                   rows:
// //                                                       yearEntry.value.entries.map((
// //                                                         monthEntry,
// //                                                       ) {
// //                                                         return DataRow(
// //                                                           cells: [
// //                                                             DataCell(
// //                                                               Text(
// //                                                                 monthEntry.key
// //                                                                     .toString(),
// //                                                                 style: TextStyle(
// //                                                                   fontSize: 16,
// //                                                                   fontFamily:
// //                                                                       'Amiri',
// //                                                                   fontWeight:
// //                                                                       FontWeight
// //                                                                           .bold,
// //                                                                   color:
// //                                                                       Colors
// //                                                                           .purple
// //                                                                           .shade900,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                             DataCell(
// //                                                               Text(
// //                                                                 NumberFormat(
// //                                                                   '#,###',
// //                                                                 ).format(
// //                                                                   monthEntry
// //                                                                       .value,
// //                                                                 ),
// //                                                                 style: TextStyle(
// //                                                                   fontSize: 16,
// //                                                                   fontFamily:
// //                                                                       'Amiri',
// //                                                                   fontWeight:
// //                                                                       FontWeight
// //                                                                           .bold,
// //                                                                   color:
// //                                                                       Colors
// //                                                                           .green
// //                                                                           .shade900,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                           ],
// //                                                         );
// //                                                       }).toList(),
// //                                                 ),
// //                                               ),
// //                                             ],
// //                                           ),
// //                                         ),
// //                                       );
// //                                     }).toList(),
// //                                   ],
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //       ),
// //       floatingActionButton: Column(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         children: [
// //           // FloatingActionButton(mini: true,
// //           //   onPressed: _fetchPaymentData,
// //           //   child: const Icon(Icons.refresh, size: 30),
// //           //   backgroundColor: Colors.blue.shade800,
// //           // ),
// //           // const SizedBox(height: 10),
// //           FloatingActionButton(
// //             mini: true,
// //             heroTag: 'pdf_button',
// //             onPressed: generateInstallmentPDF,
// //             child: const Icon(Icons.picture_as_pdf, size: 30),
// //             backgroundColor: Colors.red,
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class InstallmentImport extends StatefulWidget {
//   const InstallmentImport({super.key});

//   @override
//   _InstallmentImportState createState() => _InstallmentImportState();
// }

// class _InstallmentImportState extends State<InstallmentImport> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // بيانات الصفحة الرئيسية
//   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
//   Map<int, double> yearlyTotals = {};
//   bool isLoading = true;
//   double totalOverall = 0.0;

//   // الخط العربي
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   // البحث
//   bool _isSearching = false;
//   List<Map<String, dynamic>> _searchResults = [];
//   int? _selectedYear;
//   int? _selectedMonth;
//   final Map<String, String> _customerNameCache = {};

//   @override
//   void initState() {
//     super.initState();
//     _fetchPaymentData();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }

//   // ============================ الخط العربي ============================
//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       if (!mounted) return;
//       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   // // ============================ جلب البيانات الرئيسية ============================
//   // Future<void> _fetchPaymentData() async {
//   //   try {
//   //     final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//   //     final Map<int, double> tempYearlyTotals = {};
//   //     double tempOverallTotal = 0.0;

//   //     // ✅ استعلام واحد يجيب كل المدفوعات من كل الفروع
//   //     final paymentsSnapshot =
//   //         await _firestore
//   //             .collectionGroup('payments')
//   //             .where('payment_amount', isGreaterThan: 0)
//   //             .get();

//   //     debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

//   //     for (final paymentDoc in paymentsSnapshot.docs) {
//   //       // التأكد من أن المستند ينتمي للمجموعات المطلوبة فقط
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       final parentCollection = pathSegments[pathSegments.length - 3];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       final paymentData = paymentDoc.data();
//   //       final monthName = paymentData['month_name'] as String? ?? '';
//   //       final paymentAmount =
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//   //       final parts = monthName.split('/');
//   //       if (parts.length == 2) {
//   //         final month = int.tryParse(parts[0]) ?? 0;
//   //         final year = int.tryParse(parts[1]) ?? 0;

//   //         if (month > 0 && month <= 12 && year > 0) {
//   //           if (!tempYearlyMonthlyPayments.containsKey(year)) {
//   //             tempYearlyMonthlyPayments[year] = {};
//   //             for (int m = 1; m <= 12; m++) {
//   //               tempYearlyMonthlyPayments[year]![m] = 0.0;
//   //             }
//   //             tempYearlyTotals[year] = 0.0;
//   //           }

//   //           tempYearlyMonthlyPayments[year]![month] =
//   //               (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//   //               paymentAmount;
//   //           tempYearlyTotals[year] =
//   //               (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//   //           tempOverallTotal += paymentAmount;
//   //         }
//   //       }
//   //     }

//   //     final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
//   //     final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
//   //     final Map<int, double> sortedYearlyTotals = {};

//   //     for (final year in sortedYears) {
//   //       sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
//   //       sortedYearlyTotals[year] = tempYearlyTotals[year]!;
//   //     }

//   //     if (!mounted) return;

//   //     setState(() {
//   //       yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//   //       yearlyTotals = sortedYearlyTotals;
//   //       totalOverall = tempOverallTotal;
//   //       isLoading = false;
//   //     });
//   //   } catch (e) {
//   //     if (!mounted) return;
//   //     setState(() => isLoading = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//   //   }
//   // }
//   Future<void> _fetchPaymentData() async {
//     try {
//       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//       final Map<int, double> tempYearlyTotals = {};
//       double tempOverallTotal = 0.0;

//       final paymentsSnapshot =
//           await _firestore
//               .collectionGroup('payments')
//               .where('payment_amount', isGreaterThan: 0)
//               .get();

//       debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

//       for (final paymentDoc in paymentsSnapshot.docs) {
//         final pathSegments = paymentDoc.reference.path.split('/');
//         if (pathSegments.length < 4) continue;

//         // ✅ التصحيح هنا: اسم المجموعة الأصلي موجود في [0]
//         final parentCollection = pathSegments[0];
//         if (parentCollection != 'installments' &&
//             parentCollection != 'ex_installments') {
//           continue;
//         }

//         final paymentData = paymentDoc.data();
//         final monthName = paymentData['month_name'] as String? ?? '';
//         final paymentAmount =
//             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//         final parts = monthName.split('/');
//         if (parts.length == 2) {
//           final month = int.tryParse(parts[0]) ?? 0;
//           final year = int.tryParse(parts[1]) ?? 0;

//           if (month > 0 && month <= 12 && year > 0) {
//             if (!tempYearlyMonthlyPayments.containsKey(year)) {
//               tempYearlyMonthlyPayments[year] = {};
//               for (int m = 1; m <= 12; m++) {
//                 tempYearlyMonthlyPayments[year]![m] = 0.0;
//               }
//               tempYearlyTotals[year] = 0.0;
//             }

//             tempYearlyMonthlyPayments[year]![month] =
//                 (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//                 paymentAmount;
//             tempYearlyTotals[year] =
//                 (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//             tempOverallTotal += paymentAmount;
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

//       if (!mounted) return;

//       setState(() {
//         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//         yearlyTotals = sortedYearlyTotals;
//         totalOverall = tempOverallTotal;
//         isLoading = false;
//       });
//     } catch (e) {
//       debugPrint('❌ خطأ: $e');
//       if (!mounted) return;
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//     }
//   }

//   // ============================ البحث بالشهر ============================
//   Future<void> _openSearchDialog() async {
//     // لو مفيش سنوات، اعرض رسالة
//     if (yearlyTotals.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('لا توجد بيانات للبحث فيها')),
//       );
//       return;
//     }

//     final years = yearlyTotals.keys.toList()..sort();

//     int? tempYear = _selectedYear ?? years.last;
//     int? tempMonth = _selectedMonth ?? 1;

//     final result = await showDialog<Map<String, int>>(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             // الشهور المتاحة للسنة المختارة (اللي فيها مبالغ > 0)
//             final availableMonths = <int>[];
//             final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
//             for (int m = 1; m <= 12; m++) {
//               if ((yearMonths[m] ?? 0) > 0) {
//                 availableMonths.add(m);
//               }
//             }

//             // لو الشهر الحالي مش متاح، اختر أول شهر متاح
//             if (availableMonths.isNotEmpty &&
//                 !availableMonths.contains(tempMonth)) {
//               tempMonth = availableMonths.first;
//             }

//             return AlertDialog(
//               title: const Text(
//                 'بحث عن مدفوعات شهر',
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // اختيار السنة
//                   DropdownButtonFormField<int>(
//                     value: tempYear,
//                     decoration: const InputDecoration(
//                       labelText: 'السنة',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.calendar_today),
//                     ),
//                     items:
//                         years
//                             .map(
//                               (y) => DropdownMenuItem(
//                                 value: y,
//                                 child: Text(
//                                   y.toString(),
//                                   style: const TextStyle(fontFamily: 'Amiri'),
//                                 ),
//                               ),
//                             )
//                             .toList(),
//                     onChanged: (value) {
//                       setDialogState(() {
//                         tempYear = value;
//                         // إعادة تعيين الشهر لأول شهر متاح
//                         final newMonths = <int>[];
//                         final yMonths = yearlyMonthlyPayments[tempYear] ?? {};
//                         for (int m = 1; m <= 12; m++) {
//                           if ((yMonths[m] ?? 0) > 0) newMonths.add(m);
//                         }
//                         tempMonth = newMonths.isNotEmpty ? newMonths.first : 1;
//                       });
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   // اختيار الشهر
//                   DropdownButtonFormField<int>(
//                     value: tempMonth,
//                     decoration: const InputDecoration(
//                       labelText: 'الشهر',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.date_range),
//                     ),
//                     items:
//                         availableMonths
//                             .map(
//                               (m) => DropdownMenuItem(
//                                 value: m,
//                                 child: Text(
//                                   _monthNameAr(m),
//                                   style: const TextStyle(fontFamily: 'Amiri'),
//                                 ),
//                               ),
//                             )
//                             .toList(),
//                     onChanged: (value) {
//                       setDialogState(() => tempMonth = value);
//                     },
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text(
//                     'إلغاء',
//                     style: TextStyle(fontFamily: 'Amiri'),
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed:
//                       (tempYear != null && tempMonth != null)
//                           ? () => Navigator.pop(context, {
//                             'year': tempYear!,
//                             'month': tempMonth!,
//                           })
//                           : null,
//                   icon: const Icon(Icons.search),
//                   label: const Text(
//                     'بحث',
//                     style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade800,
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );

//     if (result == null) return;

//     setState(() {
//       _selectedYear = result['year'];
//       _selectedMonth = result['month'];
//     });

//     await _searchMonthPayments(result['year']!, result['month']!);
//   }

//   // Future<void> _searchMonthPayments(int year, int month) async {
//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = [];
//   //   });

//   //   try {
//   //     // ✅ نبحث عن الصيغتين المحتملتين
//   //     final paddedMonthName =
//   //         '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
//   //     final normalMonthName = '$month/$year'; // 7/2018

//   //     debugPrint('🔍 نبحث عن: "$paddedMonthName" و "$normalMonthName"');

//   //     // ✅ استعلامين بالتوازي (أسرع من التسلسل)
//   //     final snapshots = await Future.wait([
//   //       _firestore
//   //           .collectionGroup('payments')
//   //           .where('month_name', isEqualTo: paddedMonthName)
//   //           .where('payment_amount', isGreaterThan: 0)
//   //           .get(),
//   //       _firestore
//   //           .collectionGroup('payments')
//   //           .where('month_name', isEqualTo: normalMonthName)
//   //           .where('payment_amount', isGreaterThan: 0)
//   //           .get(),
//   //     ]);

//   //     // ✅ دمج النتائج
//   //     final allDocs = <QueryDocumentSnapshot>[
//   //       ...snapshots[0].docs,
//   //       ...snapshots[1].docs,
//   //     ];

//   //     debugPrint('✅ نتائج البحث: ${allDocs.length}');

//   //     final List<Map<String, dynamic>> results = [];

//   //     for (final paymentDoc in allDocs) {
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       // ✅ التصحيح: اسم المجموعة الأصلي في [0]
//   //       final parentCollection = pathSegments[0];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       // ✅ التصحيح: customerId في [1]
//   //       final customerId = pathSegments[1];

//   //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

//   //       // ✅ نستخدم amount_paid (المبلغ المدفوع فعلاً)
//   //       final amountPaid =
//   //           (paymentData['amount_paid'] as num?)?.toDouble() ??
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ??
//   //           0.0;

//   //       final paymentDate = paymentData['payment_date'];

//   //       // ✅ جلب اسم العميل
//   //       String customerName = 'غير معروف';
//   //       try {
//   //         final customerDoc =
//   //             await _firestore
//   //                 .collection(parentCollection)
//   //                 .doc(customerId)
//   //                 .get();

//   //         if (customerDoc.exists) {
//   //           final cData = customerDoc.data();
//   //           final name = cData?['customer_name'] as String?;
//   //           if (name != null && name.trim().isNotEmpty) {
//   //             customerName = name.trim();
//   //           }
//   //         }
//   //       } catch (e) {
//   //         debugPrint('⚠️ خطأ في جلب اسم العميل: $e');
//   //       }

//   //       // ✅ تحويل التاريخ (يدعم Timestamp و String)
//   //       String dateStr = '-';
//   //       DateTime? dateObj;
//   //       if (paymentDate is Timestamp) {
//   //         dateObj = paymentDate.toDate();
//   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
//   //         try {
//   //           dateObj = DateTime.parse(paymentDate);
//   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //         } catch (_) {
//   //           dateStr = paymentDate;
//   //         }
//   //       }

//   //       results.add({
//   //         'customer_name': customerName,
//   //         'amount_paid': amountPaid,
//   //         'payment_date_str': dateStr,
//   //         'payment_date_obj': dateObj,
//   //         'customer_id': customerId,
//   //         'source': parentCollection,
//   //       });
//   //     }

//   //     // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
//   //     results.sort((a, b) {
//   //       final da = a['payment_date_obj'] as DateTime?;
//   //       final db = b['payment_date_obj'] as DateTime?;
//   //       if (da == null && db == null) return 0;
//   //       if (da == null) return 1;
//   //       if (db == null) return -1;
//   //       return da.compareTo(db);
//   //     });

//   //     if (!mounted) return;
//   //     setState(() {
//   //       _searchResults = results;
//   //       _isSearching = false;
//   //     });

//   //     if (results.isEmpty) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(
//   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//   //         ),
//   //       );
//   //     }
//   //   } catch (e) {
//   //     debugPrint('❌ خطأ في البحث: $e');
//   //     if (!mounted) return;
//   //     setState(() => _isSearching = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//   //   }
//   // }
//   Future<void> _searchMonthPayments(int year, int month) async {
//     setState(() {
//       _isSearching = true;
//       _searchResults = [];
//     });

//     try {
//       // ✅ الصيغتين المحتملتين للشهر
//       final paddedMonthName =
//           '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
//       final normalMonthName = '$month/$year'; // 7/2018

//       debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

//       // ✅ استعلامين بالتوازي
//       final snapshots = await Future.wait([
//         _firestore
//             .collectionGroup('payments')
//             .where('month_name', isEqualTo: paddedMonthName)
//             .where('payment_amount', isGreaterThan: 0)
//             .get(),
//         _firestore
//             .collectionGroup('payments')
//             .where('month_name', isEqualTo: normalMonthName)
//             .where('payment_amount', isGreaterThan: 0)
//             .get(),
//       ]);

//       final allDocs = <QueryDocumentSnapshot>[
//         ...snapshots[0].docs,
//         ...snapshots[1].docs,
//       ];

//       debugPrint('✅ نتائج البحث الخام: ${allDocs.length}');

//       // ============================================================
//       // ✅ الخطوة 1: جمع الـ customerIds الفريدة + raw payments
//       // ============================================================
//       final Set<String> uniqueCustomerKeys = {};
//       final List<Map<String, dynamic>> rawPayments = [];

//       for (final paymentDoc in allDocs) {
//         final pathSegments = paymentDoc.reference.path.split('/');
//         if (pathSegments.length < 4) continue;

//         final parentCollection = pathSegments[0];
//         if (parentCollection != 'installments' &&
//             parentCollection != 'ex_installments') {
//           continue;
//         }

//         final customerId = pathSegments[1];
//         final paymentData = paymentDoc.data() as Map<String, dynamic>;

//         // ✅ تصحيح: نستخدم payment_amount مش amount_paid
//         final paymentAmount =
//             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//         // فلترة المدفوعات اللي مبلغها <= 0
//         if (paymentAmount <= 0) continue;

//         final customerKey = '$parentCollection/$customerId';
//         uniqueCustomerKeys.add(customerKey);

//         rawPayments.add({
//           'customer_key': customerKey,
//           'customer_id': customerId,
//           'parent_collection': parentCollection,
//           'payment_amount': paymentAmount,
//           'payment_date': paymentData['payment_date'],
//         });
//       }

//       debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
//       debugPrint('✅ عملاء فريدين: ${uniqueCustomerKeys.length}');

//       // ============================================================
//       // ✅ الخطوة 2: جيب كل أسماء العملاء بالتوازي
//       // ============================================================
//       final customerKeysList = uniqueCustomerKeys.toList();

//       final keysToFetch =
//           customerKeysList
//               .where((key) => !_customerNameCache.containsKey(key))
//               .toList();
//       final customerDocs = await Future.wait(
//         keysToFetch.map((key) {
//           final parts = key.split('/');
//           return _firestore.collection(parts[0]).doc(parts[1]).get();
//         }),
//       );

//       for (int i = 0; i < keysToFetch.length; i++) {
//         final doc = customerDocs[i];
//         final name = (doc.data()?['customer_name'] as String?)?.trim();
//         _customerNameCache[keysToFetch[i]] =
//             doc.exists && name != null && name.isNotEmpty ? name : 'غير معروف';
//       }
//       final customerNamesMap = _customerNameCache;

//       // ============================================================
//       // ✅ الخطوة 3: ابني النتائج النهائية
//       // ============================================================
//       final List<Map<String, dynamic>> results = [];

//       for (final raw in rawPayments) {
//         final paymentDate = raw['payment_date'];

//         String dateStr = '-';
//         DateTime? dateObj;
//         if (paymentDate is Timestamp) {
//           dateObj = paymentDate.toDate();
//           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//         } else if (paymentDate is String && paymentDate.isNotEmpty) {
//           try {
//             dateObj = DateTime.parse(paymentDate);
//             dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//           } catch (_) {
//             dateStr = paymentDate;
//           }
//         }

//         results.add({
//           'customer_name': customerNamesMap[raw['customer_key']] ?? 'غير معروف',
//           'amount_paid': raw['payment_amount'], // ✅ الاسم هنا للعرض فقط
//           'payment_date_str': dateStr,
//           'payment_date_obj': dateObj,
//         });
//       }

//       // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
//       results.sort((a, b) {
//         final da = a['payment_date_obj'] as DateTime?;
//         final db = b['payment_date_obj'] as DateTime?;
//         if (da == null && db == null) return 0;
//         if (da == null) return 1;
//         if (db == null) return -1;
//         return da.compareTo(db);
//       });

//       if (!mounted) return;
//       setState(() {
//         _searchResults = results;
//         _isSearching = false;
//       });

//       if (results.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//           ),
//         );
//       } else {
//         debugPrint('🎉 تم العثور على ${results.length} مدفوعة');
//       }
//     } catch (e) {
//       debugPrint('❌ خطأ في البحث: $e');
//       if (!mounted) return;
//       setState(() => _isSearching = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//     }
//   }
//   // Future<void> _searchMonthPayments(int year, int month) async {
//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = [];
//   //   });

//   //   try {
//   //     final monthName = '$month/$year';

//   //     // ✅ استعلام Collection Group مع فلترة بالشهر
//   //     final paymentsSnapshot =
//   //         await _firestore
//   //             .collectionGroup('payments')
//   //             .where('month_name', isEqualTo: monthName)
//   //             .where('payment_amount', isGreaterThan: 0)
//   //             .orderBy('payment_amount')
//   //             .orderBy('payment_date', descending: false)
//   //             .get();

//   //     debugPrint('✅ نتائج البحث: ${paymentsSnapshot.docs.length}');

//   //     final List<Map<String, dynamic>> results = [];

//   //     for (final paymentDoc in paymentsSnapshot.docs) {
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       // final parentCollection = pathSegments[pathSegments.length - 3];
//   //       final parentCollection = pathSegments[0];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       // customerId موجود في المسار: collection/{customerId}/payments/{paymentId}
//   //       final customerId = pathSegments[pathSegments.length - 2];

//   //       final paymentData = paymentDoc.data();
//   //       final paymentAmount =
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
//   //       final paymentDate = paymentData['payment_date'];

//   //       // جلب اسم العميل
//   //       String customerName = 'غير معروف';
//   //       try {
//   //         final customerDoc =
//   //             await _firestore
//   //                 .collection(parentCollection)
//   //                 .doc(customerId)
//   //                 .get();

//   //         if (customerDoc.exists) {
//   //           final cData = customerDoc.data();
//   //           customerName =
//   //               (cData?['customer_name'] as String?)?.trim().isNotEmpty == true
//   //                   ? cData!['customer_name'] as String
//   //                   : 'غير معروف';
//   //         }
//   //       } catch (e) {
//   //         debugPrint('خطأ في جلب اسم العميل: $e');
//   //       }

//   //       // تحويل التاريخ
//   //       String dateStr = '-';
//   //       DateTime? dateObj;
//   //       if (paymentDate is Timestamp) {
//   //         dateObj = paymentDate.toDate();
//   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
//   //         try {
//   //           dateObj = DateTime.parse(paymentDate);
//   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //         } catch (_) {
//   //           dateStr = paymentDate;
//   //         }
//   //       }

//   //       results.add({
//   //         'customer_name': customerName,
//   //         'amount_paid': paymentAmount,
//   //         'payment_date_str': dateStr,
//   //         'payment_date_obj': dateObj,
//   //         'customer_id': customerId,
//   //         'source': parentCollection,
//   //       });
//   //     }

//   //     // ترتيب حسب التاريخ (من الأقدم للأحدث) - في حالة payment_date مش موجود
//   //     results.sort((a, b) {
//   //       final da = a['payment_date_obj'] as DateTime?;
//   //       final db = b['payment_date_obj'] as DateTime?;
//   //       if (da == null && db == null) return 0;
//   //       if (da == null) return 1;
//   //       if (db == null) return -1;
//   //       return da.compareTo(db);
//   //     });

//   //     if (!mounted) return;
//   //     setState(() {
//   //       _searchResults = results;
//   //       _isSearching = false;
//   //     });

//   //     if (results.isEmpty) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(
//   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//   //         ),
//   //       );
//   //     }
//   //   } catch (e) {
//   //     debugPrint('❌ خطأ في البحث: $e');
//   //     if (!mounted) return;
//   //     setState(() => _isSearching = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//   //   }
//   // }

//   String _monthNameAr(int month) {
//     const names = [
//       'يناير',
//       'فبراير',
//       'مارس',
//       'أبريل',
//       'مايو',
//       'يونيو',
//       'يوليو',
//       'أغسطس',
//       'سبتمبر',
//       'أكتوبر',
//       'نوفمبر',
//       'ديسمبر',
//     ];
//     if (month >= 1 && month <= 12) return names[month - 1];
//     return month.toString();
//   }

//   // ============================ PDF الجدول ============================
//   Future<void> _generateSearchResultsPDF() async {
//     debugPrint('🚀 بدء إنشاء PDF...');

//     // ✅ التحقق 1: الخط العربي
//     if (_arabicFont == null) {
//       debugPrint('❌ الخط العربي غير محمل');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       await _loadArabicFont();
//       if (_arabicFont == null) return;
//     }

//     // ✅ التحقق 2: وجود نتائج
//     if (_searchResults.isEmpty) {
//       debugPrint('❌ لا توجد نتائج');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('لا توجد نتائج لتصديرها'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//         // maxPages: 1000,
//       );

//       final totalAmount = _searchResults.fold<double>(
//         0.0,
//         (sum, item) => sum + (item['amount_paid'] as double),
//       );

//       // ✅ تقسيم النتائج على صفحات
//       const int rowsPerPage = 25;
//       final int totalPages = (_searchResults.length / rowsPerPage).ceil();

//       debugPrint('📄 عدد النتائج: ${_searchResults.length}');
//       debugPrint('📄 عدد الصفحات المتوقعة: $totalPages');

//       for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
//         final startIndex = pageIndex * rowsPerPage;
//         final endIndex = (startIndex + rowsPerPage).clamp(
//           0,
//           _searchResults.length,
//         );
//         final pageRows = _searchResults.sublist(startIndex, endIndex);

//         pdf.addPage(
//           pdfLib.Page(
//             pageFormat: PdfPageFormat.a4,
//             margin: const pdfLib.EdgeInsets.all(32),
//             build: (context) {
//               return pdfLib.Directionality(
//                 textDirection: pdfLib.TextDirection.rtl,
//                 child: pdfLib.Column(
//                   crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
//                   children: [
//                     // ===== رأس الصفحة =====
//                     pdfLib.Center(
//                       child: pdfLib.Text(
//                         'تقرير مدفوعات شهر ${_monthNameAr(_selectedMonth!)} $_selectedYear',
//                         style: pdfLib.TextStyle(
//                           fontSize: 20,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 8),
//                     pdfLib.Center(
//                       child: pdfLib.Text(
//                         'صفحة ${pageIndex + 1} من $totalPages',
//                         style: pdfLib.TextStyle(
//                           fontSize: 11,
//                           color: PdfColors.grey700,
//                         ),
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 12),

//                     // ===== ملخص في الصفحة الأولى =====
//                     if (pageIndex == 0) ...[
//                       pdfLib.Container(
//                         padding: const pdfLib.EdgeInsets.all(10),
//                         decoration: pdfLib.BoxDecoration(
//                           color: PdfColors.green50,
//                           border: pdfLib.Border.all(color: PdfColors.green),
//                         ),
//                         child: pdfLib.Row(
//                           mainAxisAlignment:
//                               pdfLib.MainAxisAlignment.spaceBetween,
//                           children: [
//                             pdfLib.Text(
//                               'عدد المدفوعات: ${_searchResults.length}',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: pdfLib.FontWeight.bold,
//                               ),
//                             ),
//                             pdfLib.Text(
//                               'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: pdfLib.FontWeight.bold,
//                                 color: PdfColors.green900,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 12),
//                     ],

//                     // ===== الجدول =====
//                     pdfLib.Expanded(
//                       child: pdfLib.Table(
//                         border: pdfLib.TableBorder.all(
//                           color: PdfColors.grey700,
//                         ),
//                         columnWidths: {
//                           0: pdfLib.FlexColumnWidth(1),
//                           1: pdfLib.FlexColumnWidth(4),
//                           2: pdfLib.FlexColumnWidth(2),
//                           3: pdfLib.FlexColumnWidth(2.5),
//                         },
//                         children: [
//                           pdfLib.TableRow(
//                             decoration: pdfLib.BoxDecoration(
//                               color: PdfColors.blue100,
//                             ),
//                             children: [
//                               _pdfHeaderCell('م'),
//                               _pdfHeaderCell('اسم العميل'),
//                               _pdfHeaderCell('المبلغ'),
//                               _pdfHeaderCell('تاريخ السداد'),
//                             ],
//                           ),
//                           ...List.generate(pageRows.length, (i) {
//                             final item = pageRows[i];
//                             final globalIndex = startIndex + i + 1;
//                             return pdfLib.TableRow(
//                               children: [
//                                 _pdfDataCell('$globalIndex', PdfColors.black),
//                                 _pdfDataCell(
//                                   item['customer_name'] as String,
//                                   PdfColors.black,
//                                 ),
//                                 _pdfDataCell(
//                                   NumberFormat(
//                                     '#,###',
//                                   ).format(item['amount_paid'] as double),
//                                   PdfColors.green900,
//                                 ),
//                                 _pdfDataCell(
//                                   item['payment_date_str'] as String,
//                                   PdfColors.black,
//                                 ),
//                               ],
//                             );
//                           }),
//                         ],
//                       ),
//                     ),

//                     // ===== تذييل الصفحة =====
//                     pdfLib.SizedBox(height: 8),
//                     pdfLib.Text(
//                       ' م. محمد ابراهيم - 20 1557069620',
//                       style: pdfLib.TextStyle(
//                         fontSize: 9,
//                         color: PdfColors.grey700,
//                       ),
//                       textAlign: pdfLib.TextAlign.center,
//                     ),
//                     pdfLib.SizedBox(height: 4),
//                     pdfLib.Text(
//                       'تم إنشاء التقرير بتاريخ: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())}',
//                       style: pdfLib.TextStyle(
//                         fontSize: 9,
//                         color: PdfColors.grey700,
//                       ),
//                       textAlign: pdfLib.TextAlign.center,
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       }

//       debugPrint('✅ تم إنشاء PDF بعدد صفحات: $totalPages');

//       final bytes = await pdf.save();
//       debugPrint('✅ حجم الـ PDF: ${bytes.length} bytes');

//       // ============================================================
//       // ✅ الحفظ: استخدام FilePicker لاختيار مكان الحفظ
//       // ============================================================
//       final suggestedFileName =
//           'مدفوعات_${_monthNameAr(_selectedMonth!)}_$_selectedYear.pdf';

//       String? outputFile;

//       try {
//         // ⚠️ ملاحظة: على الويب، FilePicker.saveFile بيرجع null دايماً
//         // لكن بيقوم بتنزيل الملف تلقائياً
//         outputFile = await FilePicker.platform.saveFile(
//           dialogTitle: 'اختر مكان حفظ ملف PDF',
//           fileName: suggestedFileName,
//           type: FileType.custom,
//           allowedExtensions: ['pdf'],
//           bytes: bytes, // ✅ تمرير البايتات للحفظ المباشر
//         );
//       } catch (e) {
//         debugPrint('⚠️ خطأ في FilePicker: $e');
//         // لو فشل FilePicker، نرجع لـ Printing.sharePdf كخطة بديلة
//         await Printing.sharePdf(bytes: bytes, filename: suggestedFileName);
//         if (!mounted) return;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم فتح نافذة المشاركة (الطريقة البديلة)'),
//             backgroundColor: Colors.blue,
//           ),
//         );
//         return;
//       }

//       if (!mounted) return;

//       if (outputFile == null) {
//         // المستخدم ألغى الحفظ أو إحنا على الويب
//         debugPrint('ℹ️ لم يتم إرجاع مسار (إلغاء أو ويب)');
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       } else {
//         // ✅ تم الحفظ بنجاح في المسار المحدد
//         debugPrint('✅ تم حفظ الملف في: $outputFile');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('تم حفظ الملف بنجاح ✅'),
//             backgroundColor: Colors.green,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } catch (e, stackTrace) {
//       debugPrint('❌ خطأ في PDF: $e');
//       debugPrint('📍 Stack: $stackTrace');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('حدث خطأ في إنشاء PDF: $e'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 5),
//         ),
//       );
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _pdfHeaderCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 13,
//           color: PdfColors.blue900,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _pdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 11,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // ============================ PDF الصفحة الرئيسية ============================
//   Future<void> generateInstallmentPDF() async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//       );

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           build:
//               (context) => [
//                 pdfLib.Directionality(
//                   textDirection: pdfLib.TextDirection.rtl,
//                   child: pdfLib.Column(
//                     children: [
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الوارد من الاقساط',
//                           style: pdfLib.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.green,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 20),
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
//                           style: pdfLib.TextStyle(
//                             fontSize: 20,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Text(
//                         'اجمالي الأعوام',
//                         style: pdfLib.TextStyle(
//                           fontSize: 18,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 10),
//                       _buildYearlyTotalsTablePdf(),
//                       pdfLib.SizedBox(height: 30),
//                       ..._buildYearlyDetailsTablesPdf(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _buildYearlyTotalsTablePdf() {
//     return pdfLib.Container(
//       margin: const pdfLib.EdgeInsets.only(bottom: 20),
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(2),
//           1: pdfLib.FlexColumnWidth(3),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//             children: [
//               _buildPdfHeaderCell('العام', PdfColors.blue800),
//               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
//             ],
//           ),
//           ...yearlyTotals.entries.map((entry) {
//             return pdfLib.TableRow(
//               children: [
//                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
//                 _buildPdfDataCell(
//                   NumberFormat('#,###').format(entry.value),
//                   PdfColors.black,
//                 ),
//               ],
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
//     return yearlyMonthlyPayments.entries.map((yearEntry) {
//       return pdfLib.Column(
//         children: [
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Container(
//             padding: const pdfLib.EdgeInsets.all(8),
//             decoration: pdfLib.BoxDecoration(
//               color: PdfColors.blue50,
//               border: pdfLib.Border.all(color: PdfColors.blue800),
//             ),
//             child: pdfLib.Row(
//               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
//               children: [
//                 pdfLib.Text(
//                   'سنة ${yearEntry.key}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//                 pdfLib.Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.grey),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(2),
//               1: pdfLib.FlexColumnWidth(3),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   _buildPdfHeaderCell('الشهر', PdfColors.red),
//                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
//                 ],
//               ),
//               ...yearEntry.value.entries.map((monthEntry) {
//                 return pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(
//                       monthEntry.key.toString(),
//                       PdfColors.purple900,
//                     ),
//                     _buildPdfDataCell(
//                       NumberFormat('#,###').format(monthEntry.value),
//                       PdfColors.green900,
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ],
//           ),
//         ],
//       );
//     }).toList();
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 14,
//           color: color,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 12,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // ============================ واجهة المستخدم ============================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'الوارد من الأقساط',
//           style: TextStyle(
//             fontSize: 30,
//             fontWeight: FontWeight.bold,
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//         actions: [
//           // زر البحث
//           IconButton(
//             icon: const Icon(Icons.search, color: Colors.white, size: 28),
//             tooltip: 'بحث عن مدفوعات شهر',
//             onPressed: _openSearchDialog,
//           ),
//         ],
//       ),
//       body: Container(
//         padding: const EdgeInsets.all(16),
//         child:
//             isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : Column(
//                   children: [
//                     // شريط الإجمالي الكلي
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
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                           Text(
//                             NumberFormat('#,###').format(totalOverall),
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // شريط نتائج البحث (لو موجود)
//                     if (_isSearching)
//                       const Padding(
//                         padding: EdgeInsets.all(16),
//                         child: CircularProgressIndicator(),
//                       )
//                     else if (_searchResults.isNotEmpty)
//                       _buildSearchResultsSection(),
//                     // الجدول الرئيسي
//                     Expanded(child: _buildMainContent()),
//                   ],
//                 ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         mini: true,
//         heroTag: 'pdf_button',
//         onPressed: generateInstallmentPDF,
//         child:
//             _isGeneratingPdf
//                 ? const CircularProgressIndicator(color: Colors.white)
//                 : const Icon(Icons.picture_as_pdf, size: 30),
//         backgroundColor: Colors.red,
//       ),
//     );
//   }

//   Widget _buildSearchResultsSection() {
//     final totalAmount = _searchResults.fold<double>(
//       0.0,
//       (sum, item) => sum + (item['amount_paid'] as double),
//     );

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.green.shade700, width: 2),
//         borderRadius: BorderRadius.circular(8),
//         color: Colors.green.shade50,
//       ),
//       child: Column(
//         children: [
//           // رأس القسم
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade700,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(6),
//                 topRight: Radius.circular(6),
//               ),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.search, color: Colors.white),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     'نتائج البحث: ${_monthNameAr(_selectedMonth!)} $_selectedYear',
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontFamily: 'Amiri',
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//                 // زر PDF للجدول
//                 ElevatedButton.icon(
//                   onPressed:
//                       _isGeneratingPdf ? null : _generateSearchResultsPDF,
//                   icon: const Icon(Icons.picture_as_pdf, size: 20),
//                   label: const Text(
//                     'PDF',
//                     style: TextStyle(fontFamily: 'Amiri'),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // زر إغلاق
//                 IconButton(
//                   icon: const Icon(Icons.close, color: Colors.white),
//                   onPressed: () {
//                     setState(() {
//                       _searchResults = [];
//                       _selectedYear = null;
//                       _selectedMonth = null;
//                     });
//                   },
//                 ),
//               ],
//             ),
//           ),
//           // ملخص
//           Container(
//             padding: const EdgeInsets.all(10),
//             color: Colors.green.shade100,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 Text(
//                   'عدد المدفوعات: ${_searchResults.length}',
//                   style: const TextStyle(
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
//                   style: TextStyle(
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                     color: Colors.green.shade900,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // الجدول
//           ConstrainedBox(
//             constraints: const BoxConstraints(maxHeight: 400),
//             child: SingleChildScrollView(
//               child: SizedBox(
//                 width: double.infinity,
//                 child: DataTable(
//                   columnSpacing: 20,
//                   horizontalMargin: 12,
//                   headingRowHeight: 50,
//                   dataRowHeight: 45,
//                   headingRowColor: WidgetStateProperty.all(
//                     Colors.green.shade100,
//                   ),
//                   columns: const [
//                     DataColumn(
//                       label: Text(
//                         'م',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'اسم العميل',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'المبلغ',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.green,
//                         ),
//                       ),
//                       numeric: true,
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'تاريخ السداد',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.blue,
//                         ),
//                       ),
//                     ),
//                   ],
//                   rows: List.generate(_searchResults.length, (index) {
//                     final item = _searchResults[index];
//                     return DataRow(
//                       cells: [
//                         DataCell(
//                           Text(
//                             '${index + 1}',
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             item['customer_name'] as String,
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             NumberFormat(
//                               '#,###',
//                             ).format(item['amount_paid'] as double),
//                             style: TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green.shade900,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             item['payment_date_str'] as String,
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   }),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMainContent() {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         // عمود الإجماليات
//         Expanded(
//           flex: 3,
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade400, width: 1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: SingleChildScrollView(
//               child: DataTable(
//                 columnSpacing: 20,
//                 horizontalMargin: 10,
//                 headingRowHeight: 60,
//                 dataRowHeight: 50,
//                 headingTextStyle: const TextStyle(
//                   fontSize: 25,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.red,
//                 ),
//                 dataTextStyle: const TextStyle(
//                   fontSize: 16,
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//                 columns: const [
//                   DataColumn(
//                     label: Text(
//                       'العام',
//                       style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       'الإجمالي',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.green,
//                         fontFamily: 'Amiri',
//                       ),
//                     ),
//                     numeric: true,
//                   ),
//                 ],
//                 rows:
//                     yearlyTotals.entries.map((entry) {
//                       return DataRow(
//                         cells: [
//                           DataCell(
//                             Text(
//                               entry.key.toString(),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontFamily: 'Amiri',
//                               ),
//                             ),
//                           ),
//                           DataCell(
//                             Text(
//                               NumberFormat('#,###').format(entry.value),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontFamily: 'Amiri',
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 16),
//         // عمود تفاصيل الشهور
//         Expanded(
//           flex: 7,
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade400, width: 1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   ...yearlyMonthlyPayments.entries.map((yearEntry) {
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 16.0),
//                       child: Container(
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: Colors.grey.shade300,
//                             width: 1,
//                           ),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(8),
//                               decoration: BoxDecoration(
//                                 color: Colors.blue.shade50,
//                                 borderRadius: const BorderRadius.only(
//                                   topLeft: Radius.circular(8),
//                                   topRight: Radius.circular(8),
//                                 ),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     'سنة ${yearEntry.key}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   Text(
//                                     'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             SingleChildScrollView(
//                               scrollDirection: Axis.horizontal,
//                               child: DataTable(
//                                 columnSpacing: 100,
//                                 horizontalMargin: 10,
//                                 headingRowHeight: 100,
//                                 dataRowHeight: 40,
//                                 headingTextStyle: const TextStyle(
//                                   fontSize: 20,
//                                   fontFamily: 'Amiri',
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.red,
//                                 ),
//                                 dataTextStyle: const TextStyle(
//                                   fontSize: 20,
//                                   fontFamily: 'Amiri',
//                                   color: Colors.green,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       'الشهر',
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         fontFamily: 'Amiri',
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.red,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       'المبلغ',
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         fontFamily: 'Amiri',
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.green,
//                                       ),
//                                     ),
//                                     numeric: true,
//                                   ),
//                                 ],
//                                 rows:
//                                     yearEntry.value.entries.map((monthEntry) {
//                                       return DataRow(
//                                         cells: [
//                                           DataCell(
//                                             Text(
//                                               monthEntry.key.toString(),
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Amiri',
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.purple.shade900,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               NumberFormat(
//                                                 '#,###',
//                                               ).format(monthEntry.value),
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Amiri',
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.green.shade900,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       );
//                                     }).toList(),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class InstallmentImport extends StatefulWidget {
// //   const InstallmentImport({super.key});

// //   @override
// //   _InstallmentImportState createState() => _InstallmentImportState();
// // }

// // class _InstallmentImportState extends State<InstallmentImport> {
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// //   Map<int, double> yearlyTotals = {};
// //   bool isLoading = true;
// //   double totalOverall = 0.0;
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;
// //   Future? _fetchDataFuture;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchDataFuture = _fetchPaymentData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     _fetchDataFuture?.ignore();
// //     super.dispose();
// //   }

// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       if (!mounted) return;
// //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// //     }
// //   }

// //   Future<void> generateInstallmentPDF() async {
// //     if (_arabicFont == null) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     if (!mounted) return;
// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //       );

// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           build:
// //               (context) => [
// //                 pdfLib.Directionality(
// //                   textDirection: pdfLib.TextDirection.rtl,
// //                   child: pdfLib.Column(
// //                     children: [
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الوارد من الاقساط',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 24,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.green,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 20),
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.black,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 30),
// //                       pdfLib.Text(
// //                         'اجمالي الأعوام',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 18,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 10),
// //                       _buildYearlyTotalsTablePdf(),
// //                       pdfLib.SizedBox(height: 30),
// //                       ..._buildYearlyDetailsTablesPdf(),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// //     return pdfLib.Container(
// //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(3),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// //             ],
// //           ),
// //           ...yearlyTotals.entries.map((entry) {
// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// //                 _buildPdfDataCell(
// //                   NumberFormat('#,###').format(entry.value),
// //                   PdfColors.black,
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// //       return pdfLib.Column(
// //         children: [
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Container(
// //             padding: const pdfLib.EdgeInsets.all(8),
// //             decoration: pdfLib.BoxDecoration(
// //               color: PdfColors.blue50,
// //               border: pdfLib.Border.all(color: PdfColors.blue800),
// //             ),
// //             child: pdfLib.Row(
// //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// //               children: [
// //                 pdfLib.Text(
// //                   'سنة ${yearEntry.key}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //                 pdfLib.Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(2),
// //               1: pdfLib.FlexColumnWidth(3),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// //                 children: [
// //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// //                 ],
// //               ),
// //               ...yearEntry.value.entries.map((monthEntry) {
// //                 return pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(
// //                       monthEntry.key.toString(),
// //                       PdfColors.purple900,
// //                     ),
// //                     _buildPdfDataCell(
// //                       NumberFormat('#,###').format(monthEntry.value),
// //                       PdfColors.green900,
// //                     ),
// //                   ],
// //                 );
// //               }).toList(),
// //             ],
// //           ),
// //         ],
// //       );
// //     }).toList();
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 14,
// //           color: color,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 12,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   Future<void> _fetchPaymentData() async {
// //     try {
// //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //       final Map<int, double> tempYearlyTotals = {};
// //       double tempOverallTotal = 0.0;

// //       final collections = ['installments', 'ex_installments'];

// //       for (final collection in collections) {
// //         final customersSnapshot = await _firestore.collection(collection).get();

// //         for (final customerDoc in customersSnapshot.docs) {
// //           final paymentsSnapshot =
// //               await _firestore
// //                   .collection(collection)
// //                   .doc(customerDoc.id)
// //                   .collection('payments')
// //                   .where('payment_amount', isGreaterThan: 0)
// //                   .get();

// //           for (final paymentDoc in paymentsSnapshot.docs) {
// //             final paymentData = paymentDoc.data();
// //             final monthName = paymentData['month_name'] as String? ?? '';
// //             final paymentAmount =
// //                 (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //             final parts = monthName.split('/');
// //             if (parts.length == 2) {
// //               final month = int.tryParse(parts[0]) ?? 0;
// //               final year = int.tryParse(parts[1]) ?? 0;

// //               if (month > 0 && month <= 12 && year > 0) {
// //                 if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //                   tempYearlyMonthlyPayments[year] = {};
// //                   for (int m = 1; m <= 12; m++) {
// //                     tempYearlyMonthlyPayments[year]![m] = 0.0;
// //                   }
// //                   tempYearlyTotals[year] = 0.0;
// //                 }

// //                 tempYearlyMonthlyPayments[year]![month] =
// //                     (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //                     paymentAmount;
// //                 tempYearlyTotals[year] =
// //                     (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //                 tempOverallTotal += paymentAmount;
// //               }
// //             }
// //           }
// //         }
// //       }

// //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //       final Map<int, double> sortedYearlyTotals = {};

// //       for (final year in sortedYears) {
// //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //       }

// //       if (!mounted) return;

// //       setState(() {
// //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //         yearlyTotals = sortedYearlyTotals;
// //         totalOverall = tempOverallTotal;
// //         isLoading = false;
// //       });
// //     } catch (e) {
// //       if (!mounted) return;
// //       setState(() => isLoading = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'الوارد من الأقساط',
// //           style: TextStyle(
// //             fontSize: 30,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.yellow,
// //             fontFamily: 'Amiri',
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         centerTitle: true,
// //       ),
// //       body: Container(
// //         padding: const EdgeInsets.all(16),
// //         child:
// //             isLoading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : Column(
// //                   children: [
// //                     Container(
// //                       decoration: BoxDecoration(
// //                         border: Border.all(
// //                           color: Colors.blue.shade800,
// //                           width: 2,
// //                         ),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       padding: const EdgeInsets.all(16),
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           const Text(
// //                             'الإجمالي الكلي',
// //                             style: TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                           Text(
// //                             NumberFormat('#,###').format(totalOverall),
// //                             style: const TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     Expanded(
// //                       child: Row(
// //                         crossAxisAlignment: CrossAxisAlignment.center,
// //                         children: [
// //                           Expanded(
// //                             flex: 3,
// //                             child: Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(
// //                                   color: Colors.grey.shade400,
// //                                   width: 1,
// //                                 ),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: SingleChildScrollView(
// //                                 child: DataTable(
// //                                   columnSpacing: 20,
// //                                   horizontalMargin: 10,
// //                                   headingRowHeight: 60,
// //                                   dataRowHeight: 50,
// //                                   headingTextStyle: const TextStyle(
// //                                     fontSize: 25,
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.red,
// //                                   ),
// //                                   dataTextStyle: const TextStyle(
// //                                     fontSize: 16,
// //                                     fontFamily: 'Amiri',
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.black,
// //                                   ),
// //                                   columns: const [
// //                                     DataColumn(
// //                                       label: Text(
// //                                         'العام',
// //                                         style: TextStyle(
// //                                           fontSize: 18,
// //                                           fontFamily: 'Amiri',
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataColumn(
// //                                       label: Text(
// //                                         'الإجمالي',
// //                                         style: TextStyle(
// //                                           fontSize: 18,
// //                                           color: Colors.green,
// //                                           fontFamily: 'Amiri',
// //                                         ),
// //                                       ),
// //                                       numeric: true,
// //                                     ),
// //                                   ],
// //                                   rows:
// //                                       yearlyTotals.entries.map((entry) {
// //                                         return DataRow(
// //                                           cells: [
// //                                             DataCell(
// //                                               Text(
// //                                                 entry.key.toString(),
// //                                                 style: TextStyle(
// //                                                   fontSize: 16,
// //                                                   fontFamily: 'Amiri',
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                             DataCell(
// //                                               Text(
// //                                                 NumberFormat(
// //                                                   '#,###',
// //                                                 ).format(entry.value),
// //                                                 style: TextStyle(
// //                                                   fontSize: 16,
// //                                                   fontFamily: 'Amiri',
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                           ],
// //                                         );
// //                                       }).toList(),
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 16),
// //                           Expanded(
// //                             flex: 7,
// //                             child: Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(
// //                                   color: Colors.grey.shade400,
// //                                   width: 1,
// //                                 ),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: SingleChildScrollView(
// //                                 child: Column(
// //                                   children: [
// //                                     ...yearlyMonthlyPayments.entries.map((
// //                                       yearEntry,
// //                                     ) {
// //                                       return Padding(
// //                                         padding: const EdgeInsets.only(
// //                                           bottom: 16.0,
// //                                         ),
// //                                         child: Container(
// //                                           decoration: BoxDecoration(
// //                                             border: Border.all(
// //                                               color: Colors.grey.shade300,
// //                                               width: 1,
// //                                             ),
// //                                             borderRadius: BorderRadius.circular(
// //                                               8,
// //                                             ),
// //                                           ),
// //                                           child: Column(
// //                                             children: [
// //                                               Container(
// //                                                 padding: const EdgeInsets.all(
// //                                                   8,
// //                                                 ),
// //                                                 decoration: BoxDecoration(
// //                                                   color: Colors.blue.shade50,
// //                                                   borderRadius:
// //                                                       const BorderRadius.only(
// //                                                         topLeft:
// //                                                             Radius.circular(8),
// //                                                         topRight:
// //                                                             Radius.circular(8),
// //                                                       ),
// //                                                 ),
// //                                                 child: Row(
// //                                                   mainAxisAlignment:
// //                                                       MainAxisAlignment
// //                                                           .spaceBetween,
// //                                                   children: [
// //                                                     Text(
// //                                                       'سنة ${yearEntry.key}',
// //                                                       style: const TextStyle(
// //                                                         fontSize: 16,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                       ),
// //                                                     ),
// //                                                     Text(
// //                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                                                       style: const TextStyle(
// //                                                         fontSize: 16,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                       ),
// //                                                     ),
// //                                                   ],
// //                                                 ),
// //                                               ),
// //                                               SingleChildScrollView(
// //                                                 scrollDirection:
// //                                                     Axis.horizontal,
// //                                                 child: DataTable(
// //                                                   columnSpacing: 100,
// //                                                   horizontalMargin: 10,
// //                                                   headingRowHeight: 100,
// //                                                   dataRowHeight: 40,
// //                                                   headingTextStyle:
// //                                                       const TextStyle(
// //                                                         fontSize: 20,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                         color: Colors.red,
// //                                                       ),
// //                                                   dataTextStyle:
// //                                                       const TextStyle(
// //                                                         fontSize: 20,
// //                                                         fontFamily: 'Amiri',
// //                                                         color: Colors.green,
// //                                                       ),
// //                                                   columns: const [
// //                                                     DataColumn(
// //                                                       label: Text(
// //                                                         'الشهر',
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           fontFamily: 'Amiri',
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           color: Colors.red,
// //                                                         ),
// //                                                       ),
// //                                                     ),
// //                                                     DataColumn(
// //                                                       label: Text(
// //                                                         'المبلغ',
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           fontFamily: 'Amiri',
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           color: Colors.green,
// //                                                         ),
// //                                                       ),
// //                                                       numeric: true,
// //                                                     ),
// //                                                   ],
// //                                                   rows:
// //                                                       yearEntry.value.entries.map((
// //                                                         monthEntry,
// //                                                       ) {
// //                                                         return DataRow(
// //                                                           cells: [
// //                                                             DataCell(
// //                                                               Text(
// //                                                                 monthEntry.key
// //                                                                     .toString(),
// //                                                                 style: TextStyle(
// //                                                                   fontSize: 16,
// //                                                                   fontFamily:
// //                                                                       'Amiri',
// //                                                                   fontWeight:
// //                                                                       FontWeight
// //                                                                           .bold,
// //                                                                   color:
// //                                                                       Colors
// //                                                                           .purple
// //                                                                           .shade900,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                             DataCell(
// //                                                               Text(
// //                                                                 NumberFormat(
// //                                                                   '#,###',
// //                                                                 ).format(
// //                                                                   monthEntry
// //                                                                       .value,
// //                                                                 ),
// //                                                                 style: TextStyle(
// //                                                                   fontSize: 16,
// //                                                                   fontFamily:
// //                                                                       'Amiri',
// //                                                                   fontWeight:
// //                                                                       FontWeight
// //                                                                           .bold,
// //                                                                   color:
// //                                                                       Colors
// //                                                                           .green
// //                                                                           .shade900,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                           ],
// //                                                         );
// //                                                       }).toList(),
// //                                                 ),
// //                                               ),
// //                                             ],
// //                                           ),
// //                                         ),
// //                                       );
// //                                     }).toList(),
// //                                   ],
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //       ),
// //       floatingActionButton: Column(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         children: [
// //           // FloatingActionButton(mini: true,
// //           //   onPressed: _fetchPaymentData,
// //           //   child: const Icon(Icons.refresh, size: 30),
// //           //   backgroundColor: Colors.blue.shade800,
// //           // ),
// //           // const SizedBox(height: 10),
// //           FloatingActionButton(
// //             mini: true,
// //             heroTag: 'pdf_button',
// //             onPressed: generateInstallmentPDF,
// //             child: const Icon(Icons.picture_as_pdf, size: 30),
// //             backgroundColor: Colors.red,
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class InstallmentImport extends StatefulWidget {
//   const InstallmentImport({super.key});

//   @override
//   _InstallmentImportState createState() => _InstallmentImportState();
// }

// class _InstallmentImportState extends State<InstallmentImport> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // بيانات الصفحة الرئيسية
//   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
//   Map<int, double> yearlyTotals = {};
//   bool isLoading = true;
//   double totalOverall = 0.0;

//   // الخط العربي
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   // البحث
//   bool _isSearching = false;
//   List<Map<String, dynamic>> _searchResults = [];
//   int? _selectedYear;
//   int? _selectedMonth;

//   @override
//   void initState() {
//     super.initState();
//     _fetchPaymentData();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }

//   // ============================ الخط العربي ============================
//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       if (!mounted) return;
//       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   // // ============================ جلب البيانات الرئيسية ============================
//   // Future<void> _fetchPaymentData() async {
//   //   try {
//   //     final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//   //     final Map<int, double> tempYearlyTotals = {};
//   //     double tempOverallTotal = 0.0;

//   //     // ✅ استعلام واحد يجيب كل المدفوعات من كل الفروع
//   //     final paymentsSnapshot =
//   //         await _firestore
//   //             .collectionGroup('payments')
//   //             .where('payment_amount', isGreaterThan: 0)
//   //             .get();

//   //     debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

//   //     for (final paymentDoc in paymentsSnapshot.docs) {
//   //       // التأكد من أن المستند ينتمي للمجموعات المطلوبة فقط
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       final parentCollection = pathSegments[pathSegments.length - 3];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       final paymentData = paymentDoc.data();
//   //       final monthName = paymentData['month_name'] as String? ?? '';
//   //       final paymentAmount =
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//   //       final parts = monthName.split('/');
//   //       if (parts.length == 2) {
//   //         final month = int.tryParse(parts[0]) ?? 0;
//   //         final year = int.tryParse(parts[1]) ?? 0;

//   //         if (month > 0 && month <= 12 && year > 0) {
//   //           if (!tempYearlyMonthlyPayments.containsKey(year)) {
//   //             tempYearlyMonthlyPayments[year] = {};
//   //             for (int m = 1; m <= 12; m++) {
//   //               tempYearlyMonthlyPayments[year]![m] = 0.0;
//   //             }
//   //             tempYearlyTotals[year] = 0.0;
//   //           }

//   //           tempYearlyMonthlyPayments[year]![month] =
//   //               (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//   //               paymentAmount;
//   //           tempYearlyTotals[year] =
//   //               (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//   //           tempOverallTotal += paymentAmount;
//   //         }
//   //       }
//   //     }

//   //     final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
//   //     final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
//   //     final Map<int, double> sortedYearlyTotals = {};

//   //     for (final year in sortedYears) {
//   //       sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
//   //       sortedYearlyTotals[year] = tempYearlyTotals[year]!;
//   //     }

//   //     if (!mounted) return;

//   //     setState(() {
//   //       yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//   //       yearlyTotals = sortedYearlyTotals;
//   //       totalOverall = tempOverallTotal;
//   //       isLoading = false;
//   //     });
//   //   } catch (e) {
//   //     if (!mounted) return;
//   //     setState(() => isLoading = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//   //   }
//   // }
//   Future<void> _fetchPaymentData() async {
//     try {
//       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//       final Map<int, double> tempYearlyTotals = {};
//       double tempOverallTotal = 0.0;

//       final paymentsSnapshot =
//           await _firestore
//               .collectionGroup('payments')
//               .where('payment_amount', isGreaterThan: 0)
//               .get();

//       debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

//       for (final paymentDoc in paymentsSnapshot.docs) {
//         final pathSegments = paymentDoc.reference.path.split('/');
//         if (pathSegments.length < 4) continue;

//         // ✅ التصحيح هنا: اسم المجموعة الأصلي موجود في [0]
//         final parentCollection = pathSegments[0];
//         if (parentCollection != 'installments' &&
//             parentCollection != 'ex_installments') {
//           continue;
//         }

//         final paymentData = paymentDoc.data();
//         final monthName = paymentData['month_name'] as String? ?? '';
//         final paymentAmount =
//             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//         final parts = monthName.split('/');
//         if (parts.length == 2) {
//           final month = int.tryParse(parts[0]) ?? 0;
//           final year = int.tryParse(parts[1]) ?? 0;

//           if (month > 0 && month <= 12 && year > 0) {
//             if (!tempYearlyMonthlyPayments.containsKey(year)) {
//               tempYearlyMonthlyPayments[year] = {};
//               for (int m = 1; m <= 12; m++) {
//                 tempYearlyMonthlyPayments[year]![m] = 0.0;
//               }
//               tempYearlyTotals[year] = 0.0;
//             }

//             tempYearlyMonthlyPayments[year]![month] =
//                 (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//                 paymentAmount;
//             tempYearlyTotals[year] =
//                 (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//             tempOverallTotal += paymentAmount;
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

//       if (!mounted) return;

//       setState(() {
//         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//         yearlyTotals = sortedYearlyTotals;
//         totalOverall = tempOverallTotal;
//         isLoading = false;
//       });
//     } catch (e) {
//       debugPrint('❌ خطأ: $e');
//       if (!mounted) return;
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//     }
//   }

//   // ============================ البحث بالشهر ============================
//   Future<void> _openSearchDialog() async {
//     // لو مفيش سنوات، اعرض رسالة
//     if (yearlyTotals.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('لا توجد بيانات للبحث فيها')),
//       );
//       return;
//     }

//     final years = yearlyTotals.keys.toList()..sort();

//     int? tempYear = _selectedYear ?? years.last;
//     int? tempMonth = _selectedMonth ?? 1;

//     final result = await showDialog<Map<String, int>>(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             // الشهور المتاحة للسنة المختارة (اللي فيها مبالغ > 0)
//             final availableMonths = <int>[];
//             final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
//             for (int m = 1; m <= 12; m++) {
//               if ((yearMonths[m] ?? 0) > 0) {
//                 availableMonths.add(m);
//               }
//             }

//             // لو الشهر الحالي مش متاح، اختر أول شهر متاح
//             if (availableMonths.isNotEmpty &&
//                 !availableMonths.contains(tempMonth)) {
//               tempMonth = availableMonths.first;
//             }

//             return AlertDialog(
//               title: const Text(
//                 'بحث عن مدفوعات شهر',
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // اختيار السنة
//                   DropdownButtonFormField<int>(
//                     value: tempYear,
//                     decoration: const InputDecoration(
//                       labelText: 'السنة',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.calendar_today),
//                     ),
//                     items:
//                         years
//                             .map(
//                               (y) => DropdownMenuItem(
//                                 value: y,
//                                 child: Text(
//                                   y.toString(),
//                                   style: const TextStyle(fontFamily: 'Amiri'),
//                                 ),
//                               ),
//                             )
//                             .toList(),
//                     onChanged: (value) {
//                       setDialogState(() {
//                         tempYear = value;
//                         // إعادة تعيين الشهر لأول شهر متاح
//                         final newMonths = <int>[];
//                         final yMonths = yearlyMonthlyPayments[tempYear] ?? {};
//                         for (int m = 1; m <= 12; m++) {
//                           if ((yMonths[m] ?? 0) > 0) newMonths.add(m);
//                         }
//                         tempMonth = newMonths.isNotEmpty ? newMonths.first : 1;
//                       });
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   // اختيار الشهر
//                   DropdownButtonFormField<int>(
//                     value: tempMonth,
//                     decoration: const InputDecoration(
//                       labelText: 'الشهر',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.date_range),
//                     ),
//                     items:
//                         availableMonths
//                             .map(
//                               (m) => DropdownMenuItem(
//                                 value: m,
//                                 child: Text(
//                                   _monthNameAr(m),
//                                   style: const TextStyle(fontFamily: 'Amiri'),
//                                 ),
//                               ),
//                             )
//                             .toList(),
//                     onChanged: (value) {
//                       setDialogState(() => tempMonth = value);
//                     },
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text(
//                     'إلغاء',
//                     style: TextStyle(fontFamily: 'Amiri'),
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed:
//                       (tempYear != null && tempMonth != null)
//                           ? () => Navigator.pop(context, {
//                             'year': tempYear!,
//                             'month': tempMonth!,
//                           })
//                           : null,
//                   icon: const Icon(Icons.search),
//                   label: const Text(
//                     'بحث',
//                     style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade800,
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );

//     if (result == null) return;

//     setState(() {
//       _selectedYear = result['year'];
//       _selectedMonth = result['month'];
//     });

//     await _searchMonthPayments(result['year']!, result['month']!);
//   }

//   // Future<void> _searchMonthPayments(int year, int month) async {
//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = [];
//   //   });

//   //   try {
//   //     // ✅ نبحث عن الصيغتين المحتملتين
//   //     final paddedMonthName =
//   //         '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
//   //     final normalMonthName = '$month/$year'; // 7/2018

//   //     debugPrint('🔍 نبحث عن: "$paddedMonthName" و "$normalMonthName"');

//   //     // ✅ استعلامين بالتوازي (أسرع من التسلسل)
//   //     final snapshots = await Future.wait([
//   //       _firestore
//   //           .collectionGroup('payments')
//   //           .where('month_name', isEqualTo: paddedMonthName)
//   //           .where('payment_amount', isGreaterThan: 0)
//   //           .get(),
//   //       _firestore
//   //           .collectionGroup('payments')
//   //           .where('month_name', isEqualTo: normalMonthName)
//   //           .where('payment_amount', isGreaterThan: 0)
//   //           .get(),
//   //     ]);

//   //     // ✅ دمج النتائج
//   //     final allDocs = <QueryDocumentSnapshot>[
//   //       ...snapshots[0].docs,
//   //       ...snapshots[1].docs,
//   //     ];

//   //     debugPrint('✅ نتائج البحث: ${allDocs.length}');

//   //     final List<Map<String, dynamic>> results = [];

//   //     for (final paymentDoc in allDocs) {
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       // ✅ التصحيح: اسم المجموعة الأصلي في [0]
//   //       final parentCollection = pathSegments[0];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       // ✅ التصحيح: customerId في [1]
//   //       final customerId = pathSegments[1];

//   //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

//   //       // ✅ نستخدم amount_paid (المبلغ المدفوع فعلاً)
//   //       final amountPaid =
//   //           (paymentData['amount_paid'] as num?)?.toDouble() ??
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ??
//   //           0.0;

//   //       final paymentDate = paymentData['payment_date'];

//   //       // ✅ جلب اسم العميل
//   //       String customerName = 'غير معروف';
//   //       try {
//   //         final customerDoc =
//   //             await _firestore
//   //                 .collection(parentCollection)
//   //                 .doc(customerId)
//   //                 .get();

//   //         if (customerDoc.exists) {
//   //           final cData = customerDoc.data();
//   //           final name = cData?['customer_name'] as String?;
//   //           if (name != null && name.trim().isNotEmpty) {
//   //             customerName = name.trim();
//   //           }
//   //         }
//   //       } catch (e) {
//   //         debugPrint('⚠️ خطأ في جلب اسم العميل: $e');
//   //       }

//   //       // ✅ تحويل التاريخ (يدعم Timestamp و String)
//   //       String dateStr = '-';
//   //       DateTime? dateObj;
//   //       if (paymentDate is Timestamp) {
//   //         dateObj = paymentDate.toDate();
//   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
//   //         try {
//   //           dateObj = DateTime.parse(paymentDate);
//   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //         } catch (_) {
//   //           dateStr = paymentDate;
//   //         }
//   //       }

//   //       results.add({
//   //         'customer_name': customerName,
//   //         'amount_paid': amountPaid,
//   //         'payment_date_str': dateStr,
//   //         'payment_date_obj': dateObj,
//   //         'customer_id': customerId,
//   //         'source': parentCollection,
//   //       });
//   //     }

//   //     // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
//   //     results.sort((a, b) {
//   //       final da = a['payment_date_obj'] as DateTime?;
//   //       final db = b['payment_date_obj'] as DateTime?;
//   //       if (da == null && db == null) return 0;
//   //       if (da == null) return 1;
//   //       if (db == null) return -1;
//   //       return da.compareTo(db);
//   //     });

//   //     if (!mounted) return;
//   //     setState(() {
//   //       _searchResults = results;
//   //       _isSearching = false;
//   //     });

//   //     if (results.isEmpty) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(
//   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//   //         ),
//   //       );
//   //     }
//   //   } catch (e) {
//   //     debugPrint('❌ خطأ في البحث: $e');
//   //     if (!mounted) return;
//   //     setState(() => _isSearching = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//   //   }
//   // }
//   Future<void> _searchMonthPayments(int year, int month) async {
//     setState(() {
//       _isSearching = true;
//       _searchResults = [];
//     });

//     try {
//       // ✅ الصيغتين المحتملتين للشهر
//       final paddedMonthName =
//           '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
//       final normalMonthName = '$month/$year'; // 7/2018

//       debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

//       // ✅ استعلامين بالتوازي
//       final snapshots = await Future.wait([
//         _firestore
//             .collectionGroup('payments')
//             .where('month_name', isEqualTo: paddedMonthName)
//             .get(),
//         _firestore
//             .collectionGroup('payments')
//             .where('month_name', isEqualTo: normalMonthName)
//             .get(),
//       ]);

//       final allDocs = <QueryDocumentSnapshot>[
//         ...snapshots[0].docs,
//         ...snapshots[1].docs,
//       ];

//       debugPrint('✅ نتائج البحث الخام: ${allDocs.length}');

//       // ============================================================
//       // ✅ الخطوة 1: جمع الـ customerIds الفريدة + raw payments
//       // ============================================================
//       final Set<String> uniqueCustomerKeys = {};
//       final List<Map<String, dynamic>> rawPayments = [];

//       for (final paymentDoc in allDocs) {
//         final pathSegments = paymentDoc.reference.path.split('/');
//         if (pathSegments.length < 4) continue;

//         final parentCollection = pathSegments[0];
//         if (parentCollection != 'installments' &&
//             parentCollection != 'ex_installments') {
//           continue;
//         }

//         final customerId = pathSegments[1];
//         final paymentData = paymentDoc.data() as Map<String, dynamic>;

//         // ✅ تصحيح: نستخدم payment_amount مش amount_paid
//         final paymentAmount =
//             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//         // فلترة المدفوعات اللي مبلغها <= 0
//         if (paymentAmount <= 0) continue;

//         final customerKey = '$parentCollection/$customerId';
//         uniqueCustomerKeys.add(customerKey);

//         rawPayments.add({
//           'customer_key': customerKey,
//           'customer_id': customerId,
//           'parent_collection': parentCollection,
//           'payment_amount': paymentAmount,
//           'payment_date': paymentData['payment_date'],
//         });
//       }

//       debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
//       debugPrint('✅ عملاء فريدين: ${uniqueCustomerKeys.length}');

//       // ============================================================
//       // ✅ الخطوة 2: جيب كل أسماء العملاء بالتوازي
//       // ============================================================
//       final customerKeysList = uniqueCustomerKeys.toList();

//       final customerDocs = await Future.wait(
//         customerKeysList.map((key) {
//           final parts = key.split('/');
//           return _firestore.collection(parts[0]).doc(parts[1]).get();
//         }),
//       );

//       // ابني Map للأسماء
//       final Map<String, String> customerNamesMap = {};
//       for (int i = 0; i < customerKeysList.length; i++) {
//         final doc = customerDocs[i];
//         if (doc.exists) {
//           final name = (doc.data()?['customer_name'] as String?)?.trim();
//           customerNamesMap[customerKeysList[i]] =
//               (name != null && name.isNotEmpty) ? name : 'غير معروف';
//         } else {
//           customerNamesMap[customerKeysList[i]] = 'غير معروف';
//         }
//       }

//       // ============================================================
//       // ✅ الخطوة 3: ابني النتائج النهائية
//       // ============================================================
//       final List<Map<String, dynamic>> results = [];

//       for (final raw in rawPayments) {
//         final paymentDate = raw['payment_date'];

//         String dateStr = '-';
//         DateTime? dateObj;
//         if (paymentDate is Timestamp) {
//           dateObj = paymentDate.toDate();
//           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//         } else if (paymentDate is String && paymentDate.isNotEmpty) {
//           try {
//             dateObj = DateTime.parse(paymentDate);
//             dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//           } catch (_) {
//             dateStr = paymentDate;
//           }
//         }

//         results.add({
//           'customer_name': customerNamesMap[raw['customer_key']] ?? 'غير معروف',
//           'amount_paid': raw['payment_amount'], // ✅ الاسم هنا للعرض فقط
//           'payment_date_str': dateStr,
//           'payment_date_obj': dateObj,
//         });
//       }

//       // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
//       results.sort((a, b) {
//         final da = a['payment_date_obj'] as DateTime?;
//         final db = b['payment_date_obj'] as DateTime?;
//         if (da == null && db == null) return 0;
//         if (da == null) return 1;
//         if (db == null) return -1;
//         return da.compareTo(db);
//       });

//       if (!mounted) return;
//       setState(() {
//         _searchResults = results;
//         _isSearching = false;
//       });

//       if (results.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//           ),
//         );
//       } else {
//         debugPrint('🎉 تم العثور على ${results.length} مدفوعة');
//       }
//     } catch (e) {
//       debugPrint('❌ خطأ في البحث: $e');
//       if (!mounted) return;
//       setState(() => _isSearching = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//     }
//   }
//   // Future<void> _searchMonthPayments(int year, int month) async {
//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = [];
//   //   });

//   //   try {
//   //     final monthName = '$month/$year';

//   //     // ✅ استعلام Collection Group مع فلترة بالشهر
//   //     final paymentsSnapshot =
//   //         await _firestore
//   //             .collectionGroup('payments')
//   //             .where('month_name', isEqualTo: monthName)
//   //             .where('payment_amount', isGreaterThan: 0)
//   //             .orderBy('payment_amount')
//   //             .orderBy('payment_date', descending: false)
//   //             .get();

//   //     debugPrint('✅ نتائج البحث: ${paymentsSnapshot.docs.length}');

//   //     final List<Map<String, dynamic>> results = [];

//   //     for (final paymentDoc in paymentsSnapshot.docs) {
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       // final parentCollection = pathSegments[pathSegments.length - 3];
//   //       final parentCollection = pathSegments[0];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       // customerId موجود في المسار: collection/{customerId}/payments/{paymentId}
//   //       final customerId = pathSegments[pathSegments.length - 2];

//   //       final paymentData = paymentDoc.data();
//   //       final paymentAmount =
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
//   //       final paymentDate = paymentData['payment_date'];

//   //       // جلب اسم العميل
//   //       String customerName = 'غير معروف';
//   //       try {
//   //         final customerDoc =
//   //             await _firestore
//   //                 .collection(parentCollection)
//   //                 .doc(customerId)
//   //                 .get();

//   //         if (customerDoc.exists) {
//   //           final cData = customerDoc.data();
//   //           customerName =
//   //               (cData?['customer_name'] as String?)?.trim().isNotEmpty == true
//   //                   ? cData!['customer_name'] as String
//   //                   : 'غير معروف';
//   //         }
//   //       } catch (e) {
//   //         debugPrint('خطأ في جلب اسم العميل: $e');
//   //       }

//   //       // تحويل التاريخ
//   //       String dateStr = '-';
//   //       DateTime? dateObj;
//   //       if (paymentDate is Timestamp) {
//   //         dateObj = paymentDate.toDate();
//   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
//   //         try {
//   //           dateObj = DateTime.parse(paymentDate);
//   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //         } catch (_) {
//   //           dateStr = paymentDate;
//   //         }
//   //       }

//   //       results.add({
//   //         'customer_name': customerName,
//   //         'amount_paid': paymentAmount,
//   //         'payment_date_str': dateStr,
//   //         'payment_date_obj': dateObj,
//   //         'customer_id': customerId,
//   //         'source': parentCollection,
//   //       });
//   //     }

//   //     // ترتيب حسب التاريخ (من الأقدم للأحدث) - في حالة payment_date مش موجود
//   //     results.sort((a, b) {
//   //       final da = a['payment_date_obj'] as DateTime?;
//   //       final db = b['payment_date_obj'] as DateTime?;
//   //       if (da == null && db == null) return 0;
//   //       if (da == null) return 1;
//   //       if (db == null) return -1;
//   //       return da.compareTo(db);
//   //     });

//   //     if (!mounted) return;
//   //     setState(() {
//   //       _searchResults = results;
//   //       _isSearching = false;
//   //     });

//   //     if (results.isEmpty) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(
//   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//   //         ),
//   //       );
//   //     }
//   //   } catch (e) {
//   //     debugPrint('❌ خطأ في البحث: $e');
//   //     if (!mounted) return;
//   //     setState(() => _isSearching = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//   //   }
//   // }

//   String _monthNameAr(int month) {
//     const names = [
//       'يناير',
//       'فبراير',
//       'مارس',
//       'أبريل',
//       'مايو',
//       'يونيو',
//       'يوليو',
//       'أغسطس',
//       'سبتمبر',
//       'أكتوبر',
//       'نوفمبر',
//       'ديسمبر',
//     ];
//     if (month >= 1 && month <= 12) return names[month - 1];
//     return month.toString();
//   }

//   // ============================ PDF الجدول ============================
//   Future<void> _generateSearchResultsPDF() async {
//     debugPrint('🚀 بدء إنشاء PDF...');

//     // ✅ التحقق 1: الخط العربي
//     if (_arabicFont == null) {
//       debugPrint('❌ الخط العربي غير محمل');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       await _loadArabicFont();
//       if (_arabicFont == null) return;
//     }

//     // ✅ التحقق 2: وجود نتائج
//     if (_searchResults.isEmpty) {
//       debugPrint('❌ لا توجد نتائج');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('لا توجد نتائج لتصديرها'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//         // maxPages: 1000,
//       );

//       final totalAmount = _searchResults.fold<double>(
//         0.0,
//         (sum, item) => sum + (item['amount_paid'] as double),
//       );

//       // ✅ تقسيم النتائج على صفحات
//       const int rowsPerPage = 25;
//       final int totalPages = (_searchResults.length / rowsPerPage).ceil();

//       debugPrint('📄 عدد النتائج: ${_searchResults.length}');
//       debugPrint('📄 عدد الصفحات المتوقعة: $totalPages');

//       for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
//         final startIndex = pageIndex * rowsPerPage;
//         final endIndex = (startIndex + rowsPerPage).clamp(
//           0,
//           _searchResults.length,
//         );
//         final pageRows = _searchResults.sublist(startIndex, endIndex);

//         pdf.addPage(
//           pdfLib.Page(
//             pageFormat: PdfPageFormat.a4,
//             margin: const pdfLib.EdgeInsets.all(32),
//             build: (context) {
//               return pdfLib.Directionality(
//                 textDirection: pdfLib.TextDirection.rtl,
//                 child: pdfLib.Column(
//                   crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
//                   children: [
//                     // ===== رأس الصفحة =====
//                     pdfLib.Center(
//                       child: pdfLib.Text(
//                         'تقرير مدفوعات شهر ${_monthNameAr(_selectedMonth!)} $_selectedYear',
//                         style: pdfLib.TextStyle(
//                           fontSize: 20,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 8),
//                     pdfLib.Center(
//                       child: pdfLib.Text(
//                         'صفحة ${pageIndex + 1} من $totalPages',
//                         style: pdfLib.TextStyle(
//                           fontSize: 11,
//                           color: PdfColors.grey700,
//                         ),
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 12),

//                     // ===== ملخص في الصفحة الأولى =====
//                     if (pageIndex == 0) ...[
//                       pdfLib.Container(
//                         padding: const pdfLib.EdgeInsets.all(10),
//                         decoration: pdfLib.BoxDecoration(
//                           color: PdfColors.green50,
//                           border: pdfLib.Border.all(color: PdfColors.green),
//                         ),
//                         child: pdfLib.Row(
//                           mainAxisAlignment:
//                               pdfLib.MainAxisAlignment.spaceBetween,
//                           children: [
//                             pdfLib.Text(
//                               'عدد المدفوعات: ${_searchResults.length}',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: pdfLib.FontWeight.bold,
//                               ),
//                             ),
//                             pdfLib.Text(
//                               'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: pdfLib.FontWeight.bold,
//                                 color: PdfColors.green900,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 12),
//                     ],

//                     // ===== الجدول =====
//                     pdfLib.Expanded(
//                       child: pdfLib.Table(
//                         border: pdfLib.TableBorder.all(
//                           color: PdfColors.grey700,
//                         ),
//                         columnWidths: {
//                           0: pdfLib.FlexColumnWidth(1),
//                           1: pdfLib.FlexColumnWidth(4),
//                           2: pdfLib.FlexColumnWidth(2),
//                           3: pdfLib.FlexColumnWidth(2.5),
//                         },
//                         children: [
//                           pdfLib.TableRow(
//                             decoration: pdfLib.BoxDecoration(
//                               color: PdfColors.blue100,
//                             ),
//                             children: [
//                               _pdfHeaderCell('م'),
//                               _pdfHeaderCell('اسم العميل'),
//                               _pdfHeaderCell('المبلغ'),
//                               _pdfHeaderCell('تاريخ السداد'),
//                             ],
//                           ),
//                           ...List.generate(pageRows.length, (i) {
//                             final item = pageRows[i];
//                             final globalIndex = startIndex + i + 1;
//                             return pdfLib.TableRow(
//                               children: [
//                                 _pdfDataCell('$globalIndex', PdfColors.black),
//                                 _pdfDataCell(
//                                   item['customer_name'] as String,
//                                   PdfColors.black,
//                                 ),
//                                 _pdfDataCell(
//                                   NumberFormat(
//                                     '#,###',
//                                   ).format(item['amount_paid'] as double),
//                                   PdfColors.green900,
//                                 ),
//                                 _pdfDataCell(
//                                   item['payment_date_str'] as String,
//                                   PdfColors.black,
//                                 ),
//                               ],
//                             );
//                           }),
//                         ],
//                       ),
//                     ),

//                     // ===== تذييل الصفحة =====
//                     pdfLib.SizedBox(height: 8),
//                     pdfLib.Text(
//                       ' م. محمد ابراهيم - 20 1557069620',
//                       style: pdfLib.TextStyle(
//                         fontSize: 9,
//                         color: PdfColors.grey700,
//                       ),
//                       textAlign: pdfLib.TextAlign.center,
//                     ),
//                     pdfLib.SizedBox(height: 4),
//                     pdfLib.Text(
//                       'تم إنشاء التقرير بتاريخ: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())}',
//                       style: pdfLib.TextStyle(
//                         fontSize: 9,
//                         color: PdfColors.grey700,
//                       ),
//                       textAlign: pdfLib.TextAlign.center,
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       }

//       debugPrint('✅ تم إنشاء PDF بعدد صفحات: $totalPages');

//       final bytes = await pdf.save();
//       debugPrint('✅ حجم الـ PDF: ${bytes.length} bytes');

//       // ============================================================
//       // ✅ الحفظ: استخدام FilePicker لاختيار مكان الحفظ
//       // ============================================================
//       final suggestedFileName =
//           'مدفوعات_${_monthNameAr(_selectedMonth!)}_$_selectedYear.pdf';

//       String? outputFile;

//       try {
//         // ⚠️ ملاحظة: على الويب، FilePicker.saveFile بيرجع null دايماً
//         // لكن بيقوم بتنزيل الملف تلقائياً
//         outputFile = await FilePicker.platform.saveFile(
//           dialogTitle: 'اختر مكان حفظ ملف PDF',
//           fileName: suggestedFileName,
//           type: FileType.custom,
//           allowedExtensions: ['pdf'],
//           bytes: bytes, // ✅ تمرير البايتات للحفظ المباشر
//         );
//       } catch (e) {
//         debugPrint('⚠️ خطأ في FilePicker: $e');
//         // لو فشل FilePicker، نرجع لـ Printing.sharePdf كخطة بديلة
//         await Printing.sharePdf(bytes: bytes, filename: suggestedFileName);
//         if (!mounted) return;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم فتح نافذة المشاركة (الطريقة البديلة)'),
//             backgroundColor: Colors.blue,
//           ),
//         );
//         return;
//       }

//       if (!mounted) return;

//       if (outputFile == null) {
//         // المستخدم ألغى الحفظ أو إحنا على الويب
//         debugPrint('ℹ️ لم يتم إرجاع مسار (إلغاء أو ويب)');
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       } else {
//         // ✅ تم الحفظ بنجاح في المسار المحدد
//         debugPrint('✅ تم حفظ الملف في: $outputFile');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('تم حفظ الملف بنجاح ✅'),
//             backgroundColor: Colors.green,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } catch (e, stackTrace) {
//       debugPrint('❌ خطأ في PDF: $e');
//       debugPrint('📍 Stack: $stackTrace');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('حدث خطأ في إنشاء PDF: $e'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 5),
//         ),
//       );
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _pdfHeaderCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 13,
//           color: PdfColors.blue900,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _pdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 11,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // ============================ PDF الصفحة الرئيسية ============================
//   Future<void> generateInstallmentPDF() async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//       );

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           build:
//               (context) => [
//                 pdfLib.Directionality(
//                   textDirection: pdfLib.TextDirection.rtl,
//                   child: pdfLib.Column(
//                     children: [
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الوارد من الاقساط',
//                           style: pdfLib.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.green,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 20),
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
//                           style: pdfLib.TextStyle(
//                             fontSize: 20,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Text(
//                         'اجمالي الأعوام',
//                         style: pdfLib.TextStyle(
//                           fontSize: 18,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 10),
//                       _buildYearlyTotalsTablePdf(),
//                       pdfLib.SizedBox(height: 30),
//                       ..._buildYearlyDetailsTablesPdf(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _buildYearlyTotalsTablePdf() {
//     return pdfLib.Container(
//       margin: const pdfLib.EdgeInsets.only(bottom: 20),
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(2),
//           1: pdfLib.FlexColumnWidth(3),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//             children: [
//               _buildPdfHeaderCell('العام', PdfColors.blue800),
//               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
//             ],
//           ),
//           ...yearlyTotals.entries.map((entry) {
//             return pdfLib.TableRow(
//               children: [
//                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
//                 _buildPdfDataCell(
//                   NumberFormat('#,###').format(entry.value),
//                   PdfColors.black,
//                 ),
//               ],
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
//     return yearlyMonthlyPayments.entries.map((yearEntry) {
//       return pdfLib.Column(
//         children: [
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Container(
//             padding: const pdfLib.EdgeInsets.all(8),
//             decoration: pdfLib.BoxDecoration(
//               color: PdfColors.blue50,
//               border: pdfLib.Border.all(color: PdfColors.blue800),
//             ),
//             child: pdfLib.Row(
//               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
//               children: [
//                 pdfLib.Text(
//                   'سنة ${yearEntry.key}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//                 pdfLib.Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.grey),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(2),
//               1: pdfLib.FlexColumnWidth(3),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   _buildPdfHeaderCell('الشهر', PdfColors.red),
//                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
//                 ],
//               ),
//               ...yearEntry.value.entries.map((monthEntry) {
//                 return pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(
//                       monthEntry.key.toString(),
//                       PdfColors.purple900,
//                     ),
//                     _buildPdfDataCell(
//                       NumberFormat('#,###').format(monthEntry.value),
//                       PdfColors.green900,
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ],
//           ),
//         ],
//       );
//     }).toList();
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 14,
//           color: color,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 12,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // ============================ واجهة المستخدم ============================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'الوارد من الأقساط',
//           style: TextStyle(
//             fontSize: 30,
//             fontWeight: FontWeight.bold,
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//         actions: [
//           // زر البحث
//           IconButton(
//             icon: const Icon(Icons.search, color: Colors.white, size: 28),
//             tooltip: 'بحث عن مدفوعات شهر',
//             onPressed: _openSearchDialog,
//           ),
//         ],
//       ),
//       body: Container(
//         padding: const EdgeInsets.all(16),
//         child:
//             isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : Column(
//                   children: [
//                     // شريط الإجمالي الكلي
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
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                           Text(
//                             NumberFormat('#,###').format(totalOverall),
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // شريط نتائج البحث (لو موجود)
//                     if (_isSearching)
//                       const Padding(
//                         padding: EdgeInsets.all(16),
//                         child: CircularProgressIndicator(),
//                       )
//                     else if (_searchResults.isNotEmpty)
//                       _buildSearchResultsSection(),
//                     // الجدول الرئيسي
//                     Expanded(child: _buildMainContent()),
//                   ],
//                 ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         mini: true,
//         heroTag: 'pdf_button',
//         onPressed: generateInstallmentPDF,
//         child:
//             _isGeneratingPdf
//                 ? const CircularProgressIndicator(color: Colors.white)
//                 : const Icon(Icons.picture_as_pdf, size: 30),
//         backgroundColor: Colors.red,
//       ),
//     );
//   }

//   Widget _buildSearchResultsSection() {
//     final totalAmount = _searchResults.fold<double>(
//       0.0,
//       (sum, item) => sum + (item['amount_paid'] as double),
//     );

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.green.shade700, width: 2),
//         borderRadius: BorderRadius.circular(8),
//         color: Colors.green.shade50,
//       ),
//       child: Column(
//         children: [
//           // رأس القسم
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade700,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(6),
//                 topRight: Radius.circular(6),
//               ),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.search, color: Colors.white),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     'نتائج البحث: ${_monthNameAr(_selectedMonth!)} $_selectedYear',
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontFamily: 'Amiri',
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//                 // زر PDF للجدول
//                 ElevatedButton.icon(
//                   onPressed:
//                       _isGeneratingPdf ? null : _generateSearchResultsPDF,
//                   icon: const Icon(Icons.picture_as_pdf, size: 20),
//                   label: const Text(
//                     'PDF',
//                     style: TextStyle(fontFamily: 'Amiri'),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // زر إغلاق
//                 IconButton(
//                   icon: const Icon(Icons.close, color: Colors.white),
//                   onPressed: () {
//                     setState(() {
//                       _searchResults = [];
//                       _selectedYear = null;
//                       _selectedMonth = null;
//                     });
//                   },
//                 ),
//               ],
//             ),
//           ),
//           // ملخص
//           Container(
//             padding: const EdgeInsets.all(10),
//             color: Colors.green.shade100,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 Text(
//                   'عدد المدفوعات: ${_searchResults.length}',
//                   style: const TextStyle(
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
//                   style: TextStyle(
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                     color: Colors.green.shade900,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // الجدول
//           ConstrainedBox(
//             constraints: const BoxConstraints(maxHeight: 400),
//             child: SingleChildScrollView(
//               child: SizedBox(
//                 width: double.infinity,
//                 child: DataTable(
//                   columnSpacing: 20,
//                   horizontalMargin: 12,
//                   headingRowHeight: 50,
//                   dataRowHeight: 45,
//                   headingRowColor: WidgetStateProperty.all(
//                     Colors.green.shade100,
//                   ),
//                   columns: const [
//                     DataColumn(
//                       label: Text(
//                         'م',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'اسم العميل',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'المبلغ',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.green,
//                         ),
//                       ),
//                       numeric: true,
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'تاريخ السداد',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.blue,
//                         ),
//                       ),
//                     ),
//                   ],
//                   rows: List.generate(_searchResults.length, (index) {
//                     final item = _searchResults[index];
//                     return DataRow(
//                       cells: [
//                         DataCell(
//                           Text(
//                             '${index + 1}',
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             item['customer_name'] as String,
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             NumberFormat(
//                               '#,###',
//                             ).format(item['amount_paid'] as double),
//                             style: TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green.shade900,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             item['payment_date_str'] as String,
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   }),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMainContent() {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         // عمود الإجماليات
//         Expanded(
//           flex: 3,
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade400, width: 1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: SingleChildScrollView(
//               child: DataTable(
//                 columnSpacing: 20,
//                 horizontalMargin: 10,
//                 headingRowHeight: 60,
//                 dataRowHeight: 50,
//                 headingTextStyle: const TextStyle(
//                   fontSize: 25,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.red,
//                 ),
//                 dataTextStyle: const TextStyle(
//                   fontSize: 16,
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//                 columns: const [
//                   DataColumn(
//                     label: Text(
//                       'العام',
//                       style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       'الإجمالي',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.green,
//                         fontFamily: 'Amiri',
//                       ),
//                     ),
//                     numeric: true,
//                   ),
//                 ],
//                 rows:
//                     yearlyTotals.entries.map((entry) {
//                       return DataRow(
//                         cells: [
//                           DataCell(
//                             Text(
//                               entry.key.toString(),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontFamily: 'Amiri',
//                               ),
//                             ),
//                           ),
//                           DataCell(
//                             Text(
//                               NumberFormat('#,###').format(entry.value),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontFamily: 'Amiri',
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 16),
//         // عمود تفاصيل الشهور
//         Expanded(
//           flex: 7,
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade400, width: 1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   ...yearlyMonthlyPayments.entries.map((yearEntry) {
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 16.0),
//                       child: Container(
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: Colors.grey.shade300,
//                             width: 1,
//                           ),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(8),
//                               decoration: BoxDecoration(
//                                 color: Colors.blue.shade50,
//                                 borderRadius: const BorderRadius.only(
//                                   topLeft: Radius.circular(8),
//                                   topRight: Radius.circular(8),
//                                 ),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     'سنة ${yearEntry.key}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   Text(
//                                     'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             SingleChildScrollView(
//                               scrollDirection: Axis.horizontal,
//                               child: DataTable(
//                                 columnSpacing: 100,
//                                 horizontalMargin: 10,
//                                 headingRowHeight: 100,
//                                 dataRowHeight: 40,
//                                 headingTextStyle: const TextStyle(
//                                   fontSize: 20,
//                                   fontFamily: 'Amiri',
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.red,
//                                 ),
//                                 dataTextStyle: const TextStyle(
//                                   fontSize: 20,
//                                   fontFamily: 'Amiri',
//                                   color: Colors.green,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       'الشهر',
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         fontFamily: 'Amiri',
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.red,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       'المبلغ',
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         fontFamily: 'Amiri',
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.green,
//                                       ),
//                                     ),
//                                     numeric: true,
//                                   ),
//                                 ],
//                                 rows:
//                                     yearEntry.value.entries.map((monthEntry) {
//                                       return DataRow(
//                                         cells: [
//                                           DataCell(
//                                             Text(
//                                               monthEntry.key.toString(),
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Amiri',
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.purple.shade900,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               NumberFormat(
//                                                 '#,###',
//                                               ).format(monthEntry.value),
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Amiri',
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.green.shade900,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       );
//                                     }).toList(),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class InstallmentImport extends StatefulWidget {
// //   const InstallmentImport({super.key});

// //   @override
// //   _InstallmentImportState createState() => _InstallmentImportState();
// // }

// // class _InstallmentImportState extends State<InstallmentImport> {
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
// //   Map<int, double> yearlyTotals = {};
// //   bool isLoading = true;
// //   double totalOverall = 0.0;
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;
// //   Future? _fetchDataFuture;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchDataFuture = _fetchPaymentData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     _fetchDataFuture?.ignore();
// //     super.dispose();
// //   }

// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       if (!mounted) return;
// //       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
// //     }
// //   }

// //   Future<void> generateInstallmentPDF() async {
// //     if (_arabicFont == null) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     if (!mounted) return;
// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //       );

// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           build:
// //               (context) => [
// //                 pdfLib.Directionality(
// //                   textDirection: pdfLib.TextDirection.rtl,
// //                   child: pdfLib.Column(
// //                     children: [
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الوارد من الاقساط',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 24,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.green,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 20),
// //                       pdfLib.Center(
// //                         child: pdfLib.Text(
// //                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             color: PdfColors.black,
// //                           ),
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 30),
// //                       pdfLib.Text(
// //                         'اجمالي الأعوام',
// //                         style: pdfLib.TextStyle(
// //                           fontSize: 18,
// //                           fontWeight: pdfLib.FontWeight.bold,
// //                           color: PdfColors.blue800,
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 10),
// //                       _buildYearlyTotalsTablePdf(),
// //                       pdfLib.SizedBox(height: 30),
// //                       ..._buildYearlyDetailsTablesPdf(),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       if (!mounted) return;
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   pdfLib.Widget _buildYearlyTotalsTablePdf() {
// //     return pdfLib.Container(
// //       margin: const pdfLib.EdgeInsets.only(bottom: 20),
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(3),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('العام', PdfColors.blue800),
// //               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
// //             ],
// //           ),
// //           ...yearlyTotals.entries.map((entry) {
// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
// //                 _buildPdfDataCell(
// //                   NumberFormat('#,###').format(entry.value),
// //                   PdfColors.black,
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
// //     return yearlyMonthlyPayments.entries.map((yearEntry) {
// //       return pdfLib.Column(
// //         children: [
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Container(
// //             padding: const pdfLib.EdgeInsets.all(8),
// //             decoration: pdfLib.BoxDecoration(
// //               color: PdfColors.blue50,
// //               border: pdfLib.Border.all(color: PdfColors.blue800),
// //             ),
// //             child: pdfLib.Row(
// //               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
// //               children: [
// //                 pdfLib.Text(
// //                   'سنة ${yearEntry.key}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //                 pdfLib.Text(
// //                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                   style: pdfLib.TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: pdfLib.FontWeight.bold,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(2),
// //               1: pdfLib.FlexColumnWidth(3),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
// //                 children: [
// //                   _buildPdfHeaderCell('الشهر', PdfColors.red),
// //                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
// //                 ],
// //               ),
// //               ...yearEntry.value.entries.map((monthEntry) {
// //                 return pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(
// //                       monthEntry.key.toString(),
// //                       PdfColors.purple900,
// //                     ),
// //                     _buildPdfDataCell(
// //                       NumberFormat('#,###').format(monthEntry.value),
// //                       PdfColors.green900,
// //                     ),
// //                   ],
// //                 );
// //               }).toList(),
// //             ],
// //           ),
// //         ],
// //       );
// //     }).toList();
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 14,
// //           color: color,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontSize: 12,
// //           color: color,
// //           fontWeight: pdfLib.FontWeight.bold,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   Future<void> _fetchPaymentData() async {
// //     try {
// //       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
// //       final Map<int, double> tempYearlyTotals = {};
// //       double tempOverallTotal = 0.0;

// //       final collections = ['installments', 'ex_installments'];

// //       for (final collection in collections) {
// //         final customersSnapshot = await _firestore.collection(collection).get();

// //         for (final customerDoc in customersSnapshot.docs) {
// //           final paymentsSnapshot =
// //               await _firestore
// //                   .collection(collection)
// //                   .doc(customerDoc.id)
// //                   .collection('payments')
// //                   .where('payment_amount', isGreaterThan: 0)
// //                   .get();

// //           for (final paymentDoc in paymentsSnapshot.docs) {
// //             final paymentData = paymentDoc.data();
// //             final monthName = paymentData['month_name'] as String? ?? '';
// //             final paymentAmount =
// //                 (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

// //             final parts = monthName.split('/');
// //             if (parts.length == 2) {
// //               final month = int.tryParse(parts[0]) ?? 0;
// //               final year = int.tryParse(parts[1]) ?? 0;

// //               if (month > 0 && month <= 12 && year > 0) {
// //                 if (!tempYearlyMonthlyPayments.containsKey(year)) {
// //                   tempYearlyMonthlyPayments[year] = {};
// //                   for (int m = 1; m <= 12; m++) {
// //                     tempYearlyMonthlyPayments[year]![m] = 0.0;
// //                   }
// //                   tempYearlyTotals[year] = 0.0;
// //                 }

// //                 tempYearlyMonthlyPayments[year]![month] =
// //                     (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
// //                     paymentAmount;
// //                 tempYearlyTotals[year] =
// //                     (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
// //                 tempOverallTotal += paymentAmount;
// //               }
// //             }
// //           }
// //         }
// //       }

// //       final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
// //       final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
// //       final Map<int, double> sortedYearlyTotals = {};

// //       for (final year in sortedYears) {
// //         sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
// //         sortedYearlyTotals[year] = tempYearlyTotals[year]!;
// //       }

// //       if (!mounted) return;

// //       setState(() {
// //         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
// //         yearlyTotals = sortedYearlyTotals;
// //         totalOverall = tempOverallTotal;
// //         isLoading = false;
// //       });
// //     } catch (e) {
// //       if (!mounted) return;
// //       setState(() => isLoading = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'الوارد من الأقساط',
// //           style: TextStyle(
// //             fontSize: 30,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.yellow,
// //             fontFamily: 'Amiri',
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         centerTitle: true,
// //       ),
// //       body: Container(
// //         padding: const EdgeInsets.all(16),
// //         child:
// //             isLoading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : Column(
// //                   children: [
// //                     Container(
// //                       decoration: BoxDecoration(
// //                         border: Border.all(
// //                           color: Colors.blue.shade800,
// //                           width: 2,
// //                         ),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       padding: const EdgeInsets.all(16),
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           const Text(
// //                             'الإجمالي الكلي',
// //                             style: TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                           Text(
// //                             NumberFormat('#,###').format(totalOverall),
// //                             style: const TextStyle(
// //                               fontSize: 16,
// //                               fontFamily: 'Amiri',
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     Expanded(
// //                       child: Row(
// //                         crossAxisAlignment: CrossAxisAlignment.center,
// //                         children: [
// //                           Expanded(
// //                             flex: 3,
// //                             child: Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(
// //                                   color: Colors.grey.shade400,
// //                                   width: 1,
// //                                 ),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: SingleChildScrollView(
// //                                 child: DataTable(
// //                                   columnSpacing: 20,
// //                                   horizontalMargin: 10,
// //                                   headingRowHeight: 60,
// //                                   dataRowHeight: 50,
// //                                   headingTextStyle: const TextStyle(
// //                                     fontSize: 25,
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.red,
// //                                   ),
// //                                   dataTextStyle: const TextStyle(
// //                                     fontSize: 16,
// //                                     fontFamily: 'Amiri',
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.black,
// //                                   ),
// //                                   columns: const [
// //                                     DataColumn(
// //                                       label: Text(
// //                                         'العام',
// //                                         style: TextStyle(
// //                                           fontSize: 18,
// //                                           fontFamily: 'Amiri',
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataColumn(
// //                                       label: Text(
// //                                         'الإجمالي',
// //                                         style: TextStyle(
// //                                           fontSize: 18,
// //                                           color: Colors.green,
// //                                           fontFamily: 'Amiri',
// //                                         ),
// //                                       ),
// //                                       numeric: true,
// //                                     ),
// //                                   ],
// //                                   rows:
// //                                       yearlyTotals.entries.map((entry) {
// //                                         return DataRow(
// //                                           cells: [
// //                                             DataCell(
// //                                               Text(
// //                                                 entry.key.toString(),
// //                                                 style: TextStyle(
// //                                                   fontSize: 16,
// //                                                   fontFamily: 'Amiri',
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                             DataCell(
// //                                               Text(
// //                                                 NumberFormat(
// //                                                   '#,###',
// //                                                 ).format(entry.value),
// //                                                 style: TextStyle(
// //                                                   fontSize: 16,
// //                                                   fontFamily: 'Amiri',
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                           ],
// //                                         );
// //                                       }).toList(),
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 16),
// //                           Expanded(
// //                             flex: 7,
// //                             child: Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(
// //                                   color: Colors.grey.shade400,
// //                                   width: 1,
// //                                 ),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: SingleChildScrollView(
// //                                 child: Column(
// //                                   children: [
// //                                     ...yearlyMonthlyPayments.entries.map((
// //                                       yearEntry,
// //                                     ) {
// //                                       return Padding(
// //                                         padding: const EdgeInsets.only(
// //                                           bottom: 16.0,
// //                                         ),
// //                                         child: Container(
// //                                           decoration: BoxDecoration(
// //                                             border: Border.all(
// //                                               color: Colors.grey.shade300,
// //                                               width: 1,
// //                                             ),
// //                                             borderRadius: BorderRadius.circular(
// //                                               8,
// //                                             ),
// //                                           ),
// //                                           child: Column(
// //                                             children: [
// //                                               Container(
// //                                                 padding: const EdgeInsets.all(
// //                                                   8,
// //                                                 ),
// //                                                 decoration: BoxDecoration(
// //                                                   color: Colors.blue.shade50,
// //                                                   borderRadius:
// //                                                       const BorderRadius.only(
// //                                                         topLeft:
// //                                                             Radius.circular(8),
// //                                                         topRight:
// //                                                             Radius.circular(8),
// //                                                       ),
// //                                                 ),
// //                                                 child: Row(
// //                                                   mainAxisAlignment:
// //                                                       MainAxisAlignment
// //                                                           .spaceBetween,
// //                                                   children: [
// //                                                     Text(
// //                                                       'سنة ${yearEntry.key}',
// //                                                       style: const TextStyle(
// //                                                         fontSize: 16,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                       ),
// //                                                     ),
// //                                                     Text(
// //                                                       'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
// //                                                       style: const TextStyle(
// //                                                         fontSize: 16,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                       ),
// //                                                     ),
// //                                                   ],
// //                                                 ),
// //                                               ),
// //                                               SingleChildScrollView(
// //                                                 scrollDirection:
// //                                                     Axis.horizontal,
// //                                                 child: DataTable(
// //                                                   columnSpacing: 100,
// //                                                   horizontalMargin: 10,
// //                                                   headingRowHeight: 100,
// //                                                   dataRowHeight: 40,
// //                                                   headingTextStyle:
// //                                                       const TextStyle(
// //                                                         fontSize: 20,
// //                                                         fontFamily: 'Amiri',
// //                                                         fontWeight:
// //                                                             FontWeight.bold,
// //                                                         color: Colors.red,
// //                                                       ),
// //                                                   dataTextStyle:
// //                                                       const TextStyle(
// //                                                         fontSize: 20,
// //                                                         fontFamily: 'Amiri',
// //                                                         color: Colors.green,
// //                                                       ),
// //                                                   columns: const [
// //                                                     DataColumn(
// //                                                       label: Text(
// //                                                         'الشهر',
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           fontFamily: 'Amiri',
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           color: Colors.red,
// //                                                         ),
// //                                                       ),
// //                                                     ),
// //                                                     DataColumn(
// //                                                       label: Text(
// //                                                         'المبلغ',
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           fontFamily: 'Amiri',
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           color: Colors.green,
// //                                                         ),
// //                                                       ),
// //                                                       numeric: true,
// //                                                     ),
// //                                                   ],
// //                                                   rows:
// //                                                       yearEntry.value.entries.map((
// //                                                         monthEntry,
// //                                                       ) {
// //                                                         return DataRow(
// //                                                           cells: [
// //                                                             DataCell(
// //                                                               Text(
// //                                                                 monthEntry.key
// //                                                                     .toString(),
// //                                                                 style: TextStyle(
// //                                                                   fontSize: 16,
// //                                                                   fontFamily:
// //                                                                       'Amiri',
// //                                                                   fontWeight:
// //                                                                       FontWeight
// //                                                                           .bold,
// //                                                                   color:
// //                                                                       Colors
// //                                                                           .purple
// //                                                                           .shade900,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                             DataCell(
// //                                                               Text(
// //                                                                 NumberFormat(
// //                                                                   '#,###',
// //                                                                 ).format(
// //                                                                   monthEntry
// //                                                                       .value,
// //                                                                 ),
// //                                                                 style: TextStyle(
// //                                                                   fontSize: 16,
// //                                                                   fontFamily:
// //                                                                       'Amiri',
// //                                                                   fontWeight:
// //                                                                       FontWeight
// //                                                                           .bold,
// //                                                                   color:
// //                                                                       Colors
// //                                                                           .green
// //                                                                           .shade900,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                           ],
// //                                                         );
// //                                                       }).toList(),
// //                                                 ),
// //                                               ),
// //                                             ],
// //                                           ),
// //                                         ),
// //                                       );
// //                                     }).toList(),
// //                                   ],
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //       ),
// //       floatingActionButton: Column(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         children: [
// //           // FloatingActionButton(mini: true,
// //           //   onPressed: _fetchPaymentData,
// //           //   child: const Icon(Icons.refresh, size: 30),
// //           //   backgroundColor: Colors.blue.shade800,
// //           // ),
// //           // const SizedBox(height: 10),
// //           FloatingActionButton(
// //             mini: true,
// //             heroTag: 'pdf_button',
// //             onPressed: generateInstallmentPDF,
// //             child: const Icon(Icons.picture_as_pdf, size: 30),
// //             backgroundColor: Colors.red,
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class InstallmentImport extends StatefulWidget {
//   const InstallmentImport({super.key});

//   @override
//   _InstallmentImportState createState() => _InstallmentImportState();
// }

// class _InstallmentImportState extends State<InstallmentImport> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // بيانات الصفحة الرئيسية
//   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
//   Map<int, double> yearlyTotals = {};
//   bool isLoading = true;
//   double totalOverall = 0.0;

//   // الخط العربي
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   // البحث
//   bool _isSearching = false;
//   List<Map<String, dynamic>> _searchResults = [];
//   int? _selectedYear;
//   int? _selectedMonth;
//   final Map<String, String> _customerNameCache = {};

//   @override
//   void initState() {
//     super.initState();
//     _fetchPaymentData();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }

//   // ============================ الخط العربي ============================
//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       if (!mounted) return;
//       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   // // ============================ جلب البيانات الرئيسية ============================
//   // Future<void> _fetchPaymentData() async {
//   //   try {
//   //     final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//   //     final Map<int, double> tempYearlyTotals = {};
//   //     double tempOverallTotal = 0.0;

//   //     // ✅ استعلام واحد يجيب كل المدفوعات من كل الفروع
//   //     final paymentsSnapshot =
//   //         await _firestore
//   //             .collectionGroup('payments')
//   //             .where('payment_amount', isGreaterThan: 0)
//   //             .get();

//   //     debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

//   //     for (final paymentDoc in paymentsSnapshot.docs) {
//   //       // التأكد من أن المستند ينتمي للمجموعات المطلوبة فقط
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       final parentCollection = pathSegments[pathSegments.length - 3];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       final paymentData = paymentDoc.data();
//   //       final monthName = paymentData['month_name'] as String? ?? '';
//   //       final paymentAmount =
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//   //       final parts = monthName.split('/');
//   //       if (parts.length == 2) {
//   //         final month = int.tryParse(parts[0]) ?? 0;
//   //         final year = int.tryParse(parts[1]) ?? 0;

//   //         if (month > 0 && month <= 12 && year > 0) {
//   //           if (!tempYearlyMonthlyPayments.containsKey(year)) {
//   //             tempYearlyMonthlyPayments[year] = {};
//   //             for (int m = 1; m <= 12; m++) {
//   //               tempYearlyMonthlyPayments[year]![m] = 0.0;
//   //             }
//   //             tempYearlyTotals[year] = 0.0;
//   //           }

//   //           tempYearlyMonthlyPayments[year]![month] =
//   //               (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//   //               paymentAmount;
//   //           tempYearlyTotals[year] =
//   //               (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//   //           tempOverallTotal += paymentAmount;
//   //         }
//   //       }
//   //     }

//   //     final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
//   //     final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
//   //     final Map<int, double> sortedYearlyTotals = {};

//   //     for (final year in sortedYears) {
//   //       sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
//   //       sortedYearlyTotals[year] = tempYearlyTotals[year]!;
//   //     }

//   //     if (!mounted) return;

//   //     setState(() {
//   //       yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//   //       yearlyTotals = sortedYearlyTotals;
//   //       totalOverall = tempOverallTotal;
//   //       isLoading = false;
//   //     });
//   //   } catch (e) {
//   //     if (!mounted) return;
//   //     setState(() => isLoading = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//   //   }
//   // }
//   Future<void> _fetchPaymentData() async {
//     try {
//       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//       final Map<int, double> tempYearlyTotals = {};
//       double tempOverallTotal = 0.0;

//       final paymentsSnapshot =
//           await _firestore
//               .collectionGroup('payments')
//               .where('payment_amount', isGreaterThan: 0)
//               .get();

//       debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

//       for (final paymentDoc in paymentsSnapshot.docs) {
//         final pathSegments = paymentDoc.reference.path.split('/');
//         if (pathSegments.length < 4) continue;

//         // ✅ التصحيح هنا: اسم المجموعة الأصلي موجود في [0]
//         final parentCollection = pathSegments[0];
//         if (parentCollection != 'installments' &&
//             parentCollection != 'ex_installments') {
//           continue;
//         }

//         final paymentData = paymentDoc.data();
//         final monthName = paymentData['month_name'] as String? ?? '';
//         final paymentAmount =
//             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//         final parts = monthName.split('/');
//         if (parts.length == 2) {
//           final month = int.tryParse(parts[0]) ?? 0;
//           final year = int.tryParse(parts[1]) ?? 0;

//           if (month > 0 && month <= 12 && year > 0) {
//             if (!tempYearlyMonthlyPayments.containsKey(year)) {
//               tempYearlyMonthlyPayments[year] = {};
//               for (int m = 1; m <= 12; m++) {
//                 tempYearlyMonthlyPayments[year]![m] = 0.0;
//               }
//               tempYearlyTotals[year] = 0.0;
//             }

//             tempYearlyMonthlyPayments[year]![month] =
//                 (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//                 paymentAmount;
//             tempYearlyTotals[year] =
//                 (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//             tempOverallTotal += paymentAmount;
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

//       if (!mounted) return;

//       setState(() {
//         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//         yearlyTotals = sortedYearlyTotals;
//         totalOverall = tempOverallTotal;
//         isLoading = false;
//       });
//     } catch (e) {
//       debugPrint('❌ خطأ: $e');
//       if (!mounted) return;
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
//     }
//   }

//   // ============================ البحث بالشهر ============================
//   Future<void> _openSearchDialog() async {
//     // لو مفيش سنوات، اعرض رسالة
//     if (yearlyTotals.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('لا توجد بيانات للبحث فيها')),
//       );
//       return;
//     }

//     final years = yearlyTotals.keys.toList()..sort();

//     int? tempYear = _selectedYear ?? years.last;
//     int? tempMonth = _selectedMonth ?? 1;

//     final result = await showDialog<Map<String, int>>(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             // الشهور المتاحة للسنة المختارة (اللي فيها مبالغ > 0)
//             final availableMonths = <int>[];
//             final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
//             for (int m = 1; m <= 12; m++) {
//               if ((yearMonths[m] ?? 0) > 0) {
//                 availableMonths.add(m);
//               }
//             }

//             // لو الشهر الحالي مش متاح، اختر أول شهر متاح
//             if (availableMonths.isNotEmpty &&
//                 !availableMonths.contains(tempMonth)) {
//               tempMonth = availableMonths.first;
//             }

//             return AlertDialog(
//               title: const Text(
//                 'بحث عن مدفوعات شهر',
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // اختيار السنة
//                   DropdownButtonFormField<int>(
//                     value: tempYear,
//                     decoration: const InputDecoration(
//                       labelText: 'السنة',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.calendar_today),
//                     ),
//                     items:
//                         years
//                             .map(
//                               (y) => DropdownMenuItem(
//                                 value: y,
//                                 child: Text(
//                                   y.toString(),
//                                   style: const TextStyle(fontFamily: 'Amiri'),
//                                 ),
//                               ),
//                             )
//                             .toList(),
//                     onChanged: (value) {
//                       setDialogState(() {
//                         tempYear = value;
//                         // إعادة تعيين الشهر لأول شهر متاح
//                         final newMonths = <int>[];
//                         final yMonths = yearlyMonthlyPayments[tempYear] ?? {};
//                         for (int m = 1; m <= 12; m++) {
//                           if ((yMonths[m] ?? 0) > 0) newMonths.add(m);
//                         }
//                         tempMonth = newMonths.isNotEmpty ? newMonths.first : 1;
//                       });
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   // اختيار الشهر
//                   DropdownButtonFormField<int>(
//                     value: tempMonth,
//                     decoration: const InputDecoration(
//                       labelText: 'الشهر',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.date_range),
//                     ),
//                     items:
//                         availableMonths
//                             .map(
//                               (m) => DropdownMenuItem(
//                                 value: m,
//                                 child: Text(
//                                   _monthNameAr(m),
//                                   style: const TextStyle(fontFamily: 'Amiri'),
//                                 ),
//                               ),
//                             )
//                             .toList(),
//                     onChanged: (value) {
//                       setDialogState(() => tempMonth = value);
//                     },
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text(
//                     'إلغاء',
//                     style: TextStyle(fontFamily: 'Amiri'),
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed:
//                       (tempYear != null && tempMonth != null)
//                           ? () => Navigator.pop(context, {
//                             'year': tempYear!,
//                             'month': tempMonth!,
//                           })
//                           : null,
//                   icon: const Icon(Icons.search),
//                   label: const Text(
//                     'بحث',
//                     style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade800,
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );

//     if (result == null) return;

//     setState(() {
//       _selectedYear = result['year'];
//       _selectedMonth = result['month'];
//     });

//     await _searchMonthPayments(result['year']!, result['month']!);
//   }

//   // Future<void> _searchMonthPayments(int year, int month) async {
//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = [];
//   //   });

//   //   try {
//   //     // ✅ نبحث عن الصيغتين المحتملتين
//   //     final paddedMonthName =
//   //         '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
//   //     final normalMonthName = '$month/$year'; // 7/2018

//   //     debugPrint('🔍 نبحث عن: "$paddedMonthName" و "$normalMonthName"');

//   //     // ✅ استعلامين بالتوازي (أسرع من التسلسل)
//   //     final snapshots = await Future.wait([
//   //       _firestore
//   //           .collectionGroup('payments')
//   //           .where('month_name', isEqualTo: paddedMonthName)
//   //           .where('payment_amount', isGreaterThan: 0)
//   //           .get(),
//   //       _firestore
//   //           .collectionGroup('payments')
//   //           .where('month_name', isEqualTo: normalMonthName)
//   //           .where('payment_amount', isGreaterThan: 0)
//   //           .get(),
//   //     ]);

//   //     // ✅ دمج النتائج
//   //     final allDocs = <QueryDocumentSnapshot>[
//   //       ...snapshots[0].docs,
//   //       ...snapshots[1].docs,
//   //     ];

//   //     debugPrint('✅ نتائج البحث: ${allDocs.length}');

//   //     final List<Map<String, dynamic>> results = [];

//   //     for (final paymentDoc in allDocs) {
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       // ✅ التصحيح: اسم المجموعة الأصلي في [0]
//   //       final parentCollection = pathSegments[0];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       // ✅ التصحيح: customerId في [1]
//   //       final customerId = pathSegments[1];

//   //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

//   //       // ✅ نستخدم amount_paid (المبلغ المدفوع فعلاً)
//   //       final amountPaid =
//   //           (paymentData['amount_paid'] as num?)?.toDouble() ??
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ??
//   //           0.0;

//   //       final paymentDate = paymentData['payment_date'];

//   //       // ✅ جلب اسم العميل
//   //       String customerName = 'غير معروف';
//   //       try {
//   //         final customerDoc =
//   //             await _firestore
//   //                 .collection(parentCollection)
//   //                 .doc(customerId)
//   //                 .get();

//   //         if (customerDoc.exists) {
//   //           final cData = customerDoc.data();
//   //           final name = cData?['customer_name'] as String?;
//   //           if (name != null && name.trim().isNotEmpty) {
//   //             customerName = name.trim();
//   //           }
//   //         }
//   //       } catch (e) {
//   //         debugPrint('⚠️ خطأ في جلب اسم العميل: $e');
//   //       }

//   //       // ✅ تحويل التاريخ (يدعم Timestamp و String)
//   //       String dateStr = '-';
//   //       DateTime? dateObj;
//   //       if (paymentDate is Timestamp) {
//   //         dateObj = paymentDate.toDate();
//   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
//   //         try {
//   //           dateObj = DateTime.parse(paymentDate);
//   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //         } catch (_) {
//   //           dateStr = paymentDate;
//   //         }
//   //       }

//   //       results.add({
//   //         'customer_name': customerName,
//   //         'amount_paid': amountPaid,
//   //         'payment_date_str': dateStr,
//   //         'payment_date_obj': dateObj,
//   //         'customer_id': customerId,
//   //         'source': parentCollection,
//   //       });
//   //     }

//   //     // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
//   //     results.sort((a, b) {
//   //       final da = a['payment_date_obj'] as DateTime?;
//   //       final db = b['payment_date_obj'] as DateTime?;
//   //       if (da == null && db == null) return 0;
//   //       if (da == null) return 1;
//   //       if (db == null) return -1;
//   //       return da.compareTo(db);
//   //     });

//   //     if (!mounted) return;
//   //     setState(() {
//   //       _searchResults = results;
//   //       _isSearching = false;
//   //     });

//   //     if (results.isEmpty) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(
//   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//   //         ),
//   //       );
//   //     }
//   //   } catch (e) {
//   //     debugPrint('❌ خطأ في البحث: $e');
//   //     if (!mounted) return;
//   //     setState(() => _isSearching = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//   //   }
//   // }
//   Future<void> _searchMonthPayments(int year, int month) async {
//     setState(() {
//       _isSearching = true;
//       _searchResults = [];
//     });

//     try {
//       // ✅ الصيغتين المحتملتين للشهر
//       final paddedMonthName =
//           '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
//       final normalMonthName = '$month/$year'; // 7/2018

//       debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

//       // ✅ استعلامين بالتوازي
//       final snapshots = await Future.wait([
//         _firestore
//             .collectionGroup('payments')
//             .where('month_name', isEqualTo: paddedMonthName)
//             .where('payment_amount', isGreaterThan: 0)
//             .get(),
//         _firestore
//             .collectionGroup('payments')
//             .where('month_name', isEqualTo: normalMonthName)
//             .where('payment_amount', isGreaterThan: 0)
//             .get(),
//       ]);

//       final allDocs = <QueryDocumentSnapshot>[
//         ...snapshots[0].docs,
//         ...snapshots[1].docs,
//       ];

//       debugPrint('✅ نتائج البحث الخام: ${allDocs.length}');

//       // ============================================================
//       // ✅ الخطوة 1: جمع الـ customerIds الفريدة + raw payments
//       // ============================================================
//       final Set<String> uniqueCustomerKeys = {};
//       final List<Map<String, dynamic>> rawPayments = [];

//       for (final paymentDoc in allDocs) {
//         final pathSegments = paymentDoc.reference.path.split('/');
//         if (pathSegments.length < 4) continue;

//         final parentCollection = pathSegments[0];
//         if (parentCollection != 'installments' &&
//             parentCollection != 'ex_installments') {
//           continue;
//         }

//         final customerId = pathSegments[1];
//         final paymentData = paymentDoc.data() as Map<String, dynamic>;

//         // ✅ تصحيح: نستخدم payment_amount مش amount_paid
//         final paymentAmount =
//             (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//         // فلترة المدفوعات اللي مبلغها <= 0
//         if (paymentAmount <= 0) continue;

//         final customerKey = '$parentCollection/$customerId';
//         uniqueCustomerKeys.add(customerKey);

//         rawPayments.add({
//           'customer_key': customerKey,
//           'customer_id': customerId,
//           'parent_collection': parentCollection,
//           'payment_amount': paymentAmount,
//           'payment_date': paymentData['payment_date'],
//         });
//       }

//       debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
//       debugPrint('✅ عملاء فريدين: ${uniqueCustomerKeys.length}');

//       // ============================================================
//       // ✅ الخطوة 2: جيب كل أسماء العملاء بالتوازي
//       // ============================================================
//       final customerKeysList = uniqueCustomerKeys.toList();

//       final keysToFetch = customerKeysList
//           .where((key) => !_customerNameCache.containsKey(key))
//           .toList();
//       final customerDocs = await Future.wait(
//         keysToFetch.map((key) {
//           final parts = key.split('/');
//           return _firestore.collection(parts[0]).doc(parts[1]).get();
//         }),
//       );

//       for (int i = 0; i < keysToFetch.length; i++) {
//         final doc = customerDocs[i];
//         final name = (doc.data()?['customer_name'] as String?)?.trim();
//         _customerNameCache[keysToFetch[i]] =
//             doc.exists && name != null && name.isNotEmpty ? name : 'غير معروف';
//       }
//       final customerNamesMap = _customerNameCache;

//       // ============================================================
//       // ✅ الخطوة 3: ابني النتائج النهائية
//       // ============================================================
//       final List<Map<String, dynamic>> results = [];

//       for (final raw in rawPayments) {
//         final paymentDate = raw['payment_date'];

//         String dateStr = '-';
//         DateTime? dateObj;
//         if (paymentDate is Timestamp) {
//           dateObj = paymentDate.toDate();
//           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//         } else if (paymentDate is String && paymentDate.isNotEmpty) {
//           try {
//             dateObj = DateTime.parse(paymentDate);
//             dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//           } catch (_) {
//             dateStr = paymentDate;
//           }
//         }

//         results.add({
//           'customer_name': customerNamesMap[raw['customer_key']] ?? 'غير معروف',
//           'amount_paid': raw['payment_amount'], // ✅ الاسم هنا للعرض فقط
//           'payment_date_str': dateStr,
//           'payment_date_obj': dateObj,
//         });
//       }

//       // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
//       results.sort((a, b) {
//         final da = a['payment_date_obj'] as DateTime?;
//         final db = b['payment_date_obj'] as DateTime?;
//         if (da == null && db == null) return 0;
//         if (da == null) return 1;
//         if (db == null) return -1;
//         return da.compareTo(db);
//       });

//       if (!mounted) return;
//       setState(() {
//         _searchResults = results;
//         _isSearching = false;
//       });

//       if (results.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//           ),
//         );
//       } else {
//         debugPrint('🎉 تم العثور على ${results.length} مدفوعة');
//       }
//     } catch (e) {
//       debugPrint('❌ خطأ في البحث: $e');
//       if (!mounted) return;
//       setState(() => _isSearching = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//     }
//   }
//   // Future<void> _searchMonthPayments(int year, int month) async {
//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = [];
//   //   });

//   //   try {
//   //     final monthName = '$month/$year';

//   //     // ✅ استعلام Collection Group مع فلترة بالشهر
//   //     final paymentsSnapshot =
//   //         await _firestore
//   //             .collectionGroup('payments')
//   //             .where('month_name', isEqualTo: monthName)
//   //             .where('payment_amount', isGreaterThan: 0)
//   //             .orderBy('payment_amount')
//   //             .orderBy('payment_date', descending: false)
//   //             .get();

//   //     debugPrint('✅ نتائج البحث: ${paymentsSnapshot.docs.length}');

//   //     final List<Map<String, dynamic>> results = [];

//   //     for (final paymentDoc in paymentsSnapshot.docs) {
//   //       final pathSegments = paymentDoc.reference.path.split('/');
//   //       if (pathSegments.length < 4) continue;

//   //       // final parentCollection = pathSegments[pathSegments.length - 3];
//   //       final parentCollection = pathSegments[0];
//   //       if (parentCollection != 'installments' &&
//   //           parentCollection != 'ex_installments') {
//   //         continue;
//   //       }

//   //       // customerId موجود في المسار: collection/{customerId}/payments/{paymentId}
//   //       final customerId = pathSegments[pathSegments.length - 2];

//   //       final paymentData = paymentDoc.data();
//   //       final paymentAmount =
//   //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
//   //       final paymentDate = paymentData['payment_date'];

//   //       // جلب اسم العميل
//   //       String customerName = 'غير معروف';
//   //       try {
//   //         final customerDoc =
//   //             await _firestore
//   //                 .collection(parentCollection)
//   //                 .doc(customerId)
//   //                 .get();

//   //         if (customerDoc.exists) {
//   //           final cData = customerDoc.data();
//   //           customerName =
//   //               (cData?['customer_name'] as String?)?.trim().isNotEmpty == true
//   //                   ? cData!['customer_name'] as String
//   //                   : 'غير معروف';
//   //         }
//   //       } catch (e) {
//   //         debugPrint('خطأ في جلب اسم العميل: $e');
//   //       }

//   //       // تحويل التاريخ
//   //       String dateStr = '-';
//   //       DateTime? dateObj;
//   //       if (paymentDate is Timestamp) {
//   //         dateObj = paymentDate.toDate();
//   //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
//   //         try {
//   //           dateObj = DateTime.parse(paymentDate);
//   //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
//   //         } catch (_) {
//   //           dateStr = paymentDate;
//   //         }
//   //       }

//   //       results.add({
//   //         'customer_name': customerName,
//   //         'amount_paid': paymentAmount,
//   //         'payment_date_str': dateStr,
//   //         'payment_date_obj': dateObj,
//   //         'customer_id': customerId,
//   //         'source': parentCollection,
//   //       });
//   //     }

//   //     // ترتيب حسب التاريخ (من الأقدم للأحدث) - في حالة payment_date مش موجود
//   //     results.sort((a, b) {
//   //       final da = a['payment_date_obj'] as DateTime?;
//   //       final db = b['payment_date_obj'] as DateTime?;
//   //       if (da == null && db == null) return 0;
//   //       if (da == null) return 1;
//   //       if (db == null) return -1;
//   //       return da.compareTo(db);
//   //     });

//   //     if (!mounted) return;
//   //     setState(() {
//   //       _searchResults = results;
//   //       _isSearching = false;
//   //     });

//   //     if (results.isEmpty) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(
//   //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
//   //         ),
//   //       );
//   //     }
//   //   } catch (e) {
//   //     debugPrint('❌ خطأ في البحث: $e');
//   //     if (!mounted) return;
//   //     setState(() => _isSearching = false);
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
//   //   }
//   // }

//   String _monthNameAr(int month) {
//     const names = [
//       'يناير',
//       'فبراير',
//       'مارس',
//       'أبريل',
//       'مايو',
//       'يونيو',
//       'يوليو',
//       'أغسطس',
//       'سبتمبر',
//       'أكتوبر',
//       'نوفمبر',
//       'ديسمبر',
//     ];
//     if (month >= 1 && month <= 12) return names[month - 1];
//     return month.toString();
//   }

//   // ============================ PDF الجدول ============================
//   Future<void> _generateSearchResultsPDF() async {
//     debugPrint('🚀 بدء إنشاء PDF...');

//     // ✅ التحقق 1: الخط العربي
//     if (_arabicFont == null) {
//       debugPrint('❌ الخط العربي غير محمل');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       await _loadArabicFont();
//       if (_arabicFont == null) return;
//     }

//     // ✅ التحقق 2: وجود نتائج
//     if (_searchResults.isEmpty) {
//       debugPrint('❌ لا توجد نتائج');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('لا توجد نتائج لتصديرها'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//         // maxPages: 1000,
//       );

//       final totalAmount = _searchResults.fold<double>(
//         0.0,
//         (sum, item) => sum + (item['amount_paid'] as double),
//       );

//       // ✅ تقسيم النتائج على صفحات
//       const int rowsPerPage = 25;
//       final int totalPages = (_searchResults.length / rowsPerPage).ceil();

//       debugPrint('📄 عدد النتائج: ${_searchResults.length}');
//       debugPrint('📄 عدد الصفحات المتوقعة: $totalPages');

//       for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
//         final startIndex = pageIndex * rowsPerPage;
//         final endIndex = (startIndex + rowsPerPage).clamp(
//           0,
//           _searchResults.length,
//         );
//         final pageRows = _searchResults.sublist(startIndex, endIndex);

//         pdf.addPage(
//           pdfLib.Page(
//             pageFormat: PdfPageFormat.a4,
//             margin: const pdfLib.EdgeInsets.all(32),
//             build: (context) {
//               return pdfLib.Directionality(
//                 textDirection: pdfLib.TextDirection.rtl,
//                 child: pdfLib.Column(
//                   crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
//                   children: [
//                     // ===== رأس الصفحة =====
//                     pdfLib.Center(
//                       child: pdfLib.Text(
//                         'تقرير مدفوعات شهر ${_monthNameAr(_selectedMonth!)} $_selectedYear',
//                         style: pdfLib.TextStyle(
//                           fontSize: 20,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 8),
//                     pdfLib.Center(
//                       child: pdfLib.Text(
//                         'صفحة ${pageIndex + 1} من $totalPages',
//                         style: pdfLib.TextStyle(
//                           fontSize: 11,
//                           color: PdfColors.grey700,
//                         ),
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 12),

//                     // ===== ملخص في الصفحة الأولى =====
//                     if (pageIndex == 0) ...[
//                       pdfLib.Container(
//                         padding: const pdfLib.EdgeInsets.all(10),
//                         decoration: pdfLib.BoxDecoration(
//                           color: PdfColors.green50,
//                           border: pdfLib.Border.all(color: PdfColors.green),
//                         ),
//                         child: pdfLib.Row(
//                           mainAxisAlignment:
//                               pdfLib.MainAxisAlignment.spaceBetween,
//                           children: [
//                             pdfLib.Text(
//                               'عدد المدفوعات: ${_searchResults.length}',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: pdfLib.FontWeight.bold,
//                               ),
//                             ),
//                             pdfLib.Text(
//                               'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: pdfLib.FontWeight.bold,
//                                 color: PdfColors.green900,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 12),
//                     ],

//                     // ===== الجدول =====
//                     pdfLib.Expanded(
//                       child: pdfLib.Table(
//                         border: pdfLib.TableBorder.all(
//                           color: PdfColors.grey700,
//                         ),
//                         columnWidths: {
//                           0: pdfLib.FlexColumnWidth(1),
//                           1: pdfLib.FlexColumnWidth(4),
//                           2: pdfLib.FlexColumnWidth(2),
//                           3: pdfLib.FlexColumnWidth(2.5),
//                         },
//                         children: [
//                           pdfLib.TableRow(
//                             decoration: pdfLib.BoxDecoration(
//                               color: PdfColors.blue100,
//                             ),
//                             children: [
//                               _pdfHeaderCell('م'),
//                               _pdfHeaderCell('اسم العميل'),
//                               _pdfHeaderCell('المبلغ'),
//                               _pdfHeaderCell('تاريخ السداد'),
//                             ],
//                           ),
//                           ...List.generate(pageRows.length, (i) {
//                             final item = pageRows[i];
//                             final globalIndex = startIndex + i + 1;
//                             return pdfLib.TableRow(
//                               children: [
//                                 _pdfDataCell('$globalIndex', PdfColors.black),
//                                 _pdfDataCell(
//                                   item['customer_name'] as String,
//                                   PdfColors.black,
//                                 ),
//                                 _pdfDataCell(
//                                   NumberFormat(
//                                     '#,###',
//                                   ).format(item['amount_paid'] as double),
//                                   PdfColors.green900,
//                                 ),
//                                 _pdfDataCell(
//                                   item['payment_date_str'] as String,
//                                   PdfColors.black,
//                                 ),
//                               ],
//                             );
//                           }),
//                         ],
//                       ),
//                     ),

//                     // ===== تذييل الصفحة =====
//                     pdfLib.SizedBox(height: 8),
//                     pdfLib.Text(
//                       ' م. محمد ابراهيم - 20 1557069620',
//                       style: pdfLib.TextStyle(
//                         fontSize: 9,
//                         color: PdfColors.grey700,
//                       ),
//                       textAlign: pdfLib.TextAlign.center,
//                     ),
//                     pdfLib.SizedBox(height: 4),
//                     pdfLib.Text(
//                       'تم إنشاء التقرير بتاريخ: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())}',
//                       style: pdfLib.TextStyle(
//                         fontSize: 9,
//                         color: PdfColors.grey700,
//                       ),
//                       textAlign: pdfLib.TextAlign.center,
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       }

//       debugPrint('✅ تم إنشاء PDF بعدد صفحات: $totalPages');

//       final bytes = await pdf.save();
//       debugPrint('✅ حجم الـ PDF: ${bytes.length} bytes');

//       // ============================================================
//       // ✅ الحفظ: استخدام FilePicker لاختيار مكان الحفظ
//       // ============================================================
//       final suggestedFileName =
//           'مدفوعات_${_monthNameAr(_selectedMonth!)}_$_selectedYear.pdf';

//       String? outputFile;

//       try {
//         // ⚠️ ملاحظة: على الويب، FilePicker.saveFile بيرجع null دايماً
//         // لكن بيقوم بتنزيل الملف تلقائياً
//         outputFile = await FilePicker.platform.saveFile(
//           dialogTitle: 'اختر مكان حفظ ملف PDF',
//           fileName: suggestedFileName,
//           type: FileType.custom,
//           allowedExtensions: ['pdf'],
//           bytes: bytes, // ✅ تمرير البايتات للحفظ المباشر
//         );
//       } catch (e) {
//         debugPrint('⚠️ خطأ في FilePicker: $e');
//         // لو فشل FilePicker، نرجع لـ Printing.sharePdf كخطة بديلة
//         await Printing.sharePdf(bytes: bytes, filename: suggestedFileName);
//         if (!mounted) return;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم فتح نافذة المشاركة (الطريقة البديلة)'),
//             backgroundColor: Colors.blue,
//           ),
//         );
//         return;
//       }

//       if (!mounted) return;

//       if (outputFile == null) {
//         // المستخدم ألغى الحفظ أو إحنا على الويب
//         debugPrint('ℹ️ لم يتم إرجاع مسار (إلغاء أو ويب)');
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       } else {
//         // ✅ تم الحفظ بنجاح في المسار المحدد
//         debugPrint('✅ تم حفظ الملف في: $outputFile');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('تم حفظ الملف بنجاح ✅'),
//             backgroundColor: Colors.green,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } catch (e, stackTrace) {
//       debugPrint('❌ خطأ في PDF: $e');
//       debugPrint('📍 Stack: $stackTrace');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('حدث خطأ في إنشاء PDF: $e'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 5),
//         ),
//       );
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _pdfHeaderCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 13,
//           color: PdfColors.blue900,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _pdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 11,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // ============================ PDF الصفحة الرئيسية ============================
//   Future<void> generateInstallmentPDF() async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//       );

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           build:
//               (context) => [
//                 pdfLib.Directionality(
//                   textDirection: pdfLib.TextDirection.rtl,
//                   child: pdfLib.Column(
//                     children: [
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الوارد من الاقساط',
//                           style: pdfLib.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.green,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 20),
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
//                           style: pdfLib.TextStyle(
//                             fontSize: 20,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Text(
//                         'اجمالي الأعوام',
//                         style: pdfLib.TextStyle(
//                           fontSize: 18,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 10),
//                       _buildYearlyTotalsTablePdf(),
//                       pdfLib.SizedBox(height: 30),
//                       ..._buildYearlyDetailsTablesPdf(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _buildYearlyTotalsTablePdf() {
//     return pdfLib.Container(
//       margin: const pdfLib.EdgeInsets.only(bottom: 20),
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(2),
//           1: pdfLib.FlexColumnWidth(3),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//             children: [
//               _buildPdfHeaderCell('العام', PdfColors.blue800),
//               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
//             ],
//           ),
//           ...yearlyTotals.entries.map((entry) {
//             return pdfLib.TableRow(
//               children: [
//                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
//                 _buildPdfDataCell(
//                   NumberFormat('#,###').format(entry.value),
//                   PdfColors.black,
//                 ),
//               ],
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
//     return yearlyMonthlyPayments.entries.map((yearEntry) {
//       return pdfLib.Column(
//         children: [
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Container(
//             padding: const pdfLib.EdgeInsets.all(8),
//             decoration: pdfLib.BoxDecoration(
//               color: PdfColors.blue50,
//               border: pdfLib.Border.all(color: PdfColors.blue800),
//             ),
//             child: pdfLib.Row(
//               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
//               children: [
//                 pdfLib.Text(
//                   'سنة ${yearEntry.key}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//                 pdfLib.Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.grey),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(2),
//               1: pdfLib.FlexColumnWidth(3),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   _buildPdfHeaderCell('الشهر', PdfColors.red),
//                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
//                 ],
//               ),
//               ...yearEntry.value.entries.map((monthEntry) {
//                 return pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(
//                       monthEntry.key.toString(),
//                       PdfColors.purple900,
//                     ),
//                     _buildPdfDataCell(
//                       NumberFormat('#,###').format(monthEntry.value),
//                       PdfColors.green900,
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ],
//           ),
//         ],
//       );
//     }).toList();
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 14,
//           color: color,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 12,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // ============================ واجهة المستخدم ============================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'الوارد من الأقساط',
//           style: TextStyle(
//             fontSize: 30,
//             fontWeight: FontWeight.bold,
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//         actions: [
//           // زر البحث
//           IconButton(
//             icon: const Icon(Icons.search, color: Colors.white, size: 28),
//             tooltip: 'بحث عن مدفوعات شهر',
//             onPressed: _openSearchDialog,
//           ),
//         ],
//       ),
//       body: Container(
//         padding: const EdgeInsets.all(16),
//         child:
//             isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : Column(
//                   children: [
//                     // شريط الإجمالي الكلي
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
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                           Text(
//                             NumberFormat('#,###').format(totalOverall),
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // شريط نتائج البحث (لو موجود)
//                     if (_isSearching)
//                       const Padding(
//                         padding: EdgeInsets.all(16),
//                         child: CircularProgressIndicator(),
//                       )
//                     else if (_searchResults.isNotEmpty)
//                       _buildSearchResultsSection(),
//                     // الجدول الرئيسي
//                     Expanded(child: _buildMainContent()),
//                   ],
//                 ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         mini: true,
//         heroTag: 'pdf_button',
//         onPressed: generateInstallmentPDF,
//         child:
//             _isGeneratingPdf
//                 ? const CircularProgressIndicator(color: Colors.white)
//                 : const Icon(Icons.picture_as_pdf, size: 30),
//         backgroundColor: Colors.red,
//       ),
//     );
//   }

//   Widget _buildSearchResultsSection() {
//     final totalAmount = _searchResults.fold<double>(
//       0.0,
//       (sum, item) => sum + (item['amount_paid'] as double),
//     );

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.green.shade700, width: 2),
//         borderRadius: BorderRadius.circular(8),
//         color: Colors.green.shade50,
//       ),
//       child: Column(
//         children: [
//           // رأس القسم
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade700,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(6),
//                 topRight: Radius.circular(6),
//               ),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.search, color: Colors.white),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     'نتائج البحث: ${_monthNameAr(_selectedMonth!)} $_selectedYear',
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontFamily: 'Amiri',
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//                 // زر PDF للجدول
//                 ElevatedButton.icon(
//                   onPressed:
//                       _isGeneratingPdf ? null : _generateSearchResultsPDF,
//                   icon: const Icon(Icons.picture_as_pdf, size: 20),
//                   label: const Text(
//                     'PDF',
//                     style: TextStyle(fontFamily: 'Amiri'),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // زر إغلاق
//                 IconButton(
//                   icon: const Icon(Icons.close, color: Colors.white),
//                   onPressed: () {
//                     setState(() {
//                       _searchResults = [];
//                       _selectedYear = null;
//                       _selectedMonth = null;
//                     });
//                   },
//                 ),
//               ],
//             ),
//           ),
//           // ملخص
//           Container(
//             padding: const EdgeInsets.all(10),
//             color: Colors.green.shade100,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 Text(
//                   'عدد المدفوعات: ${_searchResults.length}',
//                   style: const TextStyle(
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
//                   style: TextStyle(
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                     color: Colors.green.shade900,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // الجدول
//           ConstrainedBox(
//             constraints: const BoxConstraints(maxHeight: 400),
//             child: SingleChildScrollView(
//               child: SizedBox(
//                 width: double.infinity,
//                 child: DataTable(
//                   columnSpacing: 20,
//                   horizontalMargin: 12,
//                   headingRowHeight: 50,
//                   dataRowHeight: 45,
//                   headingRowColor: WidgetStateProperty.all(
//                     Colors.green.shade100,
//                   ),
//                   columns: const [
//                     DataColumn(
//                       label: Text(
//                         'م',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'اسم العميل',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'المبلغ',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.green,
//                         ),
//                       ),
//                       numeric: true,
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'تاريخ السداد',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.blue,
//                         ),
//                       ),
//                     ),
//                   ],
//                   rows: List.generate(_searchResults.length, (index) {
//                     final item = _searchResults[index];
//                     return DataRow(
//                       cells: [
//                         DataCell(
//                           Text(
//                             '${index + 1}',
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             item['customer_name'] as String,
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             NumberFormat(
//                               '#,###',
//                             ).format(item['amount_paid'] as double),
//                             style: TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green.shade900,
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             item['payment_date_str'] as String,
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   }),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMainContent() {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         // عمود الإجماليات
//         Expanded(
//           flex: 3,
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade400, width: 1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: SingleChildScrollView(
//               child: DataTable(
//                 columnSpacing: 20,
//                 horizontalMargin: 10,
//                 headingRowHeight: 60,
//                 dataRowHeight: 50,
//                 headingTextStyle: const TextStyle(
//                   fontSize: 25,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.red,
//                 ),
//                 dataTextStyle: const TextStyle(
//                   fontSize: 16,
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//                 columns: const [
//                   DataColumn(
//                     label: Text(
//                       'العام',
//                       style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       'الإجمالي',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.green,
//                         fontFamily: 'Amiri',
//                       ),
//                     ),
//                     numeric: true,
//                   ),
//                 ],
//                 rows:
//                     yearlyTotals.entries.map((entry) {
//                       return DataRow(
//                         cells: [
//                           DataCell(
//                             Text(
//                               entry.key.toString(),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontFamily: 'Amiri',
//                               ),
//                             ),
//                           ),
//                           DataCell(
//                             Text(
//                               NumberFormat('#,###').format(entry.value),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontFamily: 'Amiri',
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 16),
//         // عمود تفاصيل الشهور
//         Expanded(
//           flex: 7,
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade400, width: 1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   ...yearlyMonthlyPayments.entries.map((yearEntry) {
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 16.0),
//                       child: Container(
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: Colors.grey.shade300,
//                             width: 1,
//                           ),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(8),
//                               decoration: BoxDecoration(
//                                 color: Colors.blue.shade50,
//                                 borderRadius: const BorderRadius.only(
//                                   topLeft: Radius.circular(8),
//                                   topRight: Radius.circular(8),
//                                 ),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     'سنة ${yearEntry.key}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   Text(
//                                     'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             SingleChildScrollView(
//                               scrollDirection: Axis.horizontal,
//                               child: DataTable(
//                                 columnSpacing: 100,
//                                 horizontalMargin: 10,
//                                 headingRowHeight: 100,
//                                 dataRowHeight: 40,
//                                 headingTextStyle: const TextStyle(
//                                   fontSize: 20,
//                                   fontFamily: 'Amiri',
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.red,
//                                 ),
//                                 dataTextStyle: const TextStyle(
//                                   fontSize: 20,
//                                   fontFamily: 'Amiri',
//                                   color: Colors.green,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       'الشهر',
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         fontFamily: 'Amiri',
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.red,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       'المبلغ',
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         fontFamily: 'Amiri',
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.green,
//                                       ),
//                                     ),
//                                     numeric: true,
//                                   ),
//                                 ],
//                                 rows:
//                                     yearEntry.value.entries.map((monthEntry) {
//                                       return DataRow(
//                                         cells: [
//                                           DataCell(
//                                             Text(
//                                               monthEntry.key.toString(),
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Amiri',
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.purple.shade900,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               NumberFormat(
//                                                 '#,###',
//                                               ).format(monthEntry.value),
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Amiri',
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.green.shade900,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       );
//                                     }).toList(),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class InstallmentImport extends StatefulWidget {
//   const InstallmentImport({super.key});

//   @override
//   _InstallmentImportState createState() => _InstallmentImportState();
// }

// class _InstallmentImportState extends State<InstallmentImport> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   Map<int, Map<int, double>> yearlyMonthlyPayments = {};
//   Map<int, double> yearlyTotals = {};
//   bool isLoading = true;
//   double totalOverall = 0.0;
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;
//   Future? _fetchDataFuture;

//   @override
//   void initState() {
//     super.initState();
//     _fetchDataFuture = _fetchPaymentData();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     _fetchDataFuture?.ignore();
//     super.dispose();
//   }

//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       if (!mounted) return;
//       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   Future<void> generateInstallmentPDF() async {
//     if (_arabicFont == null) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     if (!mounted) return;
//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//       );

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           build:
//               (context) => [
//                 pdfLib.Directionality(
//                   textDirection: pdfLib.TextDirection.rtl,
//                   child: pdfLib.Column(
//                     children: [
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الوارد من الاقساط',
//                           style: pdfLib.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.green,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 20),
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
//                           style: pdfLib.TextStyle(
//                             fontSize: 20,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Text(
//                         'اجمالي الأعوام',
//                         style: pdfLib.TextStyle(
//                           fontSize: 18,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           color: PdfColors.blue800,
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 10),
//                       _buildYearlyTotalsTablePdf(),
//                       pdfLib.SizedBox(height: 30),
//                       ..._buildYearlyDetailsTablesPdf(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       if (!mounted) return;
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _buildYearlyTotalsTablePdf() {
//     return pdfLib.Container(
//       margin: const pdfLib.EdgeInsets.only(bottom: 20),
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.blue800),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(2),
//           1: pdfLib.FlexColumnWidth(3),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//             children: [
//               _buildPdfHeaderCell('العام', PdfColors.blue800),
//               _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
//             ],
//           ),
//           ...yearlyTotals.entries.map((entry) {
//             return pdfLib.TableRow(
//               children: [
//                 _buildPdfDataCell(entry.key.toString(), PdfColors.black),
//                 _buildPdfDataCell(
//                   NumberFormat('#,###').format(entry.value),
//                   PdfColors.black,
//                 ),
//               ],
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
//     return yearlyMonthlyPayments.entries.map((yearEntry) {
//       return pdfLib.Column(
//         children: [
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Container(
//             padding: const pdfLib.EdgeInsets.all(8),
//             decoration: pdfLib.BoxDecoration(
//               color: PdfColors.blue50,
//               border: pdfLib.Border.all(color: PdfColors.blue800),
//             ),
//             child: pdfLib.Row(
//               mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
//               children: [
//                 pdfLib.Text(
//                   'سنة ${yearEntry.key}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//                 pdfLib.Text(
//                   'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
//                   style: pdfLib.TextStyle(
//                     fontSize: 16,
//                     fontWeight: pdfLib.FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.grey),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(2),
//               1: pdfLib.FlexColumnWidth(3),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   _buildPdfHeaderCell('الشهر', PdfColors.red),
//                   _buildPdfHeaderCell('المبلغ', PdfColors.green),
//                 ],
//               ),
//               ...yearEntry.value.entries.map((monthEntry) {
//                 return pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(
//                       monthEntry.key.toString(),
//                       PdfColors.purple900,
//                     ),
//                     _buildPdfDataCell(
//                       NumberFormat('#,###').format(monthEntry.value),
//                       PdfColors.green900,
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ],
//           ),
//         ],
//       );
//     }).toList();
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 14,
//           color: color,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 12,
//           color: color,
//           fontWeight: pdfLib.FontWeight.bold,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   Future<void> _fetchPaymentData() async {
//     try {
//       final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
//       final Map<int, double> tempYearlyTotals = {};
//       double tempOverallTotal = 0.0;

//       final collections = ['installments', 'ex_installments'];

//       for (final collection in collections) {
//         final customersSnapshot = await _firestore.collection(collection).get();

//         for (final customerDoc in customersSnapshot.docs) {
//           final paymentsSnapshot =
//               await _firestore
//                   .collection(collection)
//                   .doc(customerDoc.id)
//                   .collection('payments')
//                   .where('payment_amount', isGreaterThan: 0)
//                   .get();

//           for (final paymentDoc in paymentsSnapshot.docs) {
//             final paymentData = paymentDoc.data();
//             final monthName = paymentData['month_name'] as String? ?? '';
//             final paymentAmount =
//                 (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

//             final parts = monthName.split('/');
//             if (parts.length == 2) {
//               final month = int.tryParse(parts[0]) ?? 0;
//               final year = int.tryParse(parts[1]) ?? 0;

//               if (month > 0 && month <= 12 && year > 0) {
//                 if (!tempYearlyMonthlyPayments.containsKey(year)) {
//                   tempYearlyMonthlyPayments[year] = {};
//                   for (int m = 1; m <= 12; m++) {
//                     tempYearlyMonthlyPayments[year]![m] = 0.0;
//                   }
//                   tempYearlyTotals[year] = 0.0;
//                 }

//                 tempYearlyMonthlyPayments[year]![month] =
//                     (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
//                     paymentAmount;
//                 tempYearlyTotals[year] =
//                     (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
//                 tempOverallTotal += paymentAmount;
//               }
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

//       if (!mounted) return;

//       setState(() {
//         yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
//         yearlyTotals = sortedYearlyTotals;
//         totalOverall = tempOverallTotal;
//         isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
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
//           'الوارد من الأقساط',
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
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                           Text(
//                             NumberFormat('#,###').format(totalOverall),
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontFamily: 'Amiri',
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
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
//                                           fontSize: 18,
//                                           fontFamily: 'Amiri',
//                                         ),
//                                       ),
//                                     ),
//                                     DataColumn(
//                                       label: Text(
//                                         'الإجمالي',
//                                         style: TextStyle(
//                                           fontSize: 18,
//                                           color: Colors.green,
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
//                                               Text(
//                                                 entry.key.toString(),
//                                                 style: TextStyle(
//                                                   fontSize: 16,
//                                                   fontFamily: 'Amiri',
//                                                 ),
//                                               ),
//                                             ),
//                                             DataCell(
//                                               Text(
//                                                 NumberFormat(
//                                                   '#,###',
//                                                 ).format(entry.value),
//                                                 style: TextStyle(
//                                                   fontSize: 16,
//                                                   fontFamily: 'Amiri',
//                                                 ),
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
//                                               SingleChildScrollView(
//                                                 scrollDirection:
//                                                     Axis.horizontal,
//                                                 child: DataTable(
//                                                   columnSpacing: 100,
//                                                   horizontalMargin: 10,
//                                                   headingRowHeight: 100,
//                                                   dataRowHeight: 40,
//                                                   headingTextStyle:
//                                                       const TextStyle(
//                                                         fontSize: 20,
//                                                         fontFamily: 'Amiri',
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.red,
//                                                       ),
//                                                   dataTextStyle:
//                                                       const TextStyle(
//                                                         fontSize: 20,
//                                                         fontFamily: 'Amiri',
//                                                         color: Colors.green,
//                                                       ),
//                                                   columns: const [
//                                                     DataColumn(
//                                                       label: Text(
//                                                         'الشهر',
//                                                         style: TextStyle(
//                                                           fontSize: 20,
//                                                           fontFamily: 'Amiri',
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                           color: Colors.red,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     DataColumn(
//                                                       label: Text(
//                                                         'المبلغ',
//                                                         style: TextStyle(
//                                                           fontSize: 20,
//                                                           fontFamily: 'Amiri',
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                           color: Colors.green,
//                                                         ),
//                                                       ),
//                                                       numeric: true,
//                                                     ),
//                                                   ],
//                                                   rows:
//                                                       yearEntry.value.entries.map((
//                                                         monthEntry,
//                                                       ) {
//                                                         return DataRow(
//                                                           cells: [
//                                                             DataCell(
//                                                               Text(
//                                                                 monthEntry.key
//                                                                     .toString(),
//                                                                 style: TextStyle(
//                                                                   fontSize: 16,
//                                                                   fontFamily:
//                                                                       'Amiri',
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .bold,
//                                                                   color:
//                                                                       Colors
//                                                                           .purple
//                                                                           .shade900,
//                                                                 ),
//                                                               ),
//                                                             ),
//                                                             DataCell(
//                                                               Text(
//                                                                 NumberFormat(
//                                                                   '#,###',
//                                                                 ).format(
//                                                                   monthEntry
//                                                                       .value,
//                                                                 ),
//                                                                 style: TextStyle(
//                                                                   fontSize: 16,
//                                                                   fontFamily:
//                                                                       'Amiri',
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .bold,
//                                                                   color:
//                                                                       Colors
//                                                                           .green
//                                                                           .shade900,
//                                                                 ),
//                                                               ),
//                                                             ),
//                                                           ],
//                                                         );
//                                                       }).toList(),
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
//           // FloatingActionButton(mini: true,
//           //   onPressed: _fetchPaymentData,
//           //   child: const Icon(Icons.refresh, size: 30),
//           //   backgroundColor: Colors.blue.shade800,
//           // ),
//           // const SizedBox(height: 10),
//           FloatingActionButton(
//             mini: true,
//             heroTag: 'pdf_button',
//             onPressed: generateInstallmentPDF,
//             child: const Icon(Icons.picture_as_pdf, size: 30),
//             backgroundColor: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class InstallmentImport extends StatefulWidget {
  const InstallmentImport({super.key});

  @override
  _InstallmentImportState createState() => _InstallmentImportState();
}

class _InstallmentImportState extends State<InstallmentImport> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // بيانات الصفحة الرئيسية
  Map<int, Map<int, double>> yearlyMonthlyPayments = {};
  Map<int, double> yearlyTotals = {};
  bool isLoading = true;
  double totalOverall = 0.0;

  // الخط العربي
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  // البحث
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];
  int? _selectedYear;
  int? _selectedMonth;
  final Map<String, String> _customerNameCache = {};

  @override
  void initState() {
    super.initState();
    _fetchPaymentData();
    _loadArabicFont();
  }

  @override
  void dispose() {
    super.dispose();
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
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
    }
  }

  // // ============================ جلب البيانات الرئيسية ============================
  // Future<void> _fetchPaymentData() async {
  //   try {
  //     final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
  //     final Map<int, double> tempYearlyTotals = {};
  //     double tempOverallTotal = 0.0;

  //     // ✅ استعلام واحد يجيب كل المدفوعات من كل الفروع
  //     final paymentsSnapshot =
  //         await _firestore
  //             .collectionGroup('payments')
  //             .where('payment_amount', isGreaterThan: 0)
  //             .get();

  //     debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

  //     for (final paymentDoc in paymentsSnapshot.docs) {
  //       // التأكد من أن المستند ينتمي للمجموعات المطلوبة فقط
  //       final pathSegments = paymentDoc.reference.path.split('/');
  //       if (pathSegments.length < 4) continue;

  //       final parentCollection = pathSegments[pathSegments.length - 3];
  //       if (parentCollection != 'installments' &&
  //           parentCollection != 'ex_installments') {
  //         continue;
  //       }

  //       final paymentData = paymentDoc.data();
  //       final monthName = paymentData['month_name'] as String? ?? '';
  //       final paymentAmount =
  //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

  //       final parts = monthName.split('/');
  //       if (parts.length == 2) {
  //         final month = int.tryParse(parts[0]) ?? 0;
  //         final year = int.tryParse(parts[1]) ?? 0;

  //         if (month > 0 && month <= 12 && year > 0) {
  //           if (!tempYearlyMonthlyPayments.containsKey(year)) {
  //             tempYearlyMonthlyPayments[year] = {};
  //             for (int m = 1; m <= 12; m++) {
  //               tempYearlyMonthlyPayments[year]![m] = 0.0;
  //             }
  //             tempYearlyTotals[year] = 0.0;
  //           }

  //           tempYearlyMonthlyPayments[year]![month] =
  //               (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
  //               paymentAmount;
  //           tempYearlyTotals[year] =
  //               (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
  //           tempOverallTotal += paymentAmount;
  //         }
  //       }
  //     }

  //     final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
  //     final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
  //     final Map<int, double> sortedYearlyTotals = {};

  //     for (final year in sortedYears) {
  //       sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
  //       sortedYearlyTotals[year] = tempYearlyTotals[year]!;
  //     }

  //     if (!mounted) return;

  //     setState(() {
  //       yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
  //       yearlyTotals = sortedYearlyTotals;
  //       totalOverall = tempOverallTotal;
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() => isLoading = false);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
  //   }
  // }
  Future<void> _fetchPaymentData() async {
    try {
      final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
      final Map<int, double> tempYearlyTotals = {};
      double tempOverallTotal = 0.0;

      final paymentsSnapshot =
          await _firestore
              .collectionGroup('payments')
              .where('payment_amount', isGreaterThan: 0)
              .get();

      debugPrint('✅ تم جلب ${paymentsSnapshot.docs.length} دفعة');

      for (final paymentDoc in paymentsSnapshot.docs) {
        final pathSegments = paymentDoc.reference.path.split('/');
        if (pathSegments.length < 4) continue;

        // ✅ التصحيح هنا: اسم المجموعة الأصلي موجود في [0]
        final parentCollection = pathSegments[0];
        if (parentCollection != 'installments' &&
            parentCollection != 'ex_installments') {
          continue;
        }

        final paymentData = paymentDoc.data();
        final monthName = paymentData['month_name'] as String? ?? '';
        final paymentAmount =
            (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

        final parts = monthName.split('/');
        if (parts.length == 2) {
          final month = int.tryParse(parts[0]) ?? 0;
          final year = int.tryParse(parts[1]) ?? 0;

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
      }

      final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();
      final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
      final Map<int, double> sortedYearlyTotals = {};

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
      debugPrint('❌ خطأ: $e');
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
    }
  }

  // ============================ البحث بالشهر ============================
  Future<void> _openSearchDialog() async {
    // لو مفيش سنوات، اعرض رسالة
    if (yearlyTotals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد بيانات للبحث فيها')),
      );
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
            // الشهور المتاحة للسنة المختارة (اللي فيها مبالغ > 0)
            final availableMonths = <int>[];
            final yearMonths = yearlyMonthlyPayments[tempYear] ?? {};
            for (int m = 1; m <= 12; m++) {
              if ((yearMonths[m] ?? 0) > 0) {
                availableMonths.add(m);
              }
            }

            // لو الشهر الحالي مش متاح، اختر أول شهر متاح
            if (availableMonths.isNotEmpty &&
                !availableMonths.contains(tempMonth)) {
              tempMonth = availableMonths.first;
            }

            return AlertDialog(
              title: const Text(
                'بحث عن مدفوعات شهر',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // اختيار السنة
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
                    onChanged: (value) {
                      setDialogState(() {
                        tempYear = value;
                        // إعادة تعيين الشهر لأول شهر متاح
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
                  // اختيار الشهر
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
                    onChanged: (value) {
                      setDialogState(() => tempMonth = value);
                    },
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
                    style: TextStyle(fontFamily: 'Amiri', color: Colors.white),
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
  //     // ✅ نبحث عن الصيغتين المحتملتين
  //     final paddedMonthName =
  //         '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
  //     final normalMonthName = '$month/$year'; // 7/2018

  //     debugPrint('🔍 نبحث عن: "$paddedMonthName" و "$normalMonthName"');

  //     // ✅ استعلامين بالتوازي (أسرع من التسلسل)
  //     final snapshots = await Future.wait([
  //       _firestore
  //           .collectionGroup('payments')
  //           .where('month_name', isEqualTo: paddedMonthName)
  //           .where('payment_amount', isGreaterThan: 0)
  //           .get(),
  //       _firestore
  //           .collectionGroup('payments')
  //           .where('month_name', isEqualTo: normalMonthName)
  //           .where('payment_amount', isGreaterThan: 0)
  //           .get(),
  //     ]);

  //     // ✅ دمج النتائج
  //     final allDocs = <QueryDocumentSnapshot>[
  //       ...snapshots[0].docs,
  //       ...snapshots[1].docs,
  //     ];

  //     debugPrint('✅ نتائج البحث: ${allDocs.length}');

  //     final List<Map<String, dynamic>> results = [];

  //     for (final paymentDoc in allDocs) {
  //       final pathSegments = paymentDoc.reference.path.split('/');
  //       if (pathSegments.length < 4) continue;

  //       // ✅ التصحيح: اسم المجموعة الأصلي في [0]
  //       final parentCollection = pathSegments[0];
  //       if (parentCollection != 'installments' &&
  //           parentCollection != 'ex_installments') {
  //         continue;
  //       }

  //       // ✅ التصحيح: customerId في [1]
  //       final customerId = pathSegments[1];

  //       final paymentData = paymentDoc.data() as Map<String, dynamic>;

  //       // ✅ نستخدم amount_paid (المبلغ المدفوع فعلاً)
  //       final amountPaid =
  //           (paymentData['amount_paid'] as num?)?.toDouble() ??
  //           (paymentData['payment_amount'] as num?)?.toDouble() ??
  //           0.0;

  //       final paymentDate = paymentData['payment_date'];

  //       // ✅ جلب اسم العميل
  //       String customerName = 'غير معروف';
  //       try {
  //         final customerDoc =
  //             await _firestore
  //                 .collection(parentCollection)
  //                 .doc(customerId)
  //                 .get();

  //         if (customerDoc.exists) {
  //           final cData = customerDoc.data();
  //           final name = cData?['customer_name'] as String?;
  //           if (name != null && name.trim().isNotEmpty) {
  //             customerName = name.trim();
  //           }
  //         }
  //       } catch (e) {
  //         debugPrint('⚠️ خطأ في جلب اسم العميل: $e');
  //       }

  //       // ✅ تحويل التاريخ (يدعم Timestamp و String)
  //       String dateStr = '-';
  //       DateTime? dateObj;
  //       if (paymentDate is Timestamp) {
  //         dateObj = paymentDate.toDate();
  //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
  //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
  //         try {
  //           dateObj = DateTime.parse(paymentDate);
  //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
  //         } catch (_) {
  //           dateStr = paymentDate;
  //         }
  //       }

  //       results.add({
  //         'customer_name': customerName,
  //         'amount_paid': amountPaid,
  //         'payment_date_str': dateStr,
  //         'payment_date_obj': dateObj,
  //         'customer_id': customerId,
  //         'source': parentCollection,
  //       });
  //     }

  //     // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
  //     results.sort((a, b) {
  //       final da = a['payment_date_obj'] as DateTime?;
  //       final db = b['payment_date_obj'] as DateTime?;
  //       if (da == null && db == null) return 0;
  //       if (da == null) return 1;
  //       if (db == null) return -1;
  //       return da.compareTo(db);
  //     });

  //     if (!mounted) return;
  //     setState(() {
  //       _searchResults = results;
  //       _isSearching = false;
  //     });

  //     if (results.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('❌ خطأ في البحث: $e');
  //     if (!mounted) return;
  //     setState(() => _isSearching = false);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
  //   }
  // }
  Future<void> _searchMonthPayments(int year, int month) async {
    setState(() {
      _isSearching = true;
      _searchResults = [];
    });

    try {
      // ✅ الصيغتين المحتملتين للشهر
      final paddedMonthName =
          '${month.toString().padLeft(2, '0')}/$year'; // 07/2018
      final normalMonthName = '$month/$year'; // 7/2018

      debugPrint('🔍 البحث عن: "$paddedMonthName" أو "$normalMonthName"');

      // استخدم الصيغ الفريدة؛ في الشهور ذات رقمين (مثل 10) الصيغتان متطابقتان.
      final monthNames = {paddedMonthName, normalMonthName};
      final snapshots = await Future.wait(
        monthNames.map(
          (monthName) =>
              _firestore
                  .collectionGroup('payments')
                  .where('month_name', isEqualTo: monthName)
                  .where('payment_amount', isGreaterThan: 0)
                  .get(),
        ),
      );

      final allDocs = snapshots.expand((snapshot) => snapshot.docs).toList();

      debugPrint('✅ نتائج البحث الخام: ${allDocs.length}');

      // ============================================================
      // ✅ الخطوة 1: جمع الـ customerIds الفريدة + raw payments
      // ============================================================
      final Set<String> uniqueCustomerKeys = {};
      final List<Map<String, dynamic>> rawPayments = [];

      for (final paymentDoc in allDocs) {
        final pathSegments = paymentDoc.reference.path.split('/');
        if (pathSegments.length < 4) continue;

        final parentCollection = pathSegments[0];
        if (parentCollection != 'installments' &&
            parentCollection != 'ex_installments') {
          continue;
        }

        final customerId = pathSegments[1];
        final paymentData = paymentDoc.data() as Map<String, dynamic>;

        // ✅ تصحيح: نستخدم payment_amount مش amount_paid
        final paymentAmount =
            (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;

        // فلترة المدفوعات اللي مبلغها <= 0
        if (paymentAmount <= 0) continue;

        final customerKey = '$parentCollection/$customerId';
        uniqueCustomerKeys.add(customerKey);

        rawPayments.add({
          'customer_key': customerKey,
          'customer_id': customerId,
          'parent_collection': parentCollection,
          'payment_amount': paymentAmount,
          'payment_date': paymentData['payment_date'],
        });
      }

      debugPrint('✅ دفعات صالحة: ${rawPayments.length}');
      debugPrint('✅ عملاء فريدين: ${uniqueCustomerKeys.length}');

      // ============================================================
      // ✅ الخطوة 2: جيب كل أسماء العملاء بالتوازي
      // ============================================================
      final customerKeysList = uniqueCustomerKeys.toList();

      final keysToFetch =
          customerKeysList
              .where((key) => !_customerNameCache.containsKey(key))
              .toList();
      final customerDocs = await Future.wait(
        keysToFetch.map((key) {
          final parts = key.split('/');
          return _firestore.collection(parts[0]).doc(parts[1]).get();
        }),
      );

      for (int i = 0; i < keysToFetch.length; i++) {
        final doc = customerDocs[i];
        final name = (doc.data()?['customer_name'] as String?)?.trim();
        _customerNameCache[keysToFetch[i]] =
            doc.exists && name != null && name.isNotEmpty ? name : 'غير معروف';
      }
      final customerNamesMap = _customerNameCache;

      // ============================================================
      // ✅ الخطوة 3: ابني النتائج النهائية
      // ============================================================
      final List<Map<String, dynamic>> results = [];

      for (final raw in rawPayments) {
        final paymentDate = raw['payment_date'];

        String dateStr = '-';
        DateTime? dateObj;
        if (paymentDate is Timestamp) {
          dateObj = paymentDate.toDate();
          dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
        } else if (paymentDate is String && paymentDate.isNotEmpty) {
          try {
            dateObj = DateTime.parse(paymentDate);
            dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
          } catch (_) {
            dateStr = paymentDate;
          }
        }

        results.add({
          'customer_name': customerNamesMap[raw['customer_key']] ?? 'غير معروف',
          'amount_paid': raw['payment_amount'], // ✅ الاسم هنا للعرض فقط
          'payment_date_str': dateStr,
          'payment_date_obj': dateObj,
        });
      }

      // ✅ ترتيب حسب تاريخ السداد (من الأقدم للأحدث)
      results.sort((a, b) {
        final da = a['payment_date_obj'] as DateTime?;
        final db = b['payment_date_obj'] as DateTime?;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });

      if (!mounted) return;
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });

      if (results.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
          ),
        );
      } else {
        debugPrint('🎉 تم العثور على ${results.length} مدفوعة');
      }
    } catch (e) {
      debugPrint('❌ خطأ في البحث: $e');
      if (!mounted) return;
      setState(() => _isSearching = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
    }
  }
  // Future<void> _searchMonthPayments(int year, int month) async {
  //   setState(() {
  //     _isSearching = true;
  //     _searchResults = [];
  //   });

  //   try {
  //     final monthName = '$month/$year';

  //     // ✅ استعلام Collection Group مع فلترة بالشهر
  //     final paymentsSnapshot =
  //         await _firestore
  //             .collectionGroup('payments')
  //             .where('month_name', isEqualTo: monthName)
  //             .where('payment_amount', isGreaterThan: 0)
  //             .orderBy('payment_amount')
  //             .orderBy('payment_date', descending: false)
  //             .get();

  //     debugPrint('✅ نتائج البحث: ${paymentsSnapshot.docs.length}');

  //     final List<Map<String, dynamic>> results = [];

  //     for (final paymentDoc in paymentsSnapshot.docs) {
  //       final pathSegments = paymentDoc.reference.path.split('/');
  //       if (pathSegments.length < 4) continue;

  //       // final parentCollection = pathSegments[pathSegments.length - 3];
  //       final parentCollection = pathSegments[0];
  //       if (parentCollection != 'installments' &&
  //           parentCollection != 'ex_installments') {
  //         continue;
  //       }

  //       // customerId موجود في المسار: collection/{customerId}/payments/{paymentId}
  //       final customerId = pathSegments[pathSegments.length - 2];

  //       final paymentData = paymentDoc.data();
  //       final paymentAmount =
  //           (paymentData['payment_amount'] as num?)?.toDouble() ?? 0.0;
  //       final paymentDate = paymentData['payment_date'];

  //       // جلب اسم العميل
  //       String customerName = 'غير معروف';
  //       try {
  //         final customerDoc =
  //             await _firestore
  //                 .collection(parentCollection)
  //                 .doc(customerId)
  //                 .get();

  //         if (customerDoc.exists) {
  //           final cData = customerDoc.data();
  //           customerName =
  //               (cData?['customer_name'] as String?)?.trim().isNotEmpty == true
  //                   ? cData!['customer_name'] as String
  //                   : 'غير معروف';
  //         }
  //       } catch (e) {
  //         debugPrint('خطأ في جلب اسم العميل: $e');
  //       }

  //       // تحويل التاريخ
  //       String dateStr = '-';
  //       DateTime? dateObj;
  //       if (paymentDate is Timestamp) {
  //         dateObj = paymentDate.toDate();
  //         dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
  //       } else if (paymentDate is String && paymentDate.isNotEmpty) {
  //         try {
  //           dateObj = DateTime.parse(paymentDate);
  //           dateStr = DateFormat('yyyy/MM/dd').format(dateObj);
  //         } catch (_) {
  //           dateStr = paymentDate;
  //         }
  //       }

  //       results.add({
  //         'customer_name': customerName,
  //         'amount_paid': paymentAmount,
  //         'payment_date_str': dateStr,
  //         'payment_date_obj': dateObj,
  //         'customer_id': customerId,
  //         'source': parentCollection,
  //       });
  //     }

  //     // ترتيب حسب التاريخ (من الأقدم للأحدث) - في حالة payment_date مش موجود
  //     results.sort((a, b) {
  //       final da = a['payment_date_obj'] as DateTime?;
  //       final db = b['payment_date_obj'] as DateTime?;
  //       if (da == null && db == null) return 0;
  //       if (da == null) return 1;
  //       if (db == null) return -1;
  //       return da.compareTo(db);
  //     });

  //     if (!mounted) return;
  //     setState(() {
  //       _searchResults = results;
  //       _isSearching = false;
  //     });

  //     if (results.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('لا توجد مدفوعات لشهر ${_monthNameAr(month)} $year'),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('❌ خطأ في البحث: $e');
  //     if (!mounted) return;
  //     setState(() => _isSearching = false);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('حدث خطأ في البحث: $e')));
  //   }
  // }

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
    if (month >= 1 && month <= 12) return names[month - 1];
    return month.toString();
  }

  // ============================ PDF الجدول ============================
  Future<void> _generateSearchResultsPDF() async {
    debugPrint('🚀 بدء إنشاء PDF...');

    // ✅ التحقق 1: الخط العربي
    if (_arabicFont == null) {
      debugPrint('❌ الخط العربي غير محمل');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الخط العربي غير محمل، جاري إعادة المحاولة...'),
          backgroundColor: Colors.orange,
        ),
      );
      await _loadArabicFont();
      if (_arabicFont == null) return;
    }

    // ✅ التحقق 2: وجود نتائج
    if (_searchResults.isEmpty) {
      debugPrint('❌ لا توجد نتائج');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد نتائج لتصديرها'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isGeneratingPdf = true);

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(
          base: _arabicFont!,
          bold: _arabicFont!,
        ),
        // maxPages: 1000,
      );

      final totalAmount = _searchResults.fold<double>(
        0.0,
        (sum, item) => sum + (item['amount_paid'] as double),
      );

      // ✅ تقسيم النتائج على صفحات
      const int rowsPerPage = 25;
      final int totalPages = (_searchResults.length / rowsPerPage).ceil();

      debugPrint('📄 عدد النتائج: ${_searchResults.length}');
      debugPrint('📄 عدد الصفحات المتوقعة: $totalPages');

      for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
        final startIndex = pageIndex * rowsPerPage;
        final endIndex = (startIndex + rowsPerPage).clamp(
          0,
          _searchResults.length,
        );
        final pageRows = _searchResults.sublist(startIndex, endIndex);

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
                    // ===== رأس الصفحة =====
                    pdfLib.Center(
                      child: pdfLib.Text(
                        'تقرير مدفوعات شهر ${_monthNameAr(_selectedMonth!)} $_selectedYear',
                        style: pdfLib.TextStyle(
                          fontSize: 20,
                          fontWeight: pdfLib.FontWeight.bold,
                          color: PdfColors.blue800,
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

                    // ===== ملخص في الصفحة الأولى =====
                    if (pageIndex == 0) ...[
                      pdfLib.Container(
                        padding: const pdfLib.EdgeInsets.all(10),
                        decoration: pdfLib.BoxDecoration(
                          color: PdfColors.green50,
                          border: pdfLib.Border.all(color: PdfColors.green),
                        ),
                        child: pdfLib.Row(
                          mainAxisAlignment:
                              pdfLib.MainAxisAlignment.spaceBetween,
                          children: [
                            pdfLib.Text(
                              'عدد المدفوعات: ${_searchResults.length}',
                              style: pdfLib.TextStyle(
                                fontSize: 13,
                                fontWeight: pdfLib.FontWeight.bold,
                              ),
                            ),
                            pdfLib.Text(
                              'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
                              style: pdfLib.TextStyle(
                                fontSize: 13,
                                fontWeight: pdfLib.FontWeight.bold,
                                color: PdfColors.green900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pdfLib.SizedBox(height: 12),
                    ],

                    // ===== الجدول =====
                    pdfLib.Expanded(
                      child: pdfLib.Table(
                        border: pdfLib.TableBorder.all(
                          color: PdfColors.grey700,
                        ),
                        columnWidths: {
                          0: pdfLib.FlexColumnWidth(1),
                          1: pdfLib.FlexColumnWidth(4),
                          2: pdfLib.FlexColumnWidth(2),
                          3: pdfLib.FlexColumnWidth(2.5),
                        },
                        children: [
                          pdfLib.TableRow(
                            decoration: pdfLib.BoxDecoration(
                              color: PdfColors.blue100,
                            ),
                            children: [
                              _pdfHeaderCell('م'),
                              _pdfHeaderCell('اسم العميل'),
                              _pdfHeaderCell('المبلغ'),
                              _pdfHeaderCell('تاريخ السداد'),
                            ],
                          ),
                          ...List.generate(pageRows.length, (i) {
                            final item = pageRows[i];
                            final globalIndex = startIndex + i + 1;
                            return pdfLib.TableRow(
                              children: [
                                _pdfDataCell('$globalIndex', PdfColors.black),
                                _pdfDataCell(
                                  item['customer_name'] as String,
                                  PdfColors.black,
                                ),
                                _pdfDataCell(
                                  NumberFormat(
                                    '#,###',
                                  ).format(item['amount_paid'] as double),
                                  PdfColors.green900,
                                ),
                                _pdfDataCell(
                                  item['payment_date_str'] as String,
                                  PdfColors.black,
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),

                    // ===== تذييل الصفحة =====
                    pdfLib.SizedBox(height: 8),
                    pdfLib.Text(
                      ' م. محمد ابراهيم - 20 1557069620',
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

      debugPrint('✅ تم إنشاء PDF بعدد صفحات: $totalPages');

      final bytes = await pdf.save();
      debugPrint('✅ حجم الـ PDF: ${bytes.length} bytes');

      // ============================================================
      // ✅ الحفظ: استخدام FilePicker لاختيار مكان الحفظ
      // ============================================================
      final suggestedFileName =
          'مدفوعات_${_monthNameAr(_selectedMonth!)}_$_selectedYear.pdf';

      String? outputFile;

      try {
        // ⚠️ ملاحظة: على الويب، FilePicker.saveFile بيرجع null دايماً
        // لكن بيقوم بتنزيل الملف تلقائياً
        outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'اختر مكان حفظ ملف PDF',
          fileName: suggestedFileName,
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          bytes: bytes, // ✅ تمرير البايتات للحفظ المباشر
        );
      } catch (e) {
        debugPrint('⚠️ خطأ في FilePicker: $e');
        // لو فشل FilePicker، نرجع لـ Printing.sharePdf كخطة بديلة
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
        // المستخدم ألغى الحفظ أو إحنا على الويب
        debugPrint('ℹ️ لم يتم إرجاع مسار (إلغاء أو ويب)');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء الحفظ أو تم التنزيل تلقائياً'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        // ✅ تم الحفظ بنجاح في المسار المحدد
        debugPrint('✅ تم حفظ الملف في: $outputFile');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم حفظ الملف بنجاح ✅'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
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
          fontSize: 13,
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
          fontSize: 11,
          color: color,
          fontWeight: pdfLib.FontWeight.bold,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  // ============================ PDF الصفحة الرئيسية ============================
  Future<void> generateInstallmentPDF() async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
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

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Column(
                    children: [
                      pdfLib.Center(
                        child: pdfLib.Text(
                          'الوارد من الاقساط',
                          style: pdfLib.TextStyle(
                            fontSize: 24,
                            fontWeight: pdfLib.FontWeight.bold,
                            color: PdfColors.green,
                          ),
                        ),
                      ),
                      pdfLib.SizedBox(height: 20),
                      pdfLib.Center(
                        child: pdfLib.Text(
                          'الإجمالي الكلي: ${NumberFormat('#,###').format(totalOverall)}',
                          style: pdfLib.TextStyle(
                            fontSize: 20,
                            fontWeight: pdfLib.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                      pdfLib.SizedBox(height: 30),
                      pdfLib.Text(
                        'اجمالي الأعوام',
                        style: pdfLib.TextStyle(
                          fontSize: 18,
                          fontWeight: pdfLib.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pdfLib.SizedBox(height: 10),
                      _buildYearlyTotalsTablePdf(),
                      pdfLib.SizedBox(height: 30),
                      ..._buildYearlyDetailsTablesPdf(),
                    ],
                  ),
                ),
              ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'الوارد_من_الاقساط_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      if (!mounted) return;
      setState(() => _isGeneratingPdf = false);
    }
  }

  pdfLib.Widget _buildYearlyTotalsTablePdf() {
    return pdfLib.Container(
      margin: const pdfLib.EdgeInsets.only(bottom: 20),
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.blue800),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FlexColumnWidth(3),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
            children: [
              _buildPdfHeaderCell('العام', PdfColors.blue800),
              _buildPdfHeaderCell('الإجمالي', PdfColors.blue800),
            ],
          ),
          ...yearlyTotals.entries.map((entry) {
            return pdfLib.TableRow(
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
      ),
    );
  }

  List<pdfLib.Widget> _buildYearlyDetailsTablesPdf() {
    return yearlyMonthlyPayments.entries.map((yearEntry) {
      return pdfLib.Column(
        children: [
          pdfLib.SizedBox(height: 20),
          pdfLib.Container(
            padding: const pdfLib.EdgeInsets.all(8),
            decoration: pdfLib.BoxDecoration(
              color: PdfColors.blue50,
              border: pdfLib.Border.all(color: PdfColors.blue800),
            ),
            child: pdfLib.Row(
              mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
              children: [
                pdfLib.Text(
                  'سنة ${yearEntry.key}',
                  style: pdfLib.TextStyle(
                    fontSize: 16,
                    fontWeight: pdfLib.FontWeight.bold,
                  ),
                ),
                pdfLib.Text(
                  'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
                  style: pdfLib.TextStyle(
                    fontSize: 16,
                    fontWeight: pdfLib.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.grey),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(2),
              1: pdfLib.FlexColumnWidth(3),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildPdfHeaderCell('الشهر', PdfColors.red),
                  _buildPdfHeaderCell('المبلغ', PdfColors.green),
                ],
              ),
              ...yearEntry.value.entries.map((monthEntry) {
                return pdfLib.TableRow(
                  children: [
                    _buildPdfDataCell(
                      monthEntry.key.toString(),
                      PdfColors.purple900,
                    ),
                    _buildPdfDataCell(
                      NumberFormat('#,###').format(monthEntry.value),
                      PdfColors.green900,
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ],
      );
    }).toList();
  }

  pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          fontSize: 14,
          color: color,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: pdfLib.FontWeight.bold,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  // ============================ واجهة المستخدم ============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الوارد من الأقساط',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        actions: [
          // زر البحث
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white, size: 28),
            tooltip: 'بحث عن مدفوعات شهر',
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
                    // شريط الإجمالي الكلي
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
                              fontSize: 16,
                              fontFamily: 'Amiri',
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            NumberFormat('#,###').format(totalOverall),
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'Amiri',
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // شريط نتائج البحث (لو موجود)
                    if (_isSearching)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      )
                    else if (_searchResults.isNotEmpty)
                      _buildSearchResultsSection(),
                    // الجدول الرئيسي
                    Expanded(child: _buildMainContent()),
                  ],
                ),
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        heroTag: 'pdf_button',
        onPressed: generateInstallmentPDF,
        child:
            _isGeneratingPdf
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.picture_as_pdf, size: 30),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildSearchResultsSection() {
    final totalAmount = _searchResults.fold<double>(
      0.0,
      (sum, item) => sum + (item['amount_paid'] as double),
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
          // رأس القسم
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
                // زر PDF للجدول
                ElevatedButton.icon(
                  onPressed:
                      _isGeneratingPdf ? null : _generateSearchResultsPDF,
                  icon: const Icon(Icons.picture_as_pdf, size: 20),
                  label: const Text(
                    'PDF',
                    style: TextStyle(fontFamily: 'Amiri'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                // زر إغلاق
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
          // ملخص
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.green.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'عدد المدفوعات: ${_searchResults.length}',
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'الإجمالي: ${NumberFormat('#,###').format(totalAmount)}',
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
          // الجدول
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: SingleChildScrollView(
              child: SizedBox(
                width: double.infinity,
                child: DataTable(
                  columnSpacing: 20,
                  horizontalMargin: 12,
                  headingRowHeight: 50,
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
                        'المبلغ',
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
                        'تاريخ السداد',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue,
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
                            ).format(item['amount_paid'] as double),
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
                            item['payment_date_str'] as String,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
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

  Widget _buildMainContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // عمود الإجماليات
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400, width: 1),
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
                  fontSize: 16,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'العام',
                      style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'الإجمالي',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.green,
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
                            Text(
                              entry.key.toString(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Amiri',
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              NumberFormat('#,###').format(entry.value),
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Amiri',
                              ),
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
        // عمود تفاصيل الشهور
        Expanded(
          flex: 7,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ...yearlyMonthlyPayments.entries.map((yearEntry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'سنة ${yearEntry.key}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Amiri',
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Amiri',
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columnSpacing: 100,
                                horizontalMargin: 10,
                                headingRowHeight: 100,
                                dataRowHeight: 40,
                                headingTextStyle: const TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Amiri',
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                                dataTextStyle: const TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Amiri',
                                  color: Colors.green,
                                ),
                                columns: const [
                                  DataColumn(
                                    label: Text(
                                      'الشهر',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontFamily: 'Amiri',
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'المبلغ',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontFamily: 'Amiri',
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    numeric: true,
                                  ),
                                ],
                                rows:
                                    yearEntry.value.entries.map((monthEntry) {
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            Text(
                                              monthEntry.key.toString(),
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontFamily: 'Amiri',
                                                fontWeight: FontWeight.bold,
                                                color: Colors.purple.shade900,
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              NumberFormat(
                                                '#,###',
                                              ).format(monthEntry.value),
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontFamily: 'Amiri',
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green.shade900,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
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
    );
  }
}
