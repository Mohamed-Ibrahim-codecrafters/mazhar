// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/services.dart';
// // import 'package:intl/intl.dart';
// // import 'package:su_hesapey25/screens.dart/instllment_Show_details.dart';

// // class InstallmentDetailsScreen extends StatefulWidget {
// //   final String customerId;

// //   const InstallmentDetailsScreen({super.key, required this.customerId});

// //   @override
// //   _InstallmentDetailsScreenState createState() =>
// //       _InstallmentDetailsScreenState();
// // }

// // class _InstallmentDetailsScreenState extends State<InstallmentDetailsScreen> {
// //   String customerName = "تحميل...";
// //   double durationMonths = 0;
// //   double monthlyInstallment = 0.0;
// //   double totalPaid = 0.0;
// //   double totalRemaining = 0.0;
// //   double totalDue = 0.0;
// //   List<Map<String, dynamic>> installments = [];
// //   Map<String, dynamic> carDetails = {};
// //   bool isLoading = true;
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchCustomerData();
// //   }

// //   Future<void> _fetchCustomerData() async {
// //     try {
// //       var docSnapshot =
// //           await FirebaseFirestore.instance
// //               .collection("installments")
// //               .doc(widget.customerId)
// //               .get();

// //       if (docSnapshot.exists) {
// //         var data = docSnapshot.data()!;

// //         if (mounted) {
// //           setState(() {
// //             customerName = data["customer_name"] ?? "غير متوفر";
// //             durationMonths =
// //                 (data["duration_months"] as num?)?.toDouble() ?? 0.0;
// //             monthlyInstallment =
// //                 (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;
// //             totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
// //             totalRemaining =
// //                 (data["total_remaining"] as num?)?.toDouble() ?? 0.0;
// //             totalDue = (data["total_due"] as num?)?.toDouble() ?? 0.0;

// //             carDetails = {
// //               "customer_name": customerName,
// //               "نوع السيارة": data["car_type"] ?? "-",
// //               "الموديل": data["model"] ?? "-",
// //               "المواصفات": data["specifications"] ?? "-",
// //               "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
// //               "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
// //               "اجمالى المبلغ":
// //                   (data["total_amount"] as num?)?.toDouble() ?? 0.0,
// //               "المالك": data["owner"] ?? "-",
// //               "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
// //               "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
// //               "تاريخ الاستحقاق": data["due_date"] ?? "-",
// //               "مبلغ الكمبيالة":
// //                   (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
// //               "المقدم": (data["advance_payment"] as num?)?.toDouble() ?? 0.0,
// //               "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
// //               "صافي الكمبيالة":
// //                   (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0,
// //               "القسط الشهرى": monthlyInstallment,
// //               "المدة بالاشهر": durationMonths,
// //               "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
// //               "إجمالي المدفوع": totalPaid,
// //               "إجمالي المتبقي": totalRemaining,
// //               "إجمالي المستحق": totalDue,
// //               "الربح الشهرى":
// //                   (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
// //               "الربح السنوي":
// //                   (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
// //               "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
// //               "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
// //               "الملاحظات": data["notes"] ?? "-",
// //             };
// //           });
// //         }

// //         var paymentsSnapshot =
// //             await FirebaseFirestore.instance
// //                 .collection("installments")
// //                 .doc(widget.customerId)
// //                 .collection("payments")
// //                 .orderBy("month_number")
// //                 .get();

// //         List<Map<String, dynamic>> fetchedInstallments =
// //             paymentsSnapshot.docs.map((doc) {
// //               var installmentData = doc.data();
// //               return {
// //                 "month_number":
// //                     (installmentData["month_number"] as num?)?.toInt() ?? 0,
// //                 "month_name": installmentData["month_name"] ?? "",
// //                 "installment_amount":
// //                     (installmentData["installment_amount"] as num?)
// //                         ?.toDouble() ??
// //                     0.0,
// //                 "payment_amount":
// //                     (installmentData["payment_amount"] as num?)?.toDouble() ??
// //                     0.0, // تغيير إلى double
// //                 "payment_status":
// //                     installmentData["payment_status"] ?? "غير مسدد",
// //                 "amount_paid":
// //                     (installmentData["amount_paid"] as num?)?.toDouble() ?? 0.0,
// //                 "remaining_amount":
// //                     (installmentData["remaining_amount"] as num?)?.toDouble() ??
// //                     0.0,
// //                 "due_amount":
// //                     (installmentData["due_amount"] as num?)?.toDouble() ?? 0.0,
// //                 "payment_date": installmentData["payment_date"] ?? "",
// //                 "paymentAmountController": TextEditingController(
// //                   text:
// //                       (installmentData["payment_amount"] as num?)?.toDouble() ==
// //                               0
// //                           ? ""
// //                           : (installmentData["payment_amount"] as num?)
// //                               ?.toDouble()
// //                               .toStringAsFixed(2),
// //                 ),
// //               };
// //             }).toList();

// //         if (mounted) {
// //           setState(() {
// //             installments =
// //                 fetchedInstallments.isEmpty
// //                     ? _generateInstallments(data["due_date"] ?? "")
// //                     : fetchedInstallments;
// //             isLoading = false;
// //           });
// //         }
// //       } else {
// //         if (mounted) {
// //           setState(() => isLoading = false);
// //         }
// //       }
// //     } catch (e) {
// //       print("❌ خطأ أثناء جلب البيانات: $e");
// //       if (mounted) {
// //         setState(() => isLoading = false);
// //       }
// //     }
// //   }

// //   List<Map<String, dynamic>> _generateInstallments(String dueDate) {
// //     List<Map<String, dynamic>> installments = [];

// //     DateTime? dueDateTime;
// //     try {
// //       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
// //       print("✅ تم تحويل dueDate إلى DateTime: $dueDateTime");
// //     } catch (e) {
// //       print("❌ خطأ في تحويل تاريخ الاستحقاق: $e");
// //       dueDateTime = DateTime.now();
// //     }

// //     int totalMonths = durationMonths.ceil();

// //     for (int i = 0; i < totalMonths; i++) {
// //       DateTime currentDate = DateTime(
// //         dueDateTime.year,
// //         dueDateTime.month + i,
// //         dueDateTime.day,
// //       );

// //       double installmentAmount = monthlyInstallment;

// //       if (i == totalMonths - 1 && durationMonths % 1 != 0) {
// //         installmentAmount = monthlyInstallment * (durationMonths % 1);
// //       }

// //       installments.add({
// //         "month_number": i + 1,
// //         "month_name": DateFormat("MM/yyyy").format(currentDate),
// //         "installment_amount": installmentAmount,
// //         "payment_amount": 0.0, // تغيير إلى double
// //         "payment_status": "غير مسدد",
// //         "amount_paid": 0.0,
// //         "remaining_amount": 0.0,
// //         "due_amount": 0.0,
// //         "payment_date": "",
// //         "paymentAmountController": TextEditingController(text: ""),
// //       });
// //     }

// //     return installments;
// //   }

// //   Future<void> _updatePayment(int index) async {
// //     try {
// //       var customerDoc = FirebaseFirestore.instance
// //           .collection("installments")
// //           .doc(widget.customerId);

// //       Map<String, dynamic> installment = installments[index];
// //       String paymentText = installment["paymentAmountController"]?.text ?? "";
// //       double amountPaid =
// //           paymentText.isEmpty ? 0.0 : double.tryParse(paymentText) ?? 0.0;

// //       // تحديث حالة السداد بناءً على وجود قيمة
// //       installment["payment_status"] = paymentText.isEmpty ? "غير مسدد" : "مسدد";

// //       // تحديث القيم المترتبة فقط إذا كان هناك سداد
// //       if (paymentText.isNotEmpty) {
// //         double newTotalPaid = totalPaid + amountPaid;
// //         installment["amount_paid"] = newTotalPaid;
// //         installment["remaining_amount"] = totalRemaining - amountPaid;
// //         installment["due_amount"] =
// //             installment["remaining_amount"] > 0
// //                 ? installment["remaining_amount"]
// //                 : 0.0;
// //       } else {
// //         installment["amount_paid"] = 0.0;
// //         installment["remaining_amount"] = 0.0;
// //         installment["due_amount"] = 0.0;
// //       }

// //       // تحديث القسط في Firestore
// //       await customerDoc
// //           .collection("payments")
// //           .doc("month_${installment["month_number"]}")
// //           .set({
// //             "month_number": installment["month_number"],
// //             "month_name": installment["month_name"],
// //             "installment_amount": installment["installment_amount"],
// //             "payment_amount": amountPaid,
// //             "payment_status": installment["payment_status"],
// //             "amount_paid": installment["amount_paid"],
// //             "remaining_amount": installment["remaining_amount"],
// //             "due_amount": installment["due_amount"],
// //             "payment_date": installment["payment_date"],
// //           });

// //       // تحديث إجمالي المدفوع والمتبقي في Firestore
// //       await customerDoc.update({
// //         "total_paid": totalPaid,
// //         "total_remaining": totalRemaining,
// //       });

// //       if (mounted) {
// //         setState(() {
// //           installments[index] = installment;
// //         });

// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text("✅ تم تحديث البيانات بنجاح!")),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
// //       }
// //     }
// //   }

// //   Future<void> _saveChanges() async {
// //     if (isSaving) return;

// //     setState(() => isSaving = true);

// //     try {
// //       var customerDoc = FirebaseFirestore.instance
// //           .collection("installments")
// //           .doc(widget.customerId);

// //       for (var installment in installments) {
// //         String paymentText = installment["paymentAmountController"]?.text ?? "";
// //         double paymentAmount =
// //             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

// //         await customerDoc
// //             .collection("payments")
// //             .doc("month_${installment["month_number"]}")
// //             .set({
// //               "month_number": installment["month_number"],
// //               "month_name": installment["month_name"],
// //               "installment_amount": installment["installment_amount"],
// //               "payment_amount": paymentAmount,
// //               "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
// //               "amount_paid": installment["amount_paid"],
// //               "remaining_amount": installment["remaining_amount"],
// //               "due_amount": installment["due_amount"],
// //               "payment_date": installment["payment_date"],
// //             });
// //       }

// //       await customerDoc.update({
// //         "total_paid": totalPaid,
// //         "total_remaining": totalRemaining,
// //         "total_due": totalDue,
// //       });

// //       setState(() {
// //         isSaving = false;
// //         showSuccessDialog = true;
// //       });

// //       Future.delayed(const Duration(seconds: 2), () {
// //         if (mounted) {
// //           setState(() => showSuccessDialog = false);
// //         }
// //       });
// //     } catch (e) {
// //       setState(() => isSaving = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
// //     }
// //   }

// //   Future<void> _selectDate(BuildContext context, int index) async {
// //     final DateTime? picked = await showDatePicker(
// //       context: context,
// //       initialDate: DateTime.now(),
// //       firstDate: DateTime(2000),
// //       lastDate: DateTime(2100),
// //     );
// //     if (picked != null) {
// //       setState(() {
// //         installments[index]["payment_date"] = DateFormat(
// //           'yyyy-MM-dd',
// //         ).format(picked);
// //       });
// //     }
// //   }

// //   // دالة لفتح مربع حوار للإدخال اليدوي
// //   Future<void> _showManualDateInputDialog(
// //     BuildContext context,
// //     int index,
// //   ) async {
// //     TextEditingController dayController = TextEditingController();
// //     TextEditingController monthController = TextEditingController();
// //     TextEditingController yearController = TextEditingController();

// //     await showDialog(
// //       context: context,
// //       builder: (context) {
// //         return AlertDialog(
// //           title: Text("أدخل التاريخ يدويًا"),
// //           content: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               TextField(
// //                 controller: dayController,
// //                 decoration: InputDecoration(labelText: "اليوم (dd)"),
// //                 keyboardType: TextInputType.number,
// //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// //               ),
// //               TextField(
// //                 controller: monthController,
// //                 decoration: InputDecoration(labelText: "الشهر (اسم الشهر)"),
// //               ),
// //               TextField(
// //                 controller: yearController,
// //                 decoration: InputDecoration(labelText: "العام (yyyy)"),
// //                 keyboardType: TextInputType.number,
// //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// //               ),
// //             ],
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () {
// //                 Navigator.pop(context);
// //               },
// //               child: Text("إلغاء"),
// //             ),
// //             TextButton(
// //               onPressed: () {
// //                 String day = dayController.text.padLeft(2, '0');
// //                 String month = monthController.text.trim();
// //                 String year = yearController.text;

// //                 // تحويل اسم الشهر العربي إلى رقم
// //                 int monthNumber = _convertArabicMonthToNumber(month);
// //                 if (monthNumber == 0) {
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     SnackBar(content: Text("❌ اسم الشهر غير صحيح!")),
// //                   );
// //                   return;
// //                 }

// //                 // التحقق من صحة اليوم
// //                 int dayNumber = int.tryParse(day) ?? 0;
// //                 if (dayNumber < 1 || dayNumber > 30) {
// //                   ScaffoldMessenger.of(
// //                     context,
// //                   ).showSnackBar(SnackBar(content: Text("❌ اليوم غير صحيح!")));
// //                   return;
// //                 }

// //                 // التحقق من صحة العام
// //                 int yearNumber = int.tryParse(year) ?? 0;
// //                 if (yearNumber < 1400 || yearNumber > 1500) {
// //                   ScaffoldMessenger.of(
// //                     context,
// //                   ).showSnackBar(SnackBar(content: Text("❌ العام غير صحيح!")));
// //                   return;
// //                 }

// //                 // حفظ التاريخ بتنسيق yyyy-MM-dd
// //                 String formattedDate =
// //                     "$yearNumber-${monthNumber.toString().padLeft(2, '0')}-$day";

// //                 setState(() {
// //                   installments[index]["payment_date"] = formattedDate;
// //                 });
// //                 Navigator.pop(context);
// //               },
// //               child: Text("حفظ"),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }

// //   int _convertArabicMonthToNumber(String month) {
// //     Map<String, int> arabicMonths = {
// //       "محرم": 1,
// //       "صفر": 2,
// //       "ربيع الأول": 3,
// //       "ربيع الثاني": 4,
// //       "جمادى الأولى": 5,
// //       "جمادى الآخرة": 6,
// //       "رجب": 7,
// //       "شعبان": 8,
// //       "رمضان": 9,
// //       "شوال": 10,
// //       "ذو القعدة": 11,
// //       "ذو الحجة": 12,
// //     };

// //     return arabicMonths[month] ?? 0; // إذا لم يتم العثور على الشهر، يتم إرجاع 0
// //   }

// //   Future<void> _moveToExpiredInstallments() async {
// //     try {
// //       bool confirm = await showDialog(
// //         context: context,
// //         builder:
// //             (context) => AlertDialog(
// //               title: const Text("تأكيد النقل"),
// //               content: const Text(
// //                 "هل أنت متأكد من نقل هذه البيانات إلى الأقساط المنتهية؟ سيتم حذفها من القائمة الحالية.",
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context, false),
// //                   child: const Text("إلغاء"),
// //                 ),
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context, true),
// //                   child: const Text(
// //                     "تأكيد",
// //                     style: TextStyle(color: Colors.red),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //       );

// //       if (confirm != true) return;

// //       setState(() => isLoading = true);

// //       var mainDocRef = FirebaseFirestore.instance
// //           .collection("installments")
// //           .doc(widget.customerId);
// //       var mainDoc = await mainDocRef.get();

// //       if (!mainDoc.exists) {
// //         if (mounted) {
// //           ScaffoldMessenger.of(
// //             context,
// //           ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
// //           setState(() => isLoading = false);
// //         }
// //         return;
// //       }

// //       // نقل البيانات الأساسية مع إضافة حقول إضافية
// //       await FirebaseFirestore.instance
// //           .collection("ex_installments")
// //           .doc(widget.customerId)
// //           .set({
// //             ...mainDoc.data()!,
// //             "transferred_at": FieldValue.serverTimestamp(),
// //             "original_collection": "installments",
// //           });

// //       // نقل البيانات الفرعية
// //       var paymentsQuery = await mainDocRef.collection("payments").get();
// //       var batch = FirebaseFirestore.instance.batch();
// //       for (var paymentDoc in paymentsQuery.docs) {
// //         var newPaymentRef = FirebaseFirestore.instance
// //             .collection("ex_installments")
// //             .doc(widget.customerId)
// //             .collection("payments")
// //             .doc(paymentDoc.id);
// //         batch.set(newPaymentRef, paymentDoc.data());
// //       }
// //       await batch.commit();

// //       // حذف البيانات الأصلية
// //       await _deleteCollection(mainDocRef.collection("payments"));
// //       await mainDocRef.delete();

// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")),
// //         );
// //         Navigator.pop(context);
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
// //         setState(() => isLoading = false);
// //       }
// //     }
// //   }

// //   Future<void> _deleteCollection(CollectionReference collection) async {
// //     var snapshot = await collection.get();
// //     var batch = FirebaseFirestore.instance.batch();
// //     for (var doc in snapshot.docs) {
// //       batch.delete(doc.reference);
// //     }
// //     await batch.commit();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         centerTitle: true,
// //         title: Text(
// //           customerName,
// //           style: const TextStyle(
// //             color: Colors.yellow,
// //             fontSize: 35,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white, size: 50),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(
// //               Icons.read_more_rounded,
// //               color: Colors.white,
// //               size: 50,
// //             ),
// //             onPressed: () {
// //               Navigator.push(
// //                 context,
// //                 MaterialPageRoute(
// //                   builder:
// //                       (context) => InstllmentShowDetails(
// //                         customerId: widget.customerId,
// //                         carDetails: carDetails,
// //                         moveToExpired: _moveToExpiredInstallments,
// //                       ),
// //                 ),
// //               );
// //             },
// //           ),
// //         ],
// //       ),
// //       body: Stack(
// //         children: [
// //           isLoading
// //               ? const Center(child: CircularProgressIndicator())
// //               : LayoutBuilder(
// //                 builder: (context, constraints) {
// //                   return SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     child: ConstrainedBox(
// //                       constraints: BoxConstraints(
// //                         minWidth: constraints.maxWidth,
// //                       ),
// //                       child: SingleChildScrollView(
// //                         scrollDirection: Axis.vertical,
// //                         child: DataTable(
// //                           columnSpacing: 20.0,
// //                           dividerThickness: 1.5,
// //                           headingRowColor: MaterialStateColor.resolveWith(
// //                             (states) => Colors.grey.shade300,
// //                           ),
// //                           border: TableBorder.all(
// //                             color: Colors.black54,
// //                             width: 1.0,
// //                           ),
// //                           columns: const [
// //                             DataColumn(
// //                               label: Text(
// //                                 "م",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "الشهر",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "مبلغ القسط",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "السداد",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "تاريخ السداد",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "المدفوع",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "المتبقي",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "المستحق",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                           ],
// //                           rows:
// //                               installments.map((installment) {
// //                                 int index = installments.indexOf(installment);
// //                                 return DataRow(
// //                                   cells: [
// //                                     DataCell(
// //                                       Text(
// //                                         installment["month_number"].toString(),
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["month_name"],
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["installment_amount"]
// //                                             .toStringAsFixed(2),
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       TextField(
// //                                         controller:
// //                                             installment["paymentAmountController"],
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                         keyboardType: TextInputType.number,
// //                                         textAlign: TextAlign.center,
// //                                         inputFormatters: [
// //                                           FilteringTextInputFormatter.allow(
// //                                             RegExp(r'^\d+\.?\d{0,2}'),
// //                                           ),
// //                                         ],
// //                                         onChanged: (value) {
// //                                           double newPayment =
// //                                               value.isEmpty
// //                                                   ? 0.0
// //                                                   : double.tryParse(value) ??
// //                                                       0.0;
// //                                           double oldPayment =
// //                                               (installment["payment_amount"]
// //                                                       as num?)
// //                                                   ?.toDouble() ??
// //                                               0.0;

// //                                           // التحقق مما إذا كانت القيمة الجديدة مختلفة عن القديمة
// //                                           if (newPayment != oldPayment) {
// //                                             setState(() {
// //                                               installment["payment_amount"] =
// //                                                   newPayment;
// //                                               installment["payment_status"] =
// //                                                   value.isEmpty
// //                                                       ? "غير مسدد"
// //                                                       : "مسدد";

// //                                               if (value.isNotEmpty) {
// //                                                 // حساب الفرق بين القيمة الجديدة والقديمة
// //                                                 double difference =
// //                                                     newPayment - oldPayment;
// //                                                 totalPaid =
// //                                                     totalPaid + difference;
// //                                                 totalRemaining =
// //                                                     totalRemaining - difference;

// //                                                 installment["amount_paid"] =
// //                                                     totalPaid;
// //                                                 installment["remaining_amount"] =
// //                                                     totalRemaining;
// //                                                 installment["due_amount"] =
// //                                                     (installment["installment_amount"]
// //                                                             as num)
// //                                                         .toDouble() -
// //                                                     newPayment;

// //                                                 totalDue = installments.fold(
// //                                                   0.0,
// //                                                   (sum, inst) =>
// //                                                       sum +
// //                                                       ((inst["due_amount"]
// //                                                                   as num?)
// //                                                               ?.toDouble() ??
// //                                                           0.0),
// //                                                 );
// //                                               } else {
// //                                                 // إذا تم مسح القيمة
// //                                                 totalPaid =
// //                                                     totalPaid - oldPayment;
// //                                                 totalRemaining =
// //                                                     totalRemaining + oldPayment;

// //                                                 installment["amount_paid"] =
// //                                                     0.0;
// //                                                 installment["remaining_amount"] =
// //                                                     0.0;
// //                                                 installment["due_amount"] = 0.0;
// //                                               }
// //                                             });
// //                                           }
// //                                         },
// //                                         decoration: InputDecoration(
// //                                           border: InputBorder.none,
// //                                           hintText: "غير مسدد",
// //                                           hintStyle: TextStyle(
// //                                             fontSize: 20,
// //                                             fontWeight: FontWeight.bold,
// //                                             color: Colors.red,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Row(
// //                                         children: [
// //                                           Expanded(
// //                                             child: TextField(
// //                                               controller: TextEditingController(
// //                                                 text:
// //                                                     installments[index]["payment_date"] ??
// //                                                     "",
// //                                               ),
// //                                               style: const TextStyle(
// //                                                 fontSize: 20,
// //                                                 color: Colors.black,
// //                                                 fontWeight: FontWeight.bold,
// //                                               ),
// //                                               enabled: false,
// //                                               decoration: const InputDecoration(
// //                                                 border: InputBorder.none,
// //                                                 hintText: "أدخل تاريخ السداد",
// //                                               ),
// //                                             ),
// //                                           ),
// //                                           IconButton(
// //                                             icon: const Icon(
// //                                               Icons.calendar_today,
// //                                             ),
// //                                             onPressed:
// //                                                 () =>
// //                                                     _selectDate(context, index),
// //                                           ),
// //                                           IconButton(
// //                                             icon: const Icon(Icons.edit),
// //                                             onPressed:
// //                                                 () =>
// //                                                     _showManualDateInputDialog(
// //                                                       context,
// //                                                       index,
// //                                                     ),
// //                                           ),
// //                                         ],
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["amount_paid"]
// //                                             .toStringAsFixed(2),
// //                                         style: TextStyle(
// //                                           fontSize: 20,
// //                                           fontWeight: FontWeight.bold,
// //                                           color:
// //                                               installment["payment_status"] ==
// //                                                       "غير مسدد"
// //                                                   ? Colors.grey
// //                                                   : Colors.black,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["remaining_amount"]
// //                                             .toStringAsFixed(2),
// //                                         style: TextStyle(
// //                                           fontSize: 20,
// //                                           fontWeight: FontWeight.bold,
// //                                           color:
// //                                               installment["payment_status"] ==
// //                                                       "غير مسدد"
// //                                                   ? Colors.grey
// //                                                   : Colors.black,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["due_amount"]
// //                                             .toStringAsFixed(2),
// //                                         style: TextStyle(
// //                                           fontSize: 20,
// //                                           fontWeight: FontWeight.bold,
// //                                           color: () {
// //                                             double dueAmount =
// //                                                 installment["due_amount"] ?? 0;
// //                                             if (dueAmount > 0)
// //                                               return Colors.red;
// //                                             if (dueAmount == 0)
// //                                               return Colors.black;
// //                                             return Colors.green;
// //                                           }(),
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 );
// //                               }).toList(),
// //                         ),
// //                       ),
// //                     ),
// //                   );
// //                 },
// //               ),
// //           if (isSaving) const Center(child: CircularProgressIndicator()),

// //           if (showSuccessDialog)
// //             Center(
// //               child: Container(
// //                 padding: const EdgeInsets.all(20),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(15),
// //                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     const Icon(
// //                       Icons.check_circle,
// //                       color: Colors.green,
// //                       size: 50,
// //                     ),
// //                     const SizedBox(height: 15),
// //                     const Text(
// //                       'تم الحفظ بنجاح ☺',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     const Text(
// //                       'سيتم إغلاق هذه الرسالة تلقائياً...',
// //                       style: TextStyle(fontSize: 16),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //       floatingActionButton: Column(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         crossAxisAlignment: CrossAxisAlignment.end,
// //         children: [
// //           FloatingActionButton(
// //             onPressed: _saveChanges,
// //             child:
// //                 isSaving
// //                     ? const CircularProgressIndicator(color: Colors.white)
// //                     : const Icon(Icons.save),
// //             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
// //           ),
// //           const SizedBox(height: 16),
// //           FloatingActionButton(
// //             onPressed: _moveToExpiredInstallments,
// //             heroTag: 'نقل الى الاقساط المنتهية',
// //             child: const Icon(Icons.swap_horiz),
// //             backgroundColor: Colors.red,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   String formatNumber(dynamic value) {
// //     final numberFormat = NumberFormat("#,##0.00", "en_US");

// //     try {
// //       if (value is num) {
// //         return numberFormat.format(value);
// //       } else if (value is String) {
// //         double? parsedValue = double.tryParse(value);
// //         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
// //       }
// //       return "0.00";
// //     } catch (e) {
// //       return "0.00";
// //     }
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/services.dart';
// // import 'package:intl/intl.dart';
// // import 'package:su_hesapey25/screens.dart/instllment_Show_details.dart';

// // class InstallmentDetailsScreen extends StatefulWidget {
// //   final String customerId;

// //   const InstallmentDetailsScreen({super.key, required this.customerId});

// //   @override
// //   _InstallmentDetailsScreenState createState() =>
// //       _InstallmentDetailsScreenState();
// // }

// // class _InstallmentDetailsScreenState extends State<InstallmentDetailsScreen> {
// //   String customerName = "تحميل...";
// //   double durationMonths = 0;
// //   double monthlyInstallment = 0.0;
// //   double totalPaid = 0.0;
// //   double totalRemaining = 0.0;
// //   double totalDue = 0.0;
// //   List<Map<String, dynamic>> installments = [];
// //   Map<String, dynamic> carDetails = {};
// //   bool isLoading = true;
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchCustomerData();
// //   }

// //   Future<void> _fetchCustomerData() async {
// //     try {
// //       var docSnapshot =
// //           await FirebaseFirestore.instance
// //               .collection("installments")
// //               .doc(widget.customerId)
// //               .get();

// //       if (docSnapshot.exists) {
// //         var data = docSnapshot.data()!;

// //         setState(() {
// //           customerName = data["customer_name"] ?? "غير متوفر";
// //           durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
// //           monthlyInstallment =
// //               (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;
// //           totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
// //           totalRemaining = (data["total_remaining"] as num?)?.toDouble() ?? 0.0;
// //           totalDue = (data["total_due"] as num?)?.toDouble() ?? 0.0;

// //           carDetails = {
// //             "customer_name": customerName,
// //             "نوع السيارة": data["car_type"] ?? "-",
// //             "الموديل": data["model"] ?? "-",
// //             "المواصفات": data["specifications"] ?? "-",
// //             "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
// //             "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
// //             "اجمالى المبلغ": (data["total_amount"] as num?)?.toDouble() ?? 0.0,
// //             "المالك": data["owner"] ?? "-",
// //             "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
// //             "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
// //             "تاريخ الاستحقاق": data["due_date"] ?? "-",
// //             "مبلغ الكمبيالة":
// //                 (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
// //             "المقدم": (data["advance_payment"] as num?)?.toDouble() ?? 0.0,
// //             "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
// //             "صافي الكمبيالة":
// //                 (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0,
// //             "القسط الشهرى": monthlyInstallment,
// //             "المدة بالاشهر": durationMonths,
// //             "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
// //             "إجمالي المدفوع": totalPaid,
// //             "إجمالي المتبقي": totalRemaining,
// //             "إجمالي المستحق": totalDue,
// //             "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
// //             "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
// //             "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
// //             "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
// //             "الملاحظات": data["notes"] ?? "-",
// //           };
// //         });

// //         var paymentsSnapshot =
// //             await FirebaseFirestore.instance
// //                 .collection("installments")
// //                 .doc(widget.customerId)
// //                 .collection("payments")
// //                 .orderBy("month_number")
// //                 .get();

// //         List<Map<String, dynamic>> fetchedInstallments =
// //             paymentsSnapshot.docs.map((doc) {
// //               var paymentData = doc.data();
// //               double? paidAmount =
// //                   (paymentData["payment_amount"] as num?)?.toDouble();

// //               return {
// //                 "month_number":
// //                     (paymentData["month_number"] as num?)?.toInt() ?? 0,
// //                 "month_name": paymentData["month_name"] ?? "",
// //                 "installment_amount":
// //                     (paymentData["installment_amount"] as num?)?.toDouble() ??
// //                     0.0,
// //                 "payment_amount": paidAmount,
// //                 "payment_status":
// //                     paymentData["payment_status"] ??
// //                     (paidAmount == null ? "غير مسدد" : "مسدد"),
// //                 "amount_paid":
// //                     (paymentData["amount_paid"] as num?)?.toDouble() ?? 0.0,
// //                 "remaining_amount":
// //                     (paymentData["remaining_amount"] as num?)?.toDouble() ??
// //                     0.0,
// //                 "due_amount":
// //                     (paymentData["due_amount"] as num?)?.toDouble() ?? 0.0,
// //                 "payment_date": paymentData["payment_date"] ?? "",
// //                 "paymentAmountController": TextEditingController(
// //                   text: paidAmount != null ? paidAmount.toString() : "",
// //                 ),
// //               };
// //             }).toList();

// //         setState(() {
// //           installments =
// //               fetchedInstallments.isEmpty
// //                   ? _generateInstallments(data["due_date"] ?? "")
// //                   : fetchedInstallments;
// //           isLoading = false;
// //         });
// //       } else {
// //         setState(() => isLoading = false);
// //       }
// //     } catch (e) {
// //       print("❌ خطأ أثناء جلب البيانات: $e");
// //       setState(() => isLoading = false);
// //     }
// //   }

// //   List<Map<String, dynamic>> _generateInstallments(String dueDate) {
// //     List<Map<String, dynamic>> installments = [];

// //     DateTime? dueDateTime;
// //     try {
// //       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
// //     } catch (e) {
// //       dueDateTime = DateTime.now();
// //     }

// //     int totalMonths = durationMonths.ceil();

// //     for (int i = 0; i < totalMonths; i++) {
// //       DateTime currentDate = DateTime(
// //         dueDateTime.year,
// //         dueDateTime.month + i,
// //         dueDateTime.day,
// //       );

// //       double installmentAmount = monthlyInstallment;

// //       if (i == totalMonths - 1 && durationMonths % 1 != 0) {
// //         installmentAmount = monthlyInstallment * (durationMonths % 1);
// //       }

// //       installments.add({
// //         "month_number": i + 1,
// //         "month_name": DateFormat("MM/yyyy").format(currentDate),
// //         "installment_amount": installmentAmount,
// //         "payment_amount": 0.0,
// //         "payment_status": "غير مسدد",
// //         "amount_paid": 0.0,
// //         "remaining_amount": 0.0,
// //         "due_amount": 0.0,
// //         "payment_date": "",
// //         "paymentAmountController": TextEditingController(text: ""),
// //       });
// //     }

// //     return installments;
// //   }

// //   Future<void> _updatePayment(int index) async {
// //     try {
// //       var customerDoc = FirebaseFirestore.instance
// //           .collection("installments")
// //           .doc(widget.customerId);

// //       Map<String, dynamic> installment = installments[index];
// //       String paymentText = installment["paymentAmountController"]?.text ?? "";
// //       double amountPaid =
// //           paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

// //       setState(() {
// //         installment["payment_status"] =
// //             paymentText.isEmpty ? "غير مسدد" : "مسدد";
// //         installment["payment_amount"] = amountPaid;

// //         if (paymentText.isNotEmpty) {
// //           double newTotalPaid = totalPaid + amountPaid;
// //           installment["amount_paid"] = newTotalPaid;
// //           installment["remaining_amount"] = totalRemaining - amountPaid;
// //           installment["due_amount"] =
// //               (installment["installment_amount"] as num).toDouble() -
// //               amountPaid;
// //         } else {
// //           installment["amount_paid"] = 0.0;
// //           installment["remaining_amount"] = 0.0;
// //           installment["due_amount"] = 0.0;
// //         }
// //       });

// //       await customerDoc
// //           .collection("payments")
// //           .doc("month_${installment["month_number"]}")
// //           .set({
// //             "month_number": installment["month_number"],
// //             "month_name": installment["month_name"],
// //             "installment_amount": installment["installment_amount"],
// //             "payment_amount": paymentText.isEmpty ? null : amountPaid,
// //             "payment_status": installment["payment_status"],
// //             "amount_paid": installment["amount_paid"],
// //             "remaining_amount": installment["remaining_amount"],
// //             "due_amount": installment["due_amount"],
// //             "payment_date": installment["payment_date"],
// //           });

// //       await customerDoc.update({
// //         "total_paid": totalPaid,
// //         "total_remaining": totalRemaining,
// //       });

// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("✅ تم تحديث البيانات بنجاح!")),
// //       );
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
// //     }
// //   }

// //   Future<void> _saveChanges() async {
// //     if (isSaving) return;

// //     setState(() => isSaving = true);

// //     try {
// //       var customerDoc = FirebaseFirestore.instance
// //           .collection("installments")
// //           .doc(widget.customerId);

// //       for (var installment in installments) {
// //         String paymentText = installment["paymentAmountController"]?.text ?? "";
// //         double paymentAmount =
// //             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

// //         await customerDoc
// //             .collection("payments")
// //             .doc("month_${installment["month_number"]}")
// //             .set({
// //               "month_number": installment["month_number"],
// //               "month_name": installment["month_name"],
// //               "installment_amount": installment["installment_amount"],
// //               "payment_amount": paymentText.isEmpty ? null : paymentAmount,
// //               "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
// //               "amount_paid": installment["amount_paid"],
// //               "remaining_amount": installment["remaining_amount"],
// //               "due_amount": installment["due_amount"],
// //               "payment_date": installment["payment_date"],
// //             });
// //       }

// //       await customerDoc.update({
// //         "total_paid": totalPaid,
// //         "total_remaining": totalRemaining,
// //         "total_due": totalDue,
// //       });

// //       setState(() {
// //         isSaving = false;
// //         showSuccessDialog = true;
// //       });

// //       Future.delayed(const Duration(seconds: 2), () {
// //         if (mounted) {
// //           setState(() => showSuccessDialog = false);
// //         }
// //       });
// //     } catch (e) {
// //       setState(() => isSaving = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
// //     }
// //   }

// //   Future<void> _selectDate(BuildContext context, int index) async {
// //     final DateTime? picked = await showDatePicker(
// //       context: context,
// //       initialDate: DateTime.now(),
// //       firstDate: DateTime(2000),
// //       lastDate: DateTime(2100),
// //     );
// //     if (picked != null) {
// //       setState(() {
// //         installments[index]["payment_date"] = DateFormat(
// //           'yyyy-MM-dd',
// //         ).format(picked);
// //       });
// //     }
// //   }

// //   Future<void> _showManualDateInputDialog(
// //     BuildContext context,
// //     int index,
// //   ) async {
// //     TextEditingController dayController = TextEditingController();
// //     TextEditingController monthController = TextEditingController();
// //     TextEditingController yearController = TextEditingController();

// //     await showDialog(
// //       context: context,
// //       builder: (context) {
// //         return AlertDialog(
// //           title: const Text("أدخل التاريخ يدويًا"),
// //           content: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               TextField(
// //                 controller: dayController,
// //                 decoration: const InputDecoration(labelText: "اليوم (dd)"),
// //                 keyboardType: TextInputType.number,
// //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// //               ),
// //               TextField(
// //                 controller: monthController,
// //                 decoration: const InputDecoration(
// //                   labelText: "الشهر (اسم الشهر)",
// //                 ),
// //               ),
// //               TextField(
// //                 controller: yearController,
// //                 decoration: const InputDecoration(labelText: "العام (yyyy)"),
// //                 keyboardType: TextInputType.number,
// //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// //               ),
// //             ],
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () => Navigator.pop(context),
// //               child: const Text("إلغاء"),
// //             ),
// //             TextButton(
// //               onPressed: () {
// //                 String day = dayController.text.padLeft(2, '0');
// //                 String month = monthController.text.trim();
// //                 String year = yearController.text;

// //                 int monthNumber = _convertArabicMonthToNumber(month);
// //                 if (monthNumber == 0) {
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     const SnackBar(content: Text("❌ اسم الشهر غير صحيح!")),
// //                   );
// //                   return;
// //                 }

// //                 int dayNumber = int.tryParse(day) ?? 0;
// //                 if (dayNumber < 1 || dayNumber > 30) {
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     const SnackBar(content: Text("❌ اليوم غير صحيح!")),
// //                   );
// //                   return;
// //                 }

// //                 int yearNumber = int.tryParse(year) ?? 0;
// //                 if (yearNumber < 1400 || yearNumber > 1500) {
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     const SnackBar(content: Text("❌ العام غير صحيح!")),
// //                   );
// //                   return;
// //                 }

// //                 String formattedDate =
// //                     "$yearNumber-${monthNumber.toString().padLeft(2, '0')}-$day";

// //                 setState(() {
// //                   installments[index]["payment_date"] = formattedDate;
// //                 });
// //                 Navigator.pop(context);
// //               },
// //               child: const Text("حفظ"),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }

// //   int _convertArabicMonthToNumber(String month) {
// //     Map<String, int> arabicMonths = {
// //       "محرم": 1,
// //       "صفر": 2,
// //       "ربيع الأول": 3,
// //       "ربيع الثاني": 4,
// //       "جمادى الأولى": 5,
// //       "جمادى الآخرة": 6,
// //       "رجب": 7,
// //       "شعبان": 8,
// //       "رمضان": 9,
// //       "شوال": 10,
// //       "ذو القعدة": 11,
// //       "ذو الحجة": 12,
// //     };
// //     return arabicMonths[month] ?? 0;
// //   }

// //   Future<void> _moveToExpiredInstallments() async {
// //     try {
// //       bool confirm = await showDialog(
// //         context: context,
// //         builder:
// //             (context) => AlertDialog(
// //               title: const Text("تأكيد النقل"),
// //               content: const Text(
// //                 "هل أنت متأكد من نقل هذه البيانات إلى الأقساط المنتهية؟ سيتم حذفها من القائمة الحالية.",
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context, false),
// //                   child: const Text("إلغاء"),
// //                 ),
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context, true),
// //                   child: const Text(
// //                     "تأكيد",
// //                     style: TextStyle(color: Colors.red),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //       );

// //       if (confirm != true) return;

// //       setState(() => isLoading = true);

// //       var mainDocRef = FirebaseFirestore.instance
// //           .collection("installments")
// //           .doc(widget.customerId);
// //       var mainDoc = await mainDocRef.get();

// //       if (!mainDoc.exists) {
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
// //         setState(() => isLoading = false);
// //         return;
// //       }

// //       await FirebaseFirestore.instance
// //           .collection("ex_installments")
// //           .doc(widget.customerId)
// //           .set({
// //             ...mainDoc.data()!,
// //             "transferred_at": FieldValue.serverTimestamp(),
// //             "original_collection": "installments",
// //           });

// //       var paymentsQuery = await mainDocRef.collection("payments").get();
// //       var batch = FirebaseFirestore.instance.batch();
// //       for (var paymentDoc in paymentsQuery.docs) {
// //         var newPaymentRef = FirebaseFirestore.instance
// //             .collection("ex_installments")
// //             .doc(widget.customerId)
// //             .collection("payments")
// //             .doc(paymentDoc.id);
// //         batch.set(newPaymentRef, paymentDoc.data());
// //       }
// //       await batch.commit();

// //       await _deleteCollection(mainDocRef.collection("payments"));
// //       await mainDocRef.delete();

// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")));
// //       Navigator.pop(context);
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
// //       setState(() => isLoading = false);
// //     }
// //   }

// //   Future<void> _deleteCollection(CollectionReference collection) async {
// //     var snapshot = await collection.get();
// //     var batch = FirebaseFirestore.instance.batch();
// //     for (var doc in snapshot.docs) {
// //       batch.delete(doc.reference);
// //     }
// //     await batch.commit();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         centerTitle: true,
// //         title: Text(
// //           customerName,
// //           style: const TextStyle(
// //             color: Colors.yellow,
// //             fontSize: 35,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white, size: 50),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(
// //               Icons.read_more_rounded,
// //               color: Colors.white,
// //               size: 50,
// //             ),
// //             onPressed: () {
// //               Navigator.push(
// //                 context,
// //                 MaterialPageRoute(
// //                   builder:
// //                       (context) => InstllmentShowDetails(
// //                         customerId: widget.customerId,
// //                         carDetails: carDetails,
// //                         moveToExpired: _moveToExpiredInstallments,
// //                       ),
// //                 ),
// //               );
// //             },
// //           ),
// //         ],
// //       ),
// //       body: Stack(
// //         children: [
// //           isLoading
// //               ? const Center(child: CircularProgressIndicator())
// //               : LayoutBuilder(
// //                 builder: (context, constraints) {
// //                   return SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     child: ConstrainedBox(
// //                       constraints: BoxConstraints(
// //                         minWidth: constraints.maxWidth,
// //                       ),
// //                       child: SingleChildScrollView(
// //                         scrollDirection: Axis.vertical,
// //                         child: DataTable(
// //                           columnSpacing: 20.0,
// //                           dividerThickness: 1.5,
// //                           headingRowColor: MaterialStateColor.resolveWith(
// //                             (states) => Colors.grey.shade300,
// //                           ),
// //                           border: TableBorder.all(
// //                             color: Colors.black54,
// //                             width: 1.0,
// //                           ),
// //                           columns: const [
// //                             DataColumn(
// //                               label: Text(
// //                                 "م",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "الشهر",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "مبلغ القسط",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "السداد",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "تاريخ السداد",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "المدفوع",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "المتبقي",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                             DataColumn(
// //                               label: Text(
// //                                 "المستحق",
// //                                 style: TextStyle(
// //                                   fontSize: 20,
// //                                   color: Colors.black,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                             ),
// //                           ],
// //                           rows:
// //                               installments.map((installment) {
// //                                 int index = installments.indexOf(installment);
// //                                 return DataRow(
// //                                   cells: [
// //                                     DataCell(
// //                                       Text(
// //                                         installment["month_number"].toString(),
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["month_name"],
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["installment_amount"]
// //                                             .toStringAsFixed(2),
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       TextField(
// //                                         controller:
// //                                             installment["paymentAmountController"],
// //                                         style: const TextStyle(
// //                                           fontSize: 20,
// //                                           color: Colors.black,
// //                                           fontWeight: FontWeight.bold,
// //                                         ),
// //                                         keyboardType: TextInputType.number,
// //                                         textAlign: TextAlign.center,
// //                                         inputFormatters: [
// //                                           FilteringTextInputFormatter.allow(
// //                                             RegExp(r'^\d+\.?\d{0,2}'),
// //                                           ),
// //                                         ],
// //                                         onChanged: (value) {
// //                                           bool isFieldEmpty = value.isEmpty;
// //                                           double newPayment =
// //                                               isFieldEmpty
// //                                                   ? 0.0
// //                                                   : (double.tryParse(value) ??
// //                                                       0.0);
// //                                           double oldPayment =
// //                                               (installment["payment_amount"]
// //                                                       as num?)
// //                                                   ?.toDouble() ??
// //                                               0.0;
// //                                           double installmentAmount =
// //                                               (installment["installment_amount"]
// //                                                       as num)
// //                                                   .toDouble();

// //                                           setState(() {
// //                                             installment["payment_status"] =
// //                                                 isFieldEmpty
// //                                                     ? "غير مسدد"
// //                                                     : "مسدد";
// //                                             installment["payment_amount"] =
// //                                                 newPayment;

// //                                             if (!isFieldEmpty) {
// //                                               double difference =
// //                                                   newPayment - oldPayment;
// //                                               totalPaid += difference;
// //                                               totalRemaining -= difference;

// //                                               installment["amount_paid"] =
// //                                                   totalPaid;
// //                                               installment["remaining_amount"] =
// //                                                   totalRemaining;
// //                                               installment["due_amount"] =
// //                                                   installmentAmount -
// //                                                   newPayment;
// //                                             } else {
// //                                               totalPaid -= oldPayment;
// //                                               totalRemaining += oldPayment;

// //                                               installment["amount_paid"] = 0.0;
// //                                               installment["remaining_amount"] =
// //                                                   0.0;
// //                                               installment["due_amount"] = 0.0;
// //                                             }

// //                                             totalDue = installments.fold(
// //                                               0.0,
// //                                               (sum, inst) =>
// //                                                   sum +
// //                                                   ((inst["due_amount"] as num?)
// //                                                           ?.toDouble() ??
// //                                                       0.0),
// //                                             );
// //                                           });
// //                                         },
// //                                         decoration: InputDecoration(
// //                                           border: InputBorder.none,
// //                                           hintText:
// //                                               installment["payment_status"] ==
// //                                                       "غير مسدد"
// //                                                   ? "غير مسدد"
// //                                                   : "0",
// //                                           hintStyle: TextStyle(
// //                                             fontSize: 20,
// //                                             fontWeight: FontWeight.bold,
// //                                             color:
// //                                                 installment["payment_status"] ==
// //                                                         "غير مسدد"
// //                                                     ? Colors.red
// //                                                     : Colors.grey,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Row(
// //                                         children: [
// //                                           Expanded(
// //                                             child: TextField(
// //                                               controller: TextEditingController(
// //                                                 text:
// //                                                     installments[index]["payment_date"] ??
// //                                                     "",
// //                                               ),
// //                                               style: const TextStyle(
// //                                                 fontSize: 20,
// //                                                 color: Colors.black,
// //                                                 fontWeight: FontWeight.bold,
// //                                               ),
// //                                               enabled: false,
// //                                               decoration: const InputDecoration(
// //                                                 border: InputBorder.none,
// //                                                 hintText: "أدخل تاريخ السداد",
// //                                               ),
// //                                             ),
// //                                           ),
// //                                           IconButton(
// //                                             icon: const Icon(
// //                                               Icons.calendar_today,
// //                                             ),
// //                                             onPressed:
// //                                                 () =>
// //                                                     _selectDate(context, index),
// //                                           ),
// //                                           IconButton(
// //                                             icon: const Icon(Icons.edit),
// //                                             onPressed:
// //                                                 () =>
// //                                                     _showManualDateInputDialog(
// //                                                       context,
// //                                                       index,
// //                                                     ),
// //                                           ),
// //                                         ],
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["amount_paid"]
// //                                             .toStringAsFixed(2),
// //                                         style: TextStyle(
// //                                           fontSize: 20,
// //                                           fontWeight: FontWeight.bold,
// //                                           color:
// //                                               installment["payment_status"] ==
// //                                                       "غير مسدد"
// //                                                   ? Colors.grey
// //                                                   : Colors.black,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["remaining_amount"]
// //                                             .toStringAsFixed(2),
// //                                         style: TextStyle(
// //                                           fontSize: 20,
// //                                           fontWeight: FontWeight.bold,
// //                                           color:
// //                                               installment["payment_status"] ==
// //                                                       "غير مسدد"
// //                                                   ? Colors.grey
// //                                                   : Colors.black,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     DataCell(
// //                                       Text(
// //                                         installment["due_amount"]
// //                                             .toStringAsFixed(2),
// //                                         style: TextStyle(
// //                                           fontSize: 20,
// //                                           fontWeight: FontWeight.bold,
// //                                           color: () {
// //                                             double dueAmount =
// //                                                 installment["due_amount"] ?? 0;
// //                                             if (dueAmount > 0)
// //                                               return Colors.red;
// //                                             if (dueAmount == 0)
// //                                               return Colors.black;
// //                                             return Colors.green;
// //                                           }(),
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 );
// //                               }).toList(),
// //                         ),
// //                       ),
// //                     ),
// //                   );
// //                 },
// //               ),
// //           if (isSaving) const Center(child: CircularProgressIndicator()),
// //           if (showSuccessDialog)
// //             Center(
// //               child: Container(
// //                 padding: const EdgeInsets.all(20),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(15),
// //                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     const Icon(
// //                       Icons.check_circle,
// //                       color: Colors.green,
// //                       size: 50,
// //                     ),
// //                     const SizedBox(height: 15),
// //                     const Text(
// //                       'تم الحفظ بنجاح ☺',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     const Text(
// //                       'سيتم إغلاق هذه الرسالة تلقائياً...',
// //                       style: TextStyle(fontSize: 16),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //       floatingActionButton: Column(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         crossAxisAlignment: CrossAxisAlignment.end,
// //         children: [
// //           FloatingActionButton(
// //             onPressed: _saveChanges,
// //             child:
// //                 isSaving
// //                     ? const CircularProgressIndicator(color: Colors.white)
// //                     : const Icon(Icons.save),
// //             backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
// //           ),
// //           const SizedBox(height: 16),
// //           FloatingActionButton(
// //             onPressed: _moveToExpiredInstallments,
// //             heroTag: 'نقل الى الاقساط المنتهية',
// //             child: const Icon(Icons.swap_horiz),
// //             backgroundColor: Colors.red,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   String formatNumber(dynamic value) {
// //     final numberFormat = NumberFormat("#,##0.00", "en_US");
// //     try {
// //       if (value is num) {
// //         return numberFormat.format(value);
// //       } else if (value is String) {
// //         double? parsedValue = double.tryParse(value);
// //         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
// //       }
// //       return "0.00";
// //     } catch (e) {
// //       return "0.00";
// //     }
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/instllment_Show_details.dart';

// class InstallmentDetailsScreen extends StatefulWidget {
//   final String customerId;

//   const InstallmentDetailsScreen({super.key, required this.customerId});

//   @override
//   _InstallmentDetailsScreenState createState() =>
//       _InstallmentDetailsScreenState();
// }

// class _InstallmentDetailsScreenState extends State<InstallmentDetailsScreen> {
//   String customerName = "تحميل...";
//   double durationMonths = 0;
//   double monthlyInstallment = 0.0;
//   double totalPaid = 0.0;
//   double totalRemaining = 0.0;
//   double totalDue = 0.0;
//   List<Map<String, dynamic>> installments = [];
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
//               .collection("installments")
//               .doc(widget.customerId)
//               .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;

//         // احسب القيم التراكمية من المقدم والمدفوعات
//         double advancePayment =
//             (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
//         double totalAmount = (data["total_amount"] as num?)?.toDouble() ?? 0.0;

//         setState(() {
//           customerName = data["customer_name"] ?? "غير متوفر";
//           durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
//           monthlyInstallment =
//               (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;

//           // سيتم حساب هذه القيم بعد جلب المدفوعات
//           totalPaid = 0.0;
//           totalRemaining = 0.0;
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
//             "صافي الكمبيالة":
//                 (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0,
//             "القسط الشهرى": monthlyInstallment,
//             "المدة بالاشهر": durationMonths,
//             "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//             "إجمالي المدفوع": totalPaid, // سيتم تحديثه لاحقاً
//             "إجمالي المتبقي": totalRemaining, // سيتم تحديثه لاحقاً
//             "إجمالي المستحق": totalDue, // سيتم تحديثه لاحقاً
//             "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//             "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//             "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//             "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//             "الملاحظات": data["notes"] ?? "-",
//           };
//         });

//         var paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection("installments")
//                 .doc(widget.customerId)
//                 .collection("payments")
//                 .orderBy("month_number")
//                 .get();

//         // احسب المدفوعات التراكمية بدءاً من المقدم
//         double runningTotalPaid = advancePayment;
//         List<Map<String, dynamic>> fetchedInstallments = [];

//         paymentsSnapshot.docs.asMap().forEach((index, doc) {
//           var paymentData = doc.data();
//           double? paidAmount =
//               (paymentData["payment_amount"] as num?)?.toDouble();
//           double installmentAmount =
//               (paymentData["installment_amount"] as num?)?.toDouble() ?? 0.0;

//           // احسب القيم التراكمية
//           if (paidAmount != null) {
//             runningTotalPaid += paidAmount;
//           }

//           Map<String, dynamic> installment = {
//             "month_number": (paymentData["month_number"] as num?)?.toInt() ?? 0,
//             "month_name": paymentData["month_name"] ?? "",
//             "installment_amount": installmentAmount,
//             "payment_amount": paidAmount,
//             "payment_status":
//                 paymentData["payment_status"] ??
//                 (paidAmount == null ? "غير مسدد" : "مسدد"),
//             "amount_paid": runningTotalPaid,
//             "remaining_amount": totalAmount - runningTotalPaid,
//             "due_amount":
//                 (paidAmount != null)
//                     ? installmentAmount - paidAmount
//                     : 0.0, // التعديل هنا
//             "payment_date": paymentData["payment_date"] ?? "",
//             "paymentAmountController": TextEditingController(
//               text: paidAmount != null ? paidAmount.toString() : "",
//             ),
//           };

//           fetchedInstallments.add(installment);
//         });

//         // إذا لم يكن هناك مدفوعات، أنشئ جدول الأقساط
//         if (fetchedInstallments.isEmpty) {
//           fetchedInstallments = _generateInstallments(
//             data["due_date"] ?? "",
//             advancePayment,
//             totalAmount,
//           );
//         }

//         setState(() {
//           installments = fetchedInstallments;
//           totalPaid = runningTotalPaid;
//           totalRemaining = totalAmount - runningTotalPaid;
//           totalDue = installments.fold(
//             0.0,
//             (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
//           );
//           carDetails["إجمالي المدفوع"] = totalPaid;
//           carDetails["إجمالي المتبقي"] = totalRemaining;
//           carDetails["إجمالي المستحق"] = totalDue;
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

//   List<Map<String, dynamic>> _generateInstallments(
//     String dueDate,
//     double advancePayment,
//     double totalAmount,
//   ) {
//     List<Map<String, dynamic>> installments = [];
//     DateTime? dueDateTime;

//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     int totalMonths = durationMonths.ceil();
//     double runningTotalPaid = advancePayment;

//     for (int i = 0; i < totalMonths; i++) {
//       DateTime currentDate = DateTime(
//         dueDateTime.year,
//         dueDateTime.month + i,
//         dueDateTime.day,
//       );

//       double installmentAmount = monthlyInstallment;
//       if (i == totalMonths - 1 && durationMonths % 1 != 0) {
//         installmentAmount = monthlyInstallment * (durationMonths % 1);
//       }

//       installments.add({
//         "month_number": i + 1,
//         "month_name": DateFormat("MM/yyyy").format(currentDate),
//         "installment_amount": installmentAmount,
//         "payment_amount": 0.0,
//         "payment_status": "غير مسدد",
//         "amount_paid": runningTotalPaid,
//         "remaining_amount": totalAmount - runningTotalPaid,
//         "due_amount": 0.0, // التعديل هنا
//         "payment_date": "",
//         "paymentAmountController": TextEditingController(text: ""),
//       });
//     }

//     return installments;
//   }

//   Future<void> _updatePayment(int index) async {
//     try {
//       var customerDoc = FirebaseFirestore.instance
//           .collection("installments")
//           .doc(widget.customerId);

//       Map<String, dynamic> installment = installments[index];
//       String paymentText = installment["paymentAmountController"]?.text ?? "";
//       double amountPaid =
//           paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//       setState(() {
//         installment["payment_status"] =
//             paymentText.isEmpty ? "غير مسدد" : "مسدد";
//         installment["payment_amount"] = amountPaid;

//         if (paymentText.isNotEmpty) {
//           double newTotalPaid = totalPaid + amountPaid;
//           installment["amount_paid"] = newTotalPaid;
//           installment["remaining_amount"] = totalRemaining - amountPaid;
//           installment["due_amount"] =
//               (installment["installment_amount"] as num).toDouble() -
//               amountPaid;
//         } else {
//           installment["amount_paid"] = 0.0;
//           installment["remaining_amount"] = 0.0;
//           installment["due_amount"] = 0.0;
//         }
//       });

//       await customerDoc
//           .collection("payments")
//           .doc("month_${installment["month_number"]}")
//           .set({
//             "month_number": installment["month_number"],
//             "month_name": installment["month_name"],
//             "installment_amount": installment["installment_amount"],
//             "payment_amount": paymentText.isEmpty ? null : amountPaid,
//             "payment_status": installment["payment_status"],
//             "amount_paid": installment["amount_paid"],
//             "remaining_amount": installment["remaining_amount"],
//             "due_amount": installment["due_amount"],
//             "payment_date": installment["payment_date"],
//           });

//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("✅ تم تحديث البيانات بنجاح!")),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
//     }
//   }

//   Future<void> _saveChanges() async {
//     if (isSaving) return;

//     setState(() => isSaving = true);

//     try {
//       final customerDoc = FirebaseFirestore.instance
//           .collection("installments")
//           .doc(widget.customerId);

//       // Generate Arabic date
//       final now = DateTime.now();
//       final arabicDate = DateFormat('yyyy-MM-dd – HH:mm', 'ar').format(now);
//       await FirebaseFirestore.instance
//           .collection("installments")
//           .doc(widget.customerId)
//           .update({
//             "last_update":
//                 "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}",
//           });

//       // Update main document
//       await customerDoc.update({
//         "total_paid": totalPaid,
//         "total_remaining": totalRemaining,
//         "total_due": totalDue,
//         "last_update": FieldValue.serverTimestamp(), // Auto timestamp
//         "last_update_readable": arabicDate, // Human-readable Arabic date
//       });
//       // تحديث الأقساط كالعادي
//       for (var installment in installments) {
//         String paymentText = installment["paymentAmountController"]?.text ?? "";
//         double paymentAmount =
//             paymentText.isEmpty ? 0.0 : (double.tryParse(paymentText) ?? 0.0);

//         await customerDoc
//             .collection("payments")
//             .doc("month_${installment["month_number"]}")
//             .set({
//               "month_number": installment["month_number"],
//               "month_name": installment["month_name"],
//               "installment_amount": installment["installment_amount"],
//               "payment_amount": paymentText.isEmpty ? null : paymentAmount,
//               "payment_status": paymentText.isEmpty ? "غير مسدد" : "مسدد",
//               "amount_paid": installment["amount_paid"],
//               "remaining_amount": installment["remaining_amount"],
//               "due_amount": installment["due_amount"],
//               "payment_date": installment["payment_date"],
//             });
//       }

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
//         installments[index]["payment_date"] = DateFormat(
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
//                   installments[index]["payment_date"] = formattedDate;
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
//                 "هل أنت متأكد من نقل هذه البيانات إلى الأقساط المنتهية؟ سيتم حذفها من القائمة الحالية.",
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
//           .collection("installments")
//           .doc(widget.customerId);
//       var mainDoc = await mainDocRef.get();

//       if (!mainDoc.exists) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
//         setState(() => isLoading = false);
//         return;
//       }

//       await FirebaseFirestore.instance
//           .collection("ex_installments")
//           .doc(widget.customerId)
//           .set({
//             ...mainDoc.data()!,
//             "transferred_at": FieldValue.serverTimestamp(),
//             "original_collection": "installments",
//           });

//       var paymentsQuery = await mainDocRef.collection("payments").get();
//       var batch = FirebaseFirestore.instance.batch();
//       for (var paymentDoc in paymentsQuery.docs) {
//         var newPaymentRef = FirebaseFirestore.instance
//             .collection("ex_installments")
//             .doc(widget.customerId)
//             .collection("payments")
//             .doc(paymentDoc.id);
//         batch.set(newPaymentRef, paymentDoc.data());
//       }
//       await batch.commit();

//       await _deleteCollection(mainDocRef.collection("payments"));
//       await mainDocRef.delete();

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")));
//       Navigator.pop(context);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
//       setState(() => isLoading = false);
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
//                       (context) => InstllmentShowDetails(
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
//               : LayoutBuilder(
//                 builder: (context, constraints) {
//                   return SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: ConstrainedBox(
//                       constraints: BoxConstraints(
//                         minWidth: constraints.maxWidth,
//                       ),
//                       child: SingleChildScrollView(
//                         scrollDirection: Axis.vertical,
//                         child: DataTable(
//                           columnSpacing: 20.0,
//                           dividerThickness: 1.5,
//                           headingRowColor: MaterialStateColor.resolveWith(
//                             (states) => Colors.grey.shade300,
//                           ),
//                           border: TableBorder.all(
//                             color: Colors.black54,
//                             width: 1.0,
//                           ),
//                           columns: const [
//                             DataColumn(
//                               label: Text(
//                                 "م",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "الشهر",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "مبلغ القسط",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "السداد",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "تاريخ السداد",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "المدفوع",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "المتبقي",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 "المستحق",
//                                 style: TextStyle(
//                                   fontSize: 20,
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ],
//                           rows:
//                               installments.map((installment) {
//                                 int index = installments.indexOf(installment);
//                                 return DataRow(
//                                   cells: [
//                                     DataCell(
//                                       Text(
//                                         installment["month_number"].toString(),
//                                         style: const TextStyle(
//                                           fontSize: 20,
//                                           color: Colors.black,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         installment["month_name"],
//                                         style: const TextStyle(
//                                           fontSize: 20,
//                                           color: Colors.black,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         installment["installment_amount"]
//                                             .toStringAsFixed(2),
//                                         style: const TextStyle(
//                                           fontSize: 20,
//                                           color: Colors.black,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       TextField(
//                                         controller:
//                                             installment["paymentAmountController"],
//                                         style: const TextStyle(
//                                           fontSize: 20,
//                                           color: Colors.black,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                         keyboardType: TextInputType.number,
//                                         textAlign: TextAlign.center,
//                                         inputFormatters: [
//                                           FilteringTextInputFormatter.allow(
//                                             RegExp(r'^\d+\.?\d{0,2}'),
//                                           ),
//                                         ],
//                                         onChanged: (value) {
//                                           bool isFieldEmpty = value.isEmpty;
//                                           double? newPayment =
//                                               isFieldEmpty
//                                                   ? null
//                                                   : (double.tryParse(value) ??
//                                                       0.0);
//                                           double oldPayment =
//                                               (installment["payment_amount"]
//                                                       as num?)
//                                                   ?.toDouble() ??
//                                               0.0;
//                                           double installmentAmount =
//                                               (installment["installment_amount"]
//                                                       as num)
//                                                   .toDouble();
//                                           double advancePayment =
//                                               (carDetails["المقدم"] as num)
//                                                   .toDouble();

//                                           setState(() {
//                                             installment["payment_amount"] =
//                                                 newPayment;
//                                             installment["payment_status"] =
//                                                 (newPayment != null)
//                                                     ? "مسدد"
//                                                     : "غير مسدد";

//                                             // احسب الفرق بين السداد الجديد والقديم
//                                             double difference =
//                                                 (newPayment ?? 0.0) -
//                                                 oldPayment;

//                                             // احسب المدفوعات التراكمية (بدءاً من المقدم)
//                                             double cumulativePaid =
//                                                 advancePayment;
//                                             int currentIndex = installments
//                                                 .indexOf(installment);

//                                             // احسب المدفوعات التراكمية حتى الشهر الحالي
//                                             for (
//                                               int i = 0;
//                                               i <= currentIndex;
//                                               i++
//                                             ) {
//                                               var inst = installments[i];
//                                               if (i == currentIndex) {
//                                                 cumulativePaid +=
//                                                     newPayment ?? 0.0;
//                                               } else {
//                                                 cumulativePaid +=
//                                                     (inst["payment_amount"]
//                                                             as num?)
//                                                         ?.toDouble() ??
//                                                     0.0;
//                                               }
//                                             }

//                                             // تحديث القيم للشهر الحالي
//                                             installment["amount_paid"] =
//                                                 cumulativePaid;
//                                             installment["remaining_amount"] =
//                                                 (carDetails["اجمالى المبلغ"]
//                                                         as num)
//                                                     .toDouble() -
//                                                 cumulativePaid;

//                                             // حساب المستحق فقط إذا كان هناك سداد (سواء 0 أو أكبر)
//                                             installment["due_amount"] =
//                                                 (newPayment != null)
//                                                     ? installmentAmount -
//                                                         newPayment
//                                                     : 0.0;

//                                             // تحديث القيم الإجمالية
//                                             totalPaid = cumulativePaid;
//                                             totalRemaining =
//                                                 (carDetails["اجمالى المبلغ"]
//                                                         as num)
//                                                     .toDouble() -
//                                                 totalPaid;

//                                             // احسب totalDue بناءً على الأقساط التي لها سداد (حتى لو كان صفراً)
//                                             totalDue = installments.fold(0.0, (
//                                               sum,
//                                               inst,
//                                             ) {
//                                               bool hasPayment =
//                                                   inst["payment_amount"] !=
//                                                   null;
//                                               return sum +
//                                                   (hasPayment
//                                                       ? (inst["due_amount"]
//                                                                   as num?)
//                                                               ?.toDouble() ??
//                                                           0.0
//                                                       : 0.0);
//                                             });

//                                             // تحديث القيم للشهور التالية
//                                             if (currentIndex <
//                                                 installments.length - 1) {
//                                               for (
//                                                 int i = currentIndex + 1;
//                                                 i < installments.length;
//                                                 i++
//                                               ) {
//                                                 var nextInst = installments[i];
//                                                 double nextPayment =
//                                                     (nextInst["payment_amount"]
//                                                             as num?)
//                                                         ?.toDouble() ??
//                                                     0.0;
//                                                 cumulativePaid += nextPayment;

//                                                 nextInst["amount_paid"] =
//                                                     cumulativePaid;
//                                                 nextInst["remaining_amount"] =
//                                                     (carDetails["اجمالى المبلغ"]
//                                                             as num)
//                                                         .toDouble() -
//                                                     cumulativePaid;
//                                               }
//                                             }
//                                           });
//                                         },
//                                         decoration: InputDecoration(
//                                           border: InputBorder.none,
//                                           hintText:
//                                               installment["payment_status"] ==
//                                                       "غير مسدد"
//                                                   ? "غير مسدد"
//                                                   : "0",
//                                           hintStyle: TextStyle(
//                                             fontSize: 20,
//                                             fontWeight: FontWeight.bold,
//                                             color:
//                                                 installment["payment_status"] ==
//                                                         "غير مسدد"
//                                                     ? Colors.red
//                                                     : Colors.grey,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: TextField(
//                                               controller: TextEditingController(
//                                                 text:
//                                                     installments[index]["payment_date"] ??
//                                                     "",
//                                               ),
//                                               style: const TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               enabled: false,
//                                               decoration: const InputDecoration(
//                                                 border: InputBorder.none,
//                                                 hintText: "أدخل تاريخ السداد",
//                                               ),
//                                             ),
//                                           ),
//                                           IconButton(
//                                             icon: const Icon(
//                                               Icons.calendar_today,
//                                             ),
//                                             onPressed:
//                                                 () =>
//                                                     _selectDate(context, index),
//                                           ),
//                                           IconButton(
//                                             icon: const Icon(Icons.edit),
//                                             onPressed:
//                                                 () =>
//                                                     _showManualDateInputDialog(
//                                                       context,
//                                                       index,
//                                                     ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         (carDetails["المقدم"] +
//                                                 installments
//                                                     .sublist(0, index + 1)
//                                                     .fold(
//                                                       0.0,
//                                                       (sum, inst) =>
//                                                           sum +
//                                                           (inst["payment_amount"] ??
//                                                               0.0),
//                                                     ))
//                                             .toStringAsFixed(2),
//                                         style: TextStyle(
//                                           fontSize: 20,
//                                           fontWeight: FontWeight.bold,
//                                           color:
//                                               installment["payment_status"] ==
//                                                       "غير مسدد"
//                                                   ? Colors.grey
//                                                   : Colors.black,
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         installment["remaining_amount"]
//                                             .toStringAsFixed(2),
//                                         style: TextStyle(
//                                           fontSize: 20,
//                                           fontWeight: FontWeight.bold,
//                                           color:
//                                               installment["payment_status"] ==
//                                                       "غير مسدد"
//                                                   ? Colors.grey
//                                                   : Colors.black,
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         installment["due_amount"]
//                                             .toStringAsFixed(2),
//                                         style: TextStyle(
//                                           fontSize: 20,
//                                           fontWeight: FontWeight.bold,
//                                           color: () {
//                                             if (installment["payment_amount"] ==
//                                                 null)
//                                               return Colors
//                                                   .grey; // لا يوجد سداد
//                                             double dueAmount =
//                                                 installment["due_amount"] ?? 0;
//                                             if (dueAmount > 0)
//                                               return Colors.red;
//                                             if (dueAmount == 0)
//                                               return Colors.black;
//                                             return Colors.green;
//                                           }(),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 );
//                               }).toList(),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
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
//             heroTag: 'نقل الى الاقساط المنتهية',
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
import 'package:su_hesapey25/screens.dart/instllment_Show_details.dart';

class InstallmentDetailsScreen extends StatefulWidget {
  final String customerId;

  const InstallmentDetailsScreen({super.key, required this.customerId});

  @override
  _InstallmentDetailsScreenState createState() =>
      _InstallmentDetailsScreenState();
}

class _InstallmentDetailsScreenState extends State<InstallmentDetailsScreen> {
  String customerName = "تحميل...";
  double durationMonths = 0;
  double monthlyInstallment = 0.0;
  double totalPaid = 0.0;
  double totalRemaining = 0.0;
  double totalDue = 0.0;
  double netPromissoryNote = 0.0;
  double advancePayment = 0.0;
  List<Map<String, dynamic>> installments = [];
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
              .collection("installments")
              .doc(widget.customerId)
              .get();

      if (docSnapshot.exists) {
        var data = docSnapshot.data()!;

        setState(() {
          customerName = data["customer_name"] ?? "غير متوفر";
          durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
          monthlyInstallment =
              (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;
          advancePayment = (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
          netPromissoryNote =
              (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;

          // القيم الأولية
          totalPaid = advancePayment;
          totalRemaining = netPromissoryNote - advancePayment;
          totalDue = 0.0;

          carDetails = {
            "customer_name": customerName,
            "نوع السيارة": data["car_type"] ?? "-",
            "الموديل": data["model"] ?? "-",
            "المواصفات": data["specifications"] ?? "-",
            "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
            "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
            "اجمالى المبلغ": (data["total_amount"] as num?)?.toDouble() ?? 0.0,
            "المالك": data["owner"] ?? "-",
            "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
            "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
            "تاريخ الاستحقاق": data["due_date"] ?? "-",
            "مبلغ الكمبيالة":
                (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
            "المقدم": advancePayment,
            "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
            "صافي الكمبيالة": netPromissoryNote,
            "القسط الشهرى": monthlyInstallment,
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
                .collection("installments")
                .doc(widget.customerId)
                .collection("payments")
                .orderBy("month_number")
                .get();

        List<Map<String, dynamic>> fetchedInstallments = [];
        double runningTotalPaid = advancePayment;

        if (paymentsSnapshot.docs.isNotEmpty) {
          paymentsSnapshot.docs.asMap().forEach((index, doc) {
            var paymentData = doc.data();
            double? paidAmount =
                (paymentData["payment_amount"] as num?)?.toDouble();
            double installmentAmount =
                (paymentData["installment_amount"] as num?)?.toDouble() ?? 0.0;

            if (paidAmount != null) {
              runningTotalPaid += paidAmount;
            }

            Map<String, dynamic> installment = {
              "month_number":
                  (paymentData["month_number"] as num?)?.toInt() ?? 0,
              "month_name": paymentData["month_name"] ?? "",
              "installment_amount": installmentAmount,
              "payment_amount": paidAmount,
              "payment_status":
                  paymentData["payment_status"] ??
                  (paidAmount == null ? "غير مسدد" : "مسدد"),
              "amount_paid": runningTotalPaid,
              "remaining_amount": netPromissoryNote - runningTotalPaid,
              "due_amount":
                  (paidAmount != null) ? installmentAmount - paidAmount : 0.0,
              "payment_date": paymentData["payment_date"] ?? "",
              "paymentAmountController": TextEditingController(
                text:
                    paidAmount != null
                        ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
                        : "",
              ),
            };

            fetchedInstallments.add(installment);
          });
        } else {
          fetchedInstallments = _generateInstallments(
            data["due_date"] ?? "",
            advancePayment,
            netPromissoryNote,
          );
        }

        setState(() {
          installments = fetchedInstallments;
          totalPaid = runningTotalPaid;
          totalRemaining = netPromissoryNote - runningTotalPaid;
          totalDue = installments.fold(
            0.0,
            (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
          );
          carDetails["إجمالي المدفوع"] = totalPaid;
          carDetails["إجمالي المتبقي"] = totalRemaining;
          carDetails["إجمالي المستحق"] = totalDue;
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

  // List<Map<String, dynamic>> _generateInstallments(
  //   String dueDate,
  //   double advancePayment,
  //   double totalAmount,
  // ) {
  //   List<Map<String, dynamic>> installments = [];
  //   DateTime? dueDateTime;

  //   try {
  //     dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
  //   } catch (e) {
  //     dueDateTime = DateTime.now();
  //   }

  //   int totalMonths = durationMonths.ceil();
  //   double runningTotalPaid = advancePayment;

  //   for (int i = 0; i < totalMonths; i++) {
  //     DateTime currentDate = DateTime(
  //       dueDateTime.year,
  //       dueDateTime.month + i,
  //       dueDateTime.day,
  //     );

  //     double installmentAmount = monthlyInstallment;
  //     if (i == totalMonths - 1 && durationMonths % 1 != 0) {
  //       installmentAmount = monthlyInstallment * (durationMonths % 1);
  //     }

  //     installments.add({
  //       "month_number": i + 1,
  //       "month_name": DateFormat("MM/yyyy").format(currentDate),
  //       "installment_amount": installmentAmount,
  //       "payment_amount": null,
  //       "payment_status": "غير مسدد",
  //       "amount_paid": runningTotalPaid,
  //       "remaining_amount": totalAmount - runningTotalPaid,
  //       "due_amount": 0.0,
  //       "payment_date": "",
  //       "paymentAmountController": TextEditingController(text: ""),
  //     });
  //   }

  //   return installments;
  // }
  // List<Map<String, dynamic>> _generateInstallments(
  //   String dueDate,
  //   double advancePayment,
  //   double totalAmount,
  // ) {
  //   List<Map<String, dynamic>> installments = [];
  //   DateTime? dueDateTime;

  //   try {
  //     dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
  //   } catch (e) {
  //     dueDateTime = DateTime.now();
  //   }

  //   int totalMonths = durationMonths.ceil();
  //   double runningTotalPaid = advancePayment;

  //   // نبدأ من الشهر الأول بعد تاريخ الاستحقاق
  //   DateTime lastDate = DateTime(
  //     dueDateTime.year,
  //     dueDateTime.month,
  //     dueDateTime.day,
  //   );

  //   for (int i = 0; i < totalMonths; i++) {
  //     // معالجة نهاية السنة - الجزء الأول
  //     int year = lastDate.year;
  //     int month = lastDate.month + 1; // نضيف شهر واحد في كل مرة

  //     // تصحيح حساب الشهر عند تجاوز الشهر 12
  //     if (month > 12) {
  //       year += 1;
  //       month -= 12;
  //     }

  //     // إضافة تسلسل زمني صارم - الجزء الثاني
  //     DateTime nextDate = DateTime(
  //       year,
  //       month,
  //       lastDate.day <= 28
  //           ? lastDate.day
  //           : 28, // تجنب مشاكل الأشهر التي لها أيام أقل
  //     );
  //     lastDate = nextDate;

  //     double installmentAmount = monthlyInstallment;
  //     if (i == totalMonths - 1 && durationMonths % 1 != 0) {
  //       installmentAmount = monthlyInstallment * (durationMonths % 1);
  //     }

  //     // تحسين عرض التواريخ - الجزء الثالث
  //     String formattedMonth = DateFormat('MM/yyyy').format(nextDate);

  //     // التحقق من عدم تكرار الشهر
  //     bool isDuplicate = installments.any(
  //       (inst) => inst["month_name"] == formattedMonth,
  //     );

  //     if (!isDuplicate) {
  //       installments.add({
  //         "month_number": i + 1,
  //         "month_name": formattedMonth,
  //         "installment_amount": installmentAmount,
  //         "payment_amount": null,
  //         "payment_status": "غير مسدد",
  //         "amount_paid": runningTotalPaid,
  //         "remaining_amount": totalAmount - runningTotalPaid,
  //         "due_amount": 0.0,
  //         "payment_date": "",
  //         "paymentAmountController": TextEditingController(text: ""),
  //       });
  //     }
  //   }

  //   return installments;
  // }
  List<Map<String, dynamic>> _generateInstallments(
    String dueDate,
    double advancePayment,
    double totalAmount,
  ) {
    List<Map<String, dynamic>> installments = [];
    DateTime? dueDateTime;

    try {
      dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
    } catch (e) {
      dueDateTime = DateTime.now();
    }

    int totalMonths = durationMonths.floor(); // عدد الأشهر الكاملة
    double fractionalMonth =
        durationMonths - totalMonths; // الجزء الكسري من الشهر

    // نبدأ من الشهر الأول بعد تاريخ الاستحقاق
    DateTime lastDate = DateTime(
      dueDateTime.year,
      dueDateTime.month,
      dueDateTime.day,
    );

    for (int i = 0; i < totalMonths; i++) {
      // حساب التاريخ للشهر الحالي
      int year = lastDate.year;
      int month = lastDate.month + 1;

      if (month > 12) {
        year += 1;
        month -= 12;
      }

      DateTime nextDate = DateTime(
        year,
        month,
        lastDate.day <= 28 ? lastDate.day : 28,
      );
      lastDate = nextDate;

      String formattedMonth = DateFormat('MM/yyyy').format(nextDate);

      installments.add({
        "month_number": i + 1,
        "month_name": formattedMonth,
        "installment_amount": monthlyInstallment,
        "payment_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": advancePayment,
        "remaining_amount": totalAmount - advancePayment,
        "due_amount": 0.0,
        "payment_date": "",
        "paymentAmountController": TextEditingController(text: ""),
      });
    }

    // إضافة الشهر الأخير إذا كان هناك جزء كسري
    if (fractionalMonth > 0) {
      // حساب مبلغ القسط للشهر الأخير مع التقريب
      double lastInstallmentAmount = monthlyInstallment * fractionalMonth;

      // التقريب حسب القاعدة المطلوبة
      if (lastInstallmentAmount - lastInstallmentAmount.floor() >= 0.5) {
        lastInstallmentAmount = lastInstallmentAmount.ceilToDouble();
      } else {
        lastInstallmentAmount = lastInstallmentAmount.floorToDouble();
      }

      // حساب التاريخ للشهر الأخير
      int year = lastDate.year;
      int month = lastDate.month + 1;

      if (month > 12) {
        year += 1;
        month -= 12;
      }

      DateTime nextDate = DateTime(
        year,
        month,
        lastDate.day <= 28 ? lastDate.day : 28,
      );

      String formattedMonth = DateFormat('MM/yyyy').format(nextDate);

      installments.add({
        "month_number": totalMonths + 1,
        "month_name": formattedMonth,
        "installment_amount": lastInstallmentAmount,
        "payment_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": advancePayment,
        "remaining_amount": totalAmount - advancePayment,
        "due_amount": 0.0,
        "payment_date": "",
        "paymentAmountController": TextEditingController(text: ""),
      });
    }

    return installments;
  }

  Future<void> _updatePayment(int index) async {
    try {
      var installment = installments[index];
      String paymentText = installment["paymentAmountController"]?.text ?? "";
      String numericValue = paymentText.replaceAll(',', '').replaceAll('٬', '');
      double amountPaid =
          paymentText.isEmpty ? 0.0 : (double.tryParse(numericValue) ?? 0.0);

      // حساب المدفوعات التراكمية
      double newTotalPaid = advancePayment;
      for (int i = 0; i < installments.length; i++) {
        if (i == index) {
          newTotalPaid += amountPaid;
        } else {
          newTotalPaid +=
              (installments[i]["payment_amount"] as num?)?.toDouble() ?? 0.0;
        }
      }

      setState(() {
        installment["payment_status"] =
            paymentText.isEmpty ? "غير مسدد" : "مسدد";
        installment["payment_amount"] = paymentText.isEmpty ? null : amountPaid;
        installment["amount_paid"] = newTotalPaid;
        installment["remaining_amount"] = netPromissoryNote - newTotalPaid;
        installment["due_amount"] =
            paymentText.isEmpty
                ? 0.0
                : (installment["installment_amount"] - amountPaid);

        totalPaid = newTotalPaid;
        totalRemaining = netPromissoryNote - newTotalPaid;
        totalDue = installments.fold(0.0, (sum, inst) {
          return sum + (inst["due_amount"] ?? 0.0);
        });

        carDetails["إجمالي المدفوع"] = totalPaid;
        carDetails["إجمالي المتبقي"] = totalRemaining;
        carDetails["إجمالي المستحق"] = totalDue;
      });

      await FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId)
          .collection("payments")
          .doc("month_${installment["month_number"]}")
          .set({
            "month_number": installment["month_number"],
            "month_name": installment["month_name"],
            "installment_amount": installment["installment_amount"],
            "payment_amount": installment["payment_amount"],
            "payment_status": installment["payment_status"],
            "amount_paid": installment["amount_paid"],
            "remaining_amount": installment["remaining_amount"],
            "due_amount": installment["due_amount"],
            "payment_date": installment["payment_date"],
          });

      await FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId)
          .update({"total_paid": totalPaid, "total_remaining": totalRemaining});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ تم تحديث البيانات بنجاح!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
    }
  }

  Future<void> _saveChanges() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final customerDoc = FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId);

      // تحديث المستند الرئيسي
      await customerDoc.update({
        "total_paid": totalPaid,
        "total_remaining": totalRemaining,
        "total_due": totalDue,
        "last_update": FieldValue.serverTimestamp(),
      });

      // تحديث الأقساط
      for (var installment in installments) {
        String paymentText = installment["paymentAmountController"]?.text ?? "";
        String numericValue = paymentText
            .replaceAll(',', '')
            .replaceAll('٬', '');
        double paymentAmount =
            paymentText.isEmpty ? 0.0 : (double.tryParse(numericValue) ?? 0.0);

        await customerDoc
            .collection("payments")
            .doc("month_${installment["month_number"]}")
            .set({
              "month_number": installment["month_number"],
              "month_name": installment["month_name"],
              "installment_amount": installment["installment_amount"],
              "payment_amount": paymentText.isEmpty ? null : paymentAmount,
              "payment_status": installment["payment_status"],
              "amount_paid": installment["amount_paid"],
              "remaining_amount": installment["remaining_amount"],
              "due_amount": installment["due_amount"],
              "payment_date": installment["payment_date"],
            });
      }

      setState(() {
        isSaving = false;
        showSuccessDialog = true;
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

  // باقي الدوال (selectDate, showManualDateInputDialog, moveToExpiredInstallments, etc.)
  // تبقى كما هي بدون تغيير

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
                      (context) => InstllmentShowDetails(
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
              : LayoutBuilder(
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
                                "مبلغ القسط",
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
                              installments.map((installment) {
                                int index = installments.indexOf(installment);
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        installment["month_number"].toString(),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        installment["month_name"],
                                        style: const TextStyle(
                                          fontSize: 20,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    // DataCell(
                                    //   Text(
                                    //     installment["installment_amount"]
                                    //         .toStringAsFixed(2),
                                    //     style: const TextStyle(
                                    //       fontSize: 20,
                                    //       color: Colors.black,
                                    //       fontWeight: FontWeight.bold,
                                    //     ),
                                    //   ),
                                    // ),
                                    DataCell(
                                      Center(
                                        child: Text(
                                          NumberFormat('#,###', 'ar').format(
                                            (installment["installment_amount"] ??
                                                    0.0)
                                                .toInt(),
                                          ),
                                          style: const TextStyle(
                                            fontSize: 20,
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      TextField(
                                        controller:
                                            installment["paymentAmountController"],
                                        style: const TextStyle(
                                          fontSize: 20,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        keyboardType: TextInputType.number,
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
                                              if (text.isEmpty) return newValue;

                                              final cursorPosition =
                                                  newValue
                                                      .selection
                                                      .base
                                                      .offset;
                                              final number =
                                                  double.tryParse(text) ?? 0;
                                              final formatted = NumberFormat(
                                                '#,###',
                                                'ar',
                                              ).format(number.toInt());

                                              int newCursorPosition =
                                                  cursorPosition +
                                                  (formatted.length -
                                                      newValue.text.length);
                                              newCursorPosition =
                                                  newCursorPosition.clamp(
                                                    0,
                                                    formatted.length,
                                                  );

                                              return newValue.copyWith(
                                                text: formatted,
                                                selection:
                                                    TextSelection.collapsed(
                                                      offset: newCursorPosition,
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
                                          double? newPayment =
                                              value.isEmpty
                                                  ? null
                                                  : (double.tryParse(
                                                        numericValue,
                                                      ) ??
                                                      0.0);

                                          setState(() {
                                            installment["payment_amount"] =
                                                newPayment;
                                            installment["payment_status"] =
                                                (newPayment != null)
                                                    ? "مسدد"
                                                    : "غير مسدد";

                                            // حساب المدفوعات التراكمية
                                            double cumulativePaid =
                                                advancePayment;
                                            for (var inst in installments) {
                                              cumulativePaid +=
                                                  (inst["payment_amount"]
                                                          as num?)
                                                      ?.toDouble() ??
                                                  0.0;
                                            }

                                            installment["amount_paid"] =
                                                cumulativePaid;
                                            installment["remaining_amount"] =
                                                netPromissoryNote -
                                                cumulativePaid;
                                            installment["due_amount"] =
                                                (newPayment != null)
                                                    ? (installment["installment_amount"] -
                                                        newPayment)
                                                    : 0.0;

                                            totalPaid = cumulativePaid;
                                            totalRemaining =
                                                netPromissoryNote - totalPaid;
                                            totalDue = installments.fold(
                                              0.0,
                                              (sum, inst) =>
                                                  sum +
                                                  (inst["due_amount"] ?? 0.0),
                                            );

                                            carDetails["إجمالي المدفوع"] =
                                                totalPaid;
                                            carDetails["إجمالي المتبقي"] =
                                                totalRemaining;
                                            carDetails["إجمالي المستحق"] =
                                                totalDue;
                                          });
                                        },
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          hintText:
                                              installment["payment_status"] ==
                                                      "غير مسدد"
                                                  ? "غير مسدد"
                                                  : "0",
                                          hintStyle: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                installment["payment_status"] ==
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
                                              controller: TextEditingController(
                                                text:
                                                    installments[index]["payment_date"] ??
                                                    "",
                                              ),
                                              style: const TextStyle(
                                                fontSize: 20,
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              enabled: false,
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                hintText: "أدخل تاريخ السداد",
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.calendar_today,
                                            ),
                                            onPressed:
                                                () =>
                                                    _selectDate(context, index),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.edit),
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
                                    DataCell(
                                      Text(
                                        NumberFormat('#,###', 'ar').format(
                                          (installment["amount_paid"] ?? 0.0)
                                              .toInt(),
                                        ),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              installment["payment_status"] ==
                                                      "غير مسدد"
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        NumberFormat('#,###', 'ar').format(
                                          (installment["remaining_amount"] ??
                                                  0.0)
                                              .toInt(),
                                        ),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              installment["payment_status"] ==
                                                      "غير مسدد"
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        NumberFormat('#,###', 'ar').format(
                                          (installment["due_amount"] ?? 0.0)
                                              .toInt(),
                                        ),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: () {
                                            if (installment["payment_amount"] ==
                                                null)
                                              return Colors.grey;
                                            double dueAmount =
                                                installment["due_amount"] ?? 0;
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
            heroTag: 'نقل الى الاقساط المنتهية',
            child: const Icon(Icons.swap_horiz),
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }

  // باقي الدوال المساعدة
  Future<void> _selectDate(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        installments[index]["payment_date"] = DateFormat(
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
                  installments[index]["payment_date"] = formattedDate;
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
                "هل أنت متأكد من نقل هذه البيانات إلى الأقساط المنتهية؟ سيتم حذفها من القائمة الحالية.",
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
          .collection("installments")
          .doc(widget.customerId);
      var mainDoc = await mainDocRef.get();

      if (!mainDoc.exists) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
        setState(() => isLoading = false);
        return;
      }

      await FirebaseFirestore.instance
          .collection("ex_installments")
          .doc(widget.customerId)
          .set({
            ...mainDoc.data()!,
            "transferred_at": FieldValue.serverTimestamp(),
            "original_collection": "installments",
          });

      var paymentsQuery = await mainDocRef.collection("payments").get();
      var batch = FirebaseFirestore.instance.batch();
      for (var paymentDoc in paymentsQuery.docs) {
        var newPaymentRef = FirebaseFirestore.instance
            .collection("ex_installments")
            .doc(widget.customerId)
            .collection("payments")
            .doc(paymentDoc.id);
        batch.set(newPaymentRef, paymentDoc.data());
      }
      await batch.commit();

      await _deleteCollection(mainDocRef.collection("payments"));
      await mainDocRef.delete();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
      setState(() => isLoading = false);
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
