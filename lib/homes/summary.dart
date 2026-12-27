import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  List<Map<String, dynamic>> _properties = [];
  Map<String, dynamic> _totals = {
    'paid': 0.0,
    'remaining': 0.0,
    'fixed': 0.0,
    'additional': 0.0,
    'total': 0.0,
    'expenses': 0.0,
    'net': 0.0,
  };

  bool _isLoading = true;
  bool _isGeneratingPdf = false;
  final NumberFormat _numberFormat = NumberFormat.decimalPattern('ar');
  pw.Font? _arabicFont;

  @override
  void initState() {
    super.initState();
    _fetchProperties();
    _loadArabicFont();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() => _arabicFont = pw.Font.ttf(fontData.buffer.asByteData()));
    } catch (e) {
      debugPrint('Failed to load font: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
    }
  }

  Future<void> _fetchProperties() async {
    try {
      final propertiesSnapshot =
          await FirebaseFirestore.instance
              .collection('added_homes')
              .orderBy('timestamp', descending: false)
              .get();

      if (propertiesSnapshot.docs.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      List<Map<String, dynamic>> properties = [];
      Map<String, dynamic> totals = {
        'paid': 0.0,
        'remaining': 0.0,
        'fixed': 0.0,
        'additional': 0.0,
        'total': 0.0,
        'expenses': 0.0,
        'net': 0.0,
      };

      for (var propertyDoc in propertiesSnapshot.docs) {
        final propertyName = propertyDoc['name'] as String;

        final clientsQuery =
            await FirebaseFirestore.instance
                .collection('added_clients')
                .where('propertyName', isEqualTo: propertyName)
                .get();

        final exClientsQuery =
            await FirebaseFirestore.instance
                .collection('ex-clients')
                .where('propertyName', isEqualTo: propertyName)
                .get();

        double paid = 0.0;
        double remaining = 0.0;
        double fixed = 0.0;
        double additional = 0.0;

        // معالجة العملاء الحاليين بأمان
        for (var client in clientsQuery.docs) {
          paid += _parseNumber(client.data()['totalPaid']);
          remaining += _parseNumber(client.data()['totalRemaining']);
          fixed += _parseNumber(
            client.data()['totalFixed'] ?? 0.0,
          ); // القيمة الافتراضية
          additional += _parseNumber(
            client.data()['totalAdditional'] ?? 0.0,
          ); // القيمة الافتراضية
        }

        // معالجة العملاء السابقين بأمان
        for (var exClient in exClientsQuery.docs) {
          paid += _parseNumber(exClient.data()['totalPaid']);
          remaining += _parseNumber(exClient.data()['totalRemaining']);
          fixed += _parseNumber(
            exClient.data()['totalFixed'] ?? 0.0,
          ); // القيمة الافتراضية
          additional += _parseNumber(
            exClient.data()['totalAdditional'] ?? 0.0,
          ); // القيمة الافتراضية
        }

        double expenses = 0.0;
        final expensesQuery =
            await FirebaseFirestore.instance
                .collection('expenses')
                .where('property', isEqualTo: propertyName)
                .get();

        for (var expense in expensesQuery.docs) {
          expenses += _parseNumber(expense.data()['amount']);
        }

        double total = paid + fixed + additional;
        double net = total - expenses;

        properties.add({
          'name': propertyName,
          'paid': paid,
          'remaining': remaining,
          'fixed': fixed,
          'additional': additional,
          'total': total,
          'expenses': expenses,
          'net': net,
        });

        totals['paid'] += paid;
        totals['remaining'] += remaining;
        totals['fixed'] += fixed;
        totals['additional'] += additional;
        totals['total'] += total;
        totals['expenses'] += expenses;
        totals['net'] += net;
      }

      setState(() {
        _properties = properties;
        _totals = totals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "حدث خطأ أثناء جلب البيانات: $e",
            style: const TextStyle(fontFamily: 'Amiri'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  // Future<void> _fetchProperties() async {
  //   try {
  //     final propertiesSnapshot =
  //         await FirebaseFirestore.instance
  //             .collection('added_homes')
  //             .orderBy('timestamp', descending: false)
  //             .get();

  //     if (propertiesSnapshot.docs.isEmpty) {
  //       setState(() => _isLoading = false);
  //       return;
  //     }

  //     List<Map<String, dynamic>> properties = [];
  //     Map<String, dynamic> totals = {
  //       'paid': 0.0,
  //       'remaining': 0.0,
  //       'fixed': 0.0,
  //       'additional': 0.0,
  //       'total': 0.0,
  //       'expenses': 0.0,
  //       'net': 0.0,
  //     };

  //     for (var propertyDoc in propertiesSnapshot.docs) {
  //       final propertyName = propertyDoc['name'] as String;

  //       final clientsQuery =
  //           await FirebaseFirestore.instance
  //               .collection('added_clients')
  //               .where('propertyName', isEqualTo: propertyName)
  //               .get();

  //       final exClientsQuery =
  //           await FirebaseFirestore.instance
  //               .collection('ex-clients')
  //               .where('propertyName', isEqualTo: propertyName)
  //               .get();

  //       double paid = 0.0;
  //       double remaining = 0.0;
  //       double fixed = 0.0;
  //       double additional = 0.0;

  //       for (var client in clientsQuery.docs) {
  //         paid += _parseNumber(client['totalPaid']);
  //         remaining += _parseNumber(client['totalRemaining']);
  //         fixed += _parseNumber(client['totalFixed']);
  //         additional += _parseNumber(client['totalAdditional']);
  //       }

  //       for (var exClient in exClientsQuery.docs) {
  //         paid += _parseNumber(exClient['totalPaid']);
  //         remaining += _parseNumber(exClient['totalRemaining']);
  //         fixed += _parseNumber(exClient['totalFixed']);
  //         additional += _parseNumber(exClient['totalAdditional']);
  //       }

  //       double expenses = 0.0;
  //       final expensesQuery =
  //           await FirebaseFirestore.instance
  //               .collection('expenses')
  //               .where(
  //                 'property',
  //                 isEqualTo: propertyName,
  //               ) // تغيير من 'name' إلى 'property'
  //               .get();

  //       for (var expense in expensesQuery.docs) {
  //         expenses += _parseNumber(expense['amount']);
  //       }

  //       double total = paid + fixed + additional;
  //       double net = total - expenses;

  //       properties.add({
  //         'name': propertyName,
  //         'paid': paid,
  //         'remaining': remaining,
  //         'fixed': fixed,
  //         'additional': additional,
  //         'total': total,
  //         'expenses': expenses,
  //         'net': net,
  //       });

  //       totals['paid'] += paid;
  //       totals['remaining'] += remaining;
  //       totals['fixed'] += fixed;
  //       totals['additional'] += additional;
  //       totals['total'] += total;
  //       totals['expenses'] += expenses;
  //       totals['net'] += net;
  //     }

  //     setState(() {
  //       _properties = properties;
  //       _totals = totals;
  //       _isLoading = false;
  //     });
  //   } catch (e) {
  //     setState(() => _isLoading = false);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           "حدث خطأ أثناء جلب البيانات: $e",
  //           style: const TextStyle(fontFamily: 'Amiri'),
  //         ),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }
  double _parseNumber(dynamic value) {
    if (value == null) return 0.0;
    if (value == '') return 0.0;
    return value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0.0;
  }
  // double _parseNumber(dynamic value) {
  //   if (value == null) return 0.0;
  //   return value is num
  //       ? value.toDouble()
  //       : double.tryParse(value.toString()) ?? 0.0;
  // }

  String _formatNumber(dynamic value) {
    try {
      final number = _parseNumber(value);
      return '${_numberFormat.format(number)} ر.س';
    } catch (e) {
      return '0 ر.س';
    }
  }

  Widget _buildPropertyTable(Map<String, dynamic> property) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                property['name'] ?? '',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                ),
              ),
            ),
            Table(
              border: TableBorder.all(color: Colors.grey),
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
              },
              children: [
                _buildTableRow('المبالغ المدفوعة', property['paid']),
                _buildTableRow('المبالغ المتبقية', property['remaining']),
                _buildTableRow('المبالغ الثابتة', property['fixed']),
                _buildTableRow('المبالغ الإضافية', property['additional']),
                _buildTableRow('الإجمالي', property['total'], isTotal: true),
                _buildTableRow('إجمالي المصروفات', property['expenses']),
                _buildTableRow('إجمالي الصافي', property['net'], isNet: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildTableRow(
    String label,
    dynamic value, {
    bool isTotal = false,
    bool isNet = false,
  }) {
    final color =
        isNet
            ? (_parseNumber(value) >= 0 ? Colors.green : Colors.red)
            : Colors.black;

    return TableRow(
      decoration: BoxDecoration(
        color: isTotal || isNet ? Colors.blue[50] : null,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontFamily: 'Amiri'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            _formatNumber(value),
            style: TextStyle(
              fontSize: 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: color,
              fontFamily: 'Amiri',
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalsTable() {
    return Card(
      elevation: 3,
      color: Colors.blue[100],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'مجموع العقارات',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                ),
              ),
            ),
            Table(
              border: TableBorder.all(color: Colors.grey),
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
              },
              children: [
                _buildTableRow('المبالغ المدفوعة', _totals['paid']),
                _buildTableRow('المبالغ المتبقية', _totals['remaining']),
                _buildTableRow('المبالغ الثابتة', _totals['fixed']),
                _buildTableRow('المبالغ الإضافية', _totals['additional']),
                _buildTableRow('الإجمالي', _totals['total'], isTotal: true),
                _buildTableRow('إجمالي المصروفات', _totals['expenses']),
                _buildTableRow('إجمالي الصافي', _totals['net'], isNet: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildPdfCell(
    String text, {
    bool isHeader = false,
    PdfColor? textColor,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Center(
        child: pw.Text(
          text,
          style: pw.TextStyle(
            font: _arabicFont,
            fontSize: 10,
            fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: textColor ?? (isHeader ? PdfColors.white : PdfColors.black),
          ),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );
  }

  // دالة مساعدة لإنشاء صفوف الجدول
  pw.TableRow _buildPdfTableRow(
    String label,
    dynamic value, {
    bool isTotal = false,
    bool isNet = false,
    PdfColor? color,
  }) {
    return pw.TableRow(
      decoration:
          isTotal || isNet ? pw.BoxDecoration(color: PdfColors.blue50) : null,
      children: [
        _buildPdfCell(label),
        _buildPdfCell(
          _formatNumber(value),
          textColor:
              color ??
              (isNet
                  ? (_parseNumber(value) >= 0 ? PdfColors.green : PdfColors.red)
                  : PdfColors.black),
        ),
      ],
    );
  }

  // دالة مساعدة لتنسيق الأرقام

  // دالة مساعدة لتحويل القيمة إلى رقم

  Future<void> _generatePdf() async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() => _isGeneratingPdf = true);

    try {
      final pdf = pw.Document(theme: pw.ThemeData.withFont(base: _arabicFont!));

      // صفحة العنوان
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'ملخص العقارات',
                      style: pw.TextStyle(
                        font: _arabicFont,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800,
                      ),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'تاريخ التقرير: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
                      style: pw.TextStyle(font: _arabicFont, fontSize: 14),
                    ),
                    pw.SizedBox(height: 30),
                    pw.Text(
                      'إجمالي العقارات: ${_properties.length}',
                      style: pw.TextStyle(font: _arabicFont, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

      // صفحة تفاصيل العقارات
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                children: [
                  pw.Text(
                    'تفاصيل العقارات',
                    style: pw.TextStyle(
                      font: _arabicFont,
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey),
                    columnWidths: {
                      0: pw.FlexColumnWidth(1.5),
                      1: pw.FlexColumnWidth(1),
                      2: pw.FlexColumnWidth(1),
                      3: pw.FlexColumnWidth(1),
                      4: pw.FlexColumnWidth(1),
                      5: pw.FlexColumnWidth(1),
                      6: pw.FlexColumnWidth(1),
                      7: pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        decoration: pw.BoxDecoration(color: PdfColors.blue700),
                        children: [
                          _buildPdfHeaderCell('اسم العقار'),
                          _buildPdfHeaderCell('المدفوع'),
                          _buildPdfHeaderCell('المتبقي'),
                          _buildPdfHeaderCell('الثابتة'),
                          _buildPdfHeaderCell('الإضافية'),
                          _buildPdfHeaderCell('الإجمالي'),
                          _buildPdfHeaderCell('المصروفات'),
                          _buildPdfHeaderCell('الصافي'),
                        ],
                      ),
                      ..._properties.map((property) {
                        final netColor =
                            _parseNumber(property['net']) >= 0
                                ? PdfColors.green
                                : PdfColors.red;

                        return pw.TableRow(
                          decoration: pw.BoxDecoration(
                            color:
                                _properties.indexOf(property) % 2 == 0
                                    ? PdfColors.white
                                    : PdfColors.grey50,
                          ),
                          children: [
                            _buildPdfDataCell(property['name'] ?? ''),
                            _buildPdfDataCell(_formatNumber(property['paid'])),
                            _buildPdfDataCell(
                              _formatNumber(property['remaining']),
                            ),
                            _buildPdfDataCell(_formatNumber(property['fixed'])),
                            _buildPdfDataCell(
                              _formatNumber(property['additional']),
                            ),
                            _buildPdfDataCell(
                              _formatNumber(property['total']),
                              isBold: true,
                            ),
                            _buildPdfDataCell(
                              _formatNumber(property['expenses']),
                              isBold: true,
                            ),
                            _buildPdfDataCell(
                              _formatNumber(property['net']),
                              textColor: netColor,
                              isBold: true,
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      // صفحة الإجماليات
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                children: [
                  pw.Text(
                    'إجماليات العقارات',
                    style: pw.TextStyle(
                      font: _arabicFont,
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey),
                    columnWidths: {
                      0: pw.FlexColumnWidth(2),
                      1: pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        decoration: pw.BoxDecoration(color: PdfColors.blue700),
                        children: [
                          _buildPdfHeaderCell('البند'),
                          _buildPdfHeaderCell('القيمة'),
                        ],
                      ),
                      _buildPdfSummaryRow('المبالغ المدفوعة', _totals['paid']),
                      _buildPdfSummaryRow(
                        'المبالغ المتبقية',
                        _totals['remaining'],
                      ),
                      _buildPdfSummaryRow('المبالغ الثابتة', _totals['fixed']),
                      _buildPdfSummaryRow(
                        'المبالغ الإضافية',
                        _totals['additional'],
                      ),
                      _buildPdfSummaryRow(
                        'الإجمالي',
                        _totals['total'],
                        isTotal: true,
                      ),
                      _buildPdfSummaryRow(
                        'إجمالي المصروفات',
                        _totals['expenses'],
                      ),
                      _buildPdfSummaryRow(
                        'إجمالي الصافي',
                        _totals['net'],
                        isNet: true,
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 30),
                  pw.Text(
                    'ملاحظات:',
                    style: pw.TextStyle(
                      font: _arabicFont,
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'هذا التقرير تم إنشاؤه تلقائياً من نظام TIBR | تِبْر للعقارات',
                    style: pw.TextStyle(font: _arabicFont, fontSize: 12),
                  ),
                ],
              ),
            );
          },
        ),
      );

      // حفظ الملف باستخدام FilePicker
      await _savePdfToUserSelectedLocation(await pdf.save());
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  pw.TableRow _buildPdfSummaryRow(
    String label,
    dynamic value, {
    bool isTotal = false,
    bool isNet = false,
  }) {
    final textColor =
        isNet
            ? (_parseNumber(value) >= 0 ? PdfColors.green : PdfColors.red)
            : PdfColors.black;

    return pw.TableRow(
      decoration:
          isTotal || isNet ? pw.BoxDecoration(color: PdfColors.blue50) : null,
      children: [
        _buildPdfDataCell(label, isBold: isTotal || isNet),
        _buildPdfDataCell(
          _formatNumber(value),
          textColor: textColor,
          isBold: isTotal || isNet,
        ),
      ],
    );
  }

  pw.Widget _buildPdfHeaderCell(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Center(
        child: pw.Text(
          text,
          style: pw.TextStyle(
            font: _arabicFont,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );
  }

  pw.Widget _buildPdfDataCell(
    String text, {
    PdfColor? textColor,
    bool isBold = false,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Center(
        child: pw.Text(
          text,
          style: pw.TextStyle(
            font: _arabicFont,
            fontSize: 8,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: textColor ?? PdfColors.black,
          ),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _savePdfToUserSelectedLocation(Uint8List pdfBytes) async {
    try {
      // اختر المجلد
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory == null) {
        // المستخدم ألغى العملية
        return;
      }

      final filePath = '$selectedDirectory/ملخص_العقارات.pdf';

      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم حفظ ملف PDF في: $filePath')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحفظ: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _properties.isEmpty
              ? const Center(
                child: Text(
                  'لا توجد عقارات مسجلة',
                  style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
                ),
              )
              : Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        ..._properties.map(_buildPropertyTable).toList(),
                        const SizedBox(height: 24),
                        _buildTotalsTable(),
                        const SizedBox(height: 80), // مساحة للزر العائم
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: FloatingActionButton(
                              mini: true,
                              onPressed: _generatePdf,
                              backgroundColor: Colors.red,
                              child:
                                  _isGeneratingPdf
                                      ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                      : const Icon(
                                        Icons.picture_as_pdf,
                                        color: Colors.white,
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
    );
  }
}
