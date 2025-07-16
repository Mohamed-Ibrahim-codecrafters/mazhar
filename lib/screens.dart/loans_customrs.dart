import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:su_hesapey25/screens.dart/loans_customer_details.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;

class LoansListScreen extends StatefulWidget {
  const LoansListScreen({super.key});

  @override
  State<LoansListScreen> createState() => _LoansListScreenState();
}

class _LoansListScreenState extends State<LoansListScreen> {
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadArabicFont();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() {
        _arabicFont = pdfLib.Font.ttf(fontData);
      });
    } catch (e) {
      debugPrint('Failed to load font: $e');
    }
  }

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    String loanId,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'تأكيد الحذف',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text(
                  'هل أنت متأكد من رغبتك في حذف هذا القرض؟',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Text(
                  '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceAround,
          actions: <Widget>[
            TextButton(
              child: const Text(
                'إلغاء',
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text(
                'حذف',
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteLoan(loanId, context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteLoan(String loanId, BuildContext context) async {
    // try {
    // First delete all payments under this loan
    final paymentsSnapshot =
        await FirebaseFirestore.instance
            .collection('loans')
            .doc(loanId)
            .collection('payments')
            .get();

    for (var doc in paymentsSnapshot.docs) {
      await doc.reference.delete();
    }

    // Then delete the loan itself
    await FirebaseFirestore.instance.collection('loans').doc(loanId).delete();
  }

  Future<void> generateLoansPDF(List<DocumentSnapshot> loans) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
      );

      loans.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;
        final aTimestamp = aData['timestamp'] ?? Timestamp.now();
        final bTimestamp = bData['timestamp'] ?? Timestamp.now();
        return aTimestamp.compareTo(bTimestamp); // هذا يضع الأقدم أولاً
      });
      for (var loan in loans) {
        final loanData = loan.data() as Map<String, dynamic>;
        final loanId = loan.id;

        // حساب المدفوعات
        double totalPaid = 0;
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('loans')
                .doc(loanId)
                .collection('payments')
                .get();

        for (var doc in paymentsSnapshot.docs) {
          totalPaid += (doc['amount'] as num?)?.toDouble() ?? 0;
        }

        double loanAmount = (loanData['amount'] as num?)?.toDouble() ?? 0;
        double remainingAmount = loanAmount - totalPaid;

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => [
                  _buildPdfHeader(loanData),
                  pdfLib.SizedBox(height: 20),
                  _buildLoanInfoTable(loanData, totalPaid, remainingAmount),
                  pdfLib.SizedBox(height: 30),
                  _buildPaymentsTable(paymentsSnapshot.docs),
                ],
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'كشف_قروض_العملاء_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    }
  }

  pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            'كشف حساب قرض العميل',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildLoanInfoTable(
    Map<String, dynamic> data,
    double totalPaid,
    double remainingAmount,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(2),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
            children: [
              _buildPdfHeaderCell('معلومات القرض'),
              _buildPdfHeaderCell('القيمة'),
            ],
          ),
          _buildLoanInfoRow('مبلغ القرض', _formatPdfNumber(data['amount'])),
          _buildLoanInfoRow('تاريخ القرض', data['loan_date'] ?? 'غير محدد'),
          _buildLoanInfoRow(
            'تاريخ بداية السداد',
            data['payment_start_date'] ?? 'غير محدد',
          ),
          _buildLoanInfoRow('الملاحظات', data['notes'] ?? 'لا يوجد'),
          _buildLoanInfoRow('إجمالي المدفوع', _formatPdfNumber(totalPaid)),
          _buildLoanInfoRow(
            'إجمالي المتبقي',
            _formatPdfNumber(remainingAmount),
          ),
        ],
      ),
    );
  }

  pdfLib.TableRow _buildLoanInfoRow(String label, String value) {
    return pdfLib.TableRow(
      children: [
        _buildPdfDataCell(label, isBold: true),
        _buildPdfDataCell(value),
      ],
    );
  }

  pdfLib.Widget _buildPaymentsTable(List<DocumentSnapshot> payments) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'سجل السداد',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(2),
              2: pdfLib.FlexColumnWidth(2),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildPdfHeaderCell('م'),
                  _buildPdfHeaderCell('التاريخ'),
                  _buildPdfHeaderCell('المبلغ'),
                ],
              ),
              ...payments
                  .map(
                    (payment) => pdfLib.TableRow(
                      children: [
                        _buildPdfDataCell(
                          (payments.indexOf(payment) + 1).toString(),
                        ),
                        _buildPdfDataCell(payment['payment_date'] ?? '-'),
                        _buildPdfDataCell(_formatPdfNumber(payment['amount'])),
                      ],
                    ),
                  )
                  .toList(),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfHeaderCell(String text) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: _arabicFont,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text, {bool isBold = false}) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          font: _arabicFont,
          fontWeight:
              isBold ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  String _formatPdfNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          ' القروض الحسنة',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: const BackButton(color: Colors.white),
      ),

      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0, bottom: 6),
            child: FloatingActionButton(
              heroTag: 'pdf1',
              mini: true,

              onPressed:
                  _isGeneratingPdf
                      ? null
                      : () async {
                        final query =
                            await FirebaseFirestore.instance
                                .collection('loans')
                                .get();
                        await generateLoansPDF(query.docs);
                      },
              child: const Icon(Icons.picture_as_pdf),
              backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
              tooltip: 'إنشاء PDF تفصيلي للعملاء',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6.0, bottom: 6),
            child: FloatingActionButton(
              heroTag: 'pdf2',
              mini: true,
              onPressed:
                  _isGeneratingPdf
                      ? null
                      : () async {
                        final query =
                            await FirebaseFirestore.instance
                                .collection('loans')
                                .get();
                        await generateCompactLoansPDF(query.docs);
                      },
              child: const Icon(Icons.table_chart),
              backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
              tooltip: 'إنشاء PDF للجدول الحالي',
            ),
          ),
        ],
      ),

      body: Stack(
        children: [
          StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection("loans")
                    .orderBy("timestamp", descending: false)
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text("لا توجد قروض مسجلة"));
              }

              List<DocumentSnapshot> documents = snapshot.data!.docs;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Table(
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1,
                          ),
                          columnWidths: {
                            0: const FixedColumnWidth(40), // العمود الأول (م)
                            1: const FlexColumnWidth(2), // اسم العميل
                            2: const FixedColumnWidth(100), // المبلغ
                            3: const FixedColumnWidth(100), // تاريخ القرض
                            4: const FixedColumnWidth(
                              100,
                            ), // تاريخ بداية السداد
                            5: const FlexColumnWidth(1.5), // الملاحظات (الجديد)
                            6: const FixedColumnWidth(100), // إجمالي السداد
                            7: const FixedColumnWidth(100), // المتبقي
                            8: const FixedColumnWidth(60), // عمود الحذف
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(
                                color: Colors.blueGrey[100],
                              ),
                              children: [
                                _buildHeaderCell("م"),
                                _buildHeaderCell("العميل"),
                                _buildHeaderCell("المبلغ"),
                                _buildHeaderCell("تاريخ القرض"),
                                _buildHeaderCell("تاريخ بداية السداد"),
                                _buildHeaderCell("الملاحظات"), // العمود الجديد
                                _buildHeaderCell("اجمالى السداد"),
                                _buildHeaderCell("المتبقى"),
                                _buildHeaderCell("حذف"),
                              ],
                            ),
                          ],
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Table(
                              border: TableBorder.all(
                                color: Colors.black,
                                width: 1,
                              ),
                              columnWidths: {
                                0: const FixedColumnWidth(40),
                                1: const FlexColumnWidth(2),
                                2: const FixedColumnWidth(100),
                                3: const FixedColumnWidth(100),
                                4: const FixedColumnWidth(100),
                                5: const FlexColumnWidth(
                                  1.5,
                                ), // الملاحظات (الجديد)
                                6: const FixedColumnWidth(100),
                                7: const FixedColumnWidth(100),
                                8: const FixedColumnWidth(60),
                              },
                              children:
                                  documents.map((doc) {
                                    double loanAmount =
                                        (doc['amount'] as num?)?.toDouble() ??
                                        0;
                                    return TableRow(
                                      children: [
                                        _buildDataCell(
                                          (documents.indexOf(doc) + 1)
                                              .toString(),
                                        ),
                                        _buildClickableNameCell(
                                          doc['customer_name'] ?? "غير معروف",
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (
                                                      context,
                                                    ) => LoanDetailsScreen(
                                                      loanId: doc.id,
                                                      customerName:
                                                          doc['customer_name'] ??
                                                          "غير معروف",
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                        _buildDataCell(
                                          formatNumber(loanAmount),
                                        ),
                                        _buildDataCell(
                                          doc['loan_date'] ?? "غير محدد",
                                        ),
                                        _buildDataCell(
                                          doc['payment_start_date'] ??
                                              "غير محدد",
                                        ),
                                        _buildNotesCell(
                                          doc['notes'] ?? "لا يوجد",
                                        ), // الخلية الجديدة
                                        _buildPaymentCell(
                                          doc.id,
                                          isPaid: true,
                                          loanAmount: loanAmount,
                                        ),
                                        _buildPaymentCell(
                                          doc.id,
                                          isPaid: false,
                                          loanAmount: loanAmount,
                                        ),
                                        _buildDeleteCell(doc.id, context),
                                      ],
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          if (_isGeneratingPdf)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 5,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'جارٍ إنشاء الملف... من فضلك انتظر',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ... باقي الدوال الموجودة في الكود الأصلي (generateLoansPDF, _buildPdfHeader, etc.) ...

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Amiri',
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Amiri',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  TableCell _buildClickableNameCell(
    String text, {
    required VoidCallback onTap,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildNotesCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, fontFamily: 'Amiri'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  TableCell _buildPaymentCell(
    String loanId, {
    required bool isPaid,
    required double loanAmount,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder<double>(
          future: _calculateTotalPayments(loanId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('...', style: TextStyle(fontSize: 18));
            }

            double totalPaid = snapshot.data ?? 0;
            double amount = isPaid ? totalPaid : (loanAmount - totalPaid);

            return Center(
              child: Text(
                formatNumber(amount),
                style: TextStyle(
                  fontSize: 14,
                  color: isPaid ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  TableCell _buildDeleteCell(String loanId, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red, size: 14),
          onPressed: () => _showDeleteConfirmationDialog(context, loanId),
        ),
      ),
    );
  }

  Future<double> _calculateTotalPayments(String loanId) async {
    try {
      QuerySnapshot paymentsSnapshot =
          await FirebaseFirestore.instance
              .collection('loans')
              .doc(loanId)
              .collection('payments')
              .get();

      double total = 0;
      for (var doc in paymentsSnapshot.docs) {
        total += (doc['amount'] as num?)?.toDouble() ?? 0;
      }
      return total;
    } catch (e) {
      print('Error calculating payments total: $e');
      return 0;
    }
  }

  String formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  Future<void> generateCompactLoansPDF(List<DocumentSnapshot> loans) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() => _isGeneratingPdf = true);

    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );

      final pdfData = await _generateCompactLoansPdfInBackground(
        loans: loans,
        fontData: fontData.buffer.asUint8List(),
        calculateTotalPayments: _calculateTotalPayments,
      );

      await savetablePdfWithPicker(pdfData, suffix: '');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> savetablePdfWithPicker(
    Uint8List pdfData, {
    String suffix = '',
  }) async {
    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'اختر مكان الحفظ',
      fileName: 'ملخص القروض الحسنة  $suffix.pdf',
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      final file = File(result);
      await file.writeAsBytes(pdfData);
    }
  }

  Future<Uint8List> _generateCompactLoansPdfInBackground({
    required List<DocumentSnapshot> loans,
    required Uint8List fontData,
    required Future<double> Function(String) calculateTotalPayments,
  }) async {
    final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());

    // ترتيب القروض من الأقدم إلى الأحدث حسب timestamp
    loans.sort((a, b) {
      final aTimestamp =
          (a.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
      final bTimestamp =
          (b.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
      return aTimestamp.compareTo(bTimestamp);
    });

    final pdf = pdfLib.Document();
    final rowsPerPage = 14;
    final totalPages = (loans.length / rowsPerPage).ceil();
    int currentRow = 0;

    // حساب المدفوعات لكل قرض مسبقًا
    final paymentsMap = <String, double>{};
    for (var loan in loans) {
      final id = loan.id;
      paymentsMap[id] = await calculateTotalPayments(id);
    }

    // صفحة الملخص الأولى
    pdf.addPage(
      pdfLib.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) {
          return pdfLib.Directionality(
            textDirection: pdfLib.TextDirection.rtl,
            child: pdfLib.Center(
              child: pdfLib.Column(
                mainAxisAlignment: pdfLib.MainAxisAlignment.center,
                crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
                children: [
                  pdfLib.Text(
                    'ملخص القروض الحسنة',
                    style: pdfLib.TextStyle(
                      fontSize: 28,
                      fontWeight: pdfLib.FontWeight.bold,
                      font: arabicFont,
                    ),
                  ),
                  pdfLib.SizedBox(height: 20),
                  pdfLib.Text(
                    'تاريخ الإصدار: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
                    style: pdfLib.TextStyle(fontSize: 18, font: arabicFont),
                  ),
                  pdfLib.SizedBox(height: 30),
                  _buildCompactSummaryContent(loans, paymentsMap, arabicFont),
                ],
              ),
            ),
          );
        },
      ),
    );

    // صفحات الجدول الرئيسي
    while (currentRow < loans.length) {
      final end =
          (currentRow + rowsPerPage < loans.length)
              ? currentRow + rowsPerPage
              : loans.length;
      final group = loans.sublist(currentRow, end);
      final pageNumber = (currentRow ~/ rowsPerPage) + 1;

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          theme: pdfLib.ThemeData.withFont(base: arabicFont),
          build:
              (context) => [
                _buildCompactPdfHeader(pageNumber, totalPages, arabicFont),
                pdfLib.SizedBox(height: 10),
                _buildCompactLoansTable(
                  group,
                  currentRow,
                  paymentsMap,
                  arabicFont,
                ),
              ],
        ),
      );

      currentRow = end;
    }

    return pdf.save();
  }

  pdfLib.Widget _buildCompactSummaryContent(
    List<DocumentSnapshot> loans,
    Map<String, double> paymentsMap,
    pdfLib.Font arabicFont,
  ) {
    double totalLoans = 0;
    double totalPaid = 0;
    double totalRemaining = 0;

    for (final doc in loans) {
      final data = doc.data() as Map<String, dynamic>;
      totalLoans += (data['amount'] as num).toDouble();
      totalPaid += paymentsMap[doc.id] ?? 0;
      totalRemaining +=
          (data['amount'] as num).toDouble() - (paymentsMap[doc.id] ?? 0);
    }

    return pdfLib.Container(
      width: double.infinity,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FlexColumnWidth(1),
          2: pdfLib.FlexColumnWidth(1),
          3: pdfLib.FlexColumnWidth(1),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildtPdfHeaderCell('البند', arabicFont),
              _buildtPdfHeaderCell('عدد القروض', arabicFont),
              _buildtPdfHeaderCell('إجمالي القروض', arabicFont),
              _buildtPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildtPdfHeaderCell('إجمالي المتبقي', arabicFont),
            ],
          ),
          pdfLib.TableRow(
            children: [
              _buildtPdfDataCell('إجمالي القروض', arabicFont),
              _buildtPdfDataCell(loans.length.toString(), arabicFont),
              _buildtPdfDataCell(_formatPdfNumber(totalLoans), arabicFont),
              _buildtPdfDataCell(_formatPdfNumber(totalPaid), arabicFont),
              _buildtPdfDataCell(_formatPdfNumber(totalRemaining), arabicFont),
            ],
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildtPdfDataCell(String text, pdfLib.Font arabicFont) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(4),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          font: arabicFont,
          fontSize: 10, // تم تعيين حجم الخط هنا مباشرة
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildCompactPdfHeader(
    int currentPage,
    int totalPages,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'كشف القروض الحسنة - التفاصيل',
            style: pdfLib.TextStyle(
              fontSize: 16,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.Text(
            'الصفحة $currentPage من $totalPages',
            style: pdfLib.TextStyle(fontSize: 16, font: arabicFont),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildCompactLoansTable(
    List<DocumentSnapshot> loans,
    int startIndex,
    Map<String, double> paymentsMap,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
        columnWidths: {
          0: const pdfLib.FixedColumnWidth(30), // م
          1: const pdfLib.FlexColumnWidth(1.75), // العميل
          2: const pdfLib.FixedColumnWidth(50), // المبلغ
          3: const pdfLib.FixedColumnWidth(65), // تاريخ القرض
          4: const pdfLib.FixedColumnWidth(65), // تاريخ بداية السداد
          5: const pdfLib.FlexColumnWidth(2.50), // الملاحظات
          6: const pdfLib.FixedColumnWidth(60), // إجمالي السداد
          7: const pdfLib.FixedColumnWidth(60), // المتبقي
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildtPdfHeaderCell('م', arabicFont),
              _buildtPdfHeaderCell('العميل', arabicFont),
              _buildtPdfHeaderCell('المبلغ', arabicFont),
              _buildtPdfHeaderCell('تاريخ القرض', arabicFont),
              _buildtPdfHeaderCell('تاريخ بداية السداد', arabicFont),
              _buildtPdfHeaderCell('الملاحظات', arabicFont),
              _buildtPdfHeaderCell('إجمالي السداد', arabicFont),
              _buildtPdfHeaderCell('المتبقي', arabicFont),
            ],
          ),
          ...loans.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final loanAmount = (data['amount'] as num?)?.toDouble() ?? 0;
            final totalPaid = paymentsMap[doc.id] ?? 0;
            final remaining = loanAmount - totalPaid;

            return pdfLib.TableRow(
              decoration: pdfLib.BoxDecoration(
                border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
              ),
              children: [
                _buildtPdfDataCell(
                  (startIndex + loans.indexOf(doc) + 1).toString(),
                  arabicFont,
                ),
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(4),
                  child: pdfLib.Text(
                    data['customer_name'] ?? 'غير معروف',
                    style: pdfLib.TextStyle(
                      font: arabicFont,
                      fontSize: 10,
                      color: PdfColors.blue,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                _buildtPdfDataCell(_formatPdfNumber(loanAmount), arabicFont),
                _buildtPdfDataCell(data['loan_date'] ?? 'غير محدد', arabicFont),
                _buildtPdfDataCell(
                  data['payment_start_date'] ?? 'غير محدد',
                  arabicFont,
                ),
                _buildtPdfDataCell(data['notes'] ?? 'لا يوجد', arabicFont),
                _buildtPdfDataCell(_formatPdfNumber(totalPaid), arabicFont),
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(4),
                  child: pdfLib.Text(
                    _formatPdfNumber(remaining),
                    style: pdfLib.TextStyle(
                      font: arabicFont,
                      fontSize: 10,
                      color: remaining > 0 ? PdfColors.red : PdfColors.green,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildtPdfHeaderCell(
    String text,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(4),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: arabicFont,
          fontSize: 10, // تم تعيين حجم الخط هنا مباشرة
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }
}
