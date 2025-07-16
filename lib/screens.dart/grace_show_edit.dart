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
  late TextEditingController idNumberController; // المتحكم الجديد لرقم الهوية

  bool isEditing = false;
  bool isSaving = false;
  bool showSuccessDialog = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    customerNameController = TextEditingController(
      text: widget.carDetails["customer_name"] ?? "غير معروف",
    );
    carTypeController = TextEditingController(
      text: widget.carDetails["نوع السيارة"] ?? "",
    );
    modelController = TextEditingController(
      text: widget.carDetails["الموديل"] ?? "",
    );
    specificationsController = TextEditingController(
      text: widget.carDetails["المواصفات"] ?? "",
    );
    ownerController = TextEditingController(
      text: widget.carDetails["المالك"] ?? "",
    );
    notesController = TextEditingController(
      text: widget.carDetails["الملاحظات"] ?? "",
    );
    idNumberController = TextEditingController(
      // تهيئة المتحكم الجديد
      text:
          widget.carDetails["رقم الهوية"] ?? widget.carDetails["search"] ?? "",
    );
  }

  @override
  void dispose() {
    customerNameController.dispose();
    carTypeController.dispose();
    modelController.dispose();
    specificationsController.dispose();
    ownerController.dispose();
    notesController.dispose();
    idNumberController.dispose(); // التخلص من المتحكم الجديد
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

  Future<void> _saveChanges() async {
    if (isSaving) return;

    setState(() => isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection("grace_periods")
          .doc(widget.customerId)
          .update({
            "customer_name": customerNameController.text,
            "car_type": carTypeController.text,
            "model": modelController.text,
            "specifications": specificationsController.text,
            "owner": ownerController.text,
            "notes": notesController.text,
            "search": idNumberController.text, // حفظ رقم الهوية في حقل search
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
    final detailsToShow = Map<String, dynamic>.from(widget.carDetails)
      ..remove("customer_name");
    final entries = detailsToShow.entries.toList();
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
                _buildEditableRow("اسم العميل", customerNameController),
                _buildEditableRow(
                  "رقم الهوية",
                  idNumberController,
                ), // الخانة الجديدة
                _buildEditableRow("نوع السيارة", carTypeController),
                _buildEditableRow("الموديل", modelController),
                _buildEditableRow("المواصفات", specificationsController),
                _buildEditableRow("المالك", ownerController),
                _buildEditableRow("الملاحظات", notesController),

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
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: _buildTableRows(entries, rowCount),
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
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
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
            return idx < entries.length
                ? _buildTableCell(entries[idx].value.toString())
                : _buildTableCell('');
          }),
        ),
      );
    }

    return rows;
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

  TableCell _buildTableCell(String text, {bool isHeader = false}) {
    final isNumeric = double.tryParse(text) != null;
    final displayText = isNumeric && !isHeader ? formatNumber(text) : text;

    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Text(
          displayText,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: isHeader ? 16 : 14,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
            color: isHeader ? Colors.blue.shade800 : Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
