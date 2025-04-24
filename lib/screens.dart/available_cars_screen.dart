// // // // import 'package:flutter/material.dart';
// // // // import 'package:flutter/services.dart';
// // // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // // import 'package:su_hesapey25/dashboard_screen.dart';
// // // // import 'package:su_hesapey25/drawer_menu.dart';

// // // // class AvailableCarsScreen extends StatefulWidget {
// // // //   const AvailableCarsScreen({super.key});

// // // //   @override
// // // //   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// // // // }

// // // // class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
// // // //   List<Map<String, dynamic>> cars = [];
// // // //   bool isSaving = false;
// // // //   bool showSuccessDialog = false;
// // // //   int? editingIndex;
// // // //   final Map<String, TextEditingController> _controllers = {};

// // // //   @override
// // // //   void initState() {
// // // //     super.initState();
// // // //     _loadData();
// // // //   }

// // // //   @override
// // // //   void dispose() {
// // // //     _controllers.values.forEach((controller) => controller.dispose());
// // // //     super.dispose();
// // // //   }

// // // //   Future<void> _saveData() async {
// // // //     if (isSaving) return;

// // // //     setState(() {
// // // //       isSaving = true;
// // // //     });

// // // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // // //     try {
// // // //       for (var car in cars) {
// // // //         if (car['id'] != null) {
// // // //           await firestore.collection("available_cars").doc(car['id']).update({
// // // //             "النوع": car['النوع'] ?? '',
// // // //             "الموديل": car['الموديل'] ?? '',
// // // //             "المواصفات": car['المواصفات'] ?? '',
// // // //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// // // //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// // // //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// // // //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// // // //             "المالك": car['المالك'] ?? '',
// // // //             "التاريخ": car['التاريخ'] ?? '',
// // // //           });
// // // //         } else if (_isRowBeingEdited(car)) {
// // // //           await firestore.collection("available_cars").add({
// // // //             "النوع": car['النوع'] ?? '',
// // // //             "الموديل": car['الموديل'] ?? '',
// // // //             "المواصفات": car['المواصفات'] ?? '',
// // // //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// // // //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// // // //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// // // //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// // // //             "المالك": car['المالك'] ?? '',
// // // //             "التاريخ": car['التاريخ'] ?? '',
// // // //             "timestamp": FieldValue.serverTimestamp(),
// // // //           });
// // // //         }
// // // //       }

// // // //       setState(() {
// // // //         showSuccessDialog = true;
// // // //         isSaving = false;
// // // //       });

// // // //       Future.delayed(const Duration(seconds: 1), () {
// // // //         if (mounted) {
// // // //           Navigator.pushReplacement(
// // // //             context,
// // // //             MaterialPageRoute(builder: (context) => DashboardScreen()),
// // // //           );
// // // //         }
// // // //       });
// // // //     } catch (e) {
// // // //       setState(() {
// // // //         isSaving = false;
// // // //       });
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
// // // //       );
// // // //     }
// // // //   }

// // // //   bool _isRowEmpty(Map<String, dynamic> row) {
// // // //     return (row['النوع']?.toString() ?? '').isEmpty &&
// // // //         (row['الموديل']?.toString() ?? '').isEmpty &&
// // // //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// // // //         (row['السعر']?.toString() ?? '').isEmpty &&
// // // //         (row['العدد']?.toString() ?? '').isEmpty &&
// // // //         (row['المصروفات']?.toString() ?? '').isEmpty &&
// // // //         (row['المالك']?.toString() ?? '').isEmpty;
// // // //   }

// // // //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// // // //     return (row['النوع']?.toString() ?? '').isNotEmpty ||
// // // //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// // // //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// // // //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// // // //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// // // //         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
// // // //         (row['المالك']?.toString() ?? '').isNotEmpty;
// // // //   }

// // // //   void _loadData() async {
// // // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // // //     try {
// // // //       QuerySnapshot querySnapshot =
// // // //           await firestore
// // // //               .collection("available_cars")
// // // //               .orderBy("timestamp", descending: false)
// // // //               .get();

// // // //       List<Map<String, dynamic>> loadedCars = [];

// // // //       for (var doc in querySnapshot.docs) {
// // // //         loadedCars.add({
// // // //           'id': doc.id,
// // // //           'النوع': doc['النوع'] ?? '',
// // // //           'الموديل': doc['الموديل'] ?? '',
// // // //           'المواصفات': doc['المواصفات'] ?? '',
// // // //           'العدد': doc['العدد'].toString(),
// // // //           'السعر': doc['السعر'].toString(),
// // // //           'المصروفات': doc['المصروفات'].toString(),
// // // //           'الإجمالي': doc['الإجمالي'].toString(),
// // // //           'المالك': doc['المالك'] ?? '',
// // // //           'التاريخ': doc['التاريخ'] ?? '',
// // // //         });
// // // //       }

// // // //       loadedCars.add({
// // // //         'id': null,
// // // //         'النوع': '',
// // // //         'الموديل': '',
// // // //         'المواصفات': '',
// // // //         'العدد': '',
// // // //         'السعر': '',
// // // //         'المصروفات': '',
// // // //         'الإجمالي': '0',
// // // //         'المالك': '',
// // // //         'التاريخ': '',
// // // //       });

// // // //       setState(() {
// // // //         cars = loadedCars;
// // // //       });
// // // //     } catch (e) {
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         SnackBar(content: Text("❌ حدث خطأ أثناء جلب البيانات: $e")),
// // // //       );
// // // //     }
// // // //   }

// // // //   void _onCellChanged(int rowIndex, String key, String value) {
// // // //     setState(() {
// // // //       cars[rowIndex][key] = value;

// // // //       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
// // // //         _updateTotal(rowIndex);
// // // //       }

// // // //       if (rowIndex == cars.length - 1 && _isRowBeingEdited(cars[rowIndex])) {
// // // //         cars.add({
// // // //           'id': null,
// // // //           'النوع': '',
// // // //           'الموديل': '',
// // // //           'المواصفات': '',
// // // //           'العدد': '',
// // // //           'السعر': '',
// // // //           'المصروفات': '',
// // // //           'الإجمالي': '0',
// // // //           'المالك': '',
// // // //           'التاريخ': '',
// // // //         });
// // // //       }
// // // //     });
// // // //   }

// // // //   void _enableEditing(int index) {
// // // //     setState(() {
// // // //       editingIndex = index;
// // // //     });
// // // //   }

// // // //   void _cancelEditing() {
// // // //     setState(() {
// // // //       editingIndex = null;
// // // //     });
// // // //   }

// // // //   Future<void> _deleteRow(int index) async {
// // // //     if (cars[index]['id'] != null) {
// // // //       try {
// // // //         await FirebaseFirestore.instance
// // // //             .collection("available_cars")
// // // //             .doc(cars[index]['id'])
// // // //             .delete();

// // // //         ScaffoldMessenger.of(
// // // //           context,
// // // //         ).showSnackBar(SnackBar(content: Text("تم حذف الصف بنجاح")));
// // // //       } catch (e) {
// // // //         ScaffoldMessenger.of(
// // // //           context,
// // // //         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
// // // //         return;
// // // //       }
// // // //     }

// // // //     setState(() {
// // // //       cars.removeAt(index);

// // // //       if (_isRowEmpty(cars.last)) return;

// // // //       cars.add({
// // // //         'id': null,
// // // //         'النوع': '',
// // // //         'الموديل': '',
// // // //         'المواصفات': '',
// // // //         'العدد': '',
// // // //         'السعر': '',
// // // //         'المصروفات': '',
// // // //         'الإجمالي': '0',
// // // //         'المالك': '',
// // // //         'التاريخ': '',
// // // //       });
// // // //     });
// // // //   }

// // // //   void _updateTotal(int rowIndex) {
// // // //     double price =
// // // //         double.tryParse(cars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// // // //     double expenses =
// // // //         double.tryParse(cars[rowIndex]['المصروفات']?.toString() ?? '0') ?? 0.0;
// // // //     int quantity =
// // // //         int.tryParse(cars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// // // //     double total = (price + expenses) * quantity;
// // // //     cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);

// // // //     if (editingIndex == rowIndex) {
// // // //       setState(() {});
// // // //     }
// // // //   }

// // // //   int _calculateTotalQuantity() {
// // // //     return cars.fold(0, (sum, row) {
// // // //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// // // //     });
// // // //   }

// // // //   double _calculateTotalValue() {
// // // //     return cars.fold(0.0, (sum, row) {
// // // //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// // // //     });
// // // //   }

// // // //   double _calculateGrandTotal() {
// // // //     return cars.fold(0.0, (sum, row) {
// // // //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// // // //     });
// // // //   }

// // // //   double _calculateTotalExpenses() {
// // // //     return cars.fold(0.0, (sum, row) {
// // // //       return sum +
// // // //           (double.tryParse(row['المصروفات']?.toString() ?? '0') ?? 0.0);
// // // //     });
// // // //   }

// // // //   void _confirmDelete(int index) {
// // // //     showDialog(
// // // //       context: context,
// // // //       builder:
// // // //           (context) => AlertDialog(
// // // //             title: Text("تأكيد الحذف"),
// // // //             content: Text(
// // // //               "هل أنت متأكد أنك تريد حذف هذا الصف؟",
// // // //               style: TextStyle(fontSize: 20),
// // // //             ),
// // // //             actions: [
// // // //               TextButton(
// // // //                 onPressed: () => Navigator.pop(context),
// // // //                 child: Text(
// // // //                   "إلغاء",
// // // //                   style: TextStyle(fontSize: 16, color: Colors.blue),
// // // //                 ),
// // // //               ),
// // // //               TextButton(
// // // //                 onPressed: () {
// // // //                   Navigator.pop(context);
// // // //                   _deleteRow(index);
// // // //                 },
// // // //                 child: Text(
// // // //                   "حذف",
// // // //                   style: TextStyle(fontSize: 16, color: Colors.red),
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //     );
// // // //   }

// // // //   Widget _buildSummaryCard(String title, String value) {
// // // //     return Container(
// // // //       width: MediaQuery.of(context).size.width * 0.2,
// // // //       padding: EdgeInsets.all(15),
// // // //       decoration: BoxDecoration(
// // // //         color: Colors.blue.shade800,
// // // //         borderRadius: BorderRadius.circular(10),
// // // //       ),
// // // //       child: Column(
// // // //         children: [
// // // //           Text(
// // // //             title,
// // // //             style: TextStyle(
// // // //               color: Colors.white,
// // // //               fontSize: 16,
// // // //               fontWeight: FontWeight.bold,
// // // //             ),
// // // //           ),
// // // //           SizedBox(height: 5),
// // // //           Text(
// // // //             value,
// // // //             style: TextStyle(
// // // //               color: Colors.white,
// // // //               fontSize: 18,
// // // //               fontWeight: FontWeight.bold,
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   void _confirmSave() {
// // // //     showDialog(
// // // //       context: context,
// // // //       builder:
// // // //           (context) => AlertDialog(
// // // //             title: Text("تأكيد الحفظ"),
// // // //             content: Text(
// // // //               "هل أنت متأكد أنك تريد حفظ البيانات؟",
// // // //               style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
// // // //             ),
// // // //             actions: [
// // // //               TextButton(
// // // //                 onPressed: () => Navigator.pop(context),
// // // //                 child: Text(
// // // //                   "إلغاء",
// // // //                   style: TextStyle(
// // // //                     fontSize: 18,
// // // //                     color: Colors.red,
// // // //                     fontWeight: FontWeight.bold,
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //               TextButton(
// // // //                 onPressed: () {
// // // //                   Navigator.pop(context);
// // // //                   _saveData();
// // // //                 },
// // // //                 child: Text(
// // // //                   "حفظ",
// // // //                   style: TextStyle(
// // // //                     fontSize: 18,
// // // //                     color: Colors.green,
// // // //                     fontWeight: FontWeight.bold,
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //     );
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     final screenWidth = MediaQuery.of(context).size.width;
// // // //     final columns = [
// // // //       'النوع',
// // // //       'الموديل',
// // // //       'المواصفات',
// // // //       'العدد',
// // // //       'السعر',
// // // //       'المصروفات',
// // // //       'الإجمالي',
// // // //       'المالك',
// // // //       'التاريخ',
// // // //     ];
// // // //     final actionColumnWidth = 80.0;
// // // //     final padding = 20.0;
// // // //     final availableWidth = screenWidth - padding - actionColumnWidth;
// // // //     final baseColumnWidth = availableWidth / (columns.length + 1);
// // // //     final normalColumnWidth = baseColumnWidth * 0.9;
// // // //     final wideColumnWidth = baseColumnWidth * 1.5;

// // // //     return Scaffold(
// // // //       appBar: AppBar(
// // // //         title: Text('السيارات الموجودة', style: TextStyle(color: Colors.white)),
// // // //         backgroundColor: Colors.blue.shade800,
// // // //         iconTheme: IconThemeData(color: Colors.white),
// // // //         leading: BackButton(color: Colors.white),
// // // //       ),
// // // //       drawer: DrawerMenu(),
// // // //       body: Stack(
// // // //         children: [
// // // //           Padding(
// // // //             padding: EdgeInsets.symmetric(horizontal: padding / 2),
// // // //             child: Column(
// // // //               children: [
// // // //                 Text(
// // // //                   'إدارة السيارات الموجودة',
// // // //                   style: TextStyle(
// // // //                     fontSize: 22,
// // // //                     fontWeight: FontWeight.bold,
// // // //                     color: Colors.blue.shade800,
// // // //                   ),
// // // //                 ),
// // // //                 SizedBox(height: 10),
// // // //                 Expanded(
// // // //                   child: Container(
// // // //                     decoration: BoxDecoration(
// // // //                       border: Border.all(color: Colors.black, width: 1.0),
// // // //                       borderRadius: BorderRadius.circular(8),
// // // //                     ),
// // // //                     child: Column(
// // // //                       children: [
// // // //                         // رأس الجدول
// // // //                         Container(
// // // //                           color: Colors.grey.shade300,
// // // //                           padding: EdgeInsets.symmetric(vertical: 10),
// // // //                           child: Row(
// // // //                             children: [
// // // //                               ...columns
// // // //                                   .map(
// // // //                                     (title) => Expanded(
// // // //                                       flex:
// // // //                                           title == 'التاريخ' ||
// // // //                                                   title == 'المالك'
// // // //                                               ? 3
// // // //                                               : 2,
// // // //                                       child: Container(
// // // //                                         padding: EdgeInsets.symmetric(
// // // //                                           horizontal: 4,
// // // //                                         ),
// // // //                                         decoration: BoxDecoration(
// // // //                                           border: Border(
// // // //                                             right: BorderSide(
// // // //                                               color: Colors.black,
// // // //                                               width: 1.0,
// // // //                                             ),
// // // //                                           ),
// // // //                                         ),
// // // //                                         child: Text(
// // // //                                           title,
// // // //                                           style: TextStyle(
// // // //                                             fontWeight: FontWeight.bold,
// // // //                                           ),
// // // //                                           textAlign: TextAlign.center,
// // // //                                           overflow: TextOverflow.ellipsis,
// // // //                                         ),
// // // //                                       ),
// // // //                                     ),
// // // //                                   )
// // // //                                   .toList(),
// // // //                               Container(width: actionColumnWidth),
// // // //                             ],
// // // //                           ),
// // // //                         ),
// // // //                         // محتوى الجدول
// // // //                         Expanded(
// // // //                           child: ListView.builder(
// // // //                             itemCount: cars.length,
// // // //                             itemBuilder: (context, index) {
// // // //                               bool isSavedRow = index < cars.length - 1;
// // // //                               bool isEditing = editingIndex == index;

// // // //                               return Container(
// // // //                                 decoration: BoxDecoration(
// // // //                                   border: Border(
// // // //                                     bottom: BorderSide(
// // // //                                       color: Colors.grey.shade300,
// // // //                                       width: 1.0,
// // // //                                     ),
// // // //                                   ),
// // // //                                   color:
// // // //                                       index.isEven
// // // //                                           ? Colors.grey.shade50
// // // //                                           : Colors.white,
// // // //                                 ),
// // // //                                 child: Row(
// // // //                                   children: [
// // // //                                     ...columns
// // // //                                         .map(
// // // //                                           (key) => Expanded(
// // // //                                             flex:
// // // //                                                 key == 'التاريخ' ||
// // // //                                                         key == 'المالك'
// // // //                                                     ? 3
// // // //                                                     : 2,
// // // //                                             child: Container(
// // // //                                               padding: EdgeInsets.symmetric(
// // // //                                                 horizontal: 4,
// // // //                                                 vertical: 8,
// // // //                                               ),
// // // //                                               decoration: BoxDecoration(
// // // //                                                 border: Border(
// // // //                                                   right: BorderSide(
// // // //                                                     color: Colors.black,
// // // //                                                     width: 1.0,
// // // //                                                   ),
// // // //                                                 ),
// // // //                                                 color:
// // // //                                                     isEditing
// // // //                                                         ? Colors.blue.shade50
// // // //                                                         : null,
// // // //                                               ),
// // // //                                               child:
// // // //                                                   key == 'الإجمالي'
// // // //                                                       ? Text(
// // // //                                                         cars[index][key]
// // // //                                                                 ?.toString() ??
// // // //                                                             '',
// // // //                                                         textAlign:
// // // //                                                             TextAlign.center,
// // // //                                                         style: TextStyle(
// // // //                                                           fontSize: 20,
// // // //                                                           color: Colors.black,
// // // //                                                           fontWeight:
// // // //                                                               FontWeight.bold,
// // // //                                                         ),
// // // //                                                         overflow:
// // // //                                                             TextOverflow
// // // //                                                                 .ellipsis,
// // // //                                                       )
// // // //                                                       : TextFormField(
// // // //                                                         controller:
// // // //                                                             _controllers['${index}_$key'] ??=
// // // //                                                                 TextEditingController(
// // // //                                                                   text:
// // // //                                                                       cars[index][key]
// // // //                                                                           ?.toString() ??
// // // //                                                                       '',
// // // //                                                                 ),
// // // //                                                         textAlign:
// // // //                                                             TextAlign.center,
// // // //                                                         style: TextStyle(
// // // //                                                           fontSize: 20,
// // // //                                                           color: Colors.black,
// // // //                                                           fontWeight:
// // // //                                                               FontWeight.bold,
// // // //                                                         ),
// // // //                                                         decoration:
// // // //                                                             InputDecoration(
// // // //                                                               border:
// // // //                                                                   InputBorder
// // // //                                                                       .none,
// // // //                                                               isDense: true,
// // // //                                                               contentPadding:
// // // //                                                                   EdgeInsets
// // // //                                                                       .zero,
// // // //                                                             ),
// // // //                                                         enabled:
// // // //                                                             !isSavedRow ||
// // // //                                                             isEditing,
// // // //                                                         onChanged:
// // // //                                                             (value) =>
// // // //                                                                 _onCellChanged(
// // // //                                                                   index,
// // // //                                                                   key,
// // // //                                                                   value,
// // // //                                                                 ),
// // // //                                                       ),
// // // //                                             ),
// // // //                                           ),
// // // //                                         )
// // // //                                         .toList(),
// // // //                                     if (isSavedRow)
// // // //                                       Container(
// // // //                                         width: actionColumnWidth,
// // // //                                         child: Row(
// // // //                                           mainAxisAlignment:
// // // //                                               MainAxisAlignment.center,
// // // //                                           children: [
// // // //                                             IconButton(
// // // //                                               icon: Icon(
// // // //                                                 isEditing
// // // //                                                     ? Icons.check
// // // //                                                     : Icons.edit,
// // // //                                                 color:
// // // //                                                     isEditing
// // // //                                                         ? Colors.green
// // // //                                                         : Colors.blue,
// // // //                                               ),
// // // //                                               onPressed:
// // // //                                                   () =>
// // // //                                                       isEditing
// // // //                                                           ? _cancelEditing()
// // // //                                                           : _enableEditing(
// // // //                                                             index,
// // // //                                                           ),
// // // //                                             ),
// // // //                                             IconButton(
// // // //                                               icon: Icon(
// // // //                                                 Icons.delete,
// // // //                                                 color: Colors.red,
// // // //                                               ),
// // // //                                               onPressed:
// // // //                                                   () => _confirmDelete(index),
// // // //                                             ),
// // // //                                           ],
// // // //                                         ),
// // // //                                       ),
// // // //                                   ],
// // // //                                 ),
// // // //                               );
// // // //                             },
// // // //                           ),
// // // //                         ),
// // // //                       ],
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //                 Container(
// // // //                   padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// // // //                   decoration: BoxDecoration(
// // // //                     color: Colors.white,
// // // //                     boxShadow: [
// // // //                       BoxShadow(
// // // //                         color: Colors.black26,
// // // //                         blurRadius: 5,
// // // //                         offset: Offset(0, -2),
// // // //                       ),
// // // //                     ],
// // // //                   ),
// // // //                   child: Row(
// // // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // //                     children: [
// // // //                       _buildSummaryCard(
// // // //                         'إجمالي العدد',
// // // //                         _calculateTotalQuantity().toString(),
// // // //                       ),
// // // //                       _buildSummaryCard(
// // // //                         'مجموع الكل',
// // // //                         _calculateGrandTotal().toString(),
// // // //                       ),
// // // //                       _buildSummaryCard(
// // // //                         'إجمالي المصروفات',
// // // //                         _calculateTotalExpenses().toString(),
// // // //                       ),
// // // //                       FloatingActionButton(
// // // //                         onPressed: isSaving ? null : _confirmSave,
// // // //                         backgroundColor: isSaving ? Colors.grey : Colors.red,
// // // //                         child:
// // // //                             isSaving
// // // //                                 ? CircularProgressIndicator(color: Colors.white)
// // // //                                 : Icon(Icons.save, color: Colors.white),
// // // //                       ),
// // // //                     ],
// // // //                   ),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ),

// // // //           // عناصر الـ Stack العلوية
// // // //           if (isSaving) Center(child: CircularProgressIndicator()),
// // // //           if (showSuccessDialog)
// // // //             Center(
// // // //               child: Container(
// // // //                 padding: EdgeInsets.all(20),
// // // //                 decoration: BoxDecoration(
// // // //                   color: Colors.white,
// // // //                   borderRadius: BorderRadius.circular(15),
// // // //                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
// // // //                 ),
// // // //                 child: Column(
// // // //                   mainAxisSize: MainAxisSize.min,
// // // //                   children: [
// // // //                     Icon(Icons.check_circle, color: Colors.green, size: 50),
// // // //                     SizedBox(height: 15),
// // // //                     Text(
// // // //                       'تم الحفظ بنجاح ☺',
// // // //                       style: TextStyle(
// // // //                         fontSize: 20,
// // // //                         fontWeight: FontWeight.bold,
// // // //                       ),
// // // //                     ),
// // // //                     SizedBox(height: 10),
// // // //                     Text(
// // // //                       'سيتم الانتقال الآن...',
// // // //                       style: TextStyle(fontSize: 16),
// // // //                     ),
// // // //                   ],
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:su_hesapey25/dashboard_screen.dart';
// // // import 'package:su_hesapey25/drawer_menu.dart';
// // // import 'package:pdf/pdf.dart';
// // // import 'package:pdf/widgets.dart' as pdfLib;
// // // import 'package:printing/printing.dart';

// // // class AvailableCarsScreen extends StatefulWidget {
// // //   const AvailableCarsScreen({super.key});

// // //   @override
// // //   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// // // }

// // // class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
// // //   List<Map<String, dynamic>> cars = [];
// // //   bool isSaving = false;
// // //   bool showSuccessDialog = false;
// // //   int? editingIndex;
// // //   final Map<String, TextEditingController> _controllers = {};
// // //   pdfLib.Font? _arabicFont;
// // //   bool _isGeneratingPdf = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadData();
// // //     _loadArabicFont();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _controllers.values.forEach((controller) => controller.dispose());
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadArabicFont() async {
// // //     try {
// // //       final fontData = await rootBundle.load(
// // //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// // //       );
// // //       setState(() {
// // //         _arabicFont = pdfLib.Font.ttf(fontData);
// // //       });
// // //     } catch (e) {
// // //       debugPrint('Failed to load font: $e');
// // //     }
// // //   }

// // //   Future<void> generateAvailableCarsPDF(List<Map<String, dynamic>> cars) async {
// // //     if (_arabicFont == null) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// // //       return;
// // //     }

// // //     setState(() {
// // //       _isGeneratingPdf = true;
// // //     });

// // //     try {
// // //       final pdf = pdfLib.Document(
// // //         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// // //       );

// // //       // إضافة صفحة الإحصاءات العامة
// // //       pdf.addPage(
// // //         pdfLib.MultiPage(
// // //           pageFormat: PdfPageFormat.a4,
// // //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// // //           build: (context) => [_buildPdfSummaryPage(cars)],
// // //         ),
// // //       );

// // //       // إضافة صفحة الجدول التفصيلي (بوضع أفقي)
// // //       pdf.addPage(
// // //         pdfLib.MultiPage(
// // //           pageFormat: PdfPageFormat.a4.landscape,
// // //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// // //           build: (context) => [_buildPdfTablePage(cars)],
// // //         ),
// // //       );

// // //       await Printing.layoutPdf(
// // //         onLayout: (PdfPageFormat format) async => pdf.save(),
// // //         name: 'كشف_السيارات_المتاحة_${DateTime.now().millisecondsSinceEpoch}',
// // //       );
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// // //     } finally {
// // //       setState(() {
// // //         _isGeneratingPdf = false;
// // //       });
// // //     }
// // //   }

// // //   pdfLib.Widget _buildPdfSummaryPage(List<Map<String, dynamic>> cars) {
// // //     int totalQuantity = _calculateTotalQuantity();
// // //     double grandTotal = _calculateGrandTotal();
// // //     double totalExpenses = _calculateTotalExpenses();

// // //     return pdfLib.Directionality(
// // //       textDirection: pdfLib.TextDirection.rtl,
// // //       child: pdfLib.Column(
// // //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// // //         children: [
// // //           pdfLib.Text(
// // //             'إدارة السيارات المتاحة',
// // //             style: pdfLib.TextStyle(
// // //               fontSize: 24,
// // //               fontWeight: pdfLib.FontWeight.bold,
// // //               font: _arabicFont,
// // //             ),
// // //           ),
// // //           pdfLib.SizedBox(height: 10),
// // //           pdfLib.Text(
// // //             'التقرير الإحصائي',
// // //             style: pdfLib.TextStyle(fontSize: 20, font: _arabicFont),
// // //           ),
// // //           pdfLib.SizedBox(height: 30),
// // //           pdfLib.Row(
// // //             mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
// // //             children: [
// // //               _buildPdfStatCard('إجمالي العدد', totalQuantity.toString()),
// // //               _buildPdfStatCard(
// // //                 'إجمالي المصروفات',
// // //                 totalExpenses.toStringAsFixed(2),
// // //               ),
// // //               _buildPdfStatCard('مجموع الكل', grandTotal.toStringAsFixed(2)),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfStatCard(String title, String value) {
// // //     return pdfLib.Container(
// // //       width: 150,
// // //       height: 80,
// // //       decoration: pdfLib.BoxDecoration(
// // //         color: PdfColors.blue800,
// // //         borderRadius: pdfLib.BorderRadius.circular(10),
// // //       ),
// // //       padding: const pdfLib.EdgeInsets.all(10),
// // //       child: pdfLib.Column(
// // //         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
// // //         children: [
// // //           pdfLib.Text(
// // //             title,
// // //             style: pdfLib.TextStyle(
// // //               color: PdfColors.white,
// // //               fontSize: 14,
// // //               fontWeight: pdfLib.FontWeight.bold,
// // //               font: _arabicFont,
// // //             ),
// // //           ),
// // //           pdfLib.SizedBox(height: 5),
// // //           pdfLib.Text(
// // //             value,
// // //             style: pdfLib.TextStyle(
// // //               color: PdfColors.white,
// // //               fontSize: 16,
// // //               fontWeight: pdfLib.FontWeight.bold,
// // //               font: _arabicFont,
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfTablePage(List<Map<String, dynamic>> cars) {
// // //     return pdfLib.Directionality(
// // //       textDirection: pdfLib.TextDirection.rtl,
// // //       child: pdfLib.Column(
// // //         children: [
// // //           pdfLib.Text(
// // //             'تفاصيل السيارات المتاحة',
// // //             style: pdfLib.TextStyle(
// // //               fontSize: 20,
// // //               fontWeight: pdfLib.FontWeight.bold,
// // //               font: _arabicFont,
// // //             ),
// // //           ),
// // //           pdfLib.SizedBox(height: 20),
// // //           pdfLib.Table(
// // //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
// // //             columnWidths: {
// // //               0: pdfLib.FlexColumnWidth(0.8), // النوع
// // //               1: pdfLib.FlexColumnWidth(0.8), // الموديل
// // //               2: pdfLib.FlexColumnWidth(1.2), // المواصفات
// // //               3: pdfLib.FlexColumnWidth(0.6), // العدد
// // //               4: pdfLib.FlexColumnWidth(0.8), // السعر
// // //               5: pdfLib.FlexColumnWidth(0.8), // المصروفات
// // //               6: pdfLib.FlexColumnWidth(0.8), // الإجمالي
// // //               7: pdfLib.FlexColumnWidth(1.0), // المالك
// // //               8: pdfLib.FlexColumnWidth(1.0), // التاريخ
// // //             },
// // //             children: [
// // //               // رأس الجدول
// // //               pdfLib.TableRow(
// // //                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// // //                 children: [
// // //                   _buildPdfHeaderCell('النوع'),
// // //                   _buildPdfHeaderCell('الموديل'),
// // //                   _buildPdfHeaderCell('المواصفات'),
// // //                   _buildPdfHeaderCell('العدد'),
// // //                   _buildPdfHeaderCell('السعر'),
// // //                   _buildPdfHeaderCell('المصروفات'),
// // //                   _buildPdfHeaderCell('الإجمالي'),
// // //                   _buildPdfHeaderCell('المالك'),
// // //                   _buildPdfHeaderCell('التاريخ'),
// // //                 ],
// // //               ),
// // //               // بيانات الجدول
// // //               ...cars
// // //                   .where((car) => car['id'] != null) // استبعاد الصف الفارغ
// // //                   .map(
// // //                     (car) => pdfLib.TableRow(
// // //                       children: [
// // //                         _buildPdfDataCell(car['النوع']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['المصروفات']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
// // //                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['التاريخ']?.toString() ?? ''),
// // //                       ],
// // //                     ),
// // //                   )
// // //                   .toList(),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfHeaderCell(String text) {
// // //     return pdfLib.Padding(
// // //       padding: const pdfLib.EdgeInsets.all(5),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(
// // //           fontWeight: pdfLib.FontWeight.bold,
// // //           font: _arabicFont,
// // //           fontSize: 10,
// // //         ),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfDataCell(String text) {
// // //     return pdfLib.Padding(
// // //       padding: const pdfLib.EdgeInsets.all(3),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 9),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _saveData() async {
// // //     if (isSaving) return;

// // //     setState(() {
// // //       isSaving = true;
// // //     });

// // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // //     try {
// // //       for (var car in cars) {
// // //         if (car['id'] != null) {
// // //           await firestore.collection("available_cars").doc(car['id']).update({
// // //             "النوع": car['النوع'] ?? '',
// // //             "الموديل": car['الموديل'] ?? '',
// // //             "المواصفات": car['المواصفات'] ?? '',
// // //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// // //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// // //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// // //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// // //             "المالك": car['المالك'] ?? '',
// // //             "التاريخ": car['التاريخ'] ?? '',
// // //           });
// // //         } else if (_isRowBeingEdited(car)) {
// // //           await firestore.collection("available_cars").add({
// // //             "النوع": car['النوع'] ?? '',
// // //             "الموديل": car['الموديل'] ?? '',
// // //             "المواصفات": car['المواصفات'] ?? '',
// // //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// // //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// // //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// // //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// // //             "المالك": car['المالك'] ?? '',
// // //             "التاريخ": car['التاريخ'] ?? '',
// // //             "timestamp": FieldValue.serverTimestamp(),
// // //           });
// // //         }
// // //       }

// // //       setState(() {
// // //         showSuccessDialog = true;
// // //         isSaving = false;
// // //       });

// // //       Future.delayed(const Duration(seconds: 1), () {
// // //         if (mounted) {
// // //           Navigator.pushReplacement(
// // //             context,
// // //             MaterialPageRoute(builder: (context) => DashboardScreen()),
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
// // //     return (row['النوع']?.toString() ?? '').isEmpty &&
// // //         (row['الموديل']?.toString() ?? '').isEmpty &&
// // //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// // //         (row['السعر']?.toString() ?? '').isEmpty &&
// // //         (row['العدد']?.toString() ?? '').isEmpty &&
// // //         (row['المصروفات']?.toString() ?? '').isEmpty &&
// // //         (row['المالك']?.toString() ?? '').isEmpty;
// // //   }

// // //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// // //     return (row['النوع']?.toString() ?? '').isNotEmpty ||
// // //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// // //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// // //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// // //         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['المالك']?.toString() ?? '').isNotEmpty;
// // //   }

// // //   void _loadData() async {
// // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // //     try {
// // //       QuerySnapshot querySnapshot =
// // //           await firestore
// // //               .collection("available_cars")
// // //               .orderBy("timestamp", descending: false)
// // //               .get();

// // //       List<Map<String, dynamic>> loadedCars = [];

// // //       for (var doc in querySnapshot.docs) {
// // //         loadedCars.add({
// // //           'id': doc.id,
// // //           'النوع': doc['النوع'] ?? '',
// // //           'الموديل': doc['الموديل'] ?? '',
// // //           'المواصفات': doc['المواصفات'] ?? '',
// // //           'العدد': doc['العدد'].toString(),
// // //           'السعر': doc['السعر'].toString(),
// // //           'المصروفات': doc['المصروفات'].toString(),
// // //           'الإجمالي': doc['الإجمالي'].toString(),
// // //           'المالك': doc['المالك'] ?? '',
// // //           'التاريخ': doc['التاريخ'] ?? '',
// // //         });
// // //       }

// // //       loadedCars.add({
// // //         'id': null,
// // //         'النوع': '',
// // //         'الموديل': '',
// // //         'المواصفات': '',
// // //         'العدد': '',
// // //         'السعر': '',
// // //         'المصروفات': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //         'التاريخ': '',
// // //       });

// // //       setState(() {
// // //         cars = loadedCars;
// // //       });
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("❌ حدث خطأ أثناء جلب البيانات: $e")),
// // //       );
// // //     }
// // //   }

// // //   void _onCellChanged(int rowIndex, String key, String value) {
// // //     setState(() {
// // //       cars[rowIndex][key] = value;

// // //       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
// // //         _updateTotal(rowIndex);
// // //       }

// // //       if (rowIndex == cars.length - 1 && _isRowBeingEdited(cars[rowIndex])) {
// // //         cars.add({
// // //           'id': null,
// // //           'النوع': '',
// // //           'الموديل': '',
// // //           'المواصفات': '',
// // //           'العدد': '',
// // //           'السعر': '',
// // //           'المصروفات': '',
// // //           'الإجمالي': '0',
// // //           'المالك': '',
// // //           'التاريخ': '',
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
// // //     if (cars[index]['id'] != null) {
// // //       try {
// // //         await FirebaseFirestore.instance
// // //             .collection("available_cars")
// // //             .doc(cars[index]['id'])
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
// // //       cars.removeAt(index);

// // //       if (_isRowEmpty(cars.last)) return;

// // //       cars.add({
// // //         'id': null,
// // //         'النوع': '',
// // //         'الموديل': '',
// // //         'المواصفات': '',
// // //         'العدد': '',
// // //         'السعر': '',
// // //         'المصروفات': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //         'التاريخ': '',
// // //       });
// // //     });
// // //   }

// // //   void _updateTotal(int rowIndex) {
// // //     double price =
// // //         double.tryParse(cars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// // //     double expenses =
// // //         double.tryParse(cars[rowIndex]['المصروفات']?.toString() ?? '0') ?? 0.0;
// // //     int quantity =
// // //         int.tryParse(cars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// // //     double total = (price + expenses) * quantity;
// // //     cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);

// // //     if (editingIndex == rowIndex) {
// // //       setState(() {});
// // //     }
// // //   }

// // //   int _calculateTotalQuantity() {
// // //     return cars.fold(0, (sum, row) {
// // //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// // //     });
// // //   }

// // //   double _calculateTotalValue() {
// // //     return cars.fold(0.0, (sum, row) {
// // //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// // //     });
// // //   }

// // //   double _calculateGrandTotal() {
// // //     return cars.fold(0.0, (sum, row) {
// // //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// // //     });
// // //   }

// // //   double _calculateTotalExpenses() {
// // //     return cars.fold(0.0, (sum, row) {
// // //       return sum +
// // //           (double.tryParse(row['المصروفات']?.toString() ?? '0') ?? 0.0);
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

// // //   Widget _buildSummaryCard(String title, String value) {
// // //     return Container(
// // //       width: MediaQuery.of(context).size.width * 0.2,
// // //       padding: EdgeInsets.all(15),
// // //       decoration: BoxDecoration(
// // //         color: Colors.blue.shade800,
// // //         borderRadius: BorderRadius.circular(10),
// // //       ),
// // //       child: Column(
// // //         children: [
// // //           Text(
// // //             title,
// // //             style: TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 16,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //           SizedBox(height: 5),
// // //           Text(
// // //             value,
// // //             style: TextStyle(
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

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final screenWidth = MediaQuery.of(context).size.width;
// // //     final columns = [
// // //       'النوع',
// // //       'الموديل',
// // //       'المواصفات',
// // //       'العدد',
// // //       'السعر',
// // //       'المصروفات',
// // //       'الإجمالي',
// // //       'المالك',
// // //       'التاريخ',
// // //     ];
// // //     final actionColumnWidth = 80.0;
// // //     final padding = 20.0;
// // //     final availableWidth = screenWidth - padding - actionColumnWidth;
// // //     final baseColumnWidth = availableWidth / (columns.length + 1);
// // //     final normalColumnWidth = baseColumnWidth * 0.9;
// // //     final wideColumnWidth = baseColumnWidth * 1.5;

// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: Text('السيارات الموجودة', style: TextStyle(color: Colors.white)),
// // //         backgroundColor: Colors.blue.shade800,
// // //         iconTheme: IconThemeData(color: Colors.white),
// // //         leading: BackButton(color: Colors.white),
// // //         actions: [
// // //           IconButton(
// // //             icon: Icon(Icons.picture_as_pdf, color: Colors.white),
// // //             onPressed:
// // //                 _isGeneratingPdf
// // //                     ? null
// // //                     : () async {
// // //                       final filteredCars =
// // //                           cars.where((car) => car['id'] != null).toList();
// // //                       await generateAvailableCarsPDF(filteredCars);
// // //                     },
// // //             tooltip: 'تصدير إلى PDF',
// // //           ),
// // //         ],
// // //       ),
// // //       drawer: DrawerMenu(),
// // //       body: Stack(
// // //         children: [
// // //           Padding(
// // //             padding: EdgeInsets.symmetric(horizontal: padding / 2),
// // //             child: Column(
// // //               children: [
// // //                 Text(
// // //                   'إدارة السيارات الموجودة',
// // //                   style: TextStyle(
// // //                     fontSize: 22,
// // //                     fontWeight: FontWeight.bold,
// // //                     color: Colors.blue.shade800,
// // //                   ),
// // //                 ),
// // //                 SizedBox(height: 10),
// // //                 Expanded(
// // //                   child: Container(
// // //                     decoration: BoxDecoration(
// // //                       border: Border.all(color: Colors.black, width: 1.0),
// // //                       borderRadius: BorderRadius.circular(8),
// // //                     ),
// // //                     child: Column(
// // //                       children: [
// // //                         // رأس الجدول
// // //                         Container(
// // //                           color: Colors.grey.shade300,
// // //                           padding: EdgeInsets.symmetric(vertical: 10),
// // //                           child: Row(
// // //                             children: [
// // //                               ...columns
// // //                                   .map(
// // //                                     (title) => Expanded(
// // //                                       flex:
// // //                                           title == 'التاريخ' ||
// // //                                                   title == 'المالك'
// // //                                               ? 3
// // //                                               : 2,
// // //                                       child: Container(
// // //                                         padding: EdgeInsets.symmetric(
// // //                                           horizontal: 4,
// // //                                         ),
// // //                                         decoration: BoxDecoration(
// // //                                           border: Border(
// // //                                             right: BorderSide(
// // //                                               color: Colors.black,
// // //                                               width: 1.0,
// // //                                             ),
// // //                                           ),
// // //                                         ),
// // //                                         child: Text(
// // //                                           title,
// // //                                           style: TextStyle(
// // //                                             fontWeight: FontWeight.bold,
// // //                                           ),
// // //                                           textAlign: TextAlign.center,
// // //                                           overflow: TextOverflow.ellipsis,
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                   )
// // //                                   .toList(),
// // //                               Container(width: actionColumnWidth),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                         // محتوى الجدول
// // //                         Expanded(
// // //                           child: ListView.builder(
// // //                             itemCount: cars.length,
// // //                             itemBuilder: (context, index) {
// // //                               bool isSavedRow = index < cars.length - 1;
// // //                               bool isEditing = editingIndex == index;

// // //                               return Container(
// // //                                 decoration: BoxDecoration(
// // //                                   border: Border(
// // //                                     bottom: BorderSide(
// // //                                       color: Colors.grey.shade300,
// // //                                       width: 1.0,
// // //                                     ),
// // //                                   ),
// // //                                   color:
// // //                                       index.isEven
// // //                                           ? Colors.grey.shade50
// // //                                           : Colors.white,
// // //                                 ),
// // //                                 child: Row(
// // //                                   children: [
// // //                                     ...columns
// // //                                         .map(
// // //                                           (key) => Expanded(
// // //                                             flex:
// // //                                                 key == 'التاريخ' ||
// // //                                                         key == 'المالك'
// // //                                                     ? 3
// // //                                                     : 2,
// // //                                             child: Container(
// // //                                               padding: EdgeInsets.symmetric(
// // //                                                 horizontal: 4,
// // //                                                 vertical: 8,
// // //                                               ),
// // //                                               decoration: BoxDecoration(
// // //                                                 border: Border(
// // //                                                   right: BorderSide(
// // //                                                     color: Colors.black,
// // //                                                     width: 1.0,
// // //                                                   ),
// // //                                                 ),
// // //                                                 color:
// // //                                                     isEditing
// // //                                                         ? Colors.blue.shade50
// // //                                                         : null,
// // //                                               ),
// // //                                               child:
// // //                                                   key == 'الإجمالي'
// // //                                                       ? Text(
// // //                                                         cars[index][key]
// // //                                                                 ?.toString() ??
// // //                                                             '',
// // //                                                         textAlign:
// // //                                                             TextAlign.center,
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           color: Colors.black,
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                         ),
// // //                                                         overflow:
// // //                                                             TextOverflow
// // //                                                                 .ellipsis,
// // //                                                       )
// // //                                                       : TextFormField(
// // //                                                         controller:
// // //                                                             _controllers['${index}_$key'] ??=
// // //                                                                 TextEditingController(
// // //                                                                   text:
// // //                                                                       cars[index][key]
// // //                                                                           ?.toString() ??
// // //                                                                       '',
// // //                                                                 ),
// // //                                                         textAlign:
// // //                                                             TextAlign.center,
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           color: Colors.black,
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                         ),
// // //                                                         decoration:
// // //                                                             InputDecoration(
// // //                                                               border:
// // //                                                                   InputBorder
// // //                                                                       .none,
// // //                                                               isDense: true,
// // //                                                               contentPadding:
// // //                                                                   EdgeInsets
// // //                                                                       .zero,
// // //                                                             ),
// // //                                                         enabled:
// // //                                                             !isSavedRow ||
// // //                                                             isEditing,
// // //                                                         onChanged:
// // //                                                             (value) =>
// // //                                                                 _onCellChanged(
// // //                                                                   index,
// // //                                                                   key,
// // //                                                                   value,
// // //                                                                 ),
// // //                                                       ),
// // //                                             ),
// // //                                           ),
// // //                                         )
// // //                                         .toList(),
// // //                                     if (isSavedRow)
// // //                                       Container(
// // //                                         width: actionColumnWidth,
// // //                                         child: Row(
// // //                                           mainAxisAlignment:
// // //                                               MainAxisAlignment.center,
// // //                                           children: [
// // //                                             IconButton(
// // //                                               icon: Icon(
// // //                                                 isEditing
// // //                                                     ? Icons.check
// // //                                                     : Icons.edit,
// // //                                                 color:
// // //                                                     isEditing
// // //                                                         ? Colors.green
// // //                                                         : Colors.blue,
// // //                                               ),
// // //                                               onPressed:
// // //                                                   () =>
// // //                                                       isEditing
// // //                                                           ? _cancelEditing()
// // //                                                           : _enableEditing(
// // //                                                             index,
// // //                                                           ),
// // //                                             ),
// // //                                             IconButton(
// // //                                               icon: Icon(
// // //                                                 Icons.delete,
// // //                                                 color: Colors.red,
// // //                                               ),
// // //                                               onPressed:
// // //                                                   () => _confirmDelete(index),
// // //                                             ),
// // //                                           ],
// // //                                         ),
// // //                                       ),
// // //                                   ],
// // //                                 ),
// // //                               );
// // //                             },
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 Container(
// // //                   padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// // //                   decoration: BoxDecoration(
// // //                     color: Colors.white,
// // //                     boxShadow: [
// // //                       BoxShadow(
// // //                         color: Colors.black26,
// // //                         blurRadius: 5,
// // //                         offset: Offset(0, -2),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   child: Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       _buildSummaryCard(
// // //                         'إجمالي العدد',
// // //                         _calculateTotalQuantity().toString(),
// // //                       ),
// // //                       _buildSummaryCard(
// // //                         'مجموع الكل',
// // //                         _calculateGrandTotal().toString(),
// // //                       ),
// // //                       _buildSummaryCard(
// // //                         'إجمالي المصروفات',
// // //                         _calculateTotalExpenses().toString(),
// // //                       ),
// // //                       Row(
// // //                         children: [
// // //                           FloatingActionButton(
// // //                             heroTag: 'pdf_button',
// // //                             onPressed:
// // //                                 _isGeneratingPdf
// // //                                     ? null
// // //                                     : () async {
// // //                                       final filteredCars =
// // //                                           cars
// // //                                               .where((car) => car['id'] != null)
// // //                                               .toList();
// // //                                       await generateAvailableCarsPDF(
// // //                                         filteredCars,
// // //                                       );
// // //                                     },
// // //                             backgroundColor:
// // //                                 _isGeneratingPdf ? Colors.grey : Colors.red,
// // //                             mini: true,
// // //                             child:
// // //                                 _isGeneratingPdf
// // //                                     ? CircularProgressIndicator(
// // //                                       color: Colors.white,
// // //                                     )
// // //                                     : Icon(
// // //                                       Icons.picture_as_pdf,
// // //                                       color: Colors.white,
// // //                                     ),
// // //                           ),
// // //                           SizedBox(width: 10),
// // //                           FloatingActionButton(
// // //                             heroTag: 'save_button',
// // //                             onPressed: isSaving ? null : _confirmSave,
// // //                             backgroundColor:
// // //                                 isSaving ? Colors.grey : Colors.green,
// // //                             mini: true,
// // //                             child:
// // //                                 isSaving
// // //                                     ? CircularProgressIndicator(
// // //                                       color: Colors.white,
// // //                                     )
// // //                                     : Icon(Icons.save, color: Colors.white),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),

// // //           // عناصر الـ Stack العلوية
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
// // //           if (_isGeneratingPdf)
// // //             Container(
// // //               color: Colors.black.withOpacity(0.5),
// // //               child: Center(
// // //                 child: Column(
// // //                   mainAxisAlignment: MainAxisAlignment.center,
// // //                   children: [
// // //                     const CircularProgressIndicator(
// // //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// // //                       strokeWidth: 5,
// // //                     ),
// // //                     const SizedBox(height: 20),
// // //                     const Text(
// // //                       'جارٍ إنشاء الملف... من فضلك انتظر',
// // //                       style: TextStyle(
// // //                         color: Colors.white,
// // //                         fontSize: 20,
// // //                         fontWeight: FontWeight.bold,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:su_hesapey25/dashboard_screen.dart';
// // // import 'package:su_hesapey25/drawer_menu.dart';
// // // import 'package:pdf/pdf.dart';
// // // import 'package:pdf/widgets.dart' as pdfLib;
// // // import 'package:printing/printing.dart';

// // // class AvailableCarsScreen extends StatefulWidget {
// // //   const AvailableCarsScreen({super.key});

// // //   @override
// // //   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// // // }

// // // class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
// // //   List<Map<String, dynamic>> cars = [];
// // //   bool isSaving = false;
// // //   bool showSuccessDialog = false;
// // //   int? editingIndex;
// // //   final Map<String, TextEditingController> _controllers = {};
// // //   pdfLib.Font? _arabicFont;
// // //   bool _isGeneratingPdf = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadData();
// // //     _loadArabicFont();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _controllers.values.forEach((controller) => controller.dispose());
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadArabicFont() async {
// // //     try {
// // //       final fontData = await rootBundle.load(
// // //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// // //       );
// // //       setState(() {
// // //         _arabicFont = pdfLib.Font.ttf(fontData);
// // //       });
// // //     } catch (e) {
// // //       debugPrint('Failed to load font: $e');
// // //     }
// // //   }

// // //   Future<void> generateAvailableCarsPDF(List<Map<String, dynamic>> cars) async {
// // //     if (_arabicFont == null) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// // //       return;
// // //     }

// // //     setState(() {
// // //       _isGeneratingPdf = true;
// // //     });

// // //     try {
// // //       final pdf = pdfLib.Document(
// // //         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// // //       );

// // //       // صفحة الإحصاءات (عمودية)
// // //       pdf.addPage(
// // //         pdfLib.MultiPage(
// // //           pageFormat: PdfPageFormat.a4.portrait,
// // //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// // //           build: (context) => [_buildPdfSummaryPage(cars)],
// // //         ),
// // //       );

// // //       // صفحة الجدول (أفقية تلقائياً)
// // //       pdf.addPage(
// // //         pdfLib.MultiPage(
// // //           pageFormat: PdfPageFormat.a4.portrait,
// // //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// // //           build: (context) => [_buildPdfTablePage(cars)],
// // //         ),
// // //       );

// // //       await Printing.layoutPdf(
// // //         onLayout: (PdfPageFormat format) async => pdf.save(),
// // //         name: 'كشف_السيارات_المتاحة_${DateTime.now().millisecondsSinceEpoch}',
// // //       );
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
// // //     } finally {
// // //       setState(() {
// // //         _isGeneratingPdf = false;
// // //       });
// // //     }
// // //   }

// // //   pdfLib.Widget _buildPdfSummaryPage(List<Map<String, dynamic>> cars) {
// // //     int totalQuantity = _calculateTotalQuantity();
// // //     double grandTotal = _calculateGrandTotal();
// // //     double totalExpenses = _calculateTotalExpenses();

// // //     return pdfLib.Directionality(
// // //       textDirection: pdfLib.TextDirection.rtl,
// // //       child: pdfLib.Column(
// // //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// // //         children: [
// // //           pdfLib.Text(
// // //             'تقرير السيارات الموجودة',
// // //             style: pdfLib.TextStyle(
// // //               fontSize: 24,
// // //               fontWeight: pdfLib.FontWeight.bold,
// // //               font: _arabicFont,
// // //             ),
// // //           ),
// // //           pdfLib.SizedBox(height: 20),
// // //           pdfLib.Table(
// // //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1),
// // //             children: [
// // //               pdfLib.TableRow(
// // //                 children: [
// // //                   _buildPdfHeaderCell('إجمالي العدد'),
// // //                   _buildPdfHeaderCell('إجمالي المصروفات'),
// // //                   _buildPdfHeaderCell('المجموع الكلي'),
// // //                 ],
// // //               ),
// // //               pdfLib.TableRow(
// // //                 children: [
// // //                   _buildPdfDataCell(totalQuantity.toString()),
// // //                   _buildPdfDataCell(totalExpenses.toStringAsFixed(2)),
// // //                   _buildPdfDataCell(grandTotal.toStringAsFixed(2)),
// // //                 ],
// // //               ),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfTablePage(List<Map<String, dynamic>> cars) {
// // //     return pdfLib.Directionality(
// // //       textDirection: pdfLib.TextDirection.rtl,
// // //       child: pdfLib.Column(
// // //         children: [
// // //           pdfLib.Text(
// // //             'تفاصيل السيارات الموجودة',
// // //             style: pdfLib.TextStyle(
// // //               fontSize: 20,
// // //               fontWeight: pdfLib.FontWeight.bold,
// // //               font: _arabicFont,
// // //             ),
// // //           ),
// // //           pdfLib.SizedBox(height: 15),
// // //           pdfLib.Table(
// // //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
// // //             columnWidths: {
// // //               0: pdfLib.FlexColumnWidth(1.2), // النوع
// // //               1: pdfLib.FlexColumnWidth(1.0), // الموديل
// // //               2: pdfLib.FlexColumnWidth(1.5), // المواصفات
// // //               3: pdfLib.FlexColumnWidth(0.8), // العدد
// // //               4: pdfLib.FlexColumnWidth(1.0), // السعر
// // //               5: pdfLib.FlexColumnWidth(1.2), // المصروفات
// // //               6: pdfLib.FlexColumnWidth(1.0), // الإجمالي
// // //               7: pdfLib.FlexColumnWidth(1.2), // المالك
// // //               8: pdfLib.FlexColumnWidth(1.4), // التاريخ
// // //             },
// // //             children: [
// // //               pdfLib.TableRow(
// // //                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// // //                 children: [
// // //                   _buildPdfHeaderCell('النوع'),
// // //                   _buildPdfHeaderCell('الموديل'),
// // //                   _buildPdfHeaderCell('المواصفات'),
// // //                   _buildPdfHeaderCell('العدد'),
// // //                   _buildPdfHeaderCell('السعر'),
// // //                   _buildPdfHeaderCell('المصروفات'),
// // //                   _buildPdfHeaderCell('الإجمالي'),
// // //                   _buildPdfHeaderCell('المالك'),
// // //                   _buildPdfHeaderCell('التاريخ'),
// // //                 ],
// // //               ),
// // //               ...cars
// // //                   .where((car) => car['id'] != null)
// // //                   .map(
// // //                     (car) => pdfLib.TableRow(
// // //                       children: [
// // //                         _buildPdfDataCell(car['النوع']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['المصروفات']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
// // //                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
// // //                         _buildPdfDataCell(car['التاريخ']?.toString() ?? ''),
// // //                       ],
// // //                     ),
// // //                   )
// // //                   .toList(),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfHeaderCell(String text) {
// // //     return pdfLib.Padding(
// // //       padding: const pdfLib.EdgeInsets.all(5),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(
// // //           fontWeight: pdfLib.FontWeight.bold,
// // //           font: _arabicFont,
// // //           fontSize: 12,
// // //         ),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   pdfLib.Widget _buildPdfDataCell(String text) {
// // //     return pdfLib.Padding(
// // //       padding: const pdfLib.EdgeInsets.all(4),
// // //       child: pdfLib.Text(
// // //         text,
// // //         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
// // //         textAlign: pdfLib.TextAlign.center,
// // //       ),
// // //     );
// // //   }

// // //   // باقي الدوال保持不变 (نفس الدوال في الكود الأصلي)
// // //   Future<void> _saveData() async {
// // //     if (isSaving) return;
// // //     setState(() => isSaving = true);

// // //     try {
// // //       FirebaseFirestore firestore = FirebaseFirestore.instance;
// // //       for (var car in cars) {
// // //         if (car['id'] != null) {
// // //           await firestore.collection("available_cars").doc(car['id']).update({
// // //             "النوع": car['النوع'],
// // //             "الموديل": car['الموديل'],
// // //             "المواصفات": car['المواصفات'],
// // //             "العدد": int.parse(car['العدد'] ?? '0'),
// // //             "السعر": double.parse(car['السعر'] ?? '0'),
// // //             "المصروفات": double.parse(car['المصروفات'] ?? '0'),
// // //             "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
// // //             "المالك": car['المالك'],
// // //             "التاريخ": car['التاريخ'],
// // //           });
// // //         } else if (_isRowBeingEdited(car)) {
// // //           await firestore.collection("available_cars").add({
// // //             "النوع": car['النوع'],
// // //             "الموديل": car['الموديل'],
// // //             "المواصفات": car['المواصفات'],
// // //             "العدد": int.parse(car['العدد'] ?? '0'),
// // //             "السعر": double.parse(car['السعر'] ?? '0'),
// // //             "المصروفات": double.parse(car['المصروفات'] ?? '0'),
// // //             "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
// // //             "المالك": car['المالك'],
// // //             "التاريخ": car['التاريخ'],
// // //             "timestamp": FieldValue.serverTimestamp(),
// // //           });
// // //         }
// // //       }

// // //       setState(() {
// // //         showSuccessDialog = true;
// // //         isSaving = false;
// // //       });

// // //       Future.delayed(const Duration(seconds: 1), () {
// // //         if (mounted)
// // //           Navigator.pushReplacement(
// // //             context,
// // //             MaterialPageRoute(builder: (_) => DashboardScreen()),
// // //           );
// // //       });
// // //     } catch (e) {
// // //       setState(() => isSaving = false);
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
// // //     }
// // //   }

// // //   bool _isRowEmpty(Map<String, dynamic> row) {
// // //     return (row['النوع']?.toString() ?? '').isEmpty &&
// // //         (row['الموديل']?.toString() ?? '').isEmpty &&
// // //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// // //         (row['السعر']?.toString() ?? '').isEmpty &&
// // //         (row['العدد']?.toString() ?? '').isEmpty &&
// // //         (row['المصروفات']?.toString() ?? '').isEmpty &&
// // //         (row['المالك']?.toString() ?? '').isEmpty;
// // //   }

// // //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// // //     return (row['النوع']?.toString() ?? '').isNotEmpty ||
// // //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// // //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// // //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// // //         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['المالك']?.toString() ?? '').isNotEmpty;
// // //   }

// // //   void _loadData() async {
// // //     try {
// // //       QuerySnapshot query =
// // //           await FirebaseFirestore.instance
// // //               .collection("available_cars")
// // //               .orderBy("timestamp")
// // //               .get();

// // //       List<Map<String, dynamic>> loadedCars = [];
// // //       for (var doc in query.docs) {
// // //         loadedCars.add({
// // //           'id': doc.id,
// // //           'النوع': doc['النوع'] ?? '',
// // //           'الموديل': doc['الموديل'] ?? '',
// // //           'المواصفات': doc['المواصفات'] ?? '',
// // //           'العدد': doc['العدد'].toString(),
// // //           'السعر': doc['السعر'].toString(),
// // //           'المصروفات': doc['المصروفات'].toString(),
// // //           'الإجمالي': doc['الإجمالي'].toString(),
// // //           'المالك': doc['المالك'] ?? '',
// // //           'التاريخ': doc['التاريخ'] ?? '',
// // //         });
// // //       }

// // //       loadedCars.add({
// // //         'id': null,
// // //         'النوع': '',
// // //         'الموديل': '',
// // //         'المواصفات': '',
// // //         'العدد': '',
// // //         'السعر': '',
// // //         'المصروفات': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //         'التاريخ': '',
// // //       });

// // //       setState(() => cars = loadedCars);
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ في جلب البيانات: $e")));
// // //     }
// // //   }

// // //   void _onCellChanged(int rowIndex, String key, String value) {
// // //     setState(() {
// // //       cars[rowIndex][key] = value;
// // //       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
// // //         _updateTotal(rowIndex);
// // //       }
// // //       if (rowIndex == cars.length - 1 && _isRowBeingEdited(cars[rowIndex])) {
// // //         cars.add({
// // //           'id': null,
// // //           'النوع': '',
// // //           'الموديل': '',
// // //           'المواصفات': '',
// // //           'العدد': '',
// // //           'السعر': '',
// // //           'المصروفات': '',
// // //           'الإجمالي': '0',
// // //           'المالك': '',
// // //           'التاريخ': '',
// // //         });
// // //       }
// // //     });
// // //   }

// // //   void _updateTotal(int rowIndex) {
// // //     double price = double.tryParse(cars[rowIndex]['السعر'] ?? '0') ?? 0;
// // //     double expenses = double.tryParse(cars[rowIndex]['المصروفات'] ?? '0') ?? 0;
// // //     int quantity = int.tryParse(cars[rowIndex]['العدد'] ?? '0') ?? 0;
// // //     double total = (price + expenses) * quantity;
// // //     setState(() => cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2));
// // //   }

// // //   int _calculateTotalQuantity() {
// // //     return cars.fold(
// // //       0,
// // //       (sum, car) => sum + (int.tryParse(car['العدد'] ?? '0') ?? 0),
// // //     );
// // //   }

// // //   double _calculateGrandTotal() {
// // //     return cars.fold(
// // //       0.0,
// // //       (sum, car) => sum + (double.tryParse(car['الإجمالي'] ?? '0') ?? 0),
// // //     );
// // //   }

// // //   double _calculateTotalExpenses() {
// // //     return cars.fold(
// // //       0.0,
// // //       (sum, car) => sum + (double.tryParse(car['المصروفات'] ?? '0') ?? 0),
// // //     );
// // //   }

// // //   void _enableEditing(int index) => setState(() => editingIndex = index);
// // //   void _cancelEditing() => setState(() => editingIndex = null);

// // //   Future<void> _deleteRow(int index) async {
// // //     if (cars[index]['id'] != null) {
// // //       try {
// // //         await FirebaseFirestore.instance
// // //             .collection("available_cars")
// // //             .doc(cars[index]['id'])
// // //             .delete();
// // //         ScaffoldMessenger.of(
// // //           context,
// // //         ).showSnackBar(SnackBar(content: Text("تم الحذف بنجاح")));
// // //       } catch (e) {
// // //         ScaffoldMessenger.of(
// // //           context,
// // //         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
// // //         return;
// // //       }
// // //     }

// // //     setState(() {
// // //       cars.removeAt(index);
// // //       if (_isRowEmpty(cars.last)) return;
// // //       cars.add({
// // //         'id': null,
// // //         'النوع': '',
// // //         'الموديل': '',
// // //         'المواصفات': '',
// // //         'العدد': '',
// // //         'السعر': '',
// // //         'المصروفات': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //         'التاريخ': '',
// // //       });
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

// // //   Widget _buildSummaryCard(String title, String value) {
// // //     return Container(
// // //       width: MediaQuery.of(context).size.width * 0.2,
// // //       padding: EdgeInsets.all(15),
// // //       decoration: BoxDecoration(
// // //         color: Colors.blue.shade800,
// // //         borderRadius: BorderRadius.circular(10),
// // //       ),
// // //       child: Column(
// // //         children: [
// // //           Text(
// // //             title,
// // //             style: TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 16,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //           SizedBox(height: 5),
// // //           Text(
// // //             value,
// // //             style: TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 18,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHeaderCell(String title) {
// // //     return Expanded(
// // //       child: Container(
// // //         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
// // //         decoration: BoxDecoration(
// // //           border: Border(right: BorderSide(color: Colors.black, width: 1)),
// // //         ),
// // //         child: Text(
// // //           title,
// // //           style: TextStyle(fontWeight: FontWeight.bold),
// // //           textAlign: TextAlign.center,
// // //           overflow: TextOverflow.ellipsis,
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
// // //     bool editable = !isSavedRow || isEditing;
// // //     return Expanded(
// // //       child: Container(
// // //         padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
// // //         decoration: BoxDecoration(
// // //           border:
// // //               hasBorder
// // //                   ? Border(right: BorderSide(color: Colors.black, width: 1))
// // //                   : null,
// // //           color: isEditing ? Colors.blue.shade50 : null,
// // //         ),
// // //         child:
// // //             key == 'الإجمالي'
// // //                 ? Text(
// // //                   cars[index][key] ?? '',
// // //                   textAlign: TextAlign.center,
// // //                   style: TextStyle(
// // //                     fontSize: 20,
// // //                     fontWeight: FontWeight.bold,
// // //                     color:
// // //                         isSavedRow && !isEditing
// // //                             ? Color.fromARGB(255, 0, 0, 0)
// // //                             : Colors.black,
// // //                   ),
// // //                   overflow: TextOverflow.ellipsis,
// // //                 )
// // //                 : TextFormField(
// // //                   controller: controller,
// // //                   textAlign: TextAlign.center,
// // //                   style: TextStyle(
// // //                     fontSize: 20,
// // //                     color: Colors.black,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                   decoration: InputDecoration(
// // //                     border: InputBorder.none,
// // //                     isDense: true,
// // //                     contentPadding: EdgeInsets.zero,
// // //                   ),
// // //                   enabled: editable,
// // //                   onChanged: (value) => _onCellChanged(index, key, value),
// // //                 ),
// // //       ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final columns = [
// // //       'النوع',
// // //       'الموديل',
// // //       'المواصفات',
// // //       'العدد',
// // //       'السعر',
// // //       'المصروفات',
// // //       'الإجمالي',
// // //       'المالك',
// // //       'التاريخ',
// // //     ];
// // //     final actionColumnWidth = 80.0;

// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: Text('السيارات الموجودة', style: TextStyle(color: Colors.white)),
// // //         backgroundColor: Colors.blue.shade800,
// // //         iconTheme: IconThemeData(color: Colors.white),
// // //         leading: BackButton(color: Colors.white),
// // //         actions: [
// // //           IconButton(
// // //             icon: Icon(Icons.picture_as_pdf, color: Colors.white),
// // //             onPressed:
// // //                 _isGeneratingPdf
// // //                     ? null
// // //                     : () async {
// // //                       final filtered =
// // //                           cars.where((c) => c['id'] != null).toList();
// // //                       await generateAvailableCarsPDF(filtered);
// // //                     },
// // //             tooltip: 'إنشاء PDF',
// // //           ),
// // //         ],
// // //       ),
// // //       drawer: DrawerMenu(),
// // //       body: Stack(
// // //         children: [
// // //           Padding(
// // //             padding: EdgeInsets.symmetric(horizontal: 10),
// // //             child: Column(
// // //               children: [
// // //                 Text(
// // //                   'إدارة السيارات المتاحة',
// // //                   style: TextStyle(
// // //                     fontSize: 22,
// // //                     fontWeight: FontWeight.bold,
// // //                     color: Colors.blue.shade800,
// // //                   ),
// // //                 ),
// // //                 SizedBox(height: 10),
// // //                 Expanded(
// // //                   child: Container(
// // //                     decoration: BoxDecoration(
// // //                       border: Border.all(color: Colors.black, width: 1),
// // //                       borderRadius: BorderRadius.circular(8),
// // //                     ),
// // //                     child: Column(
// // //                       children: [
// // //                         // رأس الجدول
// // //                         Container(
// // //                           color: Colors.grey.shade300,
// // //                           child: Row(
// // //                             children: [
// // //                               ...columns.map(
// // //                                 (title) => _buildHeaderCell(title),
// // //                               ),
// // //                               Container(width: actionColumnWidth),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                         // محتوى الجدول
// // //                         Expanded(
// // //                           child: ListView.builder(
// // //                             itemCount: cars.length,
// // //                             itemBuilder: (context, index) {
// // //                               bool isSavedRow = index < cars.length - 1;
// // //                               bool isEditing = editingIndex == index;
// // //                               return Container(
// // //                                 decoration: BoxDecoration(
// // //                                   border: Border(
// // //                                     bottom: BorderSide(
// // //                                       color: Colors.grey.shade300,
// // //                                       width: 1,
// // //                                     ),
// // //                                   ),
// // //                                   color:
// // //                                       index.isEven
// // //                                           ? Colors.grey.shade50
// // //                                           : Colors.white,
// // //                                 ),
// // //                                 child: Row(
// // //                                   children: [
// // //                                     ...columns.map((key) {
// // //                                       String cKey = '${index}_$key';
// // //                                       _controllers[cKey] ??=
// // //                                           TextEditingController(
// // //                                             text:
// // //                                                 cars[index][key]?.toString() ??
// // //                                                 '',
// // //                                           );
// // //                                       return _buildEditableCell(
// // //                                         index,
// // //                                         key,
// // //                                         key != 'التاريخ',
// // //                                         isSavedRow: isSavedRow,
// // //                                         isEditing: isEditing,
// // //                                         controller: _controllers[cKey]!,
// // //                                       );
// // //                                     }),
// // //                                     if (isSavedRow)
// // //                                       Container(
// // //                                         width: actionColumnWidth,
// // //                                         child: Row(
// // //                                           mainAxisAlignment:
// // //                                               MainAxisAlignment.center,
// // //                                           children: [
// // //                                             IconButton(
// // //                                               icon: Icon(
// // //                                                 isEditing
// // //                                                     ? Icons.check
// // //                                                     : Icons.edit,
// // //                                                 color:
// // //                                                     isEditing
// // //                                                         ? Colors.green
// // //                                                         : Colors.blue,
// // //                                               ),
// // //                                               onPressed:
// // //                                                   () =>
// // //                                                       isEditing
// // //                                                           ? _cancelEditing()
// // //                                                           : _enableEditing(
// // //                                                             index,
// // //                                                           ),
// // //                                             ),
// // //                                             IconButton(
// // //                                               icon: Icon(
// // //                                                 Icons.delete,
// // //                                                 color: Colors.red,
// // //                                               ),
// // //                                               onPressed:
// // //                                                   () => _confirmDelete(index),
// // //                                             ),
// // //                                           ],
// // //                                         ),
// // //                                       ),
// // //                                   ],
// // //                                 ),
// // //                               );
// // //                             },
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 Container(
// // //                   padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// // //                   decoration: BoxDecoration(
// // //                     color: Colors.white,
// // //                     boxShadow: [
// // //                       BoxShadow(
// // //                         color: Colors.black26,
// // //                         blurRadius: 5,
// // //                         offset: Offset(0, -2),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   child: Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       _buildSummaryCard(
// // //                         'إجمالي العدد',
// // //                         _calculateTotalQuantity().toString(),
// // //                       ),
// // //                       _buildSummaryCard(
// // //                         'إجمالي المصروفات',
// // //                         _calculateTotalExpenses().toStringAsFixed(2),
// // //                       ),
// // //                       _buildSummaryCard(
// // //                         'المجموع الكلي',
// // //                         _calculateGrandTotal().toStringAsFixed(2),
// // //                       ),
// // //                       Row(
// // //                         children: [
// // //                           FloatingActionButton(
// // //                             heroTag: 'pdf_button',
// // //                             onPressed:
// // //                                 _isGeneratingPdf
// // //                                     ? null
// // //                                     : () async {
// // //                                       final filtered =
// // //                                           cars
// // //                                               .where((c) => c['id'] != null)
// // //                                               .toList();
// // //                                       await generateAvailableCarsPDF(filtered);
// // //                                     },
// // //                             backgroundColor:
// // //                                 _isGeneratingPdf ? Colors.grey : Colors.red,
// // //                             mini: true,
// // //                             child:
// // //                                 _isGeneratingPdf
// // //                                     ? CircularProgressIndicator(
// // //                                       color: Colors.white,
// // //                                     )
// // //                                     : Icon(
// // //                                       Icons.picture_as_pdf,
// // //                                       color: Colors.white,
// // //                                     ),
// // //                           ),
// // //                           SizedBox(width: 10),
// // //                           FloatingActionButton(
// // //                             heroTag: 'save_button',
// // //                             onPressed: isSaving ? null : _confirmSave,
// // //                             backgroundColor:
// // //                                 isSaving ? Colors.grey : Colors.green,
// // //                             mini: true,
// // //                             child:
// // //                                 isSaving
// // //                                     ? CircularProgressIndicator(
// // //                                       color: Colors.white,
// // //                                     )
// // //                                     : Icon(Icons.save, color: Colors.white),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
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
// // //           if (_isGeneratingPdf)
// // //             Container(
// // //               color: Colors.black.withOpacity(0.5),
// // //               child: Center(
// // //                 child: Column(
// // //                   mainAxisAlignment: MainAxisAlignment.center,
// // //                   children: [
// // //                     CircularProgressIndicator(
// // //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// // //                       strokeWidth: 5,
// // //                     ),
// // //                     SizedBox(height: 20),
// // //                     Text(
// // //                       'جارٍ إنشاء الملف... من فضلك انتظر',
// // //                       style: TextStyle(
// // //                         color: Colors.white,
// // //                         fontSize: 20,
// // //                         fontWeight: FontWeight.bold,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   String formatNumber(dynamic value) {
// // //     final numberFormat = NumberFormat("#,##0.00", "en_US");

// // //     try {
// // //       if (value is num) {
// // //         return numberFormat.format(value);
// // //       } else if (value is String) {
// // //         double? parsedValue = double.tryParse(value);
// // //         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
// // //       }
// // //       return "0.00";
// // //     } catch (e) {
// // //       return "0.00";
// // //     }
// // //   }
// // // }

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/dashboard_screen.dart';
// import 'package:su_hesapey25/drawer_menu.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';

// class AvailableCarsScreen extends StatefulWidget {
//   const AvailableCarsScreen({super.key});

//   @override
//   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// }

// class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
//   List<Map<String, dynamic>> cars = [];
//   bool isSaving = false;
//   bool showSuccessDialog = false;
//   int? editingIndex;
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

//   Future<void> generateAvailableCarsPDF(List<Map<String, dynamic>> cars) async {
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
//         name: 'كشف_السيارات_الموجودة_${DateTime.now().millisecondsSinceEpoch}',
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
//     double totalExpenses = _calculateTotalExpenses();

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             'تقرير السيارات الموجودة',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1),
//             children: [
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfHeaderCell('إجمالي العدد'),
//                   _buildPdfHeaderCell('إجمالي المصروفات'),
//                   _buildPdfHeaderCell('المجموع الكلي'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(totalQuantity.toString()),
//                   _buildPdfDataCell(totalExpenses.toStringAsFixed(2)),
//                   _buildPdfDataCell(grandTotal.toStringAsFixed(2)),
//                 ],
//               ),
//             ],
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
//             'تفاصيل السيارات الموجودة',
//             style: pdfLib.TextStyle(
//               fontSize: 20,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 15),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1.2), // النوع
//               1: pdfLib.FlexColumnWidth(1.0), // الموديل
//               2: pdfLib.FlexColumnWidth(1.5), // المواصفات
//               3: pdfLib.FlexColumnWidth(0.8), // العدد
//               4: pdfLib.FlexColumnWidth(1.0), // السعر
//               5: pdfLib.FlexColumnWidth(1.2), // المصروفات
//               6: pdfLib.FlexColumnWidth(1.0), // الإجمالي
//               7: pdfLib.FlexColumnWidth(1.2), // المالك
//               8: pdfLib.FlexColumnWidth(1.4), // التاريخ
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('النوع'),
//                   _buildPdfHeaderCell('الموديل'),
//                   _buildPdfHeaderCell('المواصفات'),
//                   _buildPdfHeaderCell('العدد'),
//                   _buildPdfHeaderCell('السعر'),
//                   _buildPdfHeaderCell('المصروفات'),
//                   _buildPdfHeaderCell('الإجمالي'),
//                   _buildPdfHeaderCell('المالك'),
//                   _buildPdfHeaderCell('التاريخ'),
//                 ],
//               ),
//               ...cars
//                   .where((car) => car['id'] != null)
//                   .map(
//                     (car) => pdfLib.TableRow(
//                       children: [
//                         _buildPdfDataCell(car['النوع']?.toString() ?? ''),
//                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
//                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
//                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
//                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
//                         _buildPdfDataCell(car['المصروفات']?.toString() ?? ''),
//                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
//                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
//                         _buildPdfDataCell(car['التاريخ']?.toString() ?? ''),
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
//           fontSize: 12,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(4),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   Future<void> _saveData() async {
//     if (isSaving) return;
//     setState(() => isSaving = true);

//     try {
//       FirebaseFirestore firestore = FirebaseFirestore.instance;
//       for (var car in cars) {
//         if (car['id'] != null) {
//           await firestore.collection("available_cars").doc(car['id']).update({
//             "النوع": car['النوع'],
//             "الموديل": car['الموديل'],
//             "المواصفات": car['المواصفات'],
//             "العدد": int.parse(car['العدد'] ?? '0'),
//             "السعر": double.parse(car['السعر'] ?? '0'),
//             "المصروفات": double.parse(car['المصروفات'] ?? '0'),
//             "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
//             "المالك": car['المالك'],
//             "التاريخ": car['التاريخ'],
//           });
//         } else if (_isRowBeingEdited(car)) {
//           await firestore.collection("available_cars").add({
//             "النوع": car['النوع'],
//             "الموديل": car['الموديل'],
//             "المواصفات": car['المواصفات'],
//             "العدد": int.parse(car['العدد'] ?? '0'),
//             "السعر": double.parse(car['السعر'] ?? '0'),
//             "المصروفات": double.parse(car['المصروفات'] ?? '0'),
//             "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
//             "المالك": car['المالك'],
//             "التاريخ": car['التاريخ'],
//             "timestamp": FieldValue.serverTimestamp(),
//           });
//         }
//       }

//       setState(() {
//         showSuccessDialog = true;
//         isSaving = false;
//       });

//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => DashboardScreen()),
//           );
//         }
//       });
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
//     }
//   }

//   bool _isRowEmpty(Map<String, dynamic> row) {
//     return (row['النوع']?.toString() ?? '').isEmpty &&
//         (row['الموديل']?.toString() ?? '').isEmpty &&
//         (row['المواصفات']?.toString() ?? '').isEmpty &&
//         (row['السعر']?.toString() ?? '').isEmpty &&
//         (row['العدد']?.toString() ?? '').isEmpty &&
//         (row['المصروفات']?.toString() ?? '').isEmpty &&
//         (row['المالك']?.toString() ?? '').isEmpty;
//   }

//   bool _isRowBeingEdited(Map<String, dynamic> row) {
//     return (row['النوع']?.toString() ?? '').isNotEmpty ||
//         (row['الموديل']?.toString() ?? '').isNotEmpty ||
//         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
//         (row['السعر']?.toString() ?? '').isNotEmpty ||
//         (row['العدد']?.toString() ?? '').isNotEmpty ||
//         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
//         (row['المالك']?.toString() ?? '').isNotEmpty;
//   }

//   Future<void> _loadData() async {
//     try {
//       QuerySnapshot query =
//           await FirebaseFirestore.instance
//               .collection("available_cars")
//               .orderBy("timestamp")
//               .get();

//       List<Map<String, dynamic>> loadedCars = [];
//       for (var doc in query.docs) {
//         loadedCars.add({
//           'id': doc.id,
//           'النوع': doc['النوع'] ?? '',
//           'الموديل': doc['الموديل'] ?? '',
//           'المواصفات': doc['المواصفات'] ?? '',
//           'العدد': doc['العدد'].toString(),
//           'السعر': doc['السعر'].toString(),
//           'المصروفات': doc['المصروفات'].toString(),
//           'الإجمالي': doc['الإجمالي'].toString(),
//           'المالك': doc['المالك'] ?? '',
//           'التاريخ': doc['التاريخ'] ?? '',
//         });
//       }

//       setState(() => cars = loadedCars);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ في جلب البيانات: $e")));
//     }
//   }

//   void _onCellChanged(int rowIndex, String key, String value) {
//     setState(() {
//       cars[rowIndex][key] = value;
//       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
//         _updateTotal(rowIndex);
//       }
//     });
//   }

//   void _updateTotal(int rowIndex) {
//     try {
//       double price =
//           double.tryParse(cars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
//       double expenses =
//           double.tryParse(cars[rowIndex]['المصروفات']?.toString() ?? '0') ??
//           0.0;
//       int quantity =
//           int.tryParse(cars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
//       double total = (price + expenses) * quantity;
//       setState(() {
//         cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);
//       });
//     } catch (e) {
//       debugPrint('Error in _updateTotal: $e');
//     }
//   }

//   int _calculateTotalQuantity() {
//     return cars.fold(
//       0,
//       (sum, car) => sum + (int.tryParse(car['العدد'] ?? '0') ?? 0),
//     );
//   }

//   double _calculateGrandTotal() {
//     return cars.fold(0.0, (sum, car) {
//       try {
//         return sum +
//             (double.tryParse(car['الإجمالي']?.toString() ?? '0') ?? 0.0);
//       } catch (e) {
//         return sum;
//       }
//     });
//   }

//   double _calculateTotalExpenses() {
//     return cars.fold(
//       0.0,
//       (sum, car) => sum + (double.tryParse(car['المصروفات'] ?? '0') ?? 0),
//     );
//   }

//   void _enableEditing(int index) => setState(() => editingIndex = index);
//   void _cancelEditing() => setState(() => editingIndex = null);

//   Future<void> _deleteRow(int index) async {
//     if (cars[index]['id'] != null) {
//       try {
//         await FirebaseFirestore.instance
//             .collection("available_cars")
//             .doc(cars[index]['id'])
//             .delete();
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("تم الحذف بنجاح")));
//       } catch (e) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
//         return;
//       }
//     }

//     setState(() => cars.removeAt(index));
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
//     final now = DateTime.now();
//     final Map<String, TextEditingController> dialogControllers = {
//       'النوع': TextEditingController(),
//       'الموديل': TextEditingController(),
//       'المواصفات': TextEditingController(),
//       'العدد': TextEditingController(),
//       'السعر': TextEditingController(),
//       'المصروفات': TextEditingController(),
//       'المالك': TextEditingController(),
//       'اليوم': TextEditingController(text: now.day.toString()),
//       'الشهر': TextEditingController(text: now.month.toString()),
//       'السنة': TextEditingController(text: now.year.toString()),
//     };

//     showDialog(
//       context: context,
//       builder:
//           (context) => StatefulBuilder(
//             builder: (dialogContext, dialogSetState) {
//               return AlertDialog(
//                 title: const Text(
//                   'إضافة سيارة جديدة',
//                   textAlign: TextAlign.center,
//                 ),
//                 content: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       _buildDialogTextField(
//                         'النوع',
//                         dialogControllers['النوع']!,
//                       ),
//                       _buildDialogTextField(
//                         'الموديل',
//                         dialogControllers['الموديل']!,
//                       ),
//                       _buildDialogTextField(
//                         'المواصفات',
//                         dialogControllers['المواصفات']!,
//                       ),
//                       _buildDialogTextField(
//                         'العدد',
//                         dialogControllers['العدد']!,
//                         isNumber: true,
//                       ),
//                       _buildDialogTextField(
//                         'السعر',
//                         dialogControllers['السعر']!,
//                         isNumber: true,
//                       ),
//                       _buildDialogTextField(
//                         'المصروفات',
//                         dialogControllers['المصروفات']!,
//                         isNumber: true,
//                       ),
//                       _buildDialogTextField(
//                         'المالك',
//                         dialogControllers['المالك']!,
//                       ),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextField(
//                               controller: dialogControllers['اليوم'],
//                               decoration: InputDecoration(
//                                 labelText: 'اليوم',
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                               keyboardType: TextInputType.number,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: TextField(
//                               controller: dialogControllers['الشهر'],
//                               decoration: InputDecoration(
//                                 labelText: 'الشهر',
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                               keyboardType: TextInputType.number,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: TextField(
//                               controller: dialogControllers['السنة'],
//                               decoration: InputDecoration(
//                                 labelText: 'السنة',
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                               keyboardType: TextInputType.number,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(dialogContext),
//                     child: const Text('إلغاء'),
//                   ),
//                   ElevatedButton(
//                     onPressed: () {
//                       final newCar = {
//                         'id': null,
//                         'النوع': dialogControllers['النوع']!.text,
//                         'الموديل': dialogControllers['الموديل']!.text,
//                         'المواصفات': dialogControllers['المواصفات']!.text,
//                         'العدد': dialogControllers['العدد']!.text,
//                         'السعر': dialogControllers['السعر']!.text,
//                         'المصروفات': dialogControllers['المصروفات']!.text,
//                         'المالك': dialogControllers['المالك']!.text,
//                         'التاريخ':
//                             '${dialogControllers['اليوم']!.text}/${dialogControllers['الشهر']!.text}/${dialogControllers['السنة']!.text}',
//                       };

//                       double price =
//                           double.tryParse(newCar['السعر']?.toString() ?? '') ??
//                           0;
//                       double expenses =
//                           double.tryParse(
//                             newCar['المصروفات']?.toString() ?? '',
//                           ) ??
//                           0;
//                       int quantity =
//                           int.tryParse(newCar['العدد']?.toString() ?? '') ?? 0;
//                       newCar['الإجمالي'] = ((price + expenses) * quantity)
//                           .toStringAsFixed(2);

//                       setState(() {
//                         cars.insert(0, newCar);
//                         // تنظيف controllers القديمة لهذا الصف إن وجدت
//                         for (var key in [
//                           'النوع',
//                           'الموديل',
//                           'المواصفات',
//                           'العدد',
//                           'السعر',
//                           'المصروفات',
//                           'المالك',
//                         ]) {
//                           _controllers.remove('0_$key');
//                         }
//                       });

//                       Navigator.pop(dialogContext);
//                     },
//                     child: const Text('إضافة'),
//                   ),
//                 ],
//               );
//             },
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

//   Widget _buildHeaderCell(String title, double flexValue) {
//     return Expanded(
//       flex: (flexValue * 10).round(),
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         decoration: const BoxDecoration(
//           border: Border(right: BorderSide(color: Colors.black, width: 1)),
//         ),
//         child: Text(
//           title,
//           textAlign: TextAlign.center,
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           overflow: TextOverflow.ellipsis,
//         ),
//       ),
//     );
//   }

//   Widget _buildDataCell(int index, String key, double flexValue) {
//     String controllerKey = '${index}_$key';
//     if (!_controllers.containsKey(controllerKey)) {
//       _controllers[controllerKey] = TextEditingController(
//         text: cars[index][key]?.toString() ?? '',
//       );
//     }

//     bool isEditing = editingIndex == index;
//     bool isReadOnly = key == 'الإجمالي';
//     // || key == 'التاريخ'; // أعدنا التاريخ هنا

//     return Expanded(
//       flex: (flexValue * 10).round(),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
//         decoration: const BoxDecoration(
//           border: Border(right: BorderSide(color: Colors.black, width: 1)),
//         ),
//         child:
//             isReadOnly
//                 ? Text(
//                   cars[index][key]?.toString() ?? '',
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.deepPurple,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 )
//                 : TextFormField(
//                   controller: _controllers[controllerKey],
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     color: Colors.black,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   decoration: const InputDecoration(
//                     border: InputBorder.none,
//                     isDense: true,
//                     contentPadding: EdgeInsets.zero,
//                   ),
//                   enabled: isEditing,
//                   onChanged: (value) {
//                     _onCellChanged(index, key, value);
//                     cars[index][key] = value;
//                   },
//                 ),
//       ),
//     );
//   }

//   Widget _buildSummaryCard(String title, String value) {
//     return Container(
//       width: MediaQuery.of(context).size.width * 0.25,
//       padding: const EdgeInsets.all(12),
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
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final columns = [
//       'النوع',
//       'الموديل',
//       'المواصفات',
//       'العدد',
//       'السعر',
//       'المصروفات',
//       'الإجمالي',
//       'المالك',
//       'التاريخ',
//     ];

//     final flexValues = [.75, 0.75, 1.5, 0.5, 1.0, 1.0, 1.5, 1.99, 1.4];

//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'السيارات الموجودة',
//           style: TextStyle(fontSize: 30, color: Colors.yellow),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: BackButton(color: Colors.white),
//       ),
//       drawer: DrawerMenu(),

//       body: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Column(
//               children: [
//                 const Text(
//                   'إدارة السيارات الموجودة',
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.blue,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Expanded(
//                   child: Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.grey.shade400),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Column(
//                       children: [
//                         // رأس الجدول
//                         Container(
//                           color: Colors.grey.shade300,
//                           child: Row(
//                             children: [
//                               const SizedBox(width: 80), // مساحة لأزرار التحكم
//                               for (int i = 0; i < columns.length; i++)
//                                 _buildHeaderCell(columns[i], flexValues[i]),
//                             ],
//                           ),
//                         ),
//                         // محتوى الجدول
//                         Expanded(
//                           child: ListView.builder(
//                             itemCount: cars.length,
//                             itemBuilder: (context, index) {
//                               bool isSavedRow = cars[index]['id'] != null;
//                               bool isEditing = editingIndex == index;

//                               return Container(
//                                 decoration: BoxDecoration(
//                                   border: Border(
//                                     bottom: BorderSide(
//                                       color: Colors.grey.shade300,
//                                       width: 1,
//                                     ),
//                                   ),
//                                   color:
//                                       index.isEven
//                                           ? Colors.grey.shade50
//                                           : Colors.white,
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     // أزرار التحكم
//                                     SizedBox(
//                                       width: 80,
//                                       child:
//                                           isSavedRow
//                                               ? Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment.center,
//                                                 children: [
//                                                   IconButton(
//                                                     icon: Icon(
//                                                       isEditing
//                                                           ? Icons.check
//                                                           : Icons.edit,
//                                                       color:
//                                                           isEditing
//                                                               ? Colors.green
//                                                               : Colors.blue,
//                                                     ),
//                                                     onPressed:
//                                                         () =>
//                                                             isEditing
//                                                                 ? _cancelEditing()
//                                                                 : _enableEditing(
//                                                                   index,
//                                                                 ),
//                                                   ),
//                                                   IconButton(
//                                                     icon: const Icon(
//                                                       Icons.delete,
//                                                       color: Colors.red,
//                                                     ),
//                                                     onPressed:
//                                                         () => _confirmDelete(
//                                                           index,
//                                                         ),
//                                                   ),
//                                                 ],
//                                               )
//                                               : null,
//                                     ),
//                                     // خلايا البيانات
//                                     for (int i = 0; i < columns.length; i++)
//                                       _buildDataCell(
//                                         index,
//                                         columns[i],
//                                         flexValues[i],
//                                       ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 // التذييل مع الإحصاءات
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 10,
//                     horizontal: 20,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black26,
//                         blurRadius: 5,
//                         offset: const Offset(0, -2),
//                       ),
//                     ],
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       _buildSummaryCard(
//                         'إجمالي العدد',
//                         _calculateTotalQuantity().toString(),
//                       ),
//                       _buildSummaryCard(
//                         'إجمالي المصروفات',
//                         _calculateTotalExpenses().toStringAsFixed(2),
//                       ),
//                       _buildSummaryCard(
//                         'المجموع الكلي',
//                         _calculateGrandTotal().toStringAsFixed(2),
//                       ),
//                       Row(
//                         children: [
//                           FloatingActionButton(
//                             mini: true,
//                             onPressed: _showAddCarDialog,
//                             child: const Icon(Icons.add),
//                             backgroundColor: Colors.blue,
//                           ),
//                           SizedBox(width: 10),
//                           FloatingActionButton(
//                             heroTag: 'pdf_button',
//                             onPressed:
//                                 _isGeneratingPdf
//                                     ? null
//                                     : () async {
//                                       final filtered =
//                                           cars
//                                               .where((c) => c['id'] != null)
//                                               .toList();
//                                       await generateAvailableCarsPDF(filtered);
//                                     },
//                             backgroundColor:
//                                 _isGeneratingPdf ? Colors.grey : Colors.red,
//                             mini: true,
//                             child:
//                                 _isGeneratingPdf
//                                     ? const CircularProgressIndicator(
//                                       color: Colors.white,
//                                     )
//                                     : const Icon(
//                                       Icons.picture_as_pdf,
//                                       color: Colors.white,
//                                     ),
//                           ),
//                           const SizedBox(width: 10),
//                           FloatingActionButton(
//                             heroTag: 'save_button',
//                             onPressed: isSaving ? null : _saveData,
//                             backgroundColor:
//                                 isSaving ? Colors.grey : Colors.green,
//                             mini: true,
//                             child:
//                                 isSaving
//                                     ? const CircularProgressIndicator(
//                                       color: Colors.white,
//                                     )
//                                     : const Icon(
//                                       Icons.save,
//                                       color: Colors.white,
//                                     ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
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
// }

// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:su_hesapey25/dashboard_screen.dart';
// // // import 'package:su_hesapey25/drawer_menu.dart';

// // // class AvailableCarsScreen extends StatefulWidget {
// // //   const AvailableCarsScreen({super.key});

// // //   @override
// // //   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// // // }

// // // class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
// // //   List<Map<String, dynamic>> cars = [];
// // //   bool isSaving = false;
// // //   bool showSuccessDialog = false;
// // //   int? editingIndex;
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
// // //       for (var car in cars) {
// // //         if (car['id'] != null) {
// // //           await firestore.collection("available_cars").doc(car['id']).update({
// // //             "النوع": car['النوع'] ?? '',
// // //             "الموديل": car['الموديل'] ?? '',
// // //             "المواصفات": car['المواصفات'] ?? '',
// // //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// // //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// // //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// // //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// // //             "المالك": car['المالك'] ?? '',
// // //             "التاريخ": car['التاريخ'] ?? '',
// // //           });
// // //         } else if (_isRowBeingEdited(car)) {
// // //           await firestore.collection("available_cars").add({
// // //             "النوع": car['النوع'] ?? '',
// // //             "الموديل": car['الموديل'] ?? '',
// // //             "المواصفات": car['المواصفات'] ?? '',
// // //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// // //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// // //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// // //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// // //             "المالك": car['المالك'] ?? '',
// // //             "التاريخ": car['التاريخ'] ?? '',
// // //             "timestamp": FieldValue.serverTimestamp(),
// // //           });
// // //         }
// // //       }

// // //       setState(() {
// // //         showSuccessDialog = true;
// // //         isSaving = false;
// // //       });

// // //       Future.delayed(const Duration(seconds: 1), () {
// // //         if (mounted) {
// // //           Navigator.pushReplacement(
// // //             context,
// // //             MaterialPageRoute(builder: (context) => DashboardScreen()),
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
// // //     return (row['النوع']?.toString() ?? '').isEmpty &&
// // //         (row['الموديل']?.toString() ?? '').isEmpty &&
// // //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// // //         (row['السعر']?.toString() ?? '').isEmpty &&
// // //         (row['العدد']?.toString() ?? '').isEmpty &&
// // //         (row['المصروفات']?.toString() ?? '').isEmpty &&
// // //         (row['المالك']?.toString() ?? '').isEmpty;
// // //   }

// // //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// // //     return (row['النوع']?.toString() ?? '').isNotEmpty ||
// // //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// // //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// // //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// // //         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
// // //         (row['المالك']?.toString() ?? '').isNotEmpty;
// // //   }

// // //   void _loadData() async {
// // //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// // //     try {
// // //       QuerySnapshot querySnapshot =
// // //           await firestore
// // //               .collection("available_cars")
// // //               .orderBy("timestamp", descending: false)
// // //               .get();

// // //       List<Map<String, dynamic>> loadedCars = [];

// // //       for (var doc in querySnapshot.docs) {
// // //         loadedCars.add({
// // //           'id': doc.id,
// // //           'النوع': doc['النوع'] ?? '',
// // //           'الموديل': doc['الموديل'] ?? '',
// // //           'المواصفات': doc['المواصفات'] ?? '',
// // //           'العدد': doc['العدد'].toString(),
// // //           'السعر': doc['السعر'].toString(),
// // //           'المصروفات': doc['المصروفات'].toString(),
// // //           'الإجمالي': doc['الإجمالي'].toString(),
// // //           'المالك': doc['المالك'] ?? '',
// // //           'التاريخ': doc['التاريخ'] ?? '',
// // //         });
// // //       }

// // //       loadedCars.add({
// // //         'id': null,
// // //         'النوع': '',
// // //         'الموديل': '',
// // //         'المواصفات': '',
// // //         'العدد': '',
// // //         'السعر': '',
// // //         'المصروفات': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //         'التاريخ': '',
// // //       });

// // //       setState(() {
// // //         cars = loadedCars;
// // //       });
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("❌ حدث خطأ أثناء جلب البيانات: $e")),
// // //       );
// // //     }
// // //   }

// // //   void _onCellChanged(int rowIndex, String key, String value) {
// // //     setState(() {
// // //       cars[rowIndex][key] = value;

// // //       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
// // //         _updateTotal(rowIndex);
// // //       }

// // //       if (rowIndex == cars.length - 1 && _isRowBeingEdited(cars[rowIndex])) {
// // //         cars.add({
// // //           'id': null,
// // //           'النوع': '',
// // //           'الموديل': '',
// // //           'المواصفات': '',
// // //           'العدد': '',
// // //           'السعر': '',
// // //           'المصروفات': '',
// // //           'الإجمالي': '0',
// // //           'المالك': '',
// // //           'التاريخ': '',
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
// // //     if (cars[index]['id'] != null) {
// // //       try {
// // //         await FirebaseFirestore.instance
// // //             .collection("available_cars")
// // //             .doc(cars[index]['id'])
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
// // //       cars.removeAt(index);

// // //       if (_isRowEmpty(cars.last)) return;

// // //       cars.add({
// // //         'id': null,
// // //         'النوع': '',
// // //         'الموديل': '',
// // //         'المواصفات': '',
// // //         'العدد': '',
// // //         'السعر': '',
// // //         'المصروفات': '',
// // //         'الإجمالي': '0',
// // //         'المالك': '',
// // //         'التاريخ': '',
// // //       });
// // //     });
// // //   }

// // //   void _updateTotal(int rowIndex) {
// // //     double price =
// // //         double.tryParse(cars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// // //     double expenses =
// // //         double.tryParse(cars[rowIndex]['المصروفات']?.toString() ?? '0') ?? 0.0;
// // //     int quantity =
// // //         int.tryParse(cars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// // //     double total = (price + expenses) * quantity;
// // //     cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);

// // //     if (editingIndex == rowIndex) {
// // //       setState(() {});
// // //     }
// // //   }

// // //   int _calculateTotalQuantity() {
// // //     return cars.fold(0, (sum, row) {
// // //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// // //     });
// // //   }

// // //   double _calculateTotalValue() {
// // //     return cars.fold(0.0, (sum, row) {
// // //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// // //     });
// // //   }

// // //   double _calculateGrandTotal() {
// // //     return cars.fold(0.0, (sum, row) {
// // //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// // //     });
// // //   }

// // //   double _calculateTotalExpenses() {
// // //     return cars.fold(0.0, (sum, row) {
// // //       return sum +
// // //           (double.tryParse(row['المصروفات']?.toString() ?? '0') ?? 0.0);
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

// // //   Widget _buildSummaryCard(String title, String value) {
// // //     return Container(
// // //       width: MediaQuery.of(context).size.width * 0.2,
// // //       padding: EdgeInsets.all(15),
// // //       decoration: BoxDecoration(
// // //         color: Colors.blue.shade800,
// // //         borderRadius: BorderRadius.circular(10),
// // //       ),
// // //       child: Column(
// // //         children: [
// // //           Text(
// // //             title,
// // //             style: TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 16,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //           SizedBox(height: 5),
// // //           Text(
// // //             value,
// // //             style: TextStyle(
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

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final screenWidth = MediaQuery.of(context).size.width;
// // //     final columns = [
// // //       'النوع',
// // //       'الموديل',
// // //       'المواصفات',
// // //       'العدد',
// // //       'السعر',
// // //       'المصروفات',
// // //       'الإجمالي',
// // //       'المالك',
// // //       'التاريخ',
// // //     ];
// // //     final actionColumnWidth = 80.0;
// // //     final padding = 20.0;
// // //     final availableWidth = screenWidth - padding - actionColumnWidth;
// // //     final baseColumnWidth = availableWidth / (columns.length + 1);
// // //     final normalColumnWidth = baseColumnWidth * 0.9;
// // //     final wideColumnWidth = baseColumnWidth * 1.5;

// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: Text('السيارات الموجودة', style: TextStyle(color: Colors.white)),
// // //         backgroundColor: Colors.blue.shade800,
// // //         iconTheme: IconThemeData(color: Colors.white),
// // //         leading: BackButton(color: Colors.white),
// // //       ),
// // //       drawer: DrawerMenu(),
// // //       body: Stack(
// // //         children: [
// // //           Padding(
// // //             padding: EdgeInsets.symmetric(horizontal: padding / 2),
// // //             child: Column(
// // //               children: [
// // //                 Text(
// // //                   'إدارة السيارات الموجودة',
// // //                   style: TextStyle(
// // //                     fontSize: 22,
// // //                     fontWeight: FontWeight.bold,
// // //                     color: Colors.blue.shade800,
// // //                   ),
// // //                 ),
// // //                 SizedBox(height: 10),
// // //                 Expanded(
// // //                   child: Container(
// // //                     decoration: BoxDecoration(
// // //                       border: Border.all(color: Colors.black, width: 1.0),
// // //                       borderRadius: BorderRadius.circular(8),
// // //                     ),
// // //                     child: Column(
// // //                       children: [
// // //                         // رأس الجدول
// // //                         Container(
// // //                           color: Colors.grey.shade300,
// // //                           padding: EdgeInsets.symmetric(vertical: 10),
// // //                           child: Row(
// // //                             children: [
// // //                               ...columns
// // //                                   .map(
// // //                                     (title) => Expanded(
// // //                                       flex:
// // //                                           title == 'التاريخ' ||
// // //                                                   title == 'المالك'
// // //                                               ? 3
// // //                                               : 2,
// // //                                       child: Container(
// // //                                         padding: EdgeInsets.symmetric(
// // //                                           horizontal: 4,
// // //                                         ),
// // //                                         decoration: BoxDecoration(
// // //                                           border: Border(
// // //                                             right: BorderSide(
// // //                                               color: Colors.black,
// // //                                               width: 1.0,
// // //                                             ),
// // //                                           ),
// // //                                         ),
// // //                                         child: Text(
// // //                                           title,
// // //                                           style: TextStyle(
// // //                                             fontWeight: FontWeight.bold,
// // //                                           ),
// // //                                           textAlign: TextAlign.center,
// // //                                           overflow: TextOverflow.ellipsis,
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                   )
// // //                                   .toList(),
// // //                               Container(width: actionColumnWidth),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                         // محتوى الجدول
// // //                         Expanded(
// // //                           child: ListView.builder(
// // //                             itemCount: cars.length,
// // //                             itemBuilder: (context, index) {
// // //                               bool isSavedRow = index < cars.length - 1;
// // //                               bool isEditing = editingIndex == index;

// // //                               return Container(
// // //                                 decoration: BoxDecoration(
// // //                                   border: Border(
// // //                                     bottom: BorderSide(
// // //                                       color: Colors.grey.shade300,
// // //                                       width: 1.0,
// // //                                     ),
// // //                                   ),
// // //                                   color:
// // //                                       index.isEven
// // //                                           ? Colors.grey.shade50
// // //                                           : Colors.white,
// // //                                 ),
// // //                                 child: Row(
// // //                                   children: [
// // //                                     ...columns
// // //                                         .map(
// // //                                           (key) => Expanded(
// // //                                             flex:
// // //                                                 key == 'التاريخ' ||
// // //                                                         key == 'المالك'
// // //                                                     ? 3
// // //                                                     : 2,
// // //                                             child: Container(
// // //                                               padding: EdgeInsets.symmetric(
// // //                                                 horizontal: 4,
// // //                                                 vertical: 8,
// // //                                               ),
// // //                                               decoration: BoxDecoration(
// // //                                                 border: Border(
// // //                                                   right: BorderSide(
// // //                                                     color: Colors.black,
// // //                                                     width: 1.0,
// // //                                                   ),
// // //                                                 ),
// // //                                                 color:
// // //                                                     isEditing
// // //                                                         ? Colors.blue.shade50
// // //                                                         : null,
// // //                                               ),
// // //                                               child:
// // //                                                   key == 'الإجمالي'
// // //                                                       ? Text(
// // //                                                         cars[index][key]
// // //                                                                 ?.toString() ??
// // //                                                             '',
// // //                                                         textAlign:
// // //                                                             TextAlign.center,
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           color: Colors.black,
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                         ),
// // //                                                         overflow:
// // //                                                             TextOverflow
// // //                                                                 .ellipsis,
// // //                                                       )
// // //                                                       : TextFormField(
// // //                                                         controller:
// // //                                                             _controllers['${index}_$key'] ??=
// // //                                                                 TextEditingController(
// // //                                                                   text:
// // //                                                                       cars[index][key]
// // //                                                                           ?.toString() ??
// // //                                                                       '',
// // //                                                                 ),
// // //                                                         textAlign:
// // //                                                             TextAlign.center,
// // //                                                         style: TextStyle(
// // //                                                           fontSize: 20,
// // //                                                           color: Colors.black,
// // //                                                           fontWeight:
// // //                                                               FontWeight.bold,
// // //                                                         ),
// // //                                                         decoration:
// // //                                                             InputDecoration(
// // //                                                               border:
// // //                                                                   InputBorder
// // //                                                                       .none,
// // //                                                               isDense: true,
// // //                                                               contentPadding:
// // //                                                                   EdgeInsets
// // //                                                                       .zero,
// // //                                                             ),
// // //                                                         enabled:
// // //                                                             !isSavedRow ||
// // //                                                             isEditing,
// // //                                                         onChanged:
// // //                                                             (value) =>
// // //                                                                 _onCellChanged(
// // //                                                                   index,
// // //                                                                   key,
// // //                                                                   value,
// // //                                                                 ),
// // //                                                       ),
// // //                                             ),
// // //                                           ),
// // //                                         )
// // //                                         .toList(),
// // //                                     if (isSavedRow)
// // //                                       Container(
// // //                                         width: actionColumnWidth,
// // //                                         child: Row(
// // //                                           mainAxisAlignment:
// // //                                               MainAxisAlignment.center,
// // //                                           children: [
// // //                                             IconButton(
// // //                                               icon: Icon(
// // //                                                 isEditing
// // //                                                     ? Icons.check
// // //                                                     : Icons.edit,
// // //                                                 color:
// // //                                                     isEditing
// // //                                                         ? Colors.green
// // //                                                         : Colors.blue,
// // //                                               ),
// // //                                               onPressed:
// // //                                                   () =>
// // //                                                       isEditing
// // //                                                           ? _cancelEditing()
// // //                                                           : _enableEditing(
// // //                                                             index,
// // //                                                           ),
// // //                                             ),
// // //                                             IconButton(
// // //                                               icon: Icon(
// // //                                                 Icons.delete,
// // //                                                 color: Colors.red,
// // //                                               ),
// // //                                               onPressed:
// // //                                                   () => _confirmDelete(index),
// // //                                             ),
// // //                                           ],
// // //                                         ),
// // //                                       ),
// // //                                   ],
// // //                                 ),
// // //                               );
// // //                             },
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 Container(
// // //                   padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// // //                   decoration: BoxDecoration(
// // //                     color: Colors.white,
// // //                     boxShadow: [
// // //                       BoxShadow(
// // //                         color: Colors.black26,
// // //                         blurRadius: 5,
// // //                         offset: Offset(0, -2),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   child: Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       _buildSummaryCard(
// // //                         'إجمالي العدد',
// // //                         _calculateTotalQuantity().toString(),
// // //                       ),
// // //                       _buildSummaryCard(
// // //                         'مجموع الكل',
// // //                         _calculateGrandTotal().toString(),
// // //                       ),
// // //                       _buildSummaryCard(
// // //                         'إجمالي المصروفات',
// // //                         _calculateTotalExpenses().toString(),
// // //                       ),
// // //                       FloatingActionButton(
// // //                         onPressed: isSaving ? null : _confirmSave,
// // //                         backgroundColor: isSaving ? Colors.grey : Colors.red,
// // //                         child:
// // //                             isSaving
// // //                                 ? CircularProgressIndicator(color: Colors.white)
// // //                                 : Icon(Icons.save, color: Colors.white),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),

// // //           // عناصر الـ Stack العلوية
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
// // // }

// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:su_hesapey25/dashboard_screen.dart';
// // import 'package:su_hesapey25/drawer_menu.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';

// // class AvailableCarsScreen extends StatefulWidget {
// //   const AvailableCarsScreen({super.key});

// //   @override
// //   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// // }

// // class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
// //   List<Map<String, dynamic>> cars = [];
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;
// //   int? editingIndex;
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

// //   Future<void> generateAvailableCarsPDF(List<Map<String, dynamic>> cars) async {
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

// //       // إضافة صفحة الجدول التفصيلي (بوضع أفقي)
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4.landscape,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfTablePage(cars)],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'كشف_السيارات_المتاحة_${DateTime.now().millisecondsSinceEpoch}',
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
// //     double totalExpenses = _calculateTotalExpenses();

// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             'إدارة السيارات المتاحة',
// //             style: pdfLib.TextStyle(
// //               fontSize: 24,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 10),
// //           pdfLib.Text(
// //             'التقرير الإحصائي',
// //             style: pdfLib.TextStyle(fontSize: 20, font: _arabicFont),
// //           ),
// //           pdfLib.SizedBox(height: 30),
// //           pdfLib.Row(
// //             mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
// //             children: [
// //               _buildPdfStatCard('إجمالي العدد', totalQuantity.toString()),
// //               _buildPdfStatCard(
// //                 'إجمالي المصروفات',
// //                 totalExpenses.toStringAsFixed(2),
// //               ),
// //               _buildPdfStatCard('مجموع الكل', grandTotal.toStringAsFixed(2)),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfStatCard(String title, String value) {
// //     return pdfLib.Container(
// //       width: 150,
// //       height: 80,
// //       decoration: pdfLib.BoxDecoration(
// //         color: PdfColors.blue800,
// //         borderRadius: pdfLib.BorderRadius.circular(10),
// //       ),
// //       padding: const pdfLib.EdgeInsets.all(10),
// //       child: pdfLib.Column(
// //         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             title,
// //             style: pdfLib.TextStyle(
// //               color: PdfColors.white,
// //               fontSize: 14,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 5),
// //           pdfLib.Text(
// //             value,
// //             style: pdfLib.TextStyle(
// //               color: PdfColors.white,
// //               fontSize: 16,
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
// //             'تفاصيل السيارات المتاحة',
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
// //               0: pdfLib.FlexColumnWidth(0.8), // النوع
// //               1: pdfLib.FlexColumnWidth(0.8), // الموديل
// //               2: pdfLib.FlexColumnWidth(1.2), // المواصفات
// //               3: pdfLib.FlexColumnWidth(0.6), // العدد
// //               4: pdfLib.FlexColumnWidth(0.8), // السعر
// //               5: pdfLib.FlexColumnWidth(0.8), // المصروفات
// //               6: pdfLib.FlexColumnWidth(0.8), // الإجمالي
// //               7: pdfLib.FlexColumnWidth(1.0), // المالك
// //               8: pdfLib.FlexColumnWidth(1.0), // التاريخ
// //             },
// //             children: [
// //               // رأس الجدول
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //                 children: [
// //                   _buildPdfHeaderCell('النوع'),
// //                   _buildPdfHeaderCell('الموديل'),
// //                   _buildPdfHeaderCell('المواصفات'),
// //                   _buildPdfHeaderCell('العدد'),
// //                   _buildPdfHeaderCell('السعر'),
// //                   _buildPdfHeaderCell('المصروفات'),
// //                   _buildPdfHeaderCell('الإجمالي'),
// //                   _buildPdfHeaderCell('المالك'),
// //                   _buildPdfHeaderCell('التاريخ'),
// //                 ],
// //               ),
// //               // بيانات الجدول
// //               ...cars
// //                   .where((car) => car['id'] != null) // استبعاد الصف الفارغ
// //                   .map(
// //                     (car) => pdfLib.TableRow(
// //                       children: [
// //                         _buildPdfDataCell(car['النوع']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['المصروفات']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
// //                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['التاريخ']?.toString() ?? ''),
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
// //           fontSize: 10,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text) {
// //     return pdfLib.Padding(
// //       padding: const pdfLib.EdgeInsets.all(3),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 9),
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
// //       for (var car in cars) {
// //         if (car['id'] != null) {
// //           await firestore.collection("available_cars").doc(car['id']).update({
// //             "النوع": car['النوع'] ?? '',
// //             "الموديل": car['الموديل'] ?? '',
// //             "المواصفات": car['المواصفات'] ?? '',
// //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// //             "المالك": car['المالك'] ?? '',
// //             "التاريخ": car['التاريخ'] ?? '',
// //           });
// //         } else if (_isRowBeingEdited(car)) {
// //           await firestore.collection("available_cars").add({
// //             "النوع": car['النوع'] ?? '',
// //             "الموديل": car['الموديل'] ?? '',
// //             "المواصفات": car['المواصفات'] ?? '',
// //             "العدد": int.tryParse(car['العدد'] ?? '0') ?? 0,
// //             "السعر": double.tryParse(car['السعر'] ?? '0.0') ?? 0.0,
// //             "المصروفات": double.tryParse(car['المصروفات'] ?? '0.0') ?? 0.0,
// //             "الإجمالي": double.tryParse(car['الإجمالي'] ?? '0.0') ?? 0.0,
// //             "المالك": car['المالك'] ?? '',
// //             "التاريخ": car['التاريخ'] ?? '',
// //             "timestamp": FieldValue.serverTimestamp(),
// //           });
// //         }
// //       }

// //       setState(() {
// //         showSuccessDialog = true;
// //         isSaving = false;
// //       });

// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted) {
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(builder: (context) => DashboardScreen()),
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
// //     return (row['النوع']?.toString() ?? '').isEmpty &&
// //         (row['الموديل']?.toString() ?? '').isEmpty &&
// //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// //         (row['السعر']?.toString() ?? '').isEmpty &&
// //         (row['العدد']?.toString() ?? '').isEmpty &&
// //         (row['المصروفات']?.toString() ?? '').isEmpty &&
// //         (row['المالك']?.toString() ?? '').isEmpty;
// //   }

// //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// //     return (row['النوع']?.toString() ?? '').isNotEmpty ||
// //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// //         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
// //         (row['المالك']?.toString() ?? '').isNotEmpty;
// //   }

// //   void _loadData() async {
// //     FirebaseFirestore firestore = FirebaseFirestore.instance;

// //     try {
// //       QuerySnapshot querySnapshot =
// //           await firestore
// //               .collection("available_cars")
// //               .orderBy("timestamp", descending: false)
// //               .get();

// //       List<Map<String, dynamic>> loadedCars = [];

// //       for (var doc in querySnapshot.docs) {
// //         loadedCars.add({
// //           'id': doc.id,
// //           'النوع': doc['النوع'] ?? '',
// //           'الموديل': doc['الموديل'] ?? '',
// //           'المواصفات': doc['المواصفات'] ?? '',
// //           'العدد': doc['العدد'].toString(),
// //           'السعر': doc['السعر'].toString(),
// //           'المصروفات': doc['المصروفات'].toString(),
// //           'الإجمالي': doc['الإجمالي'].toString(),
// //           'المالك': doc['المالك'] ?? '',
// //           'التاريخ': doc['التاريخ'] ?? '',
// //         });
// //       }

// //       loadedCars.add({
// //         'id': null,
// //         'النوع': '',
// //         'الموديل': '',
// //         'المواصفات': '',
// //         'العدد': '',
// //         'السعر': '',
// //         'المصروفات': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //         'التاريخ': '',
// //       });

// //       setState(() {
// //         cars = loadedCars;
// //       });
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("❌ حدث خطأ أثناء جلب البيانات: $e")),
// //       );
// //     }
// //   }

// //   void _onCellChanged(int rowIndex, String key, String value) {
// //     setState(() {
// //       cars[rowIndex][key] = value;

// //       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
// //         _updateTotal(rowIndex);
// //       }

// //       if (rowIndex == cars.length - 1 && _isRowBeingEdited(cars[rowIndex])) {
// //         cars.add({
// //           'id': null,
// //           'النوع': '',
// //           'الموديل': '',
// //           'المواصفات': '',
// //           'العدد': '',
// //           'السعر': '',
// //           'المصروفات': '',
// //           'الإجمالي': '0',
// //           'المالك': '',
// //           'التاريخ': '',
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
// //     if (cars[index]['id'] != null) {
// //       try {
// //         await FirebaseFirestore.instance
// //             .collection("available_cars")
// //             .doc(cars[index]['id'])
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
// //       cars.removeAt(index);

// //       if (_isRowEmpty(cars.last)) return;

// //       cars.add({
// //         'id': null,
// //         'النوع': '',
// //         'الموديل': '',
// //         'المواصفات': '',
// //         'العدد': '',
// //         'السعر': '',
// //         'المصروفات': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //         'التاريخ': '',
// //       });
// //     });
// //   }

// //   void _updateTotal(int rowIndex) {
// //     double price =
// //         double.tryParse(cars[rowIndex]['السعر']?.toString() ?? '0') ?? 0.0;
// //     double expenses =
// //         double.tryParse(cars[rowIndex]['المصروفات']?.toString() ?? '0') ?? 0.0;
// //     int quantity =
// //         int.tryParse(cars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
// //     double total = (price + expenses) * quantity;
// //     cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2);

// //     if (editingIndex == rowIndex) {
// //       setState(() {});
// //     }
// //   }

// //   int _calculateTotalQuantity() {
// //     return cars.fold(0, (sum, row) {
// //       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
// //     });
// //   }

// //   double _calculateTotalValue() {
// //     return cars.fold(0.0, (sum, row) {
// //       return sum + (double.tryParse(row['السعر']?.toString() ?? '0') ?? 0.0);
// //     });
// //   }

// //   double _calculateGrandTotal() {
// //     return cars.fold(0.0, (sum, row) {
// //       return sum + (double.tryParse(row['الإجمالي']?.toString() ?? '0') ?? 0.0);
// //     });
// //   }

// //   double _calculateTotalExpenses() {
// //     return cars.fold(0.0, (sum, row) {
// //       return sum +
// //           (double.tryParse(row['المصروفات']?.toString() ?? '0') ?? 0.0);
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

// //   Widget _buildSummaryCard(String title, String value) {
// //     return Container(
// //       width: MediaQuery.of(context).size.width * 0.2,
// //       padding: EdgeInsets.all(15),
// //       decoration: BoxDecoration(
// //         color: Colors.blue.shade800,
// //         borderRadius: BorderRadius.circular(10),
// //       ),
// //       child: Column(
// //         children: [
// //           Text(
// //             title,
// //             style: TextStyle(
// //               color: Colors.white,
// //               fontSize: 16,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //           SizedBox(height: 5),
// //           Text(
// //             value,
// //             style: TextStyle(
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

// //   @override
// //   Widget build(BuildContext context) {
// //     final screenWidth = MediaQuery.of(context).size.width;
// //     final columns = [
// //       'النوع',
// //       'الموديل',
// //       'المواصفات',
// //       'العدد',
// //       'السعر',
// //       'المصروفات',
// //       'الإجمالي',
// //       'المالك',
// //       'التاريخ',
// //     ];
// //     final actionColumnWidth = 80.0;
// //     final padding = 20.0;
// //     final availableWidth = screenWidth - padding - actionColumnWidth;
// //     final baseColumnWidth = availableWidth / (columns.length + 1);
// //     final normalColumnWidth = baseColumnWidth * 0.9;
// //     final wideColumnWidth = baseColumnWidth * 1.5;

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('السيارات الموجودة', style: TextStyle(color: Colors.white)),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: IconThemeData(color: Colors.white),
// //         leading: BackButton(color: Colors.white),
// //         actions: [
// //           IconButton(
// //             icon: Icon(Icons.picture_as_pdf, color: Colors.white),
// //             onPressed:
// //                 _isGeneratingPdf
// //                     ? null
// //                     : () async {
// //                       final filteredCars =
// //                           cars.where((car) => car['id'] != null).toList();
// //                       await generateAvailableCarsPDF(filteredCars);
// //                     },
// //             tooltip: 'تصدير إلى PDF',
// //           ),
// //         ],
// //       ),
// //       drawer: DrawerMenu(),
// //       body: Stack(
// //         children: [
// //           Padding(
// //             padding: EdgeInsets.symmetric(horizontal: padding / 2),
// //             child: Column(
// //               children: [
// //                 Text(
// //                   'إدارة السيارات الموجودة',
// //                   style: TextStyle(
// //                     fontSize: 22,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.blue.shade800,
// //                   ),
// //                 ),
// //                 SizedBox(height: 10),
// //                 Expanded(
// //                   child: Container(
// //                     decoration: BoxDecoration(
// //                       border: Border.all(color: Colors.black, width: 1.0),
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     child: Column(
// //                       children: [
// //                         // رأس الجدول
// //                         Container(
// //                           color: Colors.grey.shade300,
// //                           padding: EdgeInsets.symmetric(vertical: 10),
// //                           child: Row(
// //                             children: [
// //                               ...columns
// //                                   .map(
// //                                     (title) => Expanded(
// //                                       flex:
// //                                           title == 'التاريخ' ||
// //                                                   title == 'المالك'
// //                                               ? 3
// //                                               : 2,
// //                                       child: Container(
// //                                         padding: EdgeInsets.symmetric(
// //                                           horizontal: 4,
// //                                         ),
// //                                         decoration: BoxDecoration(
// //                                           border: Border(
// //                                             right: BorderSide(
// //                                               color: Colors.black,
// //                                               width: 1.0,
// //                                             ),
// //                                           ),
// //                                         ),
// //                                         child: Text(
// //                                           title,
// //                                           style: TextStyle(
// //                                             fontWeight: FontWeight.bold,
// //                                           ),
// //                                           textAlign: TextAlign.center,
// //                                           overflow: TextOverflow.ellipsis,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   )
// //                                   .toList(),
// //                               Container(width: actionColumnWidth),
// //                             ],
// //                           ),
// //                         ),
// //                         // محتوى الجدول
// //                         Expanded(
// //                           child: ListView.builder(
// //                             itemCount: cars.length,
// //                             itemBuilder: (context, index) {
// //                               bool isSavedRow = index < cars.length - 1;
// //                               bool isEditing = editingIndex == index;

// //                               return Container(
// //                                 decoration: BoxDecoration(
// //                                   border: Border(
// //                                     bottom: BorderSide(
// //                                       color: Colors.grey.shade300,
// //                                       width: 1.0,
// //                                     ),
// //                                   ),
// //                                   color:
// //                                       index.isEven
// //                                           ? Colors.grey.shade50
// //                                           : Colors.white,
// //                                 ),
// //                                 child: Row(
// //                                   children: [
// //                                     ...columns
// //                                         .map(
// //                                           (key) => Expanded(
// //                                             flex:
// //                                                 key == 'التاريخ' ||
// //                                                         key == 'المالك'
// //                                                     ? 3
// //                                                     : 2,
// //                                             child: Container(
// //                                               padding: EdgeInsets.symmetric(
// //                                                 horizontal: 4,
// //                                                 vertical: 8,
// //                                               ),
// //                                               decoration: BoxDecoration(
// //                                                 border: Border(
// //                                                   right: BorderSide(
// //                                                     color: Colors.black,
// //                                                     width: 1.0,
// //                                                   ),
// //                                                 ),
// //                                                 color:
// //                                                     isEditing
// //                                                         ? Colors.blue.shade50
// //                                                         : null,
// //                                               ),
// //                                               child:
// //                                                   key == 'الإجمالي'
// //                                                       ? Text(
// //                                                         cars[index][key]
// //                                                                 ?.toString() ??
// //                                                             '',
// //                                                         textAlign:
// //                                                             TextAlign.center,
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           color: Colors.black,
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                         ),
// //                                                         overflow:
// //                                                             TextOverflow
// //                                                                 .ellipsis,
// //                                                       )
// //                                                       : TextFormField(
// //                                                         controller:
// //                                                             _controllers['${index}_$key'] ??=
// //                                                                 TextEditingController(
// //                                                                   text:
// //                                                                       cars[index][key]
// //                                                                           ?.toString() ??
// //                                                                       '',
// //                                                                 ),
// //                                                         textAlign:
// //                                                             TextAlign.center,
// //                                                         style: TextStyle(
// //                                                           fontSize: 20,
// //                                                           color: Colors.black,
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                         ),
// //                                                         decoration:
// //                                                             InputDecoration(
// //                                                               border:
// //                                                                   InputBorder
// //                                                                       .none,
// //                                                               isDense: true,
// //                                                               contentPadding:
// //                                                                   EdgeInsets
// //                                                                       .zero,
// //                                                             ),
// //                                                         enabled:
// //                                                             !isSavedRow ||
// //                                                             isEditing,
// //                                                         onChanged:
// //                                                             (value) =>
// //                                                                 _onCellChanged(
// //                                                                   index,
// //                                                                   key,
// //                                                                   value,
// //                                                                 ),
// //                                                       ),
// //                                             ),
// //                                           ),
// //                                         )
// //                                         .toList(),
// //                                     if (isSavedRow)
// //                                       Container(
// //                                         width: actionColumnWidth,
// //                                         child: Row(
// //                                           mainAxisAlignment:
// //                                               MainAxisAlignment.center,
// //                                           children: [
// //                                             IconButton(
// //                                               icon: Icon(
// //                                                 isEditing
// //                                                     ? Icons.check
// //                                                     : Icons.edit,
// //                                                 color:
// //                                                     isEditing
// //                                                         ? Colors.green
// //                                                         : Colors.blue,
// //                                               ),
// //                                               onPressed:
// //                                                   () =>
// //                                                       isEditing
// //                                                           ? _cancelEditing()
// //                                                           : _enableEditing(
// //                                                             index,
// //                                                           ),
// //                                             ),
// //                                             IconButton(
// //                                               icon: Icon(
// //                                                 Icons.delete,
// //                                                 color: Colors.red,
// //                                               ),
// //                                               onPressed:
// //                                                   () => _confirmDelete(index),
// //                                             ),
// //                                           ],
// //                                         ),
// //                                       ),
// //                                   ],
// //                                 ),
// //                               );
// //                             },
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //                 Container(
// //                   padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     boxShadow: [
// //                       BoxShadow(
// //                         color: Colors.black26,
// //                         blurRadius: 5,
// //                         offset: Offset(0, -2),
// //                       ),
// //                     ],
// //                   ),
// //                   child: Row(
// //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                     children: [
// //                       _buildSummaryCard(
// //                         'إجمالي العدد',
// //                         _calculateTotalQuantity().toString(),
// //                       ),
// //                       _buildSummaryCard(
// //                         'مجموع الكل',
// //                         _calculateGrandTotal().toString(),
// //                       ),
// //                       _buildSummaryCard(
// //                         'إجمالي المصروفات',
// //                         _calculateTotalExpenses().toString(),
// //                       ),
// //                       Row(
// //                         children: [
// //                           FloatingActionButton(
// //                             heroTag: 'pdf_button',
// //                             onPressed:
// //                                 _isGeneratingPdf
// //                                     ? null
// //                                     : () async {
// //                                       final filteredCars =
// //                                           cars
// //                                               .where((car) => car['id'] != null)
// //                                               .toList();
// //                                       await generateAvailableCarsPDF(
// //                                         filteredCars,
// //                                       );
// //                                     },
// //                             backgroundColor:
// //                                 _isGeneratingPdf ? Colors.grey : Colors.red,
// //                             mini: true,
// //                             child:
// //                                 _isGeneratingPdf
// //                                     ? CircularProgressIndicator(
// //                                       color: Colors.white,
// //                                     )
// //                                     : Icon(
// //                                       Icons.picture_as_pdf,
// //                                       color: Colors.white,
// //                                     ),
// //                           ),
// //                           SizedBox(width: 10),
// //                           FloatingActionButton(
// //                             heroTag: 'save_button',
// //                             onPressed: isSaving ? null : _confirmSave,
// //                             backgroundColor:
// //                                 isSaving ? Colors.grey : Colors.green,
// //                             mini: true,
// //                             child:
// //                                 isSaving
// //                                     ? CircularProgressIndicator(
// //                                       color: Colors.white,
// //                                     )
// //                                     : Icon(Icons.save, color: Colors.white),
// //                           ),
// //                         ],
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           // عناصر الـ Stack العلوية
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
// // }

// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:intl/intl.dart';
// // import 'package:su_hesapey25/dashboard_screen.dart';
// // import 'package:su_hesapey25/drawer_menu.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';

// // class AvailableCarsScreen extends StatefulWidget {
// //   const AvailableCarsScreen({super.key});

// //   @override
// //   _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
// // }

// // class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
// //   List<Map<String, dynamic>> cars = [];
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;
// //   int? editingIndex;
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

// //   Future<void> generateAvailableCarsPDF(List<Map<String, dynamic>> cars) async {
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

// //       // صفحة الإحصاءات (عمودية)
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4.portrait,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfSummaryPage(cars)],
// //         ),
// //       );

// //       // صفحة الجدول (أفقية تلقائياً)
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4.portrait,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build: (context) => [_buildPdfTablePage(cars)],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'كشف_السيارات_المتاحة_${DateTime.now().millisecondsSinceEpoch}',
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
// //     double totalExpenses = _calculateTotalExpenses();

// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             'تقرير السيارات الموجودة',
// //             style: pdfLib.TextStyle(
// //               fontSize: 24,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1),
// //             children: [
// //               pdfLib.TableRow(
// //                 children: [
// //                   _buildPdfHeaderCell('إجمالي العدد'),
// //                   _buildPdfHeaderCell('إجمالي المصروفات'),
// //                   _buildPdfHeaderCell('المجموع الكلي'),
// //                 ],
// //               ),
// //               pdfLib.TableRow(
// //                 children: [
// //                   _buildPdfDataCell(totalQuantity.toString()),
// //                   _buildPdfDataCell(totalExpenses.toStringAsFixed(2)),
// //                   _buildPdfDataCell(grandTotal.toStringAsFixed(2)),
// //                 ],
// //               ),
// //             ],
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
// //             'تفاصيل السيارات الموجودة',
// //             style: pdfLib.TextStyle(
// //               fontSize: 20,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: _arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 15),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(1.2), // النوع
// //               1: pdfLib.FlexColumnWidth(1.0), // الموديل
// //               2: pdfLib.FlexColumnWidth(1.5), // المواصفات
// //               3: pdfLib.FlexColumnWidth(0.8), // العدد
// //               4: pdfLib.FlexColumnWidth(1.0), // السعر
// //               5: pdfLib.FlexColumnWidth(1.2), // المصروفات
// //               6: pdfLib.FlexColumnWidth(1.0), // الإجمالي
// //               7: pdfLib.FlexColumnWidth(1.2), // المالك
// //               8: pdfLib.FlexColumnWidth(1.4), // التاريخ
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //                 children: [
// //                   _buildPdfHeaderCell('النوع'),
// //                   _buildPdfHeaderCell('الموديل'),
// //                   _buildPdfHeaderCell('المواصفات'),
// //                   _buildPdfHeaderCell('العدد'),
// //                   _buildPdfHeaderCell('السعر'),
// //                   _buildPdfHeaderCell('المصروفات'),
// //                   _buildPdfHeaderCell('الإجمالي'),
// //                   _buildPdfHeaderCell('المالك'),
// //                   _buildPdfHeaderCell('التاريخ'),
// //                 ],
// //               ),
// //               ...cars
// //                   .where((car) => car['id'] != null)
// //                   .map(
// //                     (car) => pdfLib.TableRow(
// //                       children: [
// //                         _buildPdfDataCell(car['النوع']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['العدد']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['السعر']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['المصروفات']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
// //                         _buildPdfDataCell(car['المالك']?.toString() ?? ''),
// //                         _buildPdfDataCell(car['التاريخ']?.toString() ?? ''),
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
// //           fontSize: 12,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text) {
// //     return pdfLib.Padding(
// //       padding: const pdfLib.EdgeInsets.all(4),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   // باقي الدوال保持不变 (نفس الدوال في الكود الأصلي)
// //   Future<void> _saveData() async {
// //     if (isSaving) return;
// //     setState(() => isSaving = true);

// //     try {
// //       FirebaseFirestore firestore = FirebaseFirestore.instance;
// //       for (var car in cars) {
// //         if (car['id'] != null) {
// //           await firestore.collection("available_cars").doc(car['id']).update({
// //             "النوع": car['النوع'],
// //             "الموديل": car['الموديل'],
// //             "المواصفات": car['المواصفات'],
// //             "العدد": int.parse(car['العدد'] ?? '0'),
// //             "السعر": double.parse(car['السعر'] ?? '0'),
// //             "المصروفات": double.parse(car['المصروفات'] ?? '0'),
// //             "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
// //             "المالك": car['المالك'],
// //             "التاريخ": car['التاريخ'],
// //           });
// //         } else if (_isRowBeingEdited(car)) {
// //           await firestore.collection("available_cars").add({
// //             "النوع": car['النوع'],
// //             "الموديل": car['الموديل'],
// //             "المواصفات": car['المواصفات'],
// //             "العدد": int.parse(car['العدد'] ?? '0'),
// //             "السعر": double.parse(car['السعر'] ?? '0'),
// //             "المصروفات": double.parse(car['المصروفات'] ?? '0'),
// //             "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
// //             "المالك": car['المالك'],
// //             "التاريخ": car['التاريخ'],
// //             "timestamp": FieldValue.serverTimestamp(),
// //           });
// //         }
// //       }

// //       setState(() {
// //         showSuccessDialog = true;
// //         isSaving = false;
// //       });

// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted)
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(builder: (_) => DashboardScreen()),
// //           );
// //       });
// //     } catch (e) {
// //       setState(() => isSaving = false);
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
// //     }
// //   }

// //   bool _isRowEmpty(Map<String, dynamic> row) {
// //     return (row['النوع']?.toString() ?? '').isEmpty &&
// //         (row['الموديل']?.toString() ?? '').isEmpty &&
// //         (row['المواصفات']?.toString() ?? '').isEmpty &&
// //         (row['السعر']?.toString() ?? '').isEmpty &&
// //         (row['العدد']?.toString() ?? '').isEmpty &&
// //         (row['المصروفات']?.toString() ?? '').isEmpty &&
// //         (row['المالك']?.toString() ?? '').isEmpty;
// //   }

// //   bool _isRowBeingEdited(Map<String, dynamic> row) {
// //     return (row['النوع']?.toString() ?? '').isNotEmpty ||
// //         (row['الموديل']?.toString() ?? '').isNotEmpty ||
// //         (row['المواصفات']?.toString() ?? '').isNotEmpty ||
// //         (row['السعر']?.toString() ?? '').isNotEmpty ||
// //         (row['العدد']?.toString() ?? '').isNotEmpty ||
// //         (row['المصروفات']?.toString() ?? '').isNotEmpty ||
// //         (row['المالك']?.toString() ?? '').isNotEmpty;
// //   }

// //   void _loadData() async {
// //     try {
// //       QuerySnapshot query =
// //           await FirebaseFirestore.instance
// //               .collection("available_cars")
// //               .orderBy("timestamp")
// //               .get();

// //       List<Map<String, dynamic>> loadedCars = [];
// //       for (var doc in query.docs) {
// //         loadedCars.add({
// //           'id': doc.id,
// //           'النوع': doc['النوع'] ?? '',
// //           'الموديل': doc['الموديل'] ?? '',
// //           'المواصفات': doc['المواصفات'] ?? '',
// //           'العدد': doc['العدد'].toString(),
// //           'السعر': doc['السعر'].toString(),
// //           'المصروفات': doc['المصروفات'].toString(),
// //           'الإجمالي': doc['الإجمالي'].toString(),
// //           'المالك': doc['المالك'] ?? '',
// //           'التاريخ': doc['التاريخ'] ?? '',
// //         });
// //       }

// //       loadedCars.add({
// //         'id': null,
// //         'النوع': '',
// //         'الموديل': '',
// //         'المواصفات': '',
// //         'العدد': '',
// //         'السعر': '',
// //         'المصروفات': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //         'التاريخ': '',
// //       });

// //       setState(() => cars = loadedCars);
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ في جلب البيانات: $e")));
// //     }
// //   }

// //   void _onCellChanged(int rowIndex, String key, String value) {
// //     setState(() {
// //       cars[rowIndex][key] = value;
// //       if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
// //         _updateTotal(rowIndex);
// //       }
// //       if (rowIndex == cars.length - 1 && _isRowBeingEdited(cars[rowIndex])) {
// //         cars.add({
// //           'id': null,
// //           'النوع': '',
// //           'الموديل': '',
// //           'المواصفات': '',
// //           'العدد': '',
// //           'السعر': '',
// //           'المصروفات': '',
// //           'الإجمالي': '0',
// //           'المالك': '',
// //           'التاريخ': '',
// //         });
// //       }
// //     });
// //   }

// //   void _updateTotal(int rowIndex) {
// //     double price = double.tryParse(cars[rowIndex]['السعر'] ?? '0') ?? 0;
// //     double expenses = double.tryParse(cars[rowIndex]['المصروفات'] ?? '0') ?? 0;
// //     int quantity = int.tryParse(cars[rowIndex]['العدد'] ?? '0') ?? 0;
// //     double total = (price + expenses) * quantity;
// //     setState(() => cars[rowIndex]['الإجمالي'] = total.toStringAsFixed(2));
// //   }

// //   int _calculateTotalQuantity() {
// //     return cars.fold(
// //       0,
// //       (sum, car) => sum + (int.tryParse(car['العدد'] ?? '0') ?? 0),
// //     );
// //   }

// //   double _calculateGrandTotal() {
// //     return cars.fold(
// //       0.0,
// //       (sum, car) => sum + (double.tryParse(car['الإجمالي'] ?? '0') ?? 0),
// //     );
// //   }

// //   double _calculateTotalExpenses() {
// //     return cars.fold(
// //       0.0,
// //       (sum, car) => sum + (double.tryParse(car['المصروفات'] ?? '0') ?? 0),
// //     );
// //   }

// //   void _enableEditing(int index) => setState(() => editingIndex = index);
// //   void _cancelEditing() => setState(() => editingIndex = null);

// //   Future<void> _deleteRow(int index) async {
// //     if (cars[index]['id'] != null) {
// //       try {
// //         await FirebaseFirestore.instance
// //             .collection("available_cars")
// //             .doc(cars[index]['id'])
// //             .delete();
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("تم الحذف بنجاح")));
// //       } catch (e) {
// //         ScaffoldMessenger.of(
// //           context,
// //         ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
// //         return;
// //       }
// //     }

// //     setState(() {
// //       cars.removeAt(index);
// //       if (_isRowEmpty(cars.last)) return;
// //       cars.add({
// //         'id': null,
// //         'النوع': '',
// //         'الموديل': '',
// //         'المواصفات': '',
// //         'العدد': '',
// //         'السعر': '',
// //         'المصروفات': '',
// //         'الإجمالي': '0',
// //         'المالك': '',
// //         'التاريخ': '',
// //       });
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

// //   Widget _buildSummaryCard(String title, String value) {
// //     return Container(
// //       width: MediaQuery.of(context).size.width * 0.2,
// //       padding: EdgeInsets.all(15),
// //       decoration: BoxDecoration(
// //         color: Colors.blue.shade800,
// //         borderRadius: BorderRadius.circular(10),
// //       ),
// //       child: Column(
// //         children: [
// //           Text(
// //             title,
// //             style: TextStyle(
// //               color: Colors.white,
// //               fontSize: 16,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //           SizedBox(height: 5),
// //           Text(
// //             value,
// //             style: TextStyle(
// //               color: Colors.white,
// //               fontSize: 18,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeaderCell(String title) {
// //     return Expanded(
// //       child: Container(
// //         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
// //         decoration: BoxDecoration(
// //           border: Border(right: BorderSide(color: Colors.black, width: 1)),
// //         ),
// //         child: Text(
// //           title,
// //           style: TextStyle(fontWeight: FontWeight.bold),
// //           textAlign: TextAlign.center,
// //           overflow: TextOverflow.ellipsis,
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
// //     bool editable = !isSavedRow || isEditing;
// //     return Expanded(
// //       child: Container(
// //         padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
// //         decoration: BoxDecoration(
// //           border:
// //               hasBorder
// //                   ? Border(right: BorderSide(color: Colors.black, width: 1))
// //                   : null,
// //           color: isEditing ? Colors.blue.shade50 : null,
// //         ),
// //         child:
// //             key == 'الإجمالي'
// //                 ? Text(
// //                   cars[index][key] ?? '',
// //                   textAlign: TextAlign.center,
// //                   style: TextStyle(
// //                     fontSize: 20,
// //                     fontWeight: FontWeight.bold,
// //                     color:
// //                         isSavedRow && !isEditing
// //                             ? Color.fromARGB(255, 0, 0, 0)
// //                             : Colors.black,
// //                   ),
// //                   overflow: TextOverflow.ellipsis,
// //                 )
// //                 : TextFormField(
// //                   controller: controller,
// //                   textAlign: TextAlign.center,
// //                   style: TextStyle(
// //                     fontSize: 20,
// //                     color: Colors.black,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                   decoration: InputDecoration(
// //                     border: InputBorder.none,
// //                     isDense: true,
// //                     contentPadding: EdgeInsets.zero,
// //                   ),
// //                   enabled: editable,
// //                   onChanged: (value) => _onCellChanged(index, key, value),
// //                 ),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final columns = [
// //       'النوع',
// //       'الموديل',
// //       'المواصفات',
// //       'العدد',
// //       'السعر',
// //       'المصروفات',
// //       'الإجمالي',
// //       'المالك',
// //       'التاريخ',
// //     ];
// //     final actionColumnWidth = 80.0;

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('السيارات الموجودة', style: TextStyle(color: Colors.white)),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: IconThemeData(color: Colors.white),
// //         leading: BackButton(color: Colors.white),
// //         actions: [
// //           IconButton(
// //             icon: Icon(Icons.picture_as_pdf, color: Colors.white),
// //             onPressed:
// //                 _isGeneratingPdf
// //                     ? null
// //                     : () async {
// //                       final filtered =
// //                           cars.where((c) => c['id'] != null).toList();
// //                       await generateAvailableCarsPDF(filtered);
// //                     },
// //             tooltip: 'إنشاء PDF',
// //           ),
// //         ],
// //       ),
// //       drawer: DrawerMenu(),
// //       body: Stack(
// //         children: [
// //           Padding(
// //             padding: EdgeInsets.symmetric(horizontal: 10),
// //             child: Column(
// //               children: [
// //                 Text(
// //                   'إدارة السيارات المتاحة',
// //                   style: TextStyle(
// //                     fontSize: 22,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.blue.shade800,
// //                   ),
// //                 ),
// //                 SizedBox(height: 10),
// //                 Expanded(
// //                   child: Container(
// //                     decoration: BoxDecoration(
// //                       border: Border.all(color: Colors.black, width: 1),
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     child: Column(
// //                       children: [
// //                         // رأس الجدول
// //                         Container(
// //                           color: Colors.grey.shade300,
// //                           child: Row(
// //                             children: [
// //                               ...columns.map(
// //                                 (title) => _buildHeaderCell(title),
// //                               ),
// //                               Container(width: actionColumnWidth),
// //                             ],
// //                           ),
// //                         ),
// //                         // محتوى الجدول
// //                         Expanded(
// //                           child: ListView.builder(
// //                             itemCount: cars.length,
// //                             itemBuilder: (context, index) {
// //                               bool isSavedRow = index < cars.length - 1;
// //                               bool isEditing = editingIndex == index;
// //                               return Container(
// //                                 decoration: BoxDecoration(
// //                                   border: Border(
// //                                     bottom: BorderSide(
// //                                       color: Colors.grey.shade300,
// //                                       width: 1,
// //                                     ),
// //                                   ),
// //                                   color:
// //                                       index.isEven
// //                                           ? Colors.grey.shade50
// //                                           : Colors.white,
// //                                 ),
// //                                 child: Row(
// //                                   children: [
// //                                     ...columns.map((key) {
// //                                       String cKey = '${index}_$key';
// //                                       _controllers[cKey] ??=
// //                                           TextEditingController(
// //                                             text:
// //                                                 cars[index][key]?.toString() ??
// //                                                 '',
// //                                           );
// //                                       return _buildEditableCell(
// //                                         index,
// //                                         key,
// //                                         key != 'التاريخ',
// //                                         isSavedRow: isSavedRow,
// //                                         isEditing: isEditing,
// //                                         controller: _controllers[cKey]!,
// //                                       );
// //                                     }),
// //                                     if (isSavedRow)
// //                                       Container(
// //                                         width: actionColumnWidth,
// //                                         child: Row(
// //                                           mainAxisAlignment:
// //                                               MainAxisAlignment.center,
// //                                           children: [
// //                                             IconButton(
// //                                               icon: Icon(
// //                                                 isEditing
// //                                                     ? Icons.check
// //                                                     : Icons.edit,
// //                                                 color:
// //                                                     isEditing
// //                                                         ? Colors.green
// //                                                         : Colors.blue,
// //                                               ),
// //                                               onPressed:
// //                                                   () =>
// //                                                       isEditing
// //                                                           ? _cancelEditing()
// //                                                           : _enableEditing(
// //                                                             index,
// //                                                           ),
// //                                             ),
// //                                             IconButton(
// //                                               icon: Icon(
// //                                                 Icons.delete,
// //                                                 color: Colors.red,
// //                                               ),
// //                                               onPressed:
// //                                                   () => _confirmDelete(index),
// //                                             ),
// //                                           ],
// //                                         ),
// //                                       ),
// //                                   ],
// //                                 ),
// //                               );
// //                             },
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //                 Container(
// //                   padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     boxShadow: [
// //                       BoxShadow(
// //                         color: Colors.black26,
// //                         blurRadius: 5,
// //                         offset: Offset(0, -2),
// //                       ),
// //                     ],
// //                   ),
// //                   child: Row(
// //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                     children: [
// //                       _buildSummaryCard(
// //                         'إجمالي العدد',
// //                         _calculateTotalQuantity().toString(),
// //                       ),
// //                       _buildSummaryCard(
// //                         'إجمالي المصروفات',
// //                         _calculateTotalExpenses().toStringAsFixed(2),
// //                       ),
// //                       _buildSummaryCard(
// //                         'المجموع الكلي',
// //                         _calculateGrandTotal().toStringAsFixed(2),
// //                       ),
// //                       Row(
// //                         children: [
// //                           FloatingActionButton(
// //                             heroTag: 'pdf_button',
// //                             onPressed:
// //                                 _isGeneratingPdf
// //                                     ? null
// //                                     : () async {
// //                                       final filtered =
// //                                           cars
// //                                               .where((c) => c['id'] != null)
// //                                               .toList();
// //                                       await generateAvailableCarsPDF(filtered);
// //                                     },
// //                             backgroundColor:
// //                                 _isGeneratingPdf ? Colors.grey : Colors.red,
// //                             mini: true,
// //                             child:
// //                                 _isGeneratingPdf
// //                                     ? CircularProgressIndicator(
// //                                       color: Colors.white,
// //                                     )
// //                                     : Icon(
// //                                       Icons.picture_as_pdf,
// //                                       color: Colors.white,
// //                                     ),
// //                           ),
// //                           SizedBox(width: 10),
// //                           FloatingActionButton(
// //                             heroTag: 'save_button',
// //                             onPressed: isSaving ? null : _confirmSave,
// //                             backgroundColor:
// //                                 isSaving ? Colors.grey : Colors.green,
// //                             mini: true,
// //                             child:
// //                                 isSaving
// //                                     ? CircularProgressIndicator(
// //                                       color: Colors.white,
// //                                     )
// //                                     : Icon(Icons.save, color: Colors.white),
// //                           ),
// //                         ],
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //             ),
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
// //                     CircularProgressIndicator(
// //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// //                       strokeWidth: 5,
// //                     ),
// //                     SizedBox(height: 20),
// //                     Text(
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/dashboard_screen.dart';
import 'package:su_hesapey25/drawer_menu.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';

class AvailableCarsScreen extends StatefulWidget {
  const AvailableCarsScreen({super.key});

  @override
  _AvailableCarsScreenState createState() => _AvailableCarsScreenState();
}

class _AvailableCarsScreenState extends State<AvailableCarsScreen> {
  List<Map<String, dynamic>> cars = [];
  bool isSaving = false;
  bool showSuccessDialog = false;
  int? editingIndex;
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

  Future<void> generateAvailableCarsPDF(List<Map<String, dynamic>> cars) async {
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
        name: 'كشف_السيارات_الموجودة_${DateTime.now().millisecondsSinceEpoch}',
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
    double totalExpenses = _calculateTotalExpenses();

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            'تقرير السيارات الموجودة',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 20),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1),
            children: [
              pdfLib.TableRow(
                children: [
                  _buildPdfHeaderCell('إجمالي العدد'),
                  _buildPdfHeaderCell('إجمالي المصروفات'),
                  _buildPdfHeaderCell('المجموع الكلي'),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildPdfDataCell(totalQuantity.toString()),
                  _buildPdfDataCell(totalExpenses.toStringAsFixed(2)),
                  _buildPdfDataCell(grandTotal.toStringAsFixed(2)),
                ],
              ),
            ],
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
            'تفاصيل السيارات الموجودة',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 15),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1.2), // النوع
              1: pdfLib.FlexColumnWidth(1.0), // الموديل
              2: pdfLib.FlexColumnWidth(1.5), // المواصفات
              3: pdfLib.FlexColumnWidth(0.8), // العدد
              4: pdfLib.FlexColumnWidth(1.0), // السعر
              5: pdfLib.FlexColumnWidth(1.2), // المصروفات
              6: pdfLib.FlexColumnWidth(1.0), // الإجمالي
              7: pdfLib.FlexColumnWidth(1.2), // المالك
              8: pdfLib.FlexColumnWidth(1.4), // التاريخ
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('النوع'),
                  _buildPdfHeaderCell('الموديل'),
                  _buildPdfHeaderCell('المواصفات'),
                  _buildPdfHeaderCell('العدد'),
                  _buildPdfHeaderCell('السعر'),
                  _buildPdfHeaderCell('المصروفات'),
                  _buildPdfHeaderCell('الإجمالي'),
                  _buildPdfHeaderCell('المالك'),
                  _buildPdfHeaderCell('التاريخ'),
                ],
              ),
              ...cars
                  .where((car) => car['id'] != null)
                  .map(
                    (car) => pdfLib.TableRow(
                      children: [
                        _buildPdfDataCell(car['النوع']?.toString() ?? ''),
                        _buildPdfDataCell(car['الموديل']?.toString() ?? ''),
                        _buildPdfDataCell(car['المواصفات']?.toString() ?? ''),
                        _buildPdfDataCell(car['العدد']?.toString() ?? ''),
                        _buildPdfDataCell(car['السعر']?.toString() ?? ''),
                        _buildPdfDataCell(car['المصروفات']?.toString() ?? ''),
                        _buildPdfDataCell(car['الإجمالي']?.toString() ?? '0'),
                        _buildPdfDataCell(car['المالك']?.toString() ?? ''),
                        _buildPdfDataCell(car['التاريخ']?.toString() ?? ''),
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
          fontSize: 12,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text) {
    return pdfLib.Padding(
      padding: const pdfLib.EdgeInsets.all(4),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  Future<void> _saveData() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      for (var car in cars) {
        if (car['id'] != null) {
          await firestore.collection("available_cars").doc(car['id']).update({
            "النوع": car['النوع'],
            "الموديل": car['الموديل'],
            "المواصفات": car['المواصفات'],
            "العدد": int.parse(car['العدد'] ?? '0'),
            "السعر": double.parse(car['السعر'] ?? '0'),
            "المصروفات": double.parse(car['المصروفات'] ?? '0'),
            "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
            "المالك": car['المالك'],
            "التاريخ": car['التاريخ'],
          });
        } else if (_isRowBeingEdited(car)) {
          await firestore.collection("available_cars").add({
            "النوع": car['النوع'],
            "الموديل": car['الموديل'],
            "المواصفات": car['المواصفات'],
            "العدد": int.parse(car['العدد'] ?? '0'),
            "السعر": double.parse(car['السعر'] ?? '0'),
            "المصروفات": double.parse(car['المصروفات'] ?? '0'),
            "الإجمالي": double.parse(car['الإجمالي'] ?? '0'),
            "المالك": car['المالك'],
            "التاريخ": car['التاريخ'],
            "timestamp": FieldValue.serverTimestamp(),
          });
        }
      }

      setState(() {
        showSuccessDialog = true;
        isSaving = false;
      });

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashboardScreen()),
          );
        }
      });
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
    }
  }

  bool _isRowEmpty(Map<String, dynamic> row) {
    return (row['النوع']?.toString() ?? '').isEmpty &&
        (row['الموديل']?.toString() ?? '').isEmpty &&
        (row['المواصفات']?.toString() ?? '').isEmpty &&
        (row['السعر']?.toString() ?? '').isEmpty &&
        (row['العدد']?.toString() ?? '').isEmpty &&
        (row['المصروفات']?.toString() ?? '').isEmpty &&
        (row['المالك']?.toString() ?? '').isEmpty;
  }

  bool _isRowBeingEdited(Map<String, dynamic> row) {
    return (row['النوع']?.toString() ?? '').isNotEmpty ||
        (row['الموديل']?.toString() ?? '').isNotEmpty ||
        (row['المواصفات']?.toString() ?? '').isNotEmpty ||
        (row['السعر']?.toString() ?? '').isNotEmpty ||
        (row['العدد']?.toString() ?? '').isNotEmpty ||
        (row['المصروفات']?.toString() ?? '').isNotEmpty ||
        (row['المالك']?.toString() ?? '').isNotEmpty;
  }

  Future<void> _loadData() async {
    try {
      QuerySnapshot query =
          await FirebaseFirestore.instance
              .collection("available_cars")
              .orderBy("timestamp")
              .get();

      List<Map<String, dynamic>> loadedCars = [];
      for (var doc in query.docs) {
        loadedCars.add({
          'id': doc.id,
          'النوع': doc['النوع'] ?? '',
          'الموديل': doc['الموديل'] ?? '',
          'المواصفات': doc['المواصفات'] ?? '',
          'العدد': doc['العدد'].toString(),
          'السعر': doc['السعر'].toString(),
          'المصروفات': doc['المصروفات'].toString(),
          'الإجمالي': doc['الإجمالي'].toString(),
          'المالك': doc['المالك'] ?? '',
          'التاريخ': doc['التاريخ'] ?? '',
        });
      }

      setState(() => cars = loadedCars);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ في جلب البيانات: $e")));
    }
  }

  void _onCellChanged(int rowIndex, String key, String value) {
    setState(() {
      cars[rowIndex][key] = value;
      if (key == 'السعر' || key == 'المصروفات' || key == 'العدد') {
        _updateTotal(rowIndex);
      }
    });
  }

  void _updateTotal(int rowIndex) {
    try {
      // تنظيف القيم من أي تنسيق قبل التحويل
      String cleanPrice =
          cars[rowIndex]['السعر']
              ?.toString()
              .replaceAll(',', '')
              .replaceAll('٬', '') ??
          '0';
      String cleanExpenses =
          cars[rowIndex]['المصروفات']
              ?.toString()
              .replaceAll(',', '')
              .replaceAll('٬', '') ??
          '0';
      String cleanQuantity =
          cars[rowIndex]['العدد']
              ?.toString()
              .replaceAll(',', '')
              .replaceAll('٬', '') ??
          '0';

      double price = double.tryParse(cleanPrice) ?? 0.0;
      double expenses = double.tryParse(cleanExpenses) ?? 0.0;
      int quantity = int.tryParse(cleanQuantity) ?? 0;

      double total = (price + expenses) * quantity;
      setState(() {
        cars[rowIndex]['الإجمالي'] = total.toString();
      });
    } catch (e) {
      debugPrint('Error in _updateTotal: $e');
    }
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

  int _calculateTotalQuantity() {
    return cars.fold(
      0,
      (sum, car) => sum + (int.tryParse(car['العدد'] ?? '0') ?? 0),
    );
  }

  double _calculateGrandTotal() {
    return cars.fold(0.0, (sum, car) {
      try {
        return sum +
            (double.tryParse(car['الإجمالي']?.toString() ?? '0') ?? 0.0);
      } catch (e) {
        return sum;
      }
    });
  }

  double _calculateTotalExpenses() {
    return cars.fold(
      0.0,
      (sum, car) => sum + (double.tryParse(car['المصروفات'] ?? '0') ?? 0),
    );
  }

  void _enableEditing(int index) => setState(() => editingIndex = index);
  void _cancelEditing() => setState(() => editingIndex = null);

  Future<void> _deleteRow(int index) async {
    if (cars[index]['id'] != null) {
      try {
        await FirebaseFirestore.instance
            .collection("available_cars")
            .doc(cars[index]['id'])
            .delete();

        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(SnackBar(content: Text("تم الحذف بنجاح")));

        // إعادة تحميل الصفحة بعد الحذف
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AvailableCarsScreen(),
          ), // غيّر هذا باسم صفحتك
        );
      } catch (e) {
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحذف: $e")));
        return;
      }
    }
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
    final now = DateTime.now();
    final Map<String, TextEditingController> dialogControllers = {
      'النوع': TextEditingController(),
      'الموديل': TextEditingController(),
      'المواصفات': TextEditingController(),
      'العدد': TextEditingController(),
      'السعر': TextEditingController(),
      'المصروفات': TextEditingController(),
      'المالك': TextEditingController(),
      'اليوم': TextEditingController(text: now.day.toString()),
      'الشهر': TextEditingController(text: now.month.toString()),
      'السنة': TextEditingController(text: now.year.toString()),
    };

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (dialogContext, dialogSetState) {
              return AlertDialog(
                title: const Text(
                  'إضافة سيارة جديدة',
                  textAlign: TextAlign.center,
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDialogTextField(
                        'النوع',
                        dialogControllers['النوع']!,
                      ),
                      _buildDialogTextField(
                        'الموديل',
                        dialogControllers['الموديل']!,
                      ),
                      _buildDialogTextField(
                        'المواصفات',
                        dialogControllers['المواصفات']!,
                      ),
                      _buildDialogTextField(
                        'العدد',
                        dialogControllers['العدد']!,
                        isNumber: true,
                      ),
                      _buildDialogTextField(
                        'السعر',
                        dialogControllers['السعر']!,
                        isNumber: true,
                      ),
                      _buildDialogTextField(
                        'المصروفات',
                        dialogControllers['المصروفات']!,
                        isNumber: true,
                      ),
                      _buildDialogTextField(
                        'المالك',
                        dialogControllers['المالك']!,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: dialogControllers['اليوم'],
                              decoration: InputDecoration(
                                labelText: 'اليوم',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: dialogControllers['الشهر'],
                              decoration: InputDecoration(
                                labelText: 'الشهر',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: dialogControllers['السنة'],
                              decoration: InputDecoration(
                                labelText: 'السنة',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final newCar = {
                        'id': null,
                        'النوع': dialogControllers['النوع']!.text,
                        'الموديل': dialogControllers['الموديل']!.text,
                        'المواصفات': dialogControllers['المواصفات']!.text,
                        'العدد': dialogControllers['العدد']!.text,
                        'السعر': dialogControllers['السعر']!.text,
                        'المصروفات': dialogControllers['المصروفات']!.text,
                        'المالك': dialogControllers['المالك']!.text,
                        'التاريخ':
                            '${dialogControllers['اليوم']!.text}/${dialogControllers['الشهر']!.text}/${dialogControllers['السنة']!.text}',
                      };

                      double price =
                          double.tryParse(newCar['السعر']?.toString() ?? '') ??
                          0;
                      double expenses =
                          double.tryParse(
                            newCar['المصروفات']?.toString() ?? '',
                          ) ??
                          0;
                      int quantity =
                          int.tryParse(newCar['العدد']?.toString() ?? '') ?? 0;
                      newCar['الإجمالي'] = ((price + expenses) * quantity)
                          .toStringAsFixed(2);

                      setState(() {
                        cars.insert(0, newCar);
                        // تنظيف controllers القديمة لهذا الصف إن وجدت
                        for (var key in [
                          'النوع',
                          'الموديل',
                          'المواصفات',
                          'العدد',
                          'السعر',
                          'المصروفات',
                          'المالك',
                          'التاريخ', // 🟢 أضف هذا السطر
                          'الإجمالي', // لو بتستخدمه في الجدول
                        ]) {
                          _controllers.remove('0_$key');
                        }
                      });

                      Navigator.pop(dialogContext);
                    },
                    child: const Text('إضافة'),
                  ),
                ],
              );
            },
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

  Widget _buildDataCell(int index, String key, double flexValue) {
    String controllerKey = '${index}_$key';
    if (!_controllers.containsKey(controllerKey)) {
      _controllers[controllerKey] = TextEditingController(
        text: cars[index][key]?.toString() ?? '',
      );
    }

    bool isEditing = editingIndex == index;
    bool isReadOnly = key == 'الإجمالي';
    bool shouldFormat =
        key == 'السعر' || key == 'المصروفات' || key == 'الإجمالي';

    String displayedValue =
        shouldFormat
            ? formatNumber(cars[index][key]?.toString() ?? '0')
            : cars[index][key]?.toString() ?? '';

    return Expanded(
      flex: (flexValue * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black, width: 1)),
        ),
        child:
            (!isEditing || isReadOnly)
                ? Text(
                  displayedValue,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
                )
                : TextFormField(
                  controller: _controllers[controllerKey],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  enabled: isEditing,
                  keyboardType:
                      shouldFormat
                          ? TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text,
                  onChanged: (value) {
                    _onCellChanged(index, key, value);
                    cars[index][key] = value;
                  },
                ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    String formattedValue = value;
    if (title == 'إجمالي المصروفات' || title == 'المجموع الكلي') {
      formattedValue = formatNumber(double.tryParse(value) ?? 0);
    }

    return Container(
      width: MediaQuery.of(context).size.width * 0.25,
      padding: const EdgeInsets.all(12),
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
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            formattedValue,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = [
      'النوع',
      'الموديل',
      'المواصفات',
      'العدد',
      'السعر',
      'المصروفات',
      'الإجمالي',
      'المالك',
      'التاريخ',
    ];

    final flexValues = [.75, 0.75, 1.5, 0.5, 1.0, 1.0, 1.5, 1.99, 1.4];

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'السيارات الموجودة',
          style: TextStyle(fontSize: 30, color: Colors.yellow),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: BackButton(color: Colors.white),
      ),
      drawer: DrawerMenu(),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                const Text(
                  'إدارة السيارات الموجودة',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        // رأس الجدول
                        Container(
                          color: Colors.grey.shade300,
                          child: Row(
                            children: [
                              const SizedBox(width: 80), // مساحة لأزرار التحكم
                              for (int i = 0; i < columns.length; i++)
                                _buildHeaderCell(columns[i], flexValues[i]),
                            ],
                          ),
                        ),
                        // محتوى الجدول
                        Expanded(
                          child: ListView.builder(
                            itemCount: cars.length,
                            itemBuilder: (context, index) {
                              bool isSavedRow = cars[index]['id'] != null;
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
                                      index.isEven
                                          ? Colors.grey.shade50
                                          : Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    // أزرار التحكم
                                    SizedBox(
                                      width: 80,
                                      child:
                                          isSavedRow
                                              ? Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  IconButton(
                                                    icon: Icon(
                                                      isEditing
                                                          ? Icons.check
                                                          : Icons.edit,
                                                      color:
                                                          isEditing
                                                              ? Colors.green
                                                              : Colors.blue,
                                                    ),
                                                    onPressed:
                                                        () =>
                                                            isEditing
                                                                ? _cancelEditing()
                                                                : _enableEditing(
                                                                  index,
                                                                ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.delete,
                                                      color: Colors.red,
                                                    ),
                                                    onPressed:
                                                        () => _confirmDelete(
                                                          index,
                                                        ),
                                                  ),
                                                ],
                                              )
                                              : null,
                                    ),
                                    // خلايا البيانات
                                    for (int i = 0; i < columns.length; i++)
                                      _buildDataCell(
                                        index,
                                        columns[i],
                                        flexValues[i],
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
                // التذييل مع الإحصاءات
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
                        _calculateTotalQuantity().toString(),
                      ),
                      _buildSummaryCard(
                        'إجمالي المصروفات',
                        _calculateTotalExpenses().toStringAsFixed(2),
                      ),
                      _buildSummaryCard(
                        'المجموع الكلي',
                        _calculateGrandTotal().toStringAsFixed(2),
                      ),
                      Row(
                        children: [
                          FloatingActionButton(
                            mini: true,
                            onPressed: _showAddCarDialog,
                            child: const Icon(Icons.add),
                            backgroundColor: Colors.blue,
                          ),
                          SizedBox(width: 10),
                          FloatingActionButton(
                            heroTag: 'pdf_button',
                            onPressed:
                                _isGeneratingPdf
                                    ? null
                                    : () async {
                                      final filtered =
                                          cars
                                              .where((c) => c['id'] != null)
                                              .toList();
                                      await generateAvailableCarsPDF(filtered);
                                    },
                            backgroundColor:
                                _isGeneratingPdf ? Colors.grey : Colors.red,
                            mini: true,
                            child:
                                _isGeneratingPdf
                                    ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                    : const Icon(
                                      Icons.picture_as_pdf,
                                      color: Colors.white,
                                    ),
                          ),
                          const SizedBox(width: 10),
                          FloatingActionButton(
                            heroTag: 'save_button',
                            onPressed: isSaving ? null : _saveData,
                            backgroundColor:
                                isSaving ? Colors.grey : Colors.green,
                            mini: true,
                            child:
                                isSaving
                                    ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                    : const Icon(
                                      Icons.save,
                                      color: Colors.white,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
}
