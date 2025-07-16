import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/homes/ex_client_details_page.dart';

class ExClientPayment extends StatefulWidget {
  final DocumentSnapshot client;

  const ExClientPayment({super.key, required this.client});

  @override
  _PaymentsPageState createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<ExClientPayment> {
  final List<Map<String, dynamic>> _payments = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  bool _isSaving = false;
  bool _showSuccessDialog = false;
  double _totalPaid = 0.0;
  double _totalRemaining = 0.0;
  double _totalFixed = 0.0;
  double _totalAdditional = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPayments() async {
    try {
      setState(() => _isLoading = true);

      final paymentsSnapshot =
          await FirebaseFirestore.instance
              .collection('ex-clients')
              .doc(widget.client.id)
              .collection('payments')
              .orderBy('serial')
              .get();

      if (paymentsSnapshot.docs.isNotEmpty) {
        _payments.clear();
        double runningTotalPaid = 0.0;
        double runningTotalFixed = 0.0;
        double runningTotalAdditional = 0.0;

        // في دالة _loadPayments، قم بتعديل جزء إضافة الدفعات كالتالي:
        for (var doc in paymentsSnapshot.docs) {
          final paymentData = doc.data();
          final paidAmount =
              paymentData['paidAmount']; // لا نضع قيمة افتراضية هنا
          final fixedAmount = paymentData['fixedAmount'] ?? 0.0;
          final additionalAmount = paymentData['additionalAmount'] ?? 0.0;
          final paymentAmount = paymentData['paymentAmount'] ?? 0.0;

          runningTotalPaid += paidAmount ?? 0.0;
          runningTotalFixed += fixedAmount;
          runningTotalAdditional += additionalAmount;

          _payments.add({
            'id': doc.id,
            'serial': paymentData['serial'] ?? 0,
            'dueDate': (paymentData['dueDate'] as Timestamp).toDate(),
            'paymentAmount': paymentData['paymentAmount'] ?? 0.0,
            'isPaid': paymentData['isPaid'] ?? false,
            'paymentDate':
                paymentData['paymentDate'] != null
                    ? (paymentData['paymentDate'] as Timestamp).toDate()
                    : null,
            'paidAmount': paymentData['paidAmount'], // قد تكون null
            'remainingAmount':
                paymentData['paidAmount'] != null
                    ? paymentData['remainingAmount'] // استخدم القيمة المحفوظة فقط إذا كان هناك سداد
                    : null,
            'fixedAmount': paymentData['fixedAmount'] ?? 0.0,
            'additionalAmount': paymentData['additionalAmount'] ?? 0.0,
            'notes': paymentData['notes'] ?? '',
            'paymentAmountController': TextEditingController(
              text:
                  paymentData['paidAmount'] != null
                      ? NumberFormat(
                        '#,###',
                        'ar',
                      ).format(paymentData['paidAmount'].toInt())
                      : '',
            ),
          });
        }

        _totalPaid = runningTotalPaid;
        _totalFixed = runningTotalFixed;
        _totalAdditional = runningTotalAdditional;
      } else {
        _initializePayments();
      }

      _calculateTotals();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تحميل البيانات: ${e.toString()}')),
      );
    }
  }

  void _initializePayments() {
    final clientData = widget.client.data() as Map<String, dynamic>;
    final leaseStart =
        clientData['leaseStart'] != null
            ? DateFormat('yyyy-MM-dd').parse(clientData['leaseStart'])
            : DateTime.now();
    final leaseEnd =
        clientData['leaseEnd'] != null
            ? DateFormat('yyyy-MM-dd').parse(clientData['leaseEnd'])
            : DateTime.now().add(const Duration(days: 365));
    final dueDay = leaseStart.day;
    final baseAmount =
        double.tryParse(clientData['periodicPayment'].toString()) ?? 0.0;

    DateTime currentDueDate = leaseStart;
    int monthCount = 1;

    _payments.clear();

    while (!currentDueDate.isAfter(leaseEnd)) {
      _payments.add({
        'serial': monthCount,
        'dueDate': currentDueDate,
        'paymentAmount': baseAmount,
        'isPaid': false,
        'paymentDate': null,
        'paidAmount': 0.0,
        'remainingAmount': 0,
        'fixedAmount': 0.0,
        'additionalAmount': 0.0,
        'notes': '',
        'paymentAmountController': TextEditingController(),
      });

      monthCount++;
      currentDueDate = DateTime(
        currentDueDate.year,
        currentDueDate.month + 1,
        dueDay,
      );
    }
  }

  void _calculateTotals() {
    double totalPaid = 0.0;
    double totalRemaining = 0.0;
    double totalFixed = 0.0;
    double totalAdditional = 0.0;

    for (var payment in _payments) {
      if (payment['paidAmount'] != null) {
        totalPaid += payment['paidAmount'] ?? 0.0;
        totalRemaining += payment['remainingAmount'] ?? 0.0;
      }
      totalFixed += payment['fixedAmount'] ?? 0.0;
      totalAdditional += payment['additionalAmount'] ?? 0.0;
    }

    setState(() {
      _totalPaid = totalPaid;
      _totalRemaining = totalRemaining;
      _totalFixed = totalFixed;
      _totalAdditional = totalAdditional;
    });
  }

  Future<void> _selectPaymentDate(int index) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _payments[index]['paymentDate'] ?? DateTime.now(),
      firstDate: DateTime(2021),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _payments[index]['paymentDate'] = pickedDate;
      });
    }
  }

  Future<void> _savePayments() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final batch = FirebaseFirestore.instance.batch();
      final paymentsRef = FirebaseFirestore.instance
          .collection('ex-clients')
          .doc(widget.client.id)
          .collection('payments');

      // حذف المدفوعات القديمة أولاً
      final oldPayments = await paymentsRef.get();
      for (var doc in oldPayments.docs) {
        batch.delete(doc.reference);
      }

      // حفظ المدفوعات الجديدة
      for (var payment in _payments) {
        final docRef = paymentsRef.doc();
        final paidAmount =
            payment['paymentAmountController'].text.isEmpty
                ? null
                : double.tryParse(
                  payment['paymentAmountController'].text.replaceAll(',', ''),
                );

        batch.set(docRef, {
          'serial': payment['serial'],
          'dueDate': payment['dueDate'],
          'paymentAmount': payment['paymentAmount'],
          'isPaid': payment['isPaid'],
          'paymentDate': payment['paymentDate'],
          'paidAmount': paidAmount,
          'remainingAmount':
              paidAmount != null
                  ? payment['paymentAmount'] - paidAmount
                  : null, // لا تحفظ قيمة للمتبقي إذا لم يكن هناك سداد
          'fixedAmount': payment['fixedAmount'],
          'additionalAmount': payment['additionalAmount'],
          'notes': payment['notes'],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // تحديث المستند الرئيسي
      batch.update(widget.client.reference, {
        'totalPaid': _totalPaid,
        'totalRemaining': _totalRemaining,
        'totalFixed': _totalFixed,
        'totalAdditional': _totalAdditional,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      setState(() {
        _isSaving = false;
        _showSuccessDialog = true;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showSuccessDialog = false);
      });
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في حفظ البيانات: ${e.toString()}')),
      );
    }
  }

  Future<void> _addNewPayment() async {
    final clientData = widget.client.data() as Map<String, dynamic>;
    final baseAmount =
        double.tryParse(clientData['periodicPayment'].toString()) ?? 0.0;
    final lastPayment = _payments.isNotEmpty ? _payments.last : null;
    DateTime newDueDate =
        lastPayment != null
            ? DateTime(
              lastPayment['dueDate'].year,
              lastPayment['dueDate'].month + 1,
              lastPayment['dueDate'].day,
            )
            : DateTime.now();

    setState(() {
      _payments.add({
        'serial': _payments.length + 1,
        'dueDate': newDueDate,
        'paymentAmount': baseAmount,
        'isPaid': false,
        'paymentDate': null,
        'paidAmount': 0.0,
        'remainingAmount': baseAmount,
        'fixedAmount': 0.0,
        'additionalAmount': 0.0,
        'notes': '',
        'paymentAmountController': TextEditingController(),
      });
    });

    _calculateTotals();
  }

  Future<void> _moveToExpiredPayments() async {
    bool confirm = await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("تأكيد النقل"),
            content: const Text(
              "هل أنت متأكد من نقل هذه البيانات إلى الايجارات الجارية؟ سيتم حذفها من القائمة الحالية.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("إلغاء"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "تأكيد",
                  style: TextStyle(color: Colors.green),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final mainDocRef = FirebaseFirestore.instance
          .collection('ex-clients')
          .doc(widget.client.id);
      final mainDoc = await mainDocRef.get();

      if (!mainDoc.exists) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
        setState(() => _isLoading = false);
        return;
      }

      await FirebaseFirestore.instance
          .collection('added_clients')
          .doc(widget.client.id)
          .set({
            ...mainDoc.data()!,
            'transferred_at': FieldValue.serverTimestamp(),
            'original_collection': 'added_clients',
          });

      final paymentsQuery = await mainDocRef.collection('payments').get();
      final batch = FirebaseFirestore.instance.batch();
      for (var paymentDoc in paymentsQuery.docs) {
        final newPaymentRef = FirebaseFirestore.instance
            .collection('added_clients')
            .doc(widget.client.id)
            .collection('payments')
            .doc(paymentDoc.id);
        batch.set(newPaymentRef, paymentDoc.data());
      }
      await batch.commit();

      await _deleteCollection(mainDocRef.collection('payments'));
      await mainDocRef.delete();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCollection(CollectionReference collection) async {
    final snapshot = await collection.get();
    final batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Widget _buildSummaryCard(String title, double value, Color color) {
    return Expanded(
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                NumberFormat('#,###', 'ar').format(value.toInt()),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, double width) {
    return Container(
      width: width,
      // padding: const EdgeInsets.symmetric(vertical: 8),
      alignment: Alignment.center,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          fontFamily: 'Amiri',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clientData = widget.client.data() as Map<String, dynamic>;
    final clientName = clientData['tenantName'] ?? 'غير معروف';

    String formatNumber(dynamic value) {
      try {
        final number =
            value is num ? value : double.tryParse(value.toString()) ?? 0;
        return NumberFormat.decimalPattern('ar').format(number);
      } catch (e) {
        return '0';
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(color: Colors.white),
        backgroundColor: const Color(0xFF1E3A8A),
        title: Text(
          'سجل دفعات: $clientName',
          style: TextStyle(color: Colors.yellow, fontFamily: 'Amiri'),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            color: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => ExClientDetailsPage(client: widget.client),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else
            Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      // Header ثابت
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _StickyHeaderDelegate(
                          child: Container(
                            color: Colors.white,
                            child: DataTable(
                              columnSpacing: 8,
                              dataRowHeight: 0,
                              headingRowHeight: 40,
                              horizontalMargin: 8,
                              border: TableBorder.all(
                                color: Colors.black,
                                width: 1.0,
                              ),
                              columns: [
                                DataColumn(label: _buildHeaderCell('م', 20)),
                                DataColumn(
                                  label: _buildHeaderCell(
                                    'تاريخ الاستحقاق',
                                    100,
                                  ),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell('مبلغ الدفعة', 90),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell('السداد', 90),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell('تاريخ السداد', 175),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell('المدفوع', 100),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell('المتبقي', 100),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell(
                                    'المبالغ الثابتة',
                                    100,
                                  ),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell(
                                    'المبالغ الإضافية',
                                    100,
                                  ),
                                ),
                                DataColumn(
                                  label: _buildHeaderCell('الملاحظات', 300),
                                ),
                              ],
                              rows: [],
                            ),
                          ),
                        ),
                      ),
                      // محتوى الجدول
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final payment = _payments[index];
                          return Container(
                            color: index.isEven ? Colors.white : Colors.white,
                            child: DataTable(
                              columnSpacing: 8,
                              dataRowHeight: 40,
                              headingRowHeight: 0,
                              horizontalMargin: 8,
                              border: TableBorder.all(
                                color: Colors.black,
                                width: 1.0,
                              ),
                              columns: [
                                DataColumn(label: Container(width: 20)),
                                DataColumn(label: Container(width: 100)),
                                DataColumn(label: Container(width: 90)),
                                DataColumn(label: Container(width: 90)),
                                DataColumn(label: Container(width: 175)),
                                DataColumn(label: Container(width: 100)),
                                DataColumn(label: Container(width: 100)),
                                DataColumn(label: Container(width: 100)),
                                DataColumn(label: Container(width: 100)),
                                DataColumn(label: Container(width: 300)),
                              ],
                              rows: [
                                DataRow(
                                  cells: [
                                    DataCell(
                                      Center(
                                        child: Text(
                                          '${payment['serial']}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: Text(
                                          DateFormat(
                                            'yyyy-MM-dd',
                                          ).format(payment['dueDate']),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: TextFormField(
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                          initialValue: formatNumber(
                                            payment['paymentAmount'],
                                          ),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          textAlign: TextAlign.center,
                                          onChanged: (value) {
                                            setState(() {
                                              payment['paymentAmount'] =
                                                  double.tryParse(
                                                    value.replaceAll(',', ''),
                                                  ) ??
                                                  0.0;
                                              _calculateTotals();
                                            });
                                          },
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: TextFormField(
                                          controller:
                                              payment['paymentAmountController'],
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          textAlign: TextAlign.center,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'^[\d,٬]*\.?\d{0,2}'),
                                            ),
                                            TextInputFormatter.withFunction((
                                              oldValue,
                                              newValue,
                                            ) {
                                              try {
                                                final text = newValue.text
                                                    .replaceAll(',', '')
                                                    .replaceAll('٬', '');
                                                if (text.isEmpty) {
                                                  // إذا كان الحقل فارغاً، نعتبره null
                                                  setState(() {
                                                    payment['paidAmount'] =
                                                        null;
                                                    payment['remainingAmount'] =
                                                        payment['paymentAmount'];
                                                    payment['isPaid'] = false;
                                                    _calculateTotals();
                                                  });
                                                  return newValue;
                                                }
                                                final number =
                                                    double.tryParse(text) ?? 0;
                                                final formatted = NumberFormat(
                                                  '#,###',
                                                  'ar',
                                                ).format(number.toInt());
                                                return TextEditingValue(
                                                  text: formatted,
                                                  selection:
                                                      TextSelection.collapsed(
                                                        offset:
                                                            formatted.length,
                                                      ),
                                                );
                                              } catch (e) {
                                                return newValue;
                                              }
                                            }),
                                          ],
                                          onChanged: (value) {
                                            String numericValue = value
                                                .replaceAll(',', '')
                                                .replaceAll('٬', '');
                                            final paid =
                                                numericValue.isEmpty
                                                    ? null
                                                    : double.tryParse(
                                                          numericValue,
                                                        ) ??
                                                        0.0;
                                            final amount =
                                                payment['paymentAmount'] ?? 0.0;

                                            setState(() {
                                              payment['paidAmount'] = paid;
                                              payment['remainingAmount'] =
                                                  paid != null
                                                      ? amount - paid
                                                      : amount;
                                              payment['isPaid'] =
                                                  payment['remainingAmount'] <=
                                                  0;
                                              _calculateTotals();
                                            });
                                          },
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            hintText:
                                                payment['isPaid']
                                                    ? 'مسدد'
                                                    : 'أدخل المبلغ',
                                            hintStyle: TextStyle(
                                              color:
                                                  payment['isPaid']
                                                      ? Colors.green
                                                      : Colors.grey,
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                        ),
                                      ),
                                    ),

                                    DataCell(
                                      Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (payment['paymentDate'] != null)
                                              IconButton(
                                                icon: Icon(
                                                  Icons.close,
                                                  size: 14,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    payment['paymentDate'] =
                                                        null;
                                                  });
                                                },
                                              ),
                                            Expanded(
                                              child: TextFormField(
                                                controller: TextEditingController(
                                                  text:
                                                      payment['paymentDate'] !=
                                                              null
                                                          ? DateFormat(
                                                            'yyyy-MM-dd',
                                                          ).format(
                                                            payment['paymentDate'],
                                                          )
                                                          : '',
                                                ),
                                                readOnly: true,
                                                onTap:
                                                    () => _selectPaymentDate(
                                                      index,
                                                    ),
                                                decoration: InputDecoration(
                                                  border: InputBorder.none,
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  hintText: 'اختر تاريخ',
                                                  suffixIcon: Icon(
                                                    Icons.calendar_today,
                                                    size: 14,
                                                  ),
                                                ),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontFamily: 'Amiri',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: Text(
                                          formatNumber(
                                            payment['paidAmount'] ?? 0.0,
                                          ),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                            color:
                                                payment['isPaid']
                                                    ? Colors.green
                                                    : Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child:
                                            payment['paidAmount'] != null
                                                ? Text(
                                                  NumberFormat(
                                                    '#,###',
                                                    'ar',
                                                  ).format(
                                                    payment['remainingAmount'] ??
                                                        0.0,
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontFamily: 'Amiri',
                                                    color:
                                                        (payment['remainingAmount'] ??
                                                                    0) >
                                                                0
                                                            ? Colors.red
                                                            : Colors.green,
                                                  ),
                                                )
                                                : const Text(
                                                  '',
                                                ), // عرض فارغ إذا لم يكن هناك سداد
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: TextFormField(
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                          initialValue: formatNumber(
                                            payment['fixedAmount'] ?? 0.0,
                                          ),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          textAlign: TextAlign.center,
                                          onChanged: (value) {
                                            setState(() {
                                              payment['fixedAmount'] =
                                                  double.tryParse(
                                                    value.replaceAll(',', ''),
                                                  ) ??
                                                  0.0;
                                              _calculateTotals();
                                            });
                                          },
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: TextFormField(
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                          initialValue: formatNumber(
                                            payment['additionalAmount'] ?? 0.0,
                                          ),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          textAlign: TextAlign.center,
                                          onChanged: (value) {
                                            setState(() {
                                              payment['additionalAmount'] =
                                                  double.tryParse(
                                                    value.replaceAll(',', ''),
                                                  ) ??
                                                  0.0;
                                              _calculateTotals();
                                            });
                                          },
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Center(
                                        child: TextFormField(
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                          ),
                                          initialValue: payment['notes'],
                                          textAlign: TextAlign.center,
                                          onChanged:
                                              (value) =>
                                                  payment['notes'] = value,
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }, childCount: _payments.length),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  color: Colors.grey[200],
                  child: Row(
                    children: [
                      _buildSummaryCard(
                        'إجمالي المدفوع',
                        _totalPaid,
                        Colors.green,
                      ),
                      const SizedBox(width: 4),
                      _buildSummaryCard(
                        'إجمالي المتبقي',
                        _totalRemaining,
                        Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      _buildSummaryCard(
                        'إجمالي الثابتة',
                        _totalFixed,
                        Colors.blue,
                      ),
                      const SizedBox(width: 4),
                      _buildSummaryCard(
                        'إجمالي الإضافية',
                        _totalAdditional,
                        Colors.purple,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (_isSaving) const Center(child: CircularProgressIndicator()),
          if (_showSuccessDialog)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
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
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'سيتم إغلاق هذه الرسالة تلقائياً...',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Wrap(
        direction: Axis.vertical,
        spacing: 16,
        children: [
          FloatingActionButton(
            mini: true,
            onPressed: _savePayments,
            child:
                _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save),
            backgroundColor: _isSaving ? Colors.grey : Colors.blue.shade800,
          ),
          FloatingActionButton(
            mini: true,
            onPressed: _addNewPayment,
            heroTag: 'add_payment',
            child: const Icon(Icons.add),
            backgroundColor: const Color.fromARGB(255, 32, 120, 35),
          ),
          FloatingActionButton(
            mini: true,
            onPressed: _moveToExpiredPayments,
            heroTag: 'move_to_expired',
            child: const Icon(Icons.archive),
            backgroundColor: const Color.fromARGB(255, 48, 218, 99),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyHeaderDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  double get maxExtent => 40;

  @override
  double get minExtent => 40;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return false;
  }
}
