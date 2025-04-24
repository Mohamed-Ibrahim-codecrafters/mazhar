// import 'package:flutter/material.dart';

// class Grace_show extends StatelessWidget {
//   final String customerId;
//   final Map<String, dynamic> carDetails;
//   final VoidCallback moveToExpired;

//   const Grace_show({
//     super.key,
//     required this.customerId,
//     required this.carDetails,
//     required this.moveToExpired,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('تفاصيل السيارة والكمبيالة')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             ...carDetails.entries.map((entry) {
//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         entry.key,
//                         style: const TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                     ),
//                     Expanded(
//                       child: Text(
//                         _formatNumber(entry.value),
//                         textAlign: TextAlign.end,
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//             Padding(
//               padding: const EdgeInsets.only(top: 20.0),
//               child: ElevatedButton(
//                 onPressed: moveToExpired,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   foregroundColor: Colors.white,
//                   minimumSize: const Size(double.infinity, 50),
//                 ),
//                 child: const Text("نقل إلى الأقساط المنتهية"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatNumber(dynamic value) {
//     return value is num ? value.toStringAsFixed(2) : value.toString();
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/Expired_grce_customer.dart';

class EX_GraceShowEdit extends StatefulWidget {
  final String customerId;
  final Map<String, dynamic> carDetails;
  final VoidCallback moveToExpired;

  const EX_GraceShowEdit({
    super.key,
    required this.customerId,
    required this.carDetails,
    required this.moveToExpired,
  });

  @override
  _GraceShowEditState createState() => _GraceShowEditState();
}

class _GraceShowEditState extends State<EX_GraceShowEdit> {
  late TextEditingController customerNameController;
  late TextEditingController carTypeController;
  late TextEditingController modelController;
  late TextEditingController specificationsController;
  late TextEditingController ownerController;
  late TextEditingController notesController;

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
  }

  @override
  void dispose() {
    customerNameController.dispose();
    carTypeController.dispose();
    modelController.dispose();
    specificationsController.dispose();
    ownerController.dispose();
    notesController.dispose();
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
          .collection("ex_grace")
          .doc(widget.customerId)
          .update({
            "customer_name": customerNameController.text,
            "car_type": carTypeController.text,
            "model": modelController.text,
            "specifications": specificationsController.text,
            "owner": ownerController.text,
            "notes": notesController.text,
          });

      setState(() {
        isSaving = false;
        isEditing = false;
        showSuccessDialog = true;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ExpiredGrceCustomer()),
          );
        }
      });
    } catch (e) {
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
        title: const Text('تفاصيل المهلة'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditing),
          // IconButton(
          //   icon: const Icon(Icons.delete, color: Colors.red),
          //   onPressed: widget.moveToExpired,
          // ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildEditableRow("اسم العميل", customerNameController),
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
                        style: const TextStyle(fontSize: 18),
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
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'جاري التوجيه إلى صفحة عملاء المهلة المنتهية...',
                      style: TextStyle(fontSize: 16),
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

  TableCell _buildTableCell(String text, {bool isHeader = false}) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Text(
          text,
          style: TextStyle(
            fontSize: isHeader ? 20 : 22,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
            color: isHeader ? Colors.blue.shade800 : Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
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
