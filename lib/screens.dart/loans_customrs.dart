import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:su_hesapey25/screens.dart/bond_status_color.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:su_hesapey25/screens.dart/loans_customer_details.dart';

class LoansListScreen extends StatefulWidget {
  const LoansListScreen({super.key});

  @override
  State<LoansListScreen> createState() => _LoansListScreenState();
}

class _LoansListScreenState extends State<LoansListScreen> {
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  // البحث
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadArabicFont();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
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
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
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
    // أولاً احذف المدفوعات المرتبطة
    final paymentsSnapshot =
        await FirebaseFirestore.instance
            .collection('loans')
            .doc(loanId)
            .collection('payments')
            .get();
    for (var doc in paymentsSnapshot.docs) {
      await doc.reference.delete();
    }
    // ثم احذف القرض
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
        return aTimestamp.compareTo(bTimestamp); // الأقدم أولاً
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

  // تطبيع النص العربي للبحث: إزالة التشكيل + توحيد الألف/الياء/التاء المربوطة
  String _normalizeArabic(String input) {
    var s = input.trim();
    s = s.replaceAll(RegExp('[\u064B-\u0652\u0640]'), ''); // تشكيل + تطويل
    s = s.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا'); // ألف
    s = s.replaceAll('ى', 'ي'); // ياء/ألف مقصورة
    s = s.replaceAll('ة', 'ه'); // تاء مربوطة
    s = s.replaceAll(RegExp(r'\s+'), ' '); // مسافات زائدة
    return s.toLowerCase();
  }

  // ✅ خلية تاريخ آخر سداد
  TableCell _buildLastPaymentDateCell(String loanId) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder<String>(
          future: _getLastPaymentDate(loanId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Text('...', style: TextStyle(fontSize: 14)),
              );
            }
            String lastDate = snapshot.data ?? 'لا يوجد';

            // ✅ تلوين حسب الحالة
            Color textColor = Colors.black;
            if (lastDate == 'لا يوجد') {
              textColor = Colors.red;
            } else if (lastDate == 'خطأ في التحميل') {
              textColor = Colors.orange;
            } else {
              textColor = Colors.green.shade800;
            }

            return Center(
              child: Text(
                lastDate,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          },
        ),
      ),
    );
  }

  // ✅ دالة جلب تاريخ آخر سداد
  Future<String> _getLastPaymentDate(String loanId) async {
    try {
      QuerySnapshot paymentsSnapshot =
          await FirebaseFirestore.instance
              .collection('loans')
              .doc(loanId)
              .collection('payments')
              .orderBy('payment_date', descending: true)
              .limit(1)
              .get();

      if (paymentsSnapshot.docs.isNotEmpty) {
        final lastPayment =
            paymentsSnapshot.docs.first.data() as Map<String, dynamic>;
        return lastPayment['payment_date']?.toString() ?? 'لا يوجد';
      }
      return 'لا يوجد';
    } catch (e) {
      debugPrint('Error getting last payment date: $e');
      return 'خطأ في التحميل';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'القروض الحسنة الجارية',
      //     style: TextStyle(
      //       color: Colors.yellow,
      //       fontSize: 30,
      //       fontFamily: 'Amiri',
      //     ),
      //   ),
      //   backgroundColor: Colors.blue.shade800,
      //   iconTheme: const IconThemeData(color: Colors.white),
      //   leading: const BackButton(color: Colors.white),
      // ),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'القروض الحسنة الجارية',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: const BackButton(color: Colors.white),
        actions: [
          // ✅ زر PDF تفصيلي للعملاء
          IconButton(
            icon:
                _isGeneratingPdf
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Icon(Icons.picture_as_pdf, size: 28),
            color: Colors.white,
            tooltip: 'إنشاء PDF تفصيلي للعملاء',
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
          ),
          // ✅ زر PDF للجدول الحالي
          IconButton(
            icon: const Icon(Icons.table_chart, size: 28),
            color: Colors.white,
            tooltip: 'إنشاء PDF للجدول الحالي',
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
          ),
          const SizedBox(width: 8),
        ],
      ),
      // floatingActionButton: Column(
      //   mainAxisAlignment: MainAxisAlignment.end,
      //   children: [
      //     Padding(
      //       padding: const EdgeInsets.only(top: 6.0, bottom: 6),
      //       child: FloatingActionButton(
      //         heroTag: 'pdf1',
      //         mini: true,
      //         onPressed:
      //             _isGeneratingPdf
      //                 ? null
      //                 : () async {
      //                   final query =
      //                       await FirebaseFirestore.instance
      //                           .collection('loans')
      //                           .get();
      //                   await generateLoansPDF(query.docs);
      //                 },
      //         child: const Icon(Icons.picture_as_pdf),
      //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
      //         tooltip: 'إنشاء PDF تفصيلي للعملاء',
      //       ),
      //     ),
      //     Padding(
      //       padding: const EdgeInsets.only(top: 6.0, bottom: 6),
      //       child: FloatingActionButton(
      //         heroTag: 'pdf2',
      //         mini: true,
      //         onPressed:
      //             _isGeneratingPdf
      //                 ? null
      //                 : () async {
      //                   final query =
      //                       await FirebaseFirestore.instance
      //                           .collection('loans')
      //                           .get();
      //                   await generateCompactLoansPDF(query.docs);
      //                 },
      //         child: const Icon(Icons.table_chart),
      //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
      //         tooltip: 'إنشاء PDF للجدول الحالي',
      //       ),
      //     ),
      //   ],
      // ),
      body: Stack(
        children: [
          Column(
            children: [
              // خانة البحث خارج StreamBuilder للحفاظ على الـ focus
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: TextField(
                  focusNode: _searchFocusNode,
                  controller: _searchController,
                  // textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم العميل',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon:
                        _searchQuery.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                                _searchFocusNode.requestFocus();
                              },
                            )
                            : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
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

                    // فلترة من بداية الاسم فقط + تطبيع عربي
                    // final q = _normalizeArabic(_searchQuery);
                    // final filteredDocs =
                    //     q.isEmpty
                    //         ? documents
                    //         : documents.where((doc) {
                    //           final data = doc.data() as Map<String, dynamic>;
                    //           final name =
                    //               (data['customer_name'] ?? '').toString();
                    //           final normalizedName = _normalizeArabic(name);
                    //           return normalizedName.startsWith(q);
                    //           // للبحث داخل كل كلمة:
                    //           // return normalizedName.split(' ').any((w) => wcentersWith(q));
                    //         }).toList();
                    // فلترة - البحث بأي جزء من الاسم
                    final q = _normalizeArabic(_searchQuery);
                    final filteredDocs =
                        q.isEmpty
                            ? documents
                            : documents.where((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final name =
                                  (data['customer_name'] ?? '').toString();
                              final normalizedName = _normalizeArabic(name);
                              // ✅ البحث بأي جزء من الاسم (contains بدل startsWith)
                              return normalizedName.contains(q);
                            }).toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              // // Header
                              // Table(
                              //   border: TableBorder.all(
                              //     color: Colors.black,
                              //     width: 1,
                              //   ),
                              //   columnWidths: {
                              //     0: const FixedColumnWidth(40),
                              //     1: const FlexColumnWidth(2),
                              //     2: const FixedColumnWidth(100),
                              //     3: const FixedColumnWidth(100),
                              //     4: const FixedColumnWidth(100),
                              //     5: const FlexColumnWidth(1.5),
                              //     6: const FixedColumnWidth(100),
                              //     7: const FixedColumnWidth(100),
                              //     8: const FixedColumnWidth(60),
                              //   },
                              //   children: [
                              //     TableRow(
                              //       decoration: BoxDecoration(
                              //         color: Colors.blueGrey[100],
                              //       ),
                              //       children: [
                              //         _buildHeaderCell("م"),
                              //         _buildHeaderCell("العميل"),
                              //         _buildHeaderCell("المبلغ"),
                              //         _buildHeaderCell("تاريخ القرض"),
                              //         _buildHeaderCell("تاريخ بداية السداد"),
                              //         _buildHeaderCell("الملاحظات"),
                              //         _buildHeaderCell("اجمالى السداد"),
                              //         _buildHeaderCell("المتبقى"),
                              //         _buildHeaderCell("حذف"),
                              //       ],
                              //     ),
                              //   ],
                              // ),
                              Table(
                                border: TableBorder.all(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                columnWidths: {
                                  0: const FixedColumnWidth(40), // م
                                  1: const FlexColumnWidth(2), // العميل
                                  2: const FixedColumnWidth(100), // المبلغ
                                  3: const FixedColumnWidth(100), // تاريخ القرض
                                  4: const FixedColumnWidth(
                                    100,
                                  ), // تاريخ بداية السداد
                                  5: const FlexColumnWidth(1.5), // الملاحظات
                                  6: const FixedColumnWidth(
                                    100,
                                  ), // ✅ جديد: تاريخ آخر سداد
                                  7: const FixedColumnWidth(
                                    100,
                                  ), // اجمالى السداد
                                  8: const FixedColumnWidth(100), // المتبقى
                                  9: const FixedColumnWidth(60), // حذف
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
                                      _buildHeaderCell("الملاحظات"),
                                      _buildHeaderCell(
                                        "تاريخ آخر سداد",
                                      ), // ✅ عمود جديد
                                      _buildHeaderCell("اجمالى السداد"),
                                      _buildHeaderCell("المتبقى"),
                                      _buildHeaderCell("حذف"),
                                    ],
                                  ),
                                ],
                              ),
                              // // Data
                              // Expanded(
                              //   child: SingleChildScrollView(
                              //     child: Table(
                              //       border: TableBorder.all(
                              //         color: Colors.black,
                              //         width: 1,
                              //       ),
                              //       columnWidths: {
                              //         0: const FixedColumnWidth(40),
                              //         1: const FlexColumnWidth(2),
                              //         2: const FixedColumnWidth(100),
                              //         3: const FixedColumnWidth(100),
                              //         4: const FixedColumnWidth(100),
                              //         5: const FlexColumnWidth(1.5),
                              //         6: const FixedColumnWidth(100),
                              //         7: const FixedColumnWidth(100),
                              //         8: const FixedColumnWidth(60),
                              //       },
                              //       children:
                              //           filteredDocs.isEmpty
                              //               ? [
                              //                 const TableRow(
                              //                   children: [
                              //                     TableCell(
                              //                       child: Padding(
                              //                         padding: EdgeInsets.all(
                              //                           16,
                              //                         ),
                              //                         child: Center(
                              //                           child: Text(
                              //                             'لا توجد نتائج مطابقة',
                              //                             style: TextStyle(
                              //                               fontFamily: 'Amiri',
                              //                               fontSize: 14,
                              //                             ),
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                     TableCell(child: SizedBox()),
                              //                   ],
                              //                 ),
                              //               ]
                              //               : filteredDocs.map((doc) {
                              //                 final data =
                              //                     doc.data()
                              //                         as Map<String, dynamic>;
                              //                 final double loanAmount =
                              //                     (data['amount'] as num?)
                              //                         ?.toDouble() ??
                              //                     0;
                              //                 return TableRow(
                              //                   children: [
                              //                     _buildDataCell(
                              //                       (filteredDocs.indexOf(doc) +
                              //                               1)
                              //                           .toString(),
                              //                     ),
                              //                     _buildClickableNameCell(
                              //                       data['customer_name'] ??
                              //                           "غير معروف",
                              //                       onTap: () {
                              //                         Navigator.push(
                              //                           context,
                              //                           MaterialPageRoute(
                              //                             builder:
                              //                                 (
                              //                                   context,
                              //                                 ) => LoanDetailsScreen(
                              //                                   loanId: doc.id,
                              //                                   customerName:
                              //                                       data['customer_name'] ??
                              //                                       "غير معروف",
                              //                                 ),
                              //                           ),
                              //                         );
                              //                       },
                              //                     ),
                              //                     _buildDataCell(
                              //                       formatNumber(loanAmount),
                              //                     ),
                              //                     _buildDataCell(
                              //                       data['loan_date'] ??
                              //                           "غير محدد",
                              //                     ),
                              //                     _buildDataCell(
                              //                       data['payment_start_date'] ??
                              //                           "غير محدد",
                              //                     ),
                              //                     _buildNotesCell(
                              //                       data['notes'] ?? "لا يوجد",
                              //                     ),
                              //                     _buildPaymentCell(
                              //                       doc.id,
                              //                       isPaid: true,
                              //                       loanAmount: loanAmount,
                              //                     ),
                              //                     _buildPaymentCell(
                              //                       doc.id,
                              //                       isPaid: false,
                              //                       loanAmount: loanAmount,
                              //                     ),
                              //                     _buildDeleteCell(
                              //                       doc.id,
                              //                       context,
                              //                     ),
                              //                   ],
                              //                 );
                              //               }).toList(),
                              //     ),
                              //   ),
                              // ),
                              // Data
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
                                      5: const FlexColumnWidth(1.5),
                                      6: const FixedColumnWidth(
                                        100,
                                      ), // ✅ جديد: تاريخ آخر سداد
                                      7: const FixedColumnWidth(100),
                                      8: const FixedColumnWidth(100),
                                      9: const FixedColumnWidth(60),
                                    },
                                    children:
                                        filteredDocs.isEmpty
                                            ? [
                                              const TableRow(
                                                children: [
                                                  TableCell(
                                                    child: Padding(
                                                      padding: EdgeInsets.all(
                                                        16,
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          'لا توجد نتائج مطابقة',
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(
                                                    child: SizedBox(),
                                                  ), // ✅ عمود إضافي
                                                ],
                                              ),
                                            ]
                                            : filteredDocs.map((doc) {
                                              final data =
                                                  doc.data()
                                                      as Map<String, dynamic>;
                                              final double loanAmount =
                                                  (data['amount'] as num?)
                                                      ?.toDouble() ??
                                                  0;
                                              return TableRow(
                                                children: [
                                                  _buildDataCell(
                                                    (filteredDocs.indexOf(doc) +
                                                            1)
                                                        .toString(),
                                                  ),
                                                  _buildClickableNameCell(
                                                    data['customer_name'] ??
                                                        "غير معروف",
                                                    isBondExpired:
                                                        _isBondExpired(data),
                                                    nameCellColor:
                                                        bondNameCellColor(
                                                          bondDate:
                                                              data['bond_date'],
                                                          expiryDate:
                                                              data['bond_expiry_date'],
                                                        ),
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
                                                                    data['customer_name'] ??
                                                                    "غير معروف",
                                                                serialNumber:
                                                                    filteredDocs.indexOf(doc) + 1,
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  _buildDataCell(
                                                    formatNumber(loanAmount),
                                                  ),
                                                  _buildDataCell(
                                                    data['loan_date'] ??
                                                        "غير محدد",
                                                  ),
                                                  _buildDataCell(
                                                    data['payment_start_date'] ??
                                                        "غير محدد",
                                                  ),
                                                  _buildNotesCell(
                                                    data['notes'] ?? "لا يوجد",
                                                  ),
                                                  // ✅ خلية جديدة: تاريخ آخر سداد
                                                  _buildLastPaymentDateCell(
                                                    doc.id,
                                                  ),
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
                                                  _buildDeleteCell(
                                                    doc.id,
                                                    context,
                                                  ),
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
              ),
            ],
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

  // خلايا الجدول UI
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
    bool isBondExpired = false,
    Color? nameCellColor,
    required VoidCallback onTap,
  }) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.fill,
      child: Container(
        color: nameCellColor ?? (isBondExpired ? Colors.red.shade100 : null),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: onTap,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isBondExpired(Map<String, dynamic> data) {
    final expiry = _parseBondExpiry(data['bond_expiry_date']);
    if (expiry == null) return false;
    final today = DateTime.now();
    return !DateTime(expiry.year, expiry.month, expiry.day)
        .isAfter(DateTime(today.year, today.month, today.day));
  }

  DateTime? _parseBondExpiry(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    if (value is Timestamp) return value.toDate();
    final text = value.toString().trim();
    final parsed = DateTime.tryParse(text);
    if (parsed != null) return parsed;
    final parts = text.split(RegExp(r'[/.-]'));
    if (parts.length != 3) return null;
    final first = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final third = int.tryParse(parts[2]);
    if (first == null || month == null || third == null) return null;
    final yearFirst = first > 31;
    final year = yearFirst ? first : third;
    final day = yearFirst ? third : first;
    if (year < 100 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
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
      debugPrint('Error calculating payments total: $e');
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
        style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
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
          fontSize: 10,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }
}
