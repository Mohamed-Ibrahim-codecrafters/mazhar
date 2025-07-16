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
      setState(() => isLoading = true);

      var docSnapshot =
          await FirebaseFirestore.instance
              .collection("installments")
              .doc(widget.customerId)
              .get();

      if (docSnapshot.exists) {
        var data = docSnapshot.data()!;

        // 1. جلب البيانات الأساسية
        setState(() {
          customerName = data["customer_name"] ?? "غير متوفر";
          durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
          monthlyInstallment =
              (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;
          advancePayment = (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
          netPromissoryNote =
              (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;
        });

        // 2. معالجة بيانات السيارات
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

        // 3. تجهيز carDetails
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
          "رقم الهوية": data["search"] ?? "-",
          "إجمالي السيارات": data["total_cars_amount"],
        };

        // 4. جلب بيانات الأقساط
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
          for (var doc in paymentsSnapshot.docs) {
            var paymentData = doc.data();
            double? paidAmount =
                (paymentData["payment_amount"] as num?)?.toDouble();
            double installmentAmount =
                (paymentData["installment_amount"] as num?)?.toDouble() ?? 0.0;

            if (paidAmount != null) {
              runningTotalPaid += paidAmount;
            }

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
              "paymentAmountController": TextEditingController(
                text:
                    paidAmount != null
                        ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
                        : "",
              ),
            });
          }
        } else {
          // إذا لم تكن هناك أقساط مسجلة، نولدها
          fetchedInstallments = _generateInstallments(
            data["due_date"]?.toString() ?? "",
            advancePayment,
            netPromissoryNote,
          );
        }

        // 5. تحديث الحالة النهائية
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

    // تجاهل اليوم تماماً والبدء من أول الشهر
    DateTime currentDate = DateTime(dueDateTime.year, dueDateTime.month, 1);

    int totalMonths = durationMonths.floor();
    double fractionalMonth = durationMonths - totalMonths;

    for (int i = 0; i < totalMonths; i++) {
      // إضافة الشهور مع تجاهل اليوم
      DateTime installmentDate = DateTime(
        currentDate.year,
        currentDate.month + i,
        1, // دائماً نستخدم اليوم الأول من الشهر
      );

      // تصحيح السنة إذا تجاوزنا شهر ديسمبر
      if (installmentDate.month > 12) {
        installmentDate = DateTime(
          installmentDate.year + 1,
          installmentDate.month - 12,
          1,
        );
      }

      installments.add({
        "month_number": i + 1,
        "month_name": DateFormat(
          'MM/yyyy',
        ).format(installmentDate), // تنسيق الشهر والسنة فقط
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

    // معالجة الشهر الأخير إذا كان هناك جزء كسري
    if (fractionalMonth > 0) {
      double lastInstallmentAmount = monthlyInstallment * fractionalMonth;
      lastInstallmentAmount =
          lastInstallmentAmount - lastInstallmentAmount.floor() >= 0.5
              ? lastInstallmentAmount.ceilToDouble()
              : lastInstallmentAmount.floorToDouble();

      DateTime lastInstallmentDate = DateTime(
        currentDate.year,
        currentDate.month + totalMonths,
        1, // دائماً نستخدم اليوم الأول من الشهر
      );

      // تصحيح السنة إذا تجاوزنا شهر ديسمبر
      if (lastInstallmentDate.month > 12) {
        lastInstallmentDate = DateTime(
          lastInstallmentDate.year + 1,
          lastInstallmentDate.month - 12,
          1,
        );
      }

      installments.add({
        "month_number": totalMonths + 1,
        "month_name": DateFormat(
          'MM/yyyy',
        ).format(lastInstallmentDate), // تنسيق الشهر والسنة فقط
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
  //👩👩👩👩

  Future<void> _updatePayment(int index) async {
    try {
      var installment = installments[index];
      String paymentText = installment["paymentAmountController"]?.text ?? "";
      String numericValue = paymentText.replaceAll(',', '').replaceAll('٬', '');
      double amountPaid =
          paymentText.isEmpty ? 0.0 : (double.tryParse(numericValue) ?? 0.0);

      // تحديث قيمة السداد للشهر الحالي
      setState(() {
        installment["payment_amount"] = paymentText.isEmpty ? null : amountPaid;
        installment["payment_status"] =
            paymentText.isEmpty ? "غير مسدد" : "مسدد";
      });

      // إعادة حساب كل القيم التراكمية فوراً
      _updateCalculations();

      // عرض التحديثات فوراً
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

  Future<void> _saveChanges() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final customerDoc = FirebaseFirestore.instance
          .collection("installments")
          .doc(widget.customerId);

      // تحديث المستند الرئيسي
      await customerDoc.update({
        "monthly_installment": monthlyInstallment,
        "total_paid": totalPaid,
        "total_remaining": totalRemaining,
        "total_due": totalDue,
        "last_update": FieldValue.serverTimestamp(),
      });

      // تحديث الأقساط
      for (var installment in installments) {
        await customerDoc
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
    // إعادة حساب المتبقي والمستحق
    double runningTotalPaid = advancePayment;

    for (var inst in installments) {
      runningTotalPaid += (inst["payment_amount"] as num?)?.toDouble() ?? 0.0;

      // تحديث المبلغ المستحق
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
      DateTime dueDateTime = DateTime.now(); // قيمة افتراضية

      if (installments.isNotEmpty && installments.last["month_name"] != null) {
        try {
          var lastDateParts = installments.last["month_name"].toString().split(
            '/',
          );
          if (lastDateParts.length == 2) {
            // MM/yyyy format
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

        newInstallments.add({
          "month_number": lastMonthNumber + i,
          "month_name": DateFormat('MM/yyyy').format(currentDate),
          "installment_amount": 0.0, // سيتم تعبئته يدوياً
          "formatted_installment": "",
          "payment_amount": null,
          "payment_status": "غير مسدد",
          "amount_paid": runningTotalPaid,
          "remaining_amount": netPromissoryNote - runningTotalPaid,
          "due_amount": 0.0,
          "payment_date": "",
          "paymentAmountController": TextEditingController(text: ""),
          "is_new": true, // علامة أن هذه الأقساط مضافة حديثاً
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

    // تحليل التاريخ الحالي إذا كان موجوداً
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
                      (context) => InstllmentShowDetails(
                        customerId: widget.customerId,
                        carDetails: carDetails,
                        cars: carDetails["cars"] ?? [], // تمرير قائمة السيارات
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
                // الهيدر المعدل (بنفس عرض الجدول)
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SizedBox(
                      width: constraints.maxWidth, // يشغل العرض بالكامل
                      child: DataTable(
                        columnSpacing: 20.0,
                        dividerThickness: 1.5,
                        headingRowColor: MaterialStateColor.resolveWith(
                          (states) => Colors.grey.shade300,
                        ),
                        columns: const [
                          DataColumn(label: _HeaderText("م", width: 25)),
                          DataColumn(label: _HeaderText("الشهر", width: 80)),
                          DataColumn(
                            label: _HeaderText("مبلغ القسط", width: 80),
                          ),
                          DataColumn(label: _HeaderText("السداد", width: 80)),
                          DataColumn(
                            label: _HeaderText("تاريخ السداد", width: 90),
                          ),
                          DataColumn(
                            label: _HeaderText(
                              "                              المدفوع",
                              width: 80,
                            ),
                          ),
                          DataColumn(
                            label: _HeaderText(
                              "              المتبقي",
                              width: 80,
                            ),
                          ),
                          DataColumn(
                            label: _HeaderText(
                              "            المستحق",
                              width: 80,
                            ),
                          ),
                        ],
                        rows: const [],
                      ),
                    );
                  },
                ),

                // محتوى الجدول المعدل (يشغل العرض بالكامل)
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
                                DataColumn(label: SizedBox(width: 25)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 90)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 80)),
                                DataColumn(label: SizedBox(width: 80)),
                              ],
                              rows:
                                  installments.map((installment) {
                                    int index = installments.indexOf(
                                      installment,
                                    );
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Center(
                                            child: Text(
                                              installment["month_number"]
                                                  .toString(),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 14,
                                                color: Colors.black,
                                                // fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        // DataCell(
                                        //   Center(
                                        //     child: Text(
                                        //       installment["month_name"],
                                        //       style: const TextStyle(
                                        //         fontFamily: 'Amiri',
                                        //         fontSize: 14,
                                        //         color: Colors.black,
                                        //         fontWeight: FontWeight.bold,
                                        //       ),
                                        //     ),
                                        //   ),
                                        // ),
                                        DataCell(
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  installment["month_name"],
                                                  style: const TextStyle(
                                                    fontFamily: 'Amiri',
                                                    fontSize: 14,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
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
                                          Center(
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
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        DataCell(
                                          Center(
                                            child: TextField(
                                              controller:
                                                  installment["paymentAmountController"],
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
                                                    if (text.isEmpty)
                                                      return newValue;

                                                    final cursorPosition =
                                                        newValue
                                                            .selection
                                                            .base
                                                            .offset;
                                                    final number =
                                                        double.tryParse(text) ??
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
                                                        newCursorPosition.clamp(
                                                          0,
                                                          formatted.length,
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
                                                double? newPayment =
                                                    value.isEmpty
                                                        ? null
                                                        : (double.tryParse(
                                                              numericValue,
                                                            ) ??
                                                            0.0);

                                                // تحديث القيمة الحالية
                                                setState(() {
                                                  installment["payment_amount"] =
                                                      newPayment;
                                                  installment["payment_status"] =
                                                      (newPayment != null)
                                                          ? "مسدد"
                                                          : "غير مسدد";
                                                });

                                                // إعادة حساب كل القيم التراكمية
                                                _updateAllCalculations();

                                                // إعادة بناء الواجهة فوراً
                                                setState(() {});
                                              },
                                              decoration: InputDecoration(
                                                border: InputBorder.none,
                                                hintText:
                                                    installment["payment_status"] ==
                                                            "غير مسدد"
                                                        ? "غير مسدد"
                                                        : "0",
                                                hintStyle: TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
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
                                        ),
                                        DataCell(
                                          Center(
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: TextField(
                                                    controller:
                                                        TextEditingController(
                                                          text:
                                                              installments[index]["payment_date"] ??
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
                                                              InputBorder.none,
                                                          hintText:
                                                              "أدخل تاريخ السداد",
                                                        ),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    size: 14,
                                                    Icons.calendar_today,
                                                  ),
                                                  onPressed:
                                                      () => _selectDate(
                                                        context,
                                                        index,
                                                      ),
                                                ),
                                                IconButton(
                                                  iconSize: 14,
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
                                        ),
                                        DataCell(
                                          Center(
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
                                                fontWeight: FontWeight.bold,
                                                color:
                                                    installment["payment_status"] ==
                                                            "غير مسدد"
                                                        ? Colors.grey
                                                        : Colors.black,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Center(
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
                                                fontWeight: FontWeight.bold,
                                                color:
                                                    installment["payment_status"] ==
                                                            "غير مسدد"
                                                        ? Colors.grey
                                                        : Colors.black,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Center(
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
                                                fontWeight: FontWeight.bold,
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
            onPressed: _showAddInstallmentsDialog,
            heroTag: 'اضافة دفعة اقساط جديدة',
            mini: true,
            child: const Icon(Icons.add),
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            mini: true,
            onPressed: _saveChanges,
            child:
                isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save),
            backgroundColor: isSaving ? Colors.grey : Colors.blue.shade800,
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            mini: true,
            onPressed: _moveToExpiredInstallments,
            heroTag: 'نقل الى الاقساط المنتهية',
            child: const Icon(Icons.swap_horiz),
            backgroundColor: Colors.red,
          ),
        ],
      ),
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

    // إذا كان فيه تاريخ محفوظ مسبقاً، نحمله في الحقول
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

                // إذا كانت جميع الحقول فارغة، نحفظ قيمة فارغة
                if (day.isEmpty && month.isEmpty && year.isEmpty) {
                  setState(() {
                    installments[index]["payment_date"] = null;
                  });
                  Navigator.pop(context);
                  return;
                }

                // التحقق من أن جميع الحقول مملوءة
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

                // التحقق من صحة الشهر
                if (monthNumber < 1 || monthNumber > 12) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ الشهر غير صحيح!")),
                  );
                  return;
                }

                // التحقق من صحة اليوم
                int dayNumber = int.tryParse(day) ?? 0;
                if (dayNumber < 1 || dayNumber > 31) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ اليوم غير صحيح!")),
                  );
                  return;
                }

                // تحديد إذا كانت السنة هجرية أم ميلادية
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

                // حفظ التاريخ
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
      // هجري
      "محرم": 1, "صفر": 2, "ربيع الأول": 3, "ربيع الثاني": 4,
      "جمادى الأولى": 5, "جمادى الآخرة": 6, "رجب": 7, "شعبان": 8,
      "رمضان": 9, "شوال": 10, "ذو القعدة": 11, "ذو الحجة": 12,
      // ميلادي
      "يناير": 1, "فبراير": 2, "مارس": 3, "أبريل": 4, "مايو": 5,
      "يونيو": 6, "يوليو": 7, "أغسطس": 8, "سبتمبر": 9, "أكتوبر": 10,
      "نوفمبر": 11, "ديسمبر": 12,
    };

    // إذا كان المستخدم أدخل رقم شهر (1-12)
    if (int.tryParse(month) != null) {
      return int.parse(month);
    }

    // إذا كان نصاً (اسم شهر)
    return monthMap[month] ?? 0; // يرجع 0 إذا لم يجد الشهر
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
            fontSize: 16,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
