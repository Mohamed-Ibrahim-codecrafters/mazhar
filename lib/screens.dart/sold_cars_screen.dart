// // // import 'package:flutter/material.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:su_hesapey25/screens.dart/go_sold.dart';

// // // class SoldCarsScreen extends StatefulWidget {
// // //   const SoldCarsScreen({super.key});

// // //   @override
// // //   _SoldCarsScreenState createState() => _SoldCarsScreenState();
// // // }

// // // class _SoldCarsScreenState extends State<SoldCarsScreen> {
// // //   List<Map<String, dynamic>> soldCars = [];
// // //   bool isSaving = false;
// // //   bool showSuccessDialog = false;
// // //   int? editingIndex;
// // //   List<String> docIds = [];
// // //   final Map<String, TextEditingController> _controllers = {};

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadData();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _controllers.values.forEach((controller) => controller.dispose());
// // //     super.dispose();
// // //   }

// // //   Future<void> _saveData() async {
// // //     if (isSaving) return;

// // //     setState(() {
// // //       isSaving = true;
// // //     });

// // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // //     try {
// // //       final querySnapshot = await firestore.collection("sold_cars").get();
// // //       for (final doc in querySnapshot.docs) {
// // //         await doc.reference.delete();
// // //       }

// // //       for (var i = 0; i < soldCars.length; i++) {
// // //         if (i == soldCars.length - 1 && _isRowEmpty(soldCars[i])) {
// // //           continue;
// // //         }

// // //         await firestore.collection("sold_cars").add({
// // //           ...soldCars[i],
// // //           "timestamp": FieldValue.serverTimestamp(),
// // //         });
// // //       }

// // //       setState(() {
// // //         showSuccessDialog = true;
// // //         isSaving = false;
// // //         editingIndex = null;
// // //       });

// // //       Future.delayed(const Duration(seconds: 1), () {
// // //         if (mounted) {
// // //           Navigator.pushReplacement(
// // //             context,
// // //             MaterialPageRoute(builder: (context) => Go_Sold()),
// // //           );
// // //         }
// // //       });
// // //     } catch (e) {
// // //       setState(() {
// // //         isSaving = false;
// // //       });
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
// // //       );
// // //     }
// // //   }

// // //   bool _isRowEmpty(Map<String, dynamic> row) {
// // //     return (row['نوع السيارة']?.toString() ?? '').isEmpty &&
// // //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// // //         (row['الموديل']?.toString() ?? '').isEmpty &&
// // //         (row['السعر']?.toString() ?? '').isEmpty &&
// // //         (row['العدد']?.toString() ?? '').isEmpty &&
// // //         (row['المالك']?.toString() ?? '').isEmpty;
// // //   }

// // //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// // //     return (row['نوع السيارة']?.toString() ?? '').isNotEmpty ||
// // //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// // //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// // //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// // //         (row['المالك']?.toString() ?? '').isNotEmpty;
// // //   }

// // //   void _loadData() async {
// // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // //     try {
// // //       QuerySnapshot querySnapshot =
// // //           await firestore.collection("sold_cars").get();
// // //       List<Map<String, dynamic>> loadedCars = [];
// // //       docIds.clear();

// // //       for (var doc in querySnapshot.docs) {
// // //         loadedCars.add({
// // //           'id': doc.id,
// // //           'المسلسل': doc['المسلسل']?.toString() ?? '',
// // //           'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
// // //           'المواصفات': doc['المواصفات']?.toString() ?? '',
// // //           'الموديل': doc['الموديل']?.toString() ?? '',
// // //           'السعر': doc['السعر']?.toString() ?? '',
// // //           'العدد': doc['العدد']?.toString() ?? '',
// // //           'الإجمالي': doc['الإجمالي']?.toString() ?? '0',
// // //           'المالك': doc['المالك']?.toString() ?? '',
// // //         });
// // //         docIds.add(doc.id);
// // //       }

// // //       loadedCars.sort((a, b) {
// // //         int aSerial = int.tryParse(a['المسلسل'] ?? '0') ?? 0;
// // //         int bSerial = int.tryParse(b['المسلسل'] ?? '0') ?? 0;
// // //         return aSerial.compareTo(bSerial);
// // //       });

// // //       // نضيف دائمًا صفًا فارغًا في النهاية
// // //       loadedCars.add({
// // //         'id': null,
// // //         'المسلسل': (loadedCars.length + 1).toString(),
// // //         'نوع السيارة': '',
// // //         'المواصفات': '',
// // //         'الموديل': '',
// // //         'السعر': '',
// // //         'العدد': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //       });

// // //       setState(() {
// // //         soldCars = loadedCars;
// // //       });
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("❌ حدث خطأ أثناء تحميل البيانات: $e")),
// // //       );
// // //     }
// // //   }

// // //   void _onCellChanged(int rowIndex, String key, String value) {
// // //     setState(() {
// // //       soldCars[rowIndex][key] = value;

// // //       if (key == 'السعر' || key == 'العدد') {
// // //         _updateTotal(rowIndex);
// // //       }

// // //       // إذا كان هذا هو الصف الأخير ويتم تحريره، نضيف صفًا جديدًا
// // //       if (rowIndex == soldCars.length - 1 &&
// // //           _isRowBeingEdited(soldCars[rowIndex])) {
// // //         soldCars.add({
// // //           'id': null,
// // //           'المسلسل': (soldCars.length + 1).toString(),
// // //           'نوع السيارة': '',
// // //           'المواصفات': '',
// // //           'الموديل': '',
// // //           'السعر': '',
// // //           'العدد': '',
// // //           'الإجمالي': '0',
// // //           'المالك': '',
// // //         });
// // //       }
// // //     });
// // //   }

// // //   void _enableEditing(int index) {
// // //     setState(() {
// // //       editingIndex = index;
// // //     });
// // //   }

// // //   void _cancelEditing() {
// // //     setState(() {
// // //       editingIndex = null;
// // //     });
// // //   }

// // //   Future<void> _deleteRow(int index) async {
// // //     if (soldCars[index]['id'] != null) {
// // //       try {
// // //         await FirebaseFirestore.instance
// // //             .collection("sold_cars")
// // //             .doc(soldCars[index]['id'])
// // //             .delete();

// // //         ScaffoldMessenger.of(
// // //           context,
// // //         ).showSnackBar(SnackBar(content: Text("تم حذف الصف بنجاح")));
// // //       } catch (e) {
// // //         ScaffoldMessenger.of(
// // //           context,
// // //         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
// // //         return;
// // //       }
// // //     }

// // //     setState(() {
// // //       soldCars.removeAt(index);

// // //       // تحديث الأرقام التسلسلية
// // //       for (int i = 0; i < soldCars.length; i++) {
// // //         soldCars[i]['المسلسل'] = (i + 1).toString();
// // //       }

// // //       // التأكد من وجود صف فارغ في النهاية
// // //       if (_isRowEmpty(soldCars.last)) return;

// // //       soldCars.add({
// // //         'id': null,
// // //         'المسلسل': (soldCars.length + 1).toString(),
// // //         'نوع السيارة': '',
// // //         'المواصفات': '',
// // //         'الموديل': '',
// // //         'السعر': '',
// // //         'العدد': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //       });
// // //     });
// // //   }

// // //   void _updateTotal(int rowIndex) {
// // //     double price =
// // //         double.tryParse(soldCars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// // //     int quantity =
// // //         int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// // //     double total = price * quantity;
// // //     setState(() {
// // //       soldCars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);
// // //     });
// // //   }

// // //   int _calculateTotalQuantity() {
// // //     return soldCars.fold(0, (sum, row) {
// // //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// // //     });
// // //   }

// // //   double _calculateTotalValue() {
// // //     return soldCars.fold(0.0, (sum, row) {
// // //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// // //     });
// // //   }

// // //   double _calculateGrandTotal() {
// // //     return soldCars.fold(0.0, (sum, row) {
// // //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// // //     });
// // //   }

// // //   void _confirmDelete(int index) {
// // //     showDialog(
// // //       context: context,
// // //       builder:
// // //           (context) => AlertDialog(
// // //             title: Text("تأكيد الحذف"),
// // //             content: Text(
// // //               "هل أنت متأكد أنك تريد حذف هذا الصف؟",
// // //               style: TextStyle(fontSize: 20),
// // //             ),
// // //             actions: [
// // //               TextButton(
// // //                 onPressed: () => Navigator.pop(context),
// // //                 child: Text(
// // //                   "إلغاء",
// // //                   style: TextStyle(fontSize: 16, color: Colors.blue),
// // //                 ),
// // //               ),
// // //               TextButton(
// // //                 onPressed: () {
// // //                   Navigator.pop(context);
// // //                   _deleteRow(index);
// // //                 },
// // //                 child: Text(
// // //                   "حذف",
// // //                   style: TextStyle(fontSize: 16, color: Colors.red),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: const Text('المبيعات', style: TextStyle(color: Colors.white)),
// // //         backgroundColor: Colors.blue.shade800,
// // //         iconTheme: const IconThemeData(color: Colors.white),
// // //         leading: BackButton(color: Colors.white),
// // //       ),
// // //       body: Stack(
// // //         children: [
// // //           Column(
// // //             children: [
// // //               Expanded(
// // //                 child: Padding(
// // //                   padding: const EdgeInsets.all(10.0),
// // //                   child: Column(
// // //                     crossAxisAlignment: CrossAxisAlignment.start,
// // //                     children: [
// // //                       const Text(
// // //                         'إدارة السيارات المباعة',
// // //                         style: TextStyle(
// // //                           fontSize: 22,
// // //                           fontWeight: FontWeight.bold,
// // //                           color: Colors.blue,
// // //                         ),
// // //                       ),
// // //                       const SizedBox(height: 10),
// // //                       Expanded(
// // //                         child: Container(
// // //                           decoration: BoxDecoration(
// // //                             border: Border.all(color: Colors.grey.shade400),
// // //                             borderRadius: BorderRadius.circular(8),
// // //                           ),
// // //                           child: Column(
// // //                             children: [
// // //                               Container(
// // //                                 color: Colors.grey.shade300,
// // //                                 padding: const EdgeInsets.symmetric(
// // //                                   vertical: 10,
// // //                                 ),
// // //                                 child: Row(
// // //                                   children: [
// // //                                     const SizedBox(width: 80),
// // //                                     ...soldCars.isNotEmpty
// // //                                         ? soldCars.first.keys
// // //                                             .where((key) => key != 'id')
// // //                                             .map((key) => _buildHeaderCell(key))
// // //                                             .toList()
// // //                                         : [],
// // //                                   ],
// // //                                 ),
// // //                               ),
// // //                               Expanded(
// // //                                 child: ListView.builder(
// // //                                   itemCount: soldCars.length,
// // //                                   itemBuilder: (context, index) {
// // //                                     bool isSavedRow =
// // //                                         index < soldCars.length - 1;
// // //                                     bool isEditing = editingIndex == index;

// // //                                     return Container(
// // //                                       decoration: BoxDecoration(
// // //                                         border: Border(
// // //                                           bottom: BorderSide(
// // //                                             color: Colors.grey.shade300,
// // //                                             width: 1,
// // //                                           ),
// // //                                         ),
// // //                                         color:
// // //                                             isSavedRow
// // //                                                 ? Colors.grey.shade50
// // //                                                 : Colors.white,
// // //                                       ),
// // //                                       child: Row(
// // //                                         children: [
// // //                                           if (isSavedRow)
// // //                                             Container(
// // //                                               width: 80,
// // //                                               child: Row(
// // //                                                 mainAxisAlignment:
// // //                                                     MainAxisAlignment.center,
// // //                                                 children: [
// // //                                                   isEditing
// // //                                                       ? IconButton(
// // //                                                         icon: Icon(
// // //                                                           Icons.check,
// // //                                                           color: Colors.green,
// // //                                                         ),
// // //                                                         onPressed:
// // //                                                             _cancelEditing,
// // //                                                       )
// // //                                                       : IconButton(
// // //                                                         icon: Icon(
// // //                                                           Icons.edit,
// // //                                                           color: Colors.blue,
// // //                                                         ),
// // //                                                         onPressed:
// // //                                                             () =>
// // //                                                                 _enableEditing(
// // //                                                                   index,
// // //                                                                 ),
// // //                                                       ),
// // //                                                   IconButton(
// // //                                                     icon: Icon(
// // //                                                       Icons.delete,
// // //                                                       color: Colors.red,
// // //                                                     ),
// // //                                                     onPressed:
// // //                                                         () => _confirmDelete(
// // //                                                           index,
// // //                                                         ),
// // //                                                   ),
// // //                                                 ],
// // //                                               ),
// // //                                             ),
// // //                                           ...soldCars[index].keys
// // //                                               .where((key) => key != 'id')
// // //                                               .map((key) {
// // //                                                 String controllerKey =
// // //                                                     '${index}_$key';
// // //                                                 if (!_controllers.containsKey(
// // //                                                   controllerKey,
// // //                                                 )) {
// // //                                                   _controllers[controllerKey] =
// // //                                                       TextEditingController(
// // //                                                         text:
// // //                                                             soldCars[index][key]
// // //                                                                 ?.toString() ??
// // //                                                             '',
// // //                                                       );
// // //                                                 }

// // //                                                 return _buildEditableCell(
// // //                                                   index,
// // //                                                   key,
// // //                                                   key != 'المالك',
// // //                                                   isSavedRow: isSavedRow,
// // //                                                   isEditing: isEditing,
// // //                                                   controller:
// // //                                                       _controllers[controllerKey]!,
// // //                                                 );
// // //                                               })
// // //                                               .toList(),
// // //                                         ],
// // //                                       ),
// // //                                     );
// // //                                   },
// // //                                 ),
// // //                               ),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ),
// // //               Container(
// // //                 padding: const EdgeInsets.symmetric(
// // //                   vertical: 10,
// // //                   horizontal: 20,
// // //                 ),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.white,
// // //                   boxShadow: [
// // //                     BoxShadow(
// // //                       color: Colors.black26,
// // //                       blurRadius: 5,
// // //                       offset: const Offset(0, -2),
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 child: Row(
// // //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                   children: [
// // //                     _buildSummaryCard(
// // //                       'إجمالي العدد',
// // //                       _calculateTotalQuantity().toString(),
// // //                     ),
// // //                     // _buildSummaryCard(
// // //                     //   'إجمالي القيم',
// // //                     //   _calculateTotalValue().toString(),
// // //                     // ),
// // //                     _buildSummaryCard(
// // //                       'مجموع الكل',
// // //                       _calculateGrandTotal().toString(),
// // //                     ),
// // //                     FloatingActionButton(
// // //                       onPressed: isSaving ? null : _confirmSave,
// // //                       backgroundColor: isSaving ? Colors.grey : Colors.red,
// // //                       child:
// // //                           isSaving
// // //                               ? CircularProgressIndicator(color: Colors.white)
// // //                               : Icon(Icons.save, color: Colors.white),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ],
// // //           ),

// // //           if (isSaving) Center(child: CircularProgressIndicator()),

// // //           if (showSuccessDialog)
// // //             Center(
// // //               child: Container(
// // //                 padding: EdgeInsets.all(20),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.white,
// // //                   borderRadius: BorderRadius.circular(15),
// // //                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
// // //                 ),
// // //                 child: Column(
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     Icon(Icons.check_circle, color: Colors.green, size: 50),
// // //                     SizedBox(height: 15),
// // //                     Text(
// // //                       'تم الحفظ بنجاح ☺',
// // //                       style: TextStyle(
// // //                         fontSize: 20,
// // //                         fontWeight: FontWeight.bold,
// // //                       ),
// // //                     ),
// // //                     SizedBox(height: 10),
// // //                     Text(
// // //                       'سيتم الانتقال الآن...',
// // //                       style: TextStyle(fontSize: 16),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHeaderCell(String title) {
// // //     return Expanded(
// // //       child: Container(
// // //         decoration: BoxDecoration(
// // //           border: Border(right: BorderSide(color: Colors.black, width: 1.5)),
// // //         ),
// // //         padding: const EdgeInsets.symmetric(vertical: 10),
// // //         child: Text(
// // //           title,
// // //           style: const TextStyle(
// // //             fontSize: 20,
// // //             color: Colors.black,
// // //             fontWeight: FontWeight.bold,
// // //           ),
// // //           textAlign: TextAlign.center,
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildEditableCell(
// // //     int index,
// // //     String key,
// // //     bool hasBorder, {
// // //     required bool isSavedRow,
// // //     required bool isEditing,
// // //     required TextEditingController controller,
// // //   }) {
// // //     bool actuallyEditable = !isSavedRow || isEditing;

// // //     return Expanded(
// // //       child: Container(
// // //         decoration: BoxDecoration(
// // //           border:
// // //               hasBorder
// // //                   ? Border(right: BorderSide(color: Colors.black, width: 1.5))
// // //                   : null,
// // //         ),
// // //         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
// // //         child:
// // //             key == 'المسلسل' || key == 'الإجمالي'
// // //                 ? Text(
// // //                   soldCars[index][key]?.toString() ?? '',
// // //                   textAlign: TextAlign.center,
// // //                   style: TextStyle(
// // //                     fontWeight: FontWeight.bold,
// // //                     fontSize: 20,
// // //                     color:
// // //                         isSavedRow && !isEditing
// // //                             ? const Color.fromARGB(255, 0, 0, 0)
// // //                             : Colors.black,
// // //                   ),
// // //                 )
// // //                 : TextFormField(
// // //                   key: ValueKey('${index}_$key'),
// // //                   controller: controller,
// // //                   textAlign: TextAlign.center,
// // //                   style: const TextStyle(
// // //                     fontSize: 20,
// // //                     color: Colors.black,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                   decoration: const InputDecoration(
// // //                     border: InputBorder.none,
// // //                     isDense: true,
// // //                     contentPadding: EdgeInsets.zero,
// // //                   ),
// // //                   enabled: actuallyEditable,
// // //                   onChanged: (value) {
// // //                     _onCellChanged(index, key, value);
// // //                   },
// // //                 ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildSummaryCard(String title, String value) {
// // //     return Container(
// // //       width: MediaQuery.of(context).size.width * 0.3,
// // //       padding: const EdgeInsets.all(15),
// // //       decoration: BoxDecoration(
// // //         color: Colors.blue.shade800,
// // //         borderRadius: BorderRadius.circular(10),
// // //       ),
// // //       child: Column(
// // //         children: [
// // //           Text(
// // //             title,
// // //             style: const TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 16,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //           const SizedBox(height: 5),
// // //           Text(
// // //             value,
// // //             style: const TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 18,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   void _confirmSave() {
// // //     showDialog(
// // //       context: context,
// // //       builder:
// // //           (context) => AlertDialog(
// // //             title: Text("تأكيد الحفظ"),
// // //             content: Text(
// // //               "هل أنت متأكد أنك تريد حفظ البيانات؟",
// // //               style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
// // //             ),
// // //             actions: [
// // //               TextButton(
// // //                 onPressed: () => Navigator.pop(context),
// // //                 child: Text(
// // //                   "إلغاء",
// // //                   style: TextStyle(
// // //                     fontSize: 18,
// // //                     color: Colors.red,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                 ),
// // //               ),
// // //               TextButton(
// // //                 onPressed: () {
// // //                   Navigator.pop(context);
// // //                   _saveData();
// // //                 },
// // //                 child: Text(
// // //                   "حفظ",
// // //                   style: TextStyle(
// // //                     fontSize: 18,
// // //                     color: Colors.green,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //     );
// // //   }
// // // }

// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:su_hesapey25/screens.dart/go_sold.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class SoldCarsScreen extends StatefulWidget {
// //   const SoldCarsScreen({super.key});

// //   @override
// //   _SoldCarsScreenState createState() => _SoldCarsScreenState();
// // }

// // class _SoldCarsScreenState extends State<SoldCarsScreen> {
// //   List<Map<String, dynamic>> soldCars = [];
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;
// //   int? editingIndex;
// //   List<String> docIds = [];
// //   final Map<String, TextEditingController> _controllers = {};
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     _controllers.values.forEach((controller) => controller.dispose());
// //     super.dispose();
// //   }

// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       setState(() {
// //         _arabicFont = pdfLib.Font.ttf(fontData);
// //       });
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //     }
// //   }

// //   Future<void> generateSoldCarsPDF(List<Map<String, dynamic>> cars) async {
// //     if (_arabicFont == null) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     setState(() {
// //       _isGeneratingPdf = true;
// //     });

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //       );

// //       // إضافة صفحة الإحصاءات العامة
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfSummaryPage(cars)],
// //         ),
// //       );

// //       // إضافة صفحة الجدول التفصيلي (تم تغييرها إلى portrait مع ضبط أعمدة الجدول)
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfTablePage(cars)],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'كشف_السيارات_المباعة_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       setState(() {
// //         _isGeneratingPdf = false;
// //       });
// //     }
// //   }

// //   pdfLib.Widget _buildPdfSummaryPage(List<Map<String, dynamic>> cars) {
// //     int totalQuantity = _calculateTotalQuantity();
// //     double grandTotal = _calculateGrandTotal();

// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             'إدارة المبيعات',
// //             style: pdfLib.TextStyle(
// //               fontSize: 24,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 10),
// //           pdfLib.Text(
// //             'السيارات المباعة',
// //             style: pdfLib.TextStyle(fontSize: 20, font: _arabicFont),
// //           ),
// //           pdfLib.SizedBox(height: 30),

// //           // إحصاءات المبيعات
// //           pdfLib.Row(
// //             mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
// //             children: [
// //               _buildPdfStatCard('إجمالي العدد', totalQuantity.toString()),
// //               _buildPdfStatCard('مجموع الكل', grandTotal.toStringAsFixed(2)),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfStatCard(String title, String value) {
// //     return pdfLib.Container(
// //       width: 200,
// //       height: 100,
// //       decoration: pdfLib.BoxDecoration(
// //         color: PdfColors.blue800,
// //         borderRadius: pdfLib.BorderRadius.circular(10),
// //       ),
// //       padding: const pdfLib.EdgeInsets.all(15),
// //       child: pdfLib.Column(
// //         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             title,
// //             style: pdfLib.TextStyle(
// //               color: PdfColors.white,
// //               fontSize: 16,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 5),
// //           pdfLib.Text(
// //             value,
// //             style: pdfLib.TextStyle(
// //               color: PdfColors.white,
// //               fontSize: 18,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfTablePage(List<Map<String, dynamic>> cars) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         children: [
// //           pdfLib.Text(
// //             'تفاصيل السيارات المباعة',
// //             style: pdfLib.TextStyle(
// //               fontSize: 20,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(0.1), // المسلسل
// //               1: pdfLib.FlexColumnWidth(0.2), // نوع السيارة
// //               2: pdfLib.FlexColumnWidth(0.25), // المواصفات
// //               3: pdfLib.FlexColumnWidth(0.15), // الموديل
// //               4: pdfLib.FlexColumnWidth(0.15), // السعر
// //               5: pdfLib.FlexColumnWidth(0.1), // العدد
// //               6: pdfLib.FlexColumnWidth(0.15), // الإجمالي
// //               7: pdfLib.FlexColumnWidth(0.15), // المالك
// //             },
// //             children: [
// //               // رأس الجدول
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //                 children: [
// //                   _buildPdfHeaderCell('م'),
// //                   _buildPdfHeaderCell('نوع السيارة'),
// //                   _buildPdfHeaderCell('المواصفات'),
// //                   _buildPdfHeaderCell('الموديل'),
// //                   _buildPdfHeaderCell('السعر'),
// //                   _buildPdfHeaderCell('العدد'),
// //                   _buildPdfHeaderCell('الإجمالي'),
// //                   _buildPdfHeaderCell('المالك'),
// //                 ],
// //               ),
// //               // بيانات الجدول
// //               ...cars
// //                   .map(
// //                     (car) => pdfLib.TableRow(
// //                       children: [
// //                         _buildPdfDataCell(car['المسلسل']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['نوع السيارة']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
// //                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
// //                       ],
// //                     ),
// //                   )
// //                   .toList(),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text) {
// //     return pdfLib.Padding(
// //       padding: const pdfLib.EdgeInsets.all(5),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           font: _arabicFont,
// //           fontSize: 10, // تم تصغير حجم الخط ليتناسب مع الصفحة
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text) {
// //     return pdfLib.Padding(
// //       padding: const pdfLib.EdgeInsets.all(0),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           font: _arabicFont,
// //           fontSize: 10,
// //         ), // تم تصغير حجم الخط
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   Future<void> _saveData() async {
// //     if (isSaving) return;

// //     setState(() {
// //       isSaving = true;
// //     });

// //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// //     try {
// //       final querySnapshot = await firestore.collection("sold_cars").get();
// //       for (final doc in querySnapshot.docs) {
// //         await doc.reference.delete();
// //       }

// //       for (var i = 0; i < soldCars.length; i++) {
// //         if (i == soldCars.length - 1 && _isRowEmpty(soldCars[i])) {
// //           continue;
// //         }

// //         await firestore.collection("sold_cars").add({
// //           ...soldCars[i],
// //           "timestamp": FieldValue.serverTimestamp(),
// //         });
// //       }

// //       setState(() {
// //         showSuccessDialog = true;
// //         isSaving = false;
// //         editingIndex = null;
// //       });

// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted) {
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(builder: (context) => Go_Sold()),
// //           );
// //         }
// //       });
// //     } catch (e) {
// //       setState(() {
// //         isSaving = false;
// //       });
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
// //       );
// //     }
// //   }

// //   bool _isRowEmpty(Map<String, dynamic> row) {
// //     return (row['نوع السيارة']?.toString() ?? '').isEmpty &&
// //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// //         (row['الموديل']?.toString() ?? '').isEmpty &&
// //         (row['السعر']?.toString() ?? '').isEmpty &&
// //         (row['العدد']?.toString() ?? '').isEmpty &&
// //         (row['المالك']?.toString() ?? '').isEmpty;
// //   }

// //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// //     return (row['نوع السيارة']?.toString() ?? '').isNotEmpty ||
// //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// //         (row['المالك']?.toString() ?? '').isNotEmpty;
// //   }

// //   void _loadData() async {
// //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// //     try {
// //       QuerySnapshot querySnapshot =
// //           await firestore.collection("sold_cars").get();
// //       List<Map<String, dynamic>> loadedCars = [];
// //       docIds.clear();

// //       for (var doc in querySnapshot.docs) {
// //         loadedCars.add({
// //           'id': doc.id,
// //           'المسلسل': doc['المسلسل']?.toString() ?? '',
// //           'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
// //           'المواصفات': doc['المواصفات']?.toString() ?? '',
// //           'الموديل': doc['الموديل']?.toString() ?? '',
// //           'السعر': doc['السعر']?.toString() ?? '',
// //           'العدد': doc['العدد']?.toString() ?? '',
// //           'الإجمالي': doc['الإجمالي']?.toString() ?? '0',
// //           'المالك': doc['المالك']?.toString() ?? '',
// //         });
// //         docIds.add(doc.id);
// //       }

// //       loadedCars.sort((a, b) {
// //         int aSerial = int.tryParse(a['المسلسل'] ?? '0') ?? 0;
// //         int bSerial = int.tryParse(b['المسلسل'] ?? '0') ?? 0;
// //         return aSerial.compareTo(bSerial);
// //       });

// //       // نضيف دائمًا صفًا فارغًا في النهاية
// //       loadedCars.add({
// //         'id': null,
// //         'المسلسل': (loadedCars.length + 1).toString(),
// //         'نوع السيارة': '',
// //         'المواصفات': '',
// //         'الموديل': '',
// //         'السعر': '',
// //         'العدد': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //       });

// //       setState(() {
// //         soldCars = loadedCars;
// //       });
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("❌ حدث خطأ أثناء تحميل البيانات: $e")),
// //       );
// //     }
// //   }

// //   void _onCellChanged(int rowIndex, String key, String value) {
// //     setState(() {
// //       soldCars[rowIndex][key] = value;

// //       if (key == 'السعر' || key == 'العدد') {
// //         _updateTotal(rowIndex);
// //       }

// //       // إذا كان هذا هو الصف الأخير ويتم تحريره، نضيف صفًا جديدًا
// //       if (rowIndex == soldCars.length - 1 &&
// //           _isRowBeingEdited(soldCars[rowIndex])) {
// //         soldCars.add({
// //           'id': null,
// //           'المسلسل': (soldCars.length + 1).toString(),
// //           'نوع السيارة': '',
// //           'المواصفات': '',
// //           'الموديل': '',
// //           'السعر': '',
// //           'العدد': '',
// //           'الإجمالي': '0',
// //           'المالك': '',
// //         });
// //       }
// //     });
// //   }

// //   void _enableEditing(int index) {
// //     setState(() {
// //       editingIndex = index;
// //     });
// //   }

// //   void _cancelEditing() {
// //     setState(() {
// //       editingIndex = null;
// //     });
// //   }

// //   Future<void> _deleteRow(int index) async {
// //     if (soldCars[index]['id'] != null) {
// //       try {
// //         await FirebaseFirestore.instance
// //             .collection("sold_cars")
// //             .doc(soldCars[index]['id'])
// //             .delete();

// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("تم حذف الصف بنجاح")));
// //       } catch (e) {
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
// //         return;
// //       }
// //     }

// //     setState(() {
// //       soldCars.removeAt(index);

// //       // تحديث الأرقام التسلسلية
// //       for (int i = 0; i < soldCars.length; i++) {
// //         soldCars[i]['المسلسل'] = (i + 1).toString();
// //       }

// //       // التأكد من وجود صف فارغ في النهاية
// //       if (_isRowEmpty(soldCars.last)) return;

// //       soldCars.add({
// //         'id': null,
// //         'المسلسل': (soldCars.length + 1).toString(),
// //         'نوع السيارة': '',
// //         'المواصفات': '',
// //         'الموديل': '',
// //         'السعر': '',
// //         'العدد': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //       });
// //     });
// //   }

// //   void _updateTotal(int rowIndex) {
// //     double price =
// //         double.tryParse(soldCars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// //     int quantity =
// //         int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// //     double total = price * quantity;
// //     setState(() {
// //       soldCars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);
// //     });
// //   }

// //   int _calculateTotalQuantity() {
// //     return soldCars.fold(0, (sum, row) {
// //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// //     });
// //   }

// //   double _calculateTotalValue() {
// //     return soldCars.fold(0.0, (sum, row) {
// //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// //     });
// //   }

// //   double _calculateGrandTotal() {
// //     return soldCars.fold(0.0, (sum, row) {
// //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// //     });
// //   }

// //   void _confirmDelete(int index) {
// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: Text("تأكيد الحذف"),
// //             content: Text(
// //               "هل أنت متأكد أنك تريد حذف هذا الصف؟",
// //               style: TextStyle(fontSize: 20),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: Text(
// //                   "إلغاء",
// //                   style: TextStyle(fontSize: 16, color: Colors.blue),
// //                 ),
// //               ),
// //               TextButton(
// //                 onPressed: () {
// //                   Navigator.pop(context);
// //                   _deleteRow(index);
// //                 },
// //                 child: Text(
// //                   "حذف",
// //                   style: TextStyle(fontSize: 16, color: Colors.red),
// //                 ),
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('المبيعات', style: TextStyle(color: Colors.white)),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         leading: BackButton(color: Colors.white),
// //         actions: [
// //           IconButton(
// //             icon: Icon(Icons.picture_as_pdf, color: Colors.white),
// //             onPressed:
// //                 _isGeneratingPdf
// //                     ? null
// //                     : () async {
// //                       final filteredCars =
// //                           soldCars.where((car) => car['id'] != null).toList();
// //                       await generateSoldCarsPDF(filteredCars);
// //                     },
// //             tooltip: 'تصدير إلى PDF',
// //           ),
// //         ],
// //       ),
// //       body: Stack(
// //         children: [
// //           Column(
// //             children: [
// //               Expanded(
// //                 child: Padding(
// //                   padding: const EdgeInsets.all(10.0),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       const Text(
// //                         'إدارة السيارات المباعة',
// //                         style: TextStyle(
// //                           fontSize: 22,
// //                           fontWeight: FontWeight.bold,
// //                           color: Colors.blue,
// //                         ),
// //                       ),
// //                       const SizedBox(height: 10),
// //                       Expanded(
// //                         child: Container(
// //                           decoration: BoxDecoration(
// //                             border: Border.all(color: Colors.grey.shade400),
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                           child: Column(
// //                             children: [
// //                               Container(
// //                                 color: Colors.grey.shade300,
// //                                 padding: const EdgeInsets.symmetric(
// //                                   vertical: 10,
// //                                 ),
// //                                 child: Row(
// //                                   children: [
// //                                     const SizedBox(width: 80),
// //                                     ...soldCars.isNotEmpty
// //                                         ? soldCars.first.keys
// //                                             .where((key) => key != 'id')
// //                                             .map((key) => _buildHeaderCell(key))
// //                                             .toList()
// //                                         : [],
// //                                   ],
// //                                 ),
// //                               ),
// //                               Expanded(
// //                                 child: ListView.builder(
// //                                   itemCount: soldCars.length,
// //                                   itemBuilder: (context, index) {
// //                                     bool isSavedRow =
// //                                         index < soldCars.length - 1;
// //                                     bool isEditing = editingIndex == index;

// //                                     return Container(
// //                                       decoration: BoxDecoration(
// //                                         border: Border(
// //                                           bottom: BorderSide(
// //                                             color: Colors.grey.shade300,
// //                                             width: 1,
// //                                           ),
// //                                         ),
// //                                         color:
// //                                             isSavedRow
// //                                                 ? Colors.grey.shade50
// //                                                 : Colors.white,
// //                                       ),
// //                                       child: Row(
// //                                         children: [
// //                                           if (isSavedRow)
// //                                             Container(
// //                                               width: 80,
// //                                               child: Row(
// //                                                 mainAxisAlignment:
// //                                                     MainAxisAlignment.center,
// //                                                 children: [
// //                                                   isEditing
// //                                                       ? IconButton(
// //                                                         icon: Icon(
// //                                                           Icons.check,
// //                                                           color: Colors.green,
// //                                                         ),
// //                                                         onPressed:
// //                                                             _cancelEditing,
// //                                                       )
// //                                                       : IconButton(
// //                                                         icon: Icon(
// //                                                           Icons.edit,
// //                                                           color: Colors.blue,
// //                                                         ),
// //                                                         onPressed:
// //                                                             () =>
// //                                                                 _enableEditing(
// //                                                                   index,
// //                                                                 ),
// //                                                       ),
// //                                                   IconButton(
// //                                                     icon: Icon(
// //                                                       Icons.delete,
// //                                                       color: Colors.red,
// //                                                     ),
// //                                                     onPressed:
// //                                                         () => _confirmDelete(
// //                                                           index,
// //                                                         ),
// //                                                   ),
// //                                                 ],
// //                                               ),
// //                                             ),
// //                                           ...soldCars[index].keys
// //                                               .where((key) => key != 'id')
// //                                               .map((key) {
// //                                                 String controllerKey =
// //                                                     '${index}_$key';
// //                                                 if (!_controllers.containsKey(
// //                                                   controllerKey,
// //                                                 )) {
// //                                                   _controllers[controllerKey] =
// //                                                       TextEditingController(
// //                                                         text:
// //                                                             soldCars[index][key]
// //                                                                 ?.toString() ??
// //                                                             '',
// //                                                       );
// //                                                 }

// //                                                 return _buildEditableCell(
// //                                                   index,
// //                                                   key,
// //                                                   key != 'المالك',
// //                                                   isSavedRow: isSavedRow,
// //                                                   isEditing: isEditing,
// //                                                   controller:
// //                                                       _controllers[controllerKey]!,
// //                                                 );
// //                                               })
// //                                               .toList(),
// //                                         ],
// //                                       ),
// //                                     );
// //                                   },
// //                                 ),
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //               Container(
// //                 padding: const EdgeInsets.symmetric(
// //                   vertical: 10,
// //                   horizontal: 20,
// //                 ),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.black26,
// //                       blurRadius: 5,
// //                       offset: const Offset(0, -2),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Row(
// //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                   children: [
// //                     _buildSummaryCard(
// //                       'إجمالي العدد',
// //                       _calculateTotalQuantity().toString(),
// //                     ),
// //                     _buildSummaryCard(
// //                       'مجموع الكل',
// //                       _calculateGrandTotal().toStringAsFixed(2),
// //                     ),
// //                     FloatingActionButton(
// //                       onPressed: isSaving ? null : _confirmSave,
// //                       backgroundColor: isSaving ? Colors.grey : Colors.red,
// //                       child:
// //                           isSaving
// //                               ? CircularProgressIndicator(color: Colors.white)
// //                               : Icon(Icons.save, color: Colors.white),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),

// //           if (isSaving) Center(child: CircularProgressIndicator()),

// //           if (showSuccessDialog)
// //             Center(
// //               child: Container(
// //                 padding: EdgeInsets.all(20),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(15),
// //                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Icon(Icons.check_circle, color: Colors.green, size: 50),
// //                     SizedBox(height: 15),
// //                     Text(
// //                       'تم الحفظ بنجاح ☺',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                     SizedBox(height: 10),
// //                     Text(
// //                       'سيتم الانتقال الآن...',
// //                       style: TextStyle(fontSize: 16),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),

// //           if (_isGeneratingPdf)
// //             Container(
// //               color: Colors.black.withOpacity(0.5),
// //               child: Center(
// //                 child: Column(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     const CircularProgressIndicator(
// //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// //                       strokeWidth: 5,
// //                     ),
// //                     const SizedBox(height: 20),
// //                     const Text(
// //                       'جارٍ إنشاء الملف... من فضلك انتظر',
// //                       style: TextStyle(
// //                         color: Colors.white,
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeaderCell(String title) {
// //     return Expanded(
// //       child: Container(
// //         decoration: BoxDecoration(
// //           border: Border(right: BorderSide(color: Colors.black, width: 1.5)),
// //         ),
// //         padding: const EdgeInsets.symmetric(vertical: 10),
// //         child: Text(
// //           title,
// //           style: const TextStyle(
// //             fontSize: 20,
// //             color: Colors.black,
// //             fontWeight: FontWeight.bold,
// //           ),
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildEditableCell(
// //     int index,
// //     String key,
// //     bool hasBorder, {
// //     required bool isSavedRow,
// //     required bool isEditing,
// //     required TextEditingController controller,
// //   }) {
// //     bool actuallyEditable = !isSavedRow || isEditing;

// //     return Expanded(
// //       child: Container(
// //         decoration: BoxDecoration(
// //           border:
// //               hasBorder
// //                   ? Border(right: BorderSide(color: Colors.black, width: 1.5))
// //                   : null,
// //         ),
// //         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
// //         child:
// //             key == 'المسلسل' || key == 'الإجمالي'
// //                 ? Text(
// //                   soldCars[index][key]?.toString() ?? '',
// //                   textAlign: TextAlign.center,
// //                   style: TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 20,
// //                     color:
// //                         isSavedRow && !isEditing
// //                             ? const Color.fromARGB(255, 0, 0, 0)
// //                             : Colors.black,
// //                   ),
// //                 )
// //                 : TextFormField(
// //                   key: ValueKey('${index}_$key'),
// //                   controller: controller,
// //                   textAlign: TextAlign.center,
// //                   style: const TextStyle(
// //                     fontSize: 20,
// //                     color: Colors.black,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                   decoration: const InputDecoration(
// //                     border: InputBorder.none,
// //                     isDense: true,
// //                     contentPadding: EdgeInsets.zero,
// //                   ),
// //                   enabled: actuallyEditable,
// //                   onChanged: (value) {
// //                     _onCellChanged(index, key, value);
// //                   },
// //                 ),
// //       ),
// //     );
// //   }

// //   Widget _buildSummaryCard(String title, String value) {
// //     return Container(
// //       width: MediaQuery.of(context).size.width * 0.3,
// //       padding: const EdgeInsets.all(15),
// //       decoration: BoxDecoration(
// //         color: Colors.blue.shade800,
// //         borderRadius: BorderRadius.circular(10),
// //       ),
// //       child: Column(
// //         children: [
// //           Text(
// //             title,
// //             style: const TextStyle(
// //               color: Colors.white,
// //               fontSize: 16,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //           const SizedBox(height: 5),
// //           Text(
// //             value,
// //             style: const TextStyle(
// //               color: Colors.white,
// //               fontSize: 18,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   void _confirmSave() {
// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: Text("تأكيد الحفظ"),
// //             content: Text(
// //               "هل أنت متأكد أنك تريد حفظ البيانات؟",
// //               style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: Text(
// //                   "إلغاء",
// //                   style: TextStyle(
// //                     fontSize: 18,
// //                     color: Colors.red,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ),
// //               TextButton(
// //                 onPressed: () {
// //                   Navigator.pop(context);
// //                   _saveData();
// //                 },
// //                 child: Text(
// //                   "حفظ",
// //                   style: TextStyle(
// //                     fontSize: 18,
// //                     color: Colors.green,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:su_hesapey25/screens.dart/go_sold.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';

// // class SoldCarsScreen extends StatefulWidget {
// //   const SoldCarsScreen({super.key});

// //   @override
// //   _SoldCarsScreenState createState() => _SoldCarsScreenState();
// // }

// // class _SoldCarsScreenState extends State<SoldCarsScreen> {
// //   List<Map<String, dynamic>> soldCars = [];
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;
// //   int? editingIndex;
// //   List<String> docIds = [];
// //   final Map<String, TextEditingController> _controllers = {};
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadData();
// //     _loadArabicFont();
// //   }

// //   @override
// //   void dispose() {
// //     _controllers.values.forEach((controller) => controller.dispose());
// //     super.dispose();
// //   }

// //   Future<void> _loadArabicFont() async {
// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );
// //       setState(() {
// //         _arabicFont = pdfLib.Font.ttf(fontData);
// //       });
// //     } catch (e) {
// //       debugPrint('Failed to load font: $e');
// //     }
// //   }

// //   Future<void> generateSoldCarsPDF(List<Map<String, dynamic>> cars) async {
// //     if (_arabicFont == null) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     setState(() {
// //       _isGeneratingPdf = true;
// //     });

// //     try {
// //       final pdf = pdfLib.Document(
// //         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //       );

// //       // إضافة صفحة الإحصاءات العامة
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfSummaryPage(cars)],
// //         ),
// //       );

// //       // إضافة صفحة الجدول التفصيلي (تم تغييرها إلى portrait مع ضبط أعمدة الجدول)
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfTablePage(cars)],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'كشف_السيارات_المباعة_${DateTime.now().millisecondsSinceEpoch}',
// //       );
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// //     } finally {
// //       setState(() {
// //         _isGeneratingPdf = false;
// //       });
// //     }
// //   }

// //   pdfLib.Widget _buildPdfSummaryPage(List<Map<String, dynamic>> cars) {
// //     int totalQuantity = _calculateTotalQuantity();
// //     double grandTotal = _calculateGrandTotal();

// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             'إدارة المبيعات',
// //             style: pdfLib.TextStyle(
// //               fontSize: 24,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 10),
// //           pdfLib.Text(
// //             'السيارات المباعة',
// //             style: pdfLib.TextStyle(fontSize: 20, font: _arabicFont),
// //           ),
// //           pdfLib.SizedBox(height: 30),

// //           // إحصاءات المبيعات
// //           pdfLib.Row(
// //             mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
// //             children: [
// //               _buildPdfStatCard('إجمالي العدد', totalQuantity.toString()),
// //               _buildPdfStatCard('مجموع الكل', grandTotal.toStringAsFixed(2)),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfStatCard(String title, String value) {
// //     return pdfLib.Container(
// //       width: 200,
// //       height: 100,
// //       decoration: pdfLib.BoxDecoration(
// //         color: PdfColors.blue800,
// //         borderRadius: pdfLib.BorderRadius.circular(10),
// //       ),
// //       padding: const pdfLib.EdgeInsets.all(15),
// //       child: pdfLib.Column(
// //         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             title,
// //             style: pdfLib.TextStyle(
// //               color: PdfColors.white,
// //               fontSize: 16,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 5),
// //           pdfLib.Text(
// //             value,
// //             style: pdfLib.TextStyle(
// //               color: PdfColors.white,
// //               fontSize: 18,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfTablePage(List<Map<String, dynamic>> cars) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         children: [
// //           pdfLib.Text(
// //             'تفاصيل السيارات المباعة',
// //             style: pdfLib.TextStyle(
// //               fontSize: 20,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(0.1), // المسلسل
// //               1: pdfLib.FlexColumnWidth(0.2), // نوع السيارة
// //               2: pdfLib.FlexColumnWidth(0.25), // المواصفات
// //               3: pdfLib.FlexColumnWidth(0.15), // الموديل
// //               4: pdfLib.FlexColumnWidth(0.15), // السعر
// //               5: pdfLib.FlexColumnWidth(0.1), // العدد
// //               6: pdfLib.FlexColumnWidth(0.15), // الإجمالي
// //               7: pdfLib.FlexColumnWidth(0.15), // المالك
// //             },
// //             children: [
// //               // رأس الجدول
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //                 children: [
// //                   _buildPdfHeaderCell('م'),
// //                   _buildPdfHeaderCell('نوع السيارة'),
// //                   _buildPdfHeaderCell('المواصفات'),
// //                   _buildPdfHeaderCell('الموديل'),
// //                   _buildPdfHeaderCell('السعر'),
// //                   _buildPdfHeaderCell('العدد'),
// //                   _buildPdfHeaderCell('الإجمالي'),
// //                   _buildPdfHeaderCell('المالك'),
// //                 ],
// //               ),
// //               // بيانات الجدول
// //               ...cars
// //                   .map(
// //                     (car) => pdfLib.TableRow(
// //                       children: [
// //                         _buildPdfDataCell(car['المسلسل']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['نوع السيارة']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
// //                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
// //                       ],
// //                     ),
// //                   )
// //                   .toList(),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text) {
// //     return pdfLib.Padding(
// //       padding: const pdfLib.EdgeInsets.all(5),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           font: _arabicFont,
// //           fontSize: 10, // تم تصغير حجم الخط ليتناسب مع الصفحة
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text) {
// //     return pdfLib.Padding(
// //       padding: const pdfLib.EdgeInsets.all(0),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           font: _arabicFont,
// //           fontSize: 10,
// //         ), // تم تصغير حجم الخط
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   Future<void> _saveData() async {
// //     if (isSaving) return;

// //     setState(() {
// //       isSaving = true;
// //     });

// //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// //     try {
// //       final querySnapshot = await firestore.collection("sold_cars").get();
// //       for (final doc in querySnapshot.docs) {
// //         await doc.reference.delete();
// //       }

// //       for (var i = 0; i < soldCars.length; i++) {
// //         if (i == soldCars.length - 1 && _isRowEmpty(soldCars[i])) {
// //           continue;
// //         }

// //         await firestore.collection("sold_cars").add({
// //           ...soldCars[i],
// //           "timestamp": FieldValue.serverTimestamp(),
// //         });
// //       }

// //       setState(() {
// //         showSuccessDialog = true;
// //         isSaving = false;
// //         editingIndex = null;
// //       });

// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted) {
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(builder: (context) => Go_Sold()),
// //           );
// //         }
// //       });
// //     } catch (e) {
// //       setState(() {
// //         isSaving = false;
// //       });
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
// //       );
// //     }
// //   }

// //   bool _isRowEmpty(Map<String, dynamic> row) {
// //     return (row['نوع السيارة']?.toString() ?? '').isEmpty &&
// //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// //         (row['الموديل']?.toString() ?? '').isEmpty &&
// //         (row['السعر']?.toString() ?? '').isEmpty &&
// //         (row['العدد']?.toString() ?? '').isEmpty &&
// //         (row['المالك']?.toString() ?? '').isEmpty;
// //   }

// //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// //     return (row['نوع السيارة']?.toString() ?? '').isNotEmpty ||
// //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// //         (row['المالك']?.toString() ?? '').isNotEmpty;
// //   }

// //   void _loadData() async {
// //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// //     try {
// //       QuerySnapshot querySnapshot =
// //           await firestore.collection("sold_cars").get();
// //       List<Map<String, dynamic>> loadedCars = [];
// //       docIds.clear();

// //       for (var doc in querySnapshot.docs) {
// //         loadedCars.add({
// //           'id': doc.id,
// //           'المسلسل': doc['المسلسل']?.toString() ?? '',
// //           'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
// //           'المواصفات': doc['المواصفات']?.toString() ?? '',
// //           'الموديل': doc['الموديل']?.toString() ?? '',
// //           'السعر': doc['السعر']?.toString() ?? '',
// //           'العدد': doc['العدد']?.toString() ?? '',
// //           'الإجمالي': doc['الإجمالي']?.toString() ?? '0',
// //           'المالك': doc['المالك']?.toString() ?? '',
// //         });
// //         docIds.add(doc.id);
// //       }

// //       loadedCars.sort((a, b) {
// //         int aSerial = int.tryParse(a['المسلسل'] ?? '0') ?? 0;
// //         int bSerial = int.tryParse(b['المسلسل'] ?? '0') ?? 0;
// //         return aSerial.compareTo(bSerial);
// //       });

// //       // نضيف دائمًا صفًا فارغًا في النهاية
// //       loadedCars.add({
// //         'id': null,
// //         'المسلسل': (loadedCars.length + 1).toString(),
// //         'نوع السيارة': '',
// //         'المواصفات': '',
// //         'الموديل': '',
// //         'السعر': '',
// //         'العدد': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //       });

// //       setState(() {
// //         soldCars = loadedCars;
// //       });
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("❌ حدث خطأ أثناء تحميل البيانات: $e")),
// //       );
// //     }
// //   }

// //   void _onCellChanged(int rowIndex, String key, String value) {
// //     setState(() {
// //       soldCars[rowIndex][key] = value;

// //       if (key == 'السعر' || key == 'العدد') {
// //         _updateTotal(rowIndex);
// //       }

// //       // إذا كان هذا هو الصف الأخير ويتم تحريره، نضيف صفًا جديدًا
// //       if (rowIndex == soldCars.length - 1 &&
// //           _isRowBeingEdited(soldCars[rowIndex])) {
// //         soldCars.add({
// //           'id': null,
// //           'المسلسل': (soldCars.length + 1).toString(),
// //           'نوع السيارة': '',
// //           'المواصفات': '',
// //           'الموديل': '',
// //           'السعر': '',
// //           'العدد': '',
// //           'الإجمالي': '0',
// //           'المالك': '',
// //         });
// //       }
// //     });
// //   }

// //   void _enableEditing(int index) {
// //     setState(() {
// //       editingIndex = index;
// //     });
// //   }

// //   void _cancelEditing() {
// //     setState(() {
// //       editingIndex = null;
// //     });
// //   }

// //   Future<void> _deleteRow(int index) async {
// //     if (soldCars[index]['id'] != null) {
// //       try {
// //         await FirebaseFirestore.instance
// //             .collection("sold_cars")
// //             .doc(soldCars[index]['id'])
// //             .delete();

// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("تم حذف الصف بنجاح")));
// //       } catch (e) {
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
// //         return;
// //       }
// //     }

// //     setState(() {
// //       soldCars.removeAt(index);

// //       // تحديث الأرقام التسلسلية
// //       for (int i = 0; i < soldCars.length; i++) {
// //         soldCars[i]['المسلسل'] = (i + 1).toString();
// //       }

// //       // التأكد من وجود صف فارغ في النهاية
// //       if (_isRowEmpty(soldCars.last)) return;

// //       soldCars.add({
// //         'id': null,
// //         'المسلسل': (soldCars.length + 1).toString(),
// //         'نوع السيارة': '',
// //         'المواصفات': '',
// //         'الموديل': '',
// //         'السعر': '',
// //         'العدد': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //       });
// //     });
// //   }

// //   void _updateTotal(int rowIndex) {
// //     double price =
// //         double.tryParse(soldCars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// //     int quantity =
// //         int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// //     double total = price * quantity;
// //     setState(() {
// //       soldCars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);
// //     });
// //   }

// //   int _calculateTotalQuantity() {
// //     return soldCars.fold(0, (sum, row) {
// //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// //     });
// //   }

// //   double _calculateTotalValue() {
// //     return soldCars.fold(0.0, (sum, row) {
// //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// //     });
// //   }

// //   double _calculateGrandTotal() {
// //     return soldCars.fold(0.0, (sum, row) {
// //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// //     });
// //   }

// //   void _confirmDelete(int index) {
// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: Text("تأكيد الحذف"),
// //             content: Text(
// //               "هل أنت متأكد أنك تريد حذف هذا الصف؟",
// //               style: TextStyle(fontSize: 20),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: Text(
// //                   "إلغاء",
// //                   style: TextStyle(fontSize: 16, color: Colors.blue),
// //                 ),
// //               ),
// //               TextButton(
// //                 onPressed: () {
// //                   Navigator.pop(context);
// //                   _deleteRow(index);
// //                 },
// //                 child: Text(
// //                   "حذف",
// //                   style: TextStyle(fontSize: 16, color: Colors.red),
// //                 ),
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('المبيعات', style: TextStyle(color: Colors.white)),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         leading: BackButton(color: Colors.white),
// //       ),
// //       body: Stack(
// //         children: [
// //           Column(
// //             children: [
// //               Expanded(
// //                 child: Padding(
// //                   padding: const EdgeInsets.all(10.0),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       const Text(
// //                         'إدارة السيارات المباعة',
// //                         style: TextStyle(
// //                           fontSize: 22,
// //                           fontWeight: FontWeight.bold,
// //                           color: Colors.blue,
// //                         ),
// //                       ),
// //                       const SizedBox(height: 10),
// //                       Expanded(
// //                         child: Container(
// //                           decoration: BoxDecoration(
// //                             border: Border.all(color: Colors.grey.shade400),
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                           child: Column(
// //                             children: [
// //                               Container(
// //                                 color: Colors.grey.shade300,
// //                                 padding: const EdgeInsets.symmetric(
// //                                   vertical: 10,
// //                                 ),
// //                                 child: Row(
// //                                   children: [
// //                                     const SizedBox(width: 80),
// //                                     ...soldCars.isNotEmpty
// //                                         ? soldCars.first.keys
// //                                             .where((key) => key != 'id')
// //                                             .map((key) => _buildHeaderCell(key))
// //                                             .toList()
// //                                         : [],
// //                                   ],
// //                                 ),
// //                               ),
// //                               Expanded(
// //                                 child: ListView.builder(
// //                                   itemCount: soldCars.length,
// //                                   itemBuilder: (context, index) {
// //                                     bool isSavedRow =
// //                                         index < soldCars.length - 1;
// //                                     bool isEditing = editingIndex == index;

// //                                     return Container(
// //                                       decoration: BoxDecoration(
// //                                         border: Border(
// //                                           bottom: BorderSide(
// //                                             color: Colors.grey.shade300,
// //                                             width: 1,
// //                                           ),
// //                                         ),
// //                                         color:
// //                                             isSavedRow
// //                                                 ? Colors.grey.shade50
// //                                                 : Colors.white,
// //                                       ),
// //                                       child: Row(
// //                                         children: [
// //                                           if (isSavedRow)
// //                                             Container(
// //                                               width: 80,
// //                                               child: Row(
// //                                                 mainAxisAlignment:
// //                                                     MainAxisAlignment.center,
// //                                                 children: [
// //                                                   isEditing
// //                                                       ? IconButton(
// //                                                         icon: Icon(
// //                                                           Icons.check,
// //                                                           color: Colors.green,
// //                                                         ),
// //                                                         onPressed:
// //                                                             _cancelEditing,
// //                                                       )
// //                                                       : IconButton(
// //                                                         icon: Icon(
// //                                                           Icons.edit,
// //                                                           color: Colors.blue,
// //                                                         ),
// //                                                         onPressed:
// //                                                             () =>
// //                                                                 _enableEditing(
// //                                                                   index,
// //                                                                 ),
// //                                                       ),
// //                                                   IconButton(
// //                                                     icon: Icon(
// //                                                       Icons.delete,
// //                                                       color: Colors.red,
// //                                                     ),
// //                                                     onPressed:
// //                                                         () => _confirmDelete(
// //                                                           index,
// //                                                         ),
// //                                                   ),
// //                                                 ],
// //                                               ),
// //                                             ),
// //                                           ...soldCars[index].keys
// //                                               .where((key) => key != 'id')
// //                                               .map((key) {
// //                                                 String controllerKey =
// //                                                     '${index}_$key';
// //                                                 if (!_controllers.containsKey(
// //                                                   controllerKey,
// //                                                 )) {
// //                                                   _controllers[controllerKey] =
// //                                                       TextEditingController(
// //                                                         text:
// //                                                             soldCars[index][key]
// //                                                                 ?.toString() ??
// //                                                             '',
// //                                                       );
// //                                                 }

// //                                                 return _buildEditableCell(
// //                                                   index,
// //                                                   key,
// //                                                   key != 'المالك',
// //                                                   isSavedRow: isSavedRow,
// //                                                   isEditing: isEditing,
// //                                                   controller:
// //                                                       _controllers[controllerKey]!,
// //                                                 );
// //                                               })
// //                                               .toList(),
// //                                         ],
// //                                       ),
// //                                     );
// //                                   },
// //                                 ),
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //               Container(
// //                 padding: const EdgeInsets.symmetric(
// //                   vertical: 10,
// //                   horizontal: 20,
// //                 ),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.black26,
// //                       blurRadius: 5,
// //                       offset: const Offset(0, -2),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Row(
// //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                   children: [
// //                     _buildSummaryCard(
// //                       'إجمالي العدد',
// //                       _calculateTotalQuantity().toString(),
// //                     ),
// //                     _buildSummaryCard(
// //                       'مجموع الكل',
// //                       _calculateGrandTotal().toStringAsFixed(2),
// //                     ),
// //                     Row(
// //                       children: [
// //                         FloatingActionButton(
// //                           heroTag: 'pdf_button',
// //                           onPressed:
// //                               _isGeneratingPdf
// //                                   ? null
// //                                   : () async {
// //                                     final filteredCars =
// //                                         soldCars
// //                                             .where((car) => car['id'] != null)
// //                                             .toList();
// //                                     await generateSoldCarsPDF(filteredCars);
// //                                   },
// //                           backgroundColor:
// //                               _isGeneratingPdf
// //                                   ? Colors.grey
// //                                   : Colors.red, // اللون الأحمر لزر PDF
// //                           mini: true,
// //                           child:
// //                               _isGeneratingPdf
// //                                   ? CircularProgressIndicator(
// //                                     color: Colors.white,
// //                                   )
// //                                   : Icon(
// //                                     Icons.picture_as_pdf,
// //                                     color: Colors.white,
// //                                   ),
// //                         ),
// //                         SizedBox(width: 10),
// //                         FloatingActionButton(
// //                           heroTag: 'save_button',
// //                           onPressed: isSaving ? null : _confirmSave,
// //                           backgroundColor:
// //                               isSaving
// //                                   ? Colors.grey
// //                                   : Colors.green, // اللون الأخضر لزر الحفظ
// //                           mini: true,
// //                           child:
// //                               isSaving
// //                                   ? CircularProgressIndicator(
// //                                     color: Colors.white,
// //                                   )
// //                                   : Icon(Icons.save, color: Colors.white),
// //                         ),
// //                       ],
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),

// //           if (isSaving) Center(child: CircularProgressIndicator()),

// //           if (showSuccessDialog)
// //             Center(
// //               child: Container(
// //                 padding: EdgeInsets.all(20),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(15),
// //                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Icon(Icons.check_circle, color: Colors.green, size: 50),
// //                     SizedBox(height: 15),
// //                     Text(
// //                       'تم الحفظ بنجاح ☺',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                     SizedBox(height: 10),
// //                     Text(
// //                       'سيتم الانتقال الآن...',
// //                       style: TextStyle(fontSize: 16),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),

// //           if (_isGeneratingPdf)
// //             Container(
// //               color: Colors.black.withOpacity(0.5),
// //               child: Center(
// //                 child: Column(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     const CircularProgressIndicator(
// //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// //                       strokeWidth: 5,
// //                     ),
// //                     const SizedBox(height: 20),
// //                     const Text(
// //                       'جارٍ إنشاء الملف... من فضلك انتظر',
// //                       style: TextStyle(
// //                         color: Colors.white,
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeaderCell(String title) {
// //     return Expanded(
// //       child: Container(
// //         decoration: BoxDecoration(
// //           border: Border(right: BorderSide(color: Colors.black, width: 1.5)),
// //         ),
// //         padding: const EdgeInsets.symmetric(vertical: 10),
// //         child: Text(
// //           title,
// //           style: const TextStyle(
// //             fontSize: 20,
// //             color: Colors.black,
// //             fontWeight: FontWeight.bold,
// //           ),
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildEditableCell(
// //     int index,
// //     String key,
// //     bool hasBorder, {
// //     required bool isSavedRow,
// //     required bool isEditing,
// //     required TextEditingController controller,
// //   }) {
// //     bool actuallyEditable = !isSavedRow || isEditing;

// //     return Expanded(
// //       child: Container(
// //         decoration: BoxDecoration(
// //           border:
// //               hasBorder
// //                   ? Border(right: BorderSide(color: Colors.black, width: 1.5))
// //                   : null,
// //         ),
// //         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
// //         child:
// //             key == 'المسلسل' || key == 'الإجمالي'
// //                 ? Text(
// //                   soldCars[index][key]?.toString() ?? '',
// //                   textAlign: TextAlign.center,
// //                   style: TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 20,
// //                     color:
// //                         isSavedRow && !isEditing
// //                             ? const Color.fromARGB(255, 0, 0, 0)
// //                             : Colors.black,
// //                   ),
// //                 )
// //                 : TextFormField(
// //                   key: ValueKey('${index}_$key'),
// //                   controller: controller,
// //                   textAlign: TextAlign.center,
// //                   style: const TextStyle(
// //                     fontSize: 20,
// //                     color: Colors.black,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                   decoration: const InputDecoration(
// //                     border: InputBorder.none,
// //                     isDense: true,
// //                     contentPadding: EdgeInsets.zero,
// //                   ),
// //                   enabled: actuallyEditable,
// //                   onChanged: (value) {
// //                     _onCellChanged(index, key, value);
// //                   },
// //                 ),
// //       ),
// //     );
// //   }

// //   Widget _buildSummaryCard(String title, String value) {
// //     return Container(
// //       width: MediaQuery.of(context).size.width * 0.3,
// //       padding: const EdgeInsets.all(15),
// //       decoration: BoxDecoration(
// //         color: Colors.blue.shade800,
// //         borderRadius: BorderRadius.circular(10),
// //       ),
// //       child: Column(
// //         children: [
// //           Text(
// //             title,
// //             style: const TextStyle(
// //               color: Colors.white,
// //               fontSize: 16,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //           const SizedBox(height: 5),
// //           Text(
// //             value,
// //             style: const TextStyle(
// //               color: Colors.white,
// //               fontSize: 18,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   void _confirmSave() {
// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: Text("تأكيد الحفظ"),
// //             content: Text(
// //               "هل أنت متأكد أنك تريد حفظ البيانات؟",
// //               style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: Text(
// //                   "إلغاء",
// //                   style: TextStyle(
// //                     fontSize: 18,
// //                     color: Colors.red,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ),
// //               TextButton(
// //                 onPressed: () {
// //                   Navigator.pop(context);
// //                   _saveData();
// //                 },
// //                 child: Text(
// //                   "حفظ",
// //                   style: TextStyle(
// //                     fontSize: 18,
// //                     color: Colors.green,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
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
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/go_sold.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class SoldCarsScreen extends StatefulWidget {
//   const SoldCarsScreen({super.key});

//   @override
//   _SoldCarsScreenState createState() => _SoldCarsScreenState();
// }

// class _SoldCarsScreenState extends State<SoldCarsScreen> {
//   List<Map<String, dynamic>> soldCars = [];
//   bool isSaving = false;
//   bool showSuccessDialog = false;
//   int? editingIndex;
//   List<String> docIds = [];
//   final Map<String, TextEditingController> _controllers = {};
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     _controllers.values.forEach((controller) => controller.dispose());
//     super.dispose();
//   }

//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       setState(() {
//         _arabicFont = pdfLib.Font.ttf(fontData);
//       });
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//     }
//   }

//   Future<void> generateSoldCarsPDF(List<Map<String, dynamic>> cars) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() {
//       _isGeneratingPdf = true;
//     });

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//       );

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//           build: (context) => [_buildPdfSummaryPage(cars)],
//         ),
//       );

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//           build: (context) => [_buildPdfTablePage(cars)],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'كشف_السيارات_المباعة_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() {
//         _isGeneratingPdf = false;
//       });
//     }
//   }

//   pdfLib.Widget _buildPdfSummaryPage(List<Map<String, dynamic>> cars) {
//     int totalQuantity = _calculateTotalQuantity();
//     double grandTotal = _calculateGrandTotal();

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             'إدارة المبيعات',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             'السيارات المباعة',
//             style: pdfLib.TextStyle(fontSize: 20, font: _arabicFont),
//           ),
//           pdfLib.SizedBox(height: 30),
//           pdfLib.Row(
//             mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
//             children: [
//               _buildPdfStatCard('إجمالي العدد', totalQuantity.toString()),
//               _buildPdfStatCard('مجموع الكل', grandTotal.toStringAsFixed(2)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfStatCard(String title, String value) {
//     return pdfLib.Container(
//       width: 200,
//       height: 100,
//       decoration: pdfLib.BoxDecoration(
//         color: PdfColors.blue800,
//         borderRadius: pdfLib.BorderRadius.circular(10),
//       ),
//       padding: const pdfLib.EdgeInsets.all(15),
//       child: pdfLib.Column(
//         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             title,
//             style: pdfLib.TextStyle(
//               color: PdfColors.white,
//               fontSize: 16,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 5),
//           pdfLib.Text(
//             value,
//             style: pdfLib.TextStyle(
//               color: PdfColors.white,
//               fontSize: 18,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfTablePage(List<Map<String, dynamic>> cars) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'تفاصيل السيارات المباعة',
//             style: pdfLib.TextStyle(
//               fontSize: 20,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(0.1),
//               1: pdfLib.FlexColumnWidth(0.2),
//               2: pdfLib.FlexColumnWidth(0.25),
//               3: pdfLib.FlexColumnWidth(0.15),
//               4: pdfLib.FlexColumnWidth(0.15),
//               5: pdfLib.FlexColumnWidth(0.1),
//               6: pdfLib.FlexColumnWidth(0.15),
//               7: pdfLib.FlexColumnWidth(0.15),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('م'),
//                   _buildPdfHeaderCell('نوع السيارة'),
//                   _buildPdfHeaderCell('المواصفات'),
//                   _buildPdfHeaderCell('الموديل'),
//                   _buildPdfHeaderCell('السعر'),
//                   _buildPdfHeaderCell('العدد'),
//                   _buildPdfHeaderCell('الإجمالي'),
//                   _buildPdfHeaderCell('المالك'),
//                 ],
//               ),
//               ...cars
//                   .map(
//                     (car) => pdfLib.TableRow(
//                       children: [
//                         _buildPdfDataCell(car['المسلسل']?.toString() ?? ''),
//                         _buildPdfDataCell(car['نوع السيارة']?.toString() ?? ''),
//                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
//                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
//                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
//                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
//                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
//                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
//                       ],
//                     ),
//                   )
//                   .toList(),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(5),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: _arabicFont,
//           fontSize: 10,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(0),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 10),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   Future<void> _saveData() async {
//     if (isSaving) return;

//     setState(() {
//       isSaving = true;
//     });

//     FirebaseFirestore firestore = FirebaseFirestore.instance;

//     try {
//       final querySnapshot = await firestore.collection("sold_cars").get();
//       for (final doc in querySnapshot.docs) {
//         await doc.reference.delete();
//       }

//       for (var i = 0; i < soldCars.length; i++) {
//         if (_isRowEmpty(soldCars[i])) {
//           continue;
//         }

//         await firestore.collection("sold_cars").add({
//           ...soldCars[i],
//           "timestamp": FieldValue.serverTimestamp(),
//         });
//       }

//       setState(() {
//         showSuccessDialog = true;
//         isSaving = false;
//         editingIndex = null;
//       });

//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => Go_Sold()),
//           );
//         }
//       });
//     } catch (e) {
//       setState(() {
//         isSaving = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
//       );
//     }
//   }

//   bool _isRowEmpty(Map<String, dynamic> row) {
//     return (row['نوع السيارة']?.toString() ?? '').isEmpty &&
//         (row['المواصفات']?.toString() ?? '').isEmpty &&
//         (row['الموديل']?.toString() ?? '').isEmpty &&
//         (row['السعر']?.toString() ?? '').isEmpty &&
//         (row['العدد']?.toString() ?? '').isEmpty &&
//         (row['المالك']?.toString() ?? '').isEmpty;
//   }

//   Future<void> _loadData() async {
//     FirebaseFirestore firestore = FirebaseFirestore.instance;

//     try {
//       QuerySnapshot querySnapshot =
//           await firestore.collection("sold_cars").get();
//       List<Map<String, dynamic>> loadedCars = [];
//       docIds.clear();

//       for (var doc in querySnapshot.docs) {
//         loadedCars.add({
//           'id': doc.id,
//           'المسلسل': doc['المسلسل']?.toString() ?? '',
//           'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
//           'المواصفات': doc['المواصفات']?.toString() ?? '',
//           'الموديل': doc['الموديل']?.toString() ?? '',
//           'السعر': doc['السعر']?.toString() ?? '',
//           'العدد': doc['العدد']?.toString() ?? '',
//           'الإجمالي': doc['الإجمالي']?.toString() ?? '0',
//           'المالك': doc['المالك']?.toString() ?? '',
//         });
//         docIds.add(doc.id);
//       }

//       loadedCars.sort((a, b) {
//         int aSerial = int.tryParse(a['المسلسل'] ?? '0') ?? 0;
//         int bSerial = int.tryParse(b['المسلسل'] ?? '0') ?? 0;
//         return aSerial.compareTo(bSerial);
//       });

//       setState(() {
//         soldCars = loadedCars;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❌ حدث خطأ أثناء تحميل البيانات: $e")),
//       );
//     }
//   }

//   void _onCellChanged(int rowIndex, String key, String value) {
//     setState(() {
//       soldCars[rowIndex][key] = value;

//       if (key == 'السعر' || key == 'العدد') {
//         _updateTotal(rowIndex);
//       }
//     });
//   }

//   void _enableEditing(int index) {
//     setState(() {
//       editingIndex = index;
//     });
//   }

//   void _cancelEditing() {
//     setState(() {
//       editingIndex = null;
//     });
//   }

//   Future<void> _deleteRow(int index) async {
//     if (soldCars[index]['id'] != null) {
//       try {
//         await FirebaseFirestore.instance
//             .collection("sold_cars")
//             .doc(soldCars[index]['id'])
//             .delete();

//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("تم حذف الصف بنجاح")));
//       } catch (e) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
//         return;
//       }
//     }

//     setState(() {
//       soldCars.removeAt(index);

//       for (int i = 0; i < soldCars.length; i++) {
//         soldCars[i]['المسلسل'] = (i + 1).toString();
//       }
//     });
//   }

//   void _updateTotal(int rowIndex) {
//     double price =
//         double.tryParse(soldCars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
//     int quantity =
//         int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
//     double total = price * quantity;
//     setState(() {
//       soldCars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);
//     });
//   }

//   int _calculateTotalQuantity() {
//     return soldCars.fold(0, (sum, row) {
//       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
//     });
//   }

//   double _calculateGrandTotal() {
//     return soldCars.fold(0.0, (sum, row) {
//       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
//     });
//   }

//   void _confirmDelete(int index) {
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: Text("تأكيد الحذف"),
//             content: Text(
//               "هل أنت متأكد أنك تريد حذف هذا الصف؟",
//               style: TextStyle(fontSize: 20),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text(
//                   "إلغاء",
//                   style: TextStyle(fontSize: 16, color: Colors.blue),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   _deleteRow(index);
//                 },
//                 child: Text(
//                   "حذف",
//                   style: TextStyle(fontSize: 16, color: Colors.red),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   void _showAddCarDialog() {
//     final Map<String, dynamic> newCar = {
//       'المسلسل': (soldCars.length + 1).toString(),
//       'نوع السيارة': '',
//       'المواصفات': '',
//       'الموديل': '',
//       'السعر': '',
//       'العدد': '',
//       'الإجمالي': '0',
//       'المالك': '',
//     };

//     final Map<String, TextEditingController> dialogControllers = {
//       'نوع السيارة': TextEditingController(),
//       'المواصفات': TextEditingController(),
//       'الموديل': TextEditingController(),
//       'السعر': TextEditingController(),
//       'العدد': TextEditingController(),
//       'المالك': TextEditingController(),
//     };

//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text(
//               'إضافة سيارة مباعة جديدة',
//               textAlign: TextAlign.center,
//             ),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _buildDialogTextField(
//                     'نوع السيارة',
//                     dialogControllers['نوع السيارة']!,
//                   ),
//                   _buildDialogTextField(
//                     'المواصفات',
//                     dialogControllers['المواصفات']!,
//                   ),
//                   _buildDialogTextField(
//                     'الموديل',
//                     dialogControllers['الموديل']!,
//                   ),
//                   _buildDialogTextField(
//                     'السعر',
//                     dialogControllers['السعر']!,
//                     isNumber: true,
//                   ),
//                   _buildDialogTextField(
//                     'العدد',
//                     dialogControllers['العدد']!,
//                     isNumber: true,
//                   ),
//                   _buildDialogTextField('المالك', dialogControllers['المالك']!),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('إلغاء'),
//               ),
//               ElevatedButton(
//                 onPressed: () {
//                   newCar['نوع السيارة'] =
//                       dialogControllers['نوع السيارة']!.text;
//                   newCar['المواصفات'] = dialogControllers['المواصفات']!.text;
//                   newCar['الموديل'] = dialogControllers['الموديل']!.text;
//                   newCar['السعر'] = dialogControllers['السعر']!.text;
//                   newCar['العدد'] = dialogControllers['العدد']!.text;
//                   newCar['المالك'] = dialogControllers['المالك']!.text;

//                   double price = double.tryParse(newCar['السعر']) ?? 0;
//                   int quantity = int.tryParse(newCar['العدد']) ?? 0;
//                   newCar['الإجمالي'] = (price * quantity).toStringAsFixed(2);

//                   setState(() {
//                     soldCars.add(newCar);
//                   });

//                   Navigator.pop(context);
//                 },
//                 child: const Text('إضافة'),
//               ),
//             ],
//           ),
//     );
//   }

//   Widget _buildDialogTextField(
//     String label,
//     TextEditingController controller, {
//     bool isNumber = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(),
//         ),
//         keyboardType:
//             isNumber
//                 ? TextInputType.numberWithOptions(decimal: true)
//                 : TextInputType.text,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('المبيعات', style: TextStyle(color: Colors.white)),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: BackButton(color: Colors.white),
//       ),

//       body: Stack(
//         children: [
//           Column(
//             children: [
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'إدارة السيارات المباعة',
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.blue,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.grey.shade400),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Column(
//                             children: [
//                               Container(
//                                 color: Colors.grey.shade300,
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 10,
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     const SizedBox(width: 80),
//                                     ...soldCars.isNotEmpty
//                                         ? soldCars.first.keys
//                                             .where((key) => key != 'id')
//                                             .map((key) => _buildHeaderCell(key))
//                                             .toList()
//                                         : [],
//                                   ],
//                                 ),
//                               ),
//                               Expanded(
//                                 child: ListView.builder(
//                                   itemCount: soldCars.length,
//                                   itemBuilder: (context, index) {
//                                     bool isEditing = editingIndex == index;

//                                     return Container(
//                                       decoration: BoxDecoration(
//                                         border: Border(
//                                           bottom: BorderSide(
//                                             color: Colors.grey.shade300,
//                                             width: 1,
//                                           ),
//                                         ),
//                                         color: Colors.grey.shade50,
//                                       ),
//                                       child: Row(
//                                         children: [
//                                           Container(
//                                             width: 80,
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.center,
//                                               children: [
//                                                 isEditing
//                                                     ? IconButton(
//                                                       icon: Icon(
//                                                         Icons.check,
//                                                         color: Colors.green,
//                                                       ),
//                                                       onPressed: _cancelEditing,
//                                                     )
//                                                     : IconButton(
//                                                       icon: Icon(
//                                                         Icons.edit,
//                                                         color: Colors.blue,
//                                                       ),
//                                                       onPressed:
//                                                           () => _enableEditing(
//                                                             index,
//                                                           ),
//                                                     ),
//                                                 IconButton(
//                                                   icon: Icon(
//                                                     Icons.delete,
//                                                     color: Colors.red,
//                                                   ),
//                                                   onPressed:
//                                                       () =>
//                                                           _confirmDelete(index),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           ...soldCars[index].keys
//                                               .where((key) => key != 'id')
//                                               .map((key) {
//                                                 String controllerKey =
//                                                     '${index}_$key';
//                                                 if (!_controllers.containsKey(
//                                                   controllerKey,
//                                                 )) {
//                                                   _controllers[controllerKey] =
//                                                       TextEditingController(
//                                                         text:
//                                                             soldCars[index][key]
//                                                                 ?.toString() ??
//                                                             '',
//                                                       );
//                                                 }

//                                                 return _buildEditableCell(
//                                                   index,
//                                                   key,
//                                                   key != 'المالك',
//                                                   isEditing: isEditing,
//                                                   controller:
//                                                       _controllers[controllerKey]!,
//                                                 );
//                                               })
//                                               .toList(),
//                                         ],
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 10,
//                   horizontal: 20,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black26,
//                       blurRadius: 5,
//                       offset: const Offset(0, -2),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     _buildSummaryCard(
//                       'إجمالي العدد',
//                       _calculateTotalQuantity().toString(),
//                     ),
//                     _buildSummaryCard(
//                       'مجموع الكل',
//                       _calculateGrandTotal().toStringAsFixed(2),
//                     ),
//                     Row(
//                       children: [
//                         SizedBox(width: 10),
//                         FloatingActionButton(
//                           mini: true,
//                           onPressed: _showAddCarDialog,

//                           child: Icon(Icons.add),
//                           backgroundColor: Colors.blue,
//                         ),
//                         SizedBox(width: 10),
//                         FloatingActionButton(
//                           heroTag: 'pdf_button',
//                           onPressed:
//                               _isGeneratingPdf
//                                   ? null
//                                   : () async {
//                                     final filteredCars =
//                                         soldCars
//                                             .where((car) => !_isRowEmpty(car))
//                                             .toList();
//                                     await generateSoldCarsPDF(filteredCars);
//                                   },
//                           backgroundColor:
//                               _isGeneratingPdf ? Colors.grey : Colors.red,
//                           mini: true,
//                           child:
//                               _isGeneratingPdf
//                                   ? CircularProgressIndicator(
//                                     color: Colors.white,
//                                   )
//                                   : Icon(
//                                     Icons.picture_as_pdf,
//                                     color: Colors.white,
//                                   ),
//                         ),
//                         SizedBox(width: 10),
//                         FloatingActionButton(
//                           heroTag: 'save_button',
//                           onPressed: isSaving ? null : _confirmSave,
//                           backgroundColor:
//                               isSaving ? Colors.grey : Colors.green,
//                           mini: true,
//                           child:
//                               isSaving
//                                   ? CircularProgressIndicator(
//                                     color: Colors.white,
//                                   )
//                                   : Icon(Icons.save, color: Colors.white),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           if (isSaving) Center(child: CircularProgressIndicator()),

//           if (showSuccessDialog)
//             Center(
//               child: Container(
//                 padding: EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(15),
//                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.check_circle, color: Colors.green, size: 50),
//                     SizedBox(height: 15),
//                     Text(
//                       'تم الحفظ بنجاح ☺',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 10),
//                     Text(
//                       'سيتم الانتقال الآن...',
//                       style: TextStyle(fontSize: 16),
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//           if (_isGeneratingPdf)
//             Container(
//               color: Colors.black.withOpacity(0.5),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                       strokeWidth: 5,
//                     ),
//                     const SizedBox(height: 20),
//                     const Text(
//                       'جارٍ إنشاء الملف... من فضلك انتظر',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // في دالة buildEditableCell
//   Widget _buildEditableCell(
//     int index,
//     String key,
//     bool hasBorder, {
//     required bool isEditing,
//     required TextEditingController controller,
//   }) {
//     // تحديد عرض العمود بناءً على نوعه
//     double columnWidth;
//     switch (key) {
//       case 'م':
//         columnWidth = 40.0; // أصغر عرض للرقم التسلسلي
//         break;
//       case 'نوع السيارة':
//         columnWidth = 100.0;
//         break;
//       case 'المواصفات':
//         columnWidth = 80.0;
//         break;
//       case 'الموديل':
//         columnWidth = 60.0;
//         break;
//       case 'السعر':
//         columnWidth = 80.0;
//         break;
//       case 'العدد':
//         columnWidth = 50.0;
//         break;
//       case 'الإجمالي':
//         columnWidth = 90.0;
//         break;
//       case 'المالك':
//         // حساب العرض التلقائي بناءً على طول النص
//         final text = soldCars[index][key]?.toString() ?? '';
//         final textWidth = text.length * 10.0; // تقدير عرض النص
//         columnWidth = textWidth.clamp(100.0, 200.0); // حدود دنيا وعليا
//         break;
//       default:
//         columnWidth = 100.0;
//     }

//     return Container(
//       width: columnWidth,
//       decoration: BoxDecoration(
//         border:
//             hasBorder
//                 ? Border(right: BorderSide(color: Colors.black, width: 1.5))
//                 : null,
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
//       child:
//           key == 'المسلسل' || key == 'الإجمالي'
//               ? Text(
//                 soldCars[index][key]?.toString() ?? '',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                   color: Colors.black,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               )
//               : TextFormField(
//                 controller: controller,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   color: Colors.black,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 decoration: const InputDecoration(
//                   border: InputBorder.none,
//                   isDense: true,
//                   contentPadding: EdgeInsets.zero,
//                 ),
//                 enabled: isEditing,
//                 onChanged: (value) {
//                   _onCellChanged(index, key, value);
//                   if (key == 'المالك') {
//                     setState(() {}); // إعادة بناء الواجهة لتحديث العرض
//                   }
//                 },
//               ),
//     );
//   }

//   // في دالة buildHeaderCell
//   Widget _buildHeaderCell(String title) {
//     // تحديد عرض رأس العمود بما يتناسب مع عرض الخلايا
//     double columnWidth;
//     switch (title) {
//       case 'م':
//         columnWidth = 40.0;
//         break;
//       case 'نوع السيارة':
//         columnWidth = 100.0;
//         break;
//       case 'المواصفات':
//         columnWidth = 80.0;
//         break;
//       case 'الموديل':
//         columnWidth = 60.0;
//         break;
//       case 'السعر':
//         columnWidth = 80.0;
//         break;
//       case 'العدد':
//         columnWidth = 50.0;
//         break;
//       case 'الإجمالي':
//         columnWidth = 90.0;
//         break;
//       case 'المالك':
//         columnWidth = 150.0; // عرض افتراضي لرأس العمود
//         break;
//       default:
//         columnWidth = 100.0;
//     }

//     return Container(
//       width: columnWidth,
//       decoration: BoxDecoration(
//         border: Border(right: BorderSide(color: Colors.black, width: 1.5)),
//       ),
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: Text(
//         title,
//         style: const TextStyle(
//           fontSize: 16,
//           color: Colors.black,
//           fontWeight: FontWeight.bold,
//         ),
//         textAlign: TextAlign.center,
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }

//   Widget _buildSummaryCard(String title, String value) {
//     return Container(
//       width: MediaQuery.of(context).size.width * 0.3,
//       padding: const EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: Colors.blue.shade800,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         children: [
//           Text(
//             title,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmSave() {
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: Text("تأكيد الحفظ"),
//             content: Text(
//               "هل أنت متأكد أنك تريد حفظ البيانات؟",
//               style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text(
//                   "إلغاء",
//                   style: TextStyle(
//                     fontSize: 18,
//                     color: Colors.red,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   _saveData();
//                 },
//                 child: Text(
//                   "حفظ",
//                   style: TextStyle(
//                     fontSize: 18,
//                     color: Colors.green,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           ),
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
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/go_sold.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class SoldCarsScreen extends StatefulWidget {
  const SoldCarsScreen({super.key});

  @override
  _SoldCarsScreenState createState() => _SoldCarsScreenState();
}

class _SoldCarsScreenState extends State<SoldCarsScreen> {
  List<Map<String, dynamic>> soldCars = [];
  bool isSaving = false;
  bool showSuccessDialog = false;
  int? editingIndex;
  List<String> docIds = [];
  final Map<String, TextEditingController> _controllers = {};
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadArabicFont();
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() {
        _arabicFont = pdfLib.Font.ttf(fontData);
      });
    } catch (e) {
      debugPrint('Failed to load font: $e');
    }
  }

  Future<void> generateSoldCarsPDF(List<Map<String, dynamic>> cars) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
      );

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build: (context) => [_buildPdfSummaryPage(cars)],
        ),
      );

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build: (context) => [_buildPdfTablePage(cars)],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'كشف_السيارات_المباعة_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() {
        _isGeneratingPdf = false;
      });
    }
  }

  pdfLib.Widget _buildPdfSummaryPage(List<Map<String, dynamic>> cars) {
    int totalQuantity = _calculateTotalQuantity();
    double grandTotal = _calculateGrandTotal();

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            'إدارة المبيعات',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            'السيارات المباعة',
            style: pdfLib.TextStyle(fontSize: 20, font: _arabicFont),
          ),
          pdfLib.SizedBox(height: 30),
          pdfLib.Row(
            mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
            children: [
              _buildPdfStatCard('إجمالي العدد', totalQuantity.toString()),
              _buildPdfStatCard('مجموع الكل', grandTotal.toStringAsFixed(2)),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfStatCard(String title, String value) {
    return pdfLib.Container(
      width: 200,
      height: 100,
      decoration: pdfLib.BoxDecoration(
        color: PdfColors.blue800,
        borderRadius: pdfLib.BorderRadius.circular(10),
      ),
      padding: const pdfLib.EdgeInsets.all(15),
      child: pdfLib.Column(
        mainAxisAlignment: pdfLib.MainAxisAlignment.center,
        children: [
          pdfLib.Text(
            title,
            style: pdfLib.TextStyle(
              color: PdfColors.white,
              fontSize: 16,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 5),
          pdfLib.Text(
            value,
            style: pdfLib.TextStyle(
              color: PdfColors.white,
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfTablePage(List<Map<String, dynamic>> cars) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'تفاصيل السيارات المباعة',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 20),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(0.1),
              1: pdfLib.FlexColumnWidth(0.2),
              2: pdfLib.FlexColumnWidth(0.25),
              3: pdfLib.FlexColumnWidth(0.15),
              4: pdfLib.FlexColumnWidth(0.15),
              5: pdfLib.FlexColumnWidth(0.1),
              6: pdfLib.FlexColumnWidth(0.15),
              7: pdfLib.FlexColumnWidth(0.15),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('م'),
                  _buildPdfHeaderCell('نوع السيارة'),
                  _buildPdfHeaderCell('المواصفات'),
                  _buildPdfHeaderCell('الموديل'),
                  _buildPdfHeaderCell('السعر'),
                  _buildPdfHeaderCell('العدد'),
                  _buildPdfHeaderCell('الإجمالي'),
                  _buildPdfHeaderCell('المالك'),
                ],
              ),
              ...cars
                  .map(
                    (car) => pdfLib.TableRow(
                      children: [
                        _buildPdfDataCell(car['المسلسل']?.toString() ?? ''),
                        _buildPdfDataCell(car['نوع السيارة']?.toString() ?? ''),
                        _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
                        _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
                        _buildPdfDataCell(car['السعر']?.toString() ?? ''),
                        _buildPdfDataCell(car['العدد']?.toString() ?? ''),
                        _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
                        _buildPdfDataCell(car['المالك']?.toString() ?? ''),
                      ],
                    ),
                  )
                  .toList(),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfHeaderCell(String text) {
    return pdfLib.Padding(
      padding: const pdfLib.EdgeInsets.all(5),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: _arabicFont,
          fontSize: 10,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text) {
    return pdfLib.Padding(
      padding: const pdfLib.EdgeInsets.all(0),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 10),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  Future<void> _saveData() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      final querySnapshot = await firestore.collection("sold_cars").get();
      for (final doc in querySnapshot.docs) {
        await doc.reference.delete();
      }

      for (var i = 0; i < soldCars.length; i++) {
        if (_isRowEmpty(soldCars[i])) {
          continue;
        }

        await firestore.collection("sold_cars").add({
          ...soldCars[i],
          "timestamp": FieldValue.serverTimestamp(),
        });
      }

      setState(() {
        showSuccessDialog = true;
        isSaving = false;
        editingIndex = null;
      });

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Go_Sold()),
          );
        }
      });
    } catch (e) {
      setState(() {
        isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
      );
    }
  }

  bool _isRowEmpty(Map<String, dynamic> row) {
    return (row['نوع السيارة']?.toString() ?? '').isEmpty &&
        (row['المواصفات']?.toString() ?? '').isEmpty &&
        (row['الموديل']?.toString() ?? '').isEmpty &&
        (row['السعر']?.toString() ?? '').isEmpty &&
        (row['العدد']?.toString() ?? '').isEmpty &&
        (row['المالك']?.toString() ?? '').isEmpty;
  }

  Future<void> _loadData() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      QuerySnapshot querySnapshot =
          await firestore.collection("sold_cars").get();
      List<Map<String, dynamic>> loadedCars = [];
      docIds.clear();

      for (var doc in querySnapshot.docs) {
        loadedCars.add({
          'id': doc.id,
          'المسلسل': doc['المسلسل']?.toString() ?? '',
          'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
          'المواصفات': doc['المواصفات']?.toString() ?? '',
          'الموديل': doc['الموديل']?.toString() ?? '',
          'السعر': doc['السعر']?.toString() ?? '',
          'العدد': doc['العدد']?.toString() ?? '',
          'الإجمالي': doc['الإجمالي']?.toString() ?? '0',
          'المالك': doc['المالك']?.toString() ?? '',
        });
        docIds.add(doc.id);
      }

      loadedCars.sort((a, b) {
        int aSerial = int.tryParse(a['المسلسل'] ?? '0') ?? 0;
        int bSerial = int.tryParse(b['المسلسل'] ?? '0') ?? 0;
        return aSerial.compareTo(bSerial);
      });

      setState(() {
        soldCars = loadedCars;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء تحميل البيانات: $e")),
      );
    }
  }

  void _onCellChanged(int rowIndex, String key, String value) {
    setState(() {
      soldCars[rowIndex][key] = value;

      if (key == 'السعر' || key == 'العدد') {
        _updateTotal(rowIndex);
      }
    });
  }

  void _enableEditing(int index) {
    setState(() {
      editingIndex = index;
    });
  }

  void _cancelEditing() {
    setState(() {
      editingIndex = null;
    });
  }

  Future<void> _deleteRow(int index) async {
    if (soldCars[index]['id'] != null) {
      try {
        await FirebaseFirestore.instance
            .collection("sold_cars")
            .doc(soldCars[index]['id'])
            .delete();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("تم حذف الصف بنجاح")));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
        return;
      }
    }

    setState(() {
      soldCars.removeAt(index);

      for (int i = 0; i < soldCars.length; i++) {
        soldCars[i]['المسلسل'] = (i + 1).toString();
      }
    });
  }

  void _updateTotal(int rowIndex) {
    double price =
        double.tryParse(soldCars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
    int quantity =
        int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
    double total = price * quantity;
    setState(() {
      soldCars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);
    });
  }

  int _calculateTotalQuantity() {
    return soldCars.fold(0, (sum, row) {
      return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
    });
  }

  double _calculateGrandTotal() {
    return soldCars.fold(0.0, (sum, row) {
      return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
    });
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("تأكيد الحذف"),
            content: Text(
              "هل أنت متأكد أنك تريد حذف هذا الصف؟",
              style: TextStyle(fontSize: 20),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "إلغاء",
                  style: TextStyle(fontSize: 16, color: Colors.blue),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _deleteRow(index);
                },
                child: Text(
                  "حذف",
                  style: TextStyle(fontSize: 16, color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  void _showAddCarDialog() {
    final Map<String, dynamic> newCar = {
      'المسلسل': (soldCars.length + 1).toString(),
      'نوع السيارة': '',
      'المواصفات': '',
      'الموديل': '',
      'السعر': '',
      'العدد': '',
      'الإجمالي': '0',
      'المالك': '',
    };

    final Map<String, TextEditingController> dialogControllers = {
      'نوع السيارة': TextEditingController(),
      'المواصفات': TextEditingController(),
      'الموديل': TextEditingController(),
      'السعر': TextEditingController(),
      'العدد': TextEditingController(),
      'المالك': TextEditingController(),
    };

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'إضافة سيارة مباعة جديدة',
              textAlign: TextAlign.center,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDialogTextField(
                    'نوع السيارة',
                    dialogControllers['نوع السيارة']!,
                  ),
                  _buildDialogTextField(
                    'المواصفات',
                    dialogControllers['المواصفات']!,
                  ),
                  _buildDialogTextField(
                    'الموديل',
                    dialogControllers['الموديل']!,
                  ),
                  _buildDialogTextField(
                    'السعر',
                    dialogControllers['السعر']!,
                    isNumber: true,
                  ),
                  _buildDialogTextField(
                    'العدد',
                    dialogControllers['العدد']!,
                    isNumber: true,
                  ),
                  _buildDialogTextField('المالك', dialogControllers['المالك']!),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  newCar['نوع السيارة'] =
                      dialogControllers['نوع السيارة']!.text;
                  newCar['المواصفات'] = dialogControllers['المواصفات']!.text;
                  newCar['الموديل'] = dialogControllers['الموديل']!.text;
                  newCar['السعر'] = dialogControllers['السعر']!.text;
                  newCar['العدد'] = dialogControllers['العدد']!.text;
                  newCar['المالك'] = dialogControllers['المالك']!.text;

                  double price = double.tryParse(newCar['السعر']) ?? 0;
                  int quantity = int.tryParse(newCar['العدد']) ?? 0;
                  newCar['الإجمالي'] = (price * quantity).toStringAsFixed(2);

                  setState(() {
                    soldCars.add(newCar);
                  });

                  Navigator.pop(context);
                },
                child: const Text('إضافة'),
              ),
            ],
          ),
    );
  }

  Widget _buildDialogTextField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        keyboardType:
            isNumber
                ? TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
      ),
    );
  }

  Widget _buildHeaderCell(String title, double flexValue) {
    return Expanded(
      flex: (flexValue * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black, width: 1)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  // Widget _buildDataCell(int index, String key, double flexValue) {
  //   String controllerKey = '${index}_$key';
  //   if (!_controllers.containsKey(controllerKey)) {
  //     _controllers[controllerKey] = TextEditingController(
  //       text: soldCars[index][key]?.toString() ?? '',
  //     );
  //   }

  //   bool isEditing = editingIndex == index;
  //   bool isReadOnly = key == 'المسلسل' || key == 'الإجمالي';

  //   return Expanded(
  //     flex: (flexValue * 10).round(),
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
  //       decoration: const BoxDecoration(
  //         border: Border(right: BorderSide(color: Colors.black, width: 1)),
  //       ),
  //       child:
  //           isReadOnly
  //               ? Text(
  //                 soldCars[index][key]?.toString() ?? '',
  //                 textAlign: TextAlign.center,
  //                 style: const TextStyle(
  //                   fontSize: 16,
  //                   color: Colors.deepPurple,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //                 overflow: TextOverflow.ellipsis,
  //               )
  //               : TextFormField(
  //                 controller: _controllers[controllerKey],
  //                 textAlign: TextAlign.center,
  //                 style: const TextStyle(
  //                   color: Colors.black,
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //                 decoration: const InputDecoration(
  //                   border: InputBorder.none,
  //                   isDense: true,
  //                   contentPadding: EdgeInsets.zero,
  //                 ),
  //                 enabled: isEditing,
  //                 onChanged: (value) => _onCellChanged(index, key, value),
  //               ),
  //     ),
  //   );
  // }

  Widget _buildDataCell(int index, String key, double flexValue) {
    String controllerKey = '${index}_$key';

    bool isEditing = editingIndex == index;
    bool isReadOnly = key == 'المسلسل' || key == 'الإجمالي';
    bool shouldFormat = key == 'السعر' || key == 'الإجمالي';

    // Init controller if needed
    if (!_controllers.containsKey(controllerKey)) {
      String initialValue = soldCars[index][key]?.toString() ?? '';
      if (shouldFormat && initialValue.isNotEmpty) {
        initialValue = formatNumber(initialValue);
      }
      _controllers[controllerKey] = TextEditingController(text: initialValue);
    }

    final controller = _controllers[controllerKey]!;

    return Expanded(
      flex: (flexValue * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black, width: 1)),
        ),
        child:
            isReadOnly
                ? Text(
                  controller.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                )
                : TextFormField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  keyboardType:
                      shouldFormat
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  enabled: isEditing,
                  onChanged: (value) {
                    String newValue = value.replaceAll(',', '');
                    if (shouldFormat) {
                      double? parsed = double.tryParse(newValue);
                      if (parsed != null) {
                        String formatted = formatNumber(parsed.toString());
                        controller.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(
                            offset: formatted.length,
                          ),
                        );
                        _onCellChanged(index, key, parsed.toString());
                        return;
                      }
                    }
                    _onCellChanged(index, key, newValue);
                  },
                ),
      ),
    );
  }

  void _confirmSave() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("تأكيد الحفظ"),
            content: Text(
              "هل أنت متأكد أنك تريد حفظ البيانات؟",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "إلغاء",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _saveData();
                },
                child: Text(
                  "حفظ",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'السيارات المباعة',
          style: TextStyle(fontSize: 30, color: Colors.yellow),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: BackButton(color: Colors.white),
      ),

      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),

                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Container(
                          color: Colors.grey.shade300,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 80,
                                alignment: Alignment.center,
                                child: const Text(
                                  'خيارات',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    // _buildHeaderCell('م', 0.3),
                                    _buildHeaderCell('نوع السيارة', 1),
                                    _buildHeaderCell('المواصفات', 1.5),
                                    _buildHeaderCell('الموديل', 0.8),
                                    _buildHeaderCell('السعر', 0.75),
                                    _buildHeaderCell('العدد', 0.4),
                                    _buildHeaderCell('الإجمالي', 1.0),
                                    _buildHeaderCell('المالك', 2),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: soldCars.length,
                            itemBuilder: (context, index) {
                              if (_isRowEmpty(soldCars[index])) {
                                return const SizedBox.shrink();
                              }

                              bool isEditing = editingIndex == index;
                              return Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade300,
                                      width: 1,
                                    ),
                                  ),
                                  color:
                                      index % 2 == 0
                                          ? Colors.grey.shade50
                                          : Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 80,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          isEditing
                                              ? IconButton(
                                                icon: const Icon(
                                                  Icons.check,
                                                  color: Colors.green,
                                                ),
                                                onPressed: _cancelEditing,
                                              )
                                              : IconButton(
                                                icon: const Icon(
                                                  Icons.edit,
                                                  color: Colors.blue,
                                                ),
                                                onPressed:
                                                    () => _enableEditing(index),
                                              ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            onPressed:
                                                () => _confirmDelete(index),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Row(
                                        children: [
                                          // _buildDataCell(index, 'المسلسل', 0.3),
                                          _buildDataCell(
                                            index,
                                            'نوع السيارة',
                                            1,
                                          ),
                                          _buildDataCell(
                                            index,
                                            'المواصفات',
                                            1.5,
                                          ),
                                          _buildDataCell(index, 'الموديل', 0.8),
                                          _buildDataCell(index, 'السعر', 0.75),
                                          _buildDataCell(index, 'العدد', 0.4),
                                          _buildDataCell(
                                            index,
                                            'الإجمالي',
                                            1.0,
                                          ),
                                          _buildDataCell(index, 'المالك', 2),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryCard(
                      'إجمالي العدد',
                      formatNumber(_calculateTotalQuantity()),
                    ),
                    _buildSummaryCard(
                      'مجموع الكل',
                      formatNumber(_calculateGrandTotal()),
                    ),
                    Row(
                      children: [
                        FloatingActionButton(
                          mini: true,
                          onPressed: _showAddCarDialog,
                          child: Icon(Icons.add),
                          backgroundColor: Colors.blue,
                        ),
                        SizedBox(width: 10),
                        FloatingActionButton(
                          heroTag: 'pdf_button',
                          onPressed:
                              _isGeneratingPdf
                                  ? null
                                  : () async {
                                    final filteredCars =
                                        soldCars
                                            .where((car) => !_isRowEmpty(car))
                                            .toList();
                                    await generateSoldCarsPDF(filteredCars);
                                  },
                          backgroundColor:
                              _isGeneratingPdf ? Colors.grey : Colors.red,
                          mini: true,
                          child:
                              _isGeneratingPdf
                                  ? CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                  : Icon(
                                    Icons.picture_as_pdf,
                                    color: Colors.white,
                                  ),
                        ),
                        SizedBox(width: 10),
                        FloatingActionButton(
                          heroTag: 'save_button',
                          onPressed: isSaving ? null : _confirmSave,
                          backgroundColor:
                              isSaving ? Colors.grey : Colors.green,
                          mini: true,
                          child:
                              isSaving
                                  ? CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                  : Icon(Icons.save, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (isSaving) Center(child: CircularProgressIndicator()),

          if (showSuccessDialog)
            Center(
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                      'سيتم الانتقال الآن...',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

          if (_isGeneratingPdf)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 5,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'جارٍ إنشاء الملف... من فضلك انتظر',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.3,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue.shade800,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String formatNumber(dynamic value) {
    final numberFormat = NumberFormat('#,##0.##', 'ar');

    try {
      if (value is num) {
        return numberFormat.format(value);
      } else if (value is String) {
        String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
        double? parsedValue = double.tryParse(cleanValue);
        return parsedValue != null ? numberFormat.format(parsedValue) : '0';
      }
      return '0';
    } catch (e) {
      return '0';
    }
  }
}
