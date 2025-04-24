// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/grace_show_edit.dart';

// class GraceCustomersDetails extends StatefulWidget {
//   final String customerId;

//   const GraceCustomersDetails({super.key, required this.customerId});

//   @override
//   _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
// }

// class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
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

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       var docSnapshot =
//           await FirebaseFirestore.instance
//               .collection("grace_periods")
//               .doc(widget.customerId)
//               .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;

//         if (mounted) {
//           setState(() {
//             customerName = data["customer_name"] ?? "غير متوفر";
//             durationMonths =
//                 (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
//             monthlyPayment =
//                 (data["monthly_payment"] as num?)?.toDouble() ?? 0.0;
//             totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
//             totalRemaining =
//                 (data["total_remaining"] as num?)?.toDouble() ?? 0.0;
//             totalDue = (data["total_due"] as num?)?.toDouble() ?? 0.0;

//             carDetails = {
//               "customer_name": customerName,
//               "نوع السيارة": data["car_type"] ?? "-",
//               "الموديل": data["model"] ?? "-",
//               "المواصفات": data["specifications"] ?? "-",
//               "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
//               "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
//               "اجمالى المبلغ":
//                   (data["total_amount"] as num?)?.toDouble() ?? 0.0,
//               "المالك": data["owner"] ?? "-",
//               "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
//               "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
//               "تاريخ الاستحقاق": data["due_date"] ?? "-",
//               "مبلغ الكمبيالة":
//                   (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
//               "المقدم": (data["advance_payment"] as num?)?.toDouble() ?? 0.0,
//               "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
//               "صافي الكمبيالة":
//                   (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0,
//               "الدفعة الشهرية": monthlyPayment,
//               "المدة بالاشهر": durationMonths,
//               "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//               "إجمالي المدفوع": totalPaid,
//               "إجمالي المتبقي": totalRemaining,
//               "إجمالي المستحق": totalDue,
//               "الربح الشهرى":
//                   (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//               "الربح السنوي":
//                   (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//               "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//               "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//               "الملاحظات": data["notes"] ?? "-",
//             };
//           });
//         }

//         var paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection("grace_periods")
//                 .doc(widget.customerId)
//                 .collection("payments")
//                 .orderBy("month_number")
//                 .get();

//         List<Map<String, dynamic>> fetchedPayments =
//             paymentsSnapshot.docs.map((doc) {
//               var paymentData = doc.data();
//               return {
//                 "month_number":
//                     (paymentData["month_number"] as num?)?.toInt() ?? 0,
//                 "month_name": paymentData["month_name"] ?? "",
//                 "payment_amount":
//                     (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0,
//                 "paid_amount":
//                     (paymentData["paid_amount"] as num?)?.toDouble() ?? 0.0,
//                 "payment_status": paymentData["payment_status"] ?? "غير مسدد",
//                 "amount_paid":
//                     (paymentData["amount_paid"] as num?)?.toDouble() ?? 0.0,
//                 "remaining_amount":
//                     (paymentData["remaining_amount"] as num?)?.toDouble() ??
//                     0.0,
//                 "due_amount":
//                     (paymentData["due_amount"] as num?)?.toDouble() ?? 0.0,
//                 "payment_date": paymentData["payment_date"] ?? "",
//                 "paymentAmountController": TextEditingController(
//                   text:
//                       (paymentData["paid_amount"] as num?)?.toDouble() == 0
//                           ? ""
//                           : (paymentData["paid_amount"] as num).toString(),
//                 ),
//                 "is_new": paymentData["is_new"] ?? false,
//               };
//             }).toList();

//         if (mounted) {
//           setState(() {
//             payments =
//                 fetchedPayments.isEmpty
//                     ? _generatePayments(data["due_date"] ?? "")
//                     : fetchedPayments;
//             isLoading = false;
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() => isLoading = false);
//         }
//       }
//     } catch (e) {
//       print("❌ خطأ أثناء جلب البيانات: $e");
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   List<Map<String, dynamic>> _generatePayments(String dueDate) {
//     List<Map<String, dynamic>> payments = [];

//     DateTime? dueDateTime;
//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     double netPromissoryNote =
//         (carDetails["صافي الكمبيالة"] as num?)?.toDouble() ?? 0.0;
//     double advancePayment = (carDetails["المقدم"] as num?)?.toDouble() ?? 0.0;
//     double paymentAmount =
//         (netPromissoryNote - advancePayment) / durationMonths;

//     for (int i = 0; i < durationMonths; i++) {
//       DateTime currentDate = DateTime(
//         dueDateTime?.year ?? DateTime.now().year,
//         (dueDateTime?.month ?? DateTime.now().month) + i,
//         dueDateTime?.day ?? DateTime.now().day,
//       );

//       payments.add({
//         "month_number": i + 1,
//         "month_name": DateFormat("MM/yyyy").format(currentDate),
//         "payment_amount": paymentAmount,
//         "paid_amount": 0.0,
//         "payment_status": "غير مسدد",
//         "amount_paid": 0.0,
//         "remaining_amount": 0.0,
//         "due_amount": 0.0,
//         "payment_date": "",
//         "paymentAmountController": TextEditingController(text: ""),
//         "is_new": false,
//       });
//     }

//     return payments;
//   }

//   Future<void> _updatePayment(int index) async {
//     try {
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       Map<String, dynamic> payment = payments[index];
//       String paymentText = payment["paymentAmountController"]?.text ?? "";
//       double amountPaid =
//           paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//       payment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";

//       if (paymentText.isNotEmpty) {
//         double newTotalPaid = totalPaid + amountPaid;
//         payment["paid_amount"] = amountPaid;
//         payment["amount_paid"] = newTotalPaid;
//         payment["remaining_amount"] = totalRemaining - amountPaid;
//         payment["due_amount"] =
//             payment["remaining_amount"] > 0 ? payment["remaining_amount"] : 0.0;
//       } else {
//         payment["paid_amount"] = 0.0;
//         payment["amount_paid"] = 0.0;
//         payment["remaining_amount"] = 0.0;
//         payment["due_amount"] = 0.0;
//       }

//       await customerDoc
//           .collection("payments")
//           .doc("month_${payment["month_number"]}")
//           .set({
//             "month_number": payment["month_number"],
//             "month_name": payment["month_name"],
//             "payment_amount": payment["payment_amount"],
//             "paid_amount": payment["paid_amount"],
//             "payment_status": payment["payment_status"],
//             "amount_paid": payment["amount_paid"],
//             "remaining_amount": payment["remaining_amount"],
//             "due_amount": payment["due_amount"],
//             "payment_date": payment["payment_date"],
//             "is_new": payment["is_new"] ?? false,
//           });

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//       });

//       if (mounted) {
//         setState(() {
//           payments[index] = payment;
//         });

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
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       for (var payment in payments) {
//         String paymentText = payment["paymentAmountController"]?.text ?? "";
//         double paymentAmount =
//             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//         await customerDoc
//             .collection("payments")
//             .doc("month_${payment["month_number"]}")
//             .set({
//               "month_number": payment["month_number"],
//               "month_name": payment["month_name"],
//               "payment_amount": payment["payment_amount"],
//               "paid_amount": paymentAmount,
//               "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
//               "amount_paid": payment["amount_paid"],
//               "remaining_amount": payment["remaining_amount"],
//               "due_amount": payment["due_amount"],
//               "payment_date": payment["payment_date"],
//               "is_new": payment["is_new"] ?? false,
//             });
//       }

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//         "total_due": totalDue,
//         "number_of_payments": durationMonths,
//       });

//       setState(() {
//         isSaving = false;
//         showSuccessDialog = true;
//       });

//       Future.delayed(const Duration(seconds: 2), () {
//         if (mounted) {
//           setState(() => showSuccessDialog = false);
//         }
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

//   Future<void> _moveToExpiredInstallments() async {
//     try {
//       bool confirm = await showDialog(
//         context: context,
//         builder:
//             (context) => AlertDialog(
//               title: const Text("تأكيد النقل"),
//               content: const Text(
//                 "هل أنت متأكد من نقل هذه البيانات إلى المهلة المنتهية؟ سيتم حذفها من القائمة الحالية.",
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

//       setState(() => isLoading = true);

//       var mainDocRef = FirebaseFirestore.instance
//           .collection("grace_periods")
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

//       await FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId)
//           .set({
//             ...mainDoc.data()!,
//             "transferred_at": FieldValue.serverTimestamp(),
//             "original_collection": "grace_periods",
//           });

//       var paymentsQuery = await mainDocRef.collection("payments").get();
//       var batch = FirebaseFirestore.instance.batch();
//       for (var paymentDoc in paymentsQuery.docs) {
//         var newPaymentRef = FirebaseFirestore.instance
//             .collection("ex_grace")
//             .doc(widget.customerId)
//             .collection("payments")
//             .doc(paymentDoc.id);
//         batch.set(newPaymentRef, paymentDoc.data());
//       }
//       await batch.commit();

//       await _deleteCollection(mainDocRef.collection("payments"));
//       await mainDocRef.delete();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   Future<void> _deleteCollection(CollectionReference collection) async {
//     var snapshot = await collection.get();
//     var batch = FirebaseFirestore.instance.batch();
//     for (var doc in snapshot.docs) {
//       batch.delete(doc.reference);
//     }
//     await batch.commit();
//   }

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

//       // الحصول على آخر شهر مدفوع
//       int lastMonthNumber =
//           payments.isNotEmpty ? payments.last["month_number"] : 0;

//       // الحصول على تاريخ آخر دفعة
//       String lastPaymentDate =
//           payments.isNotEmpty && payments.last["month_name"] != null
//               ? payments.last["month_name"]
//               : DateFormat("MM/yyyy").format(DateTime.now());

//       // تحليل التاريخ لاستخدامه في التواريخ الجديدة
//       final lastDateParts = lastPaymentDate.split('/');
//       int month = int.tryParse(lastDateParts[0]) ?? DateTime.now().month;
//       int year = int.tryParse(lastDateParts[1]) ?? DateTime.now().year;

//       List<Map<String, dynamic>> newPayments = [];

//       for (int i = 1; i <= count; i++) {
//         // حساب التاريخ الجديد
//         month++;
//         if (month > 12) {
//           month = 1;
//           year++;
//         }

//         newPayments.add({
//           "month_number": lastMonthNumber + i,
//           "month_name": "${month.toString().padLeft(2, '0')}/$year",
//           "payment_amount": amount,
//           "paid_amount": 0.0,
//           "payment_status": "غير مسدد",
//           "amount_paid": totalPaid,
//           "remaining_amount": totalRemaining,
//           "due_amount": amount,
//           "payment_date": "",
//           "paymentAmountController": TextEditingController(text: ""),
//           "is_new": true,
//         });
//       }

//       // حفظ الدفعات الجديدة في Firestore
//       var batch = FirebaseFirestore.instance.batch();
//       var paymentsRef = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId)
//           .collection("payments");

//       for (var payment in newPayments) {
//         var docRef = paymentsRef.doc("month_${payment["month_number"]}");
//         batch.set(docRef, {
//           "month_number": payment["month_number"],
//           "month_name": payment["month_name"],
//           "payment_amount": payment["payment_amount"],
//           "paid_amount": payment["paid_amount"],
//           "payment_status": payment["payment_status"],
//           "amount_paid": payment["amount_paid"],
//           "remaining_amount": payment["remaining_amount"],
//           "due_amount": payment["due_amount"],
//           "payment_date": payment["payment_date"],
//           "is_new": payment["is_new"],
//         });
//       }

//       // تحديث عدد الدفعات في المستند الرئيسي
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       batch.update(customerDoc, {"number_of_payments": durationMonths + count});

//       await batch.commit();

//       // تحديث القائمة المحلية
//       setState(() {
//         payments.addAll(newPayments);
//         durationMonths += count;
//         isLoading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("✅ تم إضافة $count دفعة/دفعات جديدة")),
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
//         payments[index]["month_name"] = DateFormat('MM/yyyy').format(picked);
//       });
//     }
//   }

//   Future<void> _showManualMonthInputDialog(
//     BuildContext context,
//     int index,
//   ) async {
//     TextEditingController monthController = TextEditingController(
//       text: payments[index]["month_name"],
//     );
//     TextEditingController yearController = TextEditingController();

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("أدخل الشهر يدوياً"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: monthController,
//                 decoration: const InputDecoration(
//                   labelText: "الشهر (رقم 1-12)",
//                 ),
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
//                 int month = int.tryParse(monthController.text) ?? 0;
//                 int year = int.tryParse(yearController.text) ?? 0;

//                 if (month < 1 || month > 12) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text("❌ رقم الشهر يجب أن يكون بين 1 و 12"),
//                     ),
//                   );
//                   return;
//                 }

//                 if (year < 1400 || year > 2100) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text("❌ السنة يجب أن تكون بين 2000 و 2100"),
//                     ),
//                   );
//                   return;
//                 }

//                 setState(() {
//                   payments[index]["month_name"] =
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
//             fontSize: 35,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white, size: 50),
//         actions: [
//           IconButton(
//             icon: const Icon(
//               Icons.read_more_rounded,
//               color: Colors.white,
//               size: 50,
//             ),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder:
//                       (context) => GraceShowEdit(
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
//           isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : Column(
//                 children: [
//                   Expanded(
//                     child: LayoutBuilder(
//                       builder: (context, constraints) {
//                         return SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               minWidth: constraints.maxWidth,
//                             ),
//                             child: SingleChildScrollView(
//                               scrollDirection: Axis.vertical,
//                               child: DataTable(
//                                 columnSpacing: 20.0,
//                                 dividerThickness: 1.5,
//                                 headingRowColor: MaterialStateColor.resolveWith(
//                                   (states) => Colors.grey.shade300,
//                                 ),
//                                 border: TableBorder.all(
//                                   color: Colors.black54,
//                                   width: 1.0,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       "م",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "الشهر",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "مبلغ الدفعة",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "تاريخ السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المدفوع",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المتبقي",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المستحق",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                                 rows:
//                                     payments.map((payment) {
//                                       int index = payments.indexOf(payment);
//                                       bool isNewPayment =
//                                           payment["is_new"] == true;
//                                       return DataRow(
//                                         color:
//                                             MaterialStateProperty.resolveWith<
//                                               Color
//                                             >((Set<MaterialState> states) {
//                                               return isNewPayment
//                                                   ? Colors.green.shade50
//                                                   : Colors.transparent;
//                                             }),
//                                         cells: [
//                                           DataCell(
//                                             Text(
//                                               payment["month_number"]
//                                                   .toString(),
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: TextField(
//                                                     controller:
//                                                         TextEditingController(
//                                                           text:
//                                                               payments[index]["month_name"] ??
//                                                               "",
//                                                         ),
//                                                     style: const TextStyle(
//                                                       fontSize: 20,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     enabled: false,
//                                                     decoration:
//                                                         const InputDecoration(
//                                                           border:
//                                                               InputBorder.none,
//                                                           hintText: "MM/YYYY",
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.calendar_today,
//                                                   ),
//                                                   onPressed:
//                                                       () => _selectMonth(
//                                                         context,
//                                                         index,
//                                                       ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(Icons.edit),
//                                                   onPressed:
//                                                       () =>
//                                                           _showManualMonthInputDialog(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["payment_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             TextField(
//                                               controller:
//                                                   payment["paymentAmountController"],
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               keyboardType:
//                                                   TextInputType.number,
//                                               textAlign: TextAlign.center,
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter.allow(
//                                                   RegExp(r'^\d+\.?\d{0,2}'),
//                                                 ),
//                                               ],
//                                               onChanged: (value) {
//                                                 double newPayment =
//                                                     value.isEmpty
//                                                         ? 0.0
//                                                         : double.tryParse(
//                                                               value,
//                                                             ) ??
//                                                             0.0;
//                                                 double oldPayment =
//                                                     (payment["paid_amount"]
//                                                             as num?)
//                                                         ?.toDouble() ??
//                                                     0.0;

//                                                 setState(() {
//                                                   payment["paid_amount"] =
//                                                       newPayment;
//                                                   payment["payment_status"] =
//                                                       value.isEmpty
//                                                           ? "غير مسدد"
//                                                           : "مسدد";

//                                                   if (value.isNotEmpty) {
//                                                     totalPaid =
//                                                         totalPaid -
//                                                         oldPayment +
//                                                         newPayment;
//                                                     totalRemaining =
//                                                         totalRemaining +
//                                                         oldPayment -
//                                                         newPayment;

//                                                     payment["amount_paid"] =
//                                                         totalPaid;
//                                                     payment["remaining_amount"] =
//                                                         totalRemaining;
//                                                     payment["due_amount"] =
//                                                         (payment["payment_amount"]
//                                                                 as num)
//                                                             .toDouble() -
//                                                         newPayment;

//                                                     totalDue = payments.fold(
//                                                       0.0,
//                                                       (sum, pay) =>
//                                                           sum +
//                                                           ((pay["due_amount"]
//                                                                       as num?)
//                                                                   ?.toDouble() ??
//                                                               0.0),
//                                                     );
//                                                   } else {
//                                                     payment["amount_paid"] =
//                                                         0.0;
//                                                     payment["remaining_amount"] =
//                                                         0.0;
//                                                     payment["due_amount"] = 0.0;
//                                                   }
//                                                 });
//                                               },
//                                               decoration: InputDecoration(
//                                                 border: InputBorder.none,
//                                                 hintText: "غير مسدد",
//                                                 hintStyle: TextStyle(
//                                                   fontSize: 20,
//                                                   fontWeight: FontWeight.bold,
//                                                   color: Colors.red,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: TextField(
//                                                     controller:
//                                                         TextEditingController(
//                                                           text:
//                                                               payments[index]["payment_date"] ??
//                                                               "",
//                                                         ),
//                                                     style: const TextStyle(
//                                                       fontSize: 20,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     enabled: false,
//                                                     decoration:
//                                                         const InputDecoration(
//                                                           border:
//                                                               InputBorder.none,
//                                                           hintText:
//                                                               "أدخل تاريخ السداد",
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.calendar_today,
//                                                   ),
//                                                   onPressed:
//                                                       () => _selectDate(
//                                                         context,
//                                                         index,
//                                                       ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(Icons.edit),
//                                                   onPressed:
//                                                       () =>
//                                                           _showManualDateInputDialog(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["amount_paid"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? Colors.grey
//                                                         : Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["remaining_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? Colors.grey
//                                                         : Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["due_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color: () {
//                                                   double dueAmount =
//                                                       payment["due_amount"] ??
//                                                       0;
//                                                   if (dueAmount > 0)
//                                                     return Colors.red;
//                                                   if (dueAmount == 0)
//                                                     return Colors.black;
//                                                   return Colors.green;
//                                                 }(),
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       );
//                                     }).toList(),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: ElevatedButton.icon(
//                       icon: const Icon(Icons.add, size: 45),
//                       label: const Text(
//                         "إضافة دفعات جديدة",
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       onPressed: _showAddPaymentsDialog,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue.shade800,
//                         foregroundColor: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//           if (isSaving) const Center(child: CircularProgressIndicator()),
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
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'سيتم إغلاق هذه الرسالة تلقائياً...',
//                       style: TextStyle(fontSize: 16),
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
//             onPressed: _saveChanges,
//             child:
//                 isSaving
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Icon(Icons.save),
//             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _moveToExpiredInstallments,
//             heroTag: 'نقل الى المهلة المنتهية',
//             child: const Icon(Icons.swap_horiz),
//             backgroundColor: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat("#,##0.00", "en_US");

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         double? parsedValue = double.tryParse(value);
//         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
//       }
//       return "0.00";
//     } catch (e) {
//       return "0.00";
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/grace_show_edit.dart';

// class GraceCustomersDetails extends StatefulWidget {
//   final String customerId;

//   const GraceCustomersDetails({super.key, required this.customerId});

//   @override
//   _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
// }

// class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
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

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       var docSnapshot =
//           await FirebaseFirestore.instance
//               .collection("grace_periods")
//               .doc(widget.customerId)
//               .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;

//         if (mounted) {
//           setState(() {
//             customerName = data["customer_name"] ?? "غير متوفر";
//             durationMonths =
//                 (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
//             monthlyPayment =
//                 (data["monthly_payment"] as num?)?.toDouble() ?? 0.0;
//             totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
//             totalRemaining =
//                 (data["total_remaining"] as num?)?.toDouble() ?? 0.0;
//             totalDue = (data["total_due"] as num?)?.toDouble() ?? 0.0;

//             carDetails = {
//               "customer_name": customerName,
//               "نوع السيارة": data["car_type"] ?? "-",
//               "الموديل": data["model"] ?? "-",
//               "المواصفات": data["specifications"] ?? "-",
//               "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
//               "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
//               "اجمالى المبلغ":
//                   (data["total_amount"] as num?)?.toDouble() ?? 0.0,
//               "المالك": data["owner"] ?? "-",
//               "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
//               "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
//               "تاريخ الاستحقاق": data["due_date"] ?? "-",
//               "مبلغ الكمبيالة":
//                   (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
//               "المقدم": (data["advance_payment"] as num?)?.toDouble() ?? 0.0,
//               "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
//               "صافي الكمبيالة":
//                   (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0,
//               "الدفعة الشهرية": monthlyPayment,
//               "المدة بالاشهر": durationMonths,
//               "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//               "إجمالي المدفوع": totalPaid,
//               "إجمالي المتبقي": totalRemaining,
//               "إجمالي المستحق": totalDue,
//               "الربح الشهرى":
//                   (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//               "الربح السنوي":
//                   (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//               "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//               "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//               "الملاحظات": data["notes"] ?? "-",
//             };
//           });
//         }

//         var paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection("grace_periods")
//                 .doc(widget.customerId)
//                 .collection("payments")
//                 .orderBy("month_number")
//                 .get();

//         List<Map<String, dynamic>> fetchedPayments =
//             paymentsSnapshot.docs.map((doc) {
//               var paymentData = doc.data();
//               return {
//                 "month_number":
//                     (paymentData["month_number"] as num?)?.toInt() ?? 0,
//                 "month_name": paymentData["month_name"] ?? "",
//                 "payment_amount":
//                     (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0,
//                 "paid_amount":
//                     (paymentData["paid_amount"] as num?)?.toDouble() ?? 0.0,
//                 "payment_status": paymentData["payment_status"] ?? "غير مسدد",
//                 "amount_paid":
//                     (paymentData["amount_paid"] as num?)?.toDouble() ?? 0.0,
//                 "remaining_amount":
//                     (paymentData["remaining_amount"] as num?)?.toDouble() ??
//                     0.0,
//                 "due_amount":
//                     (paymentData["due_amount"] as num?)?.toDouble() ?? 0.0,
//                 "payment_date": paymentData["payment_date"] ?? "",
//                 "paymentAmountController": TextEditingController(
//                   text:
//                       (paymentData["paid_amount"] as num?)?.toDouble() == 0
//                           ? ""
//                           : (paymentData["paid_amount"] as num).toString(),
//                 ),
//                 "is_new": paymentData["is_new"] ?? false,
//               };
//             }).toList();

//         if (mounted) {
//           setState(() {
//             payments =
//                 fetchedPayments.isEmpty
//                     ? _generatePayments(data["due_date"] ?? "")
//                     : fetchedPayments;
//             isLoading = false;
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() => isLoading = false);
//         }
//       }
//     } catch (e) {
//       print("❌ خطأ أثناء جلب البيانات: $e");
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   List<Map<String, dynamic>> _generatePayments(String dueDate) {
//     List<Map<String, dynamic>> payments = [];

//     DateTime? dueDateTime;
//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     double netPromissoryNote =
//         (carDetails["صافي الكمبيالة"] as num?)?.toDouble() ?? 0.0;
//     double advancePayment = (carDetails["المقدم"] as num?)?.toDouble() ?? 0.0;
//     double paymentAmount =
//         (netPromissoryNote - advancePayment) / durationMonths;

//     for (int i = 0; i < durationMonths; i++) {
//       DateTime currentDate = DateTime(
//         dueDateTime?.year ?? DateTime.now().year,
//         (dueDateTime?.month ?? DateTime.now().month) + i,
//         dueDateTime?.day ?? DateTime.now().day,
//       );

//       payments.add({
//         "month_number": i + 1,
//         "month_name": DateFormat("dd/MM/yyyy").format(currentDate), // تغيير هنا
//         "payment_amount": paymentAmount,
//         "paid_amount": 0.0,
//         "payment_status": "غير مسدد",
//         "amount_paid": 0.0,
//         "remaining_amount": 0.0,
//         "due_amount": 0.0,
//         "payment_date": "",
//         "paymentAmountController": TextEditingController(text: ""),
//         "is_new": false,
//       });
//     }

//     return payments;
//   }

//   Future<void> _updatePayment(int index) async {
//     try {
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       Map<String, dynamic> payment = payments[index];
//       String paymentText = payment["paymentAmountController"]?.text ?? "";
//       double amountPaid =
//           paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//       payment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";

//       if (paymentText.isNotEmpty) {
//         double newTotalPaid = totalPaid + amountPaid;
//         payment["paid_amount"] = amountPaid;
//         payment["amount_paid"] = newTotalPaid;
//         payment["remaining_amount"] = totalRemaining - amountPaid;
//         payment["due_amount"] =
//             payment["remaining_amount"] > 0 ? payment["remaining_amount"] : 0.0;
//       } else {
//         payment["paid_amount"] = 0.0;
//         payment["amount_paid"] = 0.0;
//         payment["remaining_amount"] = 0.0;
//         payment["due_amount"] = 0.0;
//       }

//       await customerDoc
//           .collection("payments")
//           .doc("month_${payment["month_number"]}")
//           .set({
//             "month_number": payment["month_number"],
//             "month_name": payment["month_name"],
//             "payment_amount": payment["payment_amount"],
//             "paid_amount": payment["paid_amount"],
//             "payment_status": payment["payment_status"],
//             "amount_paid": payment["amount_paid"],
//             "remaining_amount": payment["remaining_amount"],
//             "due_amount": payment["due_amount"],
//             "payment_date": payment["payment_date"],
//             "is_new": payment["is_new"] ?? false,
//           });

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//       });

//       if (mounted) {
//         setState(() {
//           payments[index] = payment;
//         });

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
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       for (var payment in payments) {
//         String paymentText = payment["paymentAmountController"]?.text ?? "";
//         double paymentAmount =
//             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//         await customerDoc
//             .collection("payments")
//             .doc("month_${payment["month_number"]}")
//             .set({
//               "month_number": payment["month_number"],
//               "month_name": payment["month_name"],
//               "payment_amount": payment["payment_amount"],
//               "paid_amount": paymentAmount,
//               "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
//               "amount_paid": payment["amount_paid"],
//               "remaining_amount": payment["remaining_amount"],
//               "due_amount": payment["due_amount"],
//               "payment_date": payment["payment_date"],
//               "is_new": payment["is_new"] ?? false,
//             });
//       }

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//         "total_due": totalDue,
//         "number_of_payments": durationMonths,
//       });

//       setState(() {
//         isSaving = false;
//         showSuccessDialog = true;
//       });

//       Future.delayed(const Duration(seconds: 2), () {
//         if (mounted) {
//           setState(() => showSuccessDialog = false);
//         }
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

//   Future<void> _moveToExpiredInstallments() async {
//     try {
//       bool confirm = await showDialog(
//         context: context,
//         builder:
//             (context) => AlertDialog(
//               title: const Text("تأكيد النقل"),
//               content: const Text(
//                 "هل أنت متأكد من نقل هذه البيانات إلى المهلة المنتهية؟ سيتم حذفها من القائمة الحالية.",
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

//       setState(() => isLoading = true);

//       var mainDocRef = FirebaseFirestore.instance
//           .collection("grace_periods")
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

//       await FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId)
//           .set({
//             ...mainDoc.data()!,
//             "transferred_at": FieldValue.serverTimestamp(),
//             "original_collection": "grace_periods",
//           });

//       var paymentsQuery = await mainDocRef.collection("payments").get();
//       var batch = FirebaseFirestore.instance.batch();
//       for (var paymentDoc in paymentsQuery.docs) {
//         var newPaymentRef = FirebaseFirestore.instance
//             .collection("ex_grace")
//             .doc(widget.customerId)
//             .collection("payments")
//             .doc(paymentDoc.id);
//         batch.set(newPaymentRef, paymentDoc.data());
//       }
//       await batch.commit();

//       await _deleteCollection(mainDocRef.collection("payments"));
//       await mainDocRef.delete();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   Future<void> _deleteCollection(CollectionReference collection) async {
//     var snapshot = await collection.get();
//     var batch = FirebaseFirestore.instance.batch();
//     for (var doc in snapshot.docs) {
//       batch.delete(doc.reference);
//     }
//     await batch.commit();
//   }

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

//       // الحصول على آخر شهر مدفوع
//       int lastMonthNumber =
//           payments.isNotEmpty ? payments.last["month_number"] : 0;

//       // الحصول على تاريخ آخر دفعة وتحليله
//       DateTime dueDateTime = DateTime.now(); // قيمة افتراضية
//       if (payments.isNotEmpty && payments.last["month_name"] != null) {
//         try {
//           var lastDateParts = payments.last["month_name"].toString().split('/');
//           if (lastDateParts.length == 3) {
//             dueDateTime = DateTime(
//               int.parse(lastDateParts[2]), // السنة
//               int.parse(lastDateParts[1]), // الشهر
//               int.parse(lastDateParts[0]), // اليوم
//             );
//           }
//         } catch (e) {
//           print("Error parsing last payment date: $e");
//         }
//       }

//       List<Map<String, dynamic>> newPayments = [];

//       for (int i = 1; i <= count; i++) {
//         // حساب التاريخ الجديد
//         DateTime currentDate = DateTime(
//           dueDateTime.year,
//           dueDateTime.month + i,
//           dueDateTime.day,
//         );

//         newPayments.add({
//           "month_number": lastMonthNumber + i,
//           "month_name": DateFormat(
//             'dd/MM/yyyy',
//           ).format(currentDate), // استخدام التاريخ المحسوب
//           "payment_amount": amount,
//           "paid_amount": 0.0,
//           "payment_status": "غير مسدد",
//           "amount_paid": totalPaid,
//           "remaining_amount": totalRemaining,
//           "due_amount": amount,
//           "payment_date": "",
//           "paymentAmountController": TextEditingController(text: ""),
//           "is_new": true,
//         });
//       }

//       // حفظ الدفعات الجديدة في Firestore
//       var batch = FirebaseFirestore.instance.batch();
//       var paymentsRef = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId)
//           .collection("payments");

//       for (var payment in newPayments) {
//         var docRef = paymentsRef.doc("month_${payment["month_number"]}");
//         batch.set(docRef, {
//           "month_number": payment["month_number"],
//           "month_name": payment["month_name"],
//           "payment_amount": payment["payment_amount"],
//           "paid_amount": payment["paid_amount"],
//           "payment_status": payment["payment_status"],
//           "amount_paid": payment["amount_paid"],
//           "remaining_amount": payment["remaining_amount"],
//           "due_amount": payment["due_amount"],
//           "payment_date": payment["payment_date"],
//           "is_new": payment["is_new"],
//         });
//       }

//       // تحديث عدد الدفعات في المستند الرئيسي
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       batch.update(customerDoc, {"number_of_payments": durationMonths + count});

//       await batch.commit();

//       // تحديث القائمة المحلية
//       setState(() {
//         payments.addAll(newPayments);
//         durationMonths += count;
//         isLoading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("✅ تم إضافة $count دفعة/دفعات جديدة")),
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
//             fontSize: 35,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white, size: 50),
//         actions: [
//           IconButton(
//             icon: const Icon(
//               Icons.read_more_rounded,
//               color: Colors.white,
//               size: 50,
//             ),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder:
//                       (context) => GraceShowEdit(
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
//           isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : Column(
//                 children: [
//                   Expanded(
//                     child: LayoutBuilder(
//                       builder: (context, constraints) {
//                         return SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               minWidth: constraints.maxWidth,
//                             ),
//                             child: SingleChildScrollView(
//                               scrollDirection: Axis.vertical,
//                               child: DataTable(
//                                 columnSpacing: 20.0,
//                                 dividerThickness: 1.5,
//                                 headingRowColor: MaterialStateColor.resolveWith(
//                                   (states) => Colors.grey.shade300,
//                                 ),
//                                 border: TableBorder.all(
//                                   color: Colors.black54,
//                                   width: 1.0,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       "م",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "الشهر",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "مبلغ الدفعة",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "تاريخ السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المدفوع",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المتبقي",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المستحق",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                                 rows:
//                                     payments.map((payment) {
//                                       int index = payments.indexOf(payment);
//                                       bool isNewPayment =
//                                           payment["is_new"] == true;
//                                       return DataRow(
//                                         color:
//                                             MaterialStateProperty.resolveWith<
//                                               Color
//                                             >((Set<MaterialState> states) {
//                                               return isNewPayment
//                                                   ? Colors.green.shade50
//                                                   : Colors.transparent;
//                                             }),
//                                         cells: [
//                                           DataCell(
//                                             Text(
//                                               payment["month_number"]
//                                                   .toString(),
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: TextField(
//                                                     controller:
//                                                         TextEditingController(
//                                                           text:
//                                                               payments[index]["month_name"] ??
//                                                               "",
//                                                         ),
//                                                     style: const TextStyle(
//                                                       fontSize: 20,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     enabled: false,
//                                                     decoration:
//                                                         const InputDecoration(
//                                                           border:
//                                                               InputBorder.none,
//                                                           hintText:
//                                                               "dd/MM/yyyy", // تغيير هنا
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.calendar_today,
//                                                   ),
//                                                   onPressed:
//                                                       () => _selectMonth(
//                                                         context,
//                                                         index,
//                                                       ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(Icons.edit),
//                                                   onPressed:
//                                                       () =>
//                                                           _showManualMonthInputDialog(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["payment_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             TextField(
//                                               controller:
//                                                   payment["paymentAmountController"],
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               keyboardType:
//                                                   TextInputType.number,
//                                               textAlign: TextAlign.center,
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter.allow(
//                                                   RegExp(r'^\d+\.?\d{0,2}'),
//                                                 ),
//                                               ],
//                                               onChanged: (value) {
//                                                 double newPayment =
//                                                     value.isEmpty
//                                                         ? 0.0
//                                                         : double.tryParse(
//                                                               value,
//                                                             ) ??
//                                                             0.0;
//                                                 double oldPayment =
//                                                     (payment["paid_amount"]
//                                                             as num?)
//                                                         ?.toDouble() ??
//                                                     0.0;

//                                                 setState(() {
//                                                   payment["paid_amount"] =
//                                                       newPayment;
//                                                   payment["payment_status"] =
//                                                       value.isEmpty
//                                                           ? "غير مسدد"
//                                                           : "مسدد";

//                                                   if (value.isNotEmpty) {
//                                                     totalPaid =
//                                                         totalPaid -
//                                                         oldPayment +
//                                                         newPayment;
//                                                     totalRemaining =
//                                                         totalRemaining +
//                                                         oldPayment -
//                                                         newPayment;

//                                                     payment["amount_paid"] =
//                                                         totalPaid;
//                                                     payment["remaining_amount"] =
//                                                         totalRemaining;
//                                                     payment["due_amount"] =
//                                                         (payment["payment_amount"]
//                                                                 as num)
//                                                             .toDouble() -
//                                                         newPayment;

//                                                     totalDue = payments.fold(
//                                                       0.0,
//                                                       (sum, pay) =>
//                                                           sum +
//                                                           ((pay["due_amount"]
//                                                                       as num?)
//                                                                   ?.toDouble() ??
//                                                               0.0),
//                                                     );
//                                                   } else {
//                                                     payment["amount_paid"] =
//                                                         0.0;
//                                                     payment["remaining_amount"] =
//                                                         0.0;
//                                                     payment["due_amount"] = 0.0;
//                                                   }
//                                                 });
//                                               },
//                                               decoration: InputDecoration(
//                                                 border: InputBorder.none,
//                                                 hintText: "غير مسدد",
//                                                 hintStyle: TextStyle(
//                                                   fontSize: 20,
//                                                   fontWeight: FontWeight.bold,
//                                                   color: Colors.red,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: TextField(
//                                                     controller:
//                                                         TextEditingController(
//                                                           text:
//                                                               payments[index]["payment_date"] ??
//                                                               "",
//                                                         ),
//                                                     style: const TextStyle(
//                                                       fontSize: 20,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     enabled: false,
//                                                     decoration:
//                                                         const InputDecoration(
//                                                           border:
//                                                               InputBorder.none,
//                                                           hintText:
//                                                               "أدخل تاريخ السداد",
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.calendar_today,
//                                                   ),
//                                                   onPressed:
//                                                       () => _selectDate(
//                                                         context,
//                                                         index,
//                                                       ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(Icons.edit),
//                                                   onPressed:
//                                                       () =>
//                                                           _showManualDateInputDialog(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["amount_paid"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? Colors.grey
//                                                         : Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["remaining_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? Colors.grey
//                                                         : Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["due_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color: () {
//                                                   double dueAmount =
//                                                       payment["due_amount"] ??
//                                                       0;
//                                                   if (dueAmount > 0)
//                                                     return Colors.red;
//                                                   if (dueAmount == 0)
//                                                     return Colors.black;
//                                                   return Colors.green;
//                                                 }(),
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       );
//                                     }).toList(),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: ElevatedButton.icon(
//                       icon: const Icon(Icons.add, size: 45),
//                       label: const Text(
//                         "إضافة دفعات جديدة",
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       onPressed: _showAddPaymentsDialog,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue.shade800,
//                         foregroundColor: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//           if (isSaving) const Center(child: CircularProgressIndicator()),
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
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'سيتم إغلاق هذه الرسالة تلقائياً...',
//                       style: TextStyle(fontSize: 16),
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
//             onPressed: _saveChanges,
//             child:
//                 isSaving
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Icon(Icons.save),
//             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _moveToExpiredInstallments,
//             heroTag: 'نقل الى المهلة المنتهية',
//             child: const Icon(Icons.swap_horiz),
//             backgroundColor: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat("#,##0.00", "en_US");

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         double? parsedValue = double.tryParse(value);
//         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
//       }
//       return "0.00";
//     } catch (e) {
//       return "0.00";
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/grace_show_edit.dart';

// class GraceCustomersDetails extends StatefulWidget {
//   final String customerId;

//   const GraceCustomersDetails({super.key, required this.customerId});

//   @override
//   _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
// }

// class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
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

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       var docSnapshot =
//           await FirebaseFirestore.instance
//               .collection("grace_periods")
//               .doc(widget.customerId)
//               .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;

//         if (mounted) {
//           setState(() {
//             customerName = data["customer_name"] ?? "غير متوفر";
//             durationMonths =
//                 (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
//             monthlyPayment =
//                 (data["monthly_payment"] as num?)?.toDouble() ?? 0.0;
//             totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
//             totalRemaining =
//                 (data["total_remaining"] as num?)?.toDouble() ?? 0.0;
//             totalDue = (data["total_due"] as num?)?.toDouble() ?? 0.0;

//             carDetails = {
//               "customer_name": customerName,
//               "نوع السيارة": data["car_type"] ?? "-",
//               "الموديل": data["model"] ?? "-",
//               "المواصفات": data["specifications"] ?? "-",
//               "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
//               "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
//               "اجمالى المبلغ":
//                   (data["total_amount"] as num?)?.toDouble() ?? 0.0,
//               "المالك": data["owner"] ?? "-",
//               "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
//               "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
//               "تاريخ الاستحقاق": data["due_date"] ?? "-",
//               "مبلغ الكمبيالة":
//                   (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
//               "المقدم": (data["advance_payment"] as num?)?.toDouble() ?? 0.0,
//               "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
//               "صافي الكمبيالة":
//                   (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0,
//               "الدفعة الشهرية": monthlyPayment,
//               "المدة بالاشهر": durationMonths,
//               "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//               "إجمالي المدفوع": totalPaid,
//               "إجمالي المتبقي": totalRemaining,
//               "إجمالي المستحق": totalDue,
//               "الربح الشهرى":
//                   (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//               "الربح السنوي":
//                   (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//               "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//               "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//               "الملاحظات": data["notes"] ?? "-",
//             };
//           });
//         }

//         var paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection("grace_periods")
//                 .doc(widget.customerId)
//                 .collection("payments")
//                 .orderBy("month_number")
//                 .get();
//         List<Map<String, dynamic>> fetchedPayments =
//             paymentsSnapshot.docs.map((doc) {
//               var paymentData = doc.data();
//               double? paidAmount =
//                   (paymentData["paid_amount"] as num?)?.toDouble();

//               return {
//                 "month_number":
//                     (paymentData["month_number"] as num?)?.toInt() ?? 0,
//                 "month_name": paymentData["month_name"] ?? "",
//                 "payment_amount":
//                     (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0,
//                 "payment_amount_controller": TextEditingController(
//                   text:
//                       (paymentData["payment_amount"] as num?)?.toString() ?? "",
//                 ),
//                 "payment_status":
//                     paymentData["payment_status"] ??
//                     (paidAmount == null ? "غير مسدد" : "مسدد"),
//                 "amount_paid":
//                     (paymentData["amount_paid"] as num?)?.toDouble() ?? 0.0,
//                 "remaining_amount":
//                     (paymentData["remaining_amount"] as num?)?.toDouble() ??
//                     0.0,
//                 "due_amount":
//                     (paymentData["due_amount"] as num?)?.toDouble() ?? 0.0,
//                 "payment_date": paymentData["payment_date"] ?? "",
//                 "paymentAmountController": TextEditingController(
//                   text: paidAmount != null ? paidAmount.toString() : "",
//                 ),
//                 "is_new": paymentData["is_new"] ?? false,
//               };
//             }).toList();
//         // List<Map<String, dynamic>> fetchedPayments =
//         //     paymentsSnapshot.docs.map((doc) {
//         //       var paymentData = doc.data();
//         //       return {
//         //         "month_number":
//         //             (paymentData["month_number"] as num?)?.toInt() ?? 0,
//         //         "month_name": paymentData["month_name"] ?? "",
//         //         "payment_amount":
//         //             (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0,
//         //         "payment_amount_controller": TextEditingController(
//         //           text:
//         //               (paymentData["payment_amount"] as num?)?.toDouble() == 0
//         //                   ? ""
//         //                   : (paymentData["payment_amount"] as num).toString(),
//         //         ),
//         //         "payment_status": paymentData["payment_status"] ?? "غير مسدد",
//         //         "amount_paid":
//         //             (paymentData["amount_paid"] as num?)?.toDouble() ?? 0.0,
//         //         "remaining_amount":
//         //             (paymentData["remaining_amount"] as num?)?.toDouble() ??
//         //             0.0,
//         //         "due_amount":
//         //             (paymentData["due_amount"] as num?)?.toDouble() ?? 0.0,
//         //         "payment_date": paymentData["payment_date"] ?? "",
//         //         "paymentAmountController": TextEditingController(
//         //           text:
//         //               (paymentData["paid_amount"] as num?)?.toDouble() == 0
//         //                   ? ""
//         //                   : (paymentData["paid_amount"] as num).toString(),
//         //         ),
//         //         "is_new": paymentData["is_new"] ?? false,
//         //       };
//         //     }).toList();

//         if (mounted) {
//           setState(() {
//             payments =
//                 fetchedPayments.isEmpty
//                     ? _generatePayments(data["due_date"] ?? "")
//                     : fetchedPayments;
//             isLoading = false;
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() => isLoading = false);
//         }
//       }
//     } catch (e) {
//       print("❌ خطأ أثناء جلب البيانات: $e");
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   List<Map<String, dynamic>> _generatePayments(String dueDate) {
//     List<Map<String, dynamic>> payments = [];

//     DateTime? dueDateTime;
//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     for (int i = 0; i < durationMonths; i++) {
//       DateTime currentDate = DateTime(
//         dueDateTime?.year ?? DateTime.now().year,
//         (dueDateTime?.month ?? DateTime.now().month) + i,
//         dueDateTime?.day ?? DateTime.now().day,
//       );

//       payments.add({
//         "month_number": i + 1,
//         "month_name": DateFormat("dd/MM/yyyy").format(currentDate),
//         "payment_amount": 0.0, // بدلاً من الحساب التلقائي
//         "payment_amount_controller": TextEditingController(
//           text: "",
//         ), // إضافة متحكم للنص
//         "paid_amount": 0.0,
//         "payment_status": "غير مسدد",
//         "amount_paid": 0.0,
//         "remaining_amount": 0.0,
//         "due_amount": 0.0,
//         "payment_date": "",
//         "paymentAmountController": TextEditingController(text: ""),
//         "is_new": false,
//       });
//     }

//     return payments;
//   }

//   Future<void> _updatePayment(int index) async {
//     try {
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       Map<String, dynamic> payment = payments[index];
//       String paymentText = payment["paymentAmountController"]?.text ?? "";
//       double amountPaid =
//           paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//       payment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";

//       if (paymentText.isNotEmpty) {
//         double newTotalPaid = totalPaid + amountPaid;
//         payment["paid_amount"] = amountPaid;
//         payment["amount_paid"] = newTotalPaid;
//         payment["remaining_amount"] = totalRemaining - amountPaid;
//         payment["due_amount"] =
//             payment["remaining_amount"] > 0 ? payment["remaining_amount"] : 0.0;
//       } else {
//         payment["paid_amount"] = 0.0;
//         payment["amount_paid"] = 0.0;
//         payment["remaining_amount"] = 0.0;
//         payment["due_amount"] = 0.0;
//       }

//       await customerDoc
//           .collection("payments")
//           .doc("month_${payment["month_number"]}")
//           .set({
//             "month_number": payment["month_number"],
//             "month_name": payment["month_name"],
//             "payment_amount": payment["payment_amount"],
//             "paid_amount": payment["paid_amount"],
//             "payment_status": payment["payment_status"],
//             "amount_paid": payment["amount_paid"],
//             "remaining_amount": payment["remaining_amount"],
//             "due_amount": payment["due_amount"],
//             "payment_date": payment["payment_date"],
//             "is_new": payment["is_new"] ?? false,
//           });

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//       });

//       if (mounted) {
//         setState(() {
//           payments[index] = payment;
//         });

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
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);
//       for (var payment in payments) {
//         String paymentText = payment["paymentAmountController"]?.text ?? "";
//         double paymentAmount =
//             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//         // الحصول على قيمة مبلغ الدفعة من المتحكم الجديد
//         String paymentAmountText =
//             payment["payment_amount_controller"]?.text ?? "";
//         double paymentAmountValue =
//             paymentAmountText.isEmpty
//                 ? 0.0
//                 : (double.tryParse(paymentAmountText) ?? 0.0);
//         await customerDoc
//             .collection("payments")
//             .doc("month_${payment["month_number"]}")
//             .set({
//               "month_number": payment["month_number"],
//               "month_name": payment["month_name"],
//               "payment_amount": paymentAmountValue,
//               "paid_amount":
//                   paymentText.isEmpty
//                       ? null
//                       : paymentAmount, // حفظ null بدلاً من 0 إذا كانت القيمة فارغة
//               "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
//               "amount_paid": payment["amount_paid"] ?? 0.0,
//               "remaining_amount": payment["remaining_amount"] ?? 0.0,
//               "due_amount": payment["due_amount"] ?? 0.0,
//               "payment_date": payment["payment_date"],
//               "is_new": payment["is_new"] ?? false,
//             });
//         // await customerDoc
//         //     .collection("payments")
//         //     .doc("month_${payment["month_number"]}")
//         //     .set({
//         //       "month_number": payment["month_number"],
//         //       "month_name": payment["month_name"],
//         //       "payment_amount": paymentAmountValue, // استخدام القيمة المدخلة
//         //       "paid_amount": paymentAmount,
//         //       "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
//         //       "amount_paid": payment["amount_paid"],
//         //       "remaining_amount": payment["remaining_amount"],
//         //       "due_amount": payment["due_amount"],
//         //       "payment_date": payment["payment_date"],
//         //       "is_new": payment["is_new"] ?? false,
//         //     });
//       }

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//         "total_due": totalDue,
//         "number_of_payments": durationMonths,
//       });

//       setState(() {
//         isSaving = false;
//         showSuccessDialog = true;
//       });

//       Future.delayed(const Duration(seconds: 2), () {
//         if (mounted) {
//           setState(() => showSuccessDialog = false);
//         }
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

//   Future<void> _moveToExpiredInstallments() async {
//     try {
//       bool confirm = await showDialog(
//         context: context,
//         builder:
//             (context) => AlertDialog(
//               title: const Text("تأكيد النقل"),
//               content: const Text(
//                 "هل أنت متأكد من نقل هذه البيانات إلى المهلة المنتهية؟ سيتم حذفها من القائمة الحالية.",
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

//       setState(() => isLoading = true);

//       var mainDocRef = FirebaseFirestore.instance
//           .collection("grace_periods")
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

//       await FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId)
//           .set({
//             ...mainDoc.data()!,
//             "transferred_at": FieldValue.serverTimestamp(),
//             "original_collection": "grace_periods",
//           });

//       var paymentsQuery = await mainDocRef.collection("payments").get();
//       var batch = FirebaseFirestore.instance.batch();
//       for (var paymentDoc in paymentsQuery.docs) {
//         var newPaymentRef = FirebaseFirestore.instance
//             .collection("ex_grace")
//             .doc(widget.customerId)
//             .collection("payments")
//             .doc(paymentDoc.id);
//         batch.set(newPaymentRef, paymentDoc.data());
//       }
//       await batch.commit();

//       await _deleteCollection(mainDocRef.collection("payments"));
//       await mainDocRef.delete();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   Future<void> _deleteCollection(CollectionReference collection) async {
//     var snapshot = await collection.get();
//     var batch = FirebaseFirestore.instance.batch();
//     for (var doc in snapshot.docs) {
//       batch.delete(doc.reference);
//     }
//     await batch.commit();
//   }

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

//       // الحصول على آخر شهر مدفوع
//       int lastMonthNumber =
//           payments.isNotEmpty ? payments.last["month_number"] : 0;

//       // الحصول على تاريخ آخر دفعة وتحليله
//       DateTime dueDateTime = DateTime.now(); // قيمة افتراضية
//       if (payments.isNotEmpty && payments.last["month_name"] != null) {
//         try {
//           var lastDateParts = payments.last["month_name"].toString().split('/');
//           if (lastDateParts.length == 3) {
//             dueDateTime = DateTime(
//               int.parse(lastDateParts[2]), // السنة
//               int.parse(lastDateParts[1]), // الشهر
//               int.parse(lastDateParts[0]), // اليوم
//             );
//           }
//         } catch (e) {
//           print("Error parsing last payment date: $e");
//         }
//       }

//       List<Map<String, dynamic>> newPayments = [];

//       for (int i = 1; i <= count; i++) {
//         // حساب التاريخ الجديد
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
//           "amount_paid": 0.0, // جعلها صفر بدلاً من totalPaid
//           "remaining_amount": 0.0, // جعلها صفر بدلاً من totalRemaining
//           "due_amount": 0.0, // جعلها صفر بدلاً من amount
//           "payment_date": "",
//           "paymentAmountController": TextEditingController(text: ""),
//           "is_new": true,
//         });
//       }

//       // تحديث القائمة المحلية فقط دون الحفظ في Firestore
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
//             fontSize: 35,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white, size: 50),
//         actions: [
//           IconButton(
//             icon: const Icon(
//               Icons.read_more_rounded,
//               color: Colors.white,
//               size: 50,
//             ),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder:
//                       (context) => GraceShowEdit(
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
//           isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : Column(
//                 children: [
//                   Expanded(
//                     child: LayoutBuilder(
//                       builder: (context, constraints) {
//                         return SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               minWidth: constraints.maxWidth,
//                             ),
//                             child: SingleChildScrollView(
//                               scrollDirection: Axis.vertical,
//                               child: DataTable(
//                                 columnSpacing: 20.0,
//                                 dividerThickness: 1.5,
//                                 headingRowColor: MaterialStateColor.resolveWith(
//                                   (states) => Colors.grey.shade300,
//                                 ),
//                                 border: TableBorder.all(
//                                   color: Colors.black54,
//                                   width: 1.0,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       "م",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "الشهر",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "مبلغ الدفعة",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "تاريخ السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المدفوع",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المتبقي",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المستحق",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                                 rows:
//                                     payments.map((payment) {
//                                       int index = payments.indexOf(payment);
//                                       bool isNewPayment =
//                                           payment["is_new"] == true;
//                                       return DataRow(
//                                         color:
//                                             MaterialStateProperty.resolveWith<
//                                               Color
//                                             >((Set<MaterialState> states) {
//                                               return isNewPayment
//                                                   ? Colors.green.shade50
//                                                   : Colors.transparent;
//                                             }),
//                                         cells: [
//                                           DataCell(
//                                             Text(
//                                               payment["month_number"]
//                                                   .toString(),
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: TextField(
//                                                     controller:
//                                                         TextEditingController(
//                                                           text:
//                                                               payments[index]["month_name"] ??
//                                                               "",
//                                                         ),
//                                                     style: const TextStyle(
//                                                       fontSize: 20,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     enabled: false,
//                                                     decoration:
//                                                         const InputDecoration(
//                                                           border:
//                                                               InputBorder.none,
//                                                           hintText:
//                                                               "dd/MM/yyyy", // تغيير هنا
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.calendar_today,
//                                                   ),
//                                                   onPressed:
//                                                       () => _selectMonth(
//                                                         context,
//                                                         index,
//                                                       ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(Icons.edit),
//                                                   onPressed:
//                                                       () =>
//                                                           _showManualMonthInputDialog(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           DataCell(
//                                             TextField(
//                                               controller:
//                                                   payment["payment_amount_controller"],
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               keyboardType:
//                                                   TextInputType.number,
//                                               textAlign: TextAlign.center,
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter.allow(
//                                                   RegExp(r'^\d+\.?\d{0,2}'),
//                                                 ),
//                                               ],
//                                               onChanged: (value) {
//                                                 double newAmount =
//                                                     value.isEmpty
//                                                         ? 0.0
//                                                         : (double.tryParse(
//                                                               value,
//                                                             ) ??
//                                                             0.0);
//                                                 setState(() {
//                                                   payment["payment_amount"] =
//                                                       newAmount;
//                                                   // يمكنك إضافة أي عمليات حسابية إضافية هنا إذا لزم الأمر
//                                                 });
//                                               },
//                                               decoration: const InputDecoration(
//                                                 border: InputBorder.none,
//                                                 hintText: "أدخل المبلغ",
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             TextField(
//                                               controller:
//                                                   payment["paymentAmountController"],
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               keyboardType:
//                                                   TextInputType.number,
//                                               textAlign: TextAlign.center,
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter.allow(
//                                                   RegExp(r'^\d+\.?\d{0,2}'),
//                                                 ),
//                                               ],
//                                               onChanged: (value) {
//                                                 bool isFieldEmpty =
//                                                     value.isEmpty;
//                                                 double newPayment =
//                                                     isFieldEmpty
//                                                         ? 0.0
//                                                         : (double.tryParse(
//                                                               value,
//                                                             ) ??
//                                                             0.0);
//                                                 double oldPayment =
//                                                     (payment["paid_amount"]
//                                                             as num?)
//                                                         ?.toDouble() ??
//                                                     0.0;
//                                                 double paymentAmount =
//                                                     (payment["payment_amount"]
//                                                             as num)
//                                                         .toDouble();

//                                                 setState(() {
//                                                   payment["paid_amount"] =
//                                                       newPayment;
//                                                   payment["payment_status"] =
//                                                       isFieldEmpty
//                                                           ? "غير مسدد"
//                                                           : "مسدد";

//                                                   if (!isFieldEmpty) {
//                                                     // حالة وجود قيمة (حتى لو 0)
//                                                     double difference =
//                                                         newPayment - oldPayment;
//                                                     totalPaid += difference;
//                                                     totalRemaining -=
//                                                         difference;

//                                                     payment["amount_paid"] =
//                                                         totalPaid;
//                                                     payment["remaining_amount"] =
//                                                         totalRemaining;
//                                                     payment["due_amount"] =
//                                                         paymentAmount -
//                                                         newPayment;
//                                                   } else {
//                                                     // حالة الحقل الفارغ (تم المسح)
//                                                     totalPaid -= oldPayment;
//                                                     totalRemaining +=
//                                                         oldPayment;

//                                                     payment["amount_paid"] =
//                                                         0.0;
//                                                     payment["remaining_amount"] =
//                                                         0.0;
//                                                     payment["due_amount"] = 0.0;
//                                                   }

//                                                   totalDue = payments.fold(
//                                                     0.0,
//                                                     (sum, pay) =>
//                                                         sum +
//                                                         ((pay["due_amount"]
//                                                                     as num?)
//                                                                 ?.toDouble() ??
//                                                             0.0),
//                                                   );
//                                                 });
//                                               },
//                                               decoration: InputDecoration(
//                                                 border: InputBorder.none,
//                                                 hintText:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? "غير مسدد"
//                                                         : "0",
//                                                 hintStyle: TextStyle(
//                                                   fontSize: 20,
//                                                   fontWeight: FontWeight.bold,
//                                                   color:
//                                                       payment["payment_status"] ==
//                                                               "غير مسدد"
//                                                           ? Colors.red
//                                                           : Colors.grey,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                           // DataCell(
//                                           //   TextField(
//                                           //     controller:
//                                           //         payment["paymentAmountController"],
//                                           //     style: const TextStyle(
//                                           //       fontSize: 20,
//                                           //       color: Colors.black,
//                                           //       fontWeight: FontWeight.bold,
//                                           //     ),
//                                           //     keyboardType:
//                                           //         TextInputType.number,
//                                           //     textAlign: TextAlign.center,
//                                           //     inputFormatters: [
//                                           //       FilteringTextInputFormatter.allow(
//                                           //         RegExp(r'^\d+\.?\d{0,2}'),
//                                           //       ),
//                                           //     ],
//                                           //     onChanged: (value) {
//                                           //       double newPayment =
//                                           //           value.isEmpty
//                                           //               ? 0.0
//                                           //               : double.tryParse(
//                                           //                     value,
//                                           //                   ) ??
//                                           //                   0.0;
//                                           //       double oldPayment =
//                                           //           (payment["paid_amount"]
//                                           //                   as num?)
//                                           //               ?.toDouble() ??
//                                           //           0.0;

//                                           //       if (newPayment != oldPayment) {
//                                           //         setState(() {
//                                           //           payment["paid_amount"] =
//                                           //               newPayment;
//                                           //           payment["payment_status"] =
//                                           //               value.isEmpty
//                                           //                   ? "غير مسدد"
//                                           //                   : "مسدد";

//                                           //           if (value.isNotEmpty) {
//                                           //             double difference =
//                                           //                 newPayment -
//                                           //                 oldPayment;
//                                           //             totalPaid =
//                                           //                 totalPaid +
//                                           //                 difference;
//                                           //             totalRemaining =
//                                           //                 totalRemaining -
//                                           //                 difference;

//                                           //             payment["amount_paid"] =
//                                           //                 totalPaid;
//                                           //             payment["remaining_amount"] =
//                                           //                 totalRemaining;
//                                           //             payment["due_amount"] =
//                                           //                 (payment["payment_amount"]
//                                           //                         as num)
//                                           //                     .toDouble() -
//                                           //                 newPayment;

//                                           //             totalDue = payments.fold(
//                                           //               0.0,
//                                           //               (sum, pay) =>
//                                           //                   sum +
//                                           //                   ((pay["due_amount"]
//                                           //                               as num?)
//                                           //                           ?.toDouble() ??
//                                           //                       0.0),
//                                           //             );
//                                           //           } else {
//                                           //             totalPaid =
//                                           //                 totalPaid -
//                                           //                 oldPayment;
//                                           //             totalRemaining =
//                                           //                 totalRemaining +
//                                           //                 oldPayment;

//                                           //             payment["amount_paid"] =
//                                           //                 0.0;
//                                           //             payment["remaining_amount"] =
//                                           //                 0.0;
//                                           //             payment["due_amount"] =
//                                           //                 0.0;
//                                           //           }
//                                           //         });
//                                           //       }
//                                           //     },
//                                           //     decoration: InputDecoration(
//                                           //       border: InputBorder.none,
//                                           //       hintText: "غير مسدد",
//                                           //       hintStyle: TextStyle(
//                                           //         fontSize: 20,
//                                           //         fontWeight: FontWeight.bold,
//                                           //         color: Colors.red,
//                                           //       ),
//                                           //     ),
//                                           //   ),
//                                           // ),
//                                           DataCell(
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: TextField(
//                                                     controller:
//                                                         TextEditingController(
//                                                           text:
//                                                               payments[index]["payment_date"] ??
//                                                               "",
//                                                         ),
//                                                     style: const TextStyle(
//                                                       fontSize: 20,
//                                                       color: Colors.black,
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                     ),
//                                                     enabled: false,
//                                                     decoration:
//                                                         const InputDecoration(
//                                                           border:
//                                                               InputBorder.none,
//                                                           hintText:
//                                                               "أدخل تاريخ السداد",
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.calendar_today,
//                                                   ),
//                                                   onPressed:
//                                                       () => _selectDate(
//                                                         context,
//                                                         index,
//                                                       ),
//                                                 ),
//                                                 IconButton(
//                                                   icon: const Icon(Icons.edit),
//                                                   onPressed:
//                                                       () =>
//                                                           _showManualDateInputDialog(
//                                                             context,
//                                                             index,
//                                                           ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["amount_paid"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? Colors.grey
//                                                         : Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["remaining_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     payment["payment_status"] ==
//                                                             "غير مسدد"
//                                                         ? Colors.grey
//                                                         : Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                           DataCell(
//                                             Text(
//                                               payment["due_amount"]
//                                                   .toStringAsFixed(2),
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 fontWeight: FontWeight.bold,
//                                                 color: () {
//                                                   double dueAmount =
//                                                       payment["due_amount"] ??
//                                                       0;
//                                                   if (dueAmount > 0)
//                                                     return Colors.red;
//                                                   if (dueAmount == 0)
//                                                     return Colors.black;
//                                                   return Colors.green;
//                                                 }(),
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       );
//                                     }).toList(),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: ElevatedButton.icon(
//                       icon: const Icon(Icons.add, size: 45),
//                       label: const Text(
//                         "إضافة دفعات جديدة",
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       onPressed: _showAddPaymentsDialog,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue.shade800,
//                         foregroundColor: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//           if (isSaving) const Center(child: CircularProgressIndicator()),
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
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'سيتم إغلاق هذه الرسالة تلقائياً...',
//                       style: TextStyle(fontSize: 16),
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
//             onPressed: _saveChanges,
//             child:
//                 isSaving
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Icon(Icons.save),
//             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _moveToExpiredInstallments,
//             heroTag: 'نقل الى المهلة المنتهية',
//             child: const Icon(Icons.swap_horiz),
//             backgroundColor: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat("#,##0.00", "en_US");

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         double? parsedValue = double.tryParse(value);
//         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
//       }
//       return "0.00";
//     } catch (e) {
//       return "0.00";
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/grace_show_edit.dart';

// class GraceCustomersDetails extends StatefulWidget {
//   final String customerId;

//   const GraceCustomersDetails({super.key, required this.customerId});

//   @override
//   _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
// }

// class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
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

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       var docSnapshot =
//           await FirebaseFirestore.instance
//               .collection("grace_periods")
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
//           durationMonths =
//               (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
//           monthlyPayment = (data["monthly_payment"] as num?)?.toDouble() ?? 0.0;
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
//             "الدفعة الشهرية": monthlyPayment,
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
//                 .collection("grace_periods")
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
//                 text: paymentAmount.toStringAsFixed(2),
//               ),
//               "paid_amount": paidAmount,
//               "payment_status":
//                   paymentData["payment_status"] ??
//                   (paidAmount == null ? "غير مسدد" : "مسدد"),
//               "amount_paid": runningTotalPaid,
//               "remaining_amount":
//                   netPromissoryNote - runningTotalPaid, // تحديث هنا
//               "due_amount":
//                   (paidAmount != null) ? (paymentAmount - paidAmount) : 0.0,
//               "payment_date": paymentData["payment_date"] ?? "",
//               "paymentAmountController": TextEditingController(
//                 text: paidAmount != null ? paidAmount.toStringAsFixed(2) : "",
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
//       var customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       Map<String, dynamic> payment = payments[index];
//       String paymentText = payment["paymentAmountController"]?.text ?? "";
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
//             (carDetails["اجمالى المبلغ"] as num).toDouble() - runningTotalPaid;
//         payment["due_amount"] =
//             (payment["payment_amount"] as num).toDouble() - amountPaid;

//         // تحديث القيم الإجمالية
//         totalPaid = runningTotalPaid;
//         totalRemaining =
//             (carDetails["اجمالى المبلغ"] as num).toDouble() - totalPaid;
//         totalDue = payments.fold(0.0, (sum, pay) {
//           return sum +
//               ((pay["paid_amount"] != null)
//                   ? (pay["payment_amount"] - (pay["paid_amount"] ?? 0))
//                   : pay["payment_amount"]);
//         });
//       });

//       await customerDoc
//           .collection("payments")
//           .doc("month_${payment["month_number"]}")
//           .set({
//             "month_number": payment["month_number"],
//             "month_name": payment["month_name"],
//             "payment_amount": payment["payment_amount"],
//             "paid_amount": paymentText.isEmpty ? null : amountPaid,
//             "payment_status": payment["payment_status"],
//             "amount_paid": payment["amount_paid"],
//             "remaining_amount": payment["remaining_amount"],
//             "due_amount": payment["due_amount"],
//             "payment_date": payment["payment_date"],
//             "is_new": payment["is_new"] ?? false,
//           });

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//         "total_due": totalDue,
//         "last_update":
//             "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}", // أضف هذا السطر
//       });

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

//   // في دالة _saveChanges، تأكد من تحديث حساب المتبقي باستخدام صافي الكمبيالة
//   Future<void> _saveChanges() async {
//     if (isSaving) return;
//     setState(() => isSaving = true);

//     try {
//       final customerDoc = FirebaseFirestore.instance
//           .collection("grace_periods")
//           .doc(widget.customerId);

//       double netPromissoryNote =
//           (carDetails["صافي الكمبيالة"] as num).toDouble();
//       double calculatedTotalPaid = (carDetails["المقدم"] as num).toDouble();
//       double calculatedTotalDue = 0.0;

//       for (var payment in payments) {
//         String paymentText = payment["paymentAmountController"]?.text ?? "";
//         double paidAmount =
//             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//         calculatedTotalPaid += paidAmount;
//         calculatedTotalDue +=
//             (payment["payment_amount"] as num).toDouble() - paidAmount;

//         await customerDoc
//             .collection("payments")
//             .doc("month_${payment["month_number"]}")
//             .set({
//               "month_number": payment["month_number"],
//               "month_name": payment["month_name"],
//               "payment_amount": payment["payment_amount"],
//               "paid_amount": paymentText.isEmpty ? null : paidAmount,
//               "payment_status": payment["payment_status"],
//               "amount_paid": calculatedTotalPaid,
//               "remaining_amount":
//                   netPromissoryNote - calculatedTotalPaid, // تحديث هنا
//               "due_amount": payment["due_amount"],
//               "payment_date": payment["payment_date"],
//               "is_new": payment["is_new"] ?? false,
//             });
//       }

//       await customerDoc.update({
//         "total_paid": calculatedTotalPaid,
//         "total_remaining": netPromissoryNote - calculatedTotalPaid, // تحديث هنا
//         "total_due": calculatedTotalDue,
//         "last_update": FieldValue.serverTimestamp(),
//       });

//       setState(() {
//         isSaving = false;
//         showSuccessDialog = true;
//         totalPaid = calculatedTotalPaid;
//         totalRemaining = netPromissoryNote - calculatedTotalPaid; // تحديث هنا
//         totalDue = calculatedTotalDue;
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

//   Future<void> _moveToExpiredInstallments() async {
//     try {
//       bool confirm = await showDialog(
//         context: context,
//         builder:
//             (context) => AlertDialog(
//               title: const Text("تأكيد النقل"),
//               content: const Text(
//                 "هل أنت متأكد من نقل هذه البيانات إلى المهلة المنتهية؟ سيتم حذفها من القائمة الحالية.",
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

//       setState(() => isLoading = true);

//       var mainDocRef = FirebaseFirestore.instance
//           .collection("grace_periods")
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

//       await FirebaseFirestore.instance
//           .collection("ex_grace")
//           .doc(widget.customerId)
//           .set({
//             ...mainDoc.data()!,
//             "transferred_at": FieldValue.serverTimestamp(),
//             "original_collection": "grace_periods",
//           });

//       var paymentsQuery = await mainDocRef.collection("payments").get();
//       var batch = FirebaseFirestore.instance.batch();
//       for (var paymentDoc in paymentsQuery.docs) {
//         var newPaymentRef = FirebaseFirestore.instance
//             .collection("ex_grace")
//             .doc(widget.customerId)
//             .collection("payments")
//             .doc(paymentDoc.id);
//         batch.set(newPaymentRef, paymentDoc.data());
//       }
//       await batch.commit();

//       await _deleteCollection(mainDocRef.collection("payments"));
//       await mainDocRef.delete();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   Future<void> _deleteCollection(CollectionReference collection) async {
//     var snapshot = await collection.get();
//     var batch = FirebaseFirestore.instance.batch();
//     for (var doc in snapshot.docs) {
//       batch.delete(doc.reference);
//     }
//     await batch.commit();
//   }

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
//             fontSize: 35,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white, size: 50),
//         actions: [
//           IconButton(
//             icon: const Icon(
//               Icons.read_more_rounded,
//               color: Colors.white,
//               size: 50,
//             ),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder:
//                       (context) => GraceShowEdit(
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
//           isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : Column(
//                 children: [
//                   Expanded(
//                     child: LayoutBuilder(
//                       builder: (context, constraints) {
//                         return SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               minWidth: constraints.maxWidth,
//                             ),
//                             child: SingleChildScrollView(
//                               scrollDirection: Axis.vertical,
//                               child: DataTable(
//                                 columnSpacing: 20.0,
//                                 dividerThickness: 1.5,
//                                 headingRowColor: MaterialStateColor.resolveWith(
//                                   (states) => Colors.grey.shade300,
//                                 ),
//                                 border: TableBorder.all(
//                                   color: Colors.black54,
//                                   width: 1.0,
//                                 ),
//                                 columns: const [
//                                   DataColumn(
//                                     label: Text(
//                                       "م",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "الشهر",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "مبلغ الدفعة",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "تاريخ السداد",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المدفوع",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المتبقي",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                   DataColumn(
//                                     label: Text(
//                                       "المستحق",
//                                       style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                                 rows:
//                                     payments.isEmpty
//                                         ? [
//                                           DataRow(
//                                             cells: [
//                                               DataCell(Text("1")),
//                                               DataCell(Text("")),
//                                               DataCell(Text("")),
//                                               DataCell(Text("")),
//                                               DataCell(Text("")),
//                                               DataCell(Text("")),
//                                               DataCell(Text("")),
//                                               DataCell(Text("")),
//                                             ],
//                                           ),
//                                         ]
//                                         : payments.map((payment) {
//                                           int index = payments.indexOf(payment);
//                                           bool isNewPayment =
//                                               payment["is_new"] == true;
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
//                                                           fontSize: 20,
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
//                                                     fontSize: 20,
//                                                     color: Colors.black,
//                                                     fontWeight: FontWeight.bold,
//                                                   ),
//                                                   keyboardType:
//                                                       TextInputType.number,
//                                                   textAlign: TextAlign.center,
//                                                   inputFormatters: [
//                                                     FilteringTextInputFormatter.allow(
//                                                       RegExp(r'^\d+\.?\d{0,2}'),
//                                                     ),
//                                                   ],
//                                                   onChanged: (value) {
//                                                     double newAmount =
//                                                         value.isEmpty
//                                                             ? 0.0
//                                                             : (double.tryParse(
//                                                                   value,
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
//                                                     fontSize: 20,
//                                                     color: Colors.black,
//                                                     fontWeight: FontWeight.bold,
//                                                   ),
//                                                   keyboardType:
//                                                       TextInputType.number,
//                                                   textAlign: TextAlign.center,
//                                                   inputFormatters: [
//                                                     FilteringTextInputFormatter.allow(
//                                                       RegExp(r'^\d+\.?\d{0,2}'),
//                                                     ),
//                                                   ],
//                                                   onChanged: (value) {
//                                                     bool isFieldEmpty =
//                                                         value.isEmpty;
//                                                     double newPayment =
//                                                         isFieldEmpty
//                                                             ? 0.0
//                                                             : (double.tryParse(
//                                                                   value,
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

//                                                       // احسب المدفوعات التراكمية (بدءاً من المقدم)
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

//                                                       // تحديث القيم للشهر الحالي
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

//                                                       // تحديث القيم الإجمالية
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
//                                                       fontSize: 20,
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
//                                                           fontSize: 20,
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
//                                                   payment["amount_paid"]
//                                                       .toStringAsFixed(2),
//                                                   style: TextStyle(
//                                                     fontSize: 20,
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
//                                                   payment["remaining_amount"]
//                                                       .toStringAsFixed(2),
//                                                   style: TextStyle(
//                                                     fontSize: 20,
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
//                                                   payment["due_amount"]
//                                                       .toStringAsFixed(2),
//                                                   style: TextStyle(
//                                                     fontSize: 20,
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
//                                         }).toList(),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: ElevatedButton.icon(
//                       icon: const Icon(Icons.add, size: 45),
//                       label: const Text(
//                         "إضافة دفعات جديدة",
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       onPressed: _showAddPaymentsDialog,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue.shade800,
//                         foregroundColor: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//           if (isSaving) const Center(child: CircularProgressIndicator()),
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
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'سيتم إغلاق هذه الرسالة تلقائياً...',
//                       style: TextStyle(fontSize: 16),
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
//             onPressed: _saveChanges,
//             child:
//                 isSaving
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Icon(Icons.save),
//             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _moveToExpiredInstallments,
//             heroTag: 'نقل الى المهلة المنتهية',
//             child: const Icon(Icons.swap_horiz),
//             backgroundColor: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat("#,##0.00", "en_US");

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         double? parsedValue = double.tryParse(value);
//         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
//       }
//       return "0.00";
//     } catch (e) {
//       return "0.00";
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/grace_show_edit.dart';

class GraceCustomersDetails extends StatefulWidget {
  final String customerId;

  const GraceCustomersDetails({super.key, required this.customerId});

  @override
  _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
}

class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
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

  @override
  void initState() {
    super.initState();
    _fetchCustomerData();
  }

  Future<void> _fetchCustomerData() async {
    try {
      var docSnapshot =
          await FirebaseFirestore.instance
              .collection("grace_periods")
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
          durationMonths =
              (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
          monthlyPayment = (data["monthly_payment"] as num?)?.toDouble() ?? 0.0;
          totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
          totalRemaining =
              netPromissoryNote - totalPaid; // حساب المتبقي من صافي الكمبيالة
          totalDue = 0.0;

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
            "الدفعة الشهرية": monthlyPayment,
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
          };
        });

        var paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection("grace_periods")
                .doc(widget.customerId)
                .collection("payments")
                .orderBy("month_number")
                .get();

        List<Map<String, dynamic>> fetchedPayments = [];
        double runningTotalPaid = advancePayment;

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

            Map<String, dynamic> payment = {
              "month_number":
                  (paymentData["month_number"] as num?)?.toInt() ?? 0,
              "month_name": paymentData["month_name"] ?? "",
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
          // إنشاء جدول الدفعات الأولي إذا لم يكن هناك دفعات مسجلة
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
          totalRemaining = netPromissoryNote - runningTotalPaid; // تحديث هنا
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

      payments.add({
        "month_number": i + 1,
        "month_name": DateFormat("dd/MM/yyyy").format(currentDate),
        "payment_amount": monthlyPayment,
        "payment_amount_controller": TextEditingController(
          text: monthlyPayment.toStringAsFixed(2),
        ),
        "paid_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": runningTotalPaid,
        "remaining_amount": netPromissoryNote - runningTotalPaid, // تحديث هنا
        "due_amount": 0.0,
        "payment_date": "",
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

      // معالجة مبلغ السداد (إزالة الفواصل)
      String paymentText = payment["paymentAmountController"].text
          .replaceAll(',', '')
          .replaceAll('٬', '');
      double amountPaid =
          paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

      setState(() {
        payment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";
        payment["paid_amount"] = amountPaid;

        // احسب المدفوعات التراكمية من البداية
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

        // تحديث القيم الإجمالية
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
          .collection("grace_periods")
          .doc(widget.customerId)
          .collection("payments")
          .doc("month_${payment["month_number"]}")
          .set({
            "month_number": payment["month_number"],
            "month_name": payment["month_name"],
            "payment_amount": payment["payment_amount"],
            "paid_amount":
                paymentText.isEmpty ? null : amountPaid, // حفظ كرقم بدون فواصل
            "payment_status": payment["payment_status"],
            "amount_paid": payment["amount_paid"],
            "remaining_amount": payment["remaining_amount"],
            "due_amount": payment["due_amount"],
            "payment_date": payment["payment_date"],
            "is_new": payment["is_new"] ?? false,
          });

      await FirebaseFirestore.instance
          .collection("grace_periods")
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

  // في دالة _saveChanges، تأكد من تحديث حساب المتبقي باستخدام صافي الكمبيالة
  Future<void> _saveChanges() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final customerDoc = FirebaseFirestore.instance
          .collection("grace_periods")
          .doc(widget.customerId);

      double netPromissoryNote =
          (carDetails["صافي الكمبيالة"] as num).toDouble();
      double calculatedTotalPaid = (carDetails["المقدم"] as num).toDouble();
      double calculatedTotalDue = 0.0;

      for (var payment in payments) {
        // معالجة مبلغ الدفعة (إزالة الفواصل)
        String paymentAmountText = payment["payment_amount_controller"].text
            .replaceAll(',', '')
            .replaceAll('٬', '');
        double paymentAmount =
            paymentAmountText.isEmpty
                ? 0.0
                : (double.tryParse(paymentAmountText) ?? 0.0);

        // معالجة مبلغ السداد (إزالة الفواصل)
        String paidAmountText = payment["paymentAmountController"].text
            .replaceAll(',', '')
            .replaceAll('٬', '');
        double paidAmount =
            paidAmountText.isEmpty
                ? 0.0
                : (double.tryParse(paidAmountText) ?? 0.0);

        calculatedTotalPaid += paidAmount;
        calculatedTotalDue += paymentAmount - paidAmount;

        await customerDoc
            .collection("payments")
            .doc("month_${payment["month_number"]}")
            .set({
              "month_number": payment["month_number"],
              "month_name": payment["month_name"],
              "payment_amount": paymentAmount, // حفظ كرقم بدون فواصل
              "paid_amount":
                  paidAmountText.isEmpty
                      ? null
                      : paidAmount, // حفظ كرقم بدون فواصل
              "payment_status": payment["payment_status"],
              "amount_paid": calculatedTotalPaid,
              "remaining_amount": netPromissoryNote - calculatedTotalPaid,
              "due_amount": paymentAmount - paidAmount,
              "payment_date": payment["payment_date"],
              "is_new": payment["is_new"] ?? false,
            });
      }

      await customerDoc.update({
        "total_paid": calculatedTotalPaid,
        "total_remaining": netPromissoryNote - calculatedTotalPaid,
        "total_due": calculatedTotalDue,
        "last_update": FieldValue.serverTimestamp(),
      });

      setState(() {
        isSaving = false;
        showSuccessDialog = true;
        totalPaid = calculatedTotalPaid;
        totalRemaining = netPromissoryNote - calculatedTotalPaid;
        totalDue = calculatedTotalDue;
      });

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

  Future<void> _moveToExpiredInstallments() async {
    try {
      bool confirm = await showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("تأكيد النقل"),
              content: const Text(
                "هل أنت متأكد من نقل هذه البيانات إلى المهلة المنتهية؟ سيتم حذفها من القائمة الحالية.",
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
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
      );

      if (confirm != true) return;

      setState(() => isLoading = true);

      var mainDocRef = FirebaseFirestore.instance
          .collection("grace_periods")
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

      await FirebaseFirestore.instance
          .collection("ex_grace")
          .doc(widget.customerId)
          .set({
            ...mainDoc.data()!,
            "transferred_at": FieldValue.serverTimestamp(),
            "original_collection": "grace_periods",
          });

      var paymentsQuery = await mainDocRef.collection("payments").get();
      var batch = FirebaseFirestore.instance.batch();
      for (var paymentDoc in paymentsQuery.docs) {
        var newPaymentRef = FirebaseFirestore.instance
            .collection("ex_grace")
            .doc(widget.customerId)
            .collection("payments")
            .doc(paymentDoc.id);
        batch.set(newPaymentRef, paymentDoc.data());
      }
      await batch.commit();

      await _deleteCollection(mainDocRef.collection("payments"));
      await mainDocRef.delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _deleteCollection(CollectionReference collection) async {
    var snapshot = await collection.get();
    var batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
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
      DateTime dueDateTime = DateTime.now(); // قيمة افتراضية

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

        newPayments.add({
          "month_number": lastMonthNumber + i,
          "month_name": DateFormat('dd/MM/yyyy').format(currentDate),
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
        payments[index]["month_name"] = DateFormat(
          'dd/MM/yyyy',
        ).format(picked); // تغيير هنا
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

    // تحليل التاريخ الحالي إذا كان موجوداً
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
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          customerName,
          style: const TextStyle(
            color: Colors.yellow,
            fontSize: 35,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white, size: 50),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.read_more_rounded,
              color: Colors.white,
              size: 50,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => GraceShowEdit(
                        customerId: widget.customerId,
                        carDetails: carDetails,
                        moveToExpired: _moveToExpiredInstallments,
                      ),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: DataTable(
                                columnSpacing: 20.0,
                                dividerThickness: 1.5,
                                headingRowColor: MaterialStateColor.resolveWith(
                                  (states) => Colors.grey.shade300,
                                ),
                                border: TableBorder.all(
                                  color: Colors.black54,
                                  width: 1.0,
                                ),
                                columns: const [
                                  DataColumn(
                                    label: Text(
                                      "م",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "الشهر",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "مبلغ الدفعة",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "السداد",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "تاريخ السداد",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "المدفوع",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "المتبقي",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      "المستحق",
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                                rows:
                                    payments.isEmpty
                                        ? [
                                          DataRow(
                                            cells: [
                                              DataCell(Text("1")),
                                              DataCell(Text("")),
                                              DataCell(Text("")),
                                              DataCell(Text("")),
                                              DataCell(Text("")),
                                              DataCell(Text("")),
                                              DataCell(Text("")),
                                              DataCell(Text("")),
                                            ],
                                          ),
                                        ]
                                        : payments.map((payment) {
                                          int index = payments.indexOf(payment);
                                          bool isNewPayment =
                                              payment["is_new"] == true;
                                          return DataRow(
                                            color:
                                                MaterialStateProperty.resolveWith<
                                                  Color
                                                >((Set<MaterialState> states) {
                                                  return isNewPayment
                                                      ? Colors.green.shade50
                                                      : Colors.transparent;
                                                }),
                                            cells: [
                                              DataCell(
                                                Text(
                                                  payment["month_number"]
                                                      .toString(),
                                                ),
                                              ),
                                              DataCell(
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: TextField(
                                                        controller:
                                                            TextEditingController(
                                                              text:
                                                                  payments[index]["month_name"] ??
                                                                  "",
                                                            ),
                                                        style: const TextStyle(
                                                          fontSize: 20,
                                                          color: Colors.black,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                        enabled: false,
                                                        decoration:
                                                            const InputDecoration(
                                                              border:
                                                                  InputBorder
                                                                      .none,
                                                              hintText:
                                                                  "dd/MM/yyyy",
                                                            ),
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.calendar_today,
                                                      ),
                                                      onPressed:
                                                          () => _selectMonth(
                                                            context,
                                                            index,
                                                          ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.edit,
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
                                              DataCell(
                                                TextField(
                                                  controller:
                                                      payment["payment_amount_controller"],
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  keyboardType:
                                                      TextInputType.number,
                                                  textAlign: TextAlign.center,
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
                                                            .replaceAll(',', '')
                                                            .replaceAll(
                                                              '٬',
                                                              '',
                                                            );
                                                        if (text.isEmpty)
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
                                                              number.toInt(),
                                                            );

                                                        int newCursorPosition =
                                                            cursorPosition +
                                                            (formatted.length -
                                                                newValue
                                                                    .text
                                                                    .length);
                                                        newCursorPosition =
                                                            newCursorPosition
                                                                .clamp(
                                                                  0,
                                                                  formatted
                                                                      .length,
                                                                );

                                                        return newValue.copyWith(
                                                          text: formatted,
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
                                                    String numericValue = value
                                                        .replaceAll(',', '')
                                                        .replaceAll('٬', '');
                                                    double newAmount =
                                                        numericValue.isEmpty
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
                                                            InputBorder.none,
                                                        hintText: "أدخل المبلغ",
                                                      ),
                                                ),
                                              ),
                                              DataCell(
                                                TextField(
                                                  controller:
                                                      payment["paymentAmountController"],
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  keyboardType:
                                                      TextInputType.number,
                                                  textAlign: TextAlign.center,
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
                                                            .replaceAll(',', '')
                                                            .replaceAll(
                                                              '٬',
                                                              '',
                                                            );
                                                        if (text.isEmpty)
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
                                                              number.toInt(),
                                                            );

                                                        int newCursorPosition =
                                                            cursorPosition +
                                                            (formatted.length -
                                                                newValue
                                                                    .text
                                                                    .length);
                                                        newCursorPosition =
                                                            newCursorPosition
                                                                .clamp(
                                                                  0,
                                                                  formatted
                                                                      .length,
                                                                );

                                                        return newValue.copyWith(
                                                          text: formatted,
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
                                                    String numericValue = value
                                                        .replaceAll(',', '')
                                                        .replaceAll('٬', '');
                                                    bool isFieldEmpty =
                                                        value.isEmpty;
                                                    double newPayment =
                                                        isFieldEmpty
                                                            ? 0.0
                                                            : (double.tryParse(
                                                                  numericValue,
                                                                ) ??
                                                                0.0);
                                                    double paymentAmount =
                                                        (payment["payment_amount"]
                                                                as num)
                                                            .toDouble();
                                                    double netPromissoryNote =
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

                                                      // احسب المدفوعات التراكمية (بدءاً من المقدم)
                                                      double cumulativePaid =
                                                          (carDetails["المقدم"]
                                                                  as num)
                                                              .toDouble();
                                                      int currentIndex =
                                                          payments.indexOf(
                                                            payment,
                                                          );

                                                      for (
                                                        int i = 0;
                                                        i <= currentIndex;
                                                        i++
                                                      ) {
                                                        var pay = payments[i];
                                                        if (i == currentIndex) {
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

                                                      // تحديث القيم للشهر الحالي
                                                      payment["amount_paid"] =
                                                          cumulativePaid;
                                                      payment["remaining_amount"] =
                                                          netPromissoryNote -
                                                          cumulativePaid;
                                                      payment["due_amount"] =
                                                          (newPayment != null)
                                                              ? paymentAmount -
                                                                  newPayment
                                                              : 0.0;

                                                      // تحديث القيم الإجمالية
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
                                                    border: InputBorder.none,
                                                    hintText:
                                                        payment["payment_status"] ==
                                                                "غير مسدد"
                                                            ? "غير مسدد"
                                                            : "0",
                                                    hintStyle: TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          payment["payment_status"] ==
                                                                  "غير مسدد"
                                                              ? Colors.red
                                                              : Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: TextField(
                                                        controller:
                                                            TextEditingController(
                                                              text:
                                                                  payments[index]["payment_date"] ??
                                                                  "",
                                                            ),
                                                        style: const TextStyle(
                                                          fontSize: 20,
                                                          color: Colors.black,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                        enabled: false,
                                                        decoration:
                                                            const InputDecoration(
                                                              border:
                                                                  InputBorder
                                                                      .none,
                                                              hintText:
                                                                  "أدخل تاريخ السداد",
                                                            ),
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.calendar_today,
                                                      ),
                                                      onPressed:
                                                          () => _selectDate(
                                                            context,
                                                            index,
                                                          ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.edit,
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
                                              // DataCell(
                                              //   Text(
                                              //     payment["amount_paid"]
                                              //         .toStringAsFixed(2),
                                              //     style: TextStyle(
                                              //       fontSize: 20,
                                              //       fontWeight: FontWeight.bold,
                                              //       color:
                                              //           payment["payment_status"] ==
                                              //                   "غير مسدد"
                                              //               ? Colors.grey
                                              //               : Colors.black,
                                              //     ),
                                              //   ),
                                              // ),
                                              // DataCell(
                                              //   Text(
                                              //     payment["remaining_amount"]
                                              //         .toStringAsFixed(2),
                                              //     style: TextStyle(
                                              //       fontSize: 20,
                                              //       fontWeight: FontWeight.bold,
                                              //       color:
                                              //           payment["payment_status"] ==
                                              //                   "غير مسدد"
                                              //               ? Colors.grey
                                              //               : Colors.black,
                                              //     ),
                                              //   ),
                                              // ),
                                              // DataCell(
                                              //   Text(
                                              //     payment["due_amount"]
                                              //         .toStringAsFixed(2),
                                              //     style: TextStyle(
                                              //       fontSize: 20,
                                              //       fontWeight: FontWeight.bold,
                                              //       color: () {
                                              //         if (payment["payment_amount"] ==
                                              //             null)
                                              //           return Colors.grey;
                                              //         double dueAmount =
                                              //             payment["due_amount"] ??
                                              //             0;
                                              //         if (dueAmount > 0)
                                              //           return Colors.red;
                                              //         if (dueAmount == 0)
                                              //           return Colors.black;
                                              //         return Colors.green;
                                              //       }(),
                                              //     ),
                                              //   ),
                                              // ),
                                              DataCell(
                                                Text(
                                                  NumberFormat(
                                                    '#,###.##',
                                                    'ar',
                                                  ).format(
                                                    payment["amount_paid"],
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        payment["payment_status"] ==
                                                                "غير مسدد"
                                                            ? Colors.grey
                                                            : Colors.black,
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Text(
                                                  NumberFormat(
                                                    '#,###.##',
                                                    'ar',
                                                  ).format(
                                                    payment["remaining_amount"],
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        payment["payment_status"] ==
                                                                "غير مسدد"
                                                            ? Colors.grey
                                                            : Colors.black,
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Text(
                                                  NumberFormat(
                                                    '#,###.##',
                                                    'ar',
                                                  ).format(
                                                    payment["due_amount"],
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: () {
                                                      if (payment["payment_amount"] ==
                                                          null)
                                                        return Colors.grey;
                                                      double dueAmount =
                                                          payment["due_amount"] ??
                                                          0;
                                                      if (dueAmount > 0)
                                                        return Colors.red;
                                                      if (dueAmount == 0)
                                                        return Colors.black;
                                                      return Colors.green;
                                                    }(),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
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
          if (isSaving) const Center(child: CircularProgressIndicator()),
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
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _saveChanges,
            child:
                isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save),
            backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _moveToExpiredInstallments,
            heroTag: 'نقل الى المهلة المنتهية',
            child: const Icon(Icons.swap_horiz),
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }

  String formatNumber(dynamic value) {
    final numberFormat = NumberFormat("#,##0.00", "en_US");

    try {
      if (value is num) {
        return numberFormat.format(value);
      } else if (value is String) {
        double? parsedValue = double.tryParse(value);
        return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
      }
      return "0.00";
    } catch (e) {
      return "0.00";
    }
  }
}
