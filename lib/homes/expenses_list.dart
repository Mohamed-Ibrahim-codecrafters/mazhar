import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as pw;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import 'package:intl/intl.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:su_hesapey25/homes/expenses_details.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  late Future<List<Map<String, dynamic>>> _expensesFuture;
  String _searchQuery = '';
  final NumberFormat _numberFormatter = NumberFormat.decimalPattern('ar');

  String formatNumber(dynamic value, {bool withCurrency = true}) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      final formatted = _numberFormatter.format(number);
      return withCurrency ? '$formatted' : formatted;
    } catch (e) {
      return withCurrency ? '0' : '0';
    }
  }

  @override
  void initState() {
    super.initState();
    _expensesFuture = _fetchExpensesData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _expensesFuture = _fetchExpensesData();
    });
  }

  @override
  Widget build(BuildContext context) {
    // return Scaffold(
    return Scaffold(
      appBar: AppBar(
        // centerTitle: true,
        // title: const Text(
        //   'سجل المصروفات',
        //   style: TextStyle(
        //     fontSize: 30,
        //     color: Colors.yellow,
        //     fontFamily: 'Amiri',
        //   ),
        // ),
        // backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              color: Colors.red,
              iconSize: 30,
              tooltip: 'إنشاء PDF للمصروفات',
              onPressed: _generateExpensesPdf,
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            // padding: const EdgeInsets.all(16.0),
            padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث باسم العقار...',
                hintStyle: const TextStyle(fontFamily: 'Amiri'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _expensesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'حدث خطأ: ${snapshot.error}',
                      style: const TextStyle(fontFamily: 'Amiri'),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد بيانات متاحة',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                var expenses = snapshot.data!;

                if (_searchQuery.isNotEmpty) {
                  expenses =
                      expenses.where((expense) {
                        return expense['name']
                            .toString()
                            .toLowerCase()
                            .contains(_searchQuery);
                      }).toList();
                }

                final totalSum = expenses.fold<double>(
                  0,
                  (sum, item) => sum + (item['totalExpenses'] as double),
                );

                return Column(
                  children: [
                    Table(
                      border: TableBorder.all(color: Colors.black, width: 1),
                      columnWidths: {
                        0: const FixedColumnWidth(50.0),
                        1: const FlexColumnWidth(2.0),
                        2: const FixedColumnWidth(200.0),
                        3: const FixedColumnWidth(150.0),
                        4: const FixedColumnWidth(180.0),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(
                            color: Colors.blueGrey[100],
                          ),
                          children: [
                            _buildHeaderCell("م"),
                            _buildHeaderCell("اسم العقار"),
                            _buildHeaderCell("آخر مصروف"),
                            _buildHeaderCell("تاريخ آخر مصروف"),
                            _buildHeaderCell("إجمالي المصروفات"),
                          ],
                        ),
                      ],
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshData,
                        child: SingleChildScrollView(
                          child: Table(
                            border: TableBorder.all(
                              color: Colors.black,
                              width: 1,
                            ),
                            columnWidths: {
                              0: const FixedColumnWidth(50.0),
                              1: const FlexColumnWidth(2.0),
                              2: const FixedColumnWidth(200.0),
                              3: const FixedColumnWidth(150.0),
                              4: const FixedColumnWidth(180.0),
                            },
                            children:
                                expenses.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final expense = entry.value;

                                  return TableRow(
                                    children: [
                                      _buildDataCell('${index + 1}'),
                                      _buildClickableCell(
                                        expense['name'] as String,
                                        onTap: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (_) => ExpensesDetails(
                                                    propertyName:
                                                        expense['name']
                                                            as String,
                                                  ),
                                            ),
                                          );
                                          _refreshData();
                                        },
                                      ),
                                      _buildDataCell(
                                        expense['lastExpense'] as String,
                                      ),
                                      _buildDataCell(
                                        expense['lastDate'] as String,
                                      ),
                                      _buildAmountCell(
                                        expense['totalExpenses'] as double,
                                      ),
                                    ],
                                  );
                                }).toList(),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade400),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'المجموع الكلي: ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                                fontFamily: 'Amiri',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.red),
                              ),
                              child: Text(
                                formatNumber(totalSum),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                  fontSize: 16,
                                  fontFamily: 'Amiri',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton(
      //   mini: true,
      //   onPressed: _generateExpensesPdf,
      //   child: const Icon(Icons.picture_as_pdf),
      //   backgroundColor: Colors.red,
      // ),
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Amiri',
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildClickableCell(String text, {required VoidCallback onTap}) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: GestureDetector(
            onTap: onTap,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildAmountCell(double amount) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Text(
              formatNumber(amount),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
                fontSize: 14,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchExpensesData() async {
    final propertiesSnapshot =
        await FirebaseFirestore.instance.collection('added_homes').get();

    if (propertiesSnapshot.docs.isEmpty) return [];

    final List<Map<String, dynamic>> result = [];

    for (final propertyDoc in propertiesSnapshot.docs) {
      final propertyName = propertyDoc['name'] as String;

      final expensesSnapshot =
          await FirebaseFirestore.instance
              .collection('expenses')
              .where('property', isEqualTo: propertyName)
              .orderBy('timestamp', descending: true)
              .get();

      if (expensesSnapshot.docs.isEmpty) continue;

      double totalExpenses = 0;
      for (final expenseDoc in expensesSnapshot.docs) {
        totalExpenses += (expenseDoc['amount'] as num).toDouble();
      }

      final latestExpense = expensesSnapshot.docs.first;
      final latestDate = (latestExpense['date'] as Timestamp).toDate();
      final formattedDate =
          '${latestDate.day}/${latestDate.month}/${latestDate.year}';

      result.add({
        'name': propertyName,
        'totalExpenses': totalExpenses,
        'lastExpense': latestExpense['description'] as String,
        'lastDate': formattedDate,
      });
    }

    result.sort((a, b) => b['lastDate'].compareTo(a['lastDate']));

    return result;
  }

  bool _isGeneratingPdf = false;
  double _generationProgress = 0.0;
  Future<void> _generateExpensesPdf() async {
    setState(() {
      _isGeneratingPdf = true;
      _generationProgress = 0.0;
    });

    try {
      final expenses = await _fetchExpensesData();
      if (expenses.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد مصروفات لإنشاء ملف PDF')),
        );
        return;
      }

      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      final arabicFont = pw.Font.ttf(fontData.buffer.asByteData());

      final pdf = pw.Document();

      // حساب المجموع الكلي
      final totalSum = expenses.fold<double>(
        0,
        (sum, item) => sum + (item['totalExpenses'] as double),
      );

      // الصفحة الأولى
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: arabicFont),
          build:
              (context) => [
                pw.Center(child: _buildFirstPageHeader(totalSum, arabicFont)),
                pw.Center(child: _buildPropertiesTable(expenses, arabicFont)),
              ],
        ),
      );

      for (final property in expenses) {
        final propertyName = property['name'] as String;
        final expensesSnapshot =
            await FirebaseFirestore.instance
                .collection('expenses')
                .where('property', isEqualTo: propertyName)
                .orderBy('timestamp', descending: false)
                .get();

        if (expensesSnapshot.docs.isEmpty) continue;

        // تقسيم المصروفات إلى مجموعات من 20 لكل صفحة
        final chunks = _chunkList(expensesSnapshot.docs, 20);

        for (final chunk in chunks) {
          pdf.addPage(
            pw.Page(
              pageFormat: PdfPageFormat.a4,
              theme: pw.ThemeData.withFont(base: arabicFont),
              build:
                  (context) => pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Column(
                      children: [
                        _buildPropertyHeader(propertyName, arabicFont),
                        _buildExpensesTable(chunk, arabicFont),
                      ],
                    ),
                  ),
            ),
          );
        }
      }

      await _savePdfToUserSelectedLocation(await pdf.save());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في إنشاء PDF: ${e.toString()}')),
      );
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
    List<List<T>> chunks = [];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(
        list.sublist(
          i,
          i + chunkSize > list.length ? list.length : i + chunkSize,
        ),
      );
    }
    return chunks;
  }

  pw.Widget _buildFirstPageHeader(double totalSum, pw.Font arabicFont) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Text(
            'تقرير المصروفات',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: arabicFont,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'المجموع الكلي: ${_numberFormatter.format(totalSum)}',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              font: arabicFont,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 20),
        ],
      ),
    );
  }

  pw.Widget _buildPropertiesTable(
    List<Map<String, dynamic>> properties,
    pw.Font arabicFont,
  ) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Table(
        border: pw.TableBorder.all(),
        columnWidths: {
          0: pw.FlexColumnWidth(0.5),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(1.5),
          3: pw.FlexColumnWidth(1.5),
          4: pw.FlexColumnWidth(1.5),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('م', arabicFont),
              _buildPdfHeaderCell('اسم العقار', arabicFont),
              _buildPdfHeaderCell('آخر مصروف', arabicFont),
              _buildPdfHeaderCell('تاريخ آخر مصروف', arabicFont),
              _buildPdfHeaderCell('إجمالي المصروفات', arabicFont),
            ],
          ),
          ...properties.asMap().entries.map((entry) {
            final index = entry.key;
            final property = entry.value;

            return pw.TableRow(
              children: [
                _buildPdfDataCell('${index + 1}', arabicFont),
                _buildPdfDataCell(property['name'] as String, arabicFont),
                _buildPdfDataCell(
                  property['lastExpense'] as String,
                  arabicFont,
                ),
                _buildPdfDataCell(property['lastDate'] as String, arabicFont),
                _buildPdfDataCell(
                  _numberFormatter.format(property['totalExpenses'] as double),
                  arabicFont,
                  color: PdfColors.red,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pw.Widget _buildPropertyHeader(String propertyName, pw.Font arabicFont) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Text(
            'تفاصيل مصروفات : $propertyName',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pw.SizedBox(height: 10),
        ],
      ),
    );
  }

  pw.Widget _buildExpensesTable(
    List<QueryDocumentSnapshot> expenses,
    pw.Font arabicFont,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: pw.FlexColumnWidth(0.5),
        1: pw.FlexColumnWidth(1.5),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(1.5),
        4: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildPdfHeaderCell('م', arabicFont),
            _buildPdfHeaderCell('المبلغ', arabicFont),
            _buildPdfHeaderCell('البيان', arabicFont),
            _buildPdfHeaderCell('التاريخ', arabicFont),
            _buildPdfHeaderCell('الملاحظات', arabicFont),
          ],
        ),
        ...expenses.map((expense) {
          final data = expense.data() as Map<String, dynamic>;
          final date = (data['date'] as Timestamp).toDate();
          final formattedDate = '${date.day}/${date.month}/${date.year}';

          return pw.TableRow(
            children: [
              _buildPdfDataCell('${expenses.indexOf(expense) + 1}', arabicFont),
              _buildPdfDataCell(
                _numberFormatter.format((data['amount'] as num).toDouble()),
                arabicFont,
                color: PdfColors.red,
              ),
              _buildPdfDataCell(data['description'] as String, arabicFont),
              _buildPdfDataCell(formattedDate, arabicFont),
              _buildPdfDataCell(data['notes']?.toString() ?? '-', arabicFont),
            ],
          );
        }).toList(),
      ],
    );
  }

  pw.Widget _buildPdfHeaderCell(String text, pw.Font arabicFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          font: arabicFont,
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _buildPdfDataCell(
    String text,
    pw.Font arabicFont, {
    PdfColor? color,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: arabicFont,
          color: color ?? PdfColors.black,
          fontSize: 8,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  Future<void> _savePdfToUserSelectedLocation(Uint8List pdfBytes) async {
    try {
      // اختر المجلد
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory == null) {
        // المستخدم لغى
        return;
      }

      final filePath = '$selectedDirectory/${' تقرير المصروفات'}.pdf';
      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم حفظ ملف PDF في: $filePath')));

      // افتح الملف بعد الحفظ
      // OpenFile.open(filePath);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحفظ: ${e.toString()}')),
      );
    }
  }
}
