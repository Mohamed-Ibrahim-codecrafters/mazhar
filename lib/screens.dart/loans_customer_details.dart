import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class LoanDetailsScreen extends StatefulWidget {
  final String loanId;
  final String customerName;

  const LoanDetailsScreen({
    super.key,
    required this.loanId,
    required this.customerName,
  });

  @override
  _LoanDetailsScreenState createState() => _LoanDetailsScreenState();
}

class _LoanDetailsScreenState extends State<LoanDetailsScreen> {
  final List<Map<String, dynamic>> payments = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  double totalPaid = 0;
  double remainingAmount = 0;
  Map<String, dynamic> loanData = {};
  bool _isEditing = false;
  TextEditingController _amountController = TextEditingController();
  TextEditingController _loanDateController = TextEditingController();
  TextEditingController _paymentDateController = TextEditingController();
  TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLoanData();
    _loadPayments();
  }

  Future<void> _loadLoanData() async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('loans').doc(widget.loanId).get();
      if (doc.exists) {
        setState(() {
          loanData = doc.data() as Map<String, dynamic>;
          _amountController.text = (loanData['amount'] ?? 0).toString();
          _loanDateController.text = loanData['loan_date'] ?? '';
          _paymentDateController.text = loanData['payment_start_date'] ?? '';
          _notesController.text = loanData['notes'] ?? '';
          _calculateRemaining();
        });
      }
    } catch (e) {
      print('Error loading loan data: $e');
    }
  }

  Future<void> _loadPayments() async {
    try {
      QuerySnapshot querySnapshot =
          await _firestore
              .collection('loans')
              .doc(widget.loanId)
              .collection('payments')
              .orderBy('payment_date', descending: false)
              .get();

      setState(() {
        payments.clear();
        totalPaid = 0;

        for (var doc in querySnapshot.docs) {
          payments.add(doc.data() as Map<String, dynamic>);
          totalPaid += (doc['amount'] ?? 0);
        }

        _calculateRemaining();
      });
    } catch (e) {
      print('Error loading payments: $e');
    }
  }

  void _calculateRemaining() {
    setState(() {
      remainingAmount = (loanData['amount'] ?? 0) - totalPaid;
    });
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Future<void> _saveLoanData() async {
    try {
      await _firestore.collection('loans').doc(widget.loanId).update({
        'amount': double.tryParse(_amountController.text) ?? 0,
        'loan_date': _loanDateController.text,
        'payment_start_date': _paymentDateController.text,
        'notes': _notesController.text,
        'last_update': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });

      _toggleEditing();
      _showSuccessDialog('تم حفظ بيانات القرض بنجاح');
      _loadLoanData();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 80),
                  SizedBox(height: 20),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text('حسناً', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade800,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  int _convertArabicMonthToNumber(String month) {
    Map<String, int> arabicMonths = {
      "محرم": 1,
      "صفر": 2,
      "ربيع الأول": 3,
      "ربيع الثاني": 4,
      "جمادى الأولى": 5,
      "جمادى الآخرة": 6,
      "رجب": 7,
      "شعبان": 8,
      "رمضان": 9,
      "شوال": 10,
      "ذو القعدة": 11,
      "ذو الحجة": 12,
    };
    return arabicMonths[month] ?? 0;
  }

  Future<void> _showManualDateInputDialog(
    BuildContext context,
    TextEditingController controller,
  ) async {
    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("أدخل تاريخ السداد يدويًا", textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dayController,
                decoration: InputDecoration(
                  labelText: "اليوم (رقم)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              TextField(
                controller: monthController,
                decoration: InputDecoration(
                  labelText: "الشهر (اسم أو رقم)",
                  border: OutlineInputBorder(),
                  hintText: "مثال: ربيع الأول أو 3",
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              TextField(
                controller: yearController,
                decoration: InputDecoration(
                  labelText: "السنة (رقم)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("إلغاء", style: TextStyle(color: Colors.red)),
                ),
                TextButton(
                  onPressed: () {
                    final date = _parseManualDate(
                      dayController.text,
                      monthController.text,
                      yearController.text,
                    );

                    if (date != null) {
                      controller.text = DateFormat('yyyy-MM-dd').format(date);
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "⚠️ تاريخ غير صحيح. يرجى التحقق من المدخلات",
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    "حفظ",
                    style: TextStyle(color: Colors.blue.shade800),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  DateTime? _parseManualDate(String day, String month, String year) {
    try {
      int dayInt = int.tryParse(day) ?? 0;
      int monthInt = int.tryParse(month) ?? _convertArabicMonthToNumber(month);
      int yearInt = int.tryParse(year) ?? 0;

      if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
        return DateTime(yearInt, monthInt, dayInt);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
              onPressed: () => _selectDate(context, controller),
            ),
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue.shade800),
              onPressed: () => _showManualDateInputDialog(context, controller),
            ),
          ],
        ),
      ),
      readOnly: true,
      textAlign: TextAlign.right,
    );
  }

  void _addNewPayment() {
    TextEditingController amountController = TextEditingController();
    TextEditingController dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('إضافة سداد جديد', textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: 'المبلغ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.right,
                ),
                SizedBox(height: 10),
                _buildDateField('تاريخ السداد', dateController),
              ],
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('إلغاء', style: TextStyle(color: Colors.red)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  ),
                  onPressed: () async {
                    if (amountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('يجب إدخال مبلغ السداد')),
                      );
                      return;
                    }

                    try {
                      final amount = double.parse(amountController.text);

                      await _firestore
                          .collection('loans')
                          .doc(widget.loanId)
                          .collection('payments')
                          .add({
                            'amount': amount,
                            'payment_date': dateController.text,
                            'timestamp': FieldValue.serverTimestamp(),
                          });

                      Navigator.pop(context);
                      _showSuccessDialog('تم إضافة السداد بنجاح');
                      _loadPayments();
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
                    }
                  },
                  child: Text('حفظ', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _editPayment(Map<String, dynamic> payment) async {
    TextEditingController amountController = TextEditingController(
      text: (payment['amount'] ?? 0).toString(),
    );
    TextEditingController dateController = TextEditingController(
      text: payment['payment_date'] ?? '',
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('تعديل السداد', textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: 'المبلغ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.right,
                ),
                SizedBox(height: 10),
                _buildDateField('تاريخ السداد', dateController),
              ],
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('إلغاء', style: TextStyle(color: Colors.red)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  ),
                  onPressed: () async {
                    if (amountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('يجب إدخال مبلغ السداد')),
                      );
                      return;
                    }

                    try {
                      final amount = double.parse(amountController.text);

                      // الحصول على معرف المستند
                      QuerySnapshot querySnapshot =
                          await _firestore
                              .collection('loans')
                              .doc(widget.loanId)
                              .collection('payments')
                              .where(
                                'payment_date',
                                isEqualTo: payment['payment_date'],
                              )
                              .where('amount', isEqualTo: payment['amount'])
                              .get();

                      if (querySnapshot.docs.isNotEmpty) {
                        String paymentId = querySnapshot.docs.first.id;

                        await _firestore
                            .collection('loans')
                            .doc(widget.loanId)
                            .collection('payments')
                            .doc(paymentId)
                            .update({
                              'amount': amount,
                              'payment_date': dateController.text,
                            });

                        Navigator.pop(context);
                        _showSuccessDialog('تم تعديل السداد بنجاح');
                        _loadPayments();
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
                    }
                  },
                  child: Text('حفظ', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _confirmDeletePayment(Map<String, dynamic> payment) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('تأكيد الحذف'),
            content: Text(
              'هل أنت متأكد من حذف سداد ${payment['payment_date']} بقيمة ${formatNumber(payment['amount'])}؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(context);
                  await _deletePayment(payment);
                },
                child: Text('حذف', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  Future<void> _deletePayment(Map<String, dynamic> payment) async {
    try {
      // الحصول على معرف المستند
      QuerySnapshot querySnapshot =
          await _firestore
              .collection('loans')
              .doc(widget.loanId)
              .collection('payments')
              .where('payment_date', isEqualTo: payment['payment_date'])
              .where('amount', isEqualTo: payment['amount'])
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        String paymentId = querySnapshot.docs.first.id;

        await _firestore
            .collection('loans')
            .doc(widget.loanId)
            .collection('payments')
            .doc(paymentId)
            .delete();

        _showSuccessDialog('تم حذف السداد بنجاح');
        _loadPayments();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'ادارة القروض الحسنة',
          style: TextStyle(
            color: Colors.yellow,
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: IconThemeData(color: Colors.white),
        leading: BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'تفاصيل قرض الاستاذ ${widget.customerName}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ),
            SizedBox(height: 20),

            // بداية قسم معلومات القرض المعدل
            Card(
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'معلومات القرض',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 10),
                        _isEditing
                            ? IconButton(
                              icon: Icon(Icons.save, color: Colors.green),
                              onPressed: _saveLoanData,
                            )
                            : IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: _toggleEditing,
                            ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Table(
                        border: TableBorder.all(color: Colors.grey),
                        columnWidths: {
                          0: FlexColumnWidth(1),
                          1: FlexColumnWidth(1),
                          2: FlexColumnWidth(1),
                          3: FlexColumnWidth(1),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                            ),
                            children: [
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child: Text(
                                      'المبلغ',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child: Text(
                                      'تاريخ القرض',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child: Text(
                                      'تاريخ السداد',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child: Text(
                                      'ملاحظات',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child:
                                        _isEditing
                                            ? TextFormField(
                                              controller: _amountController,
                                              keyboardType:
                                                  TextInputType.numberWithOptions(
                                                    decimal: true,
                                                  ),
                                              textAlign: TextAlign.center,
                                              decoration: InputDecoration(
                                                border: OutlineInputBorder(),
                                              ),
                                            )
                                            : Text(
                                              formatNumber(
                                                loanData['amount'] ?? 0,
                                              ),
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                  ),
                                ),
                              ),

                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child:
                                        _isEditing
                                            ? _buildDateField(
                                              '',
                                              _loanDateController,
                                            )
                                            : Text(
                                              loanData['loan_date'] ??
                                                  'غير محدد',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child:
                                        _isEditing
                                            ? _buildDateField(
                                              '',
                                              _paymentDateController,
                                            )
                                            : Text(
                                              loanData['payment_start_date'] ??
                                                  'غير محدد',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Center(
                                    child:
                                        _isEditing
                                            ? TextFormField(
                                              controller: _notesController,
                                              textAlign: TextAlign.center,
                                              decoration: InputDecoration(
                                                border: OutlineInputBorder(),
                                              ),
                                            )
                                            : Text(
                                              loanData['notes'] ?? 'لا يوجد',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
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
            ),
            SizedBox(height: 20),

            Center(
              child: Text(
                'المدفوعات المضافة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
            ),
            SizedBox(height: 10),

            Expanded(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.95,
                      child: DataTable(
                        border: TableBorder.all(color: Colors.grey, width: 1.5),
                        headingRowColor: MaterialStateColor.resolveWith(
                          (states) => Colors.blue.shade100,
                        ),

                        // columns: [
                        //   DataColumn(
                        //     label: Expanded(
                        //       child: Center(
                        //         child: Text(
                        //           'التاريخ',
                        //           style: TextStyle(
                        //             fontSize: 20,
                        //             fontWeight: FontWeight.bold,
                        //           ),
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        //   DataColumn(
                        //     label: Expanded(
                        //       child: Center(
                        //         child: Text(
                        //           'المبلغ',
                        //           style: TextStyle(
                        //             fontSize: 20,
                        //             fontWeight: FontWeight.bold,
                        //           ),
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // ],
                        columns: [
                          DataColumn(
                            label: Expanded(
                              child: Center(
                                child: Text(
                                  'التاريخ',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Center(
                                child: Text(
                                  'المبلغ',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Center(
                                child: Text(
                                  'تعديل',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Center(
                                child: Text(
                                  'حذف',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        // rows:
                        //     payments.map((payment) {
                        //       return DataRow(
                        //         cells: [
                        //           DataCell(
                        //             Center(
                        //               child: Text(
                        //                 style: TextStyle(
                        //                   fontSize: 18,
                        //                   fontWeight: FontWeight.bold,
                        //                 ),
                        //                 payment['payment_date'] ?? '',
                        //               ),
                        //             ),
                        //           ),
                        //           DataCell(
                        //             Center(
                        //               child: Text(
                        //                 style: TextStyle(
                        //                   fontSize: 18,
                        //                   fontWeight: FontWeight.bold,
                        //                 ),
                        //                 formatNumber(payment['amount'] ?? 0),
                        //               ),
                        //             ),
                        //           ),
                        //         ],
                        //       );
                        //     }).toList(),
                        rows:
                            payments.map((payment) {
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Center(
                                      child: Text(
                                        payment['payment_date'] ?? '',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Center(
                                      child: Text(
                                        formatNumber(payment['amount'] ?? 0),
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Center(
                                      child: IconButton(
                                        icon: Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () => _editPayment(payment),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Center(
                                      child: IconButton(
                                        icon: Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed:
                                            () =>
                                                _confirmDeletePayment(payment),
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
              ),
            ),
            SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard('المجموع', totalPaid, Colors.green),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                    'المتبقى',
                    remainingAmount,
                    Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'save_button',
            backgroundColor: Colors.green,
            onPressed: _saveLoanData,
            tooltip: 'حفظ البيانات',
            child: Icon(Icons.save, color: Colors.white),
          ),
          SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'add_button',
            onPressed: _addNewPayment,
            backgroundColor: Colors.blueGrey[800],
            child: Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text('$label: ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Card(
      elevation: 3,
      color: const Color.fromARGB(255, 205, 216, 221),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              formatNumber(amount),
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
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
}
