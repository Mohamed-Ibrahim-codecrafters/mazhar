// // // import 'package:flutter/material.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:su_hesapey25/screens.dart/go_grace.dart';

// // // class GraceShowEdit extends StatefulWidget {
// // //   final String customerId;
// // //   final Map<String, dynamic> carDetails;
// // //   final VoidCallback moveToExpired;

// // //   const GraceShowEdit({
// // //     super.key,
// // //     required this.customerId,
// // //     required this.carDetails,
// // //     required this.moveToExpired,
// // //   });

// // //   @override
// // //   _GraceShowEditState createState() => _GraceShowEditState();
// // // }

// // // class _GraceShowEditState extends State<GraceShowEdit> {
// // //   late TextEditingController customerNameController;
// // //   late TextEditingController carTypeController;
// // //   late TextEditingController modelController;
// // //   late TextEditingController specificationsController;
// // //   late TextEditingController ownerController;
// // //   late TextEditingController notesController;
// // //   late TextEditingController idNumberController;

// // //   // Controllers للحقول القابلة للتعديل في الجدول
// // //   late TextEditingController discountController;
// // //   late TextEditingController promissoryNoteAmountController;

// // //   bool isEditing = false;
// // //   bool isSaving = false;
// // //   bool showSuccessDialog = false;

// // //   // متغيرات للحسابات
// // //   Map<String, dynamic> calculatedValues = {};

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _initializeControllers();
// // //     _initializeCalculatedValues();
// // //   }

// // //   // أضف هذه الدالة في نهاية الكلاس _GraceShowEditState
// // //   String _formatModel(dynamic value) {
// // //     if (value == null) return '-';

// // //     try {
// // //       // محاولة تحويل القيمة إلى عدد صحيح
// // //       if (value is int) {
// // //         return value.toString();
// // //       } else if (value is double) {
// // //         // إزالة الأرقام العشرية
// // //         return value.toInt().toString();
// // //       } else if (value is String) {
// // //         final trimmed = value.trim();
// // //         // محاولة تحويل النص إلى عدد
// // //         final number = double.tryParse(trimmed);
// // //         if (number != null) {
// // //           return number.toInt().toString();
// // //         }
// // //         return trimmed;
// // //       } else if (value is Timestamp) {
// // //         return DateFormat('yyyy-MM-dd').format(value.toDate());
// // //       }
// // //       return value.toString();
// // //     } catch (e) {
// // //       return value.toString();
// // //     }
// // //   }

// // //   void _initializeControllers() {
// // //     customerNameController = TextEditingController(
// // //       text: widget.carDetails["customer_name"] ?? "غير معروف",
// // //     );
// // //     carTypeController = TextEditingController(
// // //       text:
// // //           widget.carDetails["نوع السيارة"] ??
// // //           widget.carDetails["car_type"] ??
// // //           "",
// // //     );
// // //     modelController = TextEditingController(
// // //       text: widget.carDetails["الموديل"] ?? widget.carDetails["model"] ?? "",
// // //     );
// // //     specificationsController = TextEditingController(
// // //       text:
// // //           widget.carDetails["المواصفات"] ??
// // //           widget.carDetails["specifications"] ??
// // //           "",
// // //     );
// // //     ownerController = TextEditingController(
// // //       text: widget.carDetails["المالك"] ?? widget.carDetails["owner"] ?? "",
// // //     );
// // //     notesController = TextEditingController(
// // //       text: widget.carDetails["الملاحظات"] ?? widget.carDetails["notes"] ?? "",
// // //     );
// // //     idNumberController = TextEditingController(
// // //       text:
// // //           widget.carDetails["رقم الهوية"] ??
// // //           widget.carDetails["id_number"] ??
// // //           widget.carDetails["search"] ??
// // //           "",
// // //     );

// // //     // تهيئة controllers للحقول القابلة للتعديل
// // //     discountController = TextEditingController(
// // //       text:
// // //           _parseNumber(
// // //             widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
// // //           ).toString(),
// // //     );

// // //     promissoryNoteAmountController = TextEditingController(
// // //       text:
// // //           _parseNumber(
// // //             widget.carDetails["promissory_note_amount"] ??
// // //                 widget.carDetails["مبلغ الكمبيالة"] ??
// // //                 0,
// // //           ).toString(),
// // //     );

// // //     // إضافة listeners لإعادة الحساب
// // //     discountController.addListener(_recalculate);
// // //     promissoryNoteAmountController.addListener(_recalculate);
// // //   }

// // //   void _initializeCalculatedValues() {
// // //     calculatedValues = Map<String, dynamic>.from(widget.carDetails);

// // //     // 🔧 التأكد من وجود total_due وحسابه إذا لم يكن موجوداً (للبيانات القديمة فقط)
// // //     // ملاحظة: لو total_due موجودة في الفايربيس، نستخدمها زي ما هي بدون أي حساب
// // //     if (calculatedValues["total_due"] == null &&
// // //         calculatedValues["إجمالي المستحق"] == null) {
// // //       double netBill = _parseNumber(
// // //         calculatedValues["net_promissory_note"] ??
// // //             calculatedValues["صافي الكمبيالة"] ??
// // //             0,
// // //       );
// // //       double totalPaid = _parseNumber(
// // //         calculatedValues["total_paid"] ??
// // //             calculatedValues["إجمالي المدفوع"] ??
// // //             0,
// // //       );
// // //       double totalDue = netBill - totalPaid;
// // //       calculatedValues["total_due"] = totalDue;
// // //       calculatedValues["إجمالي المستحق"] = totalDue;
// // //     }
// // //   }

// // //   @override
// // //   void dispose() {
// // //     customerNameController.dispose();
// // //     carTypeController.dispose();
// // //     modelController.dispose();
// // //     specificationsController.dispose();
// // //     ownerController.dispose();
// // //     notesController.dispose();
// // //     idNumberController.dispose();
// // //     discountController.dispose();
// // //     promissoryNoteAmountController.dispose();
// // //     super.dispose();
// // //   }

// // //   // إعادة الحساب عند تغيير الخصم أو مبلغ الكمبيالة
// // //   void _recalculate() {
// // //     if (!isEditing) return;

// // //     setState(() {
// // //       double discount = _parseNumber(discountController.text);
// // //       double promissoryNoteAmount = _parseNumber(
// // //         promissoryNoteAmountController.text,
// // //       );

// // //       // قراءة القيم الأساسية
// // //       double totalAmount = _parseNumber(
// // //         calculatedValues["total_amount"] ??
// // //             calculatedValues["المبلغ الاجمالى"] ??
// // //             0,
// // //       );
// // //       double months = _parseNumber(
// // //         calculatedValues["duration_months"] ??
// // //             calculatedValues["عدد الاشهر"] ??
// // //             0,
// // //       );
// // //       double totalPaid = _parseNumber(
// // //         calculatedValues["total_paid"] ??
// // //             calculatedValues["إجمالي المدفوع"] ??
// // //             0,
// // //       );

// // //       // الحسابات
// // //       double netPromissoryNote = promissoryNoteAmount - discount;
// // //       double totalProfit = netPromissoryNote - totalAmount;
// // //       double monthlyProfit = months > 0 ? totalProfit / months : 0;
// // //       double annualProfit = monthlyProfit * 12;
// // //       double percentage =
// // //           totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;
// // //       double totalRemaining = netPromissoryNote - totalPaid;

// // //       // ✅ لا تعيد حساب total_due — استخدم القيمة المحفوظة في الفايربيس
// // //       // لأن total_due بتتحسب في صفحة العميل بناءً على حالة الدفعات المسددة
// // //       // لو مش موجودة (بيانات قديمة)، احسبها كـ fallback
// // //       double totalDue = _parseNumber(
// // //         calculatedValues["total_due"] ??
// // //             calculatedValues["إجمالي المستحق"] ??
// // //             (netPromissoryNote - totalPaid),
// // //       );

// // //       // تحديث القيم المحسوبة
// // //       calculatedValues["discount"] = discount;
// // //       calculatedValues["الخصم"] = discount;
// // //       calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
// // //       calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
// // //       calculatedValues["net_promissory_note"] = netPromissoryNote;
// // //       calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
// // //       calculatedValues["total_profit"] = totalProfit;
// // //       calculatedValues["اجمالى الربح"] = totalProfit;
// // //       calculatedValues["monthly_profit"] = monthlyProfit;
// // //       calculatedValues["الربح الشهرى"] = monthlyProfit;
// // //       calculatedValues["annual_profit"] = annualProfit;
// // //       calculatedValues["الربح السنوي"] = annualProfit;
// // //       calculatedValues["percentage"] = percentage;
// // //       calculatedValues["النسبة المئوية"] = percentage;
// // //       calculatedValues["total_remaining"] = totalRemaining;
// // //       calculatedValues["إجمالي المتبقي"] = totalRemaining;

// // //       // ✅ الحفاظ على total_due كما هي (من الفايربيس أو المحسوبة كـ fallback)
// // //       calculatedValues["total_due"] = totalDue;
// // //       calculatedValues["إجمالي المستحق"] = totalDue;
// // //     });
// // //   }

// // //   // void _initializeCalculatedValues() {
// // //   //   calculatedValues = Map<String, dynamic>.from(widget.carDetails);

// // //   //   // 🔧 التأكد من وجود total_due وحسابه إذا لم يكن موجوداً (للبيانات القديمة)
// // //   //   if (calculatedValues["total_due"] == null) {
// // //   //     double netBill = _parseNumber(
// // //   //       calculatedValues["net_promissory_note"] ??
// // //   //           calculatedValues["صافي الكمبيالة"] ??
// // //   //           0,
// // //   //     );
// // //   //     double totalPaid = _parseNumber(
// // //   //       calculatedValues["total_paid"] ??
// // //   //           calculatedValues["إجمالي المدفوع"] ??
// // //   //           0,
// // //   //     );
// // //   //     double totalDue = netBill - totalPaid;
// // //   //     calculatedValues["total_due"] = totalDue;
// // //   //     calculatedValues["إجمالي المستحق"] = totalDue;
// // //   //   }
// // //   // }

// // //   // @override
// // //   // void dispose() {
// // //   //   customerNameController.dispose();
// // //   //   carTypeController.dispose();
// // //   //   modelController.dispose();
// // //   //   specificationsController.dispose();
// // //   //   ownerController.dispose();
// // //   //   notesController.dispose();
// // //   //   idNumberController.dispose();
// // //   //   discountController.dispose();
// // //   //   promissoryNoteAmountController.dispose();
// // //   //   super.dispose();
// // //   // }

// // //   // // إعادة الحساب عند تغيير الخصم أو مبلغ الكمبيالة
// // //   // void _recalculate() {
// // //   //   if (!isEditing) return;

// // //   //   setState(() {
// // //   //     double discount = _parseNumber(discountController.text);
// // //   //     double promissoryNoteAmount = _parseNumber(
// // //   //       promissoryNoteAmountController.text,
// // //   //     );

// // //   //     // قراءة القيم الأساسية
// // //   //     double totalAmount = _parseNumber(
// // //   //       calculatedValues["total_amount"] ??
// // //   //           calculatedValues["المبلغ الاجمالى"] ??
// // //   //           0,
// // //   //     );
// // //   //     double months = _parseNumber(
// // //   //       calculatedValues["duration_months"] ??
// // //   //           calculatedValues["عدد الاشهر"] ??
// // //   //           0,
// // //   //     );
// // //   //     double totalPaid = _parseNumber(
// // //   //       calculatedValues["total_paid"] ??
// // //   //           calculatedValues["إجمالي المدفوع"] ??
// // //   //           0,
// // //   //     );

// // //   //     // الحسابات
// // //   //     double netPromissoryNote = promissoryNoteAmount - discount;
// // //   //     double totalProfit = netPromissoryNote - totalAmount;
// // //   //     double monthlyProfit = months > 0 ? totalProfit / months : 0;
// // //   //     double annualProfit = monthlyProfit * 12;
// // //   //     double percentage =
// // //   //         totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;
// // //   //     double totalRemaining = netPromissoryNote - totalPaid;

// // //   //     // 🔧 حساب إجمالي المستحق (total_due) بنفس طريقة صفحة العملاء
// // //   //     // total_due = net_promissory_note - total_paid
// // //   //     double totalDue = netPromissoryNote - totalPaid;

// // //   //     // تحديث القيم المحسوبة
// // //   //     calculatedValues["discount"] = discount;
// // //   //     calculatedValues["الخصم"] = discount;
// // //   //     calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
// // //   //     calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
// // //   //     calculatedValues["net_promissory_note"] = netPromissoryNote;
// // //   //     calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
// // //   //     calculatedValues["total_profit"] = totalProfit;
// // //   //     calculatedValues["اجمالى الربح"] = totalProfit;
// // //   //     calculatedValues["monthly_profit"] = monthlyProfit;
// // //   //     calculatedValues["الربح الشهرى"] = monthlyProfit;
// // //   //     calculatedValues["annual_profit"] = annualProfit;
// // //   //     calculatedValues["الربح السنوي"] = annualProfit;
// // //   //     calculatedValues["percentage"] = percentage;
// // //   //     calculatedValues["النسبة المئوية"] = percentage;
// // //   //     calculatedValues["total_remaining"] = totalRemaining;
// // //   //     calculatedValues["إجمالي المتبقي"] = totalRemaining;
// // //   //     calculatedValues["total_due"] = totalDue; // 🔧 إضافة total_due
// // //   //     calculatedValues["إجمالي المستحق"] =
// // //   //         totalDue; // 🔧 إضافة total_due بالعربي
// // //   //   });
// // //   // }

// // //   void _toggleEditing() {
// // //     setState(() {
// // //       isEditing = !isEditing;
// // //       if (isEditing) {
// // //         _initializeControllers();
// // //       }
// // //     });
// // //   }

// // //   Future<void> _saveChanges() async {
// // //     if (isSaving) return;
// // //     setState(() => isSaving = true);

// // //     try {
// // //       // تحديث البيانات الأساسية
// // //       Map<String, dynamic> updateData = {
// // //         "customer_name": customerNameController.text,
// // //         "car_type": carTypeController.text,
// // //         "model": modelController.text,
// // //         "specifications": specificationsController.text,
// // //         "owner": ownerController.text,
// // //         "notes": notesController.text,
// // //         "search": idNumberController.text,
// // //         "id_number": idNumberController.text,
// // //         "last_update": FieldValue.serverTimestamp(),
// // //       };

// // //       // إضافة القيم المحسوبة
// // //       updateData.addAll({
// // //         "discount": calculatedValues["discount"],
// // //         "promissory_note_amount": calculatedValues["promissory_note_amount"],
// // //         "net_promissory_note": calculatedValues["net_promissory_note"],
// // //         "total_profit": calculatedValues["total_profit"],
// // //         "monthly_profit": calculatedValues["monthly_profit"],
// // //         "annual_profit": calculatedValues["annual_profit"],
// // //         "percentage": calculatedValues["percentage"],
// // //         "total_remaining": calculatedValues["total_remaining"],
// // //         "total_due": calculatedValues["total_due"], // 🔧 حفظ total_due
// // //       });

// // //       await FirebaseFirestore.instance
// // //           .collection("grace_periods")
// // //           .doc(widget.customerId)
// // //           .update(updateData);

// // //       setState(() {
// // //         isSaving = false;
// // //         isEditing = false;
// // //         showSuccessDialog = true;
// // //       });

// // //       Future.delayed(const Duration(seconds: 1), () {
// // //         if (mounted) Navigator.of(context, rootNavigator: true).pop();
// // //       });
// // //     } catch (e) {
// // //       setState(() => isSaving = false);
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
// // //       );
// // //     }
// // //   }

// // //   // ========= إصلاح الأرقام العربية والفواصل =========
// // //   String _normalizeDigits(String input) {
// // //     const arabicIndic = {
// // //       '٠': '0',
// // //       '١': '1',
// // //       '٢': '2',
// // //       '٣': '3',
// // //       '٤': '4',
// // //       '٥': '5',
// // //       '٦': '6',
// // //       '٧': '7',
// // //       '٨': '8',
// // //       '٩': '9',
// // //     };
// // //     const easternArabicIndic = {
// // //       '۰': '0',
// // //       '۱': '1',
// // //       '۲': '2',
// // //       '۳': '3',
// // //       '۴': '4',
// // //       '۵': '5',
// // //       '۶': '6',
// // //       '۷': '7',
// // //       '۸': '8',
// // //       '۹': '9',
// // //     };

// // //     final b = StringBuffer();
// // //     for (int i = 0; i < input.length; i++) {
// // //       final ch = input[i];
// // //       if (arabicIndic.containsKey(ch)) {
// // //         b.write(arabicIndic[ch]);
// // //       } else if (easternArabicIndic.containsKey(ch)) {
// // //         b.write(easternArabicIndic[ch]);
// // //       } else {
// // //         b.write(ch);
// // //       }
// // //     }
// // //     return b.toString();
// // //   }

// // //   double _parseNumber(dynamic v) {
// // //     if (v == null) return 0;
// // //     if (v is num) return v.toDouble();
// // //     final s = v.toString().trim();
// // //     if (s.isEmpty) return 0;
// // //     final normalized = _normalizeDigits(s)
// // //         .replaceAll(' ', '')
// // //         .replaceAll('٬', '')
// // //         .replaceAll(',', '')
// // //         .replaceAll('٫', '.');
// // //     final cleaned = normalized.replaceAll(RegExp(r'[^0-9\.\-]'), '');
// // //     return double.tryParse(cleaned) ?? 0;
// // //   }

// // //   String formatNumber(dynamic value) {
// // //     try {
// // //       final number = _parseNumber(value);
// // //       return NumberFormat('#,###', 'ar').format(number);
// // //     } catch (e) {
// // //       return '0';
// // //     }
// // //   }

// // //   String _formatDisplay(dynamic value) {
// // //     if (value == null) return '-';

// // //     if (value is Timestamp) {
// // //       return DateFormat('yyyy-MM-dd').format(value.toDate());
// // //     }

// // //     if (value is DateTime) {
// // //       return DateFormat('yyyy-MM-dd').format(value);
// // //     }

// // //     if (value is String) {
// // //       final trimmed = value.trim();
// // //       if (trimmed.isNotEmpty &&
// // //           (trimmed.contains('-') || trimmed.contains('/'))) {
// // //         try {
// // //           DateTime? parsed;
// // //           try {
// // //             parsed = DateFormat('yyyy-MM-dd').parse(trimmed);
// // //           } catch (_) {
// // //             try {
// // //               parsed = DateFormat('dd/MM/yyyy').parse(trimmed);
// // //             } catch (_) {
// // //               try {
// // //                 parsed = DateFormat('dd-MM-yyyy').parse(trimmed);
// // //               } catch (_) {
// // //                 parsed = null;
// // //               }
// // //             }
// // //           }
// // //           if (parsed != null) {
// // //             return DateFormat('yyyy-MM-dd').format(parsed);
// // //           }
// // //         } catch (_) {}
// // //       }

// // //       final hasDigit = RegExp(r'[0-9٠-٩۰-۹]').hasMatch(value);
// // //       if (hasDigit) {
// // //         final parsedNumber = _parseNumber(value);
// // //         if (parsedNumber > 0 || value.contains('.')) {
// // //           return formatNumber(parsedNumber);
// // //         }
// // //       }
// // //       return value;
// // //     }

// // //     if (value is num) {
// // //       return formatNumber(value);
// // //     }

// // //     final s = value.toString();
// // //     if (s.length > 50) {
// // //       return s.substring(0, 50) + '...';
// // //     }
// // //     return s;
// // //   }

// // //   // تحديد الحقول القابلة للتعديل في الجدول
// // //   bool _isEditableInTable(String key) {
// // //     final editableKeys = [
// // //       'الخصم',
// // //       'discount',
// // //       'مبلغ الكمبيالة',
// // //       'promissory_note_amount',
// // //     ];
// // //     return editableKeys.contains(key);
// // //   }

// // //   // الحصول على controller المناسب للحقل
// // //   TextEditingController? _getControllerForKey(String key) {
// // //     switch (key) {
// // //       case 'الخصم':
// // //       case 'discount':
// // //         return discountController;
// // //       case 'مبلغ الكمبيالة':
// // //       case 'promissory_note_amount':
// // //         return promissoryNoteAmountController;
// // //       default:
// // //         return null;
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final detailsToShow =
// // //         Map<String, dynamic>.from(calculatedValues)
// // //           ..remove("customer_name")
// // //           ..remove("total_due"); // إزالة total_due من العرض في الجدول
// // //     final entries = detailsToShow.entries.toList();
// // //     final rowCount = (entries.length / 5).ceil();

// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         centerTitle: true,
// // //         title: const Text(
// // //           'تفاصيل المهلة',
// // //           style: TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 30,
// // //             color: Colors.yellow,
// // //           ),
// // //         ),
// // //         backgroundColor: Colors.blue.shade800,
// // //         foregroundColor: Colors.white,
// // //         actions: [
// // //           IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
// // //         ],
// // //       ),
// // //       body: Stack(
// // //         children: [
// // //           SingleChildScrollView(
// // //             padding: const EdgeInsets.all(16.0),
// // //             child: Column(
// // //               children: [
// // //                 _buildEditableRow("اسم العميل", customerNameController),
// // //                 _buildEditableRow("رقم الهوية", idNumberController),
// // //                 _buildEditableRow("نوع السيارة", carTypeController),
// // //                 _buildEditableRow("الموديل", modelController),
// // //                 _buildEditableRow("المواصفات", specificationsController),
// // //                 _buildEditableRow("المالك", ownerController),
// // //                 _buildEditableRow("الملاحظات", notesController),

// // //                 Table(
// // //                   border: TableBorder.all(
// // //                     color: const Color.fromARGB(255, 0, 0, 0),
// // //                   ),
// // //                   columnWidths: const {
// // //                     0: FlexColumnWidth(1),
// // //                     1: FlexColumnWidth(1),
// // //                     2: FlexColumnWidth(1),
// // //                     3: FlexColumnWidth(1),
// // //                     4: FlexColumnWidth(1),
// // //                   },
// // //                   defaultVerticalAlignment: TableCellVerticalAlignment.middle,
// // //                   children: _buildTableRows(entries, rowCount),
// // //                 ),
// // //                 if (isEditing)
// // //                   Padding(
// // //                     padding: const EdgeInsets.only(top: 20.0, bottom: 80.0),
// // //                     child: ElevatedButton(
// // //                       onPressed: _saveChanges,
// // //                       style: ElevatedButton.styleFrom(
// // //                         backgroundColor: Colors.green,
// // //                         foregroundColor: Colors.white,
// // //                         minimumSize: const Size(double.infinity, 50),
// // //                         shape: RoundedRectangleBorder(
// // //                           borderRadius: BorderRadius.circular(10),
// // //                         ),
// // //                       ),
// // //                       child: Text(
// // //                         isSaving ? 'جاري الحفظ...' : 'حفظ التعديلات',
// // //                         style: const TextStyle(
// // //                           fontFamily: 'Amiri',
// // //                           fontSize: 14,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //               ],
// // //             ),
// // //           ),
// // //           if (isSaving)
// // //             const Center(
// // //               child: CircularProgressIndicator(
// // //                 valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
// // //               ),
// // //             ),
// // //           if (showSuccessDialog)
// // //             Center(
// // //               child: Container(
// // //                 width: MediaQuery.of(context).size.width * 0.8,
// // //                 padding: const EdgeInsets.all(30),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.green[50],
// // //                   borderRadius: BorderRadius.circular(20),
// // //                   border: Border.all(color: Colors.green, width: 2),
// // //                   boxShadow: const [
// // //                     BoxShadow(
// // //                       color: Colors.black26,
// // //                       blurRadius: 15,
// // //                       spreadRadius: 2,
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 child: const Column(
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     Icon(Icons.check_circle, color: Colors.green, size: 70),
// // //                     SizedBox(height: 20),
// // //                     Text(
// // //                       'تم حفظ التعديلات بنجاح!',
// // //                       style: TextStyle(
// // //                         fontFamily: 'Amiri',
// // //                         fontSize: 14,
// // //                         fontWeight: FontWeight.bold,
// // //                         color: Colors.green,
// // //                       ),
// // //                       textAlign: TextAlign.center,
// // //                     ),
// // //                     SizedBox(height: 10),
// // //                     Text(
// // //                       'جاري التوجيه إلى صفحة العميل مرة اخرى...',
// // //                       style: TextStyle(fontFamily: 'Amiri', fontSize: 14),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildEditableRow(String label, TextEditingController controller) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// // //       child: Row(
// // //         children: [
// // //           Expanded(
// // //             flex: 2,
// // //             child: Text(
// // //               label,
// // //               style: const TextStyle(
// // //                 fontFamily: 'Amiri',
// // //                 fontSize: 14,
// // //                 fontWeight: FontWeight.bold,
// // //               ),
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 3,
// // //             child: TextField(
// // //               controller: controller,
// // //               enabled: isEditing,
// // //               decoration: InputDecoration(
// // //                 border: OutlineInputBorder(
// // //                   borderRadius: BorderRadius.circular(8.0),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // List<TableRow> _buildTableRows(
// // //   //   List<MapEntry<String, dynamic>> entries,
// // //   //   int rowCount,
// // //   // ) {
// // //   //   final rows = <TableRow>[];
// // //   //   for (int i = 0; i < rowCount; i++) {
// // //   //     final startIdx = i * 5;
// // //   //     // صف العناوين
// // //   //     rows.add(
// // //   //       TableRow(
// // //   //         decoration: BoxDecoration(color: Colors.grey.shade200),
// // //   //         children: List.generate(5, (col) {
// // //   //           final idx = startIdx + col;
// // //   //           return idx < entries.length
// // //   //               ? _buildHeaderCell(entries[idx].key)
// // //   //               : _buildHeaderCell('');
// // //   //         }),
// // //   //       ),
// // //   //     );
// // //   //     // صف القيم
// // //   //     rows.add(
// // //   //       TableRow(
// // //   //         children: List.generate(5, (col) {
// // //   //           final idx = startIdx + col;
// // //   //           if (idx >= entries.length) return _buildValueCell('', '', false);

// // //   //           final key = entries[idx].key;
// // //   //           final value = entries[idx].value;
// // //   //           final isEditable = _isEditableInTable(key) && isEditing;

// // //   //           // 🔧 إذا كان المفتاح هو "إجمالي المستحق" أو "total_due" نستخدم خلية خاصة بالألوان
// // //   //           if (key == 'إجمالي المستحق' || key == 'total_due') {
// // //   //             return _buildDueValueCell(key, _formatDisplay(value));
// // //   //           }
// // //   //           return _buildValueCell(key, _formatDisplay(value), isEditable);
// // //   //         }),
// // //   //       ),
// // //   //     );
// // //   //   }
// // //   //   return rows;
// // //   // }
// // //   List<TableRow> _buildTableRows(
// // //     List<MapEntry<String, dynamic>> entries,
// // //     int rowCount,
// // //   ) {
// // //     final rows = <TableRow>[];
// // //     for (int i = 0; i < rowCount; i++) {
// // //       final startIdx = i * 5;
// // //       // صف العناوين
// // //       rows.add(
// // //         TableRow(
// // //           decoration: BoxDecoration(color: Colors.grey.shade200),
// // //           children: List.generate(5, (col) {
// // //             final idx = startIdx + col;
// // //             return idx < entries.length
// // //                 ? _buildHeaderCell(entries[idx].key)
// // //                 : _buildHeaderCell('');
// // //           }),
// // //         ),
// // //       );
// // //       // صف القيم
// // //       rows.add(
// // //         TableRow(
// // //           children: List.generate(5, (col) {
// // //             final idx = startIdx + col;
// // //             if (idx >= entries.length) return _buildValueCell('', '', false);

// // //             final key = entries[idx].key;
// // //             final value = entries[idx].value;
// // //             final isEditable = _isEditableInTable(key) && isEditing;

// // //             // 🔧 التعامل مع حقل الموديل
// // //             if (key == 'الموديل' || key == 'model') {
// // //               return _buildValueCell(key, _formatModel(value), isEditable);
// // //             }

// // //             // التعامل مع إجمالي المستحق
// // //             if (key == 'إجمالي المستحق' || key == 'total_due') {
// // //               return _buildDueValueCell(key, _formatDisplay(value));
// // //             }
// // //             // ✅ استثناء رقم الهوية من التنسيق
// // //             String displayValue;
// // //             if (key == 'رقم الهوية' || key == 'id_number' || key == 'search') {
// // //               displayValue = value?.toString() ?? '-';
// // //             } else {
// // //               displayValue = _formatDisplay(value);
// // //             }
// // //             return _buildValueCell(key, displayValue, isEditable);
// // //             // return _buildValueCell(key, _formatDisplay(value), isEditable);
// // //           }),
// // //         ),
// // //       );
// // //     }
// // //     return rows;
// // //   }

// // //   TableCell _buildHeaderCell(String text) {
// // //     return TableCell(
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: Text(
// // //           text,
// // //           style: TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 16,
// // //             fontWeight: FontWeight.bold,
// // //             color: Colors.blue.shade800,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // 🔧 خلية خاصة لعرض إجمالي المستحق مع لون مناسب (نفس صفحة العملاء)
// // //   TableCell _buildDueValueCell(String key, String text) {
// // //     // استخراج القيمة الرقمية من النص المعروض
// // //     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
// // //     double value = double.tryParse(cleanedText) ?? 0;

// // //     Color textColor;
// // //     if (value > 0) {
// // //       textColor = Colors.red; // أحمر: العميل مدين
// // //     } else if (value < 0) {
// // //       textColor =
// // //           Colors.green; // أخضر: العميل لديه رصيد دائن (دفع أكثر من المستحق)
// // //     } else {
// // //       textColor = Colors.black; // أسود: مساوي
// // //     }

// // //     return TableCell(
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: Text(
// // //           text,
// // //           style: TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 14,
// // //             fontWeight: FontWeight.bold,
// // //             color: textColor,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   TableCell _buildValueCell(String key, String text, bool isEditable) {
// // //     if (isEditable) {
// // //       final controller = _getControllerForKey(key);
// // //       return TableCell(
// // //         child: Padding(
// // //           padding: const EdgeInsets.all(4.0),
// // //           child: TextField(
// // //             controller: controller,
// // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // //             decoration: InputDecoration(
// // //               border: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(6.0),
// // //               ),
// // //               contentPadding: const EdgeInsets.symmetric(
// // //                 horizontal: 8.0,
// // //                 vertical: 4.0,
// // //               ),
// // //               filled: true,
// // //               fillColor: Colors.yellow[50],
// // //             ),
// // //             style: const TextStyle(
// // //               fontFamily: 'Amiri',
// // //               fontSize: 14,
// // //               fontWeight: FontWeight.bold,
// // //               color: Colors.blue,
// // //             ),
// // //             textAlign: TextAlign.center,
// // //           ),
// // //         ),
// // //       );
// // //     }

// // //     return TableCell(
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: Text(
// // //           text,
// // //           style: const TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 14,
// // //             fontWeight: FontWeight.normal,
// // //             color: Colors.black,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }

// // // import 'package:flutter/material.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:su_hesapey25/screens.dart/go_grace.dart';

// // // class GraceShowEdit extends StatefulWidget {
// // //   final String customerId;
// // //   final Map<String, dynamic> carDetails;
// // //   final VoidCallback moveToExpired;

// // //   const GraceShowEdit({
// // //     super.key,
// // //     required this.customerId,
// // //     required this.carDetails,
// // //     required this.moveToExpired,
// // //   });

// // //   @override
// // //   _GraceShowEditState createState() => _GraceShowEditState();
// // // }

// // // class _GraceShowEditState extends State<GraceShowEdit> {
// // //   late TextEditingController customerNameController;
// // //   late TextEditingController carTypeController;
// // //   late TextEditingController modelController;
// // //   late TextEditingController specificationsController;
// // //   late TextEditingController ownerController;
// // //   late TextEditingController notesController;
// // //   late TextEditingController idNumberController;

// // //   // ✅ حقول جديدة
// // //   late TextEditingController phoneNumberController;
// // //   late TextEditingController guarantorNameController;
// // //   late TextEditingController guarantorRegistryController;
// // //   late TextEditingController guarantorPhoneController;
// // //   late TextEditingController bondDateController;
// // //   late TextEditingController bondExpiryDateController;

// // //   // Controllers للحقول القابلة للتعديل في الجدول
// // //   late TextEditingController discountController;
// // //   late TextEditingController promissoryNoteAmountController;

// // //   bool isEditing = false;
// // //   bool isSaving = false;
// // //   bool showSuccessDialog = false;

// // //   // متغيرات للحسابات
// // //   Map<String, dynamic> calculatedValues = {};

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _initializeControllers();
// // //     _initializeCalculatedValues();
// // //   }

// // //   String _formatModel(dynamic value) {
// // //     if (value == null) return '-';

// // //     try {
// // //       if (value is int) {
// // //         return value.toString();
// // //       } else if (value is double) {
// // //         return value.toInt().toString();
// // //       } else if (value is String) {
// // //         final trimmed = value.trim();
// // //         final number = double.tryParse(trimmed);
// // //         if (number != null) {
// // //           return number.toInt().toString();
// // //         }
// // //         return trimmed;
// // //       } else if (value is Timestamp) {
// // //         return DateFormat('yyyy-MM-dd').format(value.toDate());
// // //       }
// // //       return value.toString();
// // //     } catch (e) {
// // //       return value.toString();
// // //     }
// // //   }

// // //   void _initializeControllers() {
// // //     customerNameController = TextEditingController(
// // //       text: widget.carDetails["customer_name"] ?? "غير معروف",
// // //     );
// // //     carTypeController = TextEditingController(
// // //       text:
// // //           widget.carDetails["نوع السيارة"] ??
// // //           widget.carDetails["car_type"] ??
// // //           "",
// // //     );
// // //     modelController = TextEditingController(
// // //       text: widget.carDetails["الموديل"] ?? widget.carDetails["model"] ?? "",
// // //     );
// // //     specificationsController = TextEditingController(
// // //       text:
// // //           widget.carDetails["المواصفات"] ??
// // //           widget.carDetails["specifications"] ??
// // //           "",
// // //     );
// // //     ownerController = TextEditingController(
// // //       text: widget.carDetails["المالك"] ?? widget.carDetails["owner"] ?? "",
// // //     );
// // //     notesController = TextEditingController(
// // //       text: widget.carDetails["الملاحظات"] ?? widget.carDetails["notes"] ?? "",
// // //     );
// // //     idNumberController = TextEditingController(
// // //       text:
// // //           widget.carDetails["رقم الهوية"] ??
// // //           widget.carDetails["id_number"] ??
// // //           widget.carDetails["search"] ??
// // //           "",
// // //     );

// // //     // ✅ حقول جديدة
// // //     phoneNumberController = TextEditingController(
// // //       text:
// // //           widget.carDetails["phone_number"] ??
// // //           widget.carDetails["رقم الجوال"] ??
// // //           "",
// // //     );
// // //     guarantorNameController = TextEditingController(
// // //       text:
// // //           widget.carDetails["guarantor_name"] ??
// // //           widget.carDetails["اسم الكفيل"] ??
// // //           "",
// // //     );
// // //     guarantorRegistryController = TextEditingController(
// // //       text:
// // //           widget.carDetails["guarantor_registry"] ??
// // //           widget.carDetails["رقم السجل"] ??
// // //           "",
// // //     );
// // //     guarantorPhoneController = TextEditingController(
// // //       text:
// // //           widget.carDetails["guarantor_phone"] ??
// // //           widget.carDetails["رقم جوال الكفيل"] ??
// // //           "",
// // //     );
// // //     bondDateController = TextEditingController(
// // //       text:
// // //           widget.carDetails["bond_date"] ??
// // //           widget.carDetails["تاريخ السند"] ??
// // //           "",
// // //     );
// // //     bondExpiryDateController = TextEditingController(
// // //       text:
// // //           widget.carDetails["bond_expiry_date"] ??
// // //           widget.carDetails["تاريخ انتهاء السند"] ??
// // //           "",
// // //     );

// // //     // ✅ listener لحساب تاريخ انتهاء السند
// // //     bondDateController.addListener(_updateBondExpiryDate);

// // //     // تهيئة controllers للحقول القابلة للتعديل
// // //     discountController = TextEditingController(
// // //       text:
// // //           _parseNumber(
// // //             widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
// // //           ).toString(),
// // //     );

// // //     promissoryNoteAmountController = TextEditingController(
// // //       text:
// // //           _parseNumber(
// // //             widget.carDetails["promissory_note_amount"] ??
// // //                 widget.carDetails["مبلغ الكمبيالة"] ??
// // //                 0,
// // //           ).toString(),
// // //     );

// // //     // إضافة listeners لإعادة الحساب
// // //     discountController.addListener(_recalculate);
// // //     promissoryNoteAmountController.addListener(_recalculate);

// // //     // ✅ حساب تاريخ الانتهاء لو موجود تاريخ السند
// // //     if (bondDateController.text.isNotEmpty) {
// // //       _updateBondExpiryDate();
// // //     }
// // //   }

// // //   // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
// // //   void _updateBondExpiryDate() {
// // //     final dateText = bondDateController.text.trim();
// // //     if (dateText.isEmpty) {
// // //       if (mounted) {
// // //         setState(() => bondExpiryDateController.text = '');
// // //       }
// // //       return;
// // //     }

// // //     try {
// // //       final startDate = DateTime.parse(dateText);
// // //       final expiryDate = DateTime(
// // //         startDate.year + 4,
// // //         startDate.month,
// // //         startDate.day,
// // //       );
// // //       if (mounted) {
// // //         setState(() {
// // //           bondExpiryDateController.text = DateFormat(
// // //             'yyyy-MM-dd',
// // //           ).format(expiryDate);
// // //         });
// // //       }
// // //     } catch (e) {
// // //       if (mounted) {
// // //         setState(() => bondExpiryDateController.text = '');
// // //       }
// // //     }
// // //   }

// // //   void _initializeCalculatedValues() {
// // //     calculatedValues = Map<String, dynamic>.from(widget.carDetails);

// // //     if (calculatedValues["total_due"] == null &&
// // //         calculatedValues["إجمالي المستحق"] == null) {
// // //       double netBill = _parseNumber(
// // //         calculatedValues["net_promissory_note"] ??
// // //             calculatedValues["صافي الكمبيالة"] ??
// // //             0,
// // //       );
// // //       double totalPaid = _parseNumber(
// // //         calculatedValues["total_paid"] ??
// // //             calculatedValues["إجمالي المدفوع"] ??
// // //             0,
// // //       );
// // //       double totalDue = netBill - totalPaid;
// // //       calculatedValues["total_due"] = totalDue;
// // //       calculatedValues["إجمالي المستحق"] = totalDue;
// // //     }
// // //   }

// // //   @override
// // //   void dispose() {
// // //     customerNameController.dispose();
// // //     carTypeController.dispose();
// // //     modelController.dispose();
// // //     specificationsController.dispose();
// // //     ownerController.dispose();
// // //     notesController.dispose();
// // //     idNumberController.dispose();
// // //     phoneNumberController.dispose();
// // //     guarantorNameController.dispose();
// // //     guarantorRegistryController.dispose();
// // //     guarantorPhoneController.dispose();
// // //     bondDateController.dispose();
// // //     bondExpiryDateController.dispose();
// // //     discountController.dispose();
// // //     promissoryNoteAmountController.dispose();
// // //     super.dispose();
// // //   }

// // //   void _recalculate() {
// // //     if (!isEditing) return;

// // //     setState(() {
// // //       double discount = _parseNumber(discountController.text);
// // //       double promissoryNoteAmount = _parseNumber(
// // //         promissoryNoteAmountController.text,
// // //       );

// // //       double totalAmount = _parseNumber(
// // //         calculatedValues["total_amount"] ??
// // //             calculatedValues["المبلغ الاجمالى"] ??
// // //             0,
// // //       );
// // //       double months = _parseNumber(
// // //         calculatedValues["duration_months"] ??
// // //             calculatedValues["عدد الاشهر"] ??
// // //             0,
// // //       );
// // //       double totalPaid = _parseNumber(
// // //         calculatedValues["total_paid"] ??
// // //             calculatedValues["إجمالي المدفوع"] ??
// // //             0,
// // //       );

// // //       double netPromissoryNote = promissoryNoteAmount - discount;
// // //       double totalProfit = netPromissoryNote - totalAmount;
// // //       double monthlyProfit = months > 0 ? totalProfit / months : 0;
// // //       double annualProfit = monthlyProfit * 12;
// // //       double percentage =
// // //           totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;
// // //       double totalRemaining = netPromissoryNote - totalPaid;

// // //       double totalDue = _parseNumber(
// // //         calculatedValues["total_due"] ??
// // //             calculatedValues["إجمالي المستحق"] ??
// // //             (netPromissoryNote - totalPaid),
// // //       );

// // //       calculatedValues["discount"] = discount;
// // //       calculatedValues["الخصم"] = discount;
// // //       calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
// // //       calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
// // //       calculatedValues["net_promissory_note"] = netPromissoryNote;
// // //       calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
// // //       calculatedValues["total_profit"] = totalProfit;
// // //       calculatedValues["اجمالى الربح"] = totalProfit;
// // //       calculatedValues["monthly_profit"] = monthlyProfit;
// // //       calculatedValues["الربح الشهرى"] = monthlyProfit;
// // //       calculatedValues["annual_profit"] = annualProfit;
// // //       calculatedValues["الربح السنوي"] = annualProfit;
// // //       calculatedValues["percentage"] = percentage;
// // //       calculatedValues["النسبة المئوية"] = percentage;
// // //       calculatedValues["total_remaining"] = totalRemaining;
// // //       calculatedValues["إجمالي المتبقي"] = totalRemaining;
// // //       calculatedValues["total_due"] = totalDue;
// // //       calculatedValues["إجمالي المستحق"] = totalDue;
// // //     });
// // //   }

// // //   void _toggleEditing() {
// // //     setState(() {
// // //       isEditing = !isEditing;
// // //       if (isEditing) {
// // //         _initializeControllers();
// // //       }
// // //     });
// // //   }

// // //   Future<void> _saveChanges() async {
// // //     if (isSaving) return;
// // //     setState(() => isSaving = true);

// // //     try {
// // //       Map<String, dynamic> updateData = {
// // //         "customer_name": customerNameController.text,
// // //         "car_type": carTypeController.text,
// // //         "model": modelController.text,
// // //         "specifications": specificationsController.text,
// // //         "owner": ownerController.text,
// // //         "notes": notesController.text,
// // //         "search": idNumberController.text,
// // //         "id_number": idNumberController.text,
// // //         // ✅ الحقول الجديدة
// // //         "phone_number": phoneNumberController.text,
// // //         "guarantor_name": guarantorNameController.text,
// // //         "guarantor_registry": guarantorRegistryController.text,
// // //         "guarantor_phone": guarantorPhoneController.text,
// // //         "bond_date": bondDateController.text,
// // //         "bond_expiry_date": bondExpiryDateController.text,
// // //         "last_update": FieldValue.serverTimestamp(),
// // //       };

// // //       updateData.addAll({
// // //         "discount": calculatedValues["discount"],
// // //         "promissory_note_amount": calculatedValues["promissory_note_amount"],
// // //         "net_promissory_note": calculatedValues["net_promissory_note"],
// // //         "total_profit": calculatedValues["total_profit"],
// // //         "monthly_profit": calculatedValues["monthly_profit"],
// // //         "annual_profit": calculatedValues["annual_profit"],
// // //         "percentage": calculatedValues["percentage"],
// // //         "total_remaining": calculatedValues["total_remaining"],
// // //         "total_due": calculatedValues["total_due"],
// // //       });

// // //       await FirebaseFirestore.instance
// // //           .collection("grace_periods")
// // //           .doc(widget.customerId)
// // //           .update(updateData);

// // //       setState(() {
// // //         isSaving = false;
// // //         isEditing = false;
// // //         showSuccessDialog = true;
// // //       });

// // //       Future.delayed(const Duration(seconds: 1), () {
// // //         if (mounted) Navigator.of(context, rootNavigator: true).pop();
// // //       });
// // //     } catch (e) {
// // //       setState(() => isSaving = false);
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
// // //       );
// // //     }
// // //   }

// // //   String _normalizeDigits(String input) {
// // //     const arabicIndic = {
// // //       '٠': '0',
// // //       '١': '1',
// // //       '٢': '2',
// // //       '٣': '3',
// // //       '٤': '4',
// // //       '٥': '5',
// // //       '٦': '6',
// // //       '٧': '7',
// // //       '٨': '8',
// // //       '٩': '9',
// // //     };
// // //     const easternArabicIndic = {
// // //       '۰': '0',
// // //       '۱': '1',
// // //       '۲': '2',
// // //       '۳': '3',
// // //       '۴': '4',
// // //       '۵': '5',
// // //       '۶': '6',
// // //       '۷': '7',
// // //       '۸': '8',
// // //       '۹': '9',
// // //     };

// // //     final b = StringBuffer();
// // //     for (int i = 0; i < input.length; i++) {
// // //       final ch = input[i];
// // //       if (arabicIndic.containsKey(ch)) {
// // //         b.write(arabicIndic[ch]);
// // //       } else if (easternArabicIndic.containsKey(ch)) {
// // //         b.write(easternArabicIndic[ch]);
// // //       } else {
// // //         b.write(ch);
// // //       }
// // //     }
// // //     return b.toString();
// // //   }

// // //   double _parseNumber(dynamic v) {
// // //     if (v == null) return 0;
// // //     if (v is num) return v.toDouble();
// // //     final s = v.toString().trim();
// // //     if (s.isEmpty) return 0;
// // //     final normalized = _normalizeDigits(s)
// // //         .replaceAll(' ', '')
// // //         .replaceAll('٬', '')
// // //         .replaceAll(',', '')
// // //         .replaceAll('٫', '.');
// // //     final cleaned = normalized.replaceAll(RegExp(r'[^0-9\.\-]'), '');
// // //     return double.tryParse(cleaned) ?? 0;
// // //   }

// // //   String formatNumber(dynamic value) {
// // //     try {
// // //       final number = _parseNumber(value);
// // //       return NumberFormat('#,###', 'ar').format(number);
// // //     } catch (e) {
// // //       return '0';
// // //     }
// // //   }

// // //   String _formatDisplay(dynamic value) {
// // //     if (value == null) return '-';

// // //     if (value is Timestamp) {
// // //       return DateFormat('yyyy-MM-dd').format(value.toDate());
// // //     }

// // //     if (value is DateTime) {
// // //       return DateFormat('yyyy-MM-dd').format(value);
// // //     }

// // //     if (value is String) {
// // //       final trimmed = value.trim();
// // //       if (trimmed.isNotEmpty &&
// // //           (trimmed.contains('-') || trimmed.contains('/'))) {
// // //         try {
// // //           DateTime? parsed;
// // //           try {
// // //             parsed = DateFormat('yyyy-MM-dd').parse(trimmed);
// // //           } catch (_) {
// // //             try {
// // //               parsed = DateFormat('dd/MM/yyyy').parse(trimmed);
// // //             } catch (_) {
// // //               try {
// // //                 parsed = DateFormat('dd-MM-yyyy').parse(trimmed);
// // //               } catch (_) {
// // //                 parsed = null;
// // //               }
// // //             }
// // //           }
// // //           if (parsed != null) {
// // //             return DateFormat('yyyy-MM-dd').format(parsed);
// // //           }
// // //         } catch (_) {}
// // //       }

// // //       final hasDigit = RegExp(r'[0-9٠-٩۰-۹]').hasMatch(value);
// // //       if (hasDigit) {
// // //         final parsedNumber = _parseNumber(value);
// // //         if (parsedNumber > 0 || value.contains('.')) {
// // //           return formatNumber(parsedNumber);
// // //         }
// // //       }
// // //       return value;
// // //     }

// // //     if (value is num) {
// // //       return formatNumber(value);
// // //     }

// // //     final s = value.toString();
// // //     if (s.length > 50) {
// // //       return s.substring(0, 50) + '...';
// // //     }
// // //     return s;
// // //   }

// // //   bool _isEditableInTable(String key) {
// // //     final editableKeys = [
// // //       'الخصم',
// // //       'discount',
// // //       'مبلغ الكمبيالة',
// // //       'promissory_note_amount',
// // //     ];
// // //     return editableKeys.contains(key);
// // //   }

// // //   TextEditingController? _getControllerForKey(String key) {
// // //     switch (key) {
// // //       case 'الخصم':
// // //       case 'discount':
// // //         return discountController;
// // //       case 'مبلغ الكمبيالة':
// // //       case 'promissory_note_amount':
// // //         return promissoryNoteAmountController;
// // //       default:
// // //         return null;
// // //     }
// // //   }

// // //   // ✅ اختيار تاريخ من DatePicker
// // //   Future<void> _selectDate(
// // //     BuildContext context,
// // //     TextEditingController controller,
// // //   ) async {
// // //     final DateTime? picked = await showDatePicker(
// // //       context: context,
// // //       initialDate: DateTime.now(),
// // //       firstDate: DateTime(2000),
// // //       lastDate: DateTime(2100),
// // //     );
// // //     if (picked != null) {
// // //       setState(() {
// // //         controller.text = DateFormat('yyyy-MM-dd').format(picked);
// // //       });
// // //       if (identical(controller, bondDateController)) {
// // //         _updateBondExpiryDate();
// // //       }
// // //     }
// // //   }

// // //   // ✅ حقل تاريخ
// // //   Widget _buildDateFieldRow(
// // //     String label,
// // //     TextEditingController controller, {
// // //     bool isReadOnly = false,
// // //   }) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// // //       child: Row(
// // //         children: [
// // //           Expanded(
// // //             flex: 2,
// // //             child: Text(
// // //               label,
// // //               style: const TextStyle(
// // //                 fontFamily: 'Amiri',
// // //                 fontSize: 14,
// // //                 fontWeight: FontWeight.bold,
// // //               ),
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 3,
// // //             child: TextField(
// // //               controller: controller,
// // //               enabled: isEditing && !isReadOnly,
// // //               readOnly: true,
// // //               decoration: InputDecoration(
// // //                 border: OutlineInputBorder(
// // //                   borderRadius: BorderRadius.circular(8.0),
// // //                 ),
// // //                 filled: isReadOnly,
// // //                 fillColor: isReadOnly ? Colors.grey[200] : null,
// // //                 suffixIcon:
// // //                     (isEditing && !isReadOnly)
// // //                         ? IconButton(
// // //                           icon: const Icon(Icons.calendar_today),
// // //                           onPressed: () => _selectDate(context, controller),
// // //                         )
// // //                         : null,
// // //               ),
// // //               style:
// // //                   isReadOnly
// // //                       ? const TextStyle(
// // //                         fontWeight: FontWeight.bold,
// // //                         color: Colors.black,
// // //                       )
// // //                       : null,
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final detailsToShow =
// // //         Map<String, dynamic>.from(calculatedValues)
// // //           ..remove("customer_name")
// // //           ..remove("total_due");
// // //     final entries = detailsToShow.entries.toList();
// // //     final rowCount = (entries.length / 5).ceil();

// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         centerTitle: true,
// // //         title: const Text(
// // //           'تفاصيل المهلة',
// // //           style: TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 30,
// // //             color: Colors.yellow,
// // //           ),
// // //         ),
// // //         backgroundColor: Colors.blue.shade800,
// // //         foregroundColor: Colors.white,
// // //         actions: [
// // //           IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
// // //         ],
// // //       ),
// // //       body: Stack(
// // //         children: [
// // //           SingleChildScrollView(
// // //             padding: const EdgeInsets.all(16.0),
// // //             child: Column(
// // //               children: [
// // //                 // ✅ بطاقة معلومات العميل
// // //                 Card(
// // //                   elevation: 3,
// // //                   margin: const EdgeInsets.symmetric(vertical: 10),
// // //                   child: Padding(
// // //                     padding: const EdgeInsets.all(12.0),
// // //                     child: Column(
// // //                       children: [
// // //                         const Text(
// // //                           "معلومات العميل",
// // //                           style: TextStyle(
// // //                             fontFamily: 'Amiri',
// // //                             fontSize: 18,
// // //                             fontWeight: FontWeight.bold,
// // //                             color: Colors.blue,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         _buildEditableRow("اسم العميل", customerNameController),
// // //                         _buildEditableRow("رقم الهوية", idNumberController),
// // //                         _buildEditableRow("رقم الجوال", phoneNumberController),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),

// // //                 // ✅ بطاقة بيانات الكفيل
// // //                 Card(
// // //                   elevation: 3,
// // //                   margin: const EdgeInsets.symmetric(vertical: 10),
// // //                   child: Padding(
// // //                     padding: const EdgeInsets.all(12.0),
// // //                     child: Column(
// // //                       children: [
// // //                         const Text(
// // //                           "بيانات الكفيل",
// // //                           style: TextStyle(
// // //                             fontFamily: 'Amiri',
// // //                             fontSize: 18,
// // //                             fontWeight: FontWeight.bold,
// // //                             color: Colors.blue,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         _buildEditableRow(
// // //                           "اسم الكفيل",
// // //                           guarantorNameController,
// // //                         ),
// // //                         _buildEditableRow(
// // //                           "رقم السجل",
// // //                           guarantorRegistryController,
// // //                         ),
// // //                         _buildEditableRow(
// // //                           "رقم جوال الكفيل",
// // //                           guarantorPhoneController,
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),

// // //                 // ✅ بطاقة تفاصيل السيارة
// // //                 Card(
// // //                   elevation: 3,
// // //                   margin: const EdgeInsets.symmetric(vertical: 10),
// // //                   child: Padding(
// // //                     padding: const EdgeInsets.all(12.0),
// // //                     child: Column(
// // //                       children: [
// // //                         const Text(
// // //                           "تفاصيل السيارة",
// // //                           style: TextStyle(
// // //                             fontFamily: 'Amiri',
// // //                             fontSize: 18,
// // //                             fontWeight: FontWeight.bold,
// // //                             color: Colors.blue,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         _buildEditableRow("نوع السيارة", carTypeController),
// // //                         _buildEditableRow("الموديل", modelController),
// // //                         _buildEditableRow(
// // //                           "المواصفات",
// // //                           specificationsController,
// // //                         ),
// // //                         _buildEditableRow("المالك", ownerController),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),

// // //                 // جدول التفاصيل المحسوبة
// // //                 Card(
// // //                   elevation: 3,
// // //                   margin: const EdgeInsets.symmetric(vertical: 10),
// // //                   child: Padding(
// // //                     padding: const EdgeInsets.all(12.0),
// // //                     child: Column(
// // //                       children: [
// // //                         const Text(
// // //                           "تفاصيل الكمبيالة",
// // //                           style: TextStyle(
// // //                             fontFamily: 'Amiri',
// // //                             fontSize: 18,
// // //                             fontWeight: FontWeight.bold,
// // //                             color: Colors.blue,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         Table(
// // //                           border: TableBorder.all(
// // //                             color: const Color.fromARGB(255, 0, 0, 0),
// // //                           ),
// // //                           columnWidths: const {
// // //                             0: FlexColumnWidth(1),
// // //                             1: FlexColumnWidth(1),
// // //                             2: FlexColumnWidth(1),
// // //                             3: FlexColumnWidth(1),
// // //                             4: FlexColumnWidth(1),
// // //                           },
// // //                           defaultVerticalAlignment:
// // //                               TableCellVerticalAlignment.middle,
// // //                           children: _buildTableRows(entries, rowCount),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),

// // //                 // ✅ بطاقة الملاحظات والتواريخ
// // //                 Card(
// // //                   elevation: 3,
// // //                   margin: const EdgeInsets.symmetric(vertical: 10),
// // //                   child: Padding(
// // //                     padding: const EdgeInsets.all(12.0),
// // //                     child: Column(
// // //                       children: [
// // //                         const Text(
// // //                           "الملاحظات والتواريخ",
// // //                           style: TextStyle(
// // //                             fontFamily: 'Amiri',
// // //                             fontSize: 18,
// // //                             fontWeight: FontWeight.bold,
// // //                             color: Colors.blue,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         _buildEditableRow("الملاحظات", notesController),
// // //                         // ✅ تاريخ السند
// // //                         _buildDateFieldRow("تاريخ السند", bondDateController),
// // //                         // ✅ تاريخ انتهاء السند (عرض فقط)
// // //                         _buildDateFieldRow(
// // //                           "تاريخ انتهاء السند",
// // //                           bondExpiryDateController,
// // //                           isReadOnly: true,
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),

// // //                 if (isEditing)
// // //                   Padding(
// // //                     padding: const EdgeInsets.only(top: 20.0, bottom: 80.0),
// // //                     child: ElevatedButton(
// // //                       onPressed: _saveChanges,
// // //                       style: ElevatedButton.styleFrom(
// // //                         backgroundColor: Colors.green,
// // //                         foregroundColor: Colors.white,
// // //                         minimumSize: const Size(double.infinity, 50),
// // //                         shape: RoundedRectangleBorder(
// // //                           borderRadius: BorderRadius.circular(10),
// // //                         ),
// // //                       ),
// // //                       child: Text(
// // //                         isSaving ? 'جاري الحفظ...' : 'حفظ التعديلات',
// // //                         style: const TextStyle(
// // //                           fontFamily: 'Amiri',
// // //                           fontSize: 14,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //               ],
// // //             ),
// // //           ),
// // //           if (isSaving)
// // //             const Center(
// // //               child: CircularProgressIndicator(
// // //                 valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
// // //               ),
// // //             ),
// // //           if (showSuccessDialog)
// // //             Center(
// // //               child: Container(
// // //                 width: MediaQuery.of(context).size.width * 0.8,
// // //                 padding: const EdgeInsets.all(30),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.green[50],
// // //                   borderRadius: BorderRadius.circular(20),
// // //                   border: Border.all(color: Colors.green, width: 2),
// // //                   boxShadow: const [
// // //                     BoxShadow(
// // //                       color: Colors.black26,
// // //                       blurRadius: 15,
// // //                       spreadRadius: 2,
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 child: const Column(
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     Icon(Icons.check_circle, color: Colors.green, size: 70),
// // //                     SizedBox(height: 20),
// // //                     Text(
// // //                       'تم حفظ التعديلات بنجاح!',
// // //                       style: TextStyle(
// // //                         fontFamily: 'Amiri',
// // //                         fontSize: 14,
// // //                         fontWeight: FontWeight.bold,
// // //                         color: Colors.green,
// // //                       ),
// // //                       textAlign: TextAlign.center,
// // //                     ),
// // //                     SizedBox(height: 10),
// // //                     Text(
// // //                       'جاري التوجيه إلى صفحة العميل مرة اخرى...',
// // //                       style: TextStyle(fontFamily: 'Amiri', fontSize: 14),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildEditableRow(String label, TextEditingController controller) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// // //       child: Row(
// // //         children: [
// // //           Expanded(
// // //             flex: 2,
// // //             child: Text(
// // //               label,
// // //               style: const TextStyle(
// // //                 fontFamily: 'Amiri',
// // //                 fontSize: 14,
// // //                 fontWeight: FontWeight.bold,
// // //               ),
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 3,
// // //             child: TextField(
// // //               controller: controller,
// // //               enabled: isEditing,
// // //               decoration: InputDecoration(
// // //                 border: OutlineInputBorder(
// // //                   borderRadius: BorderRadius.circular(8.0),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   List<TableRow> _buildTableRows(
// // //     List<MapEntry<String, dynamic>> entries,
// // //     int rowCount,
// // //   ) {
// // //     final rows = <TableRow>[];
// // //     for (int i = 0; i < rowCount; i++) {
// // //       final startIdx = i * 5;
// // //       rows.add(
// // //         TableRow(
// // //           decoration: BoxDecoration(color: Colors.grey.shade200),
// // //           children: List.generate(5, (col) {
// // //             final idx = startIdx + col;
// // //             return idx < entries.length
// // //                 ? _buildHeaderCell(entries[idx].key)
// // //                 : _buildHeaderCell('');
// // //           }),
// // //         ),
// // //       );
// // //       rows.add(
// // //         TableRow(
// // //           children: List.generate(5, (col) {
// // //             final idx = startIdx + col;
// // //             if (idx >= entries.length) return _buildValueCell('', '', false);

// // //             final key = entries[idx].key;
// // //             final value = entries[idx].value;
// // //             final isEditable = _isEditableInTable(key) && isEditing;

// // //             if (key == 'الموديل' || key == 'model') {
// // //               return _buildValueCell(key, _formatModel(value), isEditable);
// // //             }

// // //             if (key == 'إجمالي المستحق' || key == 'total_due') {
// // //               return _buildDueValueCell(key, _formatDisplay(value));
// // //             }

// // //             String displayValue;
// // //             if (key == 'رقم الهوية' || key == 'id_number' || key == 'search') {
// // //               displayValue = value?.toString() ?? '-';
// // //             } else {
// // //               displayValue = _formatDisplay(value);
// // //             }
// // //             return _buildValueCell(key, displayValue, isEditable);
// // //           }),
// // //         ),
// // //       );
// // //     }
// // //     return rows;
// // //   }

// // //   TableCell _buildHeaderCell(String text) {
// // //     return TableCell(
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: Text(
// // //           text,
// // //           style: TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 16,
// // //             fontWeight: FontWeight.bold,
// // //             color: Colors.blue.shade800,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   TableCell _buildDueValueCell(String key, String text) {
// // //     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
// // //     double value = double.tryParse(cleanedText) ?? 0;

// // //     Color textColor;
// // //     if (value > 0) {
// // //       textColor = Colors.red;
// // //     } else if (value < 0) {
// // //       textColor = Colors.green;
// // //     } else {
// // //       textColor = Colors.black;
// // //     }

// // //     return TableCell(
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: Text(
// // //           text,
// // //           style: TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 14,
// // //             fontWeight: FontWeight.bold,
// // //             color: textColor,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   TableCell _buildValueCell(String key, String text, bool isEditable) {
// // //     if (isEditable) {
// // //       final controller = _getControllerForKey(key);
// // //       return TableCell(
// // //         child: Padding(
// // //           padding: const EdgeInsets.all(4.0),
// // //           child: TextField(
// // //             controller: controller,
// // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // //             decoration: InputDecoration(
// // //               border: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(6.0),
// // //               ),
// // //               contentPadding: const EdgeInsets.symmetric(
// // //                 horizontal: 8.0,
// // //                 vertical: 4.0,
// // //               ),
// // //               filled: true,
// // //               fillColor: Colors.yellow[50],
// // //             ),
// // //             style: const TextStyle(
// // //               fontFamily: 'Amiri',
// // //               fontSize: 14,
// // //               fontWeight: FontWeight.bold,
// // //               color: Colors.blue,
// // //             ),
// // //             textAlign: TextAlign.center,
// // //           ),
// // //         ),
// // //       );
// // //     }

// // //     return TableCell(
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: Text(
// // //           text,
// // //           style: const TextStyle(
// // //             fontFamily: 'Amiri',
// // //             fontSize: 14,
// // //             fontWeight: FontWeight.normal,
// // //             color: Colors.black,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }

// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:su_hesapey25/screens.dart/go_grace.dart';

// // class GraceShowEdit extends StatefulWidget {
// //   final String customerId;
// //   final Map<String, dynamic> carDetails;
// //   final VoidCallback moveToExpired;

// //   const GraceShowEdit({
// //     super.key,
// //     required this.customerId,
// //     required this.carDetails,
// //     required this.moveToExpired,
// //   });

// //   @override
// //   _GraceShowEditState createState() => _GraceShowEditState();
// // }

// // class _GraceShowEditState extends State<GraceShowEdit> {
// //   late TextEditingController customerNameController;
// //   late TextEditingController carTypeController;
// //   late TextEditingController modelController;
// //   late TextEditingController specificationsController;
// //   late TextEditingController ownerController;
// //   late TextEditingController notesController;
// //   late TextEditingController idNumberController;

// //   // ✅ حقول جديدة
// //   late TextEditingController phoneNumberController;
// //   late TextEditingController guarantorNameController;
// //   late TextEditingController guarantorRegistryController;
// //   late TextEditingController guarantorPhoneController;
// //   late TextEditingController bondDateController;
// //   late TextEditingController bondExpiryDateController;

// //   // Controllers للحقول القابلة للتعديل في الجدول
// //   late TextEditingController discountController;
// //   late TextEditingController promissoryNoteAmountController;

// //   bool isEditing = false;
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;

// //   // متغيرات للحسابات
// //   Map<String, dynamic> calculatedValues = {};

// //   @override
// //   void initState() {
// //     super.initState();
// //     _initializeControllers();
// //     _initializeCalculatedValues();
// //   }

// //   String _formatModel(dynamic value) {
// //     if (value == null) return '-';

// //     try {
// //       if (value is int) {
// //         return value.toString();
// //       } else if (value is double) {
// //         return value.toInt().toString();
// //       } else if (value is String) {
// //         final trimmed = value.trim();
// //         final number = double.tryParse(trimmed);
// //         if (number != null) {
// //           return number.toInt().toString();
// //         }
// //         return trimmed;
// //       } else if (value is Timestamp) {
// //         return DateFormat('yyyy-MM-dd').format(value.toDate());
// //       }
// //       return value.toString();
// //     } catch (e) {
// //       return value.toString();
// //     }
// //   }

// //   void _initializeControllers() {
// //     customerNameController = TextEditingController(
// //       text: widget.carDetails["customer_name"] ?? "غير معروف",
// //     );
// //     carTypeController = TextEditingController(
// //       text:
// //           widget.carDetails["نوع السيارة"] ??
// //           widget.carDetails["car_type"] ??
// //           "",
// //     );
// //     modelController = TextEditingController(
// //       text: widget.carDetails["الموديل"] ?? widget.carDetails["model"] ?? "",
// //     );
// //     specificationsController = TextEditingController(
// //       text:
// //           widget.carDetails["المواصفات"] ??
// //           widget.carDetails["specifications"] ??
// //           "",
// //     );
// //     ownerController = TextEditingController(
// //       text: widget.carDetails["المالك"] ?? widget.carDetails["owner"] ?? "",
// //     );
// //     notesController = TextEditingController(
// //       text: widget.carDetails["الملاحظات"] ?? widget.carDetails["notes"] ?? "",
// //     );
// //     idNumberController = TextEditingController(
// //       text:
// //           widget.carDetails["رقم الهوية"] ??
// //           widget.carDetails["id_number"] ??
// //           widget.carDetails["search"] ??
// //           "",
// //     );

// //     // ✅ حقول جديدة
// //     phoneNumberController = TextEditingController(
// //       text:
// //           widget.carDetails["phone_number"] ??
// //           widget.carDetails["رقم الجوال"] ??
// //           "",
// //     );
// //     guarantorNameController = TextEditingController(
// //       text:
// //           widget.carDetails["guarantor_name"] ??
// //           widget.carDetails["اسم الكفيل"] ??
// //           "",
// //     );
// //     guarantorRegistryController = TextEditingController(
// //       text:
// //           widget.carDetails["guarantor_registry"] ??
// //           widget.carDetails["رقم السجل"] ??
// //           "",
// //     );
// //     guarantorPhoneController = TextEditingController(
// //       text:
// //           widget.carDetails["guarantor_phone"] ??
// //           widget.carDetails["رقم جوال الكفيل"] ??
// //           "",
// //     );
// //     bondDateController = TextEditingController(
// //       text:
// //           widget.carDetails["bond_date"] ??
// //           widget.carDetails["تاريخ السند"] ??
// //           "",
// //     );
// //     bondExpiryDateController = TextEditingController(
// //       text:
// //           widget.carDetails["bond_expiry_date"] ??
// //           widget.carDetails["تاريخ انتهاء السند"] ??
// //           "",
// //     );

// //     // تهيئة controllers للحقول القابلة للتعديل
// //     discountController = TextEditingController(
// //       text:
// //           _parseNumber(
// //             widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
// //           ).toString(),
// //     );

// //     promissoryNoteAmountController = TextEditingController(
// //       text:
// //           _parseNumber(
// //             widget.carDetails["promissory_note_amount"] ??
// //                 widget.carDetails["مبلغ الكمبيالة"] ??
// //                 0,
// //           ).toString(),
// //     );

// //     // ✅ إضافة listeners مرة واحدة فقط
// //     discountController.addListener(_recalculate);
// //     promissoryNoteAmountController.addListener(_recalculate);
// //     bondDateController.addListener(_updateBondExpiryDate);

// //     // ✅ حساب تاريخ الانتهاء لو موجود تاريخ السند
// //     if (bondDateController.text.isNotEmpty) {
// //       _updateBondExpiryDate();
// //     }
// //   }

// //   // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
// //   void _updateBondExpiryDate() {
// //     final dateText = bondDateController.text.trim();
// //     if (dateText.isEmpty) {
// //       if (mounted) {
// //         setState(() => bondExpiryDateController.text = '');
// //       }
// //       return;
// //     }

// //     try {
// //       final startDate = DateTime.parse(dateText);
// //       final expiryDate = DateTime(
// //         startDate.year + 4,
// //         startDate.month,
// //         startDate.day,
// //       );
// //       if (mounted) {
// //         setState(() {
// //           bondExpiryDateController.text = DateFormat(
// //             'yyyy-MM-dd',
// //           ).format(expiryDate);
// //         });
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         setState(() => bondExpiryDateController.text = '');
// //       }
// //     }
// //   }

// //   void _initializeCalculatedValues() {
// //     calculatedValues = Map<String, dynamic>.from(widget.carDetails);

// //     // ✅ التحقق من وجود القيمة الفعلي وليس فقط null
// //     final bool hasDueKey =
// //         calculatedValues.containsKey("total_due") ||
// //         calculatedValues.containsKey("إجمالي المستحق");

// //     if (!hasDueKey) {
// //       double netBill = _parseNumber(
// //         calculatedValues["net_promissory_note"] ??
// //             calculatedValues["صافي الكمبيالة"] ??
// //             0,
// //       );
// //       double totalPaid = _parseNumber(
// //         calculatedValues["total_paid"] ??
// //             calculatedValues["إجمالي المدفوع"] ??
// //             0,
// //       );
// //       double totalDue = netBill - totalPaid;
// //       calculatedValues["total_due"] = totalDue;
// //       calculatedValues["إجمالي المستحق"] = totalDue;
// //     }

// //     // ✅ DEBUG: اطبع المفاتيح للتأكد من أسمائها
// //     // print("DEBUG carDetails keys: ${widget.carDetails.keys.toList()}");
// //     // print("DEBUG carDetails: ${widget.carDetails}");
// //   }

// //   @override
// //   void dispose() {
// //     customerNameController.dispose();
// //     carTypeController.dispose();
// //     modelController.dispose();
// //     specificationsController.dispose();
// //     ownerController.dispose();
// //     notesController.dispose();
// //     idNumberController.dispose();
// //     phoneNumberController.dispose();
// //     guarantorNameController.dispose();
// //     guarantorRegistryController.dispose();
// //     guarantorPhoneController.dispose();
// //     bondDateController.dispose();
// //     bondExpiryDateController.dispose();
// //     discountController.dispose();
// //     promissoryNoteAmountController.dispose();
// //     super.dispose();
// //   }

// //   // ✅ استرجاع قيمة أساسية من بيانات العميل (مع دعم أكثر من اسم مفتاح)
// //   double _getBaseValue(List<String> keys) {
// //     for (final key in keys) {
// //       if (widget.carDetails.containsKey(key)) {
// //         return _parseNumber(widget.carDetails[key]);
// //       }
// //     }
// //     return 0;
// //   }

// //   void _recalculate() {
// //     if (!isEditing) return;

// //     setState(() {
// //       double discount = _parseNumber(discountController.text);
// //       double promissoryNoteAmount = _parseNumber(
// //         promissoryNoteAmountController.text,
// //       );

// //       // ✅ اقرأ القيم الأساسية من widget.carDetails مباشرة (القيم الأصلية)
// //       double totalAmount = _getBaseValue([
// //         "total_amount",
// //         "المبلغ الاجمالى",
// //         "totalAmount",
// //         "المبلغ الإجمالي",
// //       ]);
// //       double months = _getBaseValue([
// //         "duration_months",
// //         "عدد الاشهر",
// //         "عدد الأشهر",
// //         "durationMonths",
// //       ]);
// //       double totalPaid = _getBaseValue([
// //         "total_paid",
// //         "إجمالي المدفوع",
// //         "totalPaid",
// //       ]);

// //       double netPromissoryNote = promissoryNoteAmount - discount;
// //       double totalRemaining = netPromissoryNote - totalPaid;

// //       // ✅ حدّث القيم التي يمكن حسابها دائماً
// //       calculatedValues["discount"] = discount;
// //       calculatedValues["الخصم"] = discount;
// //       calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
// //       calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
// //       calculatedValues["net_promissory_note"] = netPromissoryNote;
// //       calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
// //       calculatedValues["total_remaining"] = totalRemaining;
// //       calculatedValues["إجمالي المتبقي"] = totalRemaining;
// //       calculatedValues["total_due"] = totalRemaining;
// //       calculatedValues["إجمالي المستحق"] = totalRemaining;

// //       // ✅ لا تحسب الأرباح لو القيم الأساسية مفقودة (حفاظاً على القيم القديمة)
// //       if (totalAmount == 0 && months == 0) {
// //         return;
// //       }

// //       double totalProfit = netPromissoryNote - totalAmount;
// //       double monthlyProfit = months > 0 ? totalProfit / months : 0;
// //       double annualProfit = monthlyProfit * 12;
// //       double percentage =
// //           totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;

// //       calculatedValues["total_profit"] = totalProfit;
// //       calculatedValues["اجمالى الربح"] = totalProfit;
// //       calculatedValues["monthly_profit"] = monthlyProfit;
// //       calculatedValues["الربح الشهرى"] = monthlyProfit;
// //       calculatedValues["annual_profit"] = annualProfit;
// //       calculatedValues["الربح السنوي"] = annualProfit;
// //       calculatedValues["percentage"] = percentage;
// //       calculatedValues["النسبة المئوية"] = percentage;
// //     });
// //   }

// //   void _toggleEditing() {
// //     setState(() {
// //       isEditing = !isEditing;
// //       // ❌ لا نعيد تهيئة الـ controllers هنا
// //       // لأنها تعيد القيم القديمة وتضيف listeners جديدة
// //     });
// //   }

// //   Future<void> _saveChanges() async {
// //     if (isSaving) return;
// //     setState(() => isSaving = true);

// //     try {
// //       Map<String, dynamic> updateData = {
// //         "customer_name": customerNameController.text,
// //         "car_type": carTypeController.text,
// //         "model": modelController.text,
// //         "specifications": specificationsController.text,
// //         "owner": ownerController.text,
// //         "notes": notesController.text,
// //         "search": idNumberController.text,
// //         "id_number": idNumberController.text,
// //         // ✅ الحقول الجديدة
// //         "phone_number": phoneNumberController.text,
// //         "guarantor_name": guarantorNameController.text,
// //         "guarantor_registry": guarantorRegistryController.text,
// //         "guarantor_phone": guarantorPhoneController.text,
// //         "bond_date": bondDateController.text,
// //         "bond_expiry_date": bondExpiryDateController.text,
// //         "last_update": FieldValue.serverTimestamp(),
// //       };

// //       // ✅ احفظ القيم المحسوبة فقط لو مش null (لا تكتب null فوق القيم الأصلية)
// //       final calculatedKeys = [
// //         "discount",
// //         "promissory_note_amount",
// //         "net_promissory_note",
// //         "total_profit",
// //         "monthly_profit",
// //         "annual_profit",
// //         "percentage",
// //         "total_remaining",
// //         "total_due",
// //       ];
// //       for (final key in calculatedKeys) {
// //         final value = calculatedValues[key];
// //         if (value != null) {
// //           updateData[key] = value;
// //         }
// //       }

// //       await FirebaseFirestore.instance
// //           .collection("grace_periods")
// //           .doc(widget.customerId)
// //           .update(updateData);

// //       setState(() {
// //         isSaving = false;
// //         isEditing = false;
// //         showSuccessDialog = true;
// //       });

// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted) Navigator.of(context, rootNavigator: true).pop();
// //       });
// //     } catch (e) {
// //       setState(() => isSaving = false);
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
// //       );
// //     }
// //   }

// //   String _normalizeDigits(String input) {
// //     const arabicIndic = {
// //       '٠': '0',
// //       '١': '1',
// //       '٢': '2',
// //       '٣': '3',
// //       '٤': '4',
// //       '٥': '5',
// //       '٦': '6',
// //       '٧': '7',
// //       '٨': '8',
// //       '٩': '9',
// //     };
// //     const easternArabicIndic = {
// //       '۰': '0',
// //       '۱': '1',
// //       '۲': '2',
// //       '۳': '3',
// //       '۴': '4',
// //       '۵': '5',
// //       '۶': '6',
// //       '۷': '7',
// //       '۸': '8',
// //       '۹': '9',
// //     };

// //     final b = StringBuffer();
// //     for (int i = 0; i < input.length; i++) {
// //       final ch = input[i];
// //       if (arabicIndic.containsKey(ch)) {
// //         b.write(arabicIndic[ch]);
// //       } else if (easternArabicIndic.containsKey(ch)) {
// //         b.write(easternArabicIndic[ch]);
// //       } else {
// //         b.write(ch);
// //       }
// //     }
// //     return b.toString();
// //   }

// //   double _parseNumber(dynamic v) {
// //     if (v == null) return 0;
// //     if (v is num) return v.toDouble();
// //     final s = v.toString().trim();
// //     if (s.isEmpty) return 0;
// //     final normalized = _normalizeDigits(s)
// //         .replaceAll(' ', '')
// //         .replaceAll('٬', '')
// //         .replaceAll(',', '')
// //         .replaceAll('٫', '.');
// //     final cleaned = normalized.replaceAll(RegExp(r'[^0-9\.\-]'), '');
// //     return double.tryParse(cleaned) ?? 0;
// //   }

// //   String formatNumber(dynamic value) {
// //     try {
// //       final number = _parseNumber(value);
// //       return NumberFormat('#,###', 'ar').format(number);
// //     } catch (e) {
// //       return '0';
// //     }
// //   }

// //   String _formatDisplay(dynamic value) {
// //     if (value == null) return '-';

// //     if (value is Timestamp) {
// //       return DateFormat('yyyy-MM-dd').format(value.toDate());
// //     }

// //     if (value is DateTime) {
// //       return DateFormat('yyyy-MM-dd').format(value);
// //     }

// //     if (value is String) {
// //       final trimmed = value.trim();
// //       if (trimmed.isNotEmpty &&
// //           (trimmed.contains('-') || trimmed.contains('/'))) {
// //         try {
// //           DateTime? parsed;
// //           try {
// //             parsed = DateFormat('yyyy-MM-dd').parse(trimmed);
// //           } catch (_) {
// //             try {
// //               parsed = DateFormat('dd/MM/yyyy').parse(trimmed);
// //             } catch (_) {
// //               try {
// //                 parsed = DateFormat('dd-MM-yyyy').parse(trimmed);
// //               } catch (_) {
// //                 parsed = null;
// //               }
// //             }
// //           }
// //           if (parsed != null) {
// //             return DateFormat('yyyy-MM-dd').format(parsed);
// //           }
// //         } catch (_) {}
// //       }

// //       final hasDigit = RegExp(r'[0-9٠-٩۰-۹]').hasMatch(value);
// //       if (hasDigit) {
// //         final parsedNumber = _parseNumber(value);
// //         if (parsedNumber > 0 || value.contains('.')) {
// //           return formatNumber(parsedNumber);
// //         }
// //       }
// //       return value;
// //     }

// //     if (value is num) {
// //       return formatNumber(value);
// //     }

// //     final s = value.toString();
// //     if (s.length > 50) {
// //       return s.substring(0, 50) + '...';
// //     }
// //     return s;
// //   }

// //   bool _isEditableInTable(String key) {
// //     final editableKeys = [
// //       'الخصم',
// //       'discount',
// //       'مبلغ الكمبيالة',
// //       'promissory_note_amount',
// //     ];
// //     return editableKeys.contains(key);
// //   }

// //   TextEditingController? _getControllerForKey(String key) {
// //     switch (key) {
// //       case 'الخصم':
// //       case 'discount':
// //         return discountController;
// //       case 'مبلغ الكمبيالة':
// //       case 'promissory_note_amount':
// //         return promissoryNoteAmountController;
// //       default:
// //         return null;
// //     }
// //   }

// //   // ✅ اختيار تاريخ من DatePicker
// //   Future<void> _selectDate(
// //     BuildContext context,
// //     TextEditingController controller,
// //   ) async {
// //     final DateTime? picked = await showDatePicker(
// //       context: context,
// //       initialDate: DateTime.now(),
// //       firstDate: DateTime(2000),
// //       lastDate: DateTime(2100),
// //     );
// //     if (picked != null) {
// //       setState(() {
// //         controller.text = DateFormat('yyyy-MM-dd').format(picked);
// //       });
// //       if (identical(controller, bondDateController)) {
// //         _updateBondExpiryDate();
// //       }
// //     }
// //   }

// //   // ✅ حقل تاريخ
// //   Widget _buildDateFieldRow(
// //     String label,
// //     TextEditingController controller, {
// //     bool isReadOnly = false,
// //   }) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             flex: 2,
// //             child: Text(
// //               label,
// //               style: const TextStyle(
// //                 fontFamily: 'Amiri',
// //                 fontSize: 14,
// //                 fontWeight: FontWeight.bold,
// //               ),
// //             ),
// //           ),
// //           Expanded(
// //             flex: 3,
// //             child: TextField(
// //               controller: controller,
// //               enabled: isEditing && !isReadOnly,
// //               readOnly: true,
// //               decoration: InputDecoration(
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(8.0),
// //                 ),
// //                 filled: isReadOnly,
// //                 fillColor: isReadOnly ? Colors.grey[200] : null,
// //                 suffixIcon:
// //                     (isEditing && !isReadOnly)
// //                         ? IconButton(
// //                           icon: const Icon(Icons.calendar_today),
// //                           onPressed: () => _selectDate(context, controller),
// //                         )
// //                         : null,
// //               ),
// //               style:
// //                   isReadOnly
// //                       ? const TextStyle(
// //                         fontWeight: FontWeight.bold,
// //                         color: Colors.black,
// //                       )
// //                       : null,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final detailsToShow =
// //         Map<String, dynamic>.from(calculatedValues)
// //           ..remove("customer_name")
// //           ..remove("total_due");
// //     final entries = detailsToShow.entries.toList();
// //     final rowCount = (entries.length / 5).ceil();

// //     return Scaffold(
// //       appBar: AppBar(
// //         centerTitle: true,
// //         title: const Text(
// //           'تفاصيل المهلة',
// //           style: TextStyle(
// //             fontFamily: 'Amiri',
// //             fontSize: 30,
// //             color: Colors.yellow,
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         foregroundColor: Colors.white,
// //         actions: [
// //           IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
// //         ],
// //       ),
// //       body: Stack(
// //         children: [
// //           SingleChildScrollView(
// //             padding: const EdgeInsets.all(16.0),
// //             child: Column(
// //               children: [
// //                 // ✅ بطاقة معلومات العميل
// //                 Card(
// //                   elevation: 3,
// //                   margin: const EdgeInsets.symmetric(vertical: 10),
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(12.0),
// //                     child: Column(
// //                       children: [
// //                         const Text(
// //                           "معلومات العميل",
// //                           style: TextStyle(
// //                             fontFamily: 'Amiri',
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.blue,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         _buildEditableRow("اسم العميل", customerNameController),
// //                         _buildEditableRow("رقم الهوية", idNumberController),
// //                         _buildEditableRow("رقم الجوال", phoneNumberController),
// //                       ],
// //                     ),
// //                   ),
// //                 ),

// //                 // ✅ بطاقة بيانات الكفيل
// //                 Card(
// //                   elevation: 3,
// //                   margin: const EdgeInsets.symmetric(vertical: 10),
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(12.0),
// //                     child: Column(
// //                       children: [
// //                         const Text(
// //                           "بيانات الكفيل",
// //                           style: TextStyle(
// //                             fontFamily: 'Amiri',
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.blue,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         _buildEditableRow(
// //                           "اسم الكفيل",
// //                           guarantorNameController,
// //                         ),
// //                         _buildEditableRow(
// //                           "رقم السجل",
// //                           guarantorRegistryController,
// //                         ),
// //                         _buildEditableRow(
// //                           "رقم جوال الكفيل",
// //                           guarantorPhoneController,
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),

// //                 // ✅ بطاقة تفاصيل السيارة
// //                 Card(
// //                   elevation: 3,
// //                   margin: const EdgeInsets.symmetric(vertical: 10),
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(12.0),
// //                     child: Column(
// //                       children: [
// //                         const Text(
// //                           "تفاصيل السيارة",
// //                           style: TextStyle(
// //                             fontFamily: 'Amiri',
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.blue,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         _buildEditableRow("نوع السيارة", carTypeController),
// //                         _buildEditableRow("الموديل", modelController),
// //                         _buildEditableRow(
// //                           "المواصفات",
// //                           specificationsController,
// //                         ),
// //                         _buildEditableRow("المالك", ownerController),
// //                       ],
// //                     ),
// //                   ),
// //                 ),

// //                 // جدول التفاصيل المحسوبة
// //                 Card(
// //                   elevation: 3,
// //                   margin: const EdgeInsets.symmetric(vertical: 10),
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(12.0),
// //                     child: Column(
// //                       children: [
// //                         const Text(
// //                           "تفاصيل الكمبيالة",
// //                           style: TextStyle(
// //                             fontFamily: 'Amiri',
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.blue,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         Table(
// //                           border: TableBorder.all(
// //                             color: const Color.fromARGB(255, 0, 0, 0),
// //                           ),
// //                           columnWidths: const {
// //                             0: FlexColumnWidth(1),
// //                             1: FlexColumnWidth(1),
// //                             2: FlexColumnWidth(1),
// //                             3: FlexColumnWidth(1),
// //                             4: FlexColumnWidth(1),
// //                           },
// //                           defaultVerticalAlignment:
// //                               TableCellVerticalAlignment.middle,
// //                           children: _buildTableRows(entries, rowCount),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),

// //                 // ✅ بطاقة الملاحظات والتواريخ
// //                 Card(
// //                   elevation: 3,
// //                   margin: const EdgeInsets.symmetric(vertical: 10),
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(12.0),
// //                     child: Column(
// //                       children: [
// //                         const Text(
// //                           "الملاحظات والتواريخ",
// //                           style: TextStyle(
// //                             fontFamily: 'Amiri',
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.blue,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         _buildEditableRow("الملاحظات", notesController),
// //                         // ✅ تاريخ السند
// //                         _buildDateFieldRow("تاريخ السند", bondDateController),
// //                         // ✅ تاريخ انتهاء السند (عرض فقط)
// //                         _buildDateFieldRow(
// //                           "تاريخ انتهاء السند",
// //                           bondExpiryDateController,
// //                           isReadOnly: true,
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),

// //                 if (isEditing)
// //                   Padding(
// //                     padding: const EdgeInsets.only(top: 20.0, bottom: 80.0),
// //                     child: ElevatedButton(
// //                       onPressed: _saveChanges,
// //                       style: ElevatedButton.styleFrom(
// //                         backgroundColor: Colors.green,
// //                         foregroundColor: Colors.white,
// //                         minimumSize: const Size(double.infinity, 50),
// //                         shape: RoundedRectangleBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                       ),
// //                       child: Text(
// //                         isSaving ? 'جاري الحفظ...' : 'حفظ التعديلات',
// //                         style: const TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontSize: 14,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             ),
// //           ),
// //           if (isSaving)
// //             const Center(
// //               child: CircularProgressIndicator(
// //                 valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
// //               ),
// //             ),
// //           if (showSuccessDialog)
// //             Center(
// //               child: Container(
// //                 width: MediaQuery.of(context).size.width * 0.8,
// //                 padding: const EdgeInsets.all(30),
// //                 decoration: BoxDecoration(
// //                   color: Colors.green[50],
// //                   borderRadius: BorderRadius.circular(20),
// //                   border: Border.all(color: Colors.green, width: 2),
// //                   boxShadow: const [
// //                     BoxShadow(
// //                       color: Colors.black26,
// //                       blurRadius: 15,
// //                       spreadRadius: 2,
// //                     ),
// //                   ],
// //                 ),
// //                 child: const Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Icon(Icons.check_circle, color: Colors.green, size: 70),
// //                     SizedBox(height: 20),
// //                     Text(
// //                       'تم حفظ التعديلات بنجاح!',
// //                       style: TextStyle(
// //                         fontFamily: 'Amiri',
// //                         fontSize: 14,
// //                         fontWeight: FontWeight.bold,
// //                         color: Colors.green,
// //                       ),
// //                       textAlign: TextAlign.center,
// //                     ),
// //                     SizedBox(height: 10),
// //                     Text(
// //                       'جاري التوجيه إلى صفحة العميل مرة اخرى...',
// //                       style: TextStyle(fontFamily: 'Amiri', fontSize: 14),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildEditableRow(String label, TextEditingController controller) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             flex: 2,
// //             child: Text(
// //               label,
// //               style: const TextStyle(
// //                 fontFamily: 'Amiri',
// //                 fontSize: 14,
// //                 fontWeight: FontWeight.bold,
// //               ),
// //             ),
// //           ),
// //           Expanded(
// //             flex: 3,
// //             child: TextField(
// //               controller: controller,
// //               enabled: isEditing,
// //               decoration: InputDecoration(
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(8.0),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   List<TableRow> _buildTableRows(
// //     List<MapEntry<String, dynamic>> entries,
// //     int rowCount,
// //   ) {
// //     final rows = <TableRow>[];
// //     for (int i = 0; i < rowCount; i++) {
// //       final startIdx = i * 5;
// //       rows.add(
// //         TableRow(
// //           decoration: BoxDecoration(color: Colors.grey.shade200),
// //           children: List.generate(5, (col) {
// //             final idx = startIdx + col;
// //             return idx < entries.length
// //                 ? _buildHeaderCell(entries[idx].key)
// //                 : _buildHeaderCell('');
// //           }),
// //         ),
// //       );
// //       rows.add(
// //         TableRow(
// //           children: List.generate(5, (col) {
// //             final idx = startIdx + col;
// //             if (idx >= entries.length) return _buildValueCell('', '', false);

// //             final key = entries[idx].key;
// //             final value = entries[idx].value;
// //             final isEditable = _isEditableInTable(key) && isEditing;

// //             if (key == 'الموديل' || key == 'model') {
// //               return _buildValueCell(key, _formatModel(value), isEditable);
// //             }

// //             if (key == 'إجمالي المستحق' || key == 'total_due') {
// //               return _buildDueValueCell(key, _formatDisplay(value));
// //             }

// //             String displayValue;
// //             if (key == 'رقم الهوية' || key == 'id_number' || key == 'search') {
// //               displayValue = value?.toString() ?? '-';
// //             } else {
// //               displayValue = _formatDisplay(value);
// //             }
// //             return _buildValueCell(key, displayValue, isEditable);
// //           }),
// //         ),
// //       );
// //     }
// //     return rows;
// //   }

// //   TableCell _buildHeaderCell(String text) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(10.0),
// //         child: Text(
// //           text,
// //           style: TextStyle(
// //             fontFamily: 'Amiri',
// //             fontSize: 16,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.blue.shade800,
// //           ),
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDueValueCell(String key, String text) {
// //     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
// //     double value = double.tryParse(cleanedText) ?? 0;

// //     Color textColor;
// //     if (value > 0) {
// //       textColor = Colors.red;
// //     } else if (value < 0) {
// //       textColor = Colors.green;
// //     } else {
// //       textColor = Colors.black;
// //     }

// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(10.0),
// //         child: Text(
// //           text,
// //           style: TextStyle(
// //             fontFamily: 'Amiri',
// //             fontSize: 14,
// //             fontWeight: FontWeight.bold,
// //             color: textColor,
// //           ),
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildValueCell(String key, String text, bool isEditable) {
// //     if (isEditable) {
// //       final controller = _getControllerForKey(key);
// //       return TableCell(
// //         child: Padding(
// //           padding: const EdgeInsets.all(4.0),
// //           child: TextField(
// //             controller: controller,
// //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// //             decoration: InputDecoration(
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(6.0),
// //               ),
// //               contentPadding: const EdgeInsets.symmetric(
// //                 horizontal: 8.0,
// //                 vertical: 4.0,
// //               ),
// //               filled: true,
// //               fillColor: Colors.yellow[50],
// //             ),
// //             style: const TextStyle(
// //               fontFamily: 'Amiri',
// //               fontSize: 14,
// //               fontWeight: FontWeight.bold,
// //               color: Colors.blue,
// //             ),
// //             textAlign: TextAlign.center,
// //           ),
// //         ),
// //       );
// //     }

// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(10.0),
// //         child: Text(
// //           text,
// //           style: const TextStyle(
// //             fontFamily: 'Amiri',
// //             fontSize: 14,
// //             fontWeight: FontWeight.normal,
// //             color: Colors.black,
// //           ),
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/go_grace.dart';

// class GraceShowEdit extends StatefulWidget {
//   final String customerId;
//   final Map<String, dynamic> carDetails;
//   final VoidCallback moveToExpired;

//   const GraceShowEdit({
//     super.key,
//     required this.customerId,
//     required this.carDetails,
//     required this.moveToExpired,
//   });

//   @override
//   _GraceShowEditState createState() => _GraceShowEditState();
// }

// class _GraceShowEditState extends State<GraceShowEdit> {
//   late TextEditingController customerNameController;
//   late TextEditingController carTypeController;
//   late TextEditingController modelController;
//   late TextEditingController specificationsController;
//   late TextEditingController ownerController;
//   late TextEditingController notesController;
//   late TextEditingController idNumberController;

//   // ✅ حقول جديدة
//   late TextEditingController phoneNumberController;
//   late TextEditingController guarantorNameController;
//   late TextEditingController guarantorRegistryController;
//   late TextEditingController guarantorPhoneController;
//   late TextEditingController bondDateController;
//   late TextEditingController bondExpiryDateController;

//   // Controllers للحقول القابلة للتعديل في الجدول
//   late TextEditingController discountController;
//   late TextEditingController promissoryNoteAmountController;

//   bool isEditing = false;
//   bool isSaving = false;
//   bool showSuccessDialog = false;

//   // متغيرات للحسابات
//   Map<String, dynamic> calculatedValues = {};

//   // ✅ قائمة الحقول المطلوبة بالترتيب مع أسمائها العربية وما يقابلها في الفايربيز
//   final List<Map<String, String>> _tableFields = [
//     {"label": "نوع السيارة", "keys": "car_type,نوع السيارة"},
//     {"label": "الموديل", "keys": "model,الموديل"},
//     {"label": "المواصفات", "keys": "specifications,المواصفات"},
//     {"label": "العدد", "keys": "count,العدد"},
//     {"label": "سعر السيارة", "keys": "car_price,سعر السيارة"},
//     {
//       "label": "اجمالى المبلغ",
//       "keys": "total_amount,المبلغ الاجمالى,اجمالى المبلغ",
//     },
//     {"label": "المالك", "keys": "owner,المالك"},
//     {"label": "رقم الكمبيالة", "keys": "promissory_note_number,رقم الكمبيالة"},
//     {
//       "label": "تاريخ الكمبيالة",
//       "keys": "promissory_note_date,تاريخ الكمبيالة",
//     },
//     {"label": "تاريخ الاستحقاق", "keys": "due_date,تاريخ الاستحقاق"},
//     {
//       "label": "مبلغ الكمبيالة",
//       "keys": "promissory_note_amount,مبلغ الكمبيالة",
//     },
//     {"label": "المقدم", "keys": "down_payment,المقدم"},
//     {"label": "الخصم", "keys": "discount,الخصم"},
//     {
//       "label": "صافى الكمبيالة",
//       "keys": "net_promissory_note,صافي الكمبيالة,صافى الكمبيالة",
//     },
//     {"label": "عدد الدفعات", "keys": "installments_count,عدد الدفعات"},
//     {
//       "label": "المدة بالاشهر",
//       "keys": "duration_months,عدد الاشهر,المدة بالاشهر",
//     },
//     {"label": "المدة بالسنوات", "keys": "duration_years,المدة بالسنوات"},
//     {
//       "label": "اجمالى المدفوع",
//       "keys": "total_paid,إجمالي المدفوع,اجمالى المدفوع",
//     },
//     {
//       "label": "اجمالى المتبقى",
//       "keys": "total_remaining,إجمالي المتبقي,اجمالى المتبقى",
//     },
//     {
//       "label": "اجمالى المستحق",
//       "keys": "total_due,إجمالي المستحق,اجمالى المستحق",
//     },
//     {"label": "الربح الشهرى", "keys": "monthly_profit,الربح الشهرى"},
//     {
//       "label": "الربح السنوى",
//       "keys": "annual_profit,الربح السنوي,الربح السنوى",
//     },
//     {"label": "النسبة المئوية", "keys": "percentage,النسبة المئوية"},
//     {"label": "اجمالى الربح", "keys": "total_profit,اجمالى الربح,إجمالي الربح"},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//     _initializeCalculatedValues();
//   }

//   String _formatModel(dynamic value) {
//     if (value == null) return '-';

//     try {
//       if (value is int) {
//         return value.toString();
//       } else if (value is double) {
//         return value.toInt().toString();
//       } else if (value is String) {
//         final trimmed = value.trim();
//         final number = double.tryParse(trimmed);
//         if (number != null) {
//           return number.toInt().toString();
//         }
//         return trimmed;
//       } else if (value is Timestamp) {
//         return DateFormat('yyyy-MM-dd').format(value.toDate());
//       }
//       return value.toString();
//     } catch (e) {
//       return value.toString();
//     }
//   }

//   void _initializeControllers() {
//     customerNameController = TextEditingController(
//       text: widget.carDetails["customer_name"] ?? "غير معروف",
//     );
//     carTypeController = TextEditingController(
//       text:
//           widget.carDetails["نوع السيارة"] ??
//           widget.carDetails["car_type"] ??
//           "",
//     );
//     modelController = TextEditingController(
//       text: widget.carDetails["الموديل"] ?? widget.carDetails["model"] ?? "",
//     );
//     specificationsController = TextEditingController(
//       text:
//           widget.carDetails["المواصفات"] ??
//           widget.carDetails["specifications"] ??
//           "",
//     );
//     ownerController = TextEditingController(
//       text: widget.carDetails["المالك"] ?? widget.carDetails["owner"] ?? "",
//     );
//     notesController = TextEditingController(
//       text: widget.carDetails["الملاحظات"] ?? widget.carDetails["notes"] ?? "",
//     );
//     idNumberController = TextEditingController(
//       text:
//           widget.carDetails["رقم الهوية"] ??
//           widget.carDetails["id_number"] ??
//           widget.carDetails["search"] ??
//           "",
//     );

//     // ✅ حقول جديدة
//     phoneNumberController = TextEditingController(
//       text:
//           widget.carDetails["phone_number"] ??
//           widget.carDetails["رقم الجوال"] ??
//           "",
//     );
//     guarantorNameController = TextEditingController(
//       text:
//           widget.carDetails["guarantor_name"] ??
//           widget.carDetails["اسم الكفيل"] ??
//           "",
//     );
//     guarantorRegistryController = TextEditingController(
//       text:
//           widget.carDetails["guarantor_registry"] ??
//           widget.carDetails["رقم السجل"] ??
//           "",
//     );
//     guarantorPhoneController = TextEditingController(
//       text:
//           widget.carDetails["guarantor_phone"] ??
//           widget.carDetails["رقم جوال الكفيل"] ??
//           "",
//     );
//     bondDateController = TextEditingController(
//       text:
//           widget.carDetails["bond_date"] ??
//           widget.carDetails["تاريخ السند"] ??
//           "",
//     );
//     bondExpiryDateController = TextEditingController(
//       text:
//           widget.carDetails["bond_expiry_date"] ??
//           widget.carDetails["تاريخ انتهاء السند"] ??
//           "",
//     );

//     // تهيئة controllers للحقول القابلة للتعديل
//     discountController = TextEditingController(
//       text:
//           _parseNumber(
//             widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
//           ).toString(),
//     );

//     promissoryNoteAmountController = TextEditingController(
//       text:
//           _parseNumber(
//             widget.carDetails["promissory_note_amount"] ??
//                 widget.carDetails["مبلغ الكمبيالة"] ??
//                 0,
//           ).toString(),
//     );

//     // ✅ إضافة listeners مرة واحدة فقط
//     discountController.addListener(_recalculate);
//     promissoryNoteAmountController.addListener(_recalculate);
//     bondDateController.addListener(_updateBondExpiryDate);

//     // ✅ حساب تاريخ الانتهاء لو موجود تاريخ السند
//     if (bondDateController.text.isNotEmpty) {
//       _updateBondExpiryDate();
//     }
//   }

//   // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
//   void _updateBondExpiryDate() {
//     final dateText = bondDateController.text.trim();
//     if (dateText.isEmpty) {
//       if (mounted) {
//         setState(() => bondExpiryDateController.text = '');
//       }
//       return;
//     }

//     try {
//       final startDate = DateTime.parse(dateText);
//       final expiryDate = DateTime(
//         startDate.year + 4,
//         startDate.month,
//         startDate.day,
//       );
//       if (mounted) {
//         setState(() {
//           bondExpiryDateController.text = DateFormat(
//             'yyyy-MM-dd',
//           ).format(expiryDate);
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => bondExpiryDateController.text = '');
//       }
//     }
//   }

//   void _initializeCalculatedValues() {
//     calculatedValues = Map<String, dynamic>.from(widget.carDetails);

//     final bool hasDueKey =
//         calculatedValues.containsKey("total_due") ||
//         calculatedValues.containsKey("إجمالي المستحق");

//     if (!hasDueKey) {
//       double netBill = _parseNumber(
//         calculatedValues["net_promissory_note"] ??
//             calculatedValues["صافي الكمبيالة"] ??
//             0,
//       );
//       double totalPaid = _parseNumber(
//         calculatedValues["total_paid"] ??
//             calculatedValues["إجمالي المدفوع"] ??
//             0,
//       );
//       double totalDue = netBill - totalPaid;
//       calculatedValues["total_due"] = totalDue;
//       calculatedValues["إجمالي المستحق"] = totalDue;
//     }
//   }

//   @override
//   void dispose() {
//     customerNameController.dispose();
//     carTypeController.dispose();
//     modelController.dispose();
//     specificationsController.dispose();
//     ownerController.dispose();
//     notesController.dispose();
//     idNumberController.dispose();
//     phoneNumberController.dispose();
//     guarantorNameController.dispose();
//     guarantorRegistryController.dispose();
//     guarantorPhoneController.dispose();
//     bondDateController.dispose();
//     bondExpiryDateController.dispose();
//     discountController.dispose();
//     promissoryNoteAmountController.dispose();
//     super.dispose();
//   }

//   // ✅ استرجاع قيمة أساسية من بيانات العميل
//   double _getBaseValue(List<String> keys) {
//     for (final key in keys) {
//       if (widget.carDetails.containsKey(key)) {
//         return _parseNumber(widget.carDetails[key]);
//       }
//     }
//     return 0;
//   }

//   void _recalculate() {
//     if (!isEditing) return;

//     setState(() {
//       double discount = _parseNumber(discountController.text);
//       double promissoryNoteAmount = _parseNumber(
//         promissoryNoteAmountController.text,
//       );

//       double totalAmount = _getBaseValue([
//         "total_amount",
//         "المبلغ الاجمالى",
//         "totalAmount",
//         "المبلغ الإجمالي",
//       ]);
//       double months = _getBaseValue([
//         "duration_months",
//         "عدد الاشهر",
//         "عدد الأشهر",
//         "durationMonths",
//       ]);
//       double totalPaid = _getBaseValue([
//         "total_paid",
//         "إجمالي المدفوع",
//         "totalPaid",
//       ]);

//       double netPromissoryNote = promissoryNoteAmount - discount;
//       double totalRemaining = netPromissoryNote - totalPaid;

//       calculatedValues["discount"] = discount;
//       calculatedValues["الخصم"] = discount;
//       calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
//       calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
//       calculatedValues["net_promissory_note"] = netPromissoryNote;
//       calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
//       calculatedValues["total_remaining"] = totalRemaining;
//       calculatedValues["إجمالي المتبقي"] = totalRemaining;
//       calculatedValues["total_due"] = totalRemaining;
//       calculatedValues["إجمالي المستحق"] = totalRemaining;

//       if (totalAmount == 0 && months == 0) {
//         return;
//       }

//       double totalProfit = netPromissoryNote - totalAmount;
//       double monthlyProfit = months > 0 ? totalProfit / months : 0;
//       double annualProfit = monthlyProfit * 12;
//       double percentage =
//           totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;

//       calculatedValues["total_profit"] = totalProfit;
//       calculatedValues["اجمالى الربح"] = totalProfit;
//       calculatedValues["monthly_profit"] = monthlyProfit;
//       calculatedValues["الربح الشهرى"] = monthlyProfit;
//       calculatedValues["annual_profit"] = annualProfit;
//       calculatedValues["الربح السنوي"] = annualProfit;
//       calculatedValues["percentage"] = percentage;
//       calculatedValues["النسبة المئوية"] = percentage;
//     });
//   }

//   void _toggleEditing() {
//     setState(() {
//       isEditing = !isEditing;
//     });
//   }

//   Future<void> _saveChanges() async {
//     if (isSaving) return;
//     setState(() => isSaving = true);

//     try {
//       Map<String, dynamic> updateData = {
//         "customer_name": customerNameController.text,
//         "car_type": carTypeController.text,
//         "model": modelController.text,
//         "specifications": specificationsController.text,
//         "owner": ownerController.text,
//         "notes": notesController.text,
//         "search": idNumberController.text,
//         "id_number": idNumberController.text,
//         "phone_number": phoneNumberController.text,
//         "guarantor_name": guarantorNameController.text,
//         "guarantor_registry": guarantorRegistryController.text,
//         "guarantor_phone": guarantorPhoneController.text,
//         "bond_date": bondDateController.text,
//         "bond_expiry_date": bondExpiryDateController.text,
//         "last_update": FieldValue.serverTimestamp(),
//       };

//       final calculatedKeys = [
//         "discount",
//         "promissory_note_amount",
//         "net_promissory_note",
//         "total_profit",
//         "monthly_profit",
//         "annual_profit",
//         "percentage",
//         "total_remaining",
//         "total_due",
//       ];
//       for (final key in calculatedKeys) {
//         final value = calculatedValues[key];
//         if (value != null) {
//           updateData[key] = value;
//         }
//       }

//       await FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId)
//           .update(updateData);

//       setState(() {
//         isSaving = false;
//         isEditing = false;
//         showSuccessDialog = true;
//       });

//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) Navigator.of(context, rootNavigator: true).pop();
//       });
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
//       );
//     }
//   }

//   String _normalizeDigits(String input) {
//     const arabicIndic = {
//       '٠': '0',
//       '١': '1',
//       '٢': '2',
//       '٣': '3',
//       '٤': '4',
//       '٥': '5',
//       '٦': '6',
//       '٧': '7',
//       '٨': '8',
//       '٩': '9',
//     };
//     const easternArabicIndic = {
//       '۰': '0',
//       '۱': '1',
//       '۲': '2',
//       '۳': '3',
//       '۴': '4',
//       '۵': '5',
//       '۶': '6',
//       '۷': '7',
//       '۸': '8',
//       '۹': '9',
//     };

//     final b = StringBuffer();
//     for (int i = 0; i < input.length; i++) {
//       final ch = input[i];
//       if (arabicIndic.containsKey(ch)) {
//         b.write(arabicIndic[ch]);
//       } else if (easternArabicIndic.containsKey(ch)) {
//         b.write(easternArabicIndic[ch]);
//       } else {
//         b.write(ch);
//       }
//     }
//     return b.toString();
//   }

//   double _parseNumber(dynamic v) {
//     if (v == null) return 0;
//     if (v is num) return v.toDouble();
//     final s = v.toString().trim();
//     if (s.isEmpty) return 0;
//     final normalized = _normalizeDigits(s)
//         .replaceAll(' ', '')
//         .replaceAll('٬', '')
//         .replaceAll(',', '')
//         .replaceAll('٫', '.');
//     final cleaned = normalized.replaceAll(RegExp(r'[^0-9\.\-]'), '');
//     return double.tryParse(cleaned) ?? 0;
//   }

//   String formatNumber(dynamic value) {
//     try {
//       final number = _parseNumber(value);
//       return NumberFormat('#,###', 'ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   String _formatDisplay(dynamic value) {
//     if (value == null) return '-';
//     if (value is Timestamp)
//       return DateFormat('yyyy-MM-dd').format(value.toDate());
//     if (value is DateTime) return DateFormat('yyyy-MM-dd').format(value);

//     if (value is String) {
//       final trimmed = value.trim();
//       if (trimmed.isNotEmpty &&
//           (trimmed.contains('-') || trimmed.contains('/'))) {
//         try {
//           DateTime? parsed;
//           try {
//             parsed = DateFormat('yyyy-MM-dd').parse(trimmed);
//           } catch (_) {
//             try {
//               parsed = DateFormat('dd/MM/yyyy').parse(trimmed);
//             } catch (_) {
//               try {
//                 parsed = DateFormat('dd-MM-yyyy').parse(trimmed);
//               } catch (_) {
//                 parsed = null;
//               }
//             }
//           }
//           if (parsed != null) return DateFormat('yyyy-MM-dd').format(parsed);
//         } catch (_) {}
//       }

//       final hasDigit = RegExp(r'[0-9٠-٩۰-۹]').hasMatch(value);
//       if (hasDigit) {
//         final parsedNumber = _parseNumber(value);
//         if (parsedNumber > 0 || value.contains('.')) {
//           return formatNumber(parsedNumber);
//         }
//       }
//       return value;
//     }

//     if (value is num) return formatNumber(value);

//     final s = value.toString();
//     if (s.length > 50) return s.substring(0, 50) + '...';
//     return s;
//   }

//   bool _isEditableInTable(String key) {
//     final editableKeys = [
//       'الخصم',
//       'discount',
//       'مبلغ الكمبيالة',
//       'promissory_note_amount',
//     ];
//     return editableKeys.contains(key);
//   }

//   TextEditingController? _getControllerForKey(String key) {
//     switch (key) {
//       case 'الخصم':
//       case 'discount':
//         return discountController;
//       case 'مبلغ الكمبيالة':
//       case 'promissory_note_amount':
//         return promissoryNoteAmountController;
//       default:
//         return null;
//     }
//   }

//   Future<void> _selectDate(
//     BuildContext context,
//     TextEditingController controller,
//   ) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         controller.text = DateFormat('yyyy-MM-dd').format(picked);
//       });
//       if (identical(controller, bondDateController)) {
//         _updateBondExpiryDate();
//       }
//     }
//   }

//   Widget _buildDateFieldRow(
//     String label,
//     TextEditingController controller, {
//     bool isReadOnly = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: TextField(
//               controller: controller,
//               enabled: isEditing && !isReadOnly,
//               readOnly: true,
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 filled: isReadOnly,
//                 fillColor: isReadOnly ? Colors.grey[200] : null,
//                 suffixIcon:
//                     (isEditing && !isReadOnly)
//                         ? IconButton(
//                           icon: const Icon(Icons.calendar_today),
//                           onPressed: () => _selectDate(context, controller),
//                         )
//                         : null,
//               ),
//               style:
//                   isReadOnly
//                       ? const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black,
//                       )
//                       : null,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ✅ دالة لاستخراج القيمة من carDetails بناء على قائمة المفاتيح
//   dynamic _getTableValue(String keysString) {
//     final keys = keysString.split(',');
//     for (final key in keys) {
//       if (calculatedValues.containsKey(key)) {
//         return calculatedValues[key];
//       }
//     }
//     return null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ✅ بناء قائمة الحقول المطلوبة فقط
//     final List<MapEntry<String, dynamic>> entries =
//         _tableFields.map((field) {
//           return MapEntry(field["label"]!, _getTableValue(field["keys"]!));
//         }).toList();

//     final rowCount = (entries.length / 5).ceil();

//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'تفاصيل المهلة',
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 30,
//             color: Colors.yellow,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
//         ],
//       ),
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 // بطاقة معلومات العميل
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "معلومات العميل",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow("اسم العميل", customerNameController),
//                         _buildEditableRow("رقم الهوية", idNumberController),
//                         _buildEditableRow("رقم الجوال", phoneNumberController),
//                       ],
//                     ),
//                   ),
//                 ),

//                 // بطاقة بيانات الكفيل
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "بيانات الكفيل",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow(
//                           "اسم الكفيل",
//                           guarantorNameController,
//                         ),
//                         _buildEditableRow(
//                           "رقم السجل",
//                           guarantorRegistryController,
//                         ),
//                         _buildEditableRow(
//                           "رقم جوال الكفيل",
//                           guarantorPhoneController,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 // بطاقة تفاصيل السيارة
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "تفاصيل السيارة",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow("نوع السيارة", carTypeController),
//                         _buildEditableRow("الموديل", modelController),
//                         _buildEditableRow(
//                           "المواصفات",
//                           specificationsController,
//                         ),
//                         _buildEditableRow("المالك", ownerController),
//                       ],
//                     ),
//                   ),
//                 ),

//                 // ✅ جدول التفاصيل (بالحقول المطلوبة فقط)
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "تفاصيل الكمبيالة",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         Table(
//                           border: TableBorder.all(
//                             color: const Color.fromARGB(255, 0, 0, 0),
//                           ),
//                           columnWidths: const {
//                             0: FlexColumnWidth(1),
//                             1: FlexColumnWidth(1),
//                             2: FlexColumnWidth(1),
//                             3: FlexColumnWidth(1),
//                             4: FlexColumnWidth(1),
//                           },
//                           defaultVerticalAlignment:
//                               TableCellVerticalAlignment.middle,
//                           children: _buildTableRows(entries, rowCount),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 // بطاقة الملاحظات والتواريخ
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "الملاحظات والتواريخ",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow("الملاحظات", notesController),
//                         _buildDateFieldRow("تاريخ السند", bondDateController),
//                         _buildDateFieldRow(
//                           "تاريخ انتهاء السند",
//                           bondExpiryDateController,
//                           isReadOnly: true,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 if (isEditing)
//                   Padding(
//                     padding: const EdgeInsets.only(top: 20.0, bottom: 80.0),
//                     child: ElevatedButton(
//                       onPressed: _saveChanges,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         foregroundColor: Colors.white,
//                         minimumSize: const Size(double.infinity, 50),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: Text(
//                         isSaving ? 'جاري الحفظ...' : 'حفظ التعديلات',
//                         style: const TextStyle(
//                           fontFamily: 'Amiri',
//                           fontSize: 14,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           if (isSaving)
//             const Center(
//               child: CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
//               ),
//             ),
//           if (showSuccessDialog)
//             Center(
//               child: Container(
//                 width: MediaQuery.of(context).size.width * 0.8,
//                 padding: const EdgeInsets.all(30),
//                 decoration: BoxDecoration(
//                   color: Colors.green[50],
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: Colors.green, width: 2),
//                   boxShadow: const [
//                     BoxShadow(
//                       color: Colors.black26,
//                       blurRadius: 15,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: const Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.check_circle, color: Colors.green, size: 70),
//                     SizedBox(height: 20),
//                     Text(
//                       'تم حفظ التعديلات بنجاح!',
//                       style: TextStyle(
//                         fontFamily: 'Amiri',
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.green,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     SizedBox(height: 10),
//                     Text(
//                       'جاري التوجيه إلى صفحة العميل مرة اخرى...',
//                       style: TextStyle(fontFamily: 'Amiri', fontSize: 14),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEditableRow(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: TextField(
//               controller: controller,
//               enabled: isEditing,
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   List<TableRow> _buildTableRows(
//     List<MapEntry<String, dynamic>> entries,
//     int rowCount,
//   ) {
//     final rows = <TableRow>[];
//     for (int i = 0; i < rowCount; i++) {
//       final startIdx = i * 5;
//       rows.add(
//         TableRow(
//           decoration: BoxDecoration(color: Colors.grey.shade200),
//           children: List.generate(5, (col) {
//             final idx = startIdx + col;
//             return idx < entries.length
//                 ? _buildHeaderCell(entries[idx].key)
//                 : _buildHeaderCell('');
//           }),
//         ),
//       );
//       rows.add(
//         TableRow(
//           children: List.generate(5, (col) {
//             final idx = startIdx + col;
//             if (idx >= entries.length) return _buildValueCell('', '', false);

//             final key = entries[idx].key;
//             final value = entries[idx].value;
//             final isEditable = _isEditableInTable(key) && isEditing;

//             if (key == 'الموديل') {
//               return _buildValueCell(key, _formatModel(value), isEditable);
//             }

//             if (key == 'اجمالى المستحق') {
//               return _buildDueValueCell(key, _formatDisplay(value));
//             }

//             String displayValue;
//             if (key == 'رقم الهوية') {
//               displayValue = value?.toString() ?? '-';
//             } else {
//               displayValue = _formatDisplay(value);
//             }
//             return _buildValueCell(key, displayValue, isEditable);
//           }),
//         ),
//       );
//     }
//     return rows;
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Text(
//           text,
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: Colors.blue.shade800,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }

//   TableCell _buildDueValueCell(String key, String text) {
//     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
//     double value = double.tryParse(cleanedText) ?? 0;

//     Color textColor =
//         value > 0 ? Colors.red : (value < 0 ? Colors.green : Colors.black);

//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Text(
//           text,
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 14,
//             fontWeight: FontWeight.bold,
//             color: textColor,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }

//   TableCell _buildValueCell(String key, String text, bool isEditable) {
//     if (isEditable) {
//       final controller = _getControllerForKey(key);
//       return TableCell(
//         child: Padding(
//           padding: const EdgeInsets.all(4.0),
//           child: TextField(
//             controller: controller,
//             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//             decoration: InputDecoration(
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(6.0),
//               ),
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 8.0,
//                 vertical: 4.0,
//               ),
//               filled: true,
//               fillColor: Colors.yellow[50],
//             ),
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       );
//     }

//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Text(
//           text,
//           style: const TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 14,
//             fontWeight: FontWeight.normal,
//             color: Colors.black,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/go_grace.dart';

// class GraceShowEdit extends StatefulWidget {
//   final String customerId;
//   final Map<String, dynamic> carDetails;
//   final VoidCallback moveToExpired;

//   const GraceShowEdit({
//     super.key,
//     required this.customerId,
//     required this.carDetails,
//     required this.moveToExpired,
//   });

//   @override
//   _GraceShowEditState createState() => _GraceShowEditState();
// }

// class _GraceShowEditState extends State<GraceShowEdit> {
//   late TextEditingController customerNameController;
//   late TextEditingController carTypeController;
//   late TextEditingController modelController;
//   late TextEditingController specificationsController;
//   late TextEditingController ownerController;
//   late TextEditingController notesController;
//   late TextEditingController idNumberController;

//   // حقول إضافية
//   late TextEditingController phoneNumberController;
//   late TextEditingController guarantorNameController;
//   late TextEditingController guarantorRegistryController;
//   late TextEditingController guarantorPhoneController;
//   late TextEditingController bondDateController;
//   late TextEditingController bondExpiryDateController;

//   // Controllers للحقول القابلة للتعديل في الجدول
//   late TextEditingController discountController;
//   late TextEditingController promissoryNoteAmountController;

//   bool isEditing = false;
//   bool isSaving = false;
//   bool showSuccessDialog = false;

//   // متغيرات للحسابات
//   Map<String, dynamic> calculatedValues = {};

//   // قائمة الحقول المطلوبة بالترتيب
//   final List<Map<String, String>> _tableFields = [
//     {"label": "نوع السيارة", "keys": "car_type,نوع السيارة"},
//     {"label": "الموديل", "keys": "model,الموديل"},
//     {"label": "المواصفات", "keys": "specifications,المواصفات"},
//     {"label": "العدد", "keys": "count,العدد,quantity"},
//     {"label": "سعر السيارة", "keys": "car_price,سعر السيارة"},
//     {
//       "label": "اجمالى المبلغ",
//       "keys": "total_amount,المبلغ الاجمالى,اجمالى المبلغ",
//     },
//     {"label": "المالك", "keys": "owner,المالك"},
//     {"label": "رقم الكمبيالة", "keys": "promissory_note_number,رقم الكمبيالة"},
//     {
//       "label": "تاريخ الكمبيالة",
//       "keys": "promissory_note_date,تاريخ الكمبيالة",
//     },
//     {"label": "تاريخ الاستحقاق", "keys": "due_date,تاريخ الاستحقاق"},
//     {
//       "label": "مبلغ الكمبيالة",
//       "keys": "promissory_note_amount,مبلغ الكمبيالة",
//     },
//     {"label": "المقدم", "keys": "down_payment,المقدم,advance_payment"},
//     {"label": "الخصم", "keys": "discount,الخصم"},
//     {
//       "label": "صافى الكمبيالة",
//       "keys": "net_promissory_note,صافي الكمبيالة,صافى الكمبيالة",
//     },
//     {"label": "عدد الدفعات", "keys": "number_of_payments,عدد الدفعات"},
//     {
//       "label": "المدة بالاشهر",
//       "keys": "duration_months,عدد الاشهر,المدة بالاشهر",
//     },
//     {"label": "المدة بالسنوات", "keys": "duration_years,المدة بالسنوات"},
//     {
//       "label": "اجمالى المدفوع",
//       "keys": "total_paid,إجمالي المدفوع,اجمالى المدفوع",
//     },
//     {
//       "label": "اجمالى المتبقى",
//       "keys": "total_remaining,إجمالي المتبقي,اجمالى المتبقى",
//     },
//     {
//       "label": "اجمالى المستحق",
//       "keys": "total_due,إجمالي المستحق,اجمالى المستحق",
//     },
//     {"label": "الربح الشهرى", "keys": "monthly_profit,الربح الشهرى"},
//     {
//       "label": "الربح السنوى",
//       "keys": "annual_profit,الربح السنوي,الربح السنوى",
//     },
//     {"label": "النسبة المئوية", "keys": "percentage,النسبة المئوية"},
//     {"label": "اجمالى الربح", "keys": "total_profit,اجمالى الربح,إجمالي الربح"},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//     _initializeCalculatedValues();
//   }

//   String _formatModel(dynamic value) {
//     if (value == null) return '-';
//     try {
//       if (value is int) return value.toString();
//       if (value is double) return value.toInt().toString();
//       if (value is String) {
//         final trimmed = value.trim();
//         final number = double.tryParse(trimmed);
//         if (number != null) return number.toInt().toString();
//         return trimmed;
//       }
//       if (value is Timestamp) {
//         return DateFormat('yyyy-MM-dd').format(value.toDate());
//       }
//       return value.toString();
//     } catch (e) {
//       return value.toString();
//     }
//   }

//   void _initializeControllers() {
//     customerNameController = TextEditingController(
//       text: widget.carDetails["customer_name"] ?? "غير معروف",
//     );
//     carTypeController = TextEditingController(
//       text:
//           widget.carDetails["car_type"] ??
//           widget.carDetails["نوع السيارة"] ??
//           "",
//     );
//     modelController = TextEditingController(
//       text: widget.carDetails["model"] ?? widget.carDetails["الموديل"] ?? "",
//     );
//     specificationsController = TextEditingController(
//       text:
//           widget.carDetails["specifications"] ??
//           widget.carDetails["المواصفات"] ??
//           "",
//     );
//     ownerController = TextEditingController(
//       text: widget.carDetails["owner"] ?? widget.carDetails["المالك"] ?? "",
//     );
//     notesController = TextEditingController(
//       text: widget.carDetails["notes"] ?? widget.carDetails["الملاحظات"] ?? "",
//     );
//     idNumberController = TextEditingController(
//       text:
//           widget.carDetails["id_number"] ??
//           widget.carDetails["search"] ??
//           widget.carDetails["رقم الهوية"] ??
//           "",
//     );

//     phoneNumberController = TextEditingController(
//       text:
//           widget.carDetails["phone_number"] ??
//           widget.carDetails["رقم الجوال"] ??
//           "",
//     );
//     guarantorNameController = TextEditingController(
//       text:
//           widget.carDetails["guarantor_name"] ??
//           widget.carDetails["اسم الكفيل"] ??
//           "",
//     );
//     guarantorRegistryController = TextEditingController(
//       text:
//           widget.carDetails["guarantor_registry"] ??
//           widget.carDetails["رقم السجل"] ??
//           "",
//     );
//     guarantorPhoneController = TextEditingController(
//       text:
//           widget.carDetails["guarantor_phone"] ??
//           widget.carDetails["رقم جوال الكفيل"] ??
//           "",
//     );
//     bondDateController = TextEditingController(
//       text:
//           widget.carDetails["bond_date"] ??
//           widget.carDetails["تاريخ السند"] ??
//           "",
//     );
//     bondExpiryDateController = TextEditingController(
//       text:
//           widget.carDetails["bond_expiry_date"] ??
//           widget.carDetails["تاريخ انتهاء السند"] ??
//           "",
//     );

//     discountController = TextEditingController(
//       text:
//           _parseNumber(
//             widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
//           ).toString(),
//     );

//     promissoryNoteAmountController = TextEditingController(
//       text:
//           _parseNumber(
//             widget.carDetails["promissory_note_amount"] ??
//                 widget.carDetails["مبلغ الكمبيالة"] ??
//                 0,
//           ).toString(),
//     );

//     // إضافة listeners لإعادة حساب الأرباح فوراً عند التعديل
//     discountController.addListener(_recalculate);
//     promissoryNoteAmountController.addListener(_recalculate);
//     bondDateController.addListener(_updateBondExpiryDate);

//     if (bondDateController.text.isNotEmpty) {
//       _updateBondExpiryDate();
//     }
//   }

//   void _updateBondExpiryDate() {
//     final dateText = bondDateController.text.trim();
//     if (dateText.isEmpty) {
//       if (mounted) setState(() => bondExpiryDateController.text = '');
//       return;
//     }
//     try {
//       final startDate = DateTime.parse(dateText);
//       final expiryDate = DateTime(
//         startDate.year + 4,
//         startDate.month,
//         startDate.day,
//       );
//       if (mounted) {
//         setState(() {
//           bondExpiryDateController.text = DateFormat(
//             'yyyy-MM-dd',
//           ).format(expiryDate);
//         });
//       }
//     } catch (e) {
//       if (mounted) setState(() => bondExpiryDateController.text = '');
//     }
//   }

//   void _initializeCalculatedValues() {
//     calculatedValues = Map<String, dynamic>.from(widget.carDetails);

//     final bool hasDueKey =
//         calculatedValues.containsKey("total_due") ||
//         calculatedValues.containsKey("إجمالي المستحق");
//     if (!hasDueKey) {
//       double netBill = _parseNumber(
//         calculatedValues["net_promissory_note"] ??
//             calculatedValues["صافي الكمبيالة"] ??
//             0,
//       );
//       double totalPaid = _parseNumber(
//         calculatedValues["total_paid"] ??
//             calculatedValues["إجمالي المدفوع"] ??
//             0,
//       );
//       double totalDue = netBill - totalPaid;
//       calculatedValues["total_due"] = totalDue;
//       calculatedValues["إجمالي المستحق"] = totalDue;
//     }
//   }

//   @override
//   void dispose() {
//     customerNameController.dispose();
//     carTypeController.dispose();
//     modelController.dispose();
//     specificationsController.dispose();
//     ownerController.dispose();
//     notesController.dispose();
//     idNumberController.dispose();
//     phoneNumberController.dispose();
//     guarantorNameController.dispose();
//     guarantorRegistryController.dispose();
//     guarantorPhoneController.dispose();
//     bondDateController.dispose();
//     bondExpiryDateController.dispose();
//     discountController.dispose();
//     promissoryNoteAmountController.dispose();
//     super.dispose();
//   }

//   double _getBaseValue(List<String> keys) {
//     for (final key in keys) {
//       if (widget.carDetails.containsKey(key)) {
//         return _parseNumber(widget.carDetails[key]);
//       }
//     }
//     return 0;
//   }

//   // ✅ الدالة المعدلة: تعيد حساب الأرباح والنسب بناءً على القيم المدخلة حديثاً
//   void _recalculate() {
//     if (!isEditing) return;

//     setState(() {
//       double discount = _parseNumber(discountController.text);
//       double promissoryNoteAmount = _parseNumber(
//         promissoryNoteAmountController.text,
//       );

//       // جلب القيم الثابتة من بيانات السيارة الأساسية
//       double totalAmount = _getBaseValue([
//         "total_amount",
//         "المبلغ الاجمالى",
//         "totalAmount",
//         "المبلغ الإجمالي",
//         "اجمالى المبلغ",
//       ]);
//       double months = _getBaseValue([
//         "duration_months",
//         "عدد الاشهر",
//         "عدد الأشهر",
//         "durationMonths",
//         "المدة بالاشهر",
//       ]);
//       double totalPaid = _getBaseValue([
//         "total_paid",
//         "إجمالي المدفوع",
//         "totalPaid",
//         "اجمالى المدفوع",
//       ]);

//       double netPromissoryNote = promissoryNoteAmount - discount;
//       double totalRemaining = netPromissoryNote - totalPaid;

//       // تحديث الحقول الأساسية
//       calculatedValues["discount"] = discount;
//       calculatedValues["الخصم"] = discount;
//       calculatedValues["promissory_note_amount"] = promissoryNoteAmount;
//       calculatedValues["مبلغ الكمبيالة"] = promissoryNoteAmount;
//       calculatedValues["net_promissory_note"] = netPromissoryNote;
//       calculatedValues["صافي الكمبيالة"] = netPromissoryNote;
//       calculatedValues["total_remaining"] = totalRemaining;
//       calculatedValues["إجمالي المتبقي"] = totalRemaining;
//       calculatedValues["total_due"] = totalRemaining;
//       calculatedValues["إجمالي المستحق"] = totalRemaining;

//       // ✅ حساب الأرباح والنسبة المئوية بناءً على القيم الجديدة
//       if (totalAmount == 0 && months == 0) return;

//       double totalProfit = netPromissoryNote - totalAmount;
//       double monthlyProfit = months > 0 ? totalProfit / months : 0;
//       double annualProfit = monthlyProfit * 12;
//       double percentage =
//           totalAmount > 0 ? (annualProfit * 100) / totalAmount : 0;

//       calculatedValues["total_profit"] = totalProfit;
//       calculatedValues["اجمالى الربح"] = totalProfit;
//       calculatedValues["monthly_profit"] = monthlyProfit;
//       calculatedValues["الربح الشهرى"] = monthlyProfit;
//       calculatedValues["annual_profit"] = annualProfit;
//       calculatedValues["الربح السنوي"] = annualProfit;
//       calculatedValues["percentage"] = percentage;
//       calculatedValues["النسبة المئوية"] = percentage;
//     });
//   }

//   void _toggleEditing() {
//     setState(() {
//       isEditing = !isEditing;
//     });
//   }

//   Future<void> _saveChanges() async {
//     if (isSaving) return;
//     setState(() => isSaving = true);

//     try {
//       Map<String, dynamic> updateData = {
//         "customer_name": customerNameController.text,
//         "car_type": carTypeController.text,
//         "model": modelController.text,
//         "specifications": specificationsController.text,
//         "owner": ownerController.text,
//         "notes": notesController.text,
//         "search": idNumberController.text,
//         "id_number": idNumberController.text,
//         "phone_number": phoneNumberController.text,
//         "guarantor_name": guarantorNameController.text,
//         "guarantor_registry": guarantorRegistryController.text,
//         "guarantor_phone": guarantorPhoneController.text,
//         "bond_date": bondDateController.text,
//         "bond_expiry_date": bondExpiryDateController.text,
//         "last_update": FieldValue.serverTimestamp(),
//       };

//       final calculatedKeys = [
//         "discount",
//         "promissory_note_amount",
//         "net_promissory_note",
//         "total_profit",
//         "monthly_profit",
//         "annual_profit",
//         "percentage",
//         "total_remaining",
//         "total_due",
//       ];
//       for (final key in calculatedKeys) {
//         final value = calculatedValues[key];
//         if (value != null) {
//           updateData[key] = value;
//         }
//       }

//       await FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId)
//           .update(updateData);

//       setState(() {
//         isSaving = false;
//         isEditing = false;
//         showSuccessDialog = true;
//       });

//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) Navigator.of(context, rootNavigator: true).pop();
//       });
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
//       );
//     }
//   }

//   String _normalizeDigits(String input) {
//     const arabicIndic = {
//       '٠': '0',
//       '١': '1',
//       '٢': '2',
//       '٣': '3',
//       '٤': '4',
//       '٥': '5',
//       '٦': '6',
//       '٧': '7',
//       '٨': '8',
//       '٩': '9',
//     };
//     const easternArabicIndic = {
//       '۰': '0',
//       '۱': '1',
//       '۲': '2',
//       '۳': '3',
//       '۴': '4',
//       '۵': '5',
//       '۶': '6',
//       '۷': '7',
//       '۸': '8',
//       '۹': '9',
//     };
//     final b = StringBuffer();
//     for (int i = 0; i < input.length; i++) {
//       final ch = input[i];
//       if (arabicIndic.containsKey(ch)) {
//         b.write(arabicIndic[ch]);
//       } else if (easternArabicIndic.containsKey(ch)) {
//         b.write(easternArabicIndic[ch]);
//       } else {
//         b.write(ch);
//       }
//     }
//     return b.toString();
//   }

//   double _parseNumber(dynamic v) {
//     if (v == null) return 0;
//     if (v is num) return v.toDouble();
//     final s = v.toString().trim();
//     if (s.isEmpty) return 0;
//     final normalized = _normalizeDigits(s)
//         .replaceAll(' ', '')
//         .replaceAll('٬', '')
//         .replaceAll(',', '')
//         .replaceAll('٫', '.');
//     final cleaned = normalized.replaceAll(RegExp(r'[^0-9\.\-]'), '');
//     return double.tryParse(cleaned) ?? 0;
//   }

//   String formatNumber(dynamic value) {
//     try {
//       final number = _parseNumber(value);
//       return NumberFormat('#,###', 'ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   String _formatDisplay(dynamic value) {
//     if (value == null) return '-';
//     if (value is Timestamp)
//       return DateFormat('yyyy-MM-dd').format(value.toDate());
//     if (value is DateTime) return DateFormat('yyyy-MM-dd').format(value);

//     if (value is String) {
//       final trimmed = value.trim();
//       if (trimmed.isNotEmpty &&
//           (trimmed.contains('-') || trimmed.contains('/'))) {
//         try {
//           DateTime? parsed;
//           try {
//             parsed = DateFormat('yyyy-MM-dd').parse(trimmed);
//           } catch (_) {
//             try {
//               parsed = DateFormat('dd/MM/yyyy').parse(trimmed);
//             } catch (_) {
//               try {
//                 parsed = DateFormat('dd-MM-yyyy').parse(trimmed);
//               } catch (_) {
//                 parsed = null;
//               }
//             }
//           }
//           if (parsed != null) return DateFormat('yyyy-MM-dd').format(parsed);
//         } catch (_) {}
//       }
//       final hasDigit = RegExp(r'[0-9٠-٩۰-۹]').hasMatch(value);
//       if (hasDigit) {
//         final parsedNumber = _parseNumber(value);
//         if (parsedNumber > 0 || value.contains('.')) {
//           return formatNumber(parsedNumber);
//         }
//       }
//       return value;
//     }

//     if (value is num) return formatNumber(value);
//     final s = value.toString();
//     if (s.length > 50) return s.substring(0, 50) + '...';
//     return s;
//   }

//   bool _isEditableInTable(String key) {
//     final editableKeys = [
//       'الخصم',
//       'discount',
//       'مبلغ الكمبيالة',
//       'promissory_note_amount',
//     ];
//     return editableKeys.contains(key);
//   }

//   TextEditingController? _getControllerForKey(String key) {
//     switch (key) {
//       case 'الخصم':
//       case 'discount':
//         return discountController;
//       case 'مبلغ الكمبيالة':
//       case 'promissory_note_amount':
//         return promissoryNoteAmountController;
//       default:
//         return null;
//     }
//   }

//   Future<void> _selectDate(
//     BuildContext context,
//     TextEditingController controller,
//   ) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         controller.text = DateFormat('yyyy-MM-dd').format(picked);
//       });
//       if (identical(controller, bondDateController)) _updateBondExpiryDate();
//     }
//   }

//   Widget _buildDateFieldRow(
//     String label,
//     TextEditingController controller, {
//     bool isReadOnly = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: TextField(
//               controller: controller,
//               enabled: isEditing && !isReadOnly,
//               readOnly: true,
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 filled: isReadOnly,
//                 fillColor: isReadOnly ? Colors.grey[200] : null,
//                 suffixIcon:
//                     (isEditing && !isReadOnly)
//                         ? IconButton(
//                           icon: const Icon(Icons.calendar_today),
//                           onPressed: () => _selectDate(context, controller),
//                         )
//                         : null,
//               ),
//               style:
//                   isReadOnly
//                       ? const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black,
//                       )
//                       : null,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   dynamic _getTableValue(String keysString) {
//     final keys = keysString.split(',');
//     for (final key in keys) {
//       if (calculatedValues.containsKey(key) && calculatedValues[key] != null) {
//         return calculatedValues[key];
//       }
//     }
//     for (final key in keys) {
//       if (widget.carDetails.containsKey(key) &&
//           widget.carDetails[key] != null) {
//         return widget.carDetails[key];
//       }
//     }
//     return null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final List<MapEntry<String, dynamic>> entries =
//         _tableFields.map((field) {
//           return MapEntry(field["label"]!, _getTableValue(field["keys"]!));
//         }).toList();

//     final rowCount = (entries.length / 5).ceil();

//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'تفاصيل المهلة',
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 30,
//             color: Colors.yellow,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
//         ],
//       ),
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "معلومات العميل",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow("اسم العميل", customerNameController),
//                         _buildEditableRow("رقم الهوية", idNumberController),
//                         _buildEditableRow("رقم الجوال", phoneNumberController),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "بيانات الكفيل",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow(
//                           "اسم الكفيل",
//                           guarantorNameController,
//                         ),
//                         _buildEditableRow(
//                           "رقم السجل",
//                           guarantorRegistryController,
//                         ),
//                         _buildEditableRow(
//                           "رقم جوال الكفيل",
//                           guarantorPhoneController,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "تفاصيل السيارة",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow("نوع السيارة", carTypeController),
//                         _buildEditableRow("الموديل", modelController),
//                         _buildEditableRow(
//                           "المواصفات",
//                           specificationsController,
//                         ),
//                         _buildEditableRow("المالك", ownerController),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "تفاصيل الكمبيالة",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         Table(
//                           border: TableBorder.all(
//                             color: const Color.fromARGB(255, 0, 0, 0),
//                           ),
//                           columnWidths: const {
//                             0: FlexColumnWidth(1),
//                             1: FlexColumnWidth(1),
//                             2: FlexColumnWidth(1),
//                             3: FlexColumnWidth(1),
//                             4: FlexColumnWidth(1),
//                           },
//                           defaultVerticalAlignment:
//                               TableCellVerticalAlignment.middle,
//                           children: _buildTableRows(entries, rowCount),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Card(
//                   elevation: 3,
//                   margin: const EdgeInsets.symmetric(vertical: 10),
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       children: [
//                         const Text(
//                           "الملاحظات والتواريخ",
//                           style: TextStyle(
//                             fontFamily: 'Amiri',
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         _buildEditableRow("الملاحظات", notesController),
//                         _buildDateFieldRow("تاريخ السند", bondDateController),
//                         _buildDateFieldRow(
//                           "تاريخ انتهاء السند",
//                           bondExpiryDateController,
//                           isReadOnly: true,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 if (isEditing)
//                   Padding(
//                     padding: const EdgeInsets.only(top: 20.0, bottom: 80.0),
//                     child: ElevatedButton(
//                       onPressed: _saveChanges,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         foregroundColor: Colors.white,
//                         minimumSize: const Size(double.infinity, 50),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: Text(
//                         isSaving ? 'جاري الحفظ...' : 'حفظ التعديلات',
//                         style: const TextStyle(
//                           fontFamily: 'Amiri',
//                           fontSize: 14,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           if (isSaving)
//             const Center(
//               child: CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
//               ),
//             ),
//           if (showSuccessDialog)
//             Center(
//               child: Container(
//                 width: MediaQuery.of(context).size.width * 0.8,
//                 padding: const EdgeInsets.all(30),
//                 decoration: BoxDecoration(
//                   color: Colors.green[50],
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: Colors.green, width: 2),
//                   boxShadow: const [
//                     BoxShadow(
//                       color: Colors.black26,
//                       blurRadius: 15,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: const Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.check_circle, color: Colors.green, size: 70),
//                     SizedBox(height: 20),
//                     Text(
//                       'تم حفظ التعديلات بنجاح!',
//                       style: TextStyle(
//                         fontFamily: 'Amiri',
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.green,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     SizedBox(height: 10),
//                     Text(
//                       'جاري التوجيه إلى صفحة العميل مرة اخرى...',
//                       style: TextStyle(fontFamily: 'Amiri', fontSize: 14),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEditableRow(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: TextField(
//               controller: controller,
//               enabled: isEditing,
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   List<TableRow> _buildTableRows(
//     List<MapEntry<String, dynamic>> entries,
//     int rowCount,
//   ) {
//     final rows = <TableRow>[];
//     for (int i = 0; i < rowCount; i++) {
//       final startIdx = i * 5;
//       rows.add(
//         TableRow(
//           decoration: BoxDecoration(color: Colors.grey.shade200),
//           children: List.generate(5, (col) {
//             final idx = startIdx + col;
//             return idx < entries.length
//                 ? _buildHeaderCell(entries[idx].key)
//                 : _buildHeaderCell('');
//           }),
//         ),
//       );
//       rows.add(
//         TableRow(
//           children: List.generate(5, (col) {
//             final idx = startIdx + col;
//             if (idx >= entries.length) return _buildValueCell('', '', false);

//             final key = entries[idx].key;
//             final value = entries[idx].value;
//             final isEditable = _isEditableInTable(key) && isEditing;

//             if (key == 'الموديل')
//               return _buildValueCell(key, _formatModel(value), isEditable);
//             if (key == 'اجمالى المستحق')
//               return _buildDueValueCell(key, _formatDisplay(value));

//             String displayValue;
//             if (key == 'رقم الهوية') {
//               displayValue = value?.toString() ?? '-';
//             } else {
//               displayValue = _formatDisplay(value);
//             }
//             return _buildValueCell(key, displayValue, isEditable);
//           }),
//         ),
//       );
//     }
//     return rows;
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Text(
//           text,
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: Colors.blue.shade800,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }

//   TableCell _buildDueValueCell(String key, String text) {
//     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
//     double value = double.tryParse(cleanedText) ?? 0;
//     Color textColor =
//         value > 0 ? Colors.red : (value < 0 ? Colors.green : Colors.black);
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Text(
//           text,
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 14,
//             fontWeight: FontWeight.bold,
//             color: textColor,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }

//   TableCell _buildValueCell(String key, String text, bool isEditable) {
//     if (isEditable) {
//       final controller = _getControllerForKey(key);
//       return TableCell(
//         child: Padding(
//           padding: const EdgeInsets.all(4.0),
//           child: TextField(
//             controller: controller,
//             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//             decoration: InputDecoration(
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(6.0),
//               ),
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 8.0,
//                 vertical: 4.0,
//               ),
//               filled: true,
//               fillColor: Colors.yellow[50],
//             ),
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       );
//     }
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Text(
//           text,
//           style: const TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 14,
//             fontWeight: FontWeight.normal,
//             color: Colors.black,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/go_grace.dart';

class GraceShowEdit extends StatefulWidget {
  final String customerId;
  final Map<String, dynamic> carDetails;
  final VoidCallback moveToExpired;

  const GraceShowEdit({
    super.key,
    required this.customerId,
    required this.carDetails,
    required this.moveToExpired,
  });

  @override
  _GraceShowEditState createState() => _GraceShowEditState();
}

class _GraceShowEditState extends State<GraceShowEdit> {
  late TextEditingController customerNameController;
  late TextEditingController carTypeController;
  late TextEditingController modelController;
  late TextEditingController specificationsController;
  late TextEditingController ownerController;
  late TextEditingController notesController;
  late TextEditingController idNumberController;

  // حقول إضافية
  late TextEditingController phoneNumberController;
  late TextEditingController guarantorNameController;
  late TextEditingController guarantorRegistryController;
  late TextEditingController guarantorPhoneController;
  late TextEditingController bondDateController;
  late TextEditingController bondExpiryDateController;
  late TextEditingController customerCheckController;
  late TextEditingController customerMortgageController;
  late TextEditingController guarantorBondDateController;
  late TextEditingController guarantorBondExpiryDateController;
  late TextEditingController guarantorCheckController;
  late TextEditingController guarantorMortgageController;

  // Controllers للحقول القابلة للتعديل في الجدول
  late TextEditingController discountController;
  late TextEditingController promissoryNoteAmountController;

  bool isEditing = false;
  bool isSaving = false;
  bool showSuccessDialog = false;

  // متغيرات للحسابات
  Map<String, dynamic> calculatedValues = {};

  // قائمة الحقول المطلوبة بالترتيب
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
    customerNameController = TextEditingController(
      text: widget.carDetails["customer_name"] ?? "غير معروف",
    );
    carTypeController = TextEditingController(
      text:
          widget.carDetails["car_type"] ??
          widget.carDetails["نوع السيارة"] ??
          "",
    );
    modelController = TextEditingController(
      text: widget.carDetails["model"] ?? widget.carDetails["الموديل"] ?? "",
    );
    specificationsController = TextEditingController(
      text:
          widget.carDetails["specifications"] ??
          widget.carDetails["المواصفات"] ??
          "",
    );
    ownerController = TextEditingController(
      text: widget.carDetails["owner"] ?? widget.carDetails["المالك"] ?? "",
    );
    notesController = TextEditingController(
      text: widget.carDetails["notes"] ?? widget.carDetails["الملاحظات"] ?? "",
    );
    idNumberController = TextEditingController(
      text:
          widget.carDetails["id_number"] ??
          widget.carDetails["search"] ??
          widget.carDetails["رقم الهوية"] ??
          "",
    );

    phoneNumberController = TextEditingController(
      text:
          widget.carDetails["phone_number"] ??
          widget.carDetails["رقم الجوال"] ??
          "",
    );
    guarantorNameController = TextEditingController(
      text:
          widget.carDetails["guarantor_name"] ??
          widget.carDetails["اسم الكفيل"] ??
          "",
    );
    guarantorRegistryController = TextEditingController(
      text:
          widget.carDetails["guarantor_registry"] ??
          widget.carDetails["رقم السجل"] ??
          "",
    );
    guarantorPhoneController = TextEditingController(
      text:
          widget.carDetails["guarantor_phone"] ??
          widget.carDetails["رقم جوال الكفيل"] ??
          "",
    );
    bondDateController = TextEditingController(
      text:
          widget.carDetails["bond_date"] ??
          widget.carDetails["تاريخ السند"] ??
          "",
    );
    bondExpiryDateController = TextEditingController(
      text:
          widget.carDetails["bond_expiry_date"] ??
          widget.carDetails["تاريخ انتهاء السند"] ??
          "",
    );
    customerCheckController = TextEditingController(text: widget.carDetails["customer_check"]?.toString() ?? "");
    customerMortgageController = TextEditingController(text: widget.carDetails["customer_mortgage"]?.toString() ?? "");
    guarantorBondDateController = TextEditingController(text: widget.carDetails["guarantor_bond_date"]?.toString() ?? "");
    guarantorBondExpiryDateController = TextEditingController(text: widget.carDetails["guarantor_bond_expiry_date"]?.toString() ?? "");
    guarantorCheckController = TextEditingController(text: widget.carDetails["guarantor_check"]?.toString() ?? "");
    guarantorMortgageController = TextEditingController(text: widget.carDetails["guarantor_mortgage"]?.toString() ?? "");

    discountController = TextEditingController(
      text:
          _parseNumber(
            widget.carDetails["discount"] ?? widget.carDetails["الخصم"] ?? 0,
          ).toString(),
    );

    promissoryNoteAmountController = TextEditingController(
      text:
          _parseNumber(
            widget.carDetails["promissory_note_amount"] ??
                widget.carDetails["مبلغ الكمبيالة"] ??
                0,
          ).toString(),
    );

    // إضافة listeners لإعادة حساب الأرباح فوراً عند التعديل
    discountController.addListener(_recalculate);
    promissoryNoteAmountController.addListener(_recalculate);
    bondDateController.addListener(_updateBondExpiryDate);

    // ✅ listener إضافي لتحديث زر المسح
    bondDateController.addListener(_onBondDateChanged);

    if (bondDateController.text.isNotEmpty) {
      _updateBondExpiryDate();
    }
  }

  // ✅ دالة تحديث الواجهة عند تغيير تاريخ السند (لإظهار/إخفاء زر المسح)
  void _onBondDateChanged() {
    if (mounted) setState(() {});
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

    final bool hasDueKey =
        calculatedValues.containsKey("total_due") ||
        calculatedValues.containsKey("إجمالي المستحق");
    if (!hasDueKey) {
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
    bondDateController.removeListener(_onBondDateChanged);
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

  // ✅ الدالة المعدلة: تعيد حساب الأرباح والنسب بناءً على القيم المدخلة حديثاً
  void _recalculate() {
    if (!isEditing) return;

    setState(() {
      double discount = _parseNumber(discountController.text);
      double promissoryNoteAmount = _parseNumber(
        promissoryNoteAmountController.text,
      );

      // جلب القيم الثابتة من بيانات السيارة الأساسية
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

      // تحديث الحقول الأساسية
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

      // ✅ حساب الأرباح والنسبة المئوية بناءً على القيم الجديدة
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
          .collection("grace_periods")
          .doc(widget.customerId)
          .update(updateData);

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

  // ✅ حقل تاريخ مع زر مسح (X) + تقويم
  Widget _buildDateFieldRow(
    String label,
    TextEditingController controller, {
    bool isReadOnly = false,
  }) {
    // ✅ التحقق من وجود قيمة لعرض زر المسح
    final bool hasValue = controller.text.trim().isNotEmpty;
    final bool canClear = isEditing && !isReadOnly && hasValue;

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
                hintText: (isEditing && !isReadOnly) ? 'اختر تاريخ' : null,
                hintStyle: const TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.grey,
                ),
                // ✅ زر المسح (X) - يظهر فقط عند وجود قيمة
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
                // ✅ زر التقويم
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
          'تفاصيل المهلة',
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
                        _buildDateFieldRow("تاريخ السند", bondDateController),
                        _buildDateFieldRow("تاريخ انتهاء السند", bondExpiryDateController, isReadOnly: true),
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
