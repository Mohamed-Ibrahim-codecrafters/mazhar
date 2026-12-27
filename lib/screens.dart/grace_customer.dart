import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:su_hesapey25/screens.dart/grace_customers_details.dart';

class GraceCustomer extends StatefulWidget {
  GraceCustomer({super.key});

  @override
  State<GraceCustomer> createState() => _GraceCustomerState();
}

class _GraceCustomerState extends State<GraceCustomer> {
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

  Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }
    setState(() {
      _isGeneratingPdf = true;
    });
    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
      );

      // ترتيب العملاء حسب التاريخ الأحدث أولاً
      customers.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;
        final aTimestamp = aData['timestamp'] ?? Timestamp.now();
        final bTimestamp = bData['timestamp'] ?? Timestamp.now();
        return bTimestamp.compareTo(aTimestamp); // ترتيب تنازلي
      });

      for (var customer in customers) {
        final customerData = customer.data() as Map<String, dynamic>;
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('grace_periods')
                .doc(customer.id)
                .collection('payments')
                .orderBy('month_number')
                .get();

        final payments =
            paymentsSnapshot.docs
                .map((doc) => doc.data() as Map<String, dynamic>)
                .toList();

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => [
                  _buildPdfHeader(customerData),
                  pdfLib.SizedBox(height: 20),
                  _buildCustomerDataTable(customerData),
                  pdfLib.SizedBox(height: 30),
                  _buildPdfPaymentsTable(payments),
                ],
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'كشف_حساب_العملاء_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() {
        _isGeneratingPdf = false;
      });
    }
  }

  pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        mainAxisAlignment: pdfLib.MainAxisAlignment.center,
        children: [
          pdfLib.Text(
            'كشف حساب عميل المهلة الجارية',
            style: pdfLib.TextStyle(
              fontSize: 35,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 22,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildCustomerDataTable(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'جدول البيانات الأساسية',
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
              0: pdfLib.FlexColumnWidth(1.5),
              1: pdfLib.FlexColumnWidth(1.5),
              2: pdfLib.FlexColumnWidth(1.5),
              3: pdfLib.FlexColumnWidth(1.5),
              4: pdfLib.FlexColumnWidth(1.5),
            },
            children: [
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell('نوع السيارة', data['car_type'] ?? '-'),
                  _buildDataTableCell('الموديل', data['model'] ?? '-'),
                  _buildDataTableCell(
                    'المواصفات',
                    data['specifications'] ?? '-',
                  ),
                  _buildDataTableCell(
                    'العدد',
                    data['quantity']?.toString() ?? '0',
                  ),
                  _buildDataTableCell(
                    'سعر السيارة',
                    _formatPdfNumber(data['car_price']),
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'إجمالي المبلغ',
                    _formatPdfNumber(data['total_amount']),
                  ),
                  _buildDataTableCell('المالك', data['owner'] ?? '-'),
                  _buildDataTableCell(
                    'رقم الكمبيالة',
                    data['promissory_note_number'] ?? '-',
                  ),
                  _buildDataTableCell(
                    'تاريخ الكمبيالة',
                    data['promissory_note_date'] ?? '-',
                  ),
                  _buildDataTableCell(
                    'تاريخ الاستحقاق',
                    data['due_date'] ?? '-',
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'مبلغ الكمبيالة',
                    _formatPdfNumber(data['promissory_note_amount']),
                  ),
                  _buildDataTableCell(
                    'المقدم',
                    _formatPdfNumber(data['advance_payment'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'الخصم',
                    _formatPdfNumber(data['discount'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'صافي الكمبيالة',
                    _formatPdfNumber(data['net_promissory_note'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'مبلغ الدفعة',
                    _formatPdfNumber(data['payment_amount'] ?? 0),
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'المدة بالشهر',
                    _formatPdfNumber(data['duration_months'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'المدة بالسنوات',
                    _formatPdfNumber(data['duration_years'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي المدفوع',
                    _formatPdfNumber(data['total_paid'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي المتبقي',
                    _formatPdfNumber(data['total_remaining'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي المستحق',
                    _formatPdfNumber(data['total_due'] ?? 0),
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'الربح الشهري',
                    _formatPdfNumber(data['monthly_profit'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'الربح السنوي',
                    _formatPdfNumber(data['annual_profit'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'النسبة المئوية',
                    _formatPdfNumber(data['percentage'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي الربح',
                    _formatPdfNumber(data['total_profit'] ?? 0),
                  ),
                  _buildDataTableCell('الملاحظات', data['notes'] ?? '-'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildDataTableCell(String label, String value) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      decoration: pdfLib.BoxDecoration(
        border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
      ),
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            label,
            style: pdfLib.TextStyle(
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
              fontSize: 10,
            ),
          ),
          pdfLib.SizedBox(height: 4),
          pdfLib.Text(
            value,
            style: pdfLib.TextStyle(font: _arabicFont, fontSize: 10),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfPaymentsTable(List<Map<String, dynamic>> payments) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(0.8),
          1: pdfLib.FlexColumnWidth(1.2),
          2: pdfLib.FlexColumnWidth(1.2),
          3: pdfLib.FlexColumnWidth(1.2),
          4: pdfLib.FlexColumnWidth(1.5),
          5: pdfLib.FlexColumnWidth(1.2),
          6: pdfLib.FlexColumnWidth(1.2),
          7: pdfLib.FlexColumnWidth(1.2),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('م'),
              _buildPdfHeaderCell('الشهر'),
              _buildPdfHeaderCell('مبلغ الدفعة'),
              _buildPdfHeaderCell('السداد'),
              _buildPdfHeaderCell('تاريخ السداد'),
              _buildPdfHeaderCell('المدفوع'),
              _buildPdfHeaderCell('المتبقي'),
              _buildPdfHeaderCell('المستحق'),
            ],
          ),
          ...payments.map((payment) {
            bool hasPayment = payment['paid_amount'] != null;
            String paymentText =
                hasPayment
                    ? _formatPdfNumber(payment['paid_amount'])
                    : 'غير مسدد';
            String paidText =
                hasPayment
                    ? _formatPdfNumber(payment['amount_paid'] ?? 0)
                    : '-';
            String remainingText =
                hasPayment
                    ? _formatPdfNumber(payment['remaining_amount'] ?? 0)
                    : '-';
            String dueText =
                hasPayment ? _formatPdfNumber(payment['due_amount'] ?? 0) : '-';
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell((payments.indexOf(payment) + 1).toString()),
                _buildPdfDataCell(payment['month_name'] ?? '-'),
                _buildPdfDataCell(_formatPdfNumber(payment['payment_amount'])),
                _buildPdfDataCell(paymentText),
                _buildPdfDataCell(payment['payment_date']?.toString() ?? '-'),
                _buildPdfDataCell(paidText),
                _buildPdfDataCell(remainingText),
                _buildPdfStatusCell(dueText, hasPayment: hasPayment),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfStatusCell(String text, {bool hasPayment = false}) {
    if (!hasPayment) {
      return _buildPdfDataCell('-');
    }
    double value = double.tryParse(text) ?? 0;
    PdfColor color = PdfColors.black;
    if (value > 0) {
      color = PdfColors.red;
    } else if (value < 0) {
      color = PdfColors.green;
    }
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12, color: color),
        textAlign: pdfLib.TextAlign.center,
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
          fontSize: 14,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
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

  String formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    String customerId,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف', textAlign: TextAlign.center),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Text(
                  '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                  style: TextStyle(color: Colors.red, fontSize: 16),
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
                await _deleteCustomer(customerId, context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteCustomer(String customerId, BuildContext context) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final customerRef = firestore.collection('grace_periods').doc(customerId);

      // Firestore does not remove subcollections when their parent is deleted.
      while (true) {
        final payments =
            await customerRef.collection('payments').limit(400).get();
        if (payments.docs.isEmpty) break;

        final batch = firestore.batch();
        for (final payment in payments.docs) {
          batch.delete(payment.reference);
        }
        await batch.commit();
      }

      await customerRef.delete();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف العميل ومدفوعاته بنجاح')),
      );
    } catch (e, stackTrace) {
      debugPrint('Failed to delete grace customer $customerId: $e');
      debugPrintStack(stackTrace: stackTrace);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر حذف العميل ومدفوعاته')),
      );
    }
  }

  Future<String> _getLastPaymentDate(String customerId) async {
    try {
      QuerySnapshot payments =
          await FirebaseFirestore.instance
              .collection('grace_periods')
              .doc(customerId)
              .collection('payments')
              .orderBy('payment_date', descending: true)
              .limit(1)
              .get();
      if (payments.docs.isNotEmpty) {
        return payments.docs.first['payment_date'] ?? "لا يوجد";
      }
      return "لا يوجد";
    } catch (e) {
      return "خطأ في التحميل";
    }
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '---';
    final date = timestamp.toDate();
    return '${date.day}-${date.month}-${date.year}';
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

  // -------- UI --------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'عملاء المهلة الجارية',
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
          'عملاء المهلة الجارية',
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
                              .collection('grace_periods')
                              .get();
                      await generateCustomersPDF(query.docs);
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
                              .collection('grace_periods')
                              .get();
                      await generateTablePDF(query.docs);
                    },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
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
                      .collection("grace_periods")
                      .orderBy("timestamp", descending: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("لا توجد بيانات متاحة"));
                }

                List<DocumentSnapshot> documents = snapshot.data!.docs;

                // فلترة من بداية الاسم فقط + تطبيع عربي
                final q = _normalizeArabic(_searchQuery);
                // final filteredDocs =
                //     q.isEmpty
                //         ? documents
                //         : documents.where((doc) {
                //           final data = doc.data() as Map<String, dynamic>;
                //           final name = (data['customer_name'] ?? '').toString();
                //           final normalizedName = _normalizeArabic(name);
                //           return normalizedNamecentersWith(q);
                //           // في حال أردت مطابقة بداية أي كلمة داخل الاسم:
                //           // return normalizedName.split(' ').any((w) => wcentersWith(q));
                //         }).toList();
                final filteredDocs =
                    q.isEmpty
                        ? documents
                        : documents.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final name = (data['customer_name'] ?? '').toString();
                          final normalizedName = _normalizeArabic(name);

                          // تقسيم الاسم لكلمات
                          final nameWords = normalizedName.split(' ');

                          // تقسيم نص البحث لكلمات
                          final queryWords =
                              q.split(' ').where((w) => w.isNotEmpty).toList();

                          // كل كلمة في البحث لازم تبدأ بها إحدى كلمات الاسم
                          return queryWords.every(
                            (queryWord) => nameWords.any(
                              (nameWord) => nameWord.startsWith(queryWord),
                            ),
                          );
                        }).toList();
                return Column(
                  children: [
                    // Header
                    Container(
                      color: Colors.blueGrey[100],
                      child: Table(
                        border: TableBorder.all(color: Colors.black, width: 1),
                        columnWidths: const {
                          0: FixedColumnWidth(50.0),
                          1: FlexColumnWidth(2.0),
                          2: FixedColumnWidth(120.0),
                          3: FixedColumnWidth(120.0),
                          4: FixedColumnWidth(120.0),
                          5: FixedColumnWidth(120.0),
                          6: FixedColumnWidth(120.0),
                          7: FixedColumnWidth(100.0),
                          8: FlexColumnWidth(1),
                          9: FixedColumnWidth(60.0),
                        },
                        children: const [
                          TableRow(
                            children: [
                              _HeaderCell(text: "م"),
                              _HeaderCell(text: "اسم العميل"),
                              _HeaderCell(text: "مبلغ الكمبيالة"),
                              _HeaderCell(text: "إجمالي الربح"),
                              _HeaderCell(text: "إجمالي المدفوع"),
                              _HeaderCell(text: "إجمالي المتبقي"),
                              _HeaderCell(text: "إجمالي المستحق"),
                              _HeaderCell(text: "إجمالي الخصم"),
                              _HeaderCell(text: "تاريخ تعديل"),
                              _HeaderCell(text: "حذف"),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Data
                    Expanded(
                      child:
                          filteredDocs.isEmpty
                              ? const Center(
                                child: Text("لا توجد نتائج مطابقة"),
                              )
                              : SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: Table(
                                  border: TableBorder.all(
                                    color: Colors.black,
                                    width: 1,
                                  ),
                                  columnWidths: const {
                                    0: FixedColumnWidth(50.0),
                                    1: FlexColumnWidth(2.0),
                                    2: FixedColumnWidth(120.0),
                                    3: FixedColumnWidth(120.0),
                                    4: FixedColumnWidth(120.0),
                                    5: FixedColumnWidth(120.0),
                                    6: FixedColumnWidth(120.0),
                                    7: FixedColumnWidth(100.0),
                                    8: FlexColumnWidth(1),
                                    9: FixedColumnWidth(60.0),
                                  },
                                  children:
                                      filteredDocs.map((doc) {
                                        final Map<String, dynamic> data =
                                            doc.data() as Map<String, dynamic>;
                                        return TableRow(
                                          children: [
                                            _buildDataCell(
                                              (filteredDocs.indexOf(doc) + 1)
                                                  .toString(),
                                            ),
                                            _buildClickableNameCell(
                                              data["customer_name"] ??
                                                  "غير متوفر",
                                              isBondExpired:
                                                  _isBondExpired(data),
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder:
                                                        (context) =>
                                                            GraceCustomersDetails(
                                                              customerId:
                                                                  doc.id,
                                                              serialNumber:
                                                                  filteredDocs.indexOf(doc) + 1,
                                                            ),
                                                  ),
                                                );
                                              },
                                            ),
                                            _buildDataCell(
                                              formatNumber(
                                                data["net_promissory_note"],
                                              ),
                                            ),
                                            _buildDataCell(
                                              formatNumber(
                                                data["total_profit"],
                                              ),
                                            ),
                                            _buildDataCell(
                                              formatNumber(data["total_paid"]),
                                            ),
                                            _buildDataCell(
                                              formatNumber(
                                                data["total_remaining"],
                                              ),
                                            ),
                                            _buildDueCell(
                                              formatNumber(data["total_due"]),
                                            ),
                                            _buildDataCell(
                                              formatNumber(data["discount"]),
                                            ),
                                            _buildDataCell(data["last_update"]),
                                            _buildDeleteCell(doc.id, context),
                                          ],
                                        );
                                      }).toList(),
                                ),
                              ),
                    ),
                  ],
                );
              },
            ),
          ),

          if (_isGeneratingPdf)
            Container(
              height:
                  0, // placeholder if needed; مؤشر التحميل يستخدم FAB بالأصل
            ),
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
      //                           .collection('grace_periods')
      //                           .get();
      //                   await generateCustomersPDF(query.docs);
      //                 },
      //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
      //         tooltip: 'إنشاء PDF تفصيلي للعملاء',
      //         child: const Icon(Icons.picture_as_pdf),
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
      //                           .collection('grace_periods')
      //                           .get();
      //                   await generateTablePDF(query.docs);
      //                 },
      //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
      //         tooltip: 'إنشاء PDF للجدول الحالي',
      //         child: const Icon(Icons.table_chart),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }

  // خلايا الجدول في الواجهة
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
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(dynamic value) {
    String text;
    if (value == null) {
      text = "---";
    } else if (value is Timestamp) {
      text = _formatTimestamp(value);
    } else if (value is String) {
      text = value;
    } else {
      text = value.toString();
    }
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(color: Colors.black, fontSize: 14),
          ),
        ),
      ),
    );
  }

  TableCell _buildClickableNameCell(
    String text, {
    bool isBondExpired = false,
    required VoidCallback onTap,
  }) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.fill,
      child: Container(
        color: isBondExpired ? Colors.red.shade100 : null,
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: GestureDetector(
            onTap: onTap,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                  fontFamily: 'Amiri',
                ),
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

  TableCell _buildDueCell(String text) {
    String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
    double value = double.tryParse(cleanedText) ?? 0;

    Color textColor;
    if (value > 0) {
      textColor = Colors.red;
    } else if (value < 0) {
      textColor = Colors.green;
    } else {
      textColor = Colors.black;
    }

    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(text, style: TextStyle(fontSize: 14, color: textColor)),
        ),
      ),
    );
  }

  TableCell _buildDeleteCell(String customerId, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 14),
            onPressed: () => _showDeleteConfirmationDialog(context, customerId),
          ),
        ),
      ),
    );
  }

  Future<void> generateTablePDF(List<DocumentSnapshot> customers) async {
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
      final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());

      // Sort customers by timestamp from oldest to newest
      customers.sort((a, b) {
        final aTimestamp =
            (a.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
        final bTimestamp =
            (b.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
        return aTimestamp.compareTo(bTimestamp);
      });

      final pdf = pdfLib.Document();
      final rowsPerPage = 10;
      final totalPages = (customers.length / rowsPerPage).ceil();
      int currentRow = 0;

      // First page - Summary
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
                      'ملخص عملاء المهلة الجارية',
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
                    _buildSummaryContent(customers, arabicFont),
                  ],
                ),
              ),
            );
          },
        ),
      );

      // Table pages
      while (currentRow < customers.length) {
        final end =
            (currentRow + rowsPerPage < customers.length)
                ? currentRow + rowsPerPage
                : customers.length;
        final group = customers.sublist(currentRow, end);
        final pageNumber = (currentRow ~/ rowsPerPage) + 1;

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4.landscape,
            theme: pdfLib.ThemeData.withFont(base: arabicFont),
            build:
                (context) => [
                  _buildTablePdfHeader(
                    arabicFont,
                    currentPage: pageNumber,
                    totalPages: totalPages,
                  ),
                  pdfLib.SizedBox(height: 10),
                  _buildTablePdfContent(group, currentRow, arabicFont),
                ],
          ),
        );
        currentRow = end;
      }

      final pdfData = await pdf.save();
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'اختر مكان الحفظ',
        fileName: ' ملخص عملاء المهلة الجارية.pdf',
        type: FileType.any,
        allowedExtensions: ['pdf'],
      );
      if (result != null) {
        final file = File(result);
        await file.writeAsBytes(pdfData);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  // Summary content
  pdfLib.Widget _buildSummaryContent(
    List<DocumentSnapshot> customers,
    pdfLib.Font arabicFont,
  ) {
    double totalPromissory = 0;
    double totalPaid = 0;
    double totalRemaining = 0;
    double totalDue = 0;

    for (final doc in customers) {
      final data = doc.data() as Map<String, dynamic>;
      totalPromissory += (data['net_promissory_note'] as num).toDouble();
      totalPaid += (data['total_paid'] as num).toDouble();
      totalRemaining += (data['total_remaining'] as num).toDouble();
      totalDue += (data['total_due'] as num).toDouble();
    }

    return pdfLib.Container(
      width: double.infinity,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FixedColumnWidth(100),
          2: pdfLib.FixedColumnWidth(120),
          3: pdfLib.FixedColumnWidth(120),
          4: pdfLib.FixedColumnWidth(120),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildtPdfHeaderCell('البند', arabicFont),
              _buildtPdfHeaderCell('عدد العملاء', arabicFont),
              _buildtPdfHeaderCell('إجمالي الكمبيالات', arabicFont),
              _buildtPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildtPdfHeaderCell('إجمالي المتبقي', arabicFont),
            ],
          ),
          pdfLib.TableRow(
            children: [
              _buildtPdfDataCell('إجمالي العملاء', arabicFont),
              _buildtPdfDataCell(customers.length.toString(), arabicFont),
              _buildtPdfDataCell(_formatPdfNumber(totalPromissory), arabicFont),
              _buildtPdfDataCell(_formatPdfNumber(totalPaid), arabicFont),
              _buildtPdfDataCell(_formatPdfNumber(totalRemaining), arabicFont),
            ],
          ),
        ],
      ),
    );
  }

  // PDF header
  pdfLib.Widget _buildTablePdfHeader(
    pdfLib.Font arabicFont, {
    required int currentPage,
    required int totalPages,
  }) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'كشف عملاء المهلة الجارية - التفاصيل',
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

  // PDF table content
  pdfLib.Widget _buildTablePdfContent(
    List<DocumentSnapshot> customers,
    int startIndex,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
        columnWidths: {
          0: pdfLib.FixedColumnWidth(30),
          1: pdfLib.FlexColumnWidth(2),
          2: pdfLib.FixedColumnWidth(70),
          3: pdfLib.FixedColumnWidth(70),
          4: pdfLib.FixedColumnWidth(70),
          5: pdfLib.FixedColumnWidth(70),
          6: pdfLib.FixedColumnWidth(70),
          7: pdfLib.FixedColumnWidth(70),
          8: pdfLib.FixedColumnWidth(70),
        },
        children: [
          // Header Row
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildtPdfHeaderCell('م', arabicFont),
              _buildtPdfHeaderCell('اسم العميل', arabicFont),
              _buildtPdfHeaderCell('مبلغ الكمبيالة', arabicFont),
              _buildtPdfHeaderCell(' اجمالى الربح', arabicFont),
              _buildtPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildtPdfHeaderCell('إجمالي المتبقي', arabicFont),
              _buildtPdfHeaderCell('إجمالي المستحق', arabicFont),
              _buildtPdfHeaderCell('الخصم', arabicFont),
              _buildtPdfHeaderCell('اخر تعديل', arabicFont),
            ],
          ),
          // Data Rows
          ...customers.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final dueAmount =
                double.tryParse(data['total_due']?.toString() ?? '0') ?? 0;
            final dueColor =
                dueAmount > 0
                    ? PdfColors.red
                    : dueAmount < 0
                    ? PdfColors.green
                    : PdfColors.black;

            String lastUpdate = '---';
            if (data['last_update'] != null) {
              if (data['last_update'] is Timestamp) {
                final date = (data['last_update'] as Timestamp).toDate();
                lastUpdate = '${date.day}/${date.month}/${date.year}';
              } else if (data['last_update'] is String) {
                lastUpdate = data['last_update'];
              }
            }

            return pdfLib.TableRow(
              decoration: pdfLib.BoxDecoration(
                border: pdfLib.Border.all(color: PdfColors.black, width: 0.5),
              ),
              children: [
                _buildtPdfDataCell(
                  (startIndex + customers.indexOf(doc) + 1).toString(),
                  arabicFont,
                ),
                // Customer name cell with blue color
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(5),
                  child: pdfLib.Text(
                    data['customer_name'] ?? 'غير متوفر',
                    style: pdfLib.TextStyle(
                      font: arabicFont,
                      fontSize: 10,
                      color: PdfColors.blue,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['promissory_note_amount']),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['total_profit'] ?? 0),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['total_paid'] ?? 0),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['total_remaining'] ?? 0),
                  arabicFont,
                ),
                _buildPdfDueCell(
                  _formatPdfNumber(data['total_due'] ?? 0),
                  arabicFont,
                  dueColor,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['discount'] ?? 0),
                  arabicFont,
                ),
                _buildtPdfDataCell(lastUpdate, arabicFont),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  // دوال مساعدة PDF
  pdfLib.Widget _buildtPdfHeaderCell(String text, pdfLib.Font arabicFont) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(5),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          font: arabicFont,
          fontSize: 12,
          fontWeight: pdfLib.FontWeight.bold,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildtPdfDataCell(String text, pdfLib.Font arabicFont) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(5),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDueCell(
    String text,
    pdfLib.Font arabicFont,
    PdfColor color,
  ) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(5),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: arabicFont, fontSize: 10, color: color),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }
}

// ويدجت بسيطة لخلايا رأس الجدول في الواجهة
class _HeaderCell extends StatelessWidget {
  final String text;
  const _HeaderCell({required this.text});

  @override
  Widget build(BuildContext context) {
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
            ),
          ),
        ),
      ),
    );
  }
}
