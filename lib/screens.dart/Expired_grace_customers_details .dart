// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/ex_grace_show_details.dart';

// class ExpiredGraceCustomersDetails extends StatefulWidget {
//   final String customerId;

//   const ExpiredGraceCustomersDetails({super.key, required this.customerId});

//   @override
//   _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
// }

// class _GraceCustomersDetailsState extends State<ExpiredGraceCustomersDetails> {
//   String customerName = "تحميل...";
//   double durationMonths = 0;
//   double monthlyPayment = 0.0;
//   double totalPaid = 0.0;
//   double totalRemaining = 0.0;
//   double totalDue = 0.0;
//   List<Map<String, dynamic>> payments = [];
//   Map<String, dynamic> carDetails = {};
//   bool isLoading = true;
//   bool isSaving = false;
//   bool showSuccessDialog = false;
//   bool isDeleteMode = false;
//   List<int> selectedPaymentsForDeletion =
//       []; // تخزين أرقام الدفعات المحددة للحذف
//   bool isDeleting = false;
//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   void _toggleDeleteMode() {
//     setState(() {
//       isDeleteMode = !isDeleteMode;
//       if (!isDeleteMode) {
//         selectedPaymentsForDeletion.clear();
//       }
//     });
//   }

//   void _togglePaymentSelection(int paymentNumber) {
//     setState(() {
//       if (selectedPaymentsForDeletion.contains(paymentNumber)) {
//         selectedPaymentsForDeletion.remove(paymentNumber);
//       } else {
//         selectedPaymentsForDeletion.add(paymentNumber);
//       }
//     });
//   }

//   Future<void> _deleteSelectedPayments() async {
//     if (selectedPaymentsForDeletion.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("⚠️ لم يتم تحديد أي دفعات للحذف")),
//       );
//       return;
//     }

//     // حفظ عدد الدفعات المحددة قبل الحذف
//     final int countToDelete = selectedPaymentsForDeletion.length;

//     bool confirm = await showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text("تأكيد الحذف"),
//             content: Text(
//               "هل أنت متأكد من حذف $countToDelete دفعة/دفعات؟\n"
//               "لا يمكن التراجع عن هذا الإجراء.",
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text("إلغاء"),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: const Text("حذف", style: TextStyle(color: Colors.red)),
//               ),
//             ],
//           ),
//     );

//     if (confirm != true) return;

//     setState(() {
//       isDeleting = true;
//     });

//     try {
//       // 1. تصفية الدفعات لإزالة المحددة
//       List<Map<String, dynamic>> updatedPayments =
//           payments
//               .where(
//                 (payment) =>
//                     !selectedPaymentsForDeletion.contains(
//                       payment["month_number"],
//                     ),
//               )
//               .toList();

//       // 2. إعادة ترقيم الدفعات المتبقية
//       for (int i = 0; i < updatedPayments.length; i++) {
//         updatedPayments[i]["month_number"] = i + 1;
//       }

//       // 3. تحديث عدد الدفعات
//       double newMonthlyPayment = updatedPayments.length.toDouble();

//       // 4. تحديث الحالة
//       setState(() {
//         payments = updatedPayments;
//         monthlyPayment = newMonthlyPayment;

//         // إعادة حساب الإجماليات
//         _updateAllCalculations();

//         // تحديث carDetails
//         carDetails[" عدد الدفعات "] = newMonthlyPayment;
//       });

//       // إظهار رسالة النجاح بعد التحديث
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("✅ تم حذف $countToDelete دفعة/دفعات بنجاح")),
//       );

//       // مسح القائمة وتحديث الوضع
//       setState(() {
//         selectedPaymentsForDeletion.clear();
//         isDeleteMode = false;
//         isDeleting = false;
//       });
//     } catch (e) {
//       setState(() {
//         isDeleting = false;
//       });
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحذف: $e")));
//     }
//   }

//   void _updateAllCalculations() {
//     double runningTotalPaid = (carDetails["المقدم"] as num).toDouble();
//     double netPromissoryNote = (carDetails["صافي الكمبيالة"] as num).toDouble();

//     for (var payment in payments) {
//       double paidAmount = (payment["paid_amount"] as num?)?.toDouble() ?? 0.0;

//       runningTotalPaid += paidAmount;

//       payment["amount_paid"] = runningTotalPaid;
//       payment["remaining_amount"] = netPromissoryNote - runningTotalPaid;

//       double paymentAmount = (payment["payment_amount"] as num).toDouble();
//       payment["due_amount"] = paymentAmount - paidAmount;
//     }

//     totalPaid = runningTotalPaid;
//     totalRemaining = netPromissoryNote - totalPaid;
//     totalDue = payments.fold(
//       0.0,
//       (sum, payment) => sum + (payment["due_amount"] ?? 0.0),
//     );

//     carDetails["إجمالي المدفوع"] = totalPaid;
//     carDetails["إجمالي المتبقي"] = totalRemaining;
//     carDetails["إجمالي المستحق"] = totalDue;
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       var docSnapshot =
//           await FirebaseFirestore.instance
//               .collection("ex_grace")
//               .doc(widget.customerId)
//               .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;
//         double advancePayment =
//             (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
//         double totalAmount = (data["total_amount"] as num?)?.toDouble() ?? 0.0;
//         double netPromissoryNote =
//             (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;

//         setState(() {
//           customerName = data["customer_name"] ?? "غير متوفر";
//           durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
//           monthlyPayment =
//               (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
//           totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
//           totalRemaining =
//               netPromissoryNote - totalPaid; // حساب المتبقي من صافي الكمبيالة
//           totalDue = 0.0;

//           carDetails = {
//             "customer_name": customerName,
//             "نوع السيارة": data["car_type"] ?? "-",
//             "الموديل": data["model"] ?? "-",
//             "المواصفات": data["specifications"] ?? "-",
//             "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
//             "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
//             "اجمالى المبلغ": totalAmount,
//             "المالك": data["owner"] ?? "-",
//             "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
//             "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
//             "تاريخ الاستحقاق": data["due_date"] ?? "-",
//             "مبلغ الكمبيالة":
//                 (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
//             "المقدم": advancePayment,
//             "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
//             "صافي الكمبيالة": netPromissoryNote,
//             " عدد الدفعات ": monthlyPayment,
//             "المدة بالاشهر": durationMonths,
//             "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//             "إجمالي المدفوع": totalPaid,
//             "إجمالي المتبقي": totalRemaining,
//             "إجمالي المستحق": totalDue,
//             "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//             "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//             "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//             "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//             "الملاحظات": data["notes"] ?? "-",
//           };
//         });
//         var paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection("ex_grace")
//                 .doc(widget.customerId)
//                 .collection("payments")
//                 .orderBy("month_number")
//                 .get();

//         List<Map<String, dynamic>> fetchedPayments = [];
//         double runningTotalPaid = advancePayment;

//         if (paymentsSnapshot.docs.isNotEmpty) {
//           for (var doc in paymentsSnapshot.docs) {
//             var paymentData = doc.data();
//             double paymentAmount =
//                 (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0;
//             double? paidAmount =
//                 (paymentData["paid_amount"] as num?)?.toDouble();

//             if (paidAmount != null) {
//               runningTotalPaid += paidAmount;
//             }

//             Map<String, dynamic> payment = {
//               "month_number":
//                   (paymentData["month_number"] as num?)?.toInt() ?? 0,
//               "month_name": paymentData["month_name"] ?? "",
//               "payment_amount": paymentAmount,
//               "payment_amount_controller": TextEditingController(
//                 text:
//                     paymentAmount != 0
//                         ? NumberFormat(
//                           '#,###',
//                           'ar',
//                         ).format(paymentAmount.toInt())
//                         : "",
//               ),
//               "paid_amount": paidAmount,
//               "payment_status":
//                   paymentData["payment_status"] ??
//                   (paidAmount == null ? "غير مسدد" : "مسدد"),
//               "amount_paid": runningTotalPaid,
//               "remaining_amount": netPromissoryNote - runningTotalPaid,
//               "due_amount":
//                   (paidAmount != null) ? (paymentAmount - paidAmount) : 0.0,
//               "payment_date": paymentData["payment_date"] ?? "",
//               "paymentAmountController": TextEditingController(
//                 text:
//                     paidAmount != null
//                         ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
//                         : "",
//               ),
//               "is_new": paymentData["is_new"] ?? false,
//             };

//             fetchedPayments.add(payment);
//           }
//         } else {
//           // إنشاء جدول الدفعات الأولي إذا لم يكن هناك دفعات مسجلة
//           fetchedPayments = _generateInitialPayments(
//             dueDate: data["due_date"] ?? "",
//             advancePayment: advancePayment,
//             totalAmount: totalAmount,
//             netPromissoryNote: netPromissoryNote,
//           );
//         }

//         setState(() {
//           payments = fetchedPayments;
//           totalPaid = runningTotalPaid;
//           totalRemaining = netPromissoryNote - runningTotalPaid; // تحديث هنا
//           totalDue = _calculateTotalDue();
//           isLoading = false;
//         });
//       } else {
//         setState(() => isLoading = false);
//       }
//     } catch (e) {
//       print("❌ خطأ أثناء جلب البيانات: $e");
//       setState(() => isLoading = false);
//     }
//   }

//   List<Map<String, dynamic>> _generateInitialPayments({
//     required String dueDate,
//     required double advancePayment,
//     required double totalAmount,
//     required double netPromissoryNote,
//   }) {
//     List<Map<String, dynamic>> payments = [];
//     DateTime? dueDateTime;

//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     double runningTotalPaid = advancePayment;

//     for (int i = 0; i < durationMonths; i++) {
//       DateTime currentDate = DateTime(
//         dueDateTime?.year ?? DateTime.now().year,
//         (dueDateTime?.month ?? DateTime.now().month) + i,
//         dueDateTime?.day ?? DateTime.now().day,
//       );

//       payments.add({
//         "month_number": i + 1,
//         "month_name": DateFormat("dd/MM/yyyy").format(currentDate),
//         "payment_amount": monthlyPayment,
//         "payment_amount_controller": TextEditingController(
//           text: monthlyPayment.toStringAsFixed(2),
//         ),
//         "paid_amount": null,
//         "payment_status": "غير مسدد",
//         "amount_paid": runningTotalPaid,
//         "remaining_amount": netPromissoryNote - runningTotalPaid, // تحديث هنا
//         "due_amount": 0.0,
//         "payment_date": "",
//         "paymentAmountController": TextEditingController(text: ""),
//         "is_new": false,
//       });
//     }

//     return payments;
//   }

//   double _calculateTotalDue() {
//     return payments.fold(0.0, (sum, payment) {
//       return sum + (payment["due_amount"] ?? 0.0);
//     });
//   }

//   Future<void> _updatePayment(int index) async {
//     try {
//       var payment = payments[index];

//       // معالجة مبلغ السداد (إزالة الفواصل)
//       String paymentText = payment["paymentAmountController"].text
//           .replaceAll(',', '')
//           .replaceAll('٬', '');
//       double amountPaid =
//           paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//       setState(() {
//         payment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";
//         payment["paid_amount"] = amountPaid;

//         // احسب المدفوعات التراكمية من البداية
//         double runningTotalPaid = (carDetails["المقدم"] as num).toDouble();
//         for (int i = 0; i < payments.length; i++) {
//           if (i == index) {
//             runningTotalPaid += amountPaid;
//           } else {
//             runningTotalPaid +=
//                 (payments[i]["paid_amount"] as num?)?.toDouble() ?? 0.0;
//           }
//         }

//         payment["amount_paid"] = runningTotalPaid;
//         payment["remaining_amount"] =
//             (carDetails["صافي الكمبيالة"] as num).toDouble() - runningTotalPaid;
//         payment["due_amount"] =
//             (payment["payment_amount"] as num).toDouble() - amountPaid;

//         // تحديث القيم الإجمالية
//         totalPaid = runningTotalPaid;
//         totalRemaining =
//             (carDetails["صافي الكمبيالة"] as num).toDouble() - totalPaid;
//         totalDue = payments.fold(0.0, (sum, pay) {
//           return sum +
//               ((pay["paid_amount"] != null)
//                   ? (pay["payment_amount"] - (pay["paid_amount"] ?? 0))
//                   : pay["payment_amount"]);
//         });
//       });

//       await FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId)
//           .collection("payments")
//           .doc("month_${payment["month_number"]}")
//           .set({
//             "month_number": payment["month_number"],
//             "month_name": payment["month_name"],
//             "payment_amount": payment["payment_amount"],
//             "paid_amount":
//                 paymentText.isEmpty ? null : amountPaid, // حفظ كرقم بدون فواصل
//             "payment_status": payment["payment_status"],
//             "amount_paid": payment["amount_paid"],
//             "remaining_amount": payment["remaining_amount"],
//             "due_amount": payment["due_amount"],
//             "payment_date": payment["payment_date"],
//             "is_new": payment["is_new"] ?? false,
//           });

//       await FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId)
//           .update({
//             "total_paid": totalPaid,
//             "total_remaining": totalRemaining,
//             "total_due": totalDue,
//             "last_update":
//                 "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}",
//           });

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("✅ تم تحديث البيانات بنجاح!")),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
//       }
//     }
//   }

//   Future<void> _saveChanges() async {
//     if (isSaving) return;
//     setState(() => isSaving = true);

//     try {
//       final customerDoc = FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId);

//       double netPromissoryNote =
//           (carDetails["صافي الكمبيالة"] as num).toDouble();

//       // تحديث عدد الدفعات في المستند الرئيسي
//       await customerDoc.update({
//         "number_of_payments": payments.length,
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//         "total_due": totalDue,
//         "last_update": FieldValue.serverTimestamp(),
//       });

//       // حذف جميع الدفعات القديمة من Firebase
//       var paymentsSnapshot = await customerDoc.collection("payments").get();
//       if (paymentsSnapshot.docs.isNotEmpty) {
//         var deleteBatch = FirebaseFirestore.instance.batch();
//         for (var doc in paymentsSnapshot.docs) {
//           deleteBatch.delete(doc.reference);
//         }
//         await deleteBatch.commit();
//       }

//       // إضافة الدفعات المحدثة
//       if (payments.isNotEmpty) {
//         var addBatch = FirebaseFirestore.instance.batch();
//         for (var payment in payments) {
//           var paymentRef = customerDoc
//               .collection("payments")
//               .doc("month_${payment["month_number"]}");

//           // معالجة مبلغ الدفعة (إزالة الفواصل)
//           String paymentAmountText = payment["payment_amount_controller"].text
//               .replaceAll(',', '')
//               .replaceAll('٬', '');
//           double paymentAmount =
//               paymentAmountText.isEmpty
//                   ? 0.0
//                   : (double.tryParse(paymentAmountText) ?? 0.0);

//           // معالجة مبلغ السداد (إزالة الفواصل)
//           String paidAmountText = payment["paymentAmountController"].text
//               .replaceAll(',', '')
//               .replaceAll('٬', '');
//           double paidAmount =
//               paidAmountText.isEmpty
//                   ? 0.0
//                   : (double.tryParse(paidAmountText) ?? 0.0);

//           addBatch.set(paymentRef, {
//             "month_number": payment["month_number"],
//             "month_name": payment["month_name"],
//             "payment_amount": paymentAmount,
//             "paid_amount": paidAmountText.isEmpty ? null : paidAmount,
//             "payment_status": payment["payment_status"],
//             "amount_paid": payment["amount_paid"],
//             "remaining_amount": payment["remaining_amount"],
//             "due_amount": payment["due_amount"],
//             "payment_date": payment["payment_date"],
//             "is_new": payment["is_new"] ?? false,
//           });
//         }
//         await addBatch.commit();
//       }

//       setState(() {
//         isSaving = false;
//         showSuccessDialog = true;
//       });

//       Future.delayed(const Duration(seconds: 2), () {
//         if (mounted) setState(() => showSuccessDialog = false);
//       });
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
//     }
//   }

//   Future<void> _selectDate(BuildContext context, int index) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         payments[index]["payment_date"] = DateFormat(
//           'yyyy-MM-dd',
//         ).format(picked);
//       });
//     }
//   }

//   Future<void> _showManualDateInputDialog(
//     BuildContext context,
//     int index,
//   ) async {
//     TextEditingController dayController = TextEditingController();
//     TextEditingController monthController = TextEditingController();
//     TextEditingController yearController = TextEditingController();

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("أدخل التاريخ يدويًا"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: dayController,
//                 decoration: const InputDecoration(labelText: "اليوم (dd)"),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               ),
//               TextField(
//                 controller: monthController,
//                 decoration: const InputDecoration(
//                   labelText: "الشهر (اسم الشهر)",
//                 ),
//               ),
//               TextField(
//                 controller: yearController,
//                 decoration: const InputDecoration(labelText: "العام (yyyy)"),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("إلغاء"),
//             ),
//             TextButton(
//               onPressed: () {
//                 String day = dayController.text.padLeft(2, '0');
//                 String month = monthController.text.trim();
//                 String year = yearController.text;

//                 int monthNumber = _convertArabicMonthToNumber(month);
//                 if (monthNumber == 0) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("❌ اسم الشهر غير صحيح!")),
//                   );
//                   return;
//                 }

//                 int dayNumber = int.tryParse(day) ?? 0;
//                 if (dayNumber < 1 || dayNumber > 30) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("❌ اليوم غير صحيح!")),
//                   );
//                   return;
//                 }

//                 int yearNumber = int.tryParse(year) ?? 0;
//                 if (yearNumber < 1400 || yearNumber > 1500) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("❌ العام غير صحيح!")),
//                   );
//                   return;
//                 }

//                 String formattedDate =
//                     "$yearNumber-${monthNumber.toString().padLeft(2, '0')}-$day";

//                 setState(() {
//                   payments[index]["payment_date"] = formattedDate;
//                 });
//                 Navigator.pop(context);
//               },
//               child: const Text("حفظ"),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   int _convertArabicMonthToNumber(String month) {
//     Map<String, int> arabicMonths = {
//       "محرم": 1,
//       "صفر": 2,
//       "ربيع الأول": 3,
//       "ربيع الثاني": 4,
//       "جمادى الأولى": 5,
//       "جمادى الآخرة": 6,
//       "رجب": 7,
//       "شعبان": 8,
//       "رمضان": 9,
//       "شوال": 10,
//       "ذو القعدة": 11,
//       "ذو الحجة": 12,
//     };
//     return arabicMonths[month] ?? 0;
//   }

//   // دالة النقل من المهلة المنتهية الى المهلة الجارية (محدثة)
//   Future<void> _moveToExpiredInstallments() async {
//     try {
//       bool confirm = await showDialog(
//         context: context,
//         builder:
//             (context) => AlertDialog(
//               title: const Text("تأكيد النقل"),
//               content: const Text(
//                 "هل أنت متأكد من نقل هذه البيانات إلى المهلة الجارية؟ سيتم حذفها من القائمة الحالية.",
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, false),
//                   child: const Text("إلغاء"),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, true),
//                   child: const Text(
//                     "تأكيد",
//                     style: TextStyle(color: Colors.red),
//                   ),
//                 ),
//               ],
//             ),
//       );

//       if (confirm != true) return;

//       if (!mounted) return;
//       setState(() => isLoading = true);

//       var mainDocRef = FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId);

//       var mainDoc = await mainDocRef.get();
//       if (!mainDoc.exists) {
//         if (mounted) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
//           setState(() => isLoading = false);
//         }
//         return;
//       }

//       final srcData = mainDoc.data()!;

//       // 🔥 معالجة آمنة لاستخراج created_at
//       Timestamp? createdAt;
//       try {
//         if (srcData.containsKey('created_at') &&
//             srcData['created_at'] != null) {
//           if (srcData['created_at'] is Timestamp) {
//             createdAt = srcData['created_at'] as Timestamp;
//           }
//         }
//       } catch (e) {
//         print("خطأ في استخراج created_at: $e");
//       }

//       // إذا لم نجد created_at، نستخدم timestamp الحالي أو نولد واحد جديد
//       final timestampToUse =
//           createdAt ?? (srcData['timestamp'] as Timestamp?) ?? Timestamp.now();

//       print("📅 استخدام timestamp: $timestampToUse");

//       // إنشاء نسخة من البيانات بدون created_at
//       final Map<String, dynamic> newData = Map<String, dynamic>.from(srcData);
//       newData.remove('created_at'); // إزالة created_at
//       newData.remove('transferred_at'); // إزالة transferred_at القديم

//       // إضافة البيانات الجديدة
//       newData['timestamp'] = timestampToUse;
//       newData['transferred_back_at'] = FieldValue.serverTimestamp();
//       newData['original_collection'] = 'ex_grace';

//       await FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId)
//           .set(newData);

//       // نقل الأقساط/الدفعات
//       var paymentsQuery = await mainDocRef.collection("payments").get();

//       if (paymentsQuery.docs.isNotEmpty) {
//         var batch = FirebaseFirestore.instance.batch();

//         for (var paymentDoc in paymentsQuery.docs) {
//           var newPaymentRef = FirebaseFirestore.instance
//               .collection("grace_periods")
//               .doc(widget.customerId)
//               .collection("payments")
//               .doc(paymentDoc.id);
//           batch.set(newPaymentRef, paymentDoc.data());
//         }

//         await batch.commit();
//       }

//       // حذف البيانات من المجموعة القديمة
//       await _deleteCollection(mainDocRef.collection("payments"));
//       await mainDocRef.delete();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e, stackTrace) {
//       print("❌ خطأ في النقل: $e");
//       print("Stack trace: $stackTrace");

//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   // دالة آمنة لحذف المجموعة
//   Future<void> _deleteCollection(CollectionReference collection) async {
//     try {
//       var snapshot = await collection.get();
//       if (snapshot.docs.isNotEmpty) {
//         var batch = FirebaseFirestore.instance.batch();
//         for (var doc in snapshot.docs) {
//           batch.delete(doc.reference);
//         }
//         await batch.commit();
//       }
//     } catch (e) {
//       print("خطأ في حذف المجموعة: $e");
//     }
//   }

//   // Future<void> _deleteCollection(CollectionReference collection) async {
//   //   var snapshot = await collection.get();
//   //   var batch = FirebaseFirestore.instance.batch();
//   //   for (var doc in snapshot.docs) {
//   //     batch.delete(doc.reference);
//   //   }
//   //   await batch.commit();
//   // }

//   Future<void> _showAddPaymentsDialog() async {
//     final remainingAmount = totalRemaining;
//     final paymentController = TextEditingController();
//     final amountController = TextEditingController();
//     amountController.text = remainingAmount.toStringAsFixed(2);

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return AlertDialog(
//               title: const Text("إضافة دفعات جديدة"),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     controller: paymentController,
//                     keyboardType: TextInputType.number,
//                     decoration: const InputDecoration(
//                       labelText: "عدد الدفعات الجديدة",
//                       hintText: "أدخل عدد الدفعات المراد إضافتها",
//                     ),
//                     onChanged: (value) {
//                       if (value.isNotEmpty) {
//                         final newPaymentsCount = int.tryParse(value) ?? 1;
//                         final newPaymentAmount =
//                             remainingAmount / newPaymentsCount;
//                         amountController.text = newPaymentAmount
//                             .toStringAsFixed(2);
//                       }
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextField(
//                     controller: amountController,
//                     enabled: false,
//                     decoration: const InputDecoration(
//                       labelText: "مبلغ السداد الجديد",
//                       hintText: "سيتم حساب المبلغ تلقائياً",
//                     ),
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text("إلغاء"),
//                 ),
//                 TextButton(
//                   onPressed: () {
//                     if (paymentController.text.isEmpty) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text("يجب إدخال عدد الدفعات")),
//                       );
//                       return;
//                     }

//                     final newPaymentsCount =
//                         int.tryParse(paymentController.text) ?? 1;
//                     if (newPaymentsCount <= 0) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("عدد الدفعات يجب أن يكون أكبر من صفر"),
//                         ),
//                       );
//                       return;
//                     }

//                     _addNewPayments(
//                       newPaymentsCount,
//                       double.parse(amountController.text),
//                     );
//                     Navigator.pop(context);
//                   },
//                   child: const Text("حفظ"),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _addNewPayments(int count, double amount) async {
//     try {
//       setState(() => isLoading = true);

//       int lastMonthNumber =
//           payments.isNotEmpty ? payments.last["month_number"] : 0;
//       DateTime dueDateTime = DateTime.now(); // قيمة افتراضية

//       if (payments.isNotEmpty && payments.last["month_name"] != null) {
//         try {
//           var lastDateParts = payments.last["month_name"].toString().split('/');
//           if (lastDateParts.length == 3) {
//             dueDateTime = DateTime(
//               int.parse(lastDateParts[2]),
//               int.parse(lastDateParts[1]),
//               int.parse(lastDateParts[0]),
//             );
//           }
//         } catch (e) {
//           print("Error parsing last payment date: $e");
//         }
//       }

//       double runningTotalPaid =
//           payments.isNotEmpty
//               ? (payments.last["amount_paid"] as num).toDouble()
//               : (carDetails["المقدم"] as num).toDouble();

//       List<Map<String, dynamic>> newPayments = [];

//       for (int i = 1; i <= count; i++) {
//         DateTime currentDate = DateTime(
//           dueDateTime.year,
//           dueDateTime.month + i,
//           dueDateTime.day,
//         );

//         newPayments.add({
//           "month_number": lastMonthNumber + i,
//           "month_name": DateFormat('dd/MM/yyyy').format(currentDate),
//           "payment_amount": amount,
//           "payment_amount_controller": TextEditingController(
//             text: amount.toStringAsFixed(2),
//           ),
//           "paid_amount": 0.0,
//           "payment_status": "غير مسدد",
//           "amount_paid": runningTotalPaid,
//           "remaining_amount":
//               (carDetails["اجمالى المبلغ"] as num).toDouble() -
//               runningTotalPaid,
//           "due_amount": 0.0,
//           "payment_date": "",
//           "paymentAmountController": TextEditingController(text: ""),
//           "is_new": true,
//         });
//       }

//       setState(() {
//         payments.addAll(newPayments);
//         durationMonths += count;
//         isLoading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("✅ تم إضافة $count دفعة/دفعات جديدة إلى القائمة"),
//         ),
//       );
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❌ حدث خطأ أثناء إضافة الدفعات: $e")),
//       );
//     }
//   }

//   Future<void> _selectMonth(BuildContext context, int index) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         payments[index]["month_name"] = DateFormat(
//           'dd/MM/yyyy',
//         ).format(picked); // تغيير هنا
//       });
//     }
//   }

//   Future<void> _showManualMonthInputDialog(
//     BuildContext context,
//     int index,
//   ) async {
//     TextEditingController dayController = TextEditingController();
//     TextEditingController monthController = TextEditingController();
//     TextEditingController yearController = TextEditingController();

//     // تحليل التاريخ الحالي إذا كان موجوداً
//     if (payments[index]["month_name"] != null) {
//       try {
//         var parts = payments[index]["month_name"].toString().split('/');
//         if (parts.length == 3) {
//           dayController.text = parts[0];
//           monthController.text = parts[1];
//           yearController.text = parts[2];
//         }
//       } catch (e) {
//         print("Error parsing date: $e");
//       }
//     }

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("أدخل التاريخ يدوياً"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: dayController,
//                 decoration: const InputDecoration(labelText: "اليوم (dd)"),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(2),
//                 ],
//               ),
//               TextField(
//                 controller: monthController,
//                 decoration: const InputDecoration(labelText: "الشهر (mm)"),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(2),
//                 ],
//               ),
//               TextField(
//                 controller: yearController,
//                 decoration: const InputDecoration(labelText: "السنة (yyyy)"),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(4),
//                 ],
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("إلغاء"),
//             ),
//             TextButton(
//               onPressed: () {
//                 int day = int.tryParse(dayController.text) ?? 0;
//                 int month = int.tryParse(monthController.text) ?? 0;
//                 int year = int.tryParse(yearController.text) ?? 0;

//                 if (day < 1 || day > 31) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text("اليوم يجب أن يكون بين 1 و 31"),
//                     ),
//                   );
//                   return;
//                 }

//                 if (month < 1 || month > 12) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text("الشهر يجب أن يكون بين 1 و 12"),
//                     ),
//                   );
//                   return;
//                 }

//                 if (year < 2000 || year > 2100) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text("السنة يجب أن تكون بين 2000 و 2100"),
//                     ),
//                   );
//                   return;
//                 }

//                 setState(() {
//                   payments[index]["month_name"] =
//                       "${day.toString().padLeft(2, '0')}/"
//                       "${month.toString().padLeft(2, '0')}/$year";
//                 });
//                 Navigator.pop(context);
//               },
//               child: const Text("حفظ"),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(
//           customerName,
//           style: const TextStyle(
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//             fontSize: 30,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white, size: 30),
//         actions: [
//           // زر تفعيل/إلغاء وضع الحذف
//           // IconButton(
//           //   icon: Icon(
//           //     isDeleteMode ? Icons.close : Icons.delete_outline,
//           //     color: isDeleteMode ? Colors.red : Colors.white,
//           //     size: 30,
//           //   ),
//           //   onPressed: _toggleDeleteMode,
//           // ),
//           IconButton(
//             icon: const Icon(
//               Icons.read_more_rounded,
//               color: Colors.white,
//               size: 30,
//             ),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder:
//                       (context) => EX_GraceShowEdit(
//                         customerId: widget.customerId,
//                         carDetails: carDetails,
//                         moveToExpired: _moveToExpiredInstallments,
//                       ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           if (isLoading) const Center(child: CircularProgressIndicator()),
//           if (!isLoading)
//             Column(
//               children: [
//                 // شريط الحذف (يظهر فقط في وضع الحذف)
//                 if (isDeleteMode)
//                   Container(
//                     padding: const EdgeInsets.all(10),
//                     color: Colors.orange.shade100,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           "وضع الحذف - المحدد: ${selectedPaymentsForDeletion.length}",
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             color: Colors.red,
//                           ),
//                         ),
//                         Row(
//                           children: [
//                             if (selectedPaymentsForDeletion.isNotEmpty)
//                               ElevatedButton.icon(
//                                 onPressed: _deleteSelectedPayments,
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.red,
//                                 ),
//                                 icon: const Icon(
//                                   Icons.delete,
//                                   color: Colors.white,
//                                 ),
//                                 label: const Text(
//                                   "حذف المحدد",
//                                   style: TextStyle(color: Colors.white),
//                                 ),
//                               ),
//                             const SizedBox(width: 10),
//                             ElevatedButton.icon(
//                               onPressed: _toggleDeleteMode,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.grey,
//                               ),
//                               icon: const Icon(
//                                 Icons.close,
//                                 color: Colors.white,
//                               ),
//                               label: const Text(
//                                 "إلغاء",
//                                 style: TextStyle(color: Colors.white),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),

//                 // الهيدر المعدل (بنفس أبعاد الجدول)
//                 LayoutBuilder(
//                   builder: (context, constraints) {
//                     return SizedBox(
//                       width: constraints.maxWidth,
//                       child: DataTable(
//                         columnSpacing: 20.0,
//                         dividerThickness: 1.5,
//                         headingRowColor: MaterialStateColor.resolveWith(
//                           (states) => Colors.grey.shade300,
//                         ),
//                         columns:
//                             isDeleteMode
//                                 ? [
//                                   DataColumn(
//                                     label: _FixedWidthHeader("تحديد", 60),
//                                   ),
//                                   DataColumn(label: _FixedWidthHeader("م", 40)),
//                                   DataColumn(
//                                     label: _FixedWidthHeader("الشهر", 100),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "مبلغ الدفعة",
//                                       150,
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader("الحالة", 80),
//                                   ),
//                                 ]
//                                 : const [
//                                   DataColumn(
//                                     label: _FixedWidthHeader("م     ", 40),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader("الشهر", 100),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "                مبلغ الدفعة",
//                                       150,
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "       السداد",
//                                       100,
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "                  تاريخ السداد",
//                                       100,
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "                                            المدفوع",
//                                       150,
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "                                        المتبقي",
//                                       80,
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: _FixedWidthHeader(
//                                       "                  المستحق",
//                                       80,
//                                     ),
//                                   ),
//                                 ],
//                         rows: const [],
//                       ),
//                     );
//                   },
//                 ),

//                 // محتوى الجدول الأصلي
//                 Expanded(
//                   child: LayoutBuilder(
//                     builder: (context, constraints) {
//                       return SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: SizedBox(
//                           width: constraints.maxWidth,
//                           child: SingleChildScrollView(
//                             scrollDirection: Axis.vertical,
//                             child: DataTable(
//                               columnSpacing: 20.0,
//                               dividerThickness: 1.5,
//                               border: TableBorder.all(
//                                 color: Colors.black54,
//                                 width: 1.0,
//                               ),
//                               headingRowHeight: 0,
//                               columns:
//                                   isDeleteMode
//                                       ? [
//                                         DataColumn(label: SizedBox(width: 60)),
//                                         DataColumn(label: SizedBox(width: 40)),
//                                         DataColumn(label: SizedBox(width: 100)),
//                                         DataColumn(label: SizedBox(width: 150)),
//                                         DataColumn(label: SizedBox(width: 80)),
//                                       ]
//                                       : const [
//                                         DataColumn(label: SizedBox(width: 40)),
//                                         DataColumn(label: SizedBox(width: 100)),
//                                         DataColumn(label: SizedBox(width: 120)),
//                                         DataColumn(label: SizedBox(width: 80)),
//                                         DataColumn(label: SizedBox(width: 120)),
//                                         DataColumn(label: SizedBox(width: 80)),
//                                         DataColumn(label: SizedBox(width: 80)),
//                                         DataColumn(label: SizedBox(width: 80)),
//                                       ],
//                               rows:
//                                   payments.isEmpty
//                                       ? [
//                                         DataRow(
//                                           cells:
//                                               isDeleteMode
//                                                   ? [
//                                                     DataCell(SizedBox()),
//                                                     DataCell(Text("1")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                   ]
//                                                   : [
//                                                     DataCell(Text("1")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                     DataCell(Text("")),
//                                                   ],
//                                         ),
//                                       ]
//                                       : payments.map((payment) {
//                                         int index = payments.indexOf(payment);
//                                         bool isNewPayment =
//                                             payment["is_new"] == true;
//                                         bool isSelected =
//                                             selectedPaymentsForDeletion
//                                                 .contains(
//                                                   payment["month_number"],
//                                                 );

//                                         if (isDeleteMode) {
//                                           return DataRow(
//                                             color:
//                                                 MaterialStateProperty.resolveWith<
//                                                   Color?
//                                                 >((Set<MaterialState> states) {
//                                                   if (isSelected) {
//                                                     return Colors.red
//                                                         .withOpacity(0.2);
//                                                   }
//                                                   return isNewPayment
//                                                       ? Colors.green.shade50
//                                                       : Colors.transparent;
//                                                 }),
//                                             cells: [
//                                               // خلية التحديد
//                                               DataCell(
//                                                 Center(
//                                                   child: Checkbox(
//                                                     value: isSelected,
//                                                     onChanged: (value) {
//                                                       _togglePaymentSelection(
//                                                         payment["month_number"],
//                                                       );
//                                                     },
//                                                   ),
//                                                 ),
//                                               ),
//                                               // رقم الدفعة
//                                               DataCell(
//                                                 Center(
//                                                   child: Text(
//                                                     payment["month_number"]
//                                                         .toString(),
//                                                     style: const TextStyle(
//                                                       fontFamily: 'Amiri',
//                                                       fontSize: 14,
//                                                       color: Colors.black,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                               // الشهر
//                                               DataCell(
//                                                 Center(
//                                                   child: Text(
//                                                     payment["month_name"] ?? "",
//                                                     style: const TextStyle(
//                                                       fontFamily: 'Amiri',
//                                                       fontSize: 14,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     textAlign: TextAlign.center,
//                                                   ),
//                                                 ),
//                                               ),
//                                               // مبلغ الدفعة
//                                               DataCell(
//                                                 Center(
//                                                   child: Text(
//                                                     NumberFormat(
//                                                       '#,###',
//                                                       'ar',
//                                                     ).format(
//                                                       (payment["payment_amount"] ??
//                                                               0.0)
//                                                           .toInt(),
//                                                     ),
//                                                     style: const TextStyle(
//                                                       fontFamily: 'Amiri',
//                                                       fontSize: 14,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                               // الحالة
//                                               DataCell(
//                                                 Center(
//                                                   child: Text(
//                                                     payment["payment_status"] ??
//                                                         "غير مسدد",
//                                                     style: TextStyle(
//                                                       fontFamily: 'Amiri',
//                                                       fontSize: 14,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                       color:
//                                                           payment["payment_status"] ==
//                                                                   "مسدد"
//                                                               ? Colors.green
//                                                               : Colors.red,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           );
//                                         } else {
//                                           return DataRow(
//                                             color:
//                                                 MaterialStateProperty.resolveWith<
//                                                   Color
//                                                 >((Set<MaterialState> states) {
//                                                   return isNewPayment
//                                                       ? Colors.green.shade50
//                                                       : Colors.transparent;
//                                                 }),
//                                             cells: [
//                                               DataCell(
//                                                 Text(
//                                                   payment["month_number"]
//                                                       .toString(),
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 Row(
//                                                   children: [
//                                                     Expanded(
//                                                       child: TextField(
//                                                         controller:
//                                                             TextEditingController(
//                                                               text:
//                                                                   payments[index]["month_name"] ??
//                                                                   "",
//                                                             ),
//                                                         style: const TextStyle(
//                                                           fontFamily: 'Amiri',
//                                                           fontSize: 14,
//                                                           color: Colors.black,
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                         ),
//                                                         enabled: false,
//                                                         decoration:
//                                                             const InputDecoration(
//                                                               border:
//                                                                   InputBorder
//                                                                       .none,
//                                                               hintText:
//                                                                   "dd/MM/yyyy",
//                                                             ),
//                                                       ),
//                                                     ),
//                                                     IconButton(
//                                                       icon: const Icon(
//                                                         Icons.calendar_today,
//                                                         size: 14,
//                                                       ),
//                                                       onPressed:
//                                                           () => _selectMonth(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                     ),
//                                                     IconButton(
//                                                       icon: const Icon(
//                                                         Icons.edit,
//                                                         size: 14,
//                                                       ),
//                                                       onPressed:
//                                                           () =>
//                                                               _showManualMonthInputDialog(
//                                                                 context,
//                                                                 index,
//                                                               ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 TextField(
//                                                   controller:
//                                                       payment["payment_amount_controller"],
//                                                   style: const TextStyle(
//                                                     fontFamily: 'Amiri',
//                                                     fontSize: 14,
//                                                     color: Colors.black,
//                                                     fontWeight: FontWeight.bold,
//                                                   ),
//                                                   keyboardType:
//                                                       TextInputType.number,
//                                                   textAlign: TextAlign.center,
//                                                   inputFormatters: [
//                                                     FilteringTextInputFormatter.allow(
//                                                       RegExp(
//                                                         r'^[\d,٬]*\.?\d{0,2}',
//                                                       ),
//                                                     ),
//                                                     TextInputFormatter.withFunction((
//                                                       oldValue,
//                                                       newValue,
//                                                     ) {
//                                                       try {
//                                                         final text = newValue
//                                                             .text
//                                                             .replaceAll(',', '')
//                                                             .replaceAll(
//                                                               '٬',
//                                                               '',
//                                                             );
//                                                         if (text.isEmpty)
//                                                           return newValue;

//                                                         final cursorPosition =
//                                                             newValue
//                                                                 .selection
//                                                                 .base
//                                                                 .offset;
//                                                         final number =
//                                                             double.tryParse(
//                                                               text,
//                                                             ) ??
//                                                             0;
//                                                         final formatted =
//                                                             NumberFormat(
//                                                               '#,###',
//                                                               'ar',
//                                                             ).format(
//                                                               number.toInt(),
//                                                             );

//                                                         int newCursorPosition =
//                                                             cursorPosition +
//                                                             (formatted.length -
//                                                                 newValue
//                                                                     .text
//                                                                     .length);
//                                                         newCursorPosition =
//                                                             newCursorPosition
//                                                                 .clamp(
//                                                                   0,
//                                                                   formatted
//                                                                       .length,
//                                                                 );

//                                                         return newValue.copyWith(
//                                                           text: formatted,
//                                                           selection:
//                                                               TextSelection.collapsed(
//                                                                 offset:
//                                                                     newCursorPosition,
//                                                               ),
//                                                         );
//                                                       } catch (e) {
//                                                         return newValue;
//                                                       }
//                                                     }),
//                                                   ],
//                                                   onChanged: (value) {
//                                                     String numericValue = value
//                                                         .replaceAll(',', '')
//                                                         .replaceAll('٬', '');
//                                                     double newAmount =
//                                                         numericValue.isEmpty
//                                                             ? 0.0
//                                                             : (double.tryParse(
//                                                                   numericValue,
//                                                                 ) ??
//                                                                 0.0);
//                                                     setState(() {
//                                                       payment["payment_amount"] =
//                                                           newAmount;
//                                                     });
//                                                   },
//                                                   decoration:
//                                                       const InputDecoration(
//                                                         border:
//                                                             InputBorder.none,
//                                                         hintText: "أدخل المبلغ",
//                                                       ),
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 TextField(
//                                                   controller:
//                                                       payment["paymentAmountController"],
//                                                   style: const TextStyle(
//                                                     fontFamily: 'Amiri',
//                                                     fontSize: 14,
//                                                     color: Colors.black,
//                                                     fontWeight: FontWeight.bold,
//                                                   ),
//                                                   keyboardType:
//                                                       TextInputType.number,
//                                                   textAlign: TextAlign.center,
//                                                   inputFormatters: [
//                                                     FilteringTextInputFormatter.allow(
//                                                       RegExp(
//                                                         r'^[\d,٬]*\.?\d{0,2}',
//                                                       ),
//                                                     ),
//                                                     TextInputFormatter.withFunction((
//                                                       oldValue,
//                                                       newValue,
//                                                     ) {
//                                                       try {
//                                                         final text = newValue
//                                                             .text
//                                                             .replaceAll(',', '')
//                                                             .replaceAll(
//                                                               '٬',
//                                                               '',
//                                                             );
//                                                         if (text.isEmpty)
//                                                           return newValue;

//                                                         final cursorPosition =
//                                                             newValue
//                                                                 .selection
//                                                                 .base
//                                                                 .offset;
//                                                         final number =
//                                                             double.tryParse(
//                                                               text,
//                                                             ) ??
//                                                             0;
//                                                         final formatted =
//                                                             NumberFormat(
//                                                               '#,###',
//                                                               'ar',
//                                                             ).format(
//                                                               number.toInt(),
//                                                             );

//                                                         int newCursorPosition =
//                                                             cursorPosition +
//                                                             (formatted.length -
//                                                                 newValue
//                                                                     .text
//                                                                     .length);
//                                                         newCursorPosition =
//                                                             newCursorPosition
//                                                                 .clamp(
//                                                                   0,
//                                                                   formatted
//                                                                       .length,
//                                                                 );

//                                                         return newValue.copyWith(
//                                                           text: formatted,
//                                                           selection:
//                                                               TextSelection.collapsed(
//                                                                 offset:
//                                                                     newCursorPosition,
//                                                               ),
//                                                         );
//                                                       } catch (e) {
//                                                         return newValue;
//                                                       }
//                                                     }),
//                                                   ],
//                                                   onChanged: (value) {
//                                                     String numericValue = value
//                                                         .replaceAll(',', '')
//                                                         .replaceAll('٬', '');
//                                                     bool isFieldEmpty =
//                                                         value.isEmpty;
//                                                     double newPayment =
//                                                         isFieldEmpty
//                                                             ? 0.0
//                                                             : (double.tryParse(
//                                                                   numericValue,
//                                                                 ) ??
//                                                                 0.0);
//                                                     double paymentAmount =
//                                                         (payment["payment_amount"]
//                                                                 as num)
//                                                             .toDouble();
//                                                     double netPromissoryNote =
//                                                         (carDetails["صافي الكمبيالة"]
//                                                                 as num)
//                                                             .toDouble();

//                                                     setState(() {
//                                                       payment["payment_status"] =
//                                                           isFieldEmpty
//                                                               ? "غير مسدد"
//                                                               : "مسدد";
//                                                       payment["paid_amount"] =
//                                                           newPayment;

//                                                       double cumulativePaid =
//                                                           (carDetails["المقدم"]
//                                                                   as num)
//                                                               .toDouble();
//                                                       int currentIndex =
//                                                           payments.indexOf(
//                                                             payment,
//                                                           );

//                                                       for (
//                                                         int i = 0;
//                                                         i <= currentIndex;
//                                                         i++
//                                                       ) {
//                                                         var pay = payments[i];
//                                                         if (i == currentIndex) {
//                                                           cumulativePaid +=
//                                                               newPayment;
//                                                         } else {
//                                                           cumulativePaid +=
//                                                               (pay["paid_amount"]
//                                                                       as num?)
//                                                                   ?.toDouble() ??
//                                                               0.0;
//                                                         }
//                                                       }

//                                                       payment["amount_paid"] =
//                                                           cumulativePaid;
//                                                       payment["remaining_amount"] =
//                                                           netPromissoryNote -
//                                                           cumulativePaid;
//                                                       payment["due_amount"] =
//                                                           (newPayment != null)
//                                                               ? paymentAmount -
//                                                                   newPayment
//                                                               : 0.0;

//                                                       totalPaid =
//                                                           cumulativePaid;
//                                                       totalRemaining =
//                                                           netPromissoryNote -
//                                                           totalPaid;
//                                                       totalDue =
//                                                           _calculateTotalDue();
//                                                     });
//                                                   },
//                                                   decoration: InputDecoration(
//                                                     border: InputBorder.none,
//                                                     hintText:
//                                                         payment["payment_status"] ==
//                                                                 "غير مسدد"
//                                                             ? "غير مسدد"
//                                                             : "0",
//                                                     hintStyle: TextStyle(
//                                                       fontFamily: 'Amiri',
//                                                       fontSize: 14,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                       color:
//                                                           payment["payment_status"] ==
//                                                                   "غير مسدد"
//                                                               ? Colors.red
//                                                               : Colors.grey,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 Row(
//                                                   children: [
//                                                     Expanded(
//                                                       child: TextField(
//                                                         controller:
//                                                             TextEditingController(
//                                                               text:
//                                                                   payments[index]["payment_date"] ??
//                                                                   "",
//                                                             ),
//                                                         style: const TextStyle(
//                                                           fontFamily: 'Amiri',
//                                                           fontSize: 14,
//                                                           color: Colors.black,
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                         ),
//                                                         enabled: false,
//                                                         decoration:
//                                                             const InputDecoration(
//                                                               border:
//                                                                   InputBorder
//                                                                       .none,
//                                                               hintText:
//                                                                   "أدخل تاريخ السداد",
//                                                             ),
//                                                       ),
//                                                     ),
//                                                     IconButton(
//                                                       icon: const Icon(
//                                                         Icons.calendar_today,
//                                                         size: 14,
//                                                       ),
//                                                       onPressed:
//                                                           () => _selectDate(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                     ),
//                                                     IconButton(
//                                                       icon: const Icon(
//                                                         Icons.edit,
//                                                         size: 14,
//                                                       ),
//                                                       onPressed:
//                                                           () =>
//                                                               _showManualDateInputDialog(
//                                                                 context,
//                                                                 index,
//                                                               ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 Text(
//                                                   NumberFormat(
//                                                     '#,###.##',
//                                                     'ar',
//                                                   ).format(
//                                                     payment["amount_paid"],
//                                                   ),
//                                                   style: TextStyle(
//                                                     fontFamily: 'Amiri',
//                                                     fontSize: 14,
//                                                     fontWeight: FontWeight.bold,
//                                                     color:
//                                                         payment["payment_status"] ==
//                                                                 "غير مسدد"
//                                                             ? Colors.grey
//                                                             : Colors.black,
//                                                   ),
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 Text(
//                                                   NumberFormat(
//                                                     '#,###.##',
//                                                     'ar',
//                                                   ).format(
//                                                     payment["remaining_amount"],
//                                                   ),
//                                                   style: TextStyle(
//                                                     fontFamily: 'Amiri',
//                                                     fontSize: 14,
//                                                     fontWeight: FontWeight.bold,
//                                                     color:
//                                                         payment["payment_status"] ==
//                                                                 "غير مسدد"
//                                                             ? Colors.grey
//                                                             : Colors.black,
//                                                   ),
//                                                 ),
//                                               ),
//                                               DataCell(
//                                                 Text(
//                                                   NumberFormat(
//                                                     '#,###.##',
//                                                     'ar',
//                                                   ).format(
//                                                     payment["due_amount"],
//                                                   ),
//                                                   style: TextStyle(
//                                                     fontFamily: 'Amiri',
//                                                     fontSize: 14,
//                                                     fontWeight: FontWeight.bold,
//                                                     color: () {
//                                                       if (payment["payment_amount"] ==
//                                                           null)
//                                                         return Colors.grey;
//                                                       double dueAmount =
//                                                           payment["due_amount"] ??
//                                                           0;
//                                                       if (dueAmount > 0)
//                                                         return Colors.red;
//                                                       if (dueAmount == 0)
//                                                         return Colors.black;
//                                                       return Colors.green;
//                                                     }(),
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           );
//                                         }
//                                       }).toList(),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: ElevatedButton.icon(
//                     icon: const Icon(Icons.add, size: 45),
//                     label: const Text(
//                       "إضافة دفعات جديدة",
//                       style: TextStyle(
//                         fontSize: 30,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     onPressed: _showAddPaymentsDialog,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue.shade800,
//                       foregroundColor: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           if (isSaving || isDeleting)
//             const Center(child: CircularProgressIndicator()),
//           if (showSuccessDialog)
//             Center(
//               child: Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(15),
//                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.check_circle,
//                       color: Colors.green,
//                       size: 50,
//                     ),
//                     const SizedBox(height: 15),
//                     const Text(
//                       'تم الحفظ بنجاح ☺',
//                       style: TextStyle(
//                         fontFamily: 'Amiri',
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'سيتم إغلاق هذه الرسالة تلقائياً...',
//                       style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           FloatingActionButton(
//             onPressed: _toggleDeleteMode,
//             heroTag: 'حذف دفعات',
//             mini: true,
//             child: Icon(
//               isDeleteMode ? Icons.close : Icons.remove_circle_outline,
//             ),
//             backgroundColor:
//                 isDeleteMode
//                     ? Colors.red
//                     : const Color.fromARGB(255, 175, 65, 14),
//             foregroundColor: Colors.white,
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _saveChanges,
//             child:
//                 isSaving
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Icon(Icons.save),
//             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
//             mini: true,
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _moveToExpiredInstallments,
//             heroTag: 'نقل الى المهلة الجارية',
//             child: const Icon(Icons.swap_horiz),
//             backgroundColor: Colors.green,
//             mini: true,
//           ),
//           const SizedBox(height: 16),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     try {
//       final number =
//           value is num ? value : double.tryParse(value.toString()) ?? 0;
//       return NumberFormat.decimalPattern('ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }
// }

// class _FixedWidthHeader extends StatelessWidget {
//   final String text;
//   final double width;

//   const _FixedWidthHeader(this.text, this.width);

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: width,
//       child: Center(
//         child: Text(
//           text,
//           style: const TextStyle(
//             fontSize: 16,
//             fontFamily: 'Amiri',
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/ex_grace_show_details.dart';
import 'package:url_launcher/url_launcher.dart';

class ExpiredGraceCustomersDetails extends StatefulWidget {
  final String customerId;

  const ExpiredGraceCustomersDetails({super.key, required this.customerId});

  @override
  _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
}

class _GraceCustomersDetailsState extends State<ExpiredGraceCustomersDetails> {
  String customerName = "تحميل...";
  double durationMonths = 0;
  double monthlyPayment = 0.0;
  double totalPaid = 0.0;
  double totalRemaining = 0.0;
  double totalDue = 0.0;
  List<Map<String, dynamic>> payments = [];
  Map<String, dynamic> carDetails = {};
  bool isLoading = true;
  bool isSaving = false;
  bool showSuccessDialog = false;
  bool isDeleteMode = false;
  List<int> selectedPaymentsForDeletion = [];
  bool isDeleting = false;

  // ✅ خريطة تحفظ controllers ملاحظات السداد حسب رقم الدفعة
  Map<int, TextEditingController> noteControllers = {};

  @override
  void initState() {
    super.initState();
    _fetchCustomerData();
  }

  // ✅ دالة لتحويل أي صيغة تاريخ إلى MM/yyyy
  String _formatToMonthYear(String rawDate) {
    if (rawDate.isEmpty) return rawDate;

    try {
      // لو كانت بصيغة dd/MM/yyyy
      if (rawDate.contains('/')) {
        final parts = rawDate.split('/');
        if (parts.length == 3) {
          // dd/MM/yyyy → MM/yyyy
          return "${parts[1]}/${parts[2]}";
        }
        if (parts.length == 2) {
          // MM/yyyy أصلاً
          return rawDate;
        }
      }

      // لو كانت بصيغة yyyy-MM-dd (من payment_date)
      if (rawDate.contains('-')) {
        final parts = rawDate.split('-');
        if (parts.length == 3) {
          // yyyy-MM-dd → MM/yyyy
          return "${parts[1]}/${parts[0]}";
        }
      }

      return rawDate;
    } catch (e) {
      return rawDate;
    }
  }

  @override
  void dispose() {
    // ✅ تنظيف الـ controllers
    for (var controller in noteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleDeleteMode() {
    setState(() {
      isDeleteMode = !isDeleteMode;
      if (!isDeleteMode) {
        selectedPaymentsForDeletion.clear();
      }
    });
  }

  void _togglePaymentSelection(int paymentNumber) {
    setState(() {
      if (selectedPaymentsForDeletion.contains(paymentNumber)) {
        selectedPaymentsForDeletion.remove(paymentNumber);
      } else {
        selectedPaymentsForDeletion.add(paymentNumber);
      }
    });
  }

  Future<void> _deleteSelectedPayments() async {
    if (selectedPaymentsForDeletion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ لم يتم تحديد أي دفعات للحذف")),
      );
      return;
    }

    final int countToDelete = selectedPaymentsForDeletion.length;

    bool confirm = await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("تأكيد الحذف"),
            content: Text(
              "هل أنت متأكد من حذف $countToDelete دفعة/دفعات؟\n"
              "لا يمكن التراجع عن هذا الإجراء.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("إلغاء"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("حذف", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    setState(() {
      isDeleting = true;
    });

    try {
      List<Map<String, dynamic>> updatedPayments =
          payments
              .where(
                (payment) =>
                    !selectedPaymentsForDeletion.contains(
                      payment["month_number"],
                    ),
              )
              .toList();

      // إعادة ترقيم الدفعات المتبقية + تحديث controllers الملاحظات
      Map<int, TextEditingController> newNoteControllers = {};
      for (int i = 0; i < updatedPayments.length; i++) {
        int oldMonthNumber = updatedPayments[i]["month_number"];
        updatedPayments[i]["month_number"] = i + 1;

        if (noteControllers.containsKey(oldMonthNumber)) {
          newNoteControllers[i + 1] = noteControllers[oldMonthNumber]!;
        }
      }
      noteControllers = newNoteControllers;

      double newMonthlyPayment = updatedPayments.length.toDouble();

      setState(() {
        payments = updatedPayments;
        monthlyPayment = newMonthlyPayment;
        _updateAllCalculations();
        carDetails[" عدد الدفعات "] = newMonthlyPayment;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ تم حذف $countToDelete دفعة/دفعات بنجاح")),
      );

      setState(() {
        selectedPaymentsForDeletion.clear();
        isDeleteMode = false;
        isDeleting = false;
      });
    } catch (e) {
      setState(() {
        isDeleting = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحذف: $e")));
    }
  }

  void _updateAllCalculations() {
    double runningTotalPaid = (carDetails["المقدم"] as num).toDouble();
    double netPromissoryNote = (carDetails["صافي الكمبيالة"] as num).toDouble();

    for (var payment in payments) {
      double paidAmount = (payment["paid_amount"] as num?)?.toDouble() ?? 0.0;

      runningTotalPaid += paidAmount;

      payment["amount_paid"] = runningTotalPaid;
      payment["remaining_amount"] = netPromissoryNote - runningTotalPaid;

      double paymentAmount = (payment["payment_amount"] as num).toDouble();
      payment["due_amount"] = paymentAmount - paidAmount;
    }

    totalPaid = runningTotalPaid;
    totalRemaining = netPromissoryNote - totalPaid;
    totalDue = payments.fold(
      0.0,
      (sum, payment) => sum + (payment["due_amount"] ?? 0.0),
    );

    carDetails["إجمالي المدفوع"] = totalPaid;
    carDetails["إجمالي المتبقي"] = totalRemaining;
    carDetails["إجمالي المستحق"] = totalDue;
  }

  Future<void> _fetchCustomerData() async {
    try {
      var docSnapshot =
          await FirebaseFirestore.instance
              .collection("ex_grace")
              .doc(widget.customerId)
              .get();

      if (docSnapshot.exists) {
        var data = docSnapshot.data()!;
        double advancePayment =
            (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
        double totalAmount = (data["total_amount"] as num?)?.toDouble() ?? 0.0;
        double netPromissoryNote =
            (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;

        setState(() {
          customerName = data["customer_name"] ?? "غير متوفر";
          durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
          monthlyPayment =
              (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
          totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
          totalRemaining = netPromissoryNote - totalPaid;
          totalDue = 0.0;

          // carDetails = {
          //   "customer_name": customerName,
          //   "نوع السيارة": data["car_type"] ?? "-",
          //   "الموديل": data["model"] ?? "-",
          //   "المواصفات": data["specifications"] ?? "-",
          //   "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
          //   "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
          //   "اجمالى المبلغ": totalAmount,
          //   "المالك": data["owner"] ?? "-",
          //   "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
          //   "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
          //   "تاريخ الاستحقاق": data["due_date"] ?? "-",
          //   "مبلغ الكمبيالة":
          //       (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
          //   "المقدم": advancePayment,
          //   "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
          //   "صافي الكمبيالة": netPromissoryNote,
          //   " عدد الدفعات ": monthlyPayment,
          //   "المدة بالاشهر": durationMonths,
          //   "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
          //   "إجمالي المدفوع": totalPaid,
          //   "إجمالي المتبقي": totalRemaining,
          //   "إجمالي المستحق": totalDue,
          //   "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
          //   "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
          //   "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
          //   "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
          //   "الملاحظات": data["notes"] ?? "-",
          //   "phone_number": data["phone_number"] ?? "",
          //   "رقم الجوال": data["phone_number"] ?? "", // ✅ احت
          // };
          carDetails = {
            "customer_name": customerName,
            "نوع السيارة": data["car_type"] ?? "-",
            "الموديل": data["model"] ?? "-",
            "المواصفات": data["specifications"] ?? "-",
            "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
            "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
            "اجمالى المبلغ": totalAmount,
            "المالك": data["owner"] ?? "-",
            "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
            "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
            "تاريخ الاستحقاق": data["due_date"] ?? "-",
            "مبلغ الكمبيالة":
                (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
            "المقدم": advancePayment,
            "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
            "صافي الكمبيالة": netPromissoryNote,
            " عدد الدفعات ": monthlyPayment,
            "المدة بالاشهر": durationMonths,
            "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
            "إجمالي المدفوع": totalPaid,
            "إجمالي المتبقي": totalRemaining,
            "إجمالي المستحق": totalDue,
            "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
            "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
            "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
            "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
            "الملاحظات": data["notes"] ?? "-",
            "رقم الهوية": data["search"] ?? "-",
            "phone_number": data["phone_number"] ?? "",
            "رقم الجوال": data["phone_number"] ?? "",

            // ✅ ضيف السطر ده هنا (بثلاث نقط قبل كلمة data)
            ...data,
          };
        });

        var paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection("ex_grace")
                .doc(widget.customerId)
                .collection("payments")
                .orderBy("month_number")
                .get();

        List<Map<String, dynamic>> fetchedPayments = [];
        double runningTotalPaid = advancePayment;

        // ✅ تصفير الـ controllers القديمة
        for (var controller in noteControllers.values) {
          controller.dispose();
        }
        noteControllers.clear();

        if (paymentsSnapshot.docs.isNotEmpty) {
          for (var doc in paymentsSnapshot.docs) {
            var paymentData = doc.data();
            double paymentAmount =
                (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0;
            double? paidAmount =
                (paymentData["paid_amount"] as num?)?.toDouble();

            if (paidAmount != null) {
              runningTotalPaid += paidAmount;
            }

            final monthNum =
                (paymentData["month_number"] as num?)?.toInt() ?? 0;

            // ✅ إنشاء controller للملاحظة
            final noteController = TextEditingController(
              text: paymentData["payment_note"] ?? "",
            );
            noteControllers[monthNum] = noteController;

            Map<String, dynamic> payment = {
              "month_number": monthNum,
              // "month_name": paymentData["month_name"] ?? "",
              "month_name": _formatToMonthYear(paymentData["month_name"] ?? ""),
              "payment_amount": paymentAmount,
              "payment_amount_controller": TextEditingController(
                text:
                    paymentAmount != 0
                        ? NumberFormat(
                          '#,###',
                          'ar',
                        ).format(paymentAmount.toInt())
                        : "",
              ),
              "paid_amount": paidAmount,
              "payment_status":
                  paymentData["payment_status"] ??
                  (paidAmount == null ? "غير مسدد" : "مسدد"),
              "amount_paid": runningTotalPaid,
              "remaining_amount": netPromissoryNote - runningTotalPaid,
              "due_amount":
                  (paidAmount != null) ? (paymentAmount - paidAmount) : 0.0,
              "payment_date": paymentData["payment_date"] ?? "",
              "payment_note": paymentData["payment_note"] ?? "",
              "paymentAmountController": TextEditingController(
                text:
                    paidAmount != null
                        ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
                        : "",
              ),
              "is_new": paymentData["is_new"] ?? false,
            };

            fetchedPayments.add(payment);
          }
        } else {
          fetchedPayments = _generateInitialPayments(
            dueDate: data["due_date"] ?? "",
            advancePayment: advancePayment,
            totalAmount: totalAmount,
            netPromissoryNote: netPromissoryNote,
          );
        }

        setState(() {
          payments = fetchedPayments;
          totalPaid = runningTotalPaid;
          totalRemaining = netPromissoryNote - runningTotalPaid;
          totalDue = _calculateTotalDue();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ خطأ أثناء جلب البيانات: $e");
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> _generateInitialPayments({
    required String dueDate,
    required double advancePayment,
    required double totalAmount,
    required double netPromissoryNote,
  }) {
    List<Map<String, dynamic>> payments = [];
    DateTime? dueDateTime;

    try {
      dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
    } catch (e) {
      dueDateTime = DateTime.now();
    }

    double runningTotalPaid = advancePayment;

    for (int i = 0; i < durationMonths; i++) {
      DateTime currentDate = DateTime(
        dueDateTime?.year ?? DateTime.now().year,
        (dueDateTime?.month ?? DateTime.now().month) + i,
        dueDateTime?.day ?? DateTime.now().day,
      );

      final monthNum = i + 1;
      noteControllers.putIfAbsent(monthNum, () => TextEditingController());

      payments.add({
        "month_number": monthNum,
        "month_name": DateFormat("MM/yyyy").format(currentDate),
        "payment_amount": monthlyPayment,
        "payment_amount_controller": TextEditingController(
          text: monthlyPayment.toStringAsFixed(2),
        ),
        "paid_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": runningTotalPaid,
        "remaining_amount": netPromissoryNote - runningTotalPaid,
        "due_amount": 0.0,
        "payment_date": "",
        "payment_note": "",
        "paymentAmountController": TextEditingController(text: ""),
        "is_new": false,
      });
    }

    return payments;
  }

  double _calculateTotalDue() {
    return payments.fold(0.0, (sum, payment) {
      return sum + (payment["due_amount"] ?? 0.0);
    });
  }

  Future<void> _updatePayment(int index) async {
    try {
      var payment = payments[index];

      String paymentText = payment["paymentAmountController"].text
          .replaceAll(',', '')
          .replaceAll('٬', '');
      double amountPaid =
          paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

      setState(() {
        payment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";
        payment["paid_amount"] = amountPaid;

        double runningTotalPaid = (carDetails["المقدم"] as num).toDouble();
        for (int i = 0; i < payments.length; i++) {
          if (i == index) {
            runningTotalPaid += amountPaid;
          } else {
            runningTotalPaid +=
                (payments[i]["paid_amount"] as num?)?.toDouble() ?? 0.0;
          }
        }

        payment["amount_paid"] = runningTotalPaid;
        payment["remaining_amount"] =
            (carDetails["صافي الكمبيالة"] as num).toDouble() - runningTotalPaid;
        payment["due_amount"] =
            (payment["payment_amount"] as num).toDouble() - amountPaid;

        totalPaid = runningTotalPaid;
        totalRemaining =
            (carDetails["صافي الكمبيالة"] as num).toDouble() - totalPaid;
        totalDue = payments.fold(0.0, (sum, pay) {
          return sum +
              ((pay["paid_amount"] != null)
                  ? (pay["payment_amount"] - (pay["paid_amount"] ?? 0))
                  : pay["payment_amount"]);
        });
      });

      await FirebaseFirestore.instance
          .collection("ex_grace")
          .doc(widget.customerId)
          .collection("payments")
          .doc("month_${payment["month_number"]}")
          .set({
            "month_number": payment["month_number"],
            "month_name": payment["month_name"],
            "payment_amount": payment["payment_amount"],
            "paid_amount": paymentText.isEmpty ? null : amountPaid,
            "payment_status": payment["payment_status"],
            "amount_paid": payment["amount_paid"],
            "remaining_amount": payment["remaining_amount"],
            "due_amount": payment["due_amount"],
            "payment_date": payment["payment_date"],
            "payment_note": payment["payment_note"] ?? "",
            "is_new": payment["is_new"] ?? false,
          });

      await FirebaseFirestore.instance
          .collection("ex_grace")
          .doc(widget.customerId)
          .update({
            "total_paid": totalPaid,
            "total_remaining": totalRemaining,
            "total_due": totalDue,
            "last_update":
                "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}",
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ تم تحديث البيانات بنجاح!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
      }
    }
  }

  // Future<void> _saveChanges() async {
  //   if (isSaving) return;
  //   setState(() => isSaving = true);

  //   try {
  //     final customerDoc = FirebaseFirestore.instance
  //         .collection("ex_grace")
  //         .doc(widget.customerId);

  //     double netPromissoryNote =
  //         (carDetails["صافي الكمبيالة"] as num).toDouble();

  //     await customerDoc.update({
  //       "number_of_payments": payments.length,
  //       "total_paid": totalPaid,
  //       "total_remaining": totalRemaining,
  //       "total_due": totalDue,
  //       "last_update": FieldValue.serverTimestamp(),
  //     });

  //     var paymentsSnapshot = await customerDoc.collection("payments").get();
  //     if (paymentsSnapshot.docs.isNotEmpty) {
  //       var deleteBatch = FirebaseFirestore.instance.batch();
  //       for (var doc in paymentsSnapshot.docs) {
  //         deleteBatch.delete(doc.reference);
  //       }
  //       await deleteBatch.commit();
  //     }

  //     if (payments.isNotEmpty) {
  //       var addBatch = FirebaseFirestore.instance.batch();
  //       for (var payment in payments) {
  //         var paymentRef = customerDoc
  //             .collection("payments")
  //             .doc("month_${payment["month_number"]}");

  //         String paymentAmountText = payment["payment_amount_controller"].text
  //             .replaceAll(',', '')
  //             .replaceAll('٬', '');
  //         double paymentAmount =
  //             paymentAmountText.isEmpty
  //                 ? 0.0
  //                 : (double.tryParse(paymentAmountText) ?? 0.0);

  //         String paidAmountText = payment["paymentAmountController"].text
  //             .replaceAll(',', '')
  //             .replaceAll('٬', '');
  //         double paidAmount =
  //             paidAmountText.isEmpty
  //                 ? 0.0
  //                 : (double.tryParse(paidAmountText) ?? 0.0);

  //         // ✅ الحصول على نص الملاحظة من الـ controller
  //         final monthNum = (payment["month_number"] as num?)?.toInt() ?? 0;
  //         final noteText =
  //             noteControllers[monthNum]?.text ??
  //             (payment["payment_note"] ?? "");

  //         addBatch.set(paymentRef, {
  //           "month_number": payment["month_number"],
  //           "month_name": payment["month_name"],
  //           "payment_amount": paymentAmount,
  //           "paid_amount": paidAmountText.isEmpty ? null : paidAmount,
  //           "payment_status": payment["payment_status"],
  //           "amount_paid": payment["amount_paid"],
  //           "remaining_amount": payment["remaining_amount"],
  //           "due_amount": payment["due_amount"],
  //           "payment_date": payment["payment_date"],
  //           "payment_note": noteText, // ✅ حفظ ملاحظة السداد
  //           "is_new": payment["is_new"] ?? false,
  //         });
  //       }
  //       await addBatch.commit();
  //     }

  //     setState(() {
  //       isSaving = false;
  //       showSuccessDialog = true;
  //     });

  //     Future.delayed(const Duration(seconds: 2), () {
  //       if (mounted) setState(() => showSuccessDialog = false);
  //     });
  //   } catch (e) {
  //     setState(() => isSaving = false);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
  //   }
  // }
  Future<void> _saveChanges() async {
    if (isSaving) return;

    // ✅ الاختيار الافتراضي: حفظ + إرسال تنبيه
    String selectedAction = 'save_with_notify';

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // ✅ فحص رقم الجوال
            final String phoneCheck =
                (carDetails["phone_number"] ?? carDetails["رقم الجوال"] ?? "")
                    .toString()
                    .trim();
            final bool hasPhone = phoneCheck.isNotEmpty;

            return AlertDialog(
              title: const Text(
                'حفظ التعديلات',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختر طريقة الحفظ:',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ✅ حفظ فقط
                    RadioListTile<String>(
                      value: 'save_only',
                      groupValue: selectedAction,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedAction = value!;
                        });
                      },
                      title: const Text(
                        'حفظ فقط',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      secondary: const Icon(Icons.save, color: Colors.blue),
                      activeColor: Colors.blue,
                      contentPadding: EdgeInsets.zero,
                    ),

                    // ✅ حفظ + إرسال تنبيه
                    RadioListTile<String>(
                      value: 'save_with_notify',
                      groupValue: selectedAction,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedAction = value!;
                        });
                      },
                      title: const Text(
                        'حفظ مع إرسال تنبيه للعميل',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'سيتم إرسال رسالة واتساب للعميل',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      secondary: const Icon(
                        Icons.notifications_active,
                        color: Colors.green,
                      ),
                      activeColor: Colors.green,
                      contentPadding: EdgeInsets.zero,
                    ),

                    // ✅ تحذير لو مفيش رقم
                    if (selectedAction == 'save_with_notify' && !hasPhone) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          border: Border.all(color: Colors.orange),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '⚠️ رقم الجوال غير مسجل - سيتم الحفظ فقط',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 12,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.spaceAround,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, null),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext, selectedAction);
                  },
                  child: const Text(
                    'تنفيذ',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;

    // ✅ 1) عملية الحفظ
    setState(() => isSaving = true);

    try {
      final customerDoc = FirebaseFirestore.instance
          .collection("ex_grace")
          .doc(widget.customerId);

      double netPromissoryNote =
          (carDetails["صافي الكمبيالة"] as num).toDouble();

      await customerDoc.update({
        "number_of_payments": payments.length,
        "total_paid": totalPaid,
        "total_remaining": totalRemaining,
        "total_due": totalDue,
        "last_update": FieldValue.serverTimestamp(),
      });

      var paymentsSnapshot = await customerDoc.collection("payments").get();
      if (paymentsSnapshot.docs.isNotEmpty) {
        var deleteBatch = FirebaseFirestore.instance.batch();
        for (var doc in paymentsSnapshot.docs) {
          deleteBatch.delete(doc.reference);
        }
        await deleteBatch.commit();
      }

      if (payments.isNotEmpty) {
        var addBatch = FirebaseFirestore.instance.batch();
        for (var payment in payments) {
          var paymentRef = customerDoc
              .collection("payments")
              .doc("month_${payment["month_number"]}");

          String paymentAmountText = payment["payment_amount_controller"].text
              .replaceAll(',', '')
              .replaceAll('٬', '');
          double paymentAmount =
              paymentAmountText.isEmpty
                  ? 0.0
                  : (double.tryParse(paymentAmountText) ?? 0.0);

          String paidAmountText = payment["paymentAmountController"].text
              .replaceAll(',', '')
              .replaceAll('٬', '');
          double paidAmount =
              paidAmountText.isEmpty
                  ? 0.0
                  : (double.tryParse(paidAmountText) ?? 0.0);

          final monthNum = (payment["month_number"] as num?)?.toInt() ?? 0;
          final noteText =
              noteControllers[monthNum]?.text ??
              (payment["payment_note"] ?? "");

          addBatch.set(paymentRef, {
            "month_number": payment["month_number"],
            "month_name": payment["month_name"],
            "payment_amount": paymentAmount,
            "paid_amount": paidAmountText.isEmpty ? null : paidAmount,
            "payment_status": payment["payment_status"],
            "amount_paid": payment["amount_paid"],
            "remaining_amount": payment["remaining_amount"],
            "due_amount": payment["due_amount"],
            "payment_date": payment["payment_date"],
            "payment_note": noteText,
            "is_new": payment["is_new"] ?? false,
          });
        }
        await addBatch.commit();
      }

      setState(() {
        isSaving = false;
        showSuccessDialog = true;
      });

      // ✅ 2) لو اختار "حفظ مع إرسال تنبيه" - ابعت واتساب
      if (result == 'save_with_notify') {
        await _sendWhatsAppNotification();
      }

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => showSuccessDialog = false);
      });
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
    }
  }

  // ✅ دالة إرسال رسالة واتساب للعميل
  Future<void> _sendWhatsAppNotification() async {
    try {
      // ✅ اقرأ الرقم مباشرة من Firestore (أضمن طريقة)
      String rawPhone = "";

      try {
        final doc =
            await FirebaseFirestore.instance
                .collection("ex_grace") // ← كوليكشن المهلة المنتهية
                .doc(widget.customerId)
                .get();

        if (doc.exists) {
          final data = doc.data()!;
          rawPhone = (data["phone_number"] ?? "").toString().trim();
          print("📱 الرقم من Firestore: $rawPhone");
        }
      } catch (e) {
        print("❌ خطأ في قراءة الرقم من Firestore: $e");
      }

      // ✅ احتياطي: لو مفيش في Firestore، دور في carDetails
      if (rawPhone.isEmpty) {
        rawPhone =
            (carDetails["phone_number"] ?? carDetails["رقم الجوال"] ?? "")
                .toString()
                .trim();
        print("📱 الرقم من carDetails: $rawPhone");
      }

      if (rawPhone.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '⚠️ رقم الجوال غير مسجل في قاعدة البيانات',
                style: TextStyle(fontFamily: 'Amiri'),
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // ✅ تنضيف الرقم
      String phone = rawPhone.replaceAll(RegExp(r'[^\d]'), '').trim();

      if (phone.startsWith('0')) {
        phone = phone.substring(1);
      }

      const String countryCode = '966';
      if (!phone.startsWith(countryCode)) {
        phone = '$countryCode$phone';
      }

      print("📱 الرقم النهائي: $phone");

      // ✅ نص الرسالة مع الرابط
      const String message =
          'عزيزى العميل ..... تم تحديث سداد المهلة الخاص بكم ؛ يمكنكم مراجعة ذلك الرابط للتاكد:\n'
          'https://al-mazhar25.web.app/';

      // ✅ بناء رابط الواتساب
      final String whatsappUrl =
          'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';

      final Uri uri = Uri.parse(whatsappUrl);

      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch WhatsApp');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '✅ تم فتح واتساب مع الرسالة الجاهزة',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("❌ خطأ في إرسال الواتساب: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '⚠️ لم نتمكن من فتح واتساب: $e',
              style: const TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        payments[index]["payment_date"] = DateFormat(
          'yyyy-MM-dd',
        ).format(picked);
      });
    }
  }

  Future<void> _showManualDateInputDialog(
    BuildContext context,
    int index,
  ) async {
    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("أدخل التاريخ يدويًا"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dayController,
                decoration: const InputDecoration(labelText: "اليوم (dd)"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              TextField(
                controller: monthController,
                decoration: const InputDecoration(
                  labelText: "الشهر (اسم الشهر)",
                ),
              ),
              TextField(
                controller: yearController,
                decoration: const InputDecoration(labelText: "العام (yyyy)"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء"),
            ),
            TextButton(
              onPressed: () {
                String day = dayController.text.padLeft(2, '0');
                String month = monthController.text.trim();
                String year = yearController.text;

                int monthNumber = _convertArabicMonthToNumber(month);
                if (monthNumber == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ اسم الشهر غير صحيح!")),
                  );
                  return;
                }

                int dayNumber = int.tryParse(day) ?? 0;
                if (dayNumber < 1 || dayNumber > 30) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ اليوم غير صحيح!")),
                  );
                  return;
                }

                int yearNumber = int.tryParse(year) ?? 0;
                if (yearNumber < 1400 || yearNumber > 1500) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ العام غير صحيح!")),
                  );
                  return;
                }

                String formattedDate =
                    "$yearNumber-${monthNumber.toString().padLeft(2, '0')}-$day";

                setState(() {
                  payments[index]["payment_date"] = formattedDate;
                });
                Navigator.pop(context);
              },
              child: const Text("حفظ"),
            ),
          ],
        );
      },
    );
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

  // Future<void> _moveToExpiredInstallments() async {
  //   try {
  //     bool confirm = await showDialog(
  //       context: context,
  //       builder:
  //           (context) => AlertDialog(
  //             title: const Text("تأكيد النقل"),
  //             content: const Text(
  //               "هل أنت متأكد من نقل هذه البيانات إلى المهلة الجارية؟ سيتم حذفها من القائمة الحالية.",
  //             ),
  //             actions: [
  //               TextButton(
  //                 onPressed: () => Navigator.pop(context, false),
  //                 child: const Text("إلغاء"),
  //               ),
  //               TextButton(
  //                 onPressed: () => Navigator.pop(context, true),
  //                 child: const Text(
  //                   "تأكيد",
  //                   style: TextStyle(color: Colors.red),
  //                 ),
  //               ),
  //             ],
  //           ),
  //     );

  //     if (confirm != true) return;

  //     if (!mounted) return;
  //     setState(() => isLoading = true);

  //     var mainDocRef = FirebaseFirestore.instance
  //         .collection("ex_grace")
  //         .doc(widget.customerId);

  //     var mainDoc = await mainDocRef.get();
  //     if (!mainDoc.exists) {
  //       if (mounted) {
  //         ScaffoldMessenger.of(
  //           context,
  //         ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
  //         setState(() => isLoading = false);
  //       }
  //       return;
  //     }

  //     final srcData = mainDoc.data()!;

  //     Timestamp? createdAt;
  //     try {
  //       if (srcData.containsKey('created_at') &&
  //           srcData['created_at'] != null) {
  //         if (srcData['created_at'] is Timestamp) {
  //           createdAt = srcData['created_at'] as Timestamp;
  //         }
  //       }
  //     } catch (e) {
  //       print("خطأ في استخراج created_at: $e");
  //     }

  //     final timestampToUse =
  //         createdAt ?? (srcData['timestamp'] as Timestamp?) ?? Timestamp.now();

  //     print("📅 استخدام timestamp: $timestampToUse");

  //     final Map<String, dynamic> newData = Map<String, dynamic>.from(srcData);
  //     newData.remove('created_at');
  //     newData.remove('transferred_at');

  //     newData['timestamp'] = timestampToUse;
  //     newData['transferred_back_at'] = FieldValue.serverTimestamp();
  //     newData['original_collection'] = 'ex_grace';

  //     await FirebaseFirestore.instance
  //         .collection("grace_periods")
  //         .doc(widget.customerId)
  //         .set(newData);

  //     var paymentsQuery = await mainDocRef.collection("payments").get();

  //     if (paymentsQuery.docs.isNotEmpty) {
  //       var batch = FirebaseFirestore.instance.batch();

  //       for (var paymentDoc in paymentsQuery.docs) {
  //         var newPaymentRef = FirebaseFirestore.instance
  //             .collection("grace_periods")
  //             .doc(widget.customerId)
  //             .collection("payments")
  //             .doc(paymentDoc.id);
  //         batch.set(newPaymentRef, paymentDoc.data());
  //       }

  //       await batch.commit();
  //     }

  //     await _deleteCollection(mainDocRef.collection("payments"));
  //     await mainDocRef.delete();

  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
  //       );
  //       Navigator.pop(context);
  //     }
  //   } catch (e, stackTrace) {
  //     print("❌ خطأ في النقل: $e");
  //     print("Stack trace: $stackTrace");

  //     if (mounted) {
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
  //       setState(() => isLoading = false);
  //     }
  //   }
  // }
  Future<void> _moveToExpiredInstallments() async {
    // ✅ اختيار الهدف
    String selectedTarget = 'grace_periods'; // الافتراضي: الجارية
    final TextEditingController transferNoteController =
        TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'نقل العميل',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختر الجهة التي تريد نقل العميل إليها:',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ✅ اختيار: المهلة الجارية
                    RadioListTile<String>(
                      value: 'grace_periods',
                      groupValue: selectedTarget,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedTarget = value!;
                        });
                      },
                      title: const Text(
                        'المهلة الجارية',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      secondary: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      activeColor: Colors.green,
                      contentPadding: EdgeInsets.zero,
                    ),

                    // ✅ اختيار: المهلة المتعثرة
                    RadioListTile<String>(
                      value: 'm_grace_periods',
                      groupValue: selectedTarget,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedTarget = value!;
                        });
                      },
                      title: const Text(
                        'المهلة المتعثرة',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      secondary: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red,
                      ),
                      activeColor: Colors.red,
                      contentPadding: EdgeInsets.zero,
                    ),

                    // ✅ حقل ملاحظة النقل (يظهر فقط عند اختيار المتعثرة)
                    if (selectedTarget == 'm_grace_periods') ...[
                      const SizedBox(height: 15),
                      const Divider(),
                      const SizedBox(height: 10),
                      const Text(
                        'ملاحظة النقل:',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: transferNoteController,
                        maxLines: 3,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'اكتب سبب أو ملاحظة نقل العميل للمتعسرة...',
                          hintStyle: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.spaceAround,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, null),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () {
                    // ✅ لو اختار المتعثرة، لازم يكتب ملاحظة النقل
                    if (selectedTarget == 'm_grace_periods' &&
                        transferNoteController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '⚠️ يجب إدخال ملاحظة النقل عند التحويل للمتعسرة',
                            style: TextStyle(fontFamily: 'Amiri'),
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'target': selectedTarget,
                      'transfer_note': transferNoteController.text.trim(),
                    });
                  },
                  child: const Text(
                    'تأكيد النقل',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;

    final String targetCollection = result['target'] as String;
    final String transferNote = result['transfer_note'] as String;

    // ✅ تأكيد نهائي
    String confirmMessage;
    if (targetCollection == 'grace_periods') {
      confirmMessage =
          "هل أنت متأكد من نقل العميل إلى المهلة الجارية؟\nسيتم حذفه من القائمة الحالية.";
    } else {
      confirmMessage =
          "هل أنت متأكد من نقل العميل إلى المهلة المتعثرة؟\nسيتم حذفه من القائمة الحالية.";
    }

    bool finalConfirm = await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("تأكيد نهائي"),
            content: Text(
              confirmMessage,
              style: const TextStyle(fontFamily: 'Amiri', fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("إلغاء"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("تأكيد", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );

    if (finalConfirm != true) return;

    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      // ✅ المستند الأصلي في ex_grace (المهلة المنتهية)
      var mainDocRef = FirebaseFirestore.instance
          .collection("ex_grace")
          .doc(widget.customerId);

      var mainDoc = await mainDocRef.get();
      if (!mainDoc.exists) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
          setState(() => isLoading = false);
        }
        return;
      }

      final srcData = mainDoc.data()!;

      // ✅ استخدم created_at الأصلي للترتيب
      Timestamp? createdAt;
      try {
        if (srcData.containsKey('created_at') &&
            srcData['created_at'] != null) {
          if (srcData['created_at'] is Timestamp) {
            createdAt = srcData['created_at'] as Timestamp;
          }
        }
      } catch (e) {
        print("خطأ في استخراج created_at: $e");
      }

      final timestampToUse =
          createdAt ?? (srcData['timestamp'] as Timestamp?) ?? Timestamp.now();

      // ✅ تجهيز البيانات للنقل
      final Map<String, dynamic> newData = Map<String, dynamic>.from(srcData);
      newData.remove('created_at');
      newData.remove('transferred_at');
      newData.remove('transferred_back_at');

      newData['timestamp'] = timestampToUse;
      newData['transferred_back_at'] = FieldValue.serverTimestamp();
      newData['transferred_at'] = FieldValue.serverTimestamp();
      newData['original_collection'] = 'ex_grace';

      // ✅ لو الهدف المتعثرة، ضيف ملاحظة النقل
      if (targetCollection == 'm_grace_periods') {
        newData["transfer_note"] = transferNote;
        newData["transferred_to"] = "m_grace_periods";
      } else {
        newData["transferred_to"] = "grace_periods";
      }

      // ✅ 1) إنشاء المستند في الكوليكشن الجديد
      await FirebaseFirestore.instance
          .collection(targetCollection)
          .doc(widget.customerId)
          .set(newData);

      // ✅ 2) نقل كل المدفوعات
      var paymentsQuery = await mainDocRef.collection("payments").get();

      if (paymentsQuery.docs.isNotEmpty) {
        var batch = FirebaseFirestore.instance.batch();

        for (var paymentDoc in paymentsQuery.docs) {
          var newPaymentRef = FirebaseFirestore.instance
              .collection(targetCollection)
              .doc(widget.customerId)
              .collection("payments")
              .doc(paymentDoc.id);
          batch.set(newPaymentRef, paymentDoc.data());
        }

        await batch.commit();
      }

      // ✅ 3) حذف المدفوعات القديمة + المستند الأصلي
      await _deleteCollection(mainDocRef.collection("payments"));
      await mainDocRef.delete();

      String destinationName =
          targetCollection == 'grace_periods'
              ? 'المهلة الجارية'
              : 'المهلة المتعثرة';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "✅ تم نقل العميل إلى $destinationName بنجاح",
              style: const TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e, stackTrace) {
      print("❌ خطأ في النقل: $e");
      print("Stack trace: $stackTrace");

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _deleteCollection(CollectionReference collection) async {
    try {
      var snapshot = await collection.get();
      if (snapshot.docs.isNotEmpty) {
        var batch = FirebaseFirestore.instance.batch();
        for (var doc in snapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    } catch (e) {
      print("خطأ في حذف المجموعة: $e");
    }
  }

  Future<void> _showAddPaymentsDialog() async {
    final remainingAmount = totalRemaining;
    final paymentController = TextEditingController();
    final amountController = TextEditingController();
    amountController.text = remainingAmount.toStringAsFixed(2);

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("إضافة دفعات جديدة"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: paymentController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "عدد الدفعات الجديدة",
                      hintText: "أدخل عدد الدفعات المراد إضافتها",
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty) {
                        final newPaymentsCount = int.tryParse(value) ?? 1;
                        final newPaymentAmount =
                            remainingAmount / newPaymentsCount;
                        amountController.text = newPaymentAmount
                            .toStringAsFixed(2);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: "مبلغ السداد الجديد",
                      hintText: "سيتم حساب المبلغ تلقائياً",
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("إلغاء"),
                ),
                TextButton(
                  onPressed: () {
                    if (paymentController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("يجب إدخال عدد الدفعات")),
                      );
                      return;
                    }

                    final newPaymentsCount =
                        int.tryParse(paymentController.text) ?? 1;
                    if (newPaymentsCount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("عدد الدفعات يجب أن يكون أكبر من صفر"),
                        ),
                      );
                      return;
                    }

                    _addNewPayments(
                      newPaymentsCount,
                      double.parse(amountController.text),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text("حفظ"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _addNewPayments(int count, double amount) async {
    try {
      setState(() => isLoading = true);

      int lastMonthNumber =
          payments.isNotEmpty ? payments.last["month_number"] : 0;
      DateTime dueDateTime = DateTime.now();

      if (payments.isNotEmpty && payments.last["month_name"] != null) {
        try {
          var lastDateParts = payments.last["month_name"].toString().split('/');
          if (lastDateParts.length == 3) {
            dueDateTime = DateTime(
              int.parse(lastDateParts[2]),
              int.parse(lastDateParts[1]),
              int.parse(lastDateParts[0]),
            );
          }
        } catch (e) {
          print("Error parsing last payment date: $e");
        }
      }

      double runningTotalPaid =
          payments.isNotEmpty
              ? (payments.last["amount_paid"] as num).toDouble()
              : (carDetails["المقدم"] as num).toDouble();

      List<Map<String, dynamic>> newPayments = [];

      for (int i = 1; i <= count; i++) {
        DateTime currentDate = DateTime(
          dueDateTime.year,
          dueDateTime.month + i,
          dueDateTime.day,
        );

        final monthNum = lastMonthNumber + i;
        noteControllers.putIfAbsent(monthNum, () => TextEditingController());

        newPayments.add({
          "month_number": monthNum,
          "month_name": DateFormat('MM/yyyy').format(currentDate),
          "payment_amount": amount,
          "payment_amount_controller": TextEditingController(
            text: amount.toStringAsFixed(2),
          ),
          "paid_amount": 0.0,
          "payment_status": "غير مسدد",
          "amount_paid": runningTotalPaid,
          "remaining_amount":
              (carDetails["اجمالى المبلغ"] as num).toDouble() -
              runningTotalPaid,
          "due_amount": 0.0,
          "payment_date": "",
          "payment_note": "",
          "paymentAmountController": TextEditingController(text: ""),
          "is_new": true,
        });
      }

      setState(() {
        payments.addAll(newPayments);
        durationMonths += count;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ تم إضافة $count دفعة/دفعات جديدة إلى القائمة"),
        ),
      );
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء إضافة الدفعات: $e")),
      );
    }
  }

  Future<void> _selectMonth(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        payments[index]["month_name"] = DateFormat('MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _showManualMonthInputDialog(
    BuildContext context,
    int index,
  ) async {
    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();

    if (payments[index]["month_name"] != null) {
      try {
        var parts = payments[index]["month_name"].toString().split('/');
        if (parts.length == 3) {
          dayController.text = parts[0];
          monthController.text = parts[1];
          yearController.text = parts[2];
        }
      } catch (e) {
        print("Error parsing date: $e");
      }
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("أدخل التاريخ يدوياً"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dayController,
                decoration: const InputDecoration(labelText: "اليوم (dd)"),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
              ),
              TextField(
                controller: monthController,
                decoration: const InputDecoration(labelText: "الشهر (mm)"),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
              ),
              TextField(
                controller: yearController,
                decoration: const InputDecoration(labelText: "السنة (yyyy)"),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء"),
            ),
            TextButton(
              onPressed: () {
                int day = int.tryParse(dayController.text) ?? 0;
                int month = int.tryParse(monthController.text) ?? 0;
                int year = int.tryParse(yearController.text) ?? 0;

                if (day < 1 || day > 31) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("اليوم يجب أن يكون بين 1 و 31"),
                    ),
                  );
                  return;
                }

                if (month < 1 || month > 12) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("الشهر يجب أن يكون بين 1 و 12"),
                    ),
                  );
                  return;
                }

                if (year < 2000 || year > 2100) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("السنة يجب أن تكون بين 2000 و 2100"),
                    ),
                  );
                  return;
                }

                setState(() {
                  payments[index]["month_name"] =
                      "${day.toString().padLeft(2, '0')}/"
                      "${month.toString().padLeft(2, '0')}/$year";
                });
                Navigator.pop(context);
              },
              child: const Text("حفظ"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: Text(
      //     customerName,
      //     style: const TextStyle(
      //       color: Colors.yellow,
      //       fontFamily: 'Amiri',
      //       fontSize: 30,
      //       fontWeight: FontWeight.bold,
      //     ),
      //   ),
      //   backgroundColor: Colors.blue.shade800,
      //   iconTheme: const IconThemeData(color: Colors.white, size: 30),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(
      //         Icons.read_more_rounded,
      //         color: Colors.white,
      //         size: 30,
      //       ),
      //       onPressed: () {
      //         Navigator.push(
      //           context,
      //           MaterialPageRoute(
      //             builder:
      //                 (context) => EX_GraceShowEdit(
      //                   customerId: widget.customerId,
      //                   carDetails: carDetails,
      //                   moveToExpired: _moveToExpiredInstallments,
      //                 ),
      //           ),
      //         );
      //       },
      //     ),
      //   ],
      // ),
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          customerName,
          style: const TextStyle(
            color: Colors.yellow,
            fontFamily: 'Amiri',
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        actions: [
          // زر التعديل التفصيلي (كان موجوداً مسبقاً)
          IconButton(
            icon: const Icon(
              Icons.read_more_rounded,
              color: Colors.white,
              size: 30,
            ),
            tooltip: 'تفاصيل الكمبيالة',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => EX_GraceShowEdit(
                        customerId: widget.customerId,
                        carDetails: carDetails,
                        moveToExpired: _moveToExpiredInstallments,
                      ),
                ),
              );
            },
          ),
          // قائمة منسدلة للأزرار الثلاثة
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white, size: 30),
            tooltip: 'المزيد',
            onSelected: (value) {
              switch (value) {
                case 'delete_mode':
                  _toggleDeleteMode();
                  break;
                case 'save':
                  if (!isSaving) _saveChanges();
                  break;
                case 'move_to_expired':
                  _moveToExpiredInstallments();
                  break;
              }
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    value: 'delete_mode',
                    child: Row(
                      children: [
                        Icon(
                          isDeleteMode
                              ? Icons.close
                              : Icons.remove_circle_outline,
                          color:
                              isDeleteMode
                                  ? Colors.red
                                  : Colors.orange.shade800,
                        ),
                        const SizedBox(width: 8),
                        Text(isDeleteMode ? 'إلغاء وضع الحذف' : 'وضع الحذف'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'save',
                    enabled: !isSaving,
                    child: Row(
                      children: [
                        isSaving
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Icon(Icons.save, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Text('حفظ التغييرات'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'move_to_expired',
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz, color: Colors.green),
                        SizedBox(width: 8),
                        Text('نقل إلى نوع مهلة اخر '),
                      ],
                    ),
                  ),
                ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          if (isLoading) const Center(child: CircularProgressIndicator()),
          if (!isLoading)
            Column(
              children: [
                // شريط الحذف
                if (isDeleteMode)
                  Container(
                    padding: const EdgeInsets.all(10),
                    color: Colors.orange.shade100,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "وضع الحذف - المحدد: ${selectedPaymentsForDeletion.length}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        Row(
                          children: [
                            if (selectedPaymentsForDeletion.isNotEmpty)
                              ElevatedButton.icon(
                                onPressed: _deleteSelectedPayments,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  "حذف المحدد",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: _toggleDeleteMode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey,
                              ),
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                              ),
                              label: const Text(
                                "إلغاء",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // // ✅ الجدول الموحد - يتقلم مع كامل عرض الشاشة
                // Expanded(
                //   child: LayoutBuilder(
                //     builder: (context, constraints) {
                //       final double totalWidth = constraints.maxWidth;

                //       // نسب الأعمدة للملء الكامل للشاشة
                //       final double colM = totalWidth * 0.05;
                //       final double colMonth = totalWidth * 0.13;
                //       final double colInstallment = totalWidth * 0.11;
                //       final double colPayment = totalWidth * 0.11;
                //       final double colDate = totalWidth * 0.14;
                //       final double colPaid = totalWidth * 0.11;
                //       final double colRemaining = totalWidth * 0.11;
                //       final double colDue = totalWidth * 0.11;
                //       final double colNote = totalWidth * 0.13;

                //       // نسب وضع الحذف
                //       final double dColSelect = totalWidth * 0.10;
                //       final double dColM = totalWidth * 0.10;
                //       final double dColMonth = totalWidth * 0.25;
                //       final double dColInstallment = totalWidth * 0.275;
                //       final double dColStatus = totalWidth * 0.275;

                //       return SingleChildScrollView(
                //         scrollDirection: Axis.vertical,
                //         child: SizedBox(
                //           width: totalWidth,
                //           child: DataTable(
                //             columnSpacing: 0,
                //             horizontalMargin: 0,
                //             dividerThickness: 1.5,
                //             border: TableBorder.all(
                //               color: Colors.black54,
                //               width: 1.0,
                //             ),
                //             headingRowColor: MaterialStateColor.resolveWith(
                //               (states) => Colors.grey.shade300,
                //             ),
                //             headingRowHeight: 50,
                //             dataRowMinHeight: 55,
                //             dataRowMaxHeight: 70,
                //             columns:
                //                 isDeleteMode
                //                     ? [
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "تحديد",
                //                           dColSelect,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader("م", dColM),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "الشهر",
                //                           dColMonth,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "مبلغ الدفعة",
                //                           dColInstallment,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "الحالة",
                //                           dColStatus,
                //                         ),
                //                       ),
                //                     ]
                //                     : [
                //                       DataColumn(
                //                         label: _FixedWidthHeader("م", colM),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "الشهر",
                //                           colMonth,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "مبلغ الدفعة",
                //                           colInstallment,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "السداد",
                //                           colPayment,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "تاريخ السداد",
                //                           colDate,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "المدفوع",
                //                           colPaid,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "المتبقي",
                //                           colRemaining,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "المستحق",
                //                           colDue,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _FixedWidthHeader(
                //                           "ملاحظة السداد",
                //                           colNote,
                //                         ),
                //                       ),
                //                     ],
                //             rows:
                //                 payments.isEmpty
                //                     ? [
                //                       DataRow(
                //                         cells:
                //                             isDeleteMode
                //                                 ? List.generate(
                //                                   5,
                //                                   (_) => DataCell(SizedBox()),
                //                                 )
                //                                 : List.generate(
                //                                   9,
                //                                   (_) => DataCell(SizedBox()),
                //                                 ),
                //                       ),
                //                     ]
                //                     : payments.map((payment) {
                //                       int index = payments.indexOf(payment);
                //                       bool isNewPayment =
                //                           payment["is_new"] == true;
                //                       bool isSelected =
                //                           selectedPaymentsForDeletion.contains(
                //                             payment["month_number"],
                //                           );

                //                       if (isDeleteMode) {
                //                         return DataRow(
                //                           color:
                //                               MaterialStateProperty.resolveWith<
                //                                 Color?
                //                               >((Set<MaterialState> states) {
                //                                 if (isSelected) {
                //                                   return Colors.red.withOpacity(
                //                                     0.2,
                //                                   );
                //                                 }
                //                                 return isNewPayment
                //                                     ? Colors.green.shade50
                //                                     : Colors.transparent;
                //                               }),
                //                           cells: [
                //                             DataCell(
                //                               SizedBox(
                //                                 width: dColSelect,
                //                                 child: Center(
                //                                   child: Checkbox(
                //                                     value: isSelected,
                //                                     onChanged: (value) {
                //                                       _togglePaymentSelection(
                //                                         payment["month_number"],
                //                                       );
                //                                     },
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: dColM,
                //                                 child: Center(
                //                                   child: Text(
                //                                     payment["month_number"]
                //                                         .toString(),
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: dColMonth,
                //                                 child: Center(
                //                                   child: Text(
                //                                     payment["month_name"] ?? "",
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                     ),
                //                                     textAlign: TextAlign.center,
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: dColInstallment,
                //                                 child: Center(
                //                                   child: Text(
                //                                     NumberFormat(
                //                                       '#,###',
                //                                       'ar',
                //                                     ).format(
                //                                       (payment["payment_amount"] ??
                //                                               0.0)
                //                                           .toInt(),
                //                                     ),
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: dColStatus,
                //                                 child: Center(
                //                                   child: Text(
                //                                     payment["payment_status"] ??
                //                                         "غير مسدد",
                //                                     style: TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                       color:
                //                                           payment["payment_status"] ==
                //                                                   "مسدد"
                //                                               ? Colors.green
                //                                               : Colors.red,
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                           ],
                //                         );
                //                       } else {
                //                         return DataRow(
                //                           color:
                //                               MaterialStateProperty.resolveWith<
                //                                 Color
                //                               >((Set<MaterialState> states) {
                //                                 return isNewPayment
                //                                     ? Colors.green.shade50
                //                                     : Colors.transparent;
                //                               }),
                //                           cells: [
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colM,
                //                                 child: Center(
                //                                   child: Text(
                //                                     payment["month_number"]
                //                                         .toString(),
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colMonth,
                //                                 child: Row(
                //                                   mainAxisAlignment:
                //                                       MainAxisAlignment.center,
                //                                   children: [
                //                                     Flexible(
                //                                       child: TextField(
                //                                         controller:
                //                                             TextEditingController(
                //                                               text:
                //                                                   payments[index]["month_name"] ??
                //                                                   "",
                //                                             ),
                //                                         style: const TextStyle(
                //                                           fontFamily: 'Amiri',
                //                                           fontSize: 12,
                //                                           color: Colors.black,
                //                                           fontWeight:
                //                                               FontWeight.bold,
                //                                         ),
                //                                         enabled: false,
                //                                         decoration:
                //                                             const InputDecoration(
                //                                               border:
                //                                                   InputBorder
                //                                                       .none,
                //                                               hintText:
                //                                                   "dd/MM/yyyy",
                //                                             ),
                //                                       ),
                //                                     ),
                //                                     IconButton(
                //                                       padding:
                //                                           const EdgeInsets.all(
                //                                             0,
                //                                           ),
                //                                       constraints:
                //                                           const BoxConstraints(
                //                                             minWidth: 22,
                //                                             minHeight: 22,
                //                                           ),
                //                                       icon: const Icon(
                //                                         Icons.calendar_today,
                //                                         size: 13,
                //                                       ),
                //                                       onPressed:
                //                                           () => _selectMonth(
                //                                             context,
                //                                             index,
                //                                           ),
                //                                     ),
                //                                     IconButton(
                //                                       padding:
                //                                           const EdgeInsets.all(
                //                                             0,
                //                                           ),
                //                                       constraints:
                //                                           const BoxConstraints(
                //                                             minWidth: 22,
                //                                             minHeight: 22,
                //                                           ),
                //                                       icon: const Icon(
                //                                         Icons.edit,
                //                                         size: 13,
                //                                       ),
                //                                       onPressed:
                //                                           () =>
                //                                               _showManualMonthInputDialog(
                //                                                 context,
                //                                                 index,
                //                                               ),
                //                                     ),
                //                                   ],
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colInstallment,
                //                                 child: Center(
                //                                   child: TextField(
                //                                     controller:
                //                                         payment["payment_amount_controller"],
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                     ),
                //                                     keyboardType:
                //                                         TextInputType.number,
                //                                     textAlign: TextAlign.center,
                //                                     inputFormatters: [
                //                                       FilteringTextInputFormatter.allow(
                //                                         RegExp(
                //                                           r'^[\d,٬]*\.?\d{0,2}',
                //                                         ),
                //                                       ),
                //                                       TextInputFormatter.withFunction((
                //                                         oldValue,
                //                                         newValue,
                //                                       ) {
                //                                         try {
                //                                           final text = newValue
                //                                               .text
                //                                               .replaceAll(
                //                                                 ',',
                //                                                 '',
                //                                               )
                //                                               .replaceAll(
                //                                                 '٬',
                //                                                 '',
                //                                               );
                //                                           if (text.isEmpty)
                //                                             return newValue;

                //                                           final cursorPosition =
                //                                               newValue
                //                                                   .selection
                //                                                   .base
                //                                                   .offset;
                //                                           final number =
                //                                               double.tryParse(
                //                                                 text,
                //                                               ) ??
                //                                               0;
                //                                           final formatted =
                //                                               NumberFormat(
                //                                                 '#,###',
                //                                                 'ar',
                //                                               ).format(
                //                                                 number.toInt(),
                //                                               );

                //                                           int
                //                                           newCursorPosition =
                //                                               cursorPosition +
                //                                               (formatted
                //                                                       .length -
                //                                                   newValue
                //                                                       .text
                //                                                       .length);
                //                                           newCursorPosition =
                //                                               newCursorPosition
                //                                                   .clamp(
                //                                                     0,
                //                                                     formatted
                //                                                         .length,
                //                                                   );

                //                                           return newValue.copyWith(
                //                                             text: formatted,
                //                                             selection:
                //                                                 TextSelection.collapsed(
                //                                                   offset:
                //                                                       newCursorPosition,
                //                                                 ),
                //                                           );
                //                                         } catch (e) {
                //                                           return newValue;
                //                                         }
                //                                       }),
                //                                     ],
                //                                     onChanged: (value) {
                //                                       String
                //                                       numericValue = value
                //                                           .replaceAll(',', '')
                //                                           .replaceAll('٬', '');
                //                                       double newAmount =
                //                                           numericValue.isEmpty
                //                                               ? 0.0
                //                                               : (double.tryParse(
                //                                                     numericValue,
                //                                                   ) ??
                //                                                   0.0);
                //                                       setState(() {
                //                                         payment["payment_amount"] =
                //                                             newAmount;
                //                                       });
                //                                     },
                //                                     decoration:
                //                                         const InputDecoration(
                //                                           border:
                //                                               InputBorder.none,
                //                                           contentPadding:
                //                                               EdgeInsets.symmetric(
                //                                                 horizontal: 4,
                //                                               ),
                //                                           hintText:
                //                                               "أدخل المبلغ",
                //                                           hintStyle: TextStyle(
                //                                             fontSize: 12,
                //                                           ),
                //                                         ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colPayment,
                //                                 child: Center(
                //                                   child: TextField(
                //                                     controller:
                //                                         payment["paymentAmountController"],
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                     ),
                //                                     keyboardType:
                //                                         TextInputType.number,
                //                                     textAlign: TextAlign.center,
                //                                     inputFormatters: [
                //                                       FilteringTextInputFormatter.allow(
                //                                         RegExp(
                //                                           r'^[\d,٬]*\.?\d{0,2}',
                //                                         ),
                //                                       ),
                //                                       TextInputFormatter.withFunction((
                //                                         oldValue,
                //                                         newValue,
                //                                       ) {
                //                                         try {
                //                                           final text = newValue
                //                                               .text
                //                                               .replaceAll(
                //                                                 ',',
                //                                                 '',
                //                                               )
                //                                               .replaceAll(
                //                                                 '٬',
                //                                                 '',
                //                                               );
                //                                           if (text.isEmpty)
                //                                             return newValue;

                //                                           final cursorPosition =
                //                                               newValue
                //                                                   .selection
                //                                                   .base
                //                                                   .offset;
                //                                           final number =
                //                                               double.tryParse(
                //                                                 text,
                //                                               ) ??
                //                                               0;
                //                                           final formatted =
                //                                               NumberFormat(
                //                                                 '#,###',
                //                                                 'ar',
                //                                               ).format(
                //                                                 number.toInt(),
                //                                               );

                //                                           int
                //                                           newCursorPosition =
                //                                               cursorPosition +
                //                                               (formatted
                //                                                       .length -
                //                                                   newValue
                //                                                       .text
                //                                                       .length);
                //                                           newCursorPosition =
                //                                               newCursorPosition
                //                                                   .clamp(
                //                                                     0,
                //                                                     formatted
                //                                                         .length,
                //                                                   );

                //                                           return newValue.copyWith(
                //                                             text: formatted,
                //                                             selection:
                //                                                 TextSelection.collapsed(
                //                                                   offset:
                //                                                       newCursorPosition,
                //                                                 ),
                //                                           );
                //                                         } catch (e) {
                //                                           return newValue;
                //                                         }
                //                                       }),
                //                                     ],
                //                                     onChanged: (value) {
                //                                       String
                //                                       numericValue = value
                //                                           .replaceAll(',', '')
                //                                           .replaceAll('٬', '');
                //                                       bool isFieldEmpty =
                //                                           value.isEmpty;
                //                                       double newPayment =
                //                                           isFieldEmpty
                //                                               ? 0.0
                //                                               : (double.tryParse(
                //                                                     numericValue,
                //                                                   ) ??
                //                                                   0.0);
                //                                       double paymentAmount =
                //                                           (payment["payment_amount"]
                //                                                   as num)
                //                                               .toDouble();
                //                                       double netPromissoryNote =
                //                                           (carDetails["صافي الكمبيالة"]
                //                                                   as num)
                //                                               .toDouble();

                //                                       setState(() {
                //                                         payment["payment_status"] =
                //                                             isFieldEmpty
                //                                                 ? "غير مسدد"
                //                                                 : "مسدد";
                //                                         payment["paid_amount"] =
                //                                             newPayment;

                //                                         double cumulativePaid =
                //                                             (carDetails["المقدم"]
                //                                                     as num)
                //                                                 .toDouble();
                //                                         int currentIndex =
                //                                             payments.indexOf(
                //                                               payment,
                //                                             );

                //                                         for (
                //                                           int i = 0;
                //                                           i <= currentIndex;
                //                                           i++
                //                                         ) {
                //                                           var pay = payments[i];
                //                                           if (i ==
                //                                               currentIndex) {
                //                                             cumulativePaid +=
                //                                                 newPayment;
                //                                           } else {
                //                                             cumulativePaid +=
                //                                                 (pay["paid_amount"]
                //                                                         as num?)
                //                                                     ?.toDouble() ??
                //                                                 0.0;
                //                                           }
                //                                         }

                //                                         payment["amount_paid"] =
                //                                             cumulativePaid;
                //                                         payment["remaining_amount"] =
                //                                             netPromissoryNote -
                //                                             cumulativePaid;
                //                                         payment["due_amount"] =
                //                                             (newPayment != null)
                //                                                 ? paymentAmount -
                //                                                     newPayment
                //                                                 : 0.0;

                //                                         totalPaid =
                //                                             cumulativePaid;
                //                                         totalRemaining =
                //                                             netPromissoryNote -
                //                                             totalPaid;
                //                                         totalDue =
                //                                             _calculateTotalDue();
                //                                       });
                //                                     },
                //                                     decoration: InputDecoration(
                //                                       border: InputBorder.none,
                //                                       contentPadding:
                //                                           const EdgeInsets.symmetric(
                //                                             horizontal: 4,
                //                                           ),
                //                                       hintText:
                //                                           payment["payment_status"] ==
                //                                                   "غير مسدد"
                //                                               ? "غير مسدد"
                //                                               : "0",
                //                                       hintStyle: TextStyle(
                //                                         fontFamily: 'Amiri',
                //                                         fontSize: 13,
                //                                         fontWeight:
                //                                             FontWeight.bold,
                //                                         color:
                //                                             payment["payment_status"] ==
                //                                                     "غير مسدد"
                //                                                 ? Colors.red
                //                                                 : Colors.grey,
                //                                       ),
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colDate,
                //                                 child: Row(
                //                                   mainAxisAlignment:
                //                                       MainAxisAlignment.center,
                //                                   children: [
                //                                     Flexible(
                //                                       child: Text(
                //                                         payments[index]["payment_date"]
                //                                                     ?.isEmpty ??
                //                                                 true
                //                                             ? "أدخل تاريخ السداد"
                //                                             : payments[index]["payment_date"],
                //                                         style: TextStyle(
                //                                           fontFamily: 'Amiri',
                //                                           fontSize: 11,
                //                                           color:
                //                                               payments[index]["payment_date"]
                //                                                           ?.isEmpty ??
                //                                                       true
                //                                                   ? Colors.grey
                //                                                   : Colors
                //                                                       .black,
                //                                           fontWeight:
                //                                               FontWeight.bold,
                //                                         ),
                //                                         textAlign:
                //                                             TextAlign.center,
                //                                         overflow:
                //                                             TextOverflow
                //                                                 .ellipsis,
                //                                       ),
                //                                     ),
                //                                     IconButton(
                //                                       padding:
                //                                           const EdgeInsets.all(
                //                                             0,
                //                                           ),
                //                                       constraints:
                //                                           const BoxConstraints(
                //                                             minWidth: 22,
                //                                             minHeight: 22,
                //                                           ),
                //                                       icon: const Icon(
                //                                         Icons.calendar_today,
                //                                         size: 13,
                //                                       ),
                //                                       onPressed:
                //                                           () => _selectDate(
                //                                             context,
                //                                             index,
                //                                           ),
                //                                     ),
                //                                     IconButton(
                //                                       padding:
                //                                           const EdgeInsets.all(
                //                                             0,
                //                                           ),
                //                                       constraints:
                //                                           const BoxConstraints(
                //                                             minWidth: 22,
                //                                             minHeight: 22,
                //                                           ),
                //                                       icon: const Icon(
                //                                         Icons.edit,
                //                                         size: 13,
                //                                       ),
                //                                       onPressed:
                //                                           () =>
                //                                               _showManualDateInputDialog(
                //                                                 context,
                //                                                 index,
                //                                               ),
                //                                     ),
                //                                   ],
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colPaid,
                //                                 child: Center(
                //                                   child: Text(
                //                                     NumberFormat(
                //                                       '#,###.##',
                //                                       'ar',
                //                                     ).format(
                //                                       payment["amount_paid"],
                //                                     ),
                //                                     style: TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 13,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                       color:
                //                                           payment["payment_status"] ==
                //                                                   "غير مسدد"
                //                                               ? Colors.grey
                //                                               : Colors.black,
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colRemaining,
                //                                 child: Center(
                //                                   child: Text(
                //                                     NumberFormat(
                //                                       '#,###.##',
                //                                       'ar',
                //                                     ).format(
                //                                       payment["remaining_amount"],
                //                                     ),
                //                                     style: TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 13,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                       color:
                //                                           payment["payment_status"] ==
                //                                                   "غير مسدد"
                //                                               ? Colors.grey
                //                                               : Colors.black,
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colDue,
                //                                 child: Center(
                //                                   child: Text(
                //                                     NumberFormat(
                //                                       '#,###.##',
                //                                       'ar',
                //                                     ).format(
                //                                       payment["due_amount"],
                //                                     ),
                //                                     style: TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 13,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                       color: () {
                //                                         if (payment["payment_amount"] ==
                //                                             null)
                //                                           return Colors.grey;
                //                                         double dueAmount =
                //                                             payment["due_amount"] ??
                //                                             0;
                //                                         if (dueAmount > 0)
                //                                           return Colors.red;
                //                                         if (dueAmount == 0)
                //                                           return Colors.black;
                //                                         return Colors.green;
                //                                       }(),
                //                                     ),
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                             // ✅ خلية ملاحظة السداد
                //                             DataCell(
                //                               SizedBox(
                //                                 width: colNote,
                //                                 child: Center(
                //                                   child: TextField(
                //                                     controller: noteControllers
                //                                         .putIfAbsent(
                //                                           payment["month_number"],
                //                                           () => TextEditingController(
                //                                             text:
                //                                                 payment["payment_note"] ??
                //                                                 "",
                //                                           ),
                //                                         ),
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 13,
                //                                       color: Colors.black,
                //                                     ),
                //                                     textAlign: TextAlign.right,
                //                                     maxLines: 1,
                //                                     decoration:
                //                                         const InputDecoration(
                //                                           border:
                //                                               InputBorder.none,
                //                                           contentPadding:
                //                                               EdgeInsets.symmetric(
                //                                                 horizontal: 4,
                //                                               ),
                //                                           hintText:
                //                                               "اكتب ملاحظة...",
                //                                           hintStyle: TextStyle(
                //                                             fontFamily: 'Amiri',
                //                                             fontSize: 12,
                //                                             color: Colors.grey,
                //                                           ),
                //                                         ),
                //                                     onChanged: (value) {
                //                                       payment["payment_note"] =
                //                                           value;
                //                                     },
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                           ],
                //                         );
                //                       }
                //                     }).toList(),
                //           ),
                //         ),
                //       );
                //     },
                //   ),
                // ),
                ////////////
                // ✅ الجدول الموحد - مع تثبيت الهيدر وإخفاء شريط التمرير
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double totalWidth = constraints.maxWidth;

                      // نسب الأعمدة للملء الكامل للشاشة (في الوضع العادي)
                      final double colM = totalWidth * 0.05;
                      final double colMonth = totalWidth * 0.13;
                      final double colInstallment = totalWidth * 0.11;
                      final double colPayment = totalWidth * 0.11;
                      final double colDate = totalWidth * 0.14;
                      final double colPaid = totalWidth * 0.11;
                      final double colRemaining = totalWidth * 0.11;
                      final double colDue = totalWidth * 0.11;
                      final double colNote = totalWidth * 0.13;

                      // نسب وضع الحذف
                      final double dColSelect = totalWidth * 0.10;
                      final double dColM = totalWidth * 0.10;
                      final double dColMonth = totalWidth * 0.25;
                      final double dColInstallment = totalWidth * 0.275;
                      final double dColStatus = totalWidth * 0.275;

                      // ✅ بناء الهيدر كـ Sliver ليثبت في الأعلى
                      return CustomScrollView(
                        slivers: [
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _StickyHeaderDelegate(
                              minHeight: 50,
                              maxHeight: 50,
                              child: Container(
                                color: Colors.grey.shade300,
                                child: DataTable(
                                  columnSpacing: 0,
                                  horizontalMargin: 0,
                                  dividerThickness: 1.5,
                                  border: TableBorder.all(
                                    color: Colors.black54,
                                    width: 1.0,
                                  ),
                                  headingRowColor:
                                      MaterialStateColor.resolveWith(
                                        (states) => Colors.grey.shade300,
                                      ),
                                  headingRowHeight: 50,
                                  dataRowMinHeight: 0,
                                  dataRowMaxHeight: 0,
                                  columns:
                                      isDeleteMode
                                          ? [
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "تحديد",
                                                dColSelect,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "م",
                                                dColM,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "الشهر",
                                                dColMonth,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "مبلغ الدفعة",
                                                dColInstallment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "الحالة",
                                                dColStatus,
                                              ),
                                            ),
                                          ]
                                          : [
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "م",
                                                colM,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "الشهر",
                                                colMonth,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "مبلغ الدفعة",
                                                colInstallment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "السداد",
                                                colPayment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "تاريخ السداد",
                                                colDate,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "المدفوع",
                                                colPaid,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "المتبقي",
                                                colRemaining,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "المستحق",
                                                colDue,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _FixedWidthHeader(
                                                "ملاحظة السداد",
                                                colNote,
                                              ),
                                            ),
                                          ],
                                  rows: [], // فارغ لأننا هنعرض البيانات تحته
                                ),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: ScrollConfiguration(
                              behavior: ScrollConfiguration.of(
                                context,
                              ).copyWith(
                                scrollbars: false,
                              ), // ✅ إخفاء شريط التمرير
                              child: SingleChildScrollView(
                                child: DataTable(
                                  columnSpacing: 0,
                                  horizontalMargin: 0,
                                  dividerThickness: 1.5,
                                  border: TableBorder.all(
                                    color: Colors.black54,
                                    width: 1.0,
                                  ),
                                  headingRowHeight:
                                      0, // ✅ إخفاء الهيدر هنا لأننا عملناه فوق
                                  dataRowMinHeight: 55,
                                  dataRowMaxHeight: 70,
                                  columns:
                                      isDeleteMode
                                          ? [
                                            DataColumn(
                                              label: SizedBox(
                                                width: dColSelect,
                                              ),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: dColM),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: dColMonth),
                                            ),
                                            DataColumn(
                                              label: SizedBox(
                                                width: dColInstallment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: SizedBox(
                                                width: dColStatus,
                                              ),
                                            ),
                                          ]
                                          : [
                                            DataColumn(
                                              label: SizedBox(width: colM),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: colMonth),
                                            ),
                                            DataColumn(
                                              label: SizedBox(
                                                width: colInstallment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: SizedBox(
                                                width: colPayment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: colDate),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: colPaid),
                                            ),
                                            DataColumn(
                                              label: SizedBox(
                                                width: colRemaining,
                                              ),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: colDue),
                                            ),
                                            DataColumn(
                                              label: SizedBox(width: colNote),
                                            ),
                                          ],
                                  rows:
                                      payments.isEmpty
                                          ? [
                                            DataRow(
                                              cells:
                                                  isDeleteMode
                                                      ? List.generate(
                                                        5,
                                                        (_) => DataCell(
                                                          SizedBox(),
                                                        ),
                                                      )
                                                      : List.generate(
                                                        9,
                                                        (_) => DataCell(
                                                          SizedBox(),
                                                        ),
                                                      ),
                                            ),
                                          ]
                                          : payments.map((payment) {
                                            int index = payments.indexOf(
                                              payment,
                                            );
                                            bool isNewPayment =
                                                payment["is_new"] == true;
                                            bool isSelected =
                                                selectedPaymentsForDeletion
                                                    .contains(
                                                      payment["month_number"],
                                                    );

                                            if (isDeleteMode) {
                                              return DataRow(
                                                color:
                                                    MaterialStateProperty.resolveWith<
                                                      Color?
                                                    >((
                                                      Set<MaterialState> states,
                                                    ) {
                                                      if (isSelected)
                                                        return Colors.red
                                                            .withOpacity(0.2);
                                                      return isNewPayment
                                                          ? Colors.green.shade50
                                                          : Colors.transparent;
                                                    }),
                                                cells: [
                                                  DataCell(
                                                    SizedBox(
                                                      width: dColSelect,
                                                      child: Center(
                                                        child: Checkbox(
                                                          value: isSelected,
                                                          onChanged:
                                                              (
                                                                value,
                                                              ) => _togglePaymentSelection(
                                                                payment["month_number"],
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: dColM,
                                                      child: Center(
                                                        child: Text(
                                                          payment["month_number"]
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 14,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: dColMonth,
                                                      child: Center(
                                                        child: Text(
                                                          payment["month_name"] ??
                                                              "",
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 14,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: dColInstallment,
                                                      child: Center(
                                                        child: Text(
                                                          NumberFormat(
                                                            '#,###',
                                                            'ar',
                                                          ).format(
                                                            (payment["payment_amount"] ??
                                                                    0.0)
                                                                .toInt(),
                                                          ),
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 14,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: dColStatus,
                                                      child: Center(
                                                        child: Text(
                                                          payment["payment_status"] ??
                                                              "غير مسدد",
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                payment["payment_status"] ==
                                                                        "مسدد"
                                                                    ? Colors
                                                                        .green
                                                                    : Colors
                                                                        .red,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            } else {
                                              return DataRow(
                                                color:
                                                    MaterialStateProperty.resolveWith<
                                                      Color
                                                    >((
                                                      Set<MaterialState> states,
                                                    ) {
                                                      return isNewPayment
                                                          ? Colors.green.shade50
                                                          : Colors.transparent;
                                                    }),
                                                cells: [
                                                  DataCell(
                                                    SizedBox(
                                                      width: colM,
                                                      child: Center(
                                                        child: Text(
                                                          payment["month_number"]
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 14,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colMonth,
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Flexible(
                                                            child: TextField(
                                                              controller:
                                                                  TextEditingController(
                                                                    text:
                                                                        payments[index]["month_name"] ??
                                                                        "",
                                                                  ),
                                                              style: const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 12,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                              enabled: false,
                                                              decoration: const InputDecoration(
                                                                border:
                                                                    InputBorder
                                                                        .none,
                                                                hintText:
                                                                    "dd/MM/yyyy",
                                                              ),
                                                            ),
                                                          ),
                                                          IconButton(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  0,
                                                                ),
                                                            constraints:
                                                                const BoxConstraints(
                                                                  minWidth: 22,
                                                                  minHeight: 22,
                                                                ),
                                                            icon: const Icon(
                                                              Icons
                                                                  .calendar_today,
                                                              size: 13,
                                                            ),
                                                            onPressed:
                                                                () =>
                                                                    _selectMonth(
                                                                      context,
                                                                      index,
                                                                    ),
                                                          ),
                                                          IconButton(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  0,
                                                                ),
                                                            constraints:
                                                                const BoxConstraints(
                                                                  minWidth: 22,
                                                                  minHeight: 22,
                                                                ),
                                                            icon: const Icon(
                                                              Icons.edit,
                                                              size: 13,
                                                            ),
                                                            onPressed:
                                                                () =>
                                                                    _showManualMonthInputDialog(
                                                                      context,
                                                                      index,
                                                                    ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colInstallment,
                                                      child: Center(
                                                        child: TextField(
                                                          controller:
                                                              payment["payment_amount_controller"],
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 14,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          keyboardType:
                                                              TextInputType
                                                                  .number,
                                                          textAlign:
                                                              TextAlign.center,
                                                          inputFormatters: [
                                                            FilteringTextInputFormatter.allow(
                                                              RegExp(
                                                                r'^[\d,٬]*\.?\d{0,2}',
                                                              ),
                                                            ),
                                                            TextInputFormatter.withFunction((
                                                              oldValue,
                                                              newValue,
                                                            ) {
                                                              try {
                                                                final text = newValue
                                                                    .text
                                                                    .replaceAll(
                                                                      ',',
                                                                      '',
                                                                    )
                                                                    .replaceAll(
                                                                      '٬',
                                                                      '',
                                                                    );
                                                                if (text
                                                                    .isEmpty)
                                                                  return newValue;
                                                                final cursorPosition =
                                                                    newValue
                                                                        .selection
                                                                        .base
                                                                        .offset;
                                                                final number =
                                                                    double.tryParse(
                                                                      text,
                                                                    ) ??
                                                                    0;
                                                                final formatted =
                                                                    NumberFormat(
                                                                      '#,###',
                                                                      'ar',
                                                                    ).format(
                                                                      number
                                                                          .toInt(),
                                                                    );
                                                                int
                                                                newCursorPosition =
                                                                    cursorPosition +
                                                                    (formatted
                                                                            .length -
                                                                        newValue
                                                                            .text
                                                                            .length);
                                                                newCursorPosition =
                                                                    newCursorPosition.clamp(
                                                                      0,
                                                                      formatted
                                                                          .length,
                                                                    );
                                                                return newValue.copyWith(
                                                                  text:
                                                                      formatted,
                                                                  selection:
                                                                      TextSelection.collapsed(
                                                                        offset:
                                                                            newCursorPosition,
                                                                      ),
                                                                );
                                                              } catch (e) {
                                                                return newValue;
                                                              }
                                                            }),
                                                          ],
                                                          onChanged: (value) {
                                                            String
                                                            numericValue = value
                                                                .replaceAll(
                                                                  ',',
                                                                  '',
                                                                )
                                                                .replaceAll(
                                                                  '٬',
                                                                  '',
                                                                );
                                                            double newAmount =
                                                                numericValue
                                                                        .isEmpty
                                                                    ? 0.0
                                                                    : (double.tryParse(
                                                                          numericValue,
                                                                        ) ??
                                                                        0.0);
                                                            setState(() {
                                                              payment["payment_amount"] =
                                                                  newAmount;
                                                            });
                                                          },
                                                          decoration:
                                                              const InputDecoration(
                                                                border:
                                                                    InputBorder
                                                                        .none,
                                                                contentPadding:
                                                                    EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          4,
                                                                    ),
                                                                hintText:
                                                                    "أدخل المبلغ",
                                                                hintStyle:
                                                                    TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                    ),
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colPayment,
                                                      child: Center(
                                                        child: TextField(
                                                          controller:
                                                              payment["paymentAmountController"],
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 14,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          keyboardType:
                                                              TextInputType
                                                                  .number,
                                                          textAlign:
                                                              TextAlign.center,
                                                          inputFormatters: [
                                                            FilteringTextInputFormatter.allow(
                                                              RegExp(
                                                                r'^[\d,٬]*\.?\d{0,2}',
                                                              ),
                                                            ),
                                                            TextInputFormatter.withFunction((
                                                              oldValue,
                                                              newValue,
                                                            ) {
                                                              try {
                                                                final text = newValue
                                                                    .text
                                                                    .replaceAll(
                                                                      ',',
                                                                      '',
                                                                    )
                                                                    .replaceAll(
                                                                      '٬',
                                                                      '',
                                                                    );
                                                                if (text
                                                                    .isEmpty)
                                                                  return newValue;
                                                                final cursorPosition =
                                                                    newValue
                                                                        .selection
                                                                        .base
                                                                        .offset;
                                                                final number =
                                                                    double.tryParse(
                                                                      text,
                                                                    ) ??
                                                                    0;
                                                                final formatted =
                                                                    NumberFormat(
                                                                      '#,###',
                                                                      'ar',
                                                                    ).format(
                                                                      number
                                                                          .toInt(),
                                                                    );
                                                                int
                                                                newCursorPosition =
                                                                    cursorPosition +
                                                                    (formatted
                                                                            .length -
                                                                        newValue
                                                                            .text
                                                                            .length);
                                                                newCursorPosition =
                                                                    newCursorPosition.clamp(
                                                                      0,
                                                                      formatted
                                                                          .length,
                                                                    );
                                                                return newValue.copyWith(
                                                                  text:
                                                                      formatted,
                                                                  selection:
                                                                      TextSelection.collapsed(
                                                                        offset:
                                                                            newCursorPosition,
                                                                      ),
                                                                );
                                                              } catch (e) {
                                                                return newValue;
                                                              }
                                                            }),
                                                          ],
                                                          onChanged: (value) {
                                                            String
                                                            numericValue = value
                                                                .replaceAll(
                                                                  ',',
                                                                  '',
                                                                )
                                                                .replaceAll(
                                                                  '٬',
                                                                  '',
                                                                );
                                                            bool isFieldEmpty =
                                                                value.isEmpty;
                                                            double newPayment =
                                                                isFieldEmpty
                                                                    ? 0.0
                                                                    : (double.tryParse(
                                                                          numericValue,
                                                                        ) ??
                                                                        0.0);
                                                            double
                                                            paymentAmount =
                                                                (payment["payment_amount"]
                                                                        as num)
                                                                    .toDouble();
                                                            double
                                                            netPromissoryNote =
                                                                (carDetails["صافي الكمبيالة"]
                                                                        as num)
                                                                    .toDouble();

                                                            setState(() {
                                                              payment["payment_status"] =
                                                                  isFieldEmpty
                                                                      ? "غير مسدد"
                                                                      : "مسدد";
                                                              payment["paid_amount"] =
                                                                  newPayment;
                                                              double
                                                              cumulativePaid =
                                                                  (carDetails["المقدم"]
                                                                          as num)
                                                                      .toDouble();
                                                              int currentIndex =
                                                                  payments
                                                                      .indexOf(
                                                                        payment,
                                                                      );
                                                              for (
                                                                int i = 0;
                                                                i <=
                                                                    currentIndex;
                                                                i++
                                                              ) {
                                                                var pay =
                                                                    payments[i];
                                                                if (i ==
                                                                    currentIndex) {
                                                                  cumulativePaid +=
                                                                      newPayment;
                                                                } else {
                                                                  cumulativePaid +=
                                                                      (pay["paid_amount"]
                                                                              as num?)
                                                                          ?.toDouble() ??
                                                                      0.0;
                                                                }
                                                              }
                                                              payment["amount_paid"] =
                                                                  cumulativePaid;
                                                              payment["remaining_amount"] =
                                                                  netPromissoryNote -
                                                                  cumulativePaid;
                                                              payment["due_amount"] =
                                                                  paymentAmount -
                                                                  newPayment;
                                                              totalPaid =
                                                                  cumulativePaid;
                                                              totalRemaining =
                                                                  netPromissoryNote -
                                                                  totalPaid;
                                                              totalDue =
                                                                  _calculateTotalDue();
                                                            });
                                                          },
                                                          decoration: InputDecoration(
                                                            border:
                                                                InputBorder
                                                                    .none,
                                                            contentPadding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal: 4,
                                                                ),
                                                            hintText:
                                                                payment["payment_status"] ==
                                                                        "غير مسدد"
                                                                    ? "غير مسدد"
                                                                    : "0",
                                                            hintStyle: TextStyle(
                                                              fontFamily:
                                                                  'Amiri',
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  payment["payment_status"] ==
                                                                          "غير مسدد"
                                                                      ? Colors
                                                                          .red
                                                                      : Colors
                                                                          .grey,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colDate,
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              payments[index]["payment_date"]
                                                                          ?.isEmpty ??
                                                                      true
                                                                  ? "أدخل تاريخ السداد"
                                                                  : payments[index]["payment_date"],
                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 11,
                                                                color:
                                                                    payments[index]["payment_date"]?.isEmpty ??
                                                                            true
                                                                        ? Colors
                                                                            .grey
                                                                        : Colors
                                                                            .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          IconButton(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  0,
                                                                ),
                                                            constraints:
                                                                const BoxConstraints(
                                                                  minWidth: 22,
                                                                  minHeight: 22,
                                                                ),
                                                            icon: const Icon(
                                                              Icons
                                                                  .calendar_today,
                                                              size: 13,
                                                            ),
                                                            onPressed:
                                                                () =>
                                                                    _selectDate(
                                                                      context,
                                                                      index,
                                                                    ),
                                                          ),
                                                          IconButton(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  0,
                                                                ),
                                                            constraints:
                                                                const BoxConstraints(
                                                                  minWidth: 22,
                                                                  minHeight: 22,
                                                                ),
                                                            icon: const Icon(
                                                              Icons.edit,
                                                              size: 13,
                                                            ),
                                                            onPressed:
                                                                () =>
                                                                    _showManualDateInputDialog(
                                                                      context,
                                                                      index,
                                                                    ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colPaid,
                                                      child: Center(
                                                        child: Text(
                                                          NumberFormat(
                                                            '#,###.##',
                                                            'ar',
                                                          ).format(
                                                            payment["amount_paid"],
                                                          ),
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                payment["payment_status"] ==
                                                                        "غير مسدد"
                                                                    ? Colors
                                                                        .grey
                                                                    : Colors
                                                                        .black,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colRemaining,
                                                      child: Center(
                                                        child: Text(
                                                          NumberFormat(
                                                            '#,###.##',
                                                            'ar',
                                                          ).format(
                                                            payment["remaining_amount"],
                                                          ),
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                payment["payment_status"] ==
                                                                        "غير مسدد"
                                                                    ? Colors
                                                                        .grey
                                                                    : Colors
                                                                        .black,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colDue,
                                                      child: Center(
                                                        child: Text(
                                                          NumberFormat(
                                                            '#,###.##',
                                                            'ar',
                                                          ).format(
                                                            payment["due_amount"],
                                                          ),
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: () {
                                                              if (payment["payment_amount"] ==
                                                                  null)
                                                                return Colors
                                                                    .grey;
                                                              double dueAmount =
                                                                  payment["due_amount"] ??
                                                                  0;
                                                              if (dueAmount > 0)
                                                                return Colors
                                                                    .red;
                                                              if (dueAmount ==
                                                                  0)
                                                                return Colors
                                                                    .black;
                                                              return Colors
                                                                  .green;
                                                            }(),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: colNote,
                                                      child: Center(
                                                        child: TextField(
                                                          controller: noteControllers
                                                              .putIfAbsent(
                                                                payment["month_number"],
                                                                () => TextEditingController(
                                                                  text:
                                                                      payment["payment_note"] ??
                                                                      "",
                                                                ),
                                                              ),
                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Amiri',
                                                                fontSize: 13,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                              ),
                                                          textAlign:
                                                              TextAlign.right,
                                                          maxLines: 1,
                                                          decoration: const InputDecoration(
                                                            border:
                                                                InputBorder
                                                                    .none,
                                                            contentPadding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal: 4,
                                                                ),
                                                            hintText:
                                                                "اكتب ملاحظة...",
                                                            hintStyle:
                                                                TextStyle(
                                                                  fontFamily:
                                                                      'Amiri',
                                                                  fontSize: 12,
                                                                  color:
                                                                      Colors
                                                                          .grey,
                                                                ),
                                                          ),
                                                          onChanged: (value) {
                                                            payment["payment_note"] =
                                                                value;
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }
                                          }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                ////////////
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add, size: 45),
                    label: const Text(
                      "إضافة دفعات جديدة",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _showAddPaymentsDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          if (isSaving || isDeleting)
            const Center(child: CircularProgressIndicator()),
          if (showSuccessDialog)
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
                  children: const [
                    Icon(Icons.check_circle, color: Colors.green, size: 50),
                    SizedBox(height: 15),
                    Text(
                      'تم الحفظ بنجاح ☺',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'سيتم إغلاق هذه الرسالة تلقائياً...',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      // floatingActionButton: Column(
      //   mainAxisAlignment: MainAxisAlignment.end,
      //   crossAxisAlignment: CrossAxisAlignment.end,
      //   children: [
      //     FloatingActionButton(
      //       onPressed: _toggleDeleteMode,
      //       heroTag: 'حذف دفعات',
      //       mini: true,
      //       child: Icon(
      //         isDeleteMode ? Icons.close : Icons.remove_circle_outline,
      //       ),
      //       backgroundColor:
      //           isDeleteMode
      //               ? Colors.red
      //               : const Color.fromARGB(255, 175, 65, 14),
      //       foregroundColor: Colors.white,
      //     ),
      //     const SizedBox(height: 16),
      //     FloatingActionButton(
      //       onPressed: _saveChanges,
      //       child:
      //           isSaving
      //               ? const CircularProgressIndicator(color: Colors.white)
      //               : const Icon(Icons.save),
      //       backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
      //       mini: true,
      //     ),
      //     const SizedBox(height: 16),
      //     FloatingActionButton(
      //       onPressed: _moveToExpiredInstallments,
      //       heroTag: 'نقل الى المهلة الجارية',
      //       child: const Icon(Icons.swap_horiz),
      //       backgroundColor: Colors.green,
      //       mini: true,
      //     ),
      //     const SizedBox(height: 16),
      //   ],
      // ),
    );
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
}

class _FixedWidthHeader extends StatelessWidget {
  final String text;
  final double width;

  const _FixedWidthHeader(this.text, this.width);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      alignment: Alignment.center,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
