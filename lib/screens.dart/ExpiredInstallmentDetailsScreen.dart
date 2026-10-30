// 😀😀😀😀😀

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/expired_instllment_Show_details..dart';
import 'package:url_launcher/url_launcher.dart';

class Expiredinstallmentdetailsscreen extends StatefulWidget {
  final String customerId;

  const Expiredinstallmentdetailsscreen({super.key, required this.customerId});

  @override
  _InstallmentDetailsScreenState createState() =>
      _InstallmentDetailsScreenState();
}

class _InstallmentDetailsScreenState
    extends State<Expiredinstallmentdetailsscreen> {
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
  bool isDeleteMode = false;
  List<int> selectedInstallmentsForDeletion = [];
  bool isDeleting = false;

  // ✅ خريطة تحفظ controllers ملاحظات السداد حسب رقم الشهر
  Map<int, TextEditingController> noteControllers = {};

  @override
  void initState() {
    super.initState();
    _fetchCustomerData();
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
        selectedInstallmentsForDeletion.clear();
      }
    });
  }

  void _toggleInstallmentSelection(int monthNumber) {
    setState(() {
      if (selectedInstallmentsForDeletion.contains(monthNumber)) {
        selectedInstallmentsForDeletion.remove(monthNumber);
      } else {
        selectedInstallmentsForDeletion.add(monthNumber);
      }
    });
  }

  Future<void> _deleteSelectedInstallments() async {
    if (selectedInstallmentsForDeletion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ لم يتم تحديد أي أقساط للحذف")),
      );
      return;
    }

    final int countToDelete = selectedInstallmentsForDeletion.length;

    bool confirm = await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("تأكيد الحذف"),
            content: Text(
              "هل أنت متأكد من حذف $countToDelete قسط/أقساط؟\n"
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
      List<Map<String, dynamic>> updatedInstallments =
          installments
              .where(
                (installment) =>
                    !selectedInstallmentsForDeletion.contains(
                      installment["month_number"],
                    ),
              )
              .toList();

      // إعادة ترقيم الأقساط المتبقية + تحديث controllers الملاحظات
      Map<int, TextEditingController> newNoteControllers = {};
      for (int i = 0; i < updatedInstallments.length; i++) {
        int oldMonthNumber = updatedInstallments[i]["month_number"];
        updatedInstallments[i]["month_number"] = i + 1;

        if (noteControllers.containsKey(oldMonthNumber)) {
          newNoteControllers[i + 1] = noteControllers[oldMonthNumber]!;
        }
      }
      noteControllers = newNoteControllers;

      double newDurationMonths = updatedInstallments.length.toDouble();

      setState(() {
        installments = updatedInstallments;
        durationMonths = newDurationMonths;
        _updateAllCalculations();
        carDetails["المدة بالاشهر"] = newDurationMonths;
        carDetails["المدة بالسنوات"] = (newDurationMonths / 12).toStringAsFixed(
          2,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ تم حذف $countToDelete قسط/أقساط بنجاح")),
      );

      setState(() {
        selectedInstallmentsForDeletion.clear();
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

  Future<void> _fetchCustomerData() async {
    try {
      setState(() => isLoading = true);

      var docSnapshot =
          await FirebaseFirestore.instance
              .collection("ex_installments")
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
        });

        List<Map<String, dynamic>> cars = [];
        if (data["cars"] != null) {
          cars = List<Map<String, dynamic>>.from(data["cars"]);
        } else {
          cars.add({
            'type': data["car_type"] ?? "-",
            'model': data["model"] ?? "-",
            'specifications': data["specifications"] ?? "-",
            'owner': data["owner"] ?? "-",
            'quantity': (data["quantity"] as num?)?.toInt() ?? 0,
            'price': (data["car_price"] as num?)?.toDouble() ?? 0.0,
            'total': (data["total_amount"] as num?)?.toDouble() ?? 0.0,
          });
        }

        Map<String, dynamic> updatedCarDetails = {
          "customer_name": customerName,
          "cars": cars,
          "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
          "تاريخ الكمبيالة": data["promissory_note_date"]?.toString() ?? "-",
          "تاريخ الاستحقاق": data["due_date"]?.toString() ?? "-",
          "مبلغ الكمبيالة":
              (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
          "المقدم": advancePayment,
          "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
          "صافي الكمبيالة": netPromissoryNote,
          "القسط الشهرى": monthlyInstallment,
          "المدة بالاشهر": durationMonths,
          "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
          "إجمالي المدفوع": advancePayment,
          "إجمالي المتبقي": netPromissoryNote - advancePayment,
          "إجمالي المستحق": 0.0,
          "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
          "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
          "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
          "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
          "الملاحظات": data["notes"] ?? "-",
          "إجمالي السيارات": data["total_cars_amount"],
          "phone_number": data["phone_number"] ?? "",
          "رقم الجوال": data["phone_number"] ?? "", // ✅ احت
          "guarantor_name": data["guarantor_name"] ?? "",
          "guarantor_registry": data["guarantor_registry"] ?? "",
          "guarantor_phone": data["guarantor_phone"] ?? "",
          "bond_date": data["bond_date"] ?? "",
          "bond_expiry_date": data["bond_expiry_date"] ?? "",
        };

        var paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection("ex_installments")
                .doc(widget.customerId)
                .collection("payments")
                .orderBy("month_number")
                .get();

        List<Map<String, dynamic>> fetchedInstallments = [];
        double runningTotalPaid = advancePayment;

        // ✅ تصفير الـ controllers القديمة
        for (var controller in noteControllers.values) {
          controller.dispose();
        }
        noteControllers.clear();

        if (paymentsSnapshot.docs.isNotEmpty) {
          for (var doc in paymentsSnapshot.docs) {
            var paymentData = doc.data();
            double? paidAmount =
                (paymentData["payment_amount"] as num?)?.toDouble();
            double installmentAmount =
                (paymentData["installment_amount"] as num?)?.toDouble() ?? 0.0;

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

            fetchedInstallments.add({
              "month_number": paymentData["month_number"],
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
              "payment_date": paymentData["payment_date"]?.toString() ?? "",
              "payment_note": paymentData["payment_note"] ?? "",
              "paymentAmountController": TextEditingController(
                text:
                    paidAmount != null
                        ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
                        : "",
              ),
            });
          }
        } else {
          fetchedInstallments = _generateInstallments(
            data["due_date"]?.toString() ?? "",
            advancePayment,
            netPromissoryNote,
          );
        }

        setState(() {
          carDetails = updatedCarDetails;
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
        print('المستند غير موجود');
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("❌ خطأ أثناء جلب البيانات: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("حدث خطأ أثناء جلب البيانات: ${e.toString()}")),
      );
    }
  }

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

    DateTime currentDate = DateTime(dueDateTime.year, dueDateTime.month, 1);

    int totalMonths = durationMonths.floor();
    double fractionalMonth = durationMonths - totalMonths;

    for (int i = 0; i < totalMonths; i++) {
      DateTime installmentDate = DateTime(
        currentDate.year,
        currentDate.month + i,
        1,
      );

      if (installmentDate.month > 12) {
        installmentDate = DateTime(
          installmentDate.year + 1,
          installmentDate.month - 12,
          1,
        );
      }

      final monthNum = i + 1;
      noteControllers.putIfAbsent(monthNum, () => TextEditingController());

      installments.add({
        "month_number": monthNum,
        "month_name": DateFormat('MM/yyyy').format(installmentDate),
        "installment_amount": monthlyInstallment,
        "payment_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": advancePayment,
        "remaining_amount": totalAmount - advancePayment,
        "due_amount": 0.0,
        "payment_date": "",
        "payment_note": "",
        "paymentAmountController": TextEditingController(text: ""),
      });
    }

    if (fractionalMonth > 0) {
      double lastInstallmentAmount = monthlyInstallment * fractionalMonth;
      lastInstallmentAmount =
          lastInstallmentAmount - lastInstallmentAmount.floor() >= 0.5
              ? lastInstallmentAmount.ceilToDouble()
              : lastInstallmentAmount.floorToDouble();

      DateTime lastInstallmentDate = DateTime(
        currentDate.year,
        currentDate.month + totalMonths,
        1,
      );

      if (lastInstallmentDate.month > 12) {
        lastInstallmentDate = DateTime(
          lastInstallmentDate.year + 1,
          lastInstallmentDate.month - 12,
          1,
        );
      }

      final monthNum = totalMonths + 1;
      noteControllers.putIfAbsent(monthNum, () => TextEditingController());

      installments.add({
        "month_number": monthNum,
        "month_name": DateFormat('MM/yyyy').format(lastInstallmentDate),
        "installment_amount": lastInstallmentAmount,
        "payment_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": advancePayment,
        "remaining_amount": totalAmount - advancePayment,
        "due_amount": 0.0,
        "payment_date": "",
        "payment_note": "",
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

      setState(() {
        installment["payment_amount"] = paymentText.isEmpty ? null : amountPaid;
        installment["payment_status"] =
            paymentText.isEmpty ? "غير مسدد" : "مسدد";
      });

      _updateCalculations();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: $e")));
    }
  }

  void _updateCalculations() {
    double runningTotalPaid = advancePayment;

    for (var installment in installments) {
      if (installment["payment_amount"] != null) {
        runningTotalPaid += installment["payment_amount"];
      }

      installment["amount_paid"] = runningTotalPaid;
      installment["remaining_amount"] = netPromissoryNote - runningTotalPaid;
      installment["due_amount"] =
          installment["payment_amount"] != null
              ? (installment["installment_amount"] -
                  installment["payment_amount"])
              : 0.0;
    }

    totalPaid = runningTotalPaid;
    totalRemaining = netPromissoryNote - totalPaid;
    totalDue = installments.fold(
      0.0,
      (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
    );

    carDetails["إجمالي المدفوع"] = totalPaid;
    carDetails["إجمالي المتبقي"] = totalRemaining;
    carDetails["إجمالي المستحق"] = totalDue;
  }

  // Future<void> _saveChanges() async {
  //   if (isSaving) return;
  //   setState(() => isSaving = true);

  //   try {
  //     final customerDoc = FirebaseFirestore.instance
  //         .collection("ex_installments")
  //         .doc(widget.customerId);

  //     await customerDoc.update({
  //       "monthly_installment": monthlyInstallment,
  //       "duration_months": durationMonths,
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

  //     if (installments.isNotEmpty) {
  //       var addBatch = FirebaseFirestore.instance.batch();
  //       for (var installment in installments) {
  //         var paymentRef = customerDoc
  //             .collection("payments")
  //             .doc("month_${installment["month_number"]}");

  //         // ✅ الحصول على نص الملاحظة من الـ controller
  //         final monthNum = (installment["month_number"] as num?)?.toInt() ?? 0;
  //         final noteText =
  //             noteControllers[monthNum]?.text ??
  //             (installment["payment_note"] ?? "");

  //         addBatch.set(paymentRef, {
  //           "month_number": installment["month_number"],
  //           "month_name": installment["month_name"],
  //           "installment_amount": installment["installment_amount"],
  //           "payment_amount": installment["payment_amount"],
  //           "payment_status": installment["payment_status"],
  //           "amount_paid": installment["amount_paid"],
  //           "remaining_amount": installment["remaining_amount"],
  //           "due_amount": installment["due_amount"],
  //           "payment_date": installment["payment_date"],
  //           "payment_note": noteText, // ✅ حفظ ملاحظة السداد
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
          .collection("ex_installments")
          .doc(widget.customerId);

      await customerDoc.update({
        "monthly_installment": monthlyInstallment,
        "duration_months": durationMonths,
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

      if (installments.isNotEmpty) {
        var addBatch = FirebaseFirestore.instance.batch();
        for (var installment in installments) {
          var paymentRef = customerDoc
              .collection("payments")
              .doc("month_${installment["month_number"]}");

          final monthNum = (installment["month_number"] as num?)?.toInt() ?? 0;
          final noteText =
              noteControllers[monthNum]?.text ??
              (installment["payment_note"] ?? "");

          addBatch.set(paymentRef, {
            "month_number": installment["month_number"],
            "month_name": installment["month_name"],
            "installment_amount": installment["installment_amount"],
            "payment_amount": installment["payment_amount"],
            "payment_status": installment["payment_status"],
            "amount_paid": installment["amount_paid"],
            "remaining_amount": installment["remaining_amount"],
            "due_amount": installment["due_amount"],
            "payment_date": installment["payment_date"],
            "payment_note": noteText,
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
                .collection("ex_installments") // ← كوليكشن الأقساط المنتهية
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
          'عزيزى العميل ..... تم تحديث سداد الاقساط الخاص بكم ؛ يمكنكم مراجعة ذلك الرابط للتاكد:\n'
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

  Future<void> _showEditInstallmentDialog(
    BuildContext context,
    int index,
  ) async {
    final installment = installments[index];
    final controller = TextEditingController(
      text: (installment["installment_amount"] ?? 0.0).toStringAsFixed(0),
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("تعديل قسط الشهر ${installment["month_name"]}"),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "مبلغ القسط",
              border: OutlineInputBorder(),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("إلغاء"),
            ),
            TextButton(
              onPressed: () {
                final newAmount = double.tryParse(controller.text) ?? 0.0;
                setState(() {
                  installment["installment_amount"] = newAmount;
                  _updateCalculationsAfterEdit(index);
                });
                Navigator.pop(context);
              },
              child: Text("حفظ"),
            ),
          ],
        );
      },
    );
  }

  void _updateCalculationsAfterEdit(int index) {
    double runningTotalPaid = advancePayment;

    for (var inst in installments) {
      runningTotalPaid += (inst["payment_amount"] as num?)?.toDouble() ?? 0.0;

      if (inst["payment_amount"] != null) {
        inst["due_amount"] =
            inst["installment_amount"] - inst["payment_amount"];
      }
    }

    setState(() {
      totalPaid = runningTotalPaid;
      totalRemaining = netPromissoryNote - totalPaid;
      totalDue = installments.fold(
        0.0,
        (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
      );

      carDetails["إجمالي المدفوع"] = totalPaid;
      carDetails["إجمالي المتبقي"] = totalRemaining;
      carDetails["إجمالي المستحق"] = totalDue;
    });
  }

  Future<void> _showAddInstallmentsDialog() async {
    final remainingAmount = totalRemaining;
    final installmentsController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("إضافة أقساط جديدة"),
          content: TextField(
            controller: installmentsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "عدد الأقساط الجديدة",
              hintText: "أدخل عدد الأقساط المراد إضافتها",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء"),
            ),
            TextButton(
              onPressed: () {
                if (installmentsController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("يجب إدخال عدد الأقساط")),
                  );
                  return;
                }

                final newInstallmentsCount =
                    int.tryParse(installmentsController.text) ?? 1;
                if (newInstallmentsCount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("عدد الأقساط يجب أن يكون أكبر من صفر"),
                    ),
                  );
                  return;
                }

                _addNewInstallments(newInstallmentsCount);
                Navigator.pop(context);
              },
              child: const Text("حفظ"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addNewInstallments(int count) async {
    try {
      setState(() => isLoading = true);

      int lastMonthNumber =
          installments.isNotEmpty ? installments.last["month_number"] : 0;
      DateTime dueDateTime = DateTime.now();

      if (installments.isNotEmpty && installments.last["month_name"] != null) {
        try {
          var lastDateParts = installments.last["month_name"].toString().split(
            '/',
          );
          if (lastDateParts.length == 2) {
            dueDateTime = DateTime(
              int.parse(lastDateParts[1]),
              int.parse(lastDateParts[0]),
              1,
            );
          }
        } catch (e) {
          print("Error parsing last installment date: $e");
        }
      }

      double runningTotalPaid = totalPaid;

      List<Map<String, dynamic>> newInstallments = [];

      for (int i = 1; i <= count; i++) {
        DateTime currentDate = DateTime(
          dueDateTime.year,
          dueDateTime.month + i,
          dueDateTime.day,
        );

        final monthNum = lastMonthNumber + i;
        noteControllers.putIfAbsent(monthNum, () => TextEditingController());

        newInstallments.add({
          "month_number": monthNum,
          "month_name": DateFormat('MM/yyyy').format(currentDate),
          "installment_amount": 0.0,
          "formatted_installment": "",
          "payment_amount": null,
          "payment_status": "غير مسدد",
          "amount_paid": runningTotalPaid,
          "remaining_amount": netPromissoryNote - runningTotalPaid,
          "due_amount": 0.0,
          "payment_date": "",
          "payment_note": "",
          "paymentAmountController": TextEditingController(text: ""),
          "is_new": true,
        });
      }

      setState(() {
        installments.addAll(newInstallments);
        durationMonths += count;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ تم إضافة $count قسط/أقساط جديدة إلى القائمة"),
        ),
      );
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء إضافة الأقساط: $e")),
      );
    }
  }

  void _updateAllCalculations() {
    double runningTotalPaid = advancePayment;

    for (var inst in installments) {
      if (inst["payment_amount"] != null) {
        runningTotalPaid += inst["payment_amount"];
      }

      inst["amount_paid"] = runningTotalPaid;
      inst["remaining_amount"] = netPromissoryNote - runningTotalPaid;

      if (inst["payment_amount"] != null) {
        inst["due_amount"] =
            inst["installment_amount"] - inst["payment_amount"];
      } else {
        inst["due_amount"] = 0.0;
      }
    }

    totalPaid = runningTotalPaid;
    totalRemaining = netPromissoryNote - totalPaid;
    totalDue = installments.fold(
      0.0,
      (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
    );

    carDetails["إجمالي المدفوع"] = totalPaid;
    carDetails["إجمالي المتبقي"] = totalRemaining;
    carDetails["إجمالي المستحق"] = totalDue;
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
        installments[index]["month_name"] = DateFormat(
          'MM/yyyy',
        ).format(picked);
      });
    }
  }

  Future<void> _showManualMonthInputDialog(
    BuildContext context,
    int index,
  ) async {
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();

    if (installments[index]["month_name"] != null) {
      try {
        var parts = installments[index]["month_name"].toString().split('/');
        if (parts.length == 2) {
          monthController.text = parts[0];
          yearController.text = parts[1];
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
                int month = int.tryParse(monthController.text) ?? 0;
                int year = int.tryParse(yearController.text) ?? 0;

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
                  installments[index]["month_name"] =
                      "${month.toString().padLeft(2, '0')}/${year.toString()}";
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
      //       fontFamily: 'Amiri',
      //       color: Colors.yellow,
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
      //                 (context) => ExpiredInstllmentShowDetails(
      //                   customerId: widget.customerId,
      //                   carDetails: carDetails,
      //                   cars: carDetails["cars"] ?? [],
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
            fontFamily: 'Amiri',
            color: Colors.yellow,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        actions: [
          // زر التفاصيل التفصيلية (كان موجوداً مسبقاً)
          IconButton(
            icon: const Icon(
              Icons.read_more_rounded,
              color: Colors.white,
              size: 30,
            ),
            tooltip: 'عرض التفاصيل',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => ExpiredInstllmentShowDetails(
                        customerId: widget.customerId,
                        carDetails: carDetails,
                        cars: carDetails["cars"] ?? [],
                        moveToExpired: _moveToExpiredInstallments,
                      ),
                ),
              );
            },
          ),
          // قائمة منسدلة للأزرار الأربعة
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white, size: 30),
            tooltip: 'المزيد',
            onSelected: (value) {
              switch (value) {
                case 'delete_mode':
                  _toggleDeleteMode();
                  break;
                case 'add':
                  _showAddInstallmentsDialog();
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
                  const PopupMenuItem(
                    value: 'add',
                    child: Row(
                      children: [
                        Icon(Icons.add, color: Colors.purple),
                        SizedBox(width: 8),
                        Text('إضافة أقساط جديدة'),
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
                        Text('نقل إلى نوع اقساط اخر'),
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
                if (isDeleteMode)
                  Container(
                    padding: const EdgeInsets.all(10),
                    color: Colors.orange.shade100,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "وضع الحذف - المحدد: ${selectedInstallmentsForDeletion.length}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        Row(
                          children: [
                            if (selectedInstallmentsForDeletion.isNotEmpty)
                              ElevatedButton.icon(
                                onPressed: _deleteSelectedInstallments,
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

                // ✅ الجدول المتجاوب - يستخدم كامل عرض الشاشة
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
                //                         label: _HeaderText(
                //                           "تحديد",
                //                           width: dColSelect,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText("م", width: dColM),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "الشهر",
                //                           width: dColMonth,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "مبلغ القسط",
                //                           width: dColInstallment,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "الحالة",
                //                           width: dColStatus,
                //                         ),
                //                       ),
                //                     ]
                //                     : [
                //                       DataColumn(
                //                         label: _HeaderText("م", width: colM),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "الشهر",
                //                           width: colMonth,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "مبلغ القسط",
                //                           width: colInstallment,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "السداد",
                //                           width: colPayment,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "تاريخ السداد",
                //                           width: colDate,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "المدفوع",
                //                           width: colPaid,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "المتبقي",
                //                           width: colRemaining,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "المستحق",
                //                           width: colDue,
                //                         ),
                //                       ),
                //                       DataColumn(
                //                         label: _HeaderText(
                //                           "ملاحظة السداد",
                //                           width: colNote,
                //                         ),
                //                       ),
                //                     ],
                //             rows:
                //                 installments.map((installment) {
                //                   int index = installments.indexOf(installment);
                //                   bool isSelected =
                //                       selectedInstallmentsForDeletion.contains(
                //                         installment["month_number"],
                //                       );

                //                   if (isDeleteMode) {
                //                     return DataRow(
                //                       color: MaterialStateProperty.resolveWith<
                //                         Color?
                //                       >((Set<MaterialState> states) {
                //                         if (isSelected) {
                //                           return Colors.red.withOpacity(0.2);
                //                         }
                //                         return null;
                //                       }),
                //                       cells: [
                //                         DataCell(
                //                           SizedBox(
                //                             width: dColSelect,
                //                             child: Center(
                //                               child: Checkbox(
                //                                 value: isSelected,
                //                                 onChanged: (value) {
                //                                   _toggleInstallmentSelection(
                //                                     installment["month_number"],
                //                                   );
                //                                 },
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: dColM,
                //                             child: Center(
                //                               child: Text(
                //                                 installment["month_number"]
                //                                     .toString(),
                //                                 style: const TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   color: Colors.black,
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: dColMonth,
                //                             child: Center(
                //                               child: Text(
                //                                 installment["month_name"],
                //                                 style: const TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   color: Colors.black,
                //                                   fontWeight: FontWeight.bold,
                //                                 ),
                //                                 textAlign: TextAlign.center,
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: dColInstallment,
                //                             child: Center(
                //                               child: Text(
                //                                 NumberFormat(
                //                                   '#,###',
                //                                   'ar',
                //                                 ).format(
                //                                   (installment["installment_amount"] ??
                //                                           0.0)
                //                                       .toInt(),
                //                                 ),
                //                                 style: const TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   color: Colors.black,
                //                                   fontWeight: FontWeight.bold,
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: dColStatus,
                //                             child: Center(
                //                               child: Text(
                //                                 installment["payment_status"] ??
                //                                     "غير مسدد",
                //                                 style: TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   fontWeight: FontWeight.bold,
                //                                   color:
                //                                       installment["payment_status"] ==
                //                                               "مسدد"
                //                                           ? Colors.green
                //                                           : Colors.red,
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                       ],
                //                     );
                //                   } else {
                //                     return DataRow(
                //                       cells: [
                //                         DataCell(
                //                           SizedBox(
                //                             width: colM,
                //                             child: Center(
                //                               child: Text(
                //                                 installment["month_number"]
                //                                     .toString(),
                //                                 style: const TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   color: Colors.black,
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colMonth,
                //                             child: Row(
                //                               mainAxisAlignment:
                //                                   MainAxisAlignment.center,
                //                               children: [
                //                                 Flexible(
                //                                   child: Text(
                //                                     installment["month_name"],
                //                                     style: const TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 14,
                //                                       color: Colors.black,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                     ),
                //                                     textAlign: TextAlign.center,
                //                                     overflow:
                //                                         TextOverflow.ellipsis,
                //                                   ),
                //                                 ),
                //                                 IconButton(
                //                                   padding: const EdgeInsets.all(
                //                                     0,
                //                                   ),
                //                                   constraints:
                //                                       const BoxConstraints(
                //                                         minWidth: 22,
                //                                         minHeight: 22,
                //                                       ),
                //                                   icon: const Icon(
                //                                     Icons.calendar_today,
                //                                     size: 13,
                //                                   ),
                //                                   onPressed:
                //                                       () => _selectMonth(
                //                                         context,
                //                                         index,
                //                                       ),
                //                                 ),
                //                                 IconButton(
                //                                   padding: const EdgeInsets.all(
                //                                     0,
                //                                   ),
                //                                   constraints:
                //                                       const BoxConstraints(
                //                                         minWidth: 22,
                //                                         minHeight: 22,
                //                                       ),
                //                                   icon: const Icon(
                //                                     Icons.edit,
                //                                     size: 13,
                //                                   ),
                //                                   onPressed:
                //                                       () =>
                //                                           _showManualMonthInputDialog(
                //                                             context,
                //                                             index,
                //                                           ),
                //                                 ),
                //                               ],
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colInstallment,
                //                             child: Center(
                //                               child: GestureDetector(
                //                                 onTap:
                //                                     () =>
                //                                         _showEditInstallmentDialog(
                //                                           context,
                //                                           index,
                //                                         ),
                //                                 child: Text(
                //                                   NumberFormat(
                //                                     '#,###',
                //                                     'ar',
                //                                   ).format(
                //                                     (installment["installment_amount"] ??
                //                                             0.0)
                //                                         .toInt(),
                //                                   ),
                //                                   style: const TextStyle(
                //                                     fontFamily: 'Amiri',
                //                                     fontSize: 14,
                //                                     color: Colors.black,
                //                                     fontWeight: FontWeight.bold,
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colPayment,
                //                             child: Center(
                //                               child: TextField(
                //                                 controller:
                //                                     installment["paymentAmountController"],
                //                                 style: const TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   color: Colors.black,
                //                                   fontWeight: FontWeight.bold,
                //                                 ),
                //                                 keyboardType:
                //                                     TextInputType.number,
                //                                 textAlign: TextAlign.center,
                //                                 inputFormatters: [
                //                                   FilteringTextInputFormatter.allow(
                //                                     RegExp(
                //                                       r'^[\d,٬]*\.?\d{0,2}',
                //                                     ),
                //                                   ),
                //                                   TextInputFormatter.withFunction((
                //                                     oldValue,
                //                                     newValue,
                //                                   ) {
                //                                     try {
                //                                       final text = newValue.text
                //                                           .replaceAll(',', '')
                //                                           .replaceAll('٬', '');
                //                                       if (text.isEmpty)
                //                                         return newValue;

                //                                       final cursorPosition =
                //                                           newValue
                //                                               .selection
                //                                               .base
                //                                               .offset;
                //                                       final number =
                //                                           double.tryParse(
                //                                             text,
                //                                           ) ??
                //                                           0;
                //                                       final formatted =
                //                                           NumberFormat(
                //                                             '#,###',
                //                                             'ar',
                //                                           ).format(
                //                                             number.toInt(),
                //                                           );

                //                                       int newCursorPosition =
                //                                           cursorPosition +
                //                                           (formatted.length -
                //                                               newValue
                //                                                   .text
                //                                                   .length);
                //                                       newCursorPosition =
                //                                           newCursorPosition
                //                                               .clamp(
                //                                                 0,
                //                                                 formatted
                //                                                     .length,
                //                                               );

                //                                       return newValue.copyWith(
                //                                         text: formatted,
                //                                         selection:
                //                                             TextSelection.collapsed(
                //                                               offset:
                //                                                   newCursorPosition,
                //                                             ),
                //                                       );
                //                                     } catch (e) {
                //                                       return newValue;
                //                                     }
                //                                   }),
                //                                 ],
                //                                 onChanged: (value) {
                //                                   String numericValue = value
                //                                       .replaceAll(',', '')
                //                                       .replaceAll('٬', '');
                //                                   double? newPayment =
                //                                       value.isEmpty
                //                                           ? null
                //                                           : (double.tryParse(
                //                                                 numericValue,
                //                                               ) ??
                //                                               0.0);

                //                                   setState(() {
                //                                     installment["payment_amount"] =
                //                                         newPayment;
                //                                     installment["payment_status"] =
                //                                         (newPayment != null)
                //                                             ? "مسدد"
                //                                             : "غير مسدد";
                //                                   });

                //                                   _updateAllCalculations();
                //                                   setState(() {});
                //                                 },
                //                                 decoration: InputDecoration(
                //                                   border: InputBorder.none,
                //                                   contentPadding:
                //                                       const EdgeInsets.symmetric(
                //                                         horizontal: 4,
                //                                       ),
                //                                   hintText:
                //                                       installment["payment_status"] ==
                //                                               "غير مسدد"
                //                                           ? "غير مسدد"
                //                                           : "0",
                //                                   hintStyle: TextStyle(
                //                                     fontFamily: 'Amiri',
                //                                     fontSize: 13,
                //                                     fontWeight: FontWeight.bold,
                //                                     color:
                //                                         installment["payment_status"] ==
                //                                                 "غير مسدد"
                //                                             ? Colors.red
                //                                             : Colors.grey,
                //                                   ),
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colDate,
                //                             child: Row(
                //                               mainAxisAlignment:
                //                                   MainAxisAlignment.center,
                //                               children: [
                //                                 Flexible(
                //                                   child: Text(
                //                                     installment["payment_date"]
                //                                                 ?.isEmpty ??
                //                                             true
                //                                         ? "أدخل تاريخ السداد"
                //                                         : installment["payment_date"],
                //                                     style: TextStyle(
                //                                       fontFamily: 'Amiri',
                //                                       fontSize: 12,
                //                                       color:
                //                                           installment["payment_date"]
                //                                                       ?.isEmpty ??
                //                                                   true
                //                                               ? Colors.grey
                //                                               : Colors.black,
                //                                       fontWeight:
                //                                           FontWeight.bold,
                //                                     ),
                //                                     textAlign: TextAlign.center,
                //                                     overflow:
                //                                         TextOverflow.ellipsis,
                //                                   ),
                //                                 ),
                //                                 IconButton(
                //                                   padding: const EdgeInsets.all(
                //                                     0,
                //                                   ),
                //                                   constraints:
                //                                       const BoxConstraints(
                //                                         minWidth: 22,
                //                                         minHeight: 22,
                //                                       ),
                //                                   icon: const Icon(
                //                                     size: 13,
                //                                     Icons.calendar_today,
                //                                   ),
                //                                   onPressed:
                //                                       () => _selectDate(
                //                                         context,
                //                                         index,
                //                                       ),
                //                                 ),
                //                                 IconButton(
                //                                   padding: const EdgeInsets.all(
                //                                     0,
                //                                   ),
                //                                   constraints:
                //                                       const BoxConstraints(
                //                                         minWidth: 22,
                //                                         minHeight: 22,
                //                                       ),
                //                                   iconSize: 13,
                //                                   icon: const Icon(Icons.edit),
                //                                   onPressed:
                //                                       () =>
                //                                           _showManualDateInputDialog(
                //                                             context,
                //                                             index,
                //                                           ),
                //                                 ),
                //                               ],
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colPaid,
                //                             child: Center(
                //                               child: Text(
                //                                 NumberFormat(
                //                                   '#,###',
                //                                   'ar',
                //                                 ).format(
                //                                   (installment["amount_paid"] ??
                //                                           0.0)
                //                                       .toInt(),
                //                                 ),
                //                                 style: TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   fontWeight: FontWeight.bold,
                //                                   color:
                //                                       installment["payment_status"] ==
                //                                               "غير مسدد"
                //                                           ? Colors.grey
                //                                           : Colors.black,
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colRemaining,
                //                             child: Center(
                //                               child: Text(
                //                                 NumberFormat(
                //                                   '#,###',
                //                                   'ar',
                //                                 ).format(
                //                                   (installment["remaining_amount"] ??
                //                                           0.0)
                //                                       .toInt(),
                //                                 ),
                //                                 style: TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   fontWeight: FontWeight.bold,
                //                                   color:
                //                                       installment["payment_status"] ==
                //                                               "غير مسدد"
                //                                           ? Colors.grey
                //                                           : Colors.black,
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colDue,
                //                             child: Center(
                //                               child: Text(
                //                                 NumberFormat(
                //                                   '#,###',
                //                                   'ar',
                //                                 ).format(
                //                                   (installment["due_amount"] ??
                //                                           0.0)
                //                                       .toInt(),
                //                                 ),
                //                                 style: TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 14,
                //                                   fontWeight: FontWeight.bold,
                //                                   color: () {
                //                                     if (installment["payment_amount"] ==
                //                                         null)
                //                                       return Colors.grey;
                //                                     double dueAmount =
                //                                         installment["due_amount"] ??
                //                                         0;
                //                                     if (dueAmount > 0)
                //                                       return Colors.red;
                //                                     if (dueAmount == 0)
                //                                       return Colors.black;
                //                                     return Colors.green;
                //                                   }(),
                //                                 ),
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                         DataCell(
                //                           SizedBox(
                //                             width: colNote,
                //                             child: Center(
                //                               child: TextField(
                //                                 controller: noteControllers.putIfAbsent(
                //                                   installment["month_number"],
                //                                   () => TextEditingController(
                //                                     text:
                //                                         installment["payment_note"] ??
                //                                         "",
                //                                   ),
                //                                 ),
                //                                 style: const TextStyle(
                //                                   fontFamily: 'Amiri',
                //                                   fontSize: 13,
                //                                   color: Colors.black,
                //                                 ),
                //                                 textAlign: TextAlign.right,
                //                                 maxLines: 1,
                //                                 decoration:
                //                                     const InputDecoration(
                //                                       border: InputBorder.none,
                //                                       contentPadding:
                //                                           EdgeInsets.symmetric(
                //                                             horizontal: 4,
                //                                           ),
                //                                       hintText:
                //                                           "اكتب ملاحظة...",
                //                                       hintStyle: TextStyle(
                //                                         fontFamily: 'Amiri',
                //                                         fontSize: 12,
                //                                         color: Colors.grey,
                //                                       ),
                //                                     ),
                //                                 onChanged: (value) {
                //                                   installment["payment_note"] =
                //                                       value;
                //                                 },
                //                               ),
                //                             ),
                //                           ),
                //                         ),
                //                       ],
                //                     );
                //                   }
                //                 }).toList(),
                //           ),
                //         ),
                //       );
                //     },
                //   ),
                // ),
                // ✅ الجدول مع تثبيت الهيدر وإخفاء شريط التمرير (نفس حل المهلة)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double totalWidth = constraints.maxWidth;

                      // نسب الأعمدة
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

                      return CustomScrollView(
                        slivers: [
                          // ✅ 1. الهيدر الثابت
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
                                              label: _HeaderText(
                                                "تحديد",
                                                width: dColSelect,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "م",
                                                width: dColM,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "الشهر",
                                                width: dColMonth,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "مبلغ القسط",
                                                width: dColInstallment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "الحالة",
                                                width: dColStatus,
                                              ),
                                            ),
                                          ]
                                          : [
                                            DataColumn(
                                              label: _HeaderText(
                                                "م",
                                                width: colM,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "الشهر",
                                                width: colMonth,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "مبلغ القسط",
                                                width: colInstallment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "السداد",
                                                width: colPayment,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "تاريخ السداد",
                                                width: colDate,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "المدفوع",
                                                width: colPaid,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "المتبقي",
                                                width: colRemaining,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "المستحق",
                                                width: colDue,
                                              ),
                                            ),
                                            DataColumn(
                                              label: _HeaderText(
                                                "ملاحظة السداد",
                                                width: colNote,
                                              ),
                                            ),
                                          ],
                                  rows:
                                      const [], // فاضي لأننا هنعرض البيانات تحته
                                ),
                              ),
                            ),
                          ),
                          // ✅ 2. البيانات القابلة للتمرير
                          SliverToBoxAdapter(
                            child: ScrollConfiguration(
                              behavior: ScrollConfiguration.of(
                                context,
                              ).copyWith(
                                scrollbars: false,
                              ), // إخفاء شريط التمرير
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
                                      0, // إخفاء الهيدر هنا لأننا عملناه فوق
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
                                      installments.map((installment) {
                                        int index = installments.indexOf(
                                          installment,
                                        );
                                        bool isSelected =
                                            selectedInstallmentsForDeletion
                                                .contains(
                                                  installment["month_number"],
                                                );

                                        if (isDeleteMode) {
                                          return DataRow(
                                            color:
                                                MaterialStateProperty.resolveWith<
                                                  Color?
                                                >((Set<MaterialState> states) {
                                                  if (isSelected)
                                                    return Colors.red
                                                        .withOpacity(0.2);
                                                  return null;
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
                                                          ) => _toggleInstallmentSelection(
                                                            installment["month_number"],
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
                                                      installment["month_number"]
                                                          .toString(),
                                                      style: const TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        color: Colors.black,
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
                                                      installment["month_name"],
                                                      style: const TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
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
                                                        (installment["installment_amount"] ??
                                                                0.0)
                                                            .toInt(),
                                                      ),
                                                      style: const TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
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
                                                      installment["payment_status"] ??
                                                          "غير مسدد",
                                                      style: TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            installment["payment_status"] ==
                                                                    "مسدد"
                                                                ? Colors.green
                                                                : Colors.red,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        } else {
                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                SizedBox(
                                                  width: colM,
                                                  child: Center(
                                                    child: Text(
                                                      installment["month_number"]
                                                          .toString(),
                                                      style: const TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        color: Colors.black,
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
                                                        child: Text(
                                                          installment["month_name"],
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
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                        ),
                                                      ),
                                                      IconButton(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        constraints:
                                                            const BoxConstraints(
                                                              minWidth: 22,
                                                              minHeight: 22,
                                                            ),
                                                        icon: const Icon(
                                                          Icons.calendar_today,
                                                          size: 13,
                                                        ),
                                                        onPressed:
                                                            () => _selectMonth(
                                                              context,
                                                              index,
                                                            ),
                                                      ),
                                                      IconButton(
                                                        padding:
                                                            EdgeInsets.zero,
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
                                                    child: GestureDetector(
                                                      onTap:
                                                          () =>
                                                              _showEditInstallmentDialog(
                                                                context,
                                                                index,
                                                              ),
                                                      child: Text(
                                                        NumberFormat(
                                                          '#,###',
                                                          'ar',
                                                        ).format(
                                                          (installment["installment_amount"] ??
                                                                  0.0)
                                                              .toInt(),
                                                        ),
                                                        style: const TextStyle(
                                                          fontFamily: 'Amiri',
                                                          fontSize: 14,
                                                          color: Colors.black,
                                                          fontWeight:
                                                              FontWeight.bold,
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
                                                          installment["paymentAmountController"],
                                                      style: const TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                      keyboardType:
                                                          TextInputType.number,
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
                                                            final text =
                                                                newValue.text
                                                                    .replaceAll(
                                                                      ',',
                                                                      '',
                                                                    )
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
                                                        String numericValue =
                                                            value
                                                                .replaceAll(
                                                                  ',',
                                                                  '',
                                                                )
                                                                .replaceAll(
                                                                  '٬',
                                                                  '',
                                                                );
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
                                                              (newPayment !=
                                                                      null)
                                                                  ? "مسدد"
                                                                  : "غير مسدد";
                                                        });
                                                        _updateAllCalculations();
                                                        setState(() {});
                                                      },
                                                      decoration: InputDecoration(
                                                        border:
                                                            InputBorder.none,
                                                        contentPadding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 4,
                                                            ),
                                                        hintText:
                                                            installment["payment_status"] ==
                                                                    "غير مسدد"
                                                                ? "غير مسدد"
                                                                : "0",
                                                        hintStyle: TextStyle(
                                                          fontFamily: 'Amiri',
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              installment["payment_status"] ==
                                                                      "غير مسدد"
                                                                  ? Colors.red
                                                                  : Colors.grey,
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
                                                          installment["payment_date"]
                                                                      ?.isEmpty ??
                                                                  true
                                                              ? "أدخل تاريخ السداد"
                                                              : installment["payment_date"],
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 12,
                                                            color:
                                                                installment["payment_date"]
                                                                            ?.isEmpty ??
                                                                        true
                                                                    ? Colors
                                                                        .grey
                                                                    : Colors
                                                                        .black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                        ),
                                                      ),
                                                      IconButton(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        constraints:
                                                            const BoxConstraints(
                                                              minWidth: 22,
                                                              minHeight: 22,
                                                            ),
                                                        icon: const Icon(
                                                          Icons.calendar_today,
                                                          size: 13,
                                                        ),
                                                        onPressed:
                                                            () => _selectDate(
                                                              context,
                                                              index,
                                                            ),
                                                      ),
                                                      IconButton(
                                                        padding:
                                                            EdgeInsets.zero,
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
                                                        '#,###',
                                                        'ar',
                                                      ).format(
                                                        (installment["amount_paid"] ??
                                                                0.0)
                                                            .toInt(),
                                                      ),
                                                      style: TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            installment["payment_status"] ==
                                                                    "غير مسدد"
                                                                ? Colors.grey
                                                                : Colors.black,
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
                                                        '#,###',
                                                        'ar',
                                                      ).format(
                                                        (installment["remaining_amount"] ??
                                                                0.0)
                                                            .toInt(),
                                                      ),
                                                      style: TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            installment["payment_status"] ==
                                                                    "غير مسدد"
                                                                ? Colors.grey
                                                                : Colors.black,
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
                                                        '#,###',
                                                        'ar',
                                                      ).format(
                                                        (installment["due_amount"] ??
                                                                0.0)
                                                            .toInt(),
                                                      ),
                                                      style: TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: () {
                                                          if (installment["payment_amount"] ==
                                                              null)
                                                            return Colors.grey;
                                                          double dueAmount =
                                                              installment["due_amount"] ??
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
                                                ),
                                              ),
                                              DataCell(
                                                SizedBox(
                                                  width: colNote,
                                                  child: Center(
                                                    child: TextField(
                                                      controller: noteControllers
                                                          .putIfAbsent(
                                                            installment["month_number"],
                                                            () => TextEditingController(
                                                              text:
                                                                  installment["payment_note"] ??
                                                                  "",
                                                            ),
                                                          ),
                                                      style: const TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                      maxLines: 1,
                                                      decoration:
                                                          const InputDecoration(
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
                                                        installment["payment_note"] =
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
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'سيتم إغلاق هذه الرسالة تلقائياً...',
                      style: TextStyle(fontSize: 16),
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
      //       heroTag: 'طرح دفعة من الاقساط',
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
      //       onPressed: _showAddInstallmentsDialog,
      //       heroTag: 'اضافة دفعة اقساط جديدة',
      //       mini: true,
      //       child: const Icon(Icons.add),
      //       backgroundColor: Colors.purple,
      //       foregroundColor: Colors.white,
      //     ),
      //     const SizedBox(height: 16),
      //     FloatingActionButton(
      //       mini: true,
      //       onPressed: _saveChanges,
      //       child:
      //           isSaving
      //               ? const CircularProgressIndicator(color: Colors.white)
      //               : const Icon(Icons.save),
      //       backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
      //     ),
      //     const SizedBox(height: 16),
      //     FloatingActionButton(
      //       mini: true,
      //       onPressed: _moveToExpiredInstallments,
      //       heroTag: 'نقل الى الاقساط الجارية',
      //       child: const Icon(Icons.swap_horiz),
      //       backgroundColor: Colors.green,
      //     ),
      //   ],
      // ),
    );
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

    if (installments[index]["payment_date"] != null) {
      try {
        var parts = installments[index]["payment_date"].toString().split('-');
        if (parts.length == 3) {
          yearController.text = parts[0];
          monthController.text = parts[1];
          dayController.text = parts[2];
        }
      } catch (e) {
        print("Error parsing date: $e");
      }
    }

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
                  labelText: "الشهر (رقم أو اسم)",
                  hintText: "مثال: 5 أو \"رمضان\"",
                ),
              ),
              TextField(
                controller: yearController,
                decoration: const InputDecoration(
                  labelText: "السنة (yyyy)",
                  hintText: "مثال: 1445 أو 2024",
                ),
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
                String day = dayController.text.trim();
                String month = monthController.text.trim();
                String year = yearController.text.trim();

                if (day.isEmpty && month.isEmpty && year.isEmpty) {
                  setState(() {
                    installments[index]["payment_date"] = null;
                  });
                  Navigator.pop(context);
                  return;
                }

                if (day.isEmpty || month.isEmpty || year.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "❌ يجب ملء جميع الحقول أو تركها جميعًا فارغة",
                      ),
                    ),
                  );
                  return;
                }

                day = day.padLeft(2, '0');
                int monthNumber = _convertMonthToNumber(month);

                if (monthNumber < 1 || monthNumber > 12) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ الشهر غير صحيح!")),
                  );
                  return;
                }

                int dayNumber = int.tryParse(day) ?? 0;
                if (dayNumber < 1 || dayNumber > 31) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ اليوم غير صحيح!")),
                  );
                  return;
                }

                int yearNumber = int.tryParse(year) ?? 0;
                bool isHijriYear = (yearNumber >= 1300 && yearNumber <= 1600);

                if (isHijriYear) {
                  if (yearNumber < 1400 || yearNumber > 1600) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "❌ السنة الهجرية يجب أن تكون بين 1400 و1600",
                        ),
                      ),
                    );
                    return;
                  }
                } else {
                  if (yearNumber < 2010 || yearNumber > 2100) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "❌ السنة الميلادية يجب أن تكون بين 2010 و2100",
                        ),
                      ),
                    );
                    return;
                  }
                }

                String formattedDate =
                    "$year-${monthNumber.toString().padLeft(2, '0')}-$day";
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

  int _convertMonthToNumber(String month) {
    final Map<String, int> monthMap = {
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
      "يناير": 1,
      "فبراير": 2,
      "مارس": 3,
      "أبريل": 4,
      "مايو": 5,
      "يونيو": 6,
      "يوليو": 7,
      "أغسطس": 8,
      "سبتمبر": 9,
      "أكتوبر": 10,
      "نوفمبر": 11,
      "ديسمبر": 12,
    };

    if (int.tryParse(month) != null) {
      return int.parse(month);
    }

    return monthMap[month] ?? 0;
  }

  Future<void> _moveToExpiredInstallments() async {
    // ✅ اختيار الهدف
    String selectedTarget = 'installments'; // الافتراضي: الأقساط الجارية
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

                    // ✅ اختيار: الأقساط الجارية
                    RadioListTile<String>(
                      value: 'installments',
                      groupValue: selectedTarget,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedTarget = value!;
                        });
                      },
                      title: const Text(
                        'الأقساط الجارية',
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

                    // ✅ اختيار: الأقساط المتعثرة
                    RadioListTile<String>(
                      value: 'm_installments',
                      groupValue: selectedTarget,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedTarget = value!;
                        });
                      },
                      title: const Text(
                        'الأقساط المتعثرة',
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
                    if (selectedTarget == 'm_installments') ...[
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
                    if (selectedTarget == 'm_installments' &&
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
    if (targetCollection == 'installments') {
      confirmMessage =
          "هل أنت متأكد من نقل العميل إلى الأقساط الجارية؟\nسيتم حذفه من القائمة الحالية.";
    } else {
      confirmMessage =
          "هل أنت متأكد من نقل العميل إلى الأقساط المتعثرة؟\nسيتم حذفه من القائمة الحالية.";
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

    setState(() => isLoading = true);

    try {
      // ✅ المستند الأصلي في ex_installments
      var mainDocRef = FirebaseFirestore.instance
          .collection("ex_installments")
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

      // استعادة وقت الإضافة الأصلي ليعود العميل إلى ترتيبه في صفحة الجاري.
      final Timestamp originalTimestamp =
          (srcData['created_at'] is Timestamp
              ? srcData['created_at'] as Timestamp
              : null) ??
          (srcData['timestamp'] is Timestamp
              ? srcData['timestamp'] as Timestamp
              : Timestamp.now());

      // ✅ تجهيز البيانات للنقل
      final Map<String, dynamic> newData = {
        ...srcData,
        "timestamp":
            targetCollection == 'installments'
                ? originalTimestamp
                : FieldValue.serverTimestamp(),
        "transferred_back_at": FieldValue.serverTimestamp(),
        "transferred_at": FieldValue.serverTimestamp(),
        "original_collection": "ex_installments",
      };

      // ✅ لو الهدف المتعثرة، ضيف ملاحظة النقل
      if (targetCollection == 'm_installments') {
        newData["transfer_note"] = transferNote;
        newData["transferred_to"] = "m_installments";
      } else {
        newData["transferred_to"] = "installments";
      }

      // ✅ 1) إنشاء المستند في الكوليكشن الجديد
      await FirebaseFirestore.instance
          .collection(targetCollection)
          .doc(widget.customerId)
          .set(newData);

      // ✅ 2) نقل كل المدفوعات
      var paymentsQuery = await mainDocRef.collection("payments").get();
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

      // ✅ 3) حذف المدفوعات القديمة + المستند الأصلي
      await _deleteCollection(mainDocRef.collection("payments"));
      await mainDocRef.delete();

      String destinationName =
          targetCollection == 'installments'
              ? 'الأقساط الجارية'
              : 'الأقساط المتعثرة';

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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
        setState(() => isLoading = false);
      }
    }
  }
  // Future<void> _moveToExpiredInstallments() async {
  //   try {
  //     bool confirm = await showDialog(
  //       context: context,
  //       builder:
  //           (context) => AlertDialog(
  //             title: const Text("تأكيد النقل"),
  //             content: const Text(
  //               "هل أنت متأكد من نقل هذه البيانات إلى الأقساط الجارية؟ سيتم حذفها من القائمة الحالية.",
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

  //     setState(() => isLoading = true);

  //     var mainDocRef = FirebaseFirestore.instance
  //         .collection("ex_installments")
  //         .doc(widget.customerId);

  //     var mainDoc = await mainDocRef.get();
  //     if (!mainDoc.exists) {
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(const SnackBar(content: Text("❌ المستند غير موجود!")));
  //       setState(() => isLoading = false);
  //       return;
  //     }

  //     final srcData = mainDoc.data()!;

  //     final Timestamp? createdAt = srcData['created_at'];

  //     await FirebaseFirestore.instance
  //         .collection("installments")
  //         .doc(widget.customerId)
  //         .set({
  //           ...srcData,
  //           "timestamp": createdAt ?? FieldValue.serverTimestamp(),
  //           "transferred_back_at": FieldValue.serverTimestamp(),
  //           "original_collection": "ex_installments",
  //         });

  //     var paymentsQuery = await mainDocRef.collection("payments").get();
  //     var batch = FirebaseFirestore.instance.batch();

  //     for (var paymentDoc in paymentsQuery.docs) {
  //       var newPaymentRef = FirebaseFirestore.instance
  //           .collection("installments")
  //           .doc(widget.customerId)
  //           .collection("payments")
  //           .doc(paymentDoc.id);
  //       batch.set(newPaymentRef, paymentDoc.data());
  //     }

  //     await batch.commit();
  //     await _deleteCollection(mainDocRef.collection("payments"));
  //     await mainDocRef.delete();

  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(const SnackBar(content: Text("✅ تم نقل البيانات بنجاح")));

  //     Navigator.pop(context);
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ: ${e.toString()}")));
  //     setState(() => isLoading = false);
  //   }
  // }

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

class _HeaderText extends StatelessWidget {
  final String text;
  final double width;

  const _HeaderText(this.text, {this.width = double.infinity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      alignment: Alignment.center,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 15,
            color: Colors.black,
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
