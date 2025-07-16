import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/go_installment.dart';

class ExpiredInstllmentShowDetails extends StatefulWidget {
  final String customerId;
  final Map<String, dynamic> carDetails;
  final List<Map<String, dynamic>> cars;
  final VoidCallback moveToExpired;

  const ExpiredInstllmentShowDetails({
    super.key,
    required this.customerId,
    required this.carDetails,
    required this.cars,
    required this.moveToExpired,
  });

  @override
  _InstllmentShowDetailsState createState() => _InstllmentShowDetailsState();
}

class _InstllmentShowDetailsState extends State<ExpiredInstllmentShowDetails> {
  late TextEditingController customerNameController;
  late TextEditingController notesController;
  List<TextEditingController> carTypeControllers = [];
  List<TextEditingController> modelControllers = [];
  List<TextEditingController> specsControllers = [];
  List<TextEditingController> ownerControllers = [];
  List<TextEditingController> quantityControllers = [];
  List<TextEditingController> priceControllers = [];

  bool isEditing = false;
  bool isSaving = false;
  bool showSuccessDialog = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  // void _initializeControllers() {
  //   customerNameController = TextEditingController(
  //     text: widget.carDetails["customer_name"] ?? "غير معروف",
  //   );
  //   notesController = TextEditingController(
  //     text: widget.carDetails["الملاحظات"] ?? "",
  //   );

  //   for (var car in widget.cars) {
  //     carTypeControllers.add(
  //       TextEditingController(text: car['type']?.toString() ?? ''),
  //     );
  //     modelControllers.add(
  //       TextEditingController(text: car['model']?.toString() ?? ''),
  //     );
  //     specsControllers.add(
  //       TextEditingController(text: car['specifications']?.toString() ?? ''),
  //     );
  //     ownerControllers.add(
  //       TextEditingController(text: car['owner']?.toString() ?? ''),
  //     );
  //     quantityControllers.add(
  //       TextEditingController(text: car['quantity']?.toString() ?? '0'),
  //     );
  //     priceControllers.add(
  //       TextEditingController(text: car['price']?.toString() ?? '0.0'),
  //     );
  //   }
  // }

  void _initializeControllers() {
    customerNameController = TextEditingController(
      text: widget.carDetails["customer_name"] ?? "غير معروف",
    );
    notesController = TextEditingController(
      text: widget.carDetails["الملاحظات"] ?? "",
    );

    // تأكد من مسح المتحكمات القديمة أولاً
    carTypeControllers.clear();
    modelControllers.clear();
    specsControllers.clear();
    ownerControllers.clear();
    quantityControllers.clear();
    priceControllers.clear();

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
      quantityControllers.add(
        TextEditingController(text: car['quantity']?.toString() ?? '0'),
      );
      priceControllers.add(
        TextEditingController(text: car['price']?.toString() ?? '0.0'),
      );
    }
  }

  @override
  void dispose() {
    customerNameController.dispose();
    notesController.dispose();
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

  // Future<void> _saveChanges() async {
  //   if (isSaving) return;

  //   setState(() => isSaving = true);

  //   try {
  //     await FirebaseFirestore.instance
  //         .collection("installments")
  //         .doc(widget.customerId)
  //         .update({
  //           "customer_name": customerNameController.text,
  //           "notes": notesController.text,
  //         });

  //     List<Map<String, dynamic>> updatedCars = [];
  //     for (int i = 0; i < carTypeControllers.length; i++) {
  //       updatedCars.add({
  //         'type': carTypeControllers[i].text,
  //         'model': modelControllers[i].text,
  //         'specifications': specsControllers[i].text,
  //         'owner': ownerControllers[i].text,
  //         'quantity': int.tryParse(quantityControllers[i].text) ?? 0,
  //         'price': double.tryParse(priceControllers[i].text) ?? 0.0,
  //         'total':
  //             (int.tryParse(quantityControllers[i].text) ?? 0) *
  //             (double.tryParse(priceControllers[i].text) ?? 0.0),
  //       });
  //     }

  //     await FirebaseFirestore.instance
  //         .collection("installments")
  //         .doc(widget.customerId)
  //         .update({
  //           "cars": updatedCars,
  //           "total_cars_amount": updatedCars.fold<double>(0.0, (sum, car) {
  //             final value = car['total'];
  //             if (value is num) return sum + value.toDouble();
  //             return sum;
  //           }),
  //         });

  //     setState(() {
  //       isSaving = false;
  //       isEditing = false;
  //       showSuccessDialog = true;
  //     });

  //     Future.delayed(const Duration(seconds: 2), () {
  //       if (mounted) {
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => Go_installment()),
  //         );
  //       }
  //     });
  //   } catch (e) {
  //     setState(() => isSaving = false);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
  //     );
  //   }
  // }
  Future<void> _saveChanges() async {
    if (isSaving) return;

    setState(() => isSaving = true);

    try {
      // تحديث بيانات العميل والملاحظات
      await FirebaseFirestore.instance
          .collection("ex_installments")
          .doc(widget.customerId)
          .update({
            "customer_name": customerNameController.text,
            "notes":
                notesController.text, // تم التغيير من "الملاحظات" إلى "notes"
          });

      // تحديث بيانات السيارات
      List<Map<String, dynamic>> updatedCars = [];
      for (int i = 0; i < widget.cars.length; i++) {
        updatedCars.add({
          'type': carTypeControllers[i].text,
          'model': modelControllers[i].text,
          'specifications': specsControllers[i].text,
          'owner': ownerControllers[i].text,
          'quantity': int.tryParse(quantityControllers[i].text) ?? 0,
          'price': double.tryParse(priceControllers[i].text) ?? 0.0,
          'total':
              (int.tryParse(quantityControllers[i].text) ?? 0) *
              (double.tryParse(priceControllers[i].text) ?? 0.0),
        });
      }

      await FirebaseFirestore.instance
          .collection("ex_installments")
          .doc(widget.customerId)
          .update({
            "cars": updatedCars,
            "total_cars_amount": updatedCars.fold<double>(
              0.0,
              (sum, car) => sum + (car['total'] ?? 0.0),
            ),
          });

      setState(() {
        isSaving = false;
        isEditing = false;
        showSuccessDialog = true;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
      });
    } catch (e) {
      print('حدث خطأ أثناء الحفظ: $e');
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء حفظ التعديلات: $e")),
      );
    }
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
                _buildEditableRow("اسم العميل", customerNameController),

                // قسم السيارات مع التعديل الجديد
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Center(
                          child: const Text(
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

                _buildEditableRow("الملاحظات", notesController),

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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 70,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'تم حفظ التعديلات بنجاح!',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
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
            // صف العناوين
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
            // صف الموديل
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
            // صف المواصفات
            TableRow(
              children: [
                _buildTableCell("المواصفات", isHeader: true),
                _buildTableCell(
                  widget.cars[i]['specifications']?.toString() ?? '-',
                ),
              ],
            ),
            // صف العدد
            TableRow(
              children: [
                _buildTableCell("العدد", isHeader: true),
                _buildTableCell(widget.cars[i]['quantity']?.toString() ?? '0'),
              ],
            ),
            // صف السعر
            TableRow(
              children: [
                _buildTableCell("سعر السيارة", isHeader: true),
                _buildTableCell(formatNumber(widget.cars[i]['price'] ?? 0.0)),
              ],
            ),
            // صف الإجمالي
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
            // صف المالك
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
            // مسافة بين السيارات
            TableRow(
              children: [
                _buildTableCell("", isHeader: true),
                _buildTableCell(""),
              ],
            ),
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

  // Widget _buildBillDetailsTable() {
  //   final billDetails = {
  //     "رقم الكمبيالة": widget.carDetails["رقم الكمبيالة"] ?? "-",
  //     "تاريخ الكمبيالة": widget.carDetails["تاريخ الكمبيالة"] ?? "-",
  //     "تاريخ الاستحقاق": widget.carDetails["تاريخ الاستحقاق"] ?? "-",
  //     "إجمالي السيارات": formatNumber(
  //       widget.carDetails["إجمالي السيارات"] ?? 0.0,
  //     ),
  //     "مبلغ الكمبيالة": formatNumber(
  //       widget.carDetails["مبلغ الكمبيالة"] ?? 0.0,
  //     ),
  //     "المقدم": formatNumber(widget.carDetails["المقدم"] ?? 0.0),
  //     "الخصم": formatNumber(widget.carDetails["الخصم"] ?? 0.0),
  //     "صافي الكمبيالة": formatNumber(
  //       widget.carDetails["صافي الكمبيالة"] ?? 0.0,
  //     ),
  //     "القسط الشهرى": formatNumber(widget.carDetails["القسط الشهرى"] ?? 0.0),
  //     "المدة بالاشهر": widget.carDetails["المدة بالاشهر"]?.toString() ?? "0",
  //     "المدة بالسنوات": widget.carDetails["المدة بالسنوات"]?.toString() ?? "0",
  //     "إجمالي المدفوع": formatNumber(
  //       widget.carDetails["إجمالي المدفوع"] ?? 0.0,
  //     ),
  //     "إجمالي المتبقي": formatNumber(
  //       widget.carDetails["إجمالي المتبقي"] ?? 0.0,
  //     ),
  //     "إجمالي المستحق": formatNumber(
  //       widget.carDetails["إجمالي المستحق"] ?? 0.0,
  //     ),
  //     "الربح الشهرى": formatNumber(widget.carDetails["الربح الشهرى"] ?? 0.0),
  //     "الربح السنوي": formatNumber(widget.carDetails["الربح السنوي"] ?? 0.0),
  //     "النسبة المئوية": widget.carDetails["النسبة المئوية"]?.toString() ?? "0",
  //     "اجمالى الربح": formatNumber(widget.carDetails["اجمالى الربح"] ?? 0.0),
  //   };

  //   final entries = billDetails.entries.toList();
  //   final rowCount = (entries.length / 5).ceil();

  //   return Table(
  //     border: TableBorder.all(color: Colors.black54),
  //     columnWidths: const {
  //       0: FlexColumnWidth(1),
  //       1: FlexColumnWidth(1),
  //       2: FlexColumnWidth(1),
  //       3: FlexColumnWidth(1),
  //       4: FlexColumnWidth(1),
  //     },
  //     defaultVerticalAlignment: TableCellVerticalAlignment.middle,
  //     children: _buildTableRows(entries, rowCount),
  //   );
  // }
  Widget _buildBillDetailsTable() {
    final billDetails = {
      "رقم الكمبيالة": widget.carDetails["رقم الكمبيالة"] ?? "-",
      "تاريخ الكمبيالة": widget.carDetails["تاريخ الكمبيالة"] ?? "-",
      "تاريخ الاستحقاق": widget.carDetails["تاريخ الاستحقاق"] ?? "-",
      "إجمالي السيارات": formatNumber(
        widget.carDetails["إجمالي السيارات"] ?? 0.0,
      ),
      "مبلغ الكمبيالة": formatNumber(
        widget.carDetails["مبلغ الكمبيالة"] ?? 0.0,
      ),
      "المقدم": formatNumber(widget.carDetails["المقدم"] ?? 0.0),
      "الخصم": formatNumber(widget.carDetails["الخصم"] ?? 0.0),
      "صافي الكمبيالة": formatNumber(
        widget.carDetails["صافي الكمبيالة"] ?? 0.0,
      ),
      "القسط الشهرى": formatNumber(widget.carDetails["القسط الشهرى"] ?? 0.0),
      "المدة بالاشهر": widget.carDetails["المدة بالاشهر"]?.toString() ?? "0",
      "المدة بالسنوات": widget.carDetails["المدة بالسنوات"]?.toString() ?? "0",
      "إجمالي المدفوع": formatNumber(
        widget.carDetails["إجمالي المدفوع"] ?? 0.0,
      ),
      "إجمالي المتبقي": formatNumber(
        widget.carDetails["إجمالي المتبقي"] ?? 0.0,
      ),
      "إجمالي المستحق": formatNumber(
        widget.carDetails["إجمالي المستحق"] ?? 0.0,
      ),
      "الربح الشهرى": formatNumber(widget.carDetails["الربح الشهرى"] ?? 0.0),
      "الربح السنوي": formatNumber(widget.carDetails["الربح السنوي"] ?? 0.0),
      "النسبة المئوية": widget.carDetails["النسبة المئوية"]?.toString() ?? "0",
      "اجمالى الربح": formatNumber(widget.carDetails["اجمالى الربح"] ?? 0.0),
    };

    final entries = billDetails.entries.toList();
    final rowCount = (entries.length / 5).ceil();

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
      children: _buildTableRows(entries, rowCount),
    );
  }
  // List<TableRow> _buildTableRows(
  //   List<MapEntry<String, dynamic>> entries,
  //   int rowCount,
  // ) {
  //   List<TableRow> rows = [];

  //   for (int i = 0; i < rowCount; i++) {
  //     final startIdx = i * 5;
  //     final endIdx = (i + 1) * 5;

  //     rows.add(
  //       TableRow(
  //         decoration: BoxDecoration(color: Colors.grey.shade200),
  //         children: List.generate(5, (col) {
  //           final idx = startIdx + col;
  //           return idx < entries.length
  //               ? _buildTableCell(entries[idx].key, isHeader: true)
  //               : _buildTableCell('', isHeader: true);
  //         }),
  //       ),
  //     );

  //     rows.add(
  //       TableRow(
  //         children: List.generate(5, (col) {
  //           final idx = startIdx + col;
  //           return idx < entries.length
  //               ? _buildTableCell(entries[idx].value.toString())
  //               : _buildTableCell('');
  //         }),
  //       ),
  //     );
  //   }

  //   return rows;
  // }

  List<TableRow> _buildTableRows(
    List<MapEntry<String, dynamic>> entries,
    int rowCount,
  ) {
    List<TableRow> rows = [];

    for (int i = 0; i < rowCount; i++) {
      final startIdx = i * 5;
      final endIdx = (i + 1) * 5;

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
            if (idx < entries.length) {
              // تطبيق التنسيق الخاص على خانة "إجمالي المستحق"
              if (entries[idx].key == "إجمالي المستحق") {
                return _buildDueAmountCell(entries[idx].value.toString());
              }
              return _buildTableCell(entries[idx].value.toString());
            }
            return _buildTableCell('');
          }),
        ),
      );
    }

    return rows;
  }

  TableCell _buildDueAmountCell(String text) {
    // تنظيف النص من أي رموز غير رقمية (بما في ذلك الفواصل العربية/الإنجليزية)
    String cleanedText = text
        .replaceAll(',', '')
        .replaceAll('٫', '')
        .replaceAll(RegExp(r'[^0-9.-]'), '');

    // تحويل النص إلى رقم
    double value = double.tryParse(cleanedText) ?? 0;

    // تحديد اللون بناءً على القيمة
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

  String formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat('#,###', 'ar').format(number);
    } catch (e) {
      return '0';
    }
  }
}
