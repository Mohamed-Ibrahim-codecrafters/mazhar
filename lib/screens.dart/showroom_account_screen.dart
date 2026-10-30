import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/dashboard_screen.dart';
import 'package:su_hesapey25/drawer_menu.dart';

class ShowroomAccountScreen extends StatefulWidget {
  const ShowroomAccountScreen({super.key});

  @override
  _ShowroomAccountScreenState createState() => _ShowroomAccountScreenState();
}

class _ShowroomAccountScreenState extends State<ShowroomAccountScreen> {
  final List<Map<String, dynamic>> incomeTransactions = [];
  final List<Map<String, dynamic>> expenseTransactions = [];
  final Map<String, String> docIds = {};
  String searchQuery = '';
  int serialNumber = 1;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isSaving = false;
  bool showSuccessDialog = false;
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _loadArabicFont();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
    } catch (e) {
      debugPrint('Failed to load font: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
    }
  }

  Future<void> _loadTransactions() async {
    try {
      final querySnapshot =
          await _firestore
              .collection('showroom_transactions')
              .orderBy('المسلسل', descending: false)
              .get();

      setState(() {
        incomeTransactions.clear();
        expenseTransactions.clear();
        docIds.clear();

        for (var doc in querySnapshot.docs) {
          final transaction = doc.data();
          transaction['id'] = doc.id; // إضافة حقل الـ ID للتعامل معه لاحقًا
          docIds[doc.id] = doc.id; // تخزين الـ ID في الماب

          if ((transaction['له'] ?? 0) > 0) {
            incomeTransactions.add(transaction);
          } else if ((transaction['عليه'] ?? 0) > 0) {
            expenseTransactions.add(transaction);
          }
        }

        // تحديث رقم المسلسل
        final lastIncome =
            incomeTransactions.isNotEmpty
                ? incomeTransactions.last['المسلسل']
                : 0;
        final lastExpense =
            expenseTransactions.isNotEmpty
                ? expenseTransactions.last['المسلسل']
                : 0;
        serialNumber =
            (lastIncome > lastExpense ? lastIncome : lastExpense) + 1;
      });
    } catch (e) {
      debugPrint('Error loading transactions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ في جلب البيانات: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> generateShowroomPDF() async {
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

      double totalIncome = incomeTransactions.fold<double>(
        0,
        (sum, item) => sum + (item['له'] ?? 0),
      );
      double totalExpense = expenseTransactions.fold<double>(
        0,
        (sum, item) => sum + (item['عليه'] ?? 0),
      );
      double balance = totalIncome - totalExpense;

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection:
                      pdfLib.TextDirection.rtl, // تحديد الاتجاه للنصوص العربية
                  child: pdfLib.Column(
                    children: [
                      pdfLib.Center(
                        child: pdfLib.Text(
                          'كشف حساب المعرض',
                          style: pdfLib.TextStyle(
                            fontSize: 24,
                            fontWeight: pdfLib.FontWeight.bold,
                            font: _arabicFont,
                          ),
                        ),
                      ),
                      pdfLib.SizedBox(height: 10),
                      _buildPdfSummaryRow(
                        'إجمالي المستحق له',
                        totalIncome,
                        PdfColors.green,
                      ),
                      _buildPdfSummaryRow(
                        'اجمالى المستحق عليه',
                        totalExpense,
                        PdfColors.red,
                      ),
                      _buildPdfSummaryRow(
                        'صافي الحساب',
                        balance,
                        balance >= 0 ? PdfColors.green : PdfColors.red,
                      ),
                      pdfLib.SizedBox(height: 20),
                    ],
                  ),
                ),
                ..._buildIncomeTablePdfPages(),
                pdfLib.SizedBox(height: 20),
                ..._buildExpenseTablePdfPages(),
              ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'حساب_المعرض_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  pdfLib.Widget _buildPdfSummaryRow(
    String title,
    double amount,
    PdfColor color,
  ) {
    return pdfLib.Container(
      width: 300,
      margin: pdfLib.EdgeInsets.symmetric(vertical: 4),
      child: pdfLib.Row(
        mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
        children: [
          pdfLib.Text(
            title,
            style: pdfLib.TextStyle(
              fontSize: 16,
              font: _arabicFont,
              color: color,
            ),
          ),
          pdfLib.Text(
            amount.toStringAsFixed(2),
            style: pdfLib.TextStyle(
              fontSize: 16,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  List<pdfLib.Widget> _buildIncomeTablePdfPages() {
    return [
      pdfLib.Directionality(
        textDirection: pdfLib.TextDirection.rtl, // تحديد الاتجاه للنصوص العربية
        child: pdfLib.Text(
          'جدول الإيرادات (له)',
          style: pdfLib.TextStyle(fontSize: 18, font: _arabicFont),
        ),
      ),
      pdfLib.SizedBox(height: 10),
      pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.green),
        children: [
          pdfLib.TableRow(
            decoration: const pdfLib.BoxDecoration(color: PdfColors.green100),
            children: [
              _buildPdfHeaderCell('المبلغ', PdfColors.green),
              _buildPdfHeaderCell('البيان', PdfColors.green),
              _buildPdfHeaderCell(
                'التاريخ',
                PdfColors.green,
              ), // إضافة العمود الجديد
            ],
          ),
          ...incomeTransactions.map((transaction) {
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  (transaction['له'] ?? 0).toStringAsFixed(2),
                  PdfColors.black,
                ),
                _buildPdfDataCell(transaction['البيان'] ?? '', PdfColors.black),
                _buildPdfDataCell(
                  transaction['التاريخ'] ?? '', // إضافة التاريخ من البيانات
                  PdfColors.black,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    ];
  }

  List<pdfLib.Widget> _buildExpenseTablePdfPages() {
    return [
      pdfLib.Directionality(
        textDirection: pdfLib.TextDirection.rtl, // تحديد الاتجاه للنصوص العربية
        child: pdfLib.Text(
          'جدول المصروفات (عليه)',
          style: pdfLib.TextStyle(fontSize: 18, font: _arabicFont),
        ),
      ),
      pdfLib.SizedBox(height: 10),
      pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.red),
        children: [
          pdfLib.TableRow(
            decoration: const pdfLib.BoxDecoration(color: PdfColors.red100),
            children: [
              _buildPdfHeaderCell('المبلغ', PdfColors.red),
              _buildPdfHeaderCell('البيان', PdfColors.red),
              _buildPdfHeaderCell(
                'التاريخ',
                PdfColors.red,
              ), // إضافة العمود الجديد
            ],
          ),
          ...expenseTransactions.map((transaction) {
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  (transaction['عليه'] ?? 0).toStringAsFixed(2),
                  PdfColors.black,
                ),
                _buildPdfDataCell(transaction['البيان'] ?? '', PdfColors.black),
                _buildPdfDataCell(
                  transaction['التاريخ'] ?? '', // إضافة التاريخ من البيانات
                  PdfColors.black,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    ];
  }

  // دالة بناء خلية البيانات مع تحديد الاتجاه
  pdfLib.Widget _buildPdfDataCell(String text, PdfColor color) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl, // تحديد اتجاه النص داخل الخلية
      child: pdfLib.Container(
        padding: const pdfLib.EdgeInsets.all(6),
        child: pdfLib.Text(
          text,
          style: pdfLib.TextStyle(
            fontSize: 12,
            font: _arabicFont,
            color: color,
          ),
          textAlign: pdfLib.TextAlign.center,
        ),
      ),
    );
  }

  // دالة بناء خلية العنوان مع تحديد الاتجاه
  pdfLib.Widget _buildPdfHeaderCell(String text, PdfColor color) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl, // تحديد اتجاه النص داخل الخلية
      child: pdfLib.Container(
        padding: const pdfLib.EdgeInsets.all(8),
        child: pdfLib.Text(
          text,
          style: pdfLib.TextStyle(
            fontWeight: pdfLib.FontWeight.bold,
            fontSize: 14,
            font: _arabicFont,
            color: color,
          ),
          textAlign: pdfLib.TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _deleteTransaction(int index, bool isIncome) async {
    try {
      final transactions = isIncome ? incomeTransactions : expenseTransactions;
      if (index < 0 || index >= transactions.length) return;

      final transaction = transactions[index];
      final docId = docIds.keys.firstWhere(
        (id) => docIds[id] == transaction['id'],
        orElse: () => '',
      );

      // التحقق من وجود معرف المستند
      if (docId.isEmpty) {
        throw Exception('معرف المستند غير موجود');
      }

      await _firestore.collection('showroom_transactions').doc(docId).delete();

      setState(() {
        if (isIncome) {
          incomeTransactions.removeAt(index);
        } else {
          expenseTransactions.removeAt(index);
        }
        docIds.remove(docId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف العملية بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ فشل في الحذف: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      debugPrint('Error deleting transaction: $e');
    }
  }

  Future<void> _saveAllTransactions() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final batch = _firestore.batch();
      final oldTransactions =
          await _firestore.collection('showroom_transactions').get();

      for (var doc in oldTransactions.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      for (var transaction in [...incomeTransactions, ...expenseTransactions]) {
        await _firestore.collection('showroom_transactions').add(transaction);
      }

      setState(() => showSuccessDialog = true);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
      }
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void _addNewTransaction() {
    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    bool isIncome = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'إضافة عملية جديدة',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: dayController,
                            decoration: InputDecoration(
                              labelText: 'اليوم',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: monthController,
                            decoration: InputDecoration(
                              labelText: 'الشهر',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: yearController,
                            decoration: InputDecoration(
                              labelText: 'السنة',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: 'البيان',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountController,
                            decoration: InputDecoration(
                              labelText: 'المبلغ',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ToggleButtons(
                          isSelected: [isIncome, !isIncome],
                          onPressed: (index) {
                            dialogSetState(() {
                              isIncome = index == 0;
                            });
                          },
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('له', style: TextStyle(fontSize: 16)),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'عليه',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                          borderRadius: BorderRadius.circular(10),
                          selectedColor: Colors.white,
                          fillColor: Colors.blue.shade800,
                          color: Colors.blue.shade800,
                          constraints: const BoxConstraints(
                            minHeight: 50,
                            minWidth: 100,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text(
                            'إلغاء',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (descriptionController.text.isNotEmpty &&
                                amountController.text.isNotEmpty) {
                              final newTransaction = {
                                'المسلسل': serialNumber++,
                                'التاريخ':
                                    '${dayController.text}/${monthController.text}/${yearController.text}',
                                'البيان': descriptionController.text,
                                'له':
                                    isIncome
                                        ? double.parse(amountController.text)
                                        : 0,
                                'عليه':
                                    !isIncome
                                        ? double.parse(amountController.text)
                                        : 0,
                                'timestamp': FieldValue.serverTimestamp(),
                              };

                              Navigator.pop(dialogContext);
                              if (mounted) {
                                setState(() {
                                  if (isIncome) {
                                    incomeTransactions.add(newTransaction);
                                  } else {
                                    expenseTransactions.add(newTransaction);
                                  }
                                });
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'تمت إضافة العملية بنجاح',
                                  ),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.fixed,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text(
                            'إضافة',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade800,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionsTable(
    List<Map<String, dynamic>> transactions,
    bool isIncome,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: Column(
          children: [
            // Header بدون حدود داخلية
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isIncome ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(80), // له/عليه
                  1: FlexColumnWidth(), // البيان
                  2: FixedColumnWidth(100), // التاريخ
                  3: FixedColumnWidth(80), // إجراءات
                },
                border: TableBorder(), // لا حدود داخلية للهيدر
                children: [
                  TableRow(
                    children: [
                      _buildTableHeaderCell(isIncome ? 'له' : 'عليه', isIncome),
                      _buildTableHeaderCell('البيان', isIncome),
                      _buildTableHeaderCell('التاريخ', isIncome),
                      _buildTableHeaderCell('إجراءات', isIncome),
                    ],
                  ),
                ],
              ),
            ),
            // Data Rows مع إصلاح مشكلة التمرير
            Expanded(
              child:
                  transactions.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 50,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'لا توجد عمليات مضافة',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                      : SingleChildScrollView(
                        // إضافة SingleChildScrollView
                        scrollDirection: Axis.vertical,
                        child: Table(
                          columnWidths: const {
                            0: FixedColumnWidth(80),
                            1: FlexColumnWidth(),
                            2: FixedColumnWidth(100),
                            3: FixedColumnWidth(80),
                          },
                          border: TableBorder(
                            horizontalInside: BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                            verticalInside: BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                            left: BorderSide(color: Colors.black, width: 1),
                            right: BorderSide(color: Colors.black, width: 1),
                            bottom: BorderSide(color: Colors.black, width: 1),
                          ),
                          children:
                              transactions.map((transaction) {
                                bool isEditing =
                                    transaction['isEditing'] ?? false;
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color:
                                        transactions.indexOf(transaction).isEven
                                            ? Colors.white
                                            : isIncome
                                            ? Color.fromARGB(255, 214, 238, 215)
                                            : Color.fromARGB(
                                              255,
                                              242,
                                              216,
                                              218,
                                            ),
                                  ),
                                  children:
                                      isEditing
                                          ? _buildEditCells(
                                            transactions,
                                            transaction,
                                            isIncome,
                                          )
                                          : _buildViewCells(
                                            transactions,
                                            transaction,
                                            isIncome,
                                            context,
                                          ),
                                );
                              }).toList(),
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeaderCell(String text, bool isIncome) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            fontFamily: 'Amiri',
            color: isIncome ? Colors.green.shade800 : Colors.red.shade800,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildViewCells(
    List<Map<String, dynamic>> transactions,
    Map<String, dynamic> transaction,
    bool isIncome,
    BuildContext context,
  ) {
    return [
      // له/عليه
      Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Center(
          child: Text(
            isIncome
                ? formatNumber(transaction['له'])
                : formatNumber(transaction['عليه']),
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              color: isIncome ? Colors.green.shade800 : Colors.red.shade800,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      // البيان
      Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Text(
          transaction['البيان'].toString(),
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 14,
            color: Colors.black,
          ),
        ),
      ),
      // التاريخ
      Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Center(
          child: Text(
            transaction['التاريخ'].toString(),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ),
      ),
      // إجراءات (تعديل + حذف)
      Container(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.edit, size: 18),
              color: Colors.blue.shade600,
              onPressed:
                  () => _toggleEditMode(
                    transactions.indexOf(transaction),
                    isIncome,
                  ),
            ),
            IconButton(
              icon: Icon(Icons.delete, size: 18),
              color: Colors.red.shade600,
              onPressed:
                  () => _confirmDeleteTransaction(
                    context,
                    transactions.indexOf(transaction),
                    isIncome,
                  ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildEditCells(
    List<Map<String, dynamic>> transactions,
    Map<String, dynamic> transaction,
    bool isIncome,
  ) {
    TextEditingController amountController = TextEditingController(
      text: (isIncome ? transaction['له'] : transaction['عليه'])
          .toStringAsFixed(2),
    );
    TextEditingController descriptionController = TextEditingController(
      text: transaction['البيان'].toString(),
    );
    TextEditingController dateController = TextEditingController(
      text: transaction['التاريخ'].toString(),
    );

    return [
      // له/عليه
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextField(
          controller: amountController,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(border: InputBorder.none),
          onChanged: (value) {
            double? amount = double.tryParse(value);
            if (amount != null) {
              if (isIncome) {
                transaction['له'] = amount;
                transaction['عليه'] = 0;
              } else {
                transaction['عليه'] = amount;
                transaction['له'] = 0;
              }
            }
          },
        ),
      ),
      // البيان
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextField(
          controller: descriptionController,
          textAlign: TextAlign.center,
          decoration: InputDecoration(border: InputBorder.none),
          onChanged: (value) => transaction['البيان'] = value,
        ),
      ),
      // التاريخ
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextField(
          controller: dateController,
          textAlign: TextAlign.center,
          decoration: InputDecoration(border: InputBorder.none),
          onChanged: (value) => transaction['التاريخ'] = value,
        ),
      ),
      // إجراءات (حفظ + إلغاء)
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(Icons.check, size: 18),
            color: Colors.green,
            onPressed:
                () => _toggleEditMode(
                  transactions.indexOf(transaction),
                  isIncome,
                ),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 18),
            color: Colors.red,
            onPressed:
                () => _cancelEdit(transactions.indexOf(transaction), isIncome),
          ),
        ],
      ),
    ];
  }

  String formatNumber(dynamic value) {
    final numberFormat = NumberFormat('#,##0.##', 'ar');

    try {
      if (value is num) {
        return numberFormat.format(value);
      } else if (value is String) {
        String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
        double? parsedValue = double.tryParse(cleanValue);
        return parsedValue != null ? numberFormat.format(parsedValue) : '0';
      }
      return '0';
    } catch (e) {
      return '0';
    }
  }

  Widget _buildEditRow(
    Map<String, dynamic> transaction,
    int index,
    bool isIncome,
  ) {
    TextEditingController amountController = TextEditingController(
      text: (isIncome ? transaction['له'] : transaction['عليه'])
          .toStringAsFixed(2),
    );

    TextEditingController descriptionController = TextEditingController(
      text: transaction['البيان'].toString(),
    );
    TextEditingController dateController = TextEditingController(
      text: transaction['التاريخ'].toString(),
    );

    return Row(
      children: [
        // التاريخ - يأخذ المساحة حسب المحتوى
        SizedBox(
          width: 100,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: amountController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (value) {
                  double? amount = double.tryParse(value);
                  if (amount != null) {
                    if (isIncome) {
                      transaction['له'] = amount;
                      transaction['عليه'] = 0;
                    } else {
                      transaction['عليه'] = amount;
                      transaction['له'] = 0;
                    }
                  }
                },
              ),
            ),
          ),
        ),
        // البيان - يأخذ المساحة المتبقية
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: descriptionController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (value) => transaction['البيان'] = value,
              ),
            ),
          ),
        ),

        // المبلغ - عرض ثابت 100
        Flexible(
          fit: FlexFit.loose,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: dateController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (value) => transaction['التاريخ'] = value,
              ),
            ),
          ),
        ),
        // حفظ - عرض ثابت 50
        SizedBox(
          width: 50,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: IconButton(
              icon: const Icon(Icons.check, size: 14),
              color: Colors.green,
              onPressed: () => _toggleEditMode(index, isIncome),
            ),
          ),
        ),
        // إلغاء - عرض ثابت 50
        SizedBox(
          width: 50,
          child: IconButton(
            icon: const Icon(Icons.close, size: 20),
            color: Colors.red,
            onPressed: () => _cancelEdit(index, isIncome),
          ),
        ),
      ],
    );
  }

  void _toggleEditMode(int index, bool isIncome) {
    setState(() {
      final transactions = isIncome ? incomeTransactions : expenseTransactions;
      if (index >= 0 && index < transactions.length) {
        transactions[index]['isEditing'] =
            !(transactions[index]['isEditing'] ?? false);
      }
    });
  }

  void _cancelEdit(int index, bool isIncome) {
    setState(() {
      final transactions = isIncome ? incomeTransactions : expenseTransactions;
      if (index >= 0 && index < transactions.length) {
        transactions[index]['isEditing'] = false;
        // يمكنك هنا استعادة القيم الأصلية إذا كنت تحتفظ بنسخة منها
      }
    });
  }

  Future<void> _confirmDeleteTransaction(
    BuildContext context,
    int index,
    bool isIncome,
  ) async {
    final transactions = isIncome ? incomeTransactions : expenseTransactions;
    if (index < 0 || index >= transactions.length) return;

    final transaction = transactions[index];

    // التحقق من وجود معرف المستند
    if (transaction['id'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ لا يمكن حذف هذه العملية - المعرف غير موجود'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: Text(
              'هل أنت متأكد من حذف العملية "${transaction['البيان']}"؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteTransaction(index, isIncome);
                },
                child: const Text('حذف', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  Widget _buildTableCell(
    String text,
    double flex,
    bool isIncome, {
    bool amount = false,
  }) {
    return Expanded(
      flex: (flex * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black87, width: 1)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Amiri',
            color:
                amount
                    ? (isIncome ? Colors.green.shade700 : Colors.red.shade700)
                    : Colors.black,
            fontWeight: amount ? FontWeight.w900 : FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String formattedValue, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.attach_money, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Amiri',
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$formattedValue ريال', // استخدام القيمة المنسقة مباشرة
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalIncome = incomeTransactions.fold<double>(
      0,
      (sum, item) => sum + (item['له'] ?? 0),
    );
    double totalExpense = expenseTransactions.fold<double>(
      0,
      (sum, item) => sum + (item['عليه'] ?? 0),
    );
    double balance = totalIncome - totalExpense;

    // تنسيق الأرقام
    String formattedIncome = formatNumber(totalIncome);
    String formattedExpense = formatNumber(totalExpense);
    String formattedBalance = formatNumber(balance);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'حساب المعرض',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4,
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: Colors.white),
            onPressed: _addNewTransaction,
            tooltip: 'اضافة عملية جديدة',
          ),
          IconButton(
            icon: Icon(Icons.save, color: Colors.white),
            onPressed: _saveAllTransactions,
            tooltip: 'حفظ العمليات',
          ),
          IconButton(
            icon: Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: generateShowroomPDF,
            tooltip: 'انشاء ملف',
          ),
        ],
      ),
      drawer: const DrawerMenu(),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        'إجمالي المستحق له',
                        formattedIncome,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'صافى الحساب',
                        formattedBalance,
                        balance == 0
                            ? Colors.black
                            : (balance > 0 ? Colors.green : Colors.red),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'إجمالي المستحق عليه',
                        formattedExpense,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildTransactionsTable(incomeTransactions, true),
                      _buildTransactionsTable(expenseTransactions, false),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isSaving || _isGeneratingPdf)
            const Center(child: CircularProgressIndicator()),
          if (showSuccessDialog)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 50,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'تم الحفظ بنجاح ☺',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'سيتم الانتقال الآن...',
                      style: TextStyle(fontSize: 14, fontFamily: 'Amiri'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed:
                          () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DashboardScreen(),
                            ),
                          ),
                      child: const Text('حسناً'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
