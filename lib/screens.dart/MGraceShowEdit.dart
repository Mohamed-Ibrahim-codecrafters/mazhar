import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MGraceShowEdit extends StatefulWidget {
  final String customerId;
  final Map<String, dynamic> carDetails;
  final VoidCallback moveToExpired;

  const MGraceShowEdit({
    super.key,
    required this.customerId,
    required this.carDetails,
    required this.moveToExpired,
  });

  @override
  _MGraceShowEditState createState() => _MGraceShowEditState();
}

class _MGraceShowEditState extends State<MGraceShowEdit> {
  // ✅ controllers بتهيأ فوراً
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController carTypeController = TextEditingController();
  final TextEditingController modelController = TextEditingController();
  final TextEditingController specificationsController =
      TextEditingController();
  final TextEditingController ownerController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController idNumberController = TextEditingController();

  // ✅ حقول إضافية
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

  // ✅ جديد: ملاحظة النقل
  final TextEditingController transferNoteController = TextEditingController();

  // Controllers للحقول القابلة للتعديل في الجدول
  final TextEditingController discountController = TextEditingController();
  final TextEditingController promissoryNoteAmountController =
      TextEditingController();

  bool isEditing = false;
  bool isSaving = false;
  bool showSuccessDialog = false;

  Map<String, dynamic> calculatedValues = {};

  // ✅ قائمة الحقول المطلوبة بالترتيب
  final List<Map<String, String>> _tableFields = [
    {"label": "نوع السيارة", "keys": "car_type,نوع السيارة"},
    {"label": "الموديل", "keys": "model,الموديل"},
    {"label": "المواصفات", "keys": "specifications,المواصفات"},
    {"label": "العدد", "keys": "count,العدد,quantity"},
    {"label": "سعر السيارة", "keys": "car_price,سعر السيارة"},
    {
      "label": "اجمالى المبلغ",
      "keys": "total_amount,المبلغ الاجمالى,اجمالى المبلغ",
    },
    {"label": "المالك", "keys": "owner,المالك"},
    {"label": "رقم الكمبيالة", "keys": "promissory_note_number,رقم الكمبيالة"},
    {
      "label": "تاريخ الكمبيالة",
      "keys": "promissory_note_date,تاريخ الكمبيالة",
    },
    {"label": "تاريخ الاستحقاق", "keys": "due_date,تاريخ الاستحقاق"},
    {
      "label": "مبلغ الكمبيالة",
      "keys": "promissory_note_amount,مبلغ الكمبيالة",
    },
    {"label": "المقدم", "keys": "down_payment,المقدم,advance_payment"},
    {"label": "الخصم", "keys": "discount,الخصم"},
    {
      "label": "صافى الكمبيالة",
      "keys": "net_promissory_note,صافي الكمبيالة,صافى الكمبيالة",
    },
    {"label": "عدد الدفعات", "keys": "number_of_payments,عدد الدفعات"},
    {
      "label": "المدة بالاشهر",
      "keys": "duration_months,عدد الاشهر,المدة بالاشهر",
    },
    {"label": "المدة بالسنوات", "keys": "duration_years,المدة بالسنوات"},
    {
      "label": "اجمالى المدفوع",
      "keys": "total_paid,إجمالي المدفوع,اجمالى المدفوع",
    },
    {
      "label": "اجمالى المتبقى",
      "keys": "total_remaining,إجمالي المتبقي,اجمالى المتبقى",
    },
    {
      "label": "اجمالى المستحق",
      "keys": "total_due,إجمالي المستحق,اجمالى المستحق",
    },
    {"label": "الربح الشهرى", "keys": "monthly_profit,الربح الشهرى"},
    {
      "label": "الربح السنوى",
      "keys": "annual_profit,الربح السنوي,الربح السنوى",
    },
    {"label": "النسبة المئوية", "keys": "percentage,النسبة المئوية"},
    {"label": "اجمالى الربح", "keys": "total_profit,اجمالى الربح,إجمالي الربح"},
  ];

  @override
  void initState() {
    super.initState();

    // ✅ الـ listeners مرة واحدة
    bondDateController.addListener(_updateBondExpiryDate);
    discountController.addListener(_recalculate);
    promissoryNoteAmountController.addListener(_recalculate);

    _initializeControllers();
    _initializeCalculatedValues();
  }

  String _formatModel(dynamic value) {
    if (value == null) return '-';
    try {
      if (value is int) return value.toString();
      if (value is double) return value.toInt().toString();
      if (value is String) {
        final trimmed = value.trim();
        final number = double.tryParse(trimmed);
        if (number != null) return number.toInt().toString();
        return trimmed;
      }
      if (value is Timestamp) {
        return DateFormat('yyyy-MM-dd').format(value.toDate());
      }
      return value.toString();
    } catch (e) {
      return value.toString();
    }
  }

  void _initializeControllers() {
    customerNameController.text =
        widget.carDetails["customer_name"] ?? "غير معروف";
    carTypeController.text =
        widget.carDetails["نوع السيارة"] ?? widget.carDetails["car_type"] ?? "";
    modelController.text =
        widget.carDetails["الموديل"] ?? widget.carDetails["model"] ?? "";
    specificationsController.text =
        widget.carDetails["المواصفات"] ??
        widget.carDetails["specifications"] ??
        "";
    ownerController.text =
        widget.carDetails["المالك"] ?? widget.carDetails["owner"] ?? "";
    notesController.text =
        widget.carDetails["الملاحظات"] ?? widget.carDetails["notes"] ?? "";
    idNumberController.text =
        widget.carDetails["رقم الهوية"] ??
        widget.carDetails["id_number"] ??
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

    transferNoteController.text =
        widget.carDetails["transfer_note"]?.toString() ?? "";

    discountController.text =
        _parseNumber(
          widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
        ).toString();
    promissoryNoteAmountController.text =
        _parseNumber(
          widget.carDetails["promissory_note_amount"] ??
              widget.carDetails["مبلغ الكمبيالة"] ??
              0,
        ).toString();

    if (bondDateController.text.isNotEmpty) {
      _updateBondExpiryDate();
    }
  }

  void _updateBondExpiryDate() {
    final dateText = bondDateController.text.trim();
    if (dateText.isEmpty) {
      if (mounted) setState(() => bondExpiryDateController.text = '');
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
      if (mounted) setState(() => bondExpiryDateController.text = '');
    }
  }

  void _initializeCalculatedValues() {
    calculatedValues = Map<String, dynamic>.from(widget.carDetails);

    if (calculatedValues["total_due"] == null &&
        calculatedValues["إجمالي المستحق"] == null) {
      double netBill = _parseNumber(
        calculatedValues["net_promissory_note"] ??
            calculatedValues["صافي الكمبيالة"] ??
            0,
      );
      double totalPaid = _parseNumber(
        calculatedValues["total_paid"] ??
            calculatedValues["إجمالي المدفوع"] ??
            0,
      );
      double totalDue = netBill - totalPaid;
      calculatedValues["total_due"] = totalDue;
      calculatedValues["إجمالي المستحق"] = totalDue;
    }
  }

  @override
  void dispose() {
    customerNameController.dispose();
    carTypeController.dispose();
    modelController.dispose();
    specificationsController.dispose();
    ownerController.dispose();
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
    transferNoteController.dispose();
    discountController.dispose();
    promissoryNoteAmountController.dispose();
    super.dispose();
  }

  double _getBaseValue(List<String> keys) {
    for (final key in keys) {
      if (widget.carDetails.containsKey(key)) {
        return _parseNumber(widget.carDetails[key]);
      }
    }
    return 0;
  }

  void _recalculate() {
    if (!isEditing) return;

    setState(() {
      double discount = _parseNumber(discountController.text);
      double promissoryNoteAmount = _parseNumber(
        promissoryNoteAmountController.text,
      );

      double totalAmount = _getBaseValue([
        "total_amount",
        "المبلغ الاجمالى",
        "totalAmount",
        "المبلغ الإجمالي",
        "اجمالى المبلغ",
      ]);
      double months = _getBaseValue([
        "duration_months",
        "عدد الاشهر",
        "عدد الأشهر",
        "durationMonths",
        "المدة بالاشهر",
      ]);
      double totalPaid = _getBaseValue([
        "total_paid",
        "إجمالي المدفوع",
        "totalPaid",
        "اجمالى المدفوع",
      ]);

      double netPromissoryNote = promissoryNoteAmount - discount;
      double totalRemaining = netPromissoryNote - totalPaid;

      calculatedValues["discount"] = discount;
      calculatedValues["الخصم"] = discount;
      calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
      calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
      calculatedValues["net_promissory_note"] = netPromissoryNote;
      calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
      calculatedValues["total_remaining"] = totalRemaining;
      calculatedValues["إجمالي المتبقي"] = totalRemaining;
      calculatedValues["total_due"] = totalRemaining;
      calculatedValues["إجمالي المستحق"] = totalRemaining;

      if (totalAmount == 0 && months == 0) return;

      double totalProfit = netPromissoryNote - totalAmount;
      double monthlyProfit = months > 0 ? totalProfit / months : 0;
      double annualProfit = monthlyProfit * 12;
      double percentage =
          totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;

      calculatedValues["total_profit"] = totalProfit;
      calculatedValues["اجمالى الربح"] = totalProfit;
      calculatedValues["monthly_profit"] = monthlyProfit;
      calculatedValues["الربح الشهرى"] = monthlyProfit;
      calculatedValues["annual_profit"] = annualProfit;
      calculatedValues["الربح السنوي"] = annualProfit;
      calculatedValues["percentage"] = percentage;
      calculatedValues["النسبة المئوية"] = percentage;
    });
  }

  void _toggleEditing() {
    setState(() {
      isEditing = !isEditing;
    });
  }

  Future<void> _saveChanges() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      Map<String, dynamic> updateData = {
        "customer_name": customerNameController.text,
        "car_type": carTypeController.text,
        "model": modelController.text,
        "specifications": specificationsController.text,
        "owner": ownerController.text,
        "notes": notesController.text,
        "search": idNumberController.text,
        "id_number": idNumberController.text,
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
        "transfer_note": transferNoteController.text,
        "last_update": FieldValue.serverTimestamp(),
      };

      final calculatedKeys = [
        "discount",
        "promissory_note_amount",
        "net_promissory_note",
        "total_profit",
        "monthly_profit",
        "annual_profit",
        "percentage",
        "total_remaining",
        "total_due",
      ];
      for (final key in calculatedKeys) {
        final value = calculatedValues[key];
        if (value != null) {
          updateData[key] = value;
        }
      }

      await FirebaseFirestore.instance
          .collection("m_grace_periods")
          .doc(widget.customerId)
          .update(updateData);

      // ✅ تحديث carDetails محلياً
      setState(() {
        widget.carDetails["customer_name"] = customerNameController.text;
        widget.carDetails["phone_number"] = phoneNumberController.text;
        widget.carDetails["guarantor_name"] = guarantorNameController.text;
        widget.carDetails["guarantor_registry"] =
            guarantorRegistryController.text;
        widget.carDetails["guarantor_phone"] = guarantorPhoneController.text;
        widget.carDetails["bond_date"] = bondDateController.text;
        widget.carDetails["bond_expiry_date"] = bondExpiryDateController.text;
        widget.carDetails["customer_check"] = customerCheckController.text;
        widget.carDetails["customer_mortgage"] = customerMortgageController.text;
        widget.carDetails["guarantor_bond_date"] = guarantorBondDateController.text;
        widget.carDetails["guarantor_bond_expiry_date"] = guarantorBondExpiryDateController.text;
        widget.carDetails["guarantor_check"] = guarantorCheckController.text;
        widget.carDetails["guarantor_mortgage"] = guarantorMortgageController.text;
        widget.carDetails["transfer_note"] = transferNoteController.text;

        isSaving = false;
        isEditing = false;
        showSuccessDialog = true;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
      });
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
      );
    }
  }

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
    final b = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      if (arabicIndic.containsKey(ch)) {
        b.write(arabicIndic[ch]);
      } else if (easternArabicIndic.containsKey(ch)) {
        b.write(easternArabicIndic[ch]);
      } else {
        b.write(ch);
      }
    }
    return b.toString();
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

  String formatNumber(dynamic value) {
    try {
      final number = _parseNumber(value);
      return NumberFormat('#,###', 'ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  String _formatDisplay(dynamic value) {
    if (value == null) return '-';
    if (value is Timestamp)
      return DateFormat('yyyy-MM-dd').format(value.toDate());
    if (value is DateTime) return DateFormat('yyyy-MM-dd').format(value);

    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty &&
          (trimmed.contains('-') || trimmed.contains('/'))) {
        try {
          DateTime? parsed;
          try {
            parsed = DateFormat('yyyy-MM-dd').parse(trimmed);
          } catch (_) {
            try {
              parsed = DateFormat('dd/MM/yyyy').parse(trimmed);
            } catch (_) {
              try {
                parsed = DateFormat('dd-MM-yyyy').parse(trimmed);
              } catch (_) {
                parsed = null;
              }
            }
          }
          if (parsed != null) return DateFormat('yyyy-MM-dd').format(parsed);
        } catch (_) {}
      }

      final hasDigit = RegExp(r'[0-9٠-٩۰-۹]').hasMatch(value);
      if (hasDigit) {
        final parsedNumber = _parseNumber(value);
        if (parsedNumber > 0 || value.contains('.')) {
          return formatNumber(parsedNumber);
        }
      }
      return value;
    }

    if (value is num) return formatNumber(value);

    final s = value.toString();
    if (s.length > 50) return s.substring(0, 50) + '...';
    return s;
  }

  bool _isEditableInTable(String key) {
    final editableKeys = [
      'الخصم',
      'discount',
      'مبلغ الكمبيالة',
      'promissory_note_amount',
    ];
    return editableKeys.contains(key);
  }

  TextEditingController? _getControllerForKey(String key) {
    switch (key) {
      case 'الخصم':
      case 'discount':
        return discountController;
      case 'مبلغ الكمبيالة':
      case 'promissory_note_amount':
        return promissoryNoteAmountController;
      default:
        return null;
    }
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
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
      if (identical(controller, bondDateController)) {
        _updateBondExpiryDate();
      } else if (identical(controller, guarantorBondDateController)) {
        final expiryDate = DateTime(picked.year + 4, picked.month, picked.day);
        guarantorBondExpiryDateController.text =
            DateFormat('yyyy-MM-dd').format(expiryDate);
      }
    }
  }

  Widget _buildDateFieldRow(
    String label,
    TextEditingController controller, {
    bool isReadOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 14,
                fontWeight: FontWeight.bold,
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
                prefixIcon:
                    (isEditing && !isReadOnly && controller.text.isNotEmpty)
                        ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.red),
                          tooltip: 'مسح التاريخ',
                          onPressed: () {
                            setState(() {
                              controller.clear();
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

  Widget _buildTransferNoteRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                SizedBox(width: 4),
                Text(
                  "ملاحظة النقل",
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: transferNoteController,
              enabled: isEditing,
              maxLines: null,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Colors.red, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Colors.red, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.red[50],
              ),
            ),
          ),
        ],
      ),
    );
  }

  dynamic _getTableValue(String keysString) {
    final keys = keysString.split(',');
    for (final key in keys) {
      if (calculatedValues.containsKey(key) && calculatedValues[key] != null) {
        return calculatedValues[key];
      }
    }
    for (final key in keys) {
      if (widget.carDetails.containsKey(key) &&
          widget.carDetails[key] != null) {
        return widget.carDetails[key];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, dynamic>> entries =
        _tableFields.map((field) {
          return MapEntry(field["label"]!, _getTableValue(field["keys"]!));
        }).toList();

    final rowCount = (entries.length / 5).ceil();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'تفاصيل المهلة المتعثرة',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 30,
            color: Colors.yellow,
          ),
        ),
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
                        _buildEditableRow("شيك", customerCheckController),
                        _buildEditableRow("رهن", customerMortgageController),
                      ],
                    ),
                  ),
                ),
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
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        const Text(
                          "تفاصيل السيارة",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildEditableRow("نوع السيارة", carTypeController),
                        _buildEditableRow("الموديل", modelController),
                        _buildEditableRow(
                          "المواصفات",
                          specificationsController,
                        ),
                        _buildEditableRow("المالك", ownerController),
                      ],
                    ),
                  ),
                ),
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
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Table(
                          border: TableBorder.all(
                            color: const Color.fromARGB(255, 0, 0, 0),
                          ),
                          columnWidths: const {
                            0: FlexColumnWidth(1),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(1),
                            3: FlexColumnWidth(1),
                            4: FlexColumnWidth(1),
                          },
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: _buildTableRows(entries, rowCount),
                        ),
                      ],
                    ),
                  ),
                ),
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
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildEditableRow("الملاحظات", notesController),
                        _buildTransferNoteRow(),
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
                          fontSize: 14,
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
                  boxShadow: const [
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
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'جاري التوجيه إلى صفحة العميل مرة اخرى...',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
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
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 14,
                fontWeight: FontWeight.bold,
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

  List<TableRow> _buildTableRows(
    List<MapEntry<String, dynamic>> entries,
    int rowCount,
  ) {
    final rows = <TableRow>[];
    for (int i = 0; i < rowCount; i++) {
      final startIdx = i * 5;
      rows.add(
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade200),
          children: List.generate(5, (col) {
            final idx = startIdx + col;
            return idx < entries.length
                ? _buildHeaderCell(entries[idx].key)
                : _buildHeaderCell('');
          }),
        ),
      );
      rows.add(
        TableRow(
          children: List.generate(5, (col) {
            final idx = startIdx + col;
            if (idx >= entries.length) return _buildValueCell('', '', false);

            final key = entries[idx].key;
            final value = entries[idx].value;
            final isEditable = _isEditableInTable(key) && isEditing;

            if (key == 'الموديل')
              return _buildValueCell(key, _formatModel(value), isEditable);
            if (key == 'اجمالى المستحق')
              return _buildDueValueCell(key, _formatDisplay(value));

            String displayValue;
            if (key == 'رقم الكمبيالة' || key == 'رقم الهوية') {
              displayValue = (value?.toString() ?? '-')
                  .replaceAll(',', '')
                  .replaceAll('٬', '')
                  .replaceAll('،', '');
            } else {
              displayValue = _formatDisplay(value);
            }
            return _buildValueCell(key, displayValue, isEditable);
          }),
        ),
      );
    }
    return rows;
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  TableCell _buildDueValueCell(String key, String text) {
    String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
    double value = double.tryParse(cleanedText) ?? 0;
    Color textColor =
        value > 0 ? Colors.red : (value < 0 ? Colors.green : Colors.black);
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  TableCell _buildValueCell(String key, String text, bool isEditable) {
    if (isEditable) {
      final controller = _getControllerForKey(key);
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
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
