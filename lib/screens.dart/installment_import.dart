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
  Map<int, Map<int, double>> yearlyMonthlyPayments = {};
  Map<int, double> yearlyTotals = {};
  bool isLoading = true;
  double totalOverall = 0.0;
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;
  Future? _fetchDataFuture;

  @override
  void initState() {
    super.initState();
    _fetchDataFuture = _fetchPaymentData();
    _loadArabicFont();
  }

  @override
  void dispose() {
    _fetchDataFuture?.ignore();
    super.dispose();
  }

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

  Future<void> generateInstallmentPDF() async {
    if (_arabicFont == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    if (!mounted) return;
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

  Future<void> _fetchPaymentData() async {
    try {
      final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
      final Map<int, double> tempYearlyTotals = {};
      double tempOverallTotal = 0.0;

      final collections = ['installments', 'ex_installments'];

      for (final collection in collections) {
        final customersSnapshot = await _firestore.collection(collection).get();

        for (final customerDoc in customersSnapshot.docs) {
          final paymentsSnapshot =
              await _firestore
                  .collection(collection)
                  .doc(customerDoc.id)
                  .collection('payments')
                  .where('payment_amount', isGreaterThan: 0)
                  .get();

          for (final paymentDoc in paymentsSnapshot.docs) {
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
      if (!mounted) return;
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
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  children: [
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
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                                          fontSize: 18,
                                          fontFamily: 'Amiri',
                                        ),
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
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontFamily: 'Amiri',
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              Text(
                                                NumberFormat(
                                                  '#,###',
                                                ).format(entry.value),
                                                style: TextStyle(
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
                                                  columnSpacing: 100,
                                                  horizontalMargin: 10,
                                                  headingRowHeight: 100,
                                                  dataRowHeight: 40,
                                                  headingTextStyle:
                                                      const TextStyle(
                                                        fontSize: 20,
                                                        fontFamily: 'Amiri',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                  dataTextStyle:
                                                      const TextStyle(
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
                                                          fontWeight:
                                                              FontWeight.bold,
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
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.green,
                                                        ),
                                                      ),
                                                      numeric: true,
                                                    ),
                                                  ],
                                                  rows:
                                                      yearEntry.value.entries.map((
                                                        monthEntry,
                                                      ) {
                                                        return DataRow(
                                                          cells: [
                                                            DataCell(
                                                              Text(
                                                                monthEntry.key
                                                                    .toString(),
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                  fontFamily:
                                                                      'Amiri',
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color:
                                                                      Colors
                                                                          .purple
                                                                          .shade900,
                                                                ),
                                                              ),
                                                            ),
                                                            DataCell(
                                                              Text(
                                                                NumberFormat(
                                                                  '#,###',
                                                                ).format(
                                                                  monthEntry
                                                                      .value,
                                                                ),
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                  fontFamily:
                                                                      'Amiri',
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color:
                                                                      Colors
                                                                          .green
                                                                          .shade900,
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
                      ),
                    ),
                  ],
                ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // FloatingActionButton(mini: true,
          //   onPressed: _fetchPaymentData,
          //   child: const Icon(Icons.refresh, size: 30),
          //   backgroundColor: Colors.blue.shade800,
          // ),
          // const SizedBox(height: 10),
          FloatingActionButton(
            mini: true,
            heroTag: 'pdf_button',
            onPressed: generateInstallmentPDF,
            child: const Icon(Icons.picture_as_pdf, size: 30),
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }
}
