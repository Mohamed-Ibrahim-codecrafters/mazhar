import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/ex_grace_show_details.dart';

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

  @override
  void initState() {
    super.initState();
    _fetchCustomerData();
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
          .collection("ex_grace")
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

  // في دالة _saveChanges، تأكد من تحديث حساب المتبقي باستخدام صافي الكمبيالة
  Future<void> _saveChanges() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final customerDoc = FirebaseFirestore.instance
          .collection("ex_grace")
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
                "هل أنت متأكد من نقل هذه البيانات إلى المهلة الجارية؟ سيتم حذفها من القائمة الحالية.",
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

      await FirebaseFirestore.instance
          .collection("grace_periods")
          .doc(widget.customerId)
          .set({
            ...mainDoc.data()!,
            "transferred_at": FieldValue.serverTimestamp(),
            "original_collection": "ex_grace",
          });

      var paymentsQuery = await mainDocRef.collection("payments").get();
      var batch = FirebaseFirestore.instance.batch();
      for (var paymentDoc in paymentsQuery.docs) {
        var newPaymentRef = FirebaseFirestore.instance
            .collection("grace_periods")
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

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     appBar: AppBar(
  //       centerTitle: true,
  //       title: Text(
  //         customerName,
  //         style: const TextStyle(
  //           color: Colors.yellow,
  //           fontSize: 35,
  //           fontFamily: 'Amiri',
  //           fontWeight: FontWeight.bold,
  //         ),
  //       ),
  //       backgroundColor: Colors.blue.shade800,
  //       iconTheme: const IconThemeData(color: Colors.white, size: 50),
  //       actions: [
  //         IconButton(
  //           icon: const Icon(
  //             Icons.read_more_rounded,
  //             color: Colors.white,
  //             size: 50,
  //           ),
  //           onPressed: () {
  //             Navigator.push(
  //               context,
  //               MaterialPageRoute(
  //                 builder:
  //                     (context) => EX_GraceShowEdit(
  //                       customerId: widget.customerId,
  //                       carDetails: carDetails,
  //                       moveToExpired: _moveToExpiredInstallments,
  //                     ),
  //               ),
  //             );
  //           },
  //         ),
  //       ],
  //     ),
  //     body: Stack(
  //       children: [
  //         isLoading
  //             ? const Center(child: CircularProgressIndicator())
  //             : Column(
  //               children: [
  //                 Expanded(
  //                   child: LayoutBuilder(
  //                     builder: (context, constraints) {
  //                       return SingleChildScrollView(
  //                         scrollDirection: Axis.horizontal,
  //                         child: ConstrainedBox(
  //                           constraints: BoxConstraints(
  //                             minWidth: constraints.maxWidth,
  //                           ),
  //                           child: SingleChildScrollView(
  //                             scrollDirection: Axis.vertical,
  //                             child: DataTable(
  //                               columnSpacing: 20.0,
  //                               dividerThickness: 1.5,
  //                               headingRowColor: MaterialStateColor.resolveWith(
  //                                 (states) => Colors.grey.shade300,
  //                               ),
  //                               border: TableBorder.all(
  //                                 color: Colors.black54,
  //                                 width: 1.0,
  //                               ),
  //                               columns: const [
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "م",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "الشهر",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "مبلغ الدفعة",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "السداد",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "تاريخ السداد",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "المدفوع",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "المتبقي",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 DataColumn(
  //                                   label: Text(
  //                                     "المستحق",
  //                                     style: TextStyle(
  //                                       fontSize: 20,
  //                                       color: Colors.black,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                               ],
  //                               rows:
  //                                   payments.isEmpty
  //                                       ? [
  //                                         DataRow(
  //                                           cells: [
  //                                             DataCell(Text("1")),
  //                                             DataCell(Text("")),
  //                                             DataCell(Text("")),
  //                                             DataCell(Text("")),
  //                                             DataCell(Text("")),
  //                                             DataCell(Text("")),
  //                                             DataCell(Text("")),
  //                                             DataCell(Text("")),
  //                                           ],
  //                                         ),
  //                                       ]
  //                                       : payments.map((payment) {
  //                                         int index = payments.indexOf(payment);
  //                                         bool isNewPayment =
  //                                             payment["is_new"] == true;
  //                                         return DataRow(
  //                                           color:
  //                                               MaterialStateProperty.resolveWith<
  //                                                 Color
  //                                               >((Set<MaterialState> states) {
  //                                                 return isNewPayment
  //                                                     ? Colors.green.shade50
  //                                                     : Colors.transparent;
  //                                               }),
  //                                           cells: [
  //                                             DataCell(
  //                                               Text(
  //                                                 payment["month_number"]
  //                                                     .toString(),
  //                                               ),
  //                                             ),
  //                                             DataCell(
  //                                               Row(
  //                                                 children: [
  //                                                   Expanded(
  //                                                     child: TextField(
  //                                                       controller:
  //                                                           TextEditingController(
  //                                                             text:
  //                                                                 payments[index]["month_name"] ??
  //                                                                 "",
  //                                                           ),
  //                                                       style: const TextStyle(
  //                                                         fontSize: 20,
  //                                                         color: Colors.black,
  //                                                         fontWeight:
  //                                                             FontWeight.bold,
  //                                                       ),
  //                                                       enabled: false,
  //                                                       decoration:
  //                                                           const InputDecoration(
  //                                                             border:
  //                                                                 InputBorder
  //                                                                     .none,
  //                                                             hintText:
  //                                                                 "dd/MM/yyyy",
  //                                                           ),
  //                                                     ),
  //                                                   ),
  //                                                   IconButton(
  //                                                     icon: const Icon(
  //                                                       Icons.calendar_today,
  //                                                     ),
  //                                                     onPressed:
  //                                                         () => _selectMonth(
  //                                                           context,
  //                                                           index,
  //                                                         ),
  //                                                   ),
  //                                                   IconButton(
  //                                                     icon: const Icon(
  //                                                       Icons.edit,
  //                                                     ),
  //                                                     onPressed:
  //                                                         () =>
  //                                                             _showManualMonthInputDialog(
  //                                                               context,
  //                                                               index,
  //                                                             ),
  //                                                   ),
  //                                                 ],
  //                                               ),
  //                                             ),
  //                                             DataCell(
  //                                               TextField(
  //                                                 controller:
  //                                                     payment["payment_amount_controller"],
  //                                                 style: const TextStyle(
  //                                                   fontSize: 20,
  //                                                   color: Colors.black,
  //                                                   fontWeight: FontWeight.bold,
  //                                                 ),
  //                                                 keyboardType:
  //                                                     TextInputType.number,
  //                                                 textAlign: TextAlign.center,
  //                                                 inputFormatters: [
  //                                                   FilteringTextInputFormatter.allow(
  //                                                     RegExp(
  //                                                       r'^[\d,٬]*\.?\d{0,2}',
  //                                                     ),
  //                                                   ),
  //                                                   TextInputFormatter.withFunction((
  //                                                     oldValue,
  //                                                     newValue,
  //                                                   ) {
  //                                                     try {
  //                                                       final text = newValue
  //                                                           .text
  //                                                           .replaceAll(',', '')
  //                                                           .replaceAll(
  //                                                             '٬',
  //                                                             '',
  //                                                           );
  //                                                       if (text.isEmpty)
  //                                                         return newValue;

  //                                                       final cursorPosition =
  //                                                           newValue
  //                                                               .selection
  //                                                               .base
  //                                                               .offset;
  //                                                       final number =
  //                                                           double.tryParse(
  //                                                             text,
  //                                                           ) ??
  //                                                           0;
  //                                                       final formatted =
  //                                                           NumberFormat(
  //                                                             '#,###',
  //                                                             'ar',
  //                                                           ).format(
  //                                                             number.toInt(),
  //                                                           );

  //                                                       int newCursorPosition =
  //                                                           cursorPosition +
  //                                                           (formatted.length -
  //                                                               newValue
  //                                                                   .text
  //                                                                   .length);
  //                                                       newCursorPosition =
  //                                                           newCursorPosition
  //                                                               .clamp(
  //                                                                 0,
  //                                                                 formatted
  //                                                                     .length,
  //                                                               );

  //                                                       return newValue.copyWith(
  //                                                         text: formatted,
  //                                                         selection:
  //                                                             TextSelection.collapsed(
  //                                                               offset:
  //                                                                   newCursorPosition,
  //                                                             ),
  //                                                       );
  //                                                     } catch (e) {
  //                                                       return newValue;
  //                                                     }
  //                                                   }),
  //                                                 ],
  //                                                 onChanged: (value) {
  //                                                   String numericValue = value
  //                                                       .replaceAll(',', '')
  //                                                       .replaceAll('٬', '');
  //                                                   double newAmount =
  //                                                       numericValue.isEmpty
  //                                                           ? 0.0
  //                                                           : (double.tryParse(
  //                                                                 numericValue,
  //                                                               ) ??
  //                                                               0.0);
  //                                                   setState(() {
  //                                                     payment["payment_amount"] =
  //                                                         newAmount;
  //                                                   });
  //                                                 },
  //                                                 decoration:
  //                                                     const InputDecoration(
  //                                                       border:
  //                                                           InputBorder.none,
  //                                                       hintText: "أدخل المبلغ",
  //                                                     ),
  //                                               ),
  //                                             ),
  //                                             DataCell(
  //                                               TextField(
  //                                                 controller:
  //                                                     payment["paymentAmountController"],
  //                                                 style: const TextStyle(
  //                                                   fontSize: 20,
  //                                                   color: Colors.black,
  //                                                   fontWeight: FontWeight.bold,
  //                                                 ),
  //                                                 keyboardType:
  //                                                     TextInputType.number,
  //                                                 textAlign: TextAlign.center,
  //                                                 inputFormatters: [
  //                                                   FilteringTextInputFormatter.allow(
  //                                                     RegExp(
  //                                                       r'^[\d,٬]*\.?\d{0,2}',
  //                                                     ),
  //                                                   ),
  //                                                   TextInputFormatter.withFunction((
  //                                                     oldValue,
  //                                                     newValue,
  //                                                   ) {
  //                                                     try {
  //                                                       final text = newValue
  //                                                           .text
  //                                                           .replaceAll(',', '')
  //                                                           .replaceAll(
  //                                                             '٬',
  //                                                             '',
  //                                                           );
  //                                                       if (text.isEmpty)
  //                                                         return newValue;

  //                                                       final cursorPosition =
  //                                                           newValue
  //                                                               .selection
  //                                                               .base
  //                                                               .offset;
  //                                                       final number =
  //                                                           double.tryParse(
  //                                                             text,
  //                                                           ) ??
  //                                                           0;
  //                                                       final formatted =
  //                                                           NumberFormat(
  //                                                             '#,###',
  //                                                             'ar',
  //                                                           ).format(
  //                                                             number.toInt(),
  //                                                           );

  //                                                       int newCursorPosition =
  //                                                           cursorPosition +
  //                                                           (formatted.length -
  //                                                               newValue
  //                                                                   .text
  //                                                                   .length);
  //                                                       newCursorPosition =
  //                                                           newCursorPosition
  //                                                               .clamp(
  //                                                                 0,
  //                                                                 formatted
  //                                                                     .length,
  //                                                               );

  //                                                       return newValue.copyWith(
  //                                                         text: formatted,
  //                                                         selection:
  //                                                             TextSelection.collapsed(
  //                                                               offset:
  //                                                                   newCursorPosition,
  //                                                             ),
  //                                                       );
  //                                                     } catch (e) {
  //                                                       return newValue;
  //                                                     }
  //                                                   }),
  //                                                 ],
  //                                                 onChanged: (value) {
  //                                                   String numericValue = value
  //                                                       .replaceAll(',', '')
  //                                                       .replaceAll('٬', '');
  //                                                   bool isFieldEmpty =
  //                                                       value.isEmpty;
  //                                                   double newPayment =
  //                                                       isFieldEmpty
  //                                                           ? 0.0
  //                                                           : (double.tryParse(
  //                                                                 numericValue,
  //                                                               ) ??
  //                                                               0.0);
  //                                                   double paymentAmount =
  //                                                       (payment["payment_amount"]
  //                                                               as num)
  //                                                           .toDouble();
  //                                                   double netPromissoryNote =
  //                                                       (carDetails["صافي الكمبيالة"]
  //                                                               as num)
  //                                                           .toDouble();

  //                                                   setState(() {
  //                                                     payment["payment_status"] =
  //                                                         isFieldEmpty
  //                                                             ? "غير مسدد"
  //                                                             : "مسدد";
  //                                                     payment["paid_amount"] =
  //                                                         newPayment;

  //                                                     // احسب المدفوعات التراكمية (بدءاً من المقدم)
  //                                                     double cumulativePaid =
  //                                                         (carDetails["المقدم"]
  //                                                                 as num)
  //                                                             .toDouble();
  //                                                     int currentIndex =
  //                                                         payments.indexOf(
  //                                                           payment,
  //                                                         );

  //                                                     for (
  //                                                       int i = 0;
  //                                                       i <= currentIndex;
  //                                                       i++
  //                                                     ) {
  //                                                       var pay = payments[i];
  //                                                       if (i == currentIndex) {
  //                                                         cumulativePaid +=
  //                                                             newPayment;
  //                                                       } else {
  //                                                         cumulativePaid +=
  //                                                             (pay["paid_amount"]
  //                                                                     as num?)
  //                                                                 ?.toDouble() ??
  //                                                             0.0;
  //                                                       }
  //                                                     }

  //                                                     // تحديث القيم للشهر الحالي
  //                                                     payment["amount_paid"] =
  //                                                         cumulativePaid;
  //                                                     payment["remaining_amount"] =
  //                                                         netPromissoryNote -
  //                                                         cumulativePaid;
  //                                                     payment["due_amount"] =
  //                                                         (newPayment != null)
  //                                                             ? paymentAmount -
  //                                                                 newPayment
  //                                                             : 0.0;

  //                                                     // تحديث القيم الإجمالية
  //                                                     totalPaid =
  //                                                         cumulativePaid;
  //                                                     totalRemaining =
  //                                                         netPromissoryNote -
  //                                                         totalPaid;
  //                                                     totalDue =
  //                                                         _calculateTotalDue();
  //                                                   });
  //                                                 },
  //                                                 decoration: InputDecoration(
  //                                                   border: InputBorder.none,
  //                                                   hintText:
  //                                                       payment["payment_status"] ==
  //                                                               "غير مسدد"
  //                                                           ? "غير مسدد"
  //                                                           : "0",
  //                                                   hintStyle: TextStyle(
  //                                                     fontSize: 20,
  //                                                     fontWeight:
  //                                                         FontWeight.bold,
  //                                                     color:
  //                                                         payment["payment_status"] ==
  //                                                                 "غير مسدد"
  //                                                             ? Colors.red
  //                                                             : Colors.grey,
  //                                                   ),
  //                                                 ),
  //                                               ),
  //                                             ),
  //                                             DataCell(
  //                                               Row(
  //                                                 children: [
  //                                                   Expanded(
  //                                                     child: TextField(
  //                                                       controller:
  //                                                           TextEditingController(
  //                                                             text:
  //                                                                 payments[index]["payment_date"] ??
  //                                                                 "",
  //                                                           ),
  //                                                       style: const TextStyle(
  //                                                         fontSize: 20,
  //                                                         color: Colors.black,
  //                                                         fontWeight:
  //                                                             FontWeight.bold,
  //                                                       ),
  //                                                       enabled: false,
  //                                                       decoration:
  //                                                           const InputDecoration(
  //                                                             border:
  //                                                                 InputBorder
  //                                                                     .none,
  //                                                             hintText:
  //                                                                 "أدخل تاريخ السداد",
  //                                                           ),
  //                                                     ),
  //                                                   ),
  //                                                   IconButton(
  //                                                     icon: const Icon(
  //                                                       Icons.calendar_today,
  //                                                     ),
  //                                                     onPressed:
  //                                                         () => _selectDate(
  //                                                           context,
  //                                                           index,
  //                                                         ),
  //                                                   ),
  //                                                   IconButton(
  //                                                     icon: const Icon(
  //                                                       Icons.edit,
  //                                                     ),
  //                                                     onPressed:
  //                                                         () =>
  //                                                             _showManualDateInputDialog(
  //                                                               context,
  //                                                               index,
  //                                                             ),
  //                                                   ),
  //                                                 ],
  //                                               ),
  //                                             ),

  //                                             DataCell(
  //                                               Text(
  //                                                 NumberFormat(
  //                                                   '#,###.##',
  //                                                   'ar',
  //                                                 ).format(
  //                                                   payment["amount_paid"],
  //                                                 ),
  //                                                 style: TextStyle(
  //                                                   fontSize: 20,
  //                                                   fontWeight: FontWeight.bold,
  //                                                   color:
  //                                                       payment["payment_status"] ==
  //                                                               "غير مسدد"
  //                                                           ? Colors.grey
  //                                                           : Colors.black,
  //                                                 ),
  //                                               ),
  //                                             ),
  //                                             DataCell(
  //                                               Text(
  //                                                 NumberFormat(
  //                                                   '#,###.##',
  //                                                   'ar',
  //                                                 ).format(
  //                                                   payment["remaining_amount"],
  //                                                 ),
  //                                                 style: TextStyle(
  //                                                   fontSize: 20,
  //                                                   fontWeight: FontWeight.bold,
  //                                                   color:
  //                                                       payment["payment_status"] ==
  //                                                               "غير مسدد"
  //                                                           ? Colors.grey
  //                                                           : Colors.black,
  //                                                 ),
  //                                               ),
  //                                             ),
  //                                             DataCell(
  //                                               Text(
  //                                                 NumberFormat(
  //                                                   '#,###.##',
  //                                                   'ar',
  //                                                 ).format(
  //                                                   payment["due_amount"],
  //                                                 ),
  //                                                 style: TextStyle(
  //                                                   fontSize: 20,
  //                                                   fontWeight: FontWeight.bold,
  //                                                   color: () {
  //                                                     if (payment["payment_amount"] ==
  //                                                         null)
  //                                                       return Colors.grey;
  //                                                     double dueAmount =
  //                                                         payment["due_amount"] ??
  //                                                         0;
  //                                                     if (dueAmount > 0)
  //                                                       return Colors.red;
  //                                                     if (dueAmount == 0)
  //                                                       return Colors.black;
  //                                                     return Colors.green;
  //                                                   }(),
  //                                                 ),
  //                                               ),
  //                                             ),
  //                                           ],
  //                                         );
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
  //         if (isSaving) const Center(child: CircularProgressIndicator()),
  //         if (showSuccessDialog)
  //           Center(
  //             child: Container(
  //               padding: const EdgeInsets.all(20),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(15),
  //                 boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
  //               ),
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   const Icon(
  //                     Icons.check_circle,
  //                     color: Colors.green,
  //                     size: 50,
  //                   ),
  //                   const SizedBox(height: 15),
  //                   const Text(
  //                     'تم الحفظ بنجاح ☺',
  //                     style: TextStyle(
  //                       fontSize: 20,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 10),
  //                   const Text(
  //                     'سيتم إغلاق هذه الرسالة تلقائياً...',
  //                     style: TextStyle(fontSize: 16),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //       ],
  //     ),
  //     floatingActionButton: Column(
  //       mainAxisAlignment: MainAxisAlignment.end,
  //       crossAxisAlignment: CrossAxisAlignment.end,
  //       children: [
  //         FloatingActionButton(
  //           onPressed: _saveChanges,
  //           child:
  //               isSaving
  //                   ? const CircularProgressIndicator(color: Colors.white)
  //                   : const Icon(Icons.save),
  //           backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
  //         ),
  //         const SizedBox(height: 16),
  //         FloatingActionButton(
  //           onPressed: _moveToExpiredInstallments,
  //           heroTag: 'نقل الى المهلة الجارية',
  //           child: const Icon(Icons.swap_horiz),
  //           backgroundColor: Colors.green,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          IconButton(
            icon: const Icon(
              Icons.read_more_rounded,
              color: Colors.white,
              size: 30,
            ),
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
        ],
      ),
      body: Stack(
        children: [
          if (isLoading) const Center(child: CircularProgressIndicator()),
          if (!isLoading)
            Column(
              children: [
                // الهيدر المعدل (بنفس أبعاد الجدول)
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SizedBox(
                      width: constraints.maxWidth,
                      child: DataTable(
                        columnSpacing: 20.0,
                        dividerThickness: 1.5,
                        headingRowColor: MaterialStateColor.resolveWith(
                          (states) => Colors.grey.shade300,
                        ),
                        columns: const [
                          DataColumn(label: _FixedWidthHeader("م     ", 40)),
                          DataColumn(label: _FixedWidthHeader("الشهر", 100)),
                          DataColumn(
                            label: _FixedWidthHeader(
                              "                مبلغ الدفعة",
                              150,
                            ),
                          ),
                          DataColumn(
                            label: _FixedWidthHeader("       السداد", 100),
                          ),
                          DataColumn(
                            label: _FixedWidthHeader(
                              "                  تاريخ السداد",
                              100,
                            ),
                          ),
                          DataColumn(
                            label: _FixedWidthHeader(
                              "                                            المدفوع",
                              150,
                            ),
                          ),
                          DataColumn(
                            label: _FixedWidthHeader(
                              "                                        المتبقي",
                              80,
                            ),
                          ),
                          DataColumn(
                            label: _FixedWidthHeader(
                              "                  المستحق",
                              80,
                            ),
                          ),
                        ],
                        rows: const [],
                      ),
                    );
                  },
                ),

                // محتوى الجدول الأصلي
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: DataTable(
                              columnSpacing: 20.0,
                              dividerThickness: 1.5,
                              border: TableBorder.all(
                                color: Colors.black54,
                                width: 1.0,
                              ),
                              headingRowHeight: 0,
                              columns: const [
                                DataColumn(label: SizedBox(width: 40)),
                                DataColumn(label: SizedBox(width: 100)),
                                DataColumn(label: SizedBox(width: 120)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 120)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 80)),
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
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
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
                                                      size: 14,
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
                                                      size: 14,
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
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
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
                                                      final text = newValue.text
                                                          .replaceAll(',', '')
                                                          .replaceAll('٬', '');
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
                                                      border: InputBorder.none,
                                                      hintText: "أدخل المبلغ",
                                                    ),
                                              ),
                                            ),
                                            DataCell(
                                              TextField(
                                                controller:
                                                    payment["paymentAmountController"],
                                                style: const TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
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
                                                      final text = newValue.text
                                                          .replaceAll(',', '')
                                                          .replaceAll('٬', '');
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

                                                    double cumulativePaid =
                                                        (carDetails["المقدم"]
                                                                as num)
                                                            .toDouble();
                                                    int currentIndex = payments
                                                        .indexOf(payment);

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

                                                    totalPaid = cumulativePaid;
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
                                                    fontFamily: 'Amiri',
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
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
                                                        fontFamily: 'Amiri',
                                                        fontSize: 14,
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
                                                      size: 14,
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
                                                      size: 14,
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
                                            DataCell(
                                              Text(
                                                NumberFormat(
                                                  '#,###.##',
                                                  'ar',
                                                ).format(
                                                  payment["amount_paid"],
                                                ),
                                                style: TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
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
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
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
                                                ).format(payment["due_amount"]),
                                                style: TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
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
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'سيتم إغلاق هذه الرسالة تلقائياً...',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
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
            heroTag: 'نقل الى المهلة الجارية',
            child: const Icon(Icons.swap_horiz),
            backgroundColor: Colors.green,
          ),
        ],
      ),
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
    return SizedBox(
      width: width,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
