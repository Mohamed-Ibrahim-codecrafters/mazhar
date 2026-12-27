import 'package:su_hesapey25/screens.dart/installment_periods.dart';
import 'package:su_hesapey25/screens.dart/period_editor.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/screens.dart/go_installment.dart';

class InstllmentShowDetails extends StatefulWidget {
  final String customerId;
  final Map<String, dynamic> carDetails;
  final List<Map<String, dynamic>> cars;
  final VoidCallback moveToExpired;

  const InstllmentShowDetails({
    super.key,
    required this.customerId,
    required this.carDetails,
    required this.cars,
    required this.moveToExpired,
  });

  @override
  _InstllmentShowDetailsState createState() => _InstllmentShowDetailsState();
}

class _InstllmentShowDetailsState extends State<InstllmentShowDetails> {
  // ✅ كل الـ controllers بتهيأ فوراً (final مع تهيئة مباشرة)
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController idNumberController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController guarantorNameController = TextEditingController();
  final TextEditingController guarantorRegistryController =
      TextEditingController();
  final TextEditingController guarantorPhoneController =
      TextEditingController();
  final TextEditingController bondDateController = TextEditingController();
  final TextEditingController bondExpiryDateController =
      TextEditingController();
  final TextEditingController customerCheckController = TextEditingController();
  final TextEditingController customerMortgageController = TextEditingController();
  final TextEditingController guarantorBondDateController = TextEditingController();
  final TextEditingController guarantorBondExpiryDateController = TextEditingController();
  final TextEditingController guarantorCheckController = TextEditingController();
  final TextEditingController guarantorMortgageController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  final TextEditingController promissoryNoteAmountController =
      TextEditingController();

  // متحكمات السيارات
  List<TextEditingController> carTypeControllers = [];
  List<TextEditingController> modelControllers = [];
  List<TextEditingController> specsControllers = [];
  List<TextEditingController> ownerControllers = [];
  List<TextEditingController> quantityControllers = [];
  List<TextEditingController> priceControllers = [];

  bool isEditing = false;
  bool isSaving = false;
  bool showSuccessDialog = false;

  // قيم الفاتورة والحسابات
  double billAmount = 0;
  double advancePayment = 0;
  double discount = 0;
  double monthlyInstallment = 0;
  double totalCarsAmount = 0;
  double netBill = 0;
  double months = 0;
  double years = 0;
  double totalProfit = 0;
  double monthlyProfit = 0;
  double annualProfit = 0;
  double percentage = 0;
  double totalPaid = 0;
  double totalRemaining = 0;
  double totalDue = 0;
  bool periodsChanged = false;
  bool get isPeriodSystem => widget.carDetails['payment_system'] == 'periods';
  bool get canEditPeriods => widget.carDetails['can_edit_periods'] == true;
  late List<Map<String, dynamic>> periods =
      (widget.carDetails['payment_periods'] as List? ?? [])
          .map((p) => Map<String, dynamic>.from(p as Map)).toList();

  Future<void> _editPeriods() async {
    if (!canEditPeriods) return;
    final result = await showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (_) => PeriodEditor(periods: periods, target: netBill - advancePayment),
    );
    if (result != null && mounted) {
      setState(() {
        periods = result;
        periodsChanged = true;
      });
      _recalculateBill();
    }
  }

  Widget _periodCard() => Card(
    elevation: 3,
    margin: const EdgeInsets.symmetric(vertical: 10),
    child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      const Text('تفاصيل الفترات', style: TextStyle(fontFamily: 'Amiri', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
      for (int i = 0; i < periods.length; i++)
        Text('الفترة ${i + 1}   ·   ${periods[i]['months']} شهر   ×   ${formatNumber2(periods[i]['amount'])} ر.س',
          style: const TextStyle(fontFamily: 'Amiri')),
      if (!canEditPeriods)
        const Text('الفترات غير قابلة للتعديل لأن العميل يحتوي على سداد', style: TextStyle(color: Colors.red, fontFamily: 'Amiri'))
      else if (isEditing)
        TextButton.icon(onPressed: _editPeriods, icon: const Icon(Icons.edit), label: const Text('تعديل الفترات')),
    ])),
  );

  @override
  void initState() {
    super.initState();

    // ✅ ضيف الـ listeners مرة واحدة فقط
    bondDateController.addListener(_updateBondExpiryDate);
    discountController.addListener(_recalculateBill);
    promissoryNoteAmountController.addListener(_recalculateBill);

    // ✅ listener إضافي لتحديث زر المسح
    bondDateController.addListener(_onBondDateChanged);

    // ✅ حدث القيم
    _initializeControllers();
  }

  // تحويل الأرقام العربية إلى إنجليزية وتنظيف الفواصل
  String _normalizeDigits(String input) {
    const arabicIndic = {
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
    };
    const easternArabicIndic = {
      '۰': '0',
      '۱': '1',
      '۲': '2',
      '۳': '3',
      '۴': '4',
      '۵': '5',
      '۶': '6',
      '۷': '7',
      '۸': '8',
      '۹': '9',
    };
    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      if (arabicIndic.containsKey(ch)) {
        buffer.write(arabicIndic[ch]);
      } else if (easternArabicIndic.containsKey(ch)) {
        buffer.write(easternArabicIndic[ch]);
      } else {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  double _parseNumber(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    final s = v.toString().trim();
    if (s.isEmpty) return 0;
    final normalized = _normalizeDigits(s)
        .replaceAll(' ', '')
        .replaceAll('٬', '')
        .replaceAll(',', '')
        .replaceAll('٫', '.');
    final cleaned = normalized.replaceAll(RegExp(r'[^0-9\.\-]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  double _getDetailNumber(List<String> keys, {double fallback = 0}) {
    for (final k in keys) {
      if (widget.carDetails.containsKey(k) && widget.carDetails[k] != null) {
        return _parseNumber(widget.carDetails[k]);
      }
    }
    return fallback;
  }

  String _getDetailString(List<String> keys, {String fallback = '-'}) {
    for (final k in keys) {
      final v = widget.carDetails[k];
      if (v != null) {
        final s = v.toString().trim();
        if (s.isNotEmpty) return s;
      }
    }
    return fallback;
  }

  // ✅ بقت بس لتحديث القيم - الـ controllers موجودة من الأساس
  void _initializeControllers() {
    customerNameController.text =
        widget.carDetails["customer_name"] ??
        widget.carDetails["اسم العميل"] ??
        "غير معروف";
    notesController.text =
        widget.carDetails["notes"] ?? widget.carDetails["الملاحظات"] ?? "";
    idNumberController.text =
        widget.carDetails["id_number"] ??
        widget.carDetails["رقم الهوية"] ??
        widget.carDetails["search"] ??
        "";

    phoneNumberController.text =
        widget.carDetails["phone_number"] ??
        widget.carDetails["رقم الجوال"] ??
        "";
    guarantorNameController.text =
        widget.carDetails["guarantor_name"] ??
        widget.carDetails["اسم الكفيل"] ??
        "";
    guarantorRegistryController.text =
        widget.carDetails["guarantor_registry"] ??
        widget.carDetails["رقم السجل"] ??
        "";
    guarantorPhoneController.text =
        widget.carDetails["guarantor_phone"] ??
        widget.carDetails["رقم جوال الكفيل"] ??
        "";
    bondDateController.text =
        widget.carDetails["bond_date"] ??
        widget.carDetails["تاريخ السند"] ??
        "";
    bondExpiryDateController.text =
        widget.carDetails["bond_expiry_date"] ??
        widget.carDetails["تاريخ انتهاء السند"] ??
        "";
    customerCheckController.text = widget.carDetails["customer_check"]?.toString() ?? "";
    customerMortgageController.text = widget.carDetails["customer_mortgage"]?.toString() ?? "";
    guarantorBondDateController.text = widget.carDetails["guarantor_bond_date"]?.toString() ?? "";
    guarantorBondExpiryDateController.text = widget.carDetails["guarantor_bond_expiry_date"]?.toString() ?? "";
    guarantorCheckController.text = widget.carDetails["guarantor_check"]?.toString() ?? "";
    guarantorMortgageController.text = widget.carDetails["guarantor_mortgage"]?.toString() ?? "";

    // قراءة القيم الأساسية من قاعدة البيانات
    billAmount = _getDetailNumber(["مبلغ الكمبيالة", "promissory_note_amount"]);
    advancePayment = _getDetailNumber(["المقدم", "advance_payment"]);
    discount = _getDetailNumber(["الخصم", "discount"]);
    monthlyInstallment = _getDetailNumber([
      "القسط الشهرى",
      "monthly_installment",
    ]);

    netBill = _getDetailNumber(["صافي الكمبيالة", "net_promissory_note"]);
    months = _getDetailNumber(["المدة بالاشهر", "duration_months"]);
    years = _getDetailNumber(["المدة بالسنوات", "duration_years"]);
    totalProfit = _getDetailNumber(["اجمالى الربح", "total_profit"]);
    monthlyProfit = _getDetailNumber(["الربح الشهرى", "monthly_profit"]);
    annualProfit = _getDetailNumber(["الربح السنوي", "annual_profit"]);
    percentage = _getDetailNumber(["النسبة المئوية", "percentage"]);
    totalPaid = _getDetailNumber(["إجمالي المدفوع", "total_paid"]);
    totalRemaining = _getDetailNumber(["إجمالي المتبقي", "total_remaining"]);
    totalDue = _getDetailNumber(["إجمالي المستحق", "total_due"]);

    discountController.text = discount.toString();
    promissoryNoteAmountController.text = billAmount.toString();

    // تهيئة متحكمات السيارات
    for (var c in carTypeControllers) c.dispose();
    for (var c in modelControllers) c.dispose();
    for (var c in specsControllers) c.dispose();
    for (var c in ownerControllers) c.dispose();
    for (var c in quantityControllers) c.dispose();
    for (var c in priceControllers) c.dispose();

    carTypeControllers.clear();
    modelControllers.clear();
    specsControllers.clear();
    ownerControllers.clear();
    quantityControllers.clear();
    priceControllers.clear();
    totalCarsAmount = 0;

    for (var car in widget.cars) {
      carTypeControllers.add(
        TextEditingController(text: car['type']?.toString() ?? ''),
      );
      modelControllers.add(
        TextEditingController(text: car['model']?.toString() ?? ''),
      );
      specsControllers.add(
        TextEditingController(text: car['specifications']?.toString() ?? ''),
      );
      ownerControllers.add(
        TextEditingController(text: car['owner']?.toString() ?? ''),
      );
      final qty =
          int.tryParse(_parseNumber(car['quantity']).toStringAsFixed(0)) ?? 0;
      final price = _parseNumber(car['price']);
      quantityControllers.add(TextEditingController(text: qty.toString()));
      priceControllers.add(TextEditingController(text: price.toString()));
      totalCarsAmount += qty * price;
    }

    if (netBill == 0 && billAmount > 0) {
      _recalculateBill();
    }

    // حساب تاريخ الانتهاء لو موجود تاريخ السند
    if (bondDateController.text.isNotEmpty) {
      _updateBondExpiryDate();
    }
  }

  // ✅ دالة تحديث الواجهة عند تغيير تاريخ السند (لإظهار/إخفاء زر المسح)
  void _onBondDateChanged() {
    if (mounted) setState(() {});
  }

  // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
  void _updateBondExpiryDate() {
    final dateText = bondDateController.text.trim();
    if (dateText.isEmpty) {
      if (mounted) {
        setState(() => bondExpiryDateController.text = '');
      }
      return;
    }

    try {
      final startDate = DateTime.parse(dateText);
      final expiryDate = DateTime(
        startDate.year + 4,
        startDate.month,
        startDate.day,
      );
      if (mounted) {
        setState(() {
          bondExpiryDateController.text = DateFormat(
            'yyyy-MM-dd',
          ).format(expiryDate);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => bondExpiryDateController.text = '');
      }
    }
  }

  @override
  void dispose() {
    bondDateController.removeListener(_onBondDateChanged);
    customerNameController.dispose();
    notesController.dispose();
    idNumberController.dispose();
    phoneNumberController.dispose();
    guarantorNameController.dispose();
    guarantorRegistryController.dispose();
    guarantorPhoneController.dispose();
    bondDateController.dispose();
    bondExpiryDateController.dispose();
    customerCheckController.dispose();
    customerMortgageController.dispose();
    guarantorBondDateController.dispose();
    guarantorBondExpiryDateController.dispose();
    guarantorCheckController.dispose();
    guarantorMortgageController.dispose();
    discountController.dispose();
    promissoryNoteAmountController.dispose();
    for (var controller in carTypeControllers) controller.dispose();
    for (var controller in modelControllers) controller.dispose();
    for (var controller in specsControllers) controller.dispose();
    for (var controller in ownerControllers) controller.dispose();
    for (var controller in quantityControllers) controller.dispose();
    for (var controller in priceControllers) controller.dispose();
    super.dispose();
  }

  void _toggleEditing() {
    setState(() {
      isEditing = !isEditing;
      if (isEditing) {
        _initializeControllers();
      }
    });
  }

  void _recalculateBill() {
    if (!isEditing) return;

    setState(() {
      billAmount = _parseNumber(promissoryNoteAmountController.text);
      discount = _parseNumber(discountController.text);

      netBill = billAmount - discount;
      totalPaid = isPeriodSystem && !canEditPeriods
          ? _getDetailNumber(['إجمالي المدفوع', 'total_paid'])
          : advancePayment;
      totalRemaining = netBill - totalPaid;
      if (totalRemaining <= 0 || canEditPeriods) totalDue = 0;

      if (isPeriodSystem) {
        months = periods.fold<double>(0, (sum, p) => sum + (p['months'] as num? ?? 0).toDouble());
      } else if (monthlyInstallment > 0) {
        months = (netBill - advancePayment) / monthlyInstallment;
      } else {
        months = 0;
      }
      years = months / 12;

      totalProfit = netBill - totalCarsAmount;
      monthlyProfit = months > 0 ? totalProfit / months : 0;
      annualProfit = monthlyProfit * 12;

      final denominator = totalCarsAmount - advancePayment;
      percentage = denominator > 0 ? (annualProfit * 100) / denominator : 0;
    });
  }

  String formatNumber(dynamic value) {
    try {
      final number = _parseNumber(value);
      return NumberFormat('#,###', 'ar').format(number);
    } catch (_) {
      return '0';
    }
  }

  String formatNumber2(dynamic value, {int fraction = 2}) {
    try {
      final number = _parseNumber(value);
      final pattern = fraction == 0 ? '#,###' : '#,##0.${'0' * fraction}';
      return NumberFormat(pattern, 'ar').format(number);
    } catch (_) {
      return '0';
    }
  }

  Future<void> _saveChanges() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      _recalculateBill();
      final customerRef = FirebaseFirestore.instance.collection('installments').doc(widget.customerId);
      if (isPeriodSystem) {
        final scheduled = periods.fold<int>(0, (sum, p) =>
            sum + (p['months'] as int? ?? 0) * installmentHalalas(p['amount'] as num? ?? 0));
        if (scheduled != installmentHalalas(netBill - advancePayment)) {
          throw StateError('مجموع الفترات لا يساوي صافي الكمبيالة بعد المقدم');
        }
      }
      if (periodsChanged) {
        final fresh = (await customerRef.get()).data();
        if (fresh == null || installmentHalalas(fresh['total_paid'] as num? ?? 0) !=
            installmentHalalas(fresh['advance_payment'] as num? ?? 0)) {
          throw StateError('الفترات غير قابلة للتعديل لأن العميل يحتوي على سداد');
        }
      }

      // تحديث بيانات العميل + الحقول الجديدة
      await FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId)
          .update({
            "customer_name": customerNameController.text,
            "notes": notesController.text,
            "search": idNumberController.text,
            "id_number": idNumberController.text,
            // ✅ الحقول الجديدة
            "phone_number": phoneNumberController.text,
            "guarantor_name": guarantorNameController.text,
            "guarantor_registry": guarantorRegistryController.text,
            "guarantor_phone": guarantorPhoneController.text,
            "bond_date": bondDateController.text,
            "bond_expiry_date": bondExpiryDateController.text,
            "customer_check": customerCheckController.text,
            "customer_mortgage": customerMortgageController.text,
            "guarantor_bond_date": guarantorBondDateController.text,
            "guarantor_bond_expiry_date": guarantorBondExpiryDateController.text,
            "guarantor_check": guarantorCheckController.text,
            "guarantor_mortgage": guarantorMortgageController.text,
          });

      // تحديث بيانات السيارات
      List<Map<String, dynamic>> updatedCars = [];
      for (int i = 0; i < widget.cars.length; i++) {
        final qty = int.tryParse(quantityControllers[i].text) ?? 0;
        final price = double.tryParse(priceControllers[i].text) ?? 0.0;
        updatedCars.add({
          'type': carTypeControllers[i].text,
          'model': modelControllers[i].text,
          'specifications': specsControllers[i].text,
          'owner': ownerControllers[i].text,
          'quantity': qty,
          'price': price,
          'total': qty * price,
        });
      }

      totalCarsAmount = updatedCars.fold<double>(
        0.0,
        (sum, car) => sum + (car['total'] ?? 0.0),
      );

      await FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId)
          .update({"cars": updatedCars, "total_cars_amount": totalCarsAmount});

      // تحديث الحقول المحسوبة
      await FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId)
          .update({
            "promissory_note_amount": billAmount,
            "discount": discount,
            "net_promissory_note": netBill,
            "monthly_profit": monthlyProfit,
            "annual_profit": annualProfit,
            "percentage": percentage,
            "total_profit": totalProfit,
            "duration_months": months,
            "duration_years": years,
            "total_paid": totalPaid,
            "total_remaining": totalRemaining,
            "total_due": totalRemaining <= 0 ? 0.0 : totalDue,
            "advance_payment": advancePayment,
            "monthly_installment": monthlyInstallment,
          });

      if (periodsChanged) {
        final due = DateTime.tryParse(widget.carDetails['تاريخ الاستحقاق']?.toString() ?? '');
        if (due == null) throw StateError('تاريخ الاستحقاق غير صالح');
        final payments = buildPeriodPayments(
          periods: periods, firstMonth: due, advance: advancePayment,
          netBill: netBill, totalProfit: totalProfit,
        );
        final old = await customerRef.collection('payments').get();
        final batch = FirebaseFirestore.instance.batch();
        final ids = payments.map((p) => 'month_${p['month_number']}').toSet();
        for (final doc in old.docs) {
          if (!ids.contains(doc.id)) batch.delete(doc.reference);
        }
        for (final p in payments) {
          batch.set(customerRef.collection('payments').doc('month_${p['month_number']}'), p);
        }
        batch.update(customerRef, {
          'payment_periods': periods,
          'profit_ratio': netBill == 0 ? 0 : totalProfit / netBill,
          'last_update': FieldValue.serverTimestamp(),
        });
        await batch.commit();
      }
      setState(() {
        isSaving = false;
        isEditing = false;
        showSuccessDialog = true;
      });

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
      });
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
      );
    }
  }

  // ✅ اختيار تاريخ من الـ DatePicker
  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
      // لو الحقل هو تاريخ السند، حدّث تاريخ الانتهاء
      if (identical(controller, bondDateController)) {
        _updateBondExpiryDate();
      } else if (identical(controller, guarantorBondDateController)) {
        final expiryDate = DateTime(picked.year + 4, picked.month, picked.day);
        guarantorBondExpiryDateController.text =
            DateFormat('yyyy-MM-dd').format(expiryDate);
      }
    }
  }

  // ✅ حقل تاريخ قابل للتعديل (مع date picker + زر مسح)
  Widget _buildDateFieldRow(
    String label,
    TextEditingController controller, {
    bool isReadOnly = false,
  }) {
    // تحديد ما إذا كان الحقل يحتوي على قيمة (لعرض زر المسح)
    final bool hasValue = controller.text.trim().isNotEmpty;
    final bool canClear = isEditing && !isReadOnly && hasValue;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: controller,
              enabled: isEditing && !isReadOnly,
              readOnly: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                filled: isReadOnly,
                fillColor: isReadOnly ? Colors.grey[200] : null,
                hintText: (isEditing && !isReadOnly) ? 'اختر تاريخ' : null,
                hintStyle: const TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.grey,
                ),
                // ✅ زر المسح (X) عند وجود قيمة
                prefixIcon:
                    canClear
                        ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: Colors.red,
                            size: 20,
                          ),
                          tooltip: 'مسح التاريخ',
                          onPressed: () {
                            setState(() {
                              controller.clear();
                              // لو الحقل هو تاريخ السند، امسح تاريخ الانتهاء كمان
                              if (identical(controller, bondDateController)) {
                                bondExpiryDateController.clear();
                              } else if (identical(
                                controller,
                                guarantorBondDateController,
                              )) {
                                guarantorBondExpiryDateController.clear();
                              }
                            });
                          },
                        )
                        : null,
                // ✅ زر اختيار التاريخ
                suffixIcon:
                    (isEditing && !isReadOnly)
                        ? IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () => _selectDate(context, controller),
                        )
                        : null,
              ),
              style:
                  isReadOnly
                      ? const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      )
                      : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تفاصيل القسط',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 25,
            color: Colors.yellow,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // ✅ بطاقة معلومات العميل (اسم + هوية + جوال)
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        const Text(
                          "معلومات العميل",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildEditableRow("اسم العميل", customerNameController),
                        _buildEditableRow("رقم الهوية", idNumberController),
                        _buildEditableRow("رقم الجوال", phoneNumberController),
                        _buildDateFieldRow("تاريخ السند", bondDateController),
                        _buildDateFieldRow("تاريخ انتهاء السند", bondExpiryDateController, isReadOnly: true),
                        _buildEditableRow("شيك", customerCheckController),
                        _buildEditableRow("رهن", customerMortgageController),
                      ],
                    ),
                  ),
                ),

                // ✅ بطاقة بيانات الكفيل
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        const Text(
                          "بيانات الكفيل",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildEditableRow(
                          "اسم الكفيل",
                          guarantorNameController,
                        ),
                        _buildEditableRow(
                          "رقم السجل",
                          guarantorRegistryController,
                        ),
                        _buildEditableRow(
                          "رقم جوال الكفيل",
                          guarantorPhoneController,
                        ),
                        _buildDateFieldRow("تاريخ السند (الكفيل)", guarantorBondDateController),
                        _buildDateFieldRow("تاريخ انتهاء السند (الكفيل)", guarantorBondExpiryDateController, isReadOnly: true),
                        _buildEditableRow("شيك", guarantorCheckController),
                        _buildEditableRow("رهن", guarantorMortgageController),
                      ],
                    ),
                  ),
                ),

                // قسم السيارات
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        const Center(
                          child: Text(
                            "تفاصيل السيارات",
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._buildCarsTable(),
                      ],
                    ),
                  ),
                ),

                if (isPeriodSystem) _periodCard(),
                // جدول تفاصيل الكمبيالة
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        const Text(
                          "تفاصيل الكمبيالة",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildBillDetailsTable(),
                      ],
                    ),
                  ),
                ),

                // ✅ بطاقة الملاحظات + تاريخ السند
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        const Text(
                          "الملاحظات والتواريخ",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildEditableRow("الملاحظات", notesController),
                      ],
                    ),
                  ),
                ),

                if (isEditing)
                  Padding(
                    padding: const EdgeInsets.only(top: 20.0, bottom: 80.0),
                    child: ElevatedButton(
                      onPressed: _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isSaving ? 'جاري الحفظ...' : 'حفظ التعديلات',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isSaving)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          if (showSuccessDialog)
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 70),
                    SizedBox(height: 20),
                    Text(
                      'تم حفظ التعديلات بنجاح!',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'جاري التوجيه إلى صفحة العميل مرة اخرى...',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildCarsTable() {
    List<Widget> widgets = [];
    for (int i = 0; i < widget.cars.length; i++) {
      widgets.add(
        Table(
          border: TableBorder.all(color: Colors.grey),
          columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(3)},
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.grey[200]),
              children: [
                _buildTableCell("نوع السيارة", isHeader: true),
                isEditing
                    ? _buildEditableTableCell(carTypeControllers[i])
                    : _buildTableCell(
                      widget.cars[i]['type']?.toString() ?? '-',
                    ),
              ],
            ),
            TableRow(
              children: [
                _buildTableCell("الموديل", isHeader: true),
                isEditing
                    ? _buildEditableTableCell(modelControllers[i])
                    : _buildTableCell(
                      widget.cars[i]['model']?.toString() ?? '-',
                    ),
              ],
            ),
            TableRow(
              children: [
                _buildTableCell("المواصفات", isHeader: true),
                _buildTableCell(
                  widget.cars[i]['specifications']?.toString() ?? '-',
                ),
              ],
            ),
            TableRow(
              children: [
                _buildTableCell("العدد", isHeader: true),
                _buildTableCell(widget.cars[i]['quantity']?.toString() ?? '0'),
              ],
            ),
            TableRow(
              children: [
                _buildTableCell("سعر السيارة", isHeader: true),
                _buildTableCell(formatNumber(widget.cars[i]['price'] ?? 0)),
              ],
            ),
            TableRow(
              children: [
                _buildTableCell("الإجمالي", isHeader: true),
                _buildTableCell(
                  formatNumber(
                    (int.tryParse(
                              widget.cars[i]['quantity']?.toString() ?? '0',
                            ) ??
                            0) *
                        (double.tryParse(
                              widget.cars[i]['price']?.toString() ?? '0',
                            ) ??
                            0.0),
                  ),
                ),
              ],
            ),
            TableRow(
              children: [
                _buildTableCell("المالك", isHeader: true),
                isEditing
                    ? _buildEditableTableCell(ownerControllers[i])
                    : _buildTableCell(
                      widget.cars[i]['owner']?.toString() ?? '-',
                    ),
              ],
            ),
            const TableRow(children: [SizedBox.shrink(), SizedBox.shrink()]),
          ],
        ),
      );
    }
    return widgets;
  }

  Widget _buildEditableTableCell(TextEditingController controller) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
          ),
        ),
      ),
    );
  }

  Widget _buildEditableRow(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: controller,
              enabled: isEditing,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: isHeader ? 14 : 16,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
            color: isHeader ? Colors.blue.shade800 : Colors.black,
          ),
        ),
      ),
    );
  }

  TableCell _buildEditableFieldCell(String key) {
    TextEditingController? controller;
    if (key == "الخصم") {
      controller = discountController;
    } else if (key == "مبلغ الكمبيالة") {
      controller = promissoryNoteAmountController;
    }

    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6.0),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 4.0,
            ),
            filled: true,
            fillColor: Colors.yellow[50],
          ),
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildBillDetailsTable() {
    final Map<String, dynamic> computed = {
      "رقم الكمبيالة": _getDetailString([
        "رقم الكمبيالة",
        "promissory_note_number",
      ]),
      "تاريخ الكمبيالة": _getDetailString([
        "تاريخ الكمبيالة",
        "promissory_note_date",
      ]),
      "تاريخ الاستحقاق": _getDetailString(["تاريخ الاستحقاق", "due_date"]),
      "إجمالي السيارات": formatNumber2(totalCarsAmount, fraction: 0),
      "مبلغ الكمبيالة": billAmount,
      "المقدم": formatNumber2(advancePayment, fraction: 0),
      "الخصم": discount,
      "صافي الكمبيالة": formatNumber2(netBill, fraction: 0),
      "القسط الشهرى": formatNumber2(monthlyInstallment, fraction: 0),
      "المدة بالاشهر": formatNumber2(months, fraction: 2),
      "المدة بالسنوات": formatNumber2(years, fraction: 2),
      "إجمالي المدفوع": formatNumber2(totalPaid, fraction: 0),
      "إجمالي المتبقي": formatNumber2(totalRemaining, fraction: 0),
      "إجمالي المستحق": formatNumber2(totalDue, fraction: 0),
      "الربح الشهرى": formatNumber2(monthlyProfit, fraction: 0),
      "الربح السنوي": formatNumber2(annualProfit, fraction: 0),
      "النسبة المئوية": formatNumber2(percentage, fraction: 4),
      "اجمالى الربح": formatNumber2(totalProfit, fraction: 0),
    };

    final entries = computed.entries.toList();
    final rowCount = (entries.length / 5).ceil();
    List<TableRow> rows = [];

    for (int i = 0; i < rowCount; i++) {
      final startIdx = i * 5;
      rows.add(
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade200),
          children: List.generate(5, (col) {
            final idx = startIdx + col;
            return idx < entries.length
                ? _buildTableCell(entries[idx].key, isHeader: true)
                : _buildTableCell('', isHeader: true);
          }),
        ),
      );
      rows.add(
        TableRow(
          children: List.generate(5, (col) {
            final idx = startIdx + col;
            if (idx >= entries.length) return _buildTableCell('');

            final key = entries[idx].key;
            final value = entries[idx].value;

            if ((key == "الخصم" || key == "مبلغ الكمبيالة") && isEditing) {
              return _buildEditableFieldCell(key);
            }

            if (key == "إجمالي المستحق") {
              return _buildDueAmountCell(value.toString());
            }

            final displayValue =
                key == "رقم الكمبيالة"
                    ? (value?.toString() ?? '-')
                        .replaceAll(',', '')
                        .replaceAll('٬', '')
                        .replaceAll('،', '')
                    : value is num
                        ? formatNumber2(
                          value,
                          fraction: key == "النسبة المئوية" ? 4 : 0,
                        )
                        : value.toString();
            return _buildTableCell(displayValue);
          }),
        ),
      );
    }

    return Table(
      border: TableBorder.all(color: Colors.black54),
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: rows,
    );
  }

  TableCell _buildDueAmountCell(String text) {
    final value = _parseNumber(text);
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
        padding: const EdgeInsets.all(8.0),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 16,
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
