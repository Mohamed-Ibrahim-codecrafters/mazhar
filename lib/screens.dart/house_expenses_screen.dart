// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:su_hesapey25/drawer_menu.dart';

// // // class HouseExpensesScreen extends StatefulWidget {
// // //   const HouseExpensesScreen({super.key});

// // //   @override
// // //   _HouseExpensesScreenState createState() => _HouseExpensesScreenState();
// // // }

// // // class _HouseExpensesScreenState extends State<HouseExpensesScreen> {
// // //   final List<Map<String, dynamic>> expenses = [];
// // //   String searchQuery = '';
// // //   int serialNumber = 1;
// // //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadExpenses();
// // //   }

// // //   Future<void> _loadExpenses() async {
// // //     try {
// // //       final querySnapshot =
// // //           await _firestore
// // //               .collection('house_expenses')
// // //               .orderBy('المسلسل', descending: false)
// // //               .get();

// // //       setState(() {
// // //         expenses.clear();
// // //         for (var doc in querySnapshot.docs) {
// // //           expenses.add(doc.data());
// // //         }
// // //         if (expenses.isNotEmpty) {
// // //           serialNumber = expenses.last['المسلسل'] + 1;
// // //         }
// // //       });
// // //     } catch (e) {
// // //       print('Error loading expenses: $e');
// // //     }
// // //   }

// // //   void _showSuccessDialog() {
// // //     showDialog(
// // //       context: context,
// // //       barrierDismissible: false,
// // //       builder:
// // //           (context) => AlertDialog(
// // //             backgroundColor: Colors.transparent,
// // //             elevation: 0,
// // //             content: Container(
// // //               padding: EdgeInsets.all(20),
// // //               decoration: BoxDecoration(
// // //                 color: Colors.white,
// // //                 borderRadius: BorderRadius.circular(20),
// // //               ),
// // //               child: Column(
// // //                 mainAxisSize: MainAxisSize.min,
// // //                 children: [
// // //                   Icon(Icons.check_circle, color: Colors.green, size: 80),
// // //                   SizedBox(height: 20),
// // //                   Text(
// // //                     'تم الحفظ بنجاح ☺',
// // //                     style: TextStyle(
// // //                       fontSize: 24,
// // //                       fontWeight: FontWeight.bold,
// // //                       color: Colors.green,
// // //                     ),
// // //                     textAlign: TextAlign.center,
// // //                   ),
// // //                   SizedBox(height: 20),
// // //                   ElevatedButton(
// // //                     style: ElevatedButton.styleFrom(
// // //                       backgroundColor: Colors.green,
// // //                       padding: EdgeInsets.symmetric(
// // //                         horizontal: 30,
// // //                         vertical: 12,
// // //                       ),
// // //                     ),
// // //                     onPressed: () => Navigator.pop(context),
// // //                     child: Text('حسناً', style: TextStyle(fontSize: 18)),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //           ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     Map<String, double> yearlyTotals = {};
// // //     double totalExpenses = 0;

// // //     for (var expense in expenses) {
// // //       String year = '${expense['السنة']}';
// // //       yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
// // //       totalExpenses += expense['المبلغ'];
// // //     }

// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         centerTitle: true,
// // //         title: Text(
// // //           'مصروفات البيت',
// // //           style: TextStyle(
// // //             color: Colors.white,
// // //             fontWeight: FontWeight.bold,
// // //             fontSize: 30,
// // //           ),
// // //         ),
// // //         backgroundColor: Colors.blue.shade800,
// // //         iconTheme: IconThemeData(color: Colors.white),

// // //         leading: BackButton(color: Colors.white),
// // //       ),
// // //       drawer: DrawerMenu(),
// // //       body: Padding(
// // //         padding: EdgeInsets.all(12.0),
// // //         child: Column(
// // //           crossAxisAlignment: CrossAxisAlignment.start,
// // //           children: [
// // //             // _buildTitle('الإجماليات', Icons.bar_chart),
// // //             _buildSummaryCard('إجمالي المصروفات الكلية', totalExpenses),

// // //             SizedBox(height: 10),
// // //             _buildSearchField(),
// // //             SizedBox(height: 10),

// // //             _buildTitle('المصاريف الشهرية', Icons.list),
// // //             SizedBox(height: 10),

// // //             // جدول المصروفات
// // //             Expanded(
// // //               child: SingleChildScrollView(
// // //                 scrollDirection: Axis.vertical,
// // //                 child: SingleChildScrollView(
// // //                   scrollDirection: Axis.horizontal,
// // //                   child: _buildExpensesTable(),
// // //                 ),
// // //               ),
// // //             ),

// // //             SizedBox(height: 10),

// // //             // قسم الإجماليات السنوية مع إمكانية التمرير
// // //             Container(
// // //               height: 200,
// // //               child: SingleChildScrollView(
// // //                 child: Column(
// // //                   children: [
// // //                     _buildSummaryTable(
// // //                       'إجمالي المصروفات السنوية',
// // //                       yearlyTotals,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),

// // //       floatingActionButton: Row(
// // //         mainAxisAlignment: MainAxisAlignment.end,
// // //         children: [
// // //           FloatingActionButton(
// // //             heroTag: 'save_button',
// // //             backgroundColor: Colors.green,
// // //             onPressed: _saveAllExpenses,
// // //             tooltip: 'حفظ المصروفات',
// // //             child: Icon(Icons.save, color: Colors.white),
// // //           ),
// // //           SizedBox(width: 10),
// // //           FloatingActionButton(
// // //             heroTag: 'add_button',
// // //             backgroundColor: Colors.blue.shade800,
// // //             onPressed: _addNewExpense,
// // //             tooltip: 'إضافة مصروف جديد',
// // //             child: Icon(Icons.add, color: Colors.white),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _saveAllExpenses() async {
// // //     try {
// // //       // حذف كل المستندات القديمة أولاً
// // //       final batch = _firestore.batch();
// // //       final oldExpenses = await _firestore.collection('house_expenses').get();
// // //       for (var doc in oldExpenses.docs) {
// // //         batch.delete(doc.reference);
// // //       }
// // //       await batch.commit();

// // //       // إضافة المصروفات الجديدة
// // //       for (var expense in expenses) {
// // //         await _firestore.collection('house_expenses').add(expense);
// // //       }

// // //       // إظهار الرسالة الكبيرة
// // //       _showSuccessDialog();

// // //       // يمكنك إزالة السناك بار القديم أو تركه كإشعار إضافي
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('تم حفظ جميع المصروفات بنجاح')));
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
// // //     }
// // //   }

// // //   Widget _buildExpensesTable() {
// // //     List<Map<String, dynamic>> filteredExpenses =
// // //         searchQuery.isEmpty
// // //             ? expenses
// // //             : expenses
// // //                 .where(
// // //                   (expense) =>
// // //                       expense['السنة'].toString().contains(searchQuery),
// // //                 )
// // //                 .toList();

// // //     return filteredExpenses.isEmpty
// // //         ? Container(
// // //           width: MediaQuery.of(context).size.width,
// // //           height: 100,
// // //           child: Center(
// // //             child: Text(
// // //               'لا توجد مصروفات مضافة',
// // //               style: TextStyle(fontSize: 16),
// // //             ),
// // //           ),
// // //         )
// // //         : Card(
// // //           elevation: 4,
// // //           shape: RoundedRectangleBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //           ),
// // //           child: Padding(
// // //             padding: const EdgeInsets.all(10.0),
// // //             child: SingleChildScrollView(
// // //               scrollDirection: Axis.horizontal,
// // //               child: Container(
// // //                 width: MediaQuery.of(context).size.width * 0.95,
// // //                 child: DataTable(
// // //                   border: TableBorder.all(color: Colors.grey, width: 1.5),
// // //                   headingRowColor: MaterialStateColor.resolveWith(
// // //                     (states) => Colors.blue.shade100,
// // //                   ),
// // //                   columns: [
// // //                     DataColumn(
// // //                       label: Expanded(
// // //                         child: Center(
// // //                           child: Text(
// // //                             'م',
// // //                             style: TextStyle(
// // //                               fontSize: 18,
// // //                               color: Colors.black,
// // //                               fontWeight: FontWeight.bold,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     DataColumn(
// // //                       label: Expanded(
// // //                         child: Center(
// // //                           child: Text(
// // //                             'الشهر',
// // //                             style: TextStyle(
// // //                               fontSize: 18,
// // //                               color: Colors.black,
// // //                               fontWeight: FontWeight.bold,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     DataColumn(
// // //                       label: Expanded(
// // //                         child: Center(
// // //                           child: Text(
// // //                             'العام',
// // //                             style: TextStyle(
// // //                               fontSize: 18,
// // //                               color: Colors.black,
// // //                               fontWeight: FontWeight.bold,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     DataColumn(
// // //                       label: Expanded(
// // //                         child: Center(
// // //                           child: Text(
// // //                             'المبلغ',
// // //                             style: TextStyle(
// // //                               fontSize: 18,
// // //                               color: Colors.black,
// // //                               fontWeight: FontWeight.bold,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     DataColumn(
// // //                       label: Expanded(
// // //                         child: Center(
// // //                           child: Text(
// // //                             'ملاحظات',
// // //                             style: TextStyle(
// // //                               fontSize: 18,
// // //                               color: Colors.black,
// // //                               fontWeight: FontWeight.bold,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                   rows:
// // //                       filteredExpenses.map((expense) {
// // //                         return DataRow(
// // //                           cells: [
// // //                             DataCell(
// // //                               Center(
// // //                                 child: Text(
// // //                                   expense['المسلسل'].toString(),
// // //                                   style: TextStyle(
// // //                                     fontSize: 18,
// // //                                     color: Colors.black,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                             DataCell(
// // //                               Center(
// // //                                 child: Text(
// // //                                   expense['الشهر'].toString(),
// // //                                   style: TextStyle(
// // //                                     fontSize: 18,
// // //                                     color: Colors.black,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                             DataCell(
// // //                               Center(
// // //                                 child: Text(
// // //                                   expense['السنة'].toString(),
// // //                                   style: TextStyle(
// // //                                     fontSize: 18,
// // //                                     color: Colors.black,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                             DataCell(
// // //                               Center(
// // //                                 child: Text(
// // //                                   '${expense['المبلغ'].toStringAsFixed(2)}',
// // //                                   style: TextStyle(
// // //                                     fontSize: 18,
// // //                                     color: Colors.black,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                             DataCell(
// // //                               Center(
// // //                                 child: Text(
// // //                                   expense['ملاحظات']?.toString() ?? '-',
// // //                                   style: TextStyle(
// // //                                     fontSize: 20,
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color:
// // //                                         expense['ملاحظات']
// // //                                                     ?.toString()
// // //                                                     .isNotEmpty ==
// // //                                                 true
// // //                                             ? Colors.blue.shade900
// // //                                             : Colors.grey,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         );
// // //                       }).toList(),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         );
// // //   }

// // //   void _addNewExpense() {
// // //     int selectedMonth = DateTime.now().month;
// // //     TextEditingController yearController = TextEditingController(
// // //       text: DateTime.now().year.toString(),
// // //     );
// // //     TextEditingController amountController = TextEditingController();
// // //     TextEditingController notesController = TextEditingController();
// // //     String? yearError;

// // //     showDialog(
// // //       context: context,
// // //       builder: (context) {
// // //         return StatefulBuilder(
// // //           builder: (dialogContext, dialogSetState) {
// // //             return AlertDialog(
// // //               title: Text('إضافة مصروف جديد'),
// // //               content: SingleChildScrollView(
// // //                 child: Column(
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     DropdownButtonFormField<int>(
// // //                       value: selectedMonth,
// // //                       items: List.generate(12, (index) {
// // //                         return DropdownMenuItem(
// // //                           value: index + 1,
// // //                           child: Text('${index + 1}'),
// // //                         );
// // //                       }),
// // //                       onChanged: (value) {
// // //                         if (value != null) selectedMonth = value;
// // //                       },
// // //                       decoration: InputDecoration(
// // //                         labelText: 'اختر الشهر (رقم)',
// // //                       ),
// // //                     ),

// // //                     SizedBox(height: 10),

// // //                     TextField(
// // //                       controller: yearController,
// // //                       decoration: InputDecoration(
// // //                         labelText: 'السنة',
// // //                         errorText: yearError,
// // //                         border: OutlineInputBorder(
// // //                           borderRadius: BorderRadius.circular(10),
// // //                         ),
// // //                       ),
// // //                       keyboardType: TextInputType.number,
// // //                       onChanged: (value) {
// // //                         if (value.isNotEmpty) {
// // //                           dialogSetState(() => yearError = null);
// // //                         }
// // //                       },
// // //                     ),

// // //                     SizedBox(height: 10),

// // //                     TextField(
// // //                       controller: amountController,
// // //                       decoration: InputDecoration(
// // //                         labelText: 'المبلغ',
// // //                         border: OutlineInputBorder(
// // //                           borderRadius: BorderRadius.circular(10),
// // //                         ),
// // //                       ),
// // //                       keyboardType: TextInputType.numberWithOptions(
// // //                         decimal: true,
// // //                       ),
// // //                     ),

// // //                     SizedBox(height: 10),

// // //                     TextField(
// // //                       controller: notesController,
// // //                       decoration: InputDecoration(
// // //                         labelText: 'ملاحظات (اختياري)',
// // //                         border: OutlineInputBorder(
// // //                           borderRadius: BorderRadius.circular(10),
// // //                         ),
// // //                       ),
// // //                       maxLines: 2,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               actions: [
// // //                 TextButton(
// // //                   onPressed: () => Navigator.pop(dialogContext),
// // //                   child: Text('إلغاء'),
// // //                 ),
// // //                 ElevatedButton(
// // //                   onPressed: () {
// // //                     if (yearController.text.isEmpty) {
// // //                       dialogSetState(() => yearError = 'يجب إدخال السنة');
// // //                       return;
// // //                     }

// // //                     final year = int.tryParse(yearController.text);
// // //                     if (year == null) {
// // //                       dialogSetState(() => yearError = 'يجب إدخال رقم صحيح');
// // //                       return;
// // //                     }

// // //                     if (year < 1400 || year > 2200) {
// // //                       dialogSetState(
// // //                         () => yearError = 'السنة يجب أن تكون بين 1400 و2200',
// // //                       );
// // //                       return;
// // //                     }

// // //                     if (amountController.text.isEmpty) {
// // //                       return;
// // //                     }

// // //                     final newExpense = {
// // //                       'المسلسل': serialNumber++,
// // //                       'الشهر': selectedMonth,
// // //                       'السنة': year,
// // //                       'المبلغ': double.parse(amountController.text),
// // //                       'ملاحظات': notesController.text,
// // //                       'timestamp': FieldValue.serverTimestamp(),
// // //                     };

// // //                     Navigator.pop(dialogContext);

// // //                     if (mounted) {
// // //                       setState(() {
// // //                         expenses.add(newExpense);
// // //                         searchQuery = '';
// // //                       });
// // //                     }

// // //                     ScaffoldMessenger.of(context).showSnackBar(
// // //                       SnackBar(content: Text('تمت إضافة المصروف بنجاح')),
// // //                     );
// // //                   },
// // //                   child: Text('إضافة'),
// // //                 ),
// // //               ],
// // //             );
// // //           },
// // //         );
// // //       },
// // //     );
// // //   }

// // //   Widget _buildTitle(String title, IconData icon) {
// // //     return Row(
// // //       mainAxisAlignment: MainAxisAlignment.center,
// // //       children: [
// // //         Icon(icon, color: Colors.blue.shade800),
// // //         SizedBox(width: 8),
// // //         Expanded(
// // //           child: Center(
// // //             child: Text(
// // //               title,
// // //               style: TextStyle(
// // //                 fontSize: 30,
// // //                 fontWeight: FontWeight.w900,
// // //                 color: Colors.purple.shade900,
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _buildSearchField() {
// // //     return TextField(
// // //       decoration: InputDecoration(
// // //         hintText: 'ابحث عن المصروفات باستخدام العام فقط',
// // //         hintStyle: TextStyle(
// // //           fontSize: 22,
// // //           color: Colors.black87,
// // //           fontWeight: FontWeight.bold,
// // //         ),
// // //         prefixIcon: Icon(Icons.search),
// // //         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
// // //       ),
// // //       keyboardType: TextInputType.number,
// // //       onChanged: (value) {
// // //         setState(() {
// // //           searchQuery = value;
// // //         });
// // //       },
// // //     );
// // //   }

// // //   Widget _buildSummaryCard(String title, double amount) {
// // //     return Card(
// // //       elevation: 3,
// // //       color: Colors.yellow.shade50,
// // //       child: ListTile(
// // //         leading: Icon(Icons.attach_money, color: Colors.red.shade700),
// // //         title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
// // //         trailing: Text(
// // //           '${amount.toStringAsFixed(2)} ريال',
// // //           style: TextStyle(
// // //             fontSize: 22,
// // //             fontWeight: FontWeight.bold,

// // //             color: Colors.red.shade700,
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildSummaryTable(String title, Map<String, double> data) {
// // //     return Card(
// // //       elevation: 4,
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(10.0),
// // //         child: SingleChildScrollView(
// // //           scrollDirection: Axis.horizontal,
// // //           child: Container(
// // //             width: MediaQuery.of(context).size.width * 0.90,
// // //             child: DataTable(
// // //               border: TableBorder.all(color: Colors.grey, width: 1.5),
// // //               headingRowColor: MaterialStateColor.resolveWith(
// // //                 (states) => Colors.red.shade100,
// // //               ),
// // //               columns: [
// // //                 DataColumn(
// // //                   label: Expanded(
// // //                     child: Center(
// // //                       child: Text(
// // //                         'العام',
// // //                         style: TextStyle(
// // //                           fontSize: 18,
// // //                           color: Colors.black,
// // //                           fontWeight: FontWeight.bold,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 DataColumn(
// // //                   label: Expanded(
// // //                     child: Center(
// // //                       child: Text(
// // //                         'إجمالي المصروفات',
// // //                         style: TextStyle(
// // //                           fontSize: 18,
// // //                           color: Colors.black,
// // //                           fontWeight: FontWeight.bold,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ],
// // //               rows:
// // //                   data.entries.map((entry) {
// // //                     return DataRow(
// // //                       cells: [
// // //                         DataCell(
// // //                           Center(
// // //                             child: Text(
// // //                               entry.key,
// // //                               style: TextStyle(
// // //                                 fontSize: 18,
// // //                                 color: Colors.black,
// // //                                 fontWeight: FontWeight.bold,
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ),
// // //                         DataCell(
// // //                           Center(
// // //                             child: Text(
// // //                               '${entry.value.toStringAsFixed(2)} ريال',
// // //                               style: TextStyle(
// // //                                 fontSize: 18,
// // //                                 color: Colors.black,
// // //                                 fontWeight: FontWeight.bold,
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     );
// // //                   }).toList(),
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:flutter/services.dart';
// // import 'package:su_hesapey25/drawer_menu.dart';

// // class HouseExpensesScreen extends StatefulWidget {
// //   const HouseExpensesScreen({super.key});

// //   @override
// //   _HouseExpensesScreenState createState() => _HouseExpensesScreenState();
// // }

// // class _HouseExpensesScreenState extends State<HouseExpensesScreen> {
// //   final List<Map<String, dynamic>> expenses = [];
// //   String searchQuery = '';
// //   int serialNumber = 1;
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadExpenses();
// //     _loadArabicFont();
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

// //   Future<void> generateHouseExpensesPDF() async {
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
// //         theme: pdfLib.ThemeData.withFont(
// //           base: _arabicFont!,
// //           bold: _arabicFont!,
// //         ),
// //       );

// //       // حساب الإجماليات
// //       Map<String, double> yearlyTotals = {};
// //       double totalExpenses = 0;
// //       for (var expense in expenses) {
// //         String year = '${expense['السنة']}';
// //         yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
// //         totalExpenses += expense['المبلغ'];
// //       }

// //       // إضافة الصفحة الرئيسية
// //       pdf.addPage(
// //         pdfLib.MultiPage(
// //           pageFormat: PdfPageFormat.a4,
// //           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
// //           build:
// //               (context) => [
// //                 pdfLib.Directionality(
// //                   textDirection: pdfLib.TextDirection.rtl,
// //                   child: pdfLib.Column(
// //                     crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
// //                     children: [
// //                       pdfLib.Header(
// //                         level: 0,
// //                         child: pdfLib.Text(
// //                           'تقرير مصروفات البيت',
// //                           style: pdfLib.TextStyle(
// //                             fontSize: 24,
// //                             fontWeight: pdfLib.FontWeight.bold,
// //                             font: _arabicFont,
// //                           ),
// //                           textAlign: pdfLib.TextAlign.center,
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 20),

// //                       // إجمالي المصروفات الكلية
// //                       pdfLib.Container(
// //                         decoration: pdfLib.BoxDecoration(
// //                           border: pdfLib.Border.all(color: PdfColors.blue),
// //                           borderRadius: pdfLib.BorderRadius.circular(5),
// //                         ),
// //                         padding: const pdfLib.EdgeInsets.all(10),
// //                         child: pdfLib.Row(
// //                           mainAxisAlignment:
// //                               pdfLib.MainAxisAlignment.spaceBetween,
// //                           children: [
// //                             pdfLib.Text(
// //                               'إجمالي المصروفات الكلية',
// //                               style: pdfLib.TextStyle(
// //                                 fontWeight: pdfLib.FontWeight.bold,
// //                                 fontSize: 16,
// //                                 font: _arabicFont,
// //                               ),
// //                             ),
// //                             pdfLib.Text(
// //                               '${totalExpenses.toStringAsFixed(2)} ريال',
// //                               style: pdfLib.TextStyle(
// //                                 fontSize: 16,
// //                                 color: PdfColors.red,
// //                                 font: _arabicFont,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                       pdfLib.SizedBox(height: 30),

// //                       // جدول مصاريف الأعوام
// //                       pdfLib.Header(
// //                         level: 1,
// //                         child: pdfLib.Text(
// //                           'الإجماليات السنوية',
// //                           style: pdfLib.TextStyle(font: _arabicFont),
// //                         ),
// //                       ),
// //                       _buildYearlySummaryTable(yearlyTotals),
// //                       pdfLib.SizedBox(height: 30),

// //                       // جدول المصاريف الشهرية
// //                       pdfLib.Header(
// //                         level: 1,
// //                         child: pdfLib.Text(
// //                           'المصاريف الشهرية',
// //                           style: pdfLib.TextStyle(font: _arabicFont),
// //                         ),
// //                       ),
// //                       _buildMonthlyExpensesTable(),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //         ),
// //       );

// //       await Printing.layoutPdf(
// //         onLayout: (PdfPageFormat format) async => pdf.save(),
// //         name: 'تقرير_مصروفات_البيت_${DateTime.now().millisecondsSinceEpoch}',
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

// //   pdfLib.Widget _buildYearlySummaryTable(Map<String, double> yearlyTotals) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(3),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('العام'),
// //               _buildPdfHeaderCell('الإجمالي'),
// //             ],
// //           ),
// //           ...yearlyTotals.entries
// //               .map(
// //                 (entry) => pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(entry.key),
// //                     _buildPdfDataCell('${entry.value.toStringAsFixed(2)} ريال'),
// //                   ],
// //                 ),
// //               )
// //               .toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildMonthlyExpensesTable() {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.blue),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(0.8), // المسلسل
// //           1: pdfLib.FlexColumnWidth(1.2), // الشهر
// //           2: pdfLib.FlexColumnWidth(1.2), // السنة
// //           3: pdfLib.FlexColumnWidth(1.5), // المبلغ
// //           4: pdfLib.FlexColumnWidth(2.0), // الملاحظات
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
// //             children: [
// //               _buildPdfHeaderCell('م'),
// //               _buildPdfHeaderCell('الشهر'),
// //               _buildPdfHeaderCell('العام'),
// //               _buildPdfHeaderCell('المبلغ'),
// //               _buildPdfHeaderCell('ملاحظات'),
// //             ],
// //           ),
// //           ...expenses
// //               .map(
// //                 (expense) => pdfLib.TableRow(
// //                   children: [
// //                     _buildPdfDataCell(expense['المسلسل'].toString()),
// //                     _buildPdfDataCell(expense['الشهر'].toString()),
// //                     _buildPdfDataCell(expense['السنة'].toString()),
// //                     _buildPdfDataCell(
// //                       '${expense['المبلغ'].toStringAsFixed(2)} ريال',
// //                     ),
// //                     _buildPdfDataCell(expense['ملاحظات']?.toString() ?? '-'),
// //                   ],
// //                 ),
// //               )
// //               .toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfHeaderCell(String text) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(5),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           fontSize: 12,
// //           font: _arabicFont,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   pdfLib.Widget _buildPdfDataCell(String text) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(5),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(fontSize: 10, font: _arabicFont),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   Future<void> _loadExpenses() async {
// //     try {
// //       final querySnapshot =
// //           await _firestore
// //               .collection('house_expenses')
// //               .orderBy('المسلسل', descending: false)
// //               .get();

// //       setState(() {
// //         expenses.clear();
// //         for (var doc in querySnapshot.docs) {
// //           expenses.add(doc.data());
// //         }
// //         if (expenses.isNotEmpty) {
// //           serialNumber = expenses.last['المسلسل'] + 1;
// //         }
// //       });
// //     } catch (e) {
// //       print('Error loading expenses: $e');
// //     }
// //   }

// //   void _showSuccessDialog() {
// //     showDialog(
// //       context: context,
// //       barrierDismissible: false,
// //       builder:
// //           (context) => AlertDialog(
// //             backgroundColor: Colors.transparent,
// //             elevation: 0,
// //             content: Container(
// //               padding: EdgeInsets.all(20),
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(20),
// //               ),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(Icons.check_circle, color: Colors.green, size: 80),
// //                   SizedBox(height: 20),
// //                   Text(
// //                     'تم الحفظ بنجاح ☺',
// //                     style: TextStyle(
// //                       fontSize: 24,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.green,
// //                     ),
// //                     textAlign: TextAlign.center,
// //                   ),
// //                   SizedBox(height: 20),
// //                   ElevatedButton(
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Colors.green,
// //                       padding: EdgeInsets.symmetric(
// //                         horizontal: 30,
// //                         vertical: 12,
// //                       ),
// //                     ),
// //                     onPressed: () => Navigator.pop(context),
// //                     child: Text('حسناً', style: TextStyle(fontSize: 18)),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //     );
// //   }

// //   Future<void> _saveAllExpenses() async {
// //     try {
// //       // حذف كل المستندات القديمة أولاً
// //       final batch = _firestore.batch();
// //       final oldExpenses = await _firestore.collection('house_expenses').get();
// //       for (var doc in oldExpenses.docs) {
// //         batch.delete(doc.reference);
// //       }
// //       await batch.commit();

// //       // إضافة المصروفات الجديدة
// //       for (var expense in expenses) {
// //         await _firestore.collection('house_expenses').add(expense);
// //       }

// //       // إظهار الرسالة الكبيرة
// //       _showSuccessDialog();

// //       // يمكنك إزالة السناك بار القديم أو تركه كإشعار إضافي
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('تم حفظ جميع المصروفات بنجاح')));
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
// //     }
// //   }

// //   void _addNewExpense() {
// //     int selectedMonth = DateTime.now().month;
// //     TextEditingController yearController = TextEditingController(
// //       text: DateTime.now().year.toString(),
// //     );
// //     TextEditingController amountController = TextEditingController();
// //     TextEditingController notesController = TextEditingController();
// //     String? yearError;

// //     showDialog(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (dialogContext, dialogSetState) {
// //             return AlertDialog(
// //               title: Text('إضافة مصروف جديد'),
// //               content: SingleChildScrollView(
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     DropdownButtonFormField<int>(
// //                       value: selectedMonth,
// //                       items: List.generate(12, (index) {
// //                         return DropdownMenuItem(
// //                           value: index + 1,
// //                           child: Text('${index + 1}'),
// //                         );
// //                       }),
// //                       onChanged: (value) {
// //                         if (value != null) selectedMonth = value;
// //                       },
// //                       decoration: InputDecoration(
// //                         labelText: 'اختر الشهر (رقم)',
// //                       ),
// //                     ),

// //                     SizedBox(height: 10),

// //                     TextField(
// //                       controller: yearController,
// //                       decoration: InputDecoration(
// //                         labelText: 'السنة',
// //                         errorText: yearError,
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                       ),
// //                       keyboardType: TextInputType.number,
// //                       onChanged: (value) {
// //                         if (value.isNotEmpty) {
// //                           dialogSetState(() => yearError = null);
// //                         }
// //                       },
// //                     ),

// //                     SizedBox(height: 10),

// //                     TextField(
// //                       controller: amountController,
// //                       decoration: InputDecoration(
// //                         labelText: 'المبلغ',
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                       ),
// //                       keyboardType: TextInputType.numberWithOptions(
// //                         decimal: true,
// //                       ),
// //                     ),

// //                     SizedBox(height: 10),

// //                     TextField(
// //                       controller: notesController,
// //                       decoration: InputDecoration(
// //                         labelText: 'ملاحظات (اختياري)',
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                       ),
// //                       maxLines: 2,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(dialogContext),
// //                   child: Text('إلغاء'),
// //                 ),
// //                 ElevatedButton(
// //                   onPressed: () {
// //                     if (yearController.text.isEmpty) {
// //                       dialogSetState(() => yearError = 'يجب إدخال السنة');
// //                       return;
// //                     }

// //                     final year = int.tryParse(yearController.text);
// //                     if (year == null) {
// //                       dialogSetState(() => yearError = 'يجب إدخال رقم صحيح');
// //                       return;
// //                     }

// //                     if (year < 1400 || year > 2200) {
// //                       dialogSetState(
// //                         () => yearError = 'السنة يجب أن تكون بين 1400 و2200',
// //                       );
// //                       return;
// //                     }

// //                     if (amountController.text.isEmpty) {
// //                       return;
// //                     }

// //                     final newExpense = {
// //                       'المسلسل': serialNumber++,
// //                       'الشهر': selectedMonth,
// //                       'السنة': year,
// //                       'المبلغ': double.parse(amountController.text),
// //                       'ملاحظات': notesController.text,
// //                       'timestamp': FieldValue.serverTimestamp(),
// //                     };

// //                     Navigator.pop(dialogContext);

// //                     if (mounted) {
// //                       setState(() {
// //                         expenses.add(newExpense);
// //                         searchQuery = '';
// //                       });
// //                     }

// //                     ScaffoldMessenger.of(context).showSnackBar(
// //                       SnackBar(content: Text('تمت إضافة المصروف بنجاح')),
// //                     );
// //                   },
// //                   child: Text('إضافة'),
// //                 ),
// //               ],
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   Widget _buildExpensesTable() {
// //     List<Map<String, dynamic>> filteredExpenses =
// //         searchQuery.isEmpty
// //             ? expenses
// //             : expenses
// //                 .where(
// //                   (expense) =>
// //                       expense['السنة'].toString().contains(searchQuery),
// //                 )
// //                 .toList();

// //     return filteredExpenses.isEmpty
// //         ? Container(
// //           width: MediaQuery.of(context).size.width,
// //           height: 100,
// //           child: Center(
// //             child: Text(
// //               'لا توجد مصروفات مضافة',
// //               style: TextStyle(fontSize: 16),
// //             ),
// //           ),
// //         )
// //         : Card(
// //           elevation: 4,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //           ),
// //           child: Padding(
// //             padding: const EdgeInsets.all(10.0),
// //             child: SingleChildScrollView(
// //               scrollDirection: Axis.horizontal,
// //               child: Container(
// //                 width: MediaQuery.of(context).size.width * 0.95,
// //                 child: DataTable(
// //                   border: TableBorder.all(color: Colors.grey, width: 1.5),
// //                   headingRowColor: MaterialStateColor.resolveWith(
// //                     (states) => Colors.blue.shade100,
// //                   ),
// //                   columns: [
// //                     DataColumn(
// //                       label: Expanded(
// //                         child: Center(
// //                           child: Text(
// //                             'م',
// //                             style: TextStyle(
// //                               fontSize: 18,
// //                               color: Colors.black,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Expanded(
// //                         child: Center(
// //                           child: Text(
// //                             'الشهر',
// //                             style: TextStyle(
// //                               fontSize: 18,
// //                               color: Colors.black,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Expanded(
// //                         child: Center(
// //                           child: Text(
// //                             'العام',
// //                             style: TextStyle(
// //                               fontSize: 18,
// //                               color: Colors.black,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Expanded(
// //                         child: Center(
// //                           child: Text(
// //                             'المبلغ',
// //                             style: TextStyle(
// //                               fontSize: 18,
// //                               color: Colors.black,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Expanded(
// //                         child: Center(
// //                           child: Text(
// //                             'ملاحظات',
// //                             style: TextStyle(
// //                               fontSize: 18,
// //                               color: Colors.black,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                   rows:
// //                       filteredExpenses.map((expense) {
// //                         return DataRow(
// //                           cells: [
// //                             DataCell(
// //                               Center(
// //                                 child: Text(
// //                                   expense['المسلسل'].toString(),
// //                                   style: TextStyle(
// //                                     fontSize: 18,
// //                                     color: Colors.black,
// //                                     fontWeight: FontWeight.bold,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Center(
// //                                 child: Text(
// //                                   expense['الشهر'].toString(),
// //                                   style: TextStyle(
// //                                     fontSize: 18,
// //                                     color: Colors.black,
// //                                     fontWeight: FontWeight.bold,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Center(
// //                                 child: Text(
// //                                   expense['السنة'].toString(),
// //                                   style: TextStyle(
// //                                     fontSize: 18,
// //                                     color: Colors.black,
// //                                     fontWeight: FontWeight.bold,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Center(
// //                                 child: Text(
// //                                   '${expense['المبلغ'].toStringAsFixed(2)}',
// //                                   style: TextStyle(
// //                                     fontSize: 18,
// //                                     color: Colors.black,
// //                                     fontWeight: FontWeight.bold,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Center(
// //                                 child: Text(
// //                                   expense['ملاحظات']?.toString() ?? '-',
// //                                   style: TextStyle(
// //                                     fontSize: 20,
// //                                     fontWeight: FontWeight.bold,
// //                                     color:
// //                                         expense['ملاحظات']
// //                                                     ?.toString()
// //                                                     .isNotEmpty ==
// //                                                 true
// //                                             ? Colors.blue.shade900
// //                                             : Colors.grey,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                           ],
// //                         );
// //                       }).toList(),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         );
// //   }

// //   Widget _buildTitle(String title, IconData icon) {
// //     return Row(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: [
// //         Icon(icon, color: Colors.blue.shade800),
// //         SizedBox(width: 8),
// //         Expanded(
// //           child: Center(
// //             child: Text(
// //               title,
// //               style: TextStyle(
// //                 fontSize: 30,
// //                 fontWeight: FontWeight.w900,
// //                 color: Colors.purple.shade900,
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildSearchField() {
// //     return TextField(
// //       decoration: InputDecoration(
// //         hintText: 'ابحث عن المصروفات باستخدام العام فقط',
// //         hintStyle: TextStyle(
// //           fontSize: 22,
// //           color: Colors.black87,
// //           fontWeight: FontWeight.bold,
// //         ),
// //         prefixIcon: Icon(Icons.search),
// //         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
// //       ),
// //       keyboardType: TextInputType.number,
// //       onChanged: (value) {
// //         setState(() {
// //           searchQuery = value;
// //         });
// //       },
// //     );
// //   }

// //   Widget _buildSummaryCard(String title, double amount) {
// //     return Card(
// //       elevation: 3,
// //       color: Colors.yellow.shade50,
// //       child: ListTile(
// //         leading: Icon(Icons.attach_money, color: Colors.red.shade700),
// //         title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
// //         trailing: Text(
// //           '${amount.toStringAsFixed(2)} ريال',
// //           style: TextStyle(
// //             fontSize: 22,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.red.shade700,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSummaryTable(String title, Map<String, double> data) {
// //     return Card(
// //       elevation: 4,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Padding(
// //         padding: const EdgeInsets.all(10.0),
// //         child: SingleChildScrollView(
// //           scrollDirection: Axis.horizontal,
// //           child: Container(
// //             width: MediaQuery.of(context).size.width * 0.90,
// //             child: DataTable(
// //               border: TableBorder.all(color: Colors.grey, width: 1.5),
// //               headingRowColor: MaterialStateColor.resolveWith(
// //                 (states) => Colors.red.shade100,
// //               ),
// //               columns: [
// //                 DataColumn(
// //                   label: Expanded(
// //                     child: Center(
// //                       child: Text(
// //                         'العام',
// //                         style: TextStyle(
// //                           fontSize: 18,
// //                           color: Colors.black,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //                 DataColumn(
// //                   label: Expanded(
// //                     child: Center(
// //                       child: Text(
// //                         'إجمالي المصروفات',
// //                         style: TextStyle(
// //                           fontSize: 18,
// //                           color: Colors.black,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //               rows:
// //                   data.entries.map((entry) {
// //                     return DataRow(
// //                       cells: [
// //                         DataCell(
// //                           Center(
// //                             child: Text(
// //                               entry.key,
// //                               style: TextStyle(
// //                                 fontSize: 18,
// //                                 color: Colors.black,
// //                                 fontWeight: FontWeight.bold,
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                         DataCell(
// //                           Center(
// //                             child: Text(
// //                               '${entry.value.toStringAsFixed(2)} ريال',
// //                               style: TextStyle(
// //                                 fontSize: 18,
// //                                 color: Colors.black,
// //                                 fontWeight: FontWeight.bold,
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   }).toList(),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     Map<String, double> yearlyTotals = {};
// //     double totalExpenses = 0;

// //     for (var expense in expenses) {
// //       String year = '${expense['السنة']}';
// //       yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
// //       totalExpenses += expense['المبلغ'];
// //     }

// //     return Scaffold(
// //       appBar: AppBar(
// //         centerTitle: true,
// //         title: Text(
// //           'مصروفات البيت',
// //           style: TextStyle(
// //             color: Colors.white,
// //             fontWeight: FontWeight.bold,
// //             fontSize: 30,
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: IconThemeData(color: Colors.white),
// //         leading: BackButton(color: Colors.white),
// //       ),
// //       drawer: DrawerMenu(),
// //       body: Padding(
// //         padding: EdgeInsets.all(12.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildSummaryCard('إجمالي المصروفات الكلية', totalExpenses),
// //             SizedBox(height: 10),
// //             _buildSearchField(),
// //             SizedBox(height: 10),
// //             _buildTitle('المصاريف الشهرية', Icons.list),
// //             SizedBox(height: 10),

// //             // جدول المصروفات
// //             Expanded(
// //               child: SingleChildScrollView(
// //                 scrollDirection: Axis.vertical,
// //                 child: SingleChildScrollView(
// //                   scrollDirection: Axis.horizontal,
// //                   child: _buildExpensesTable(),
// //                 ),
// //               ),
// //             ),

// //             SizedBox(height: 8),

// //             // قسم الإجماليات السنوية مع إمكانية التمرير
// //             Container(
// //               height: 250,
// //               child: SingleChildScrollView(
// //                 child: Column(
// //                   children: [
// //                     _buildSummaryTable(
// //                       'إجمالي المصروفات السنوية',
// //                       yearlyTotals,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),

// //       floatingActionButton: Row(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         children: [
// //           SizedBox(width: 10),
// //           FloatingActionButton(
// //             heroTag: 'pdf_button',
// //             backgroundColor: Colors.red,
// //             onPressed: generateHouseExpensesPDF,
// //             tooltip: 'انشاء ملف pdf',
// //             child: Icon(Icons.picture_as_pdf, color: Colors.white),
// //           ),
// //           SizedBox(width: 10),
// //           FloatingActionButton(
// //             heroTag: 'save_button',
// //             backgroundColor: Colors.green,
// //             onPressed: _saveAllExpenses,
// //             tooltip: 'حفظ المصروفات',
// //             child: Icon(Icons.save, color: Colors.white),
// //           ),
// //           SizedBox(width: 10),
// //           FloatingActionButton(
// //             heroTag: 'add_button',
// //             backgroundColor: Colors.blue.shade800,
// //             onPressed: _addNewExpense,
// //             tooltip: 'إضافة مصروف جديد',
// //             child: Icon(Icons.add, color: Colors.white),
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

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';
// import 'package:su_hesapey25/drawer_menu.dart';

// class HouseExpensesScreen extends StatefulWidget {
//   const HouseExpensesScreen({super.key});

//   @override
//   _HouseExpensesScreenState createState() => _HouseExpensesScreenState();
// }

// class _HouseExpensesScreenState extends State<HouseExpensesScreen> {
//   final List<Map<String, dynamic>> expenses = [];
//   String searchQuery = '';
//   int serialNumber = 1;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadExpenses();
//     _loadArabicFont();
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

//   List<Map<String, dynamic>> _getSortedExpenses() {
//     List<Map<String, dynamic>> sortedExpenses = List.from(expenses);

//     sortedExpenses.sort((a, b) {
//       int yearCompare = a['السنة'].compareTo(b['السنة']);
//       if (yearCompare != 0) return yearCompare;
//       return a['الشهر'].compareTo(b['الشهر']);
//     });

//     return sortedExpenses;
//   }

//   Future<void> generateHouseExpensesPDF() async {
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
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//       );

//       Map<String, double> yearlyTotals = {};
//       double totalExpenses = 0;
//       for (var expense in _getSortedExpenses()) {
//         String year = '${expense['السنة']}';
//         yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
//         totalExpenses += expense['المبلغ'];
//       }

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//           build:
//               (context) => [
//                 pdfLib.Directionality(
//                   textDirection: pdfLib.TextDirection.rtl,
//                   child: pdfLib.Column(
//                     crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
//                     children: [
//                       pdfLib.Header(
//                         level: 0,
//                         child: pdfLib.Text(
//                           'تقرير مصروفات البيت',
//                           style: pdfLib.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             font: _arabicFont,
//                           ),
//                           textAlign: pdfLib.TextAlign.center,
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 20),
//                       pdfLib.Container(
//                         decoration: pdfLib.BoxDecoration(
//                           border: pdfLib.Border.all(color: PdfColors.blue),
//                           borderRadius: pdfLib.BorderRadius.circular(5),
//                         ),
//                         padding: const pdfLib.EdgeInsets.all(10),
//                         child: pdfLib.Row(
//                           mainAxisAlignment:
//                               pdfLib.MainAxisAlignment.spaceBetween,
//                           children: [
//                             pdfLib.Text(
//                               'إجمالي المصروفات الكلية',
//                               style: pdfLib.TextStyle(
//                                 fontWeight: pdfLib.FontWeight.bold,
//                                 fontSize: 16,
//                                 font: _arabicFont,
//                               ),
//                             ),
//                             pdfLib.Text(
//                               '${totalExpenses.toStringAsFixed(2)} ريال',
//                               style: pdfLib.TextStyle(
//                                 fontSize: 16,
//                                 color: PdfColors.red,
//                                 font: _arabicFont,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Header(
//                         level: 1,
//                         child: pdfLib.Text(
//                           'الإجماليات السنوية',
//                           style: pdfLib.TextStyle(font: _arabicFont),
//                         ),
//                       ),
//                       _buildYearlySummaryTable(yearlyTotals),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Header(
//                         level: 1,
//                         child: pdfLib.Text(
//                           'المصاريف الشهرية',
//                           style: pdfLib.TextStyle(font: _arabicFont),
//                         ),
//                       ),
//                       _buildMonthlyExpensesTable(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'تقرير_مصروفات_البيت_${DateTime.now().millisecondsSinceEpoch}',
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

//   pdfLib.Widget _buildYearlySummaryTable(Map<String, double> yearlyTotals) {
//     var sortedEntries =
//         yearlyTotals.entries.toList()
//           ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.blue),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(2),
//           1: pdfLib.FlexColumnWidth(3),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//             children: [
//               _buildPdfHeaderCell('العام'),
//               _buildPdfHeaderCell('الإجمالي'),
//             ],
//           ),
//           ...sortedEntries
//               .map(
//                 (entry) => pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(entry.key),
//                     _buildPdfDataCell('${entry.value.toStringAsFixed(2)} ريال'),
//                   ],
//                 ),
//               )
//               .toList(),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildMonthlyExpensesTable() {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.blue),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(0.8),
//           1: pdfLib.FlexColumnWidth(1.2),
//           2: pdfLib.FlexColumnWidth(1.2),
//           3: pdfLib.FlexColumnWidth(1.5),
//           4: pdfLib.FlexColumnWidth(2.0),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//             children: [
//               _buildPdfHeaderCell('م'),
//               _buildPdfHeaderCell('الشهر'),
//               _buildPdfHeaderCell('العام'),
//               _buildPdfHeaderCell('المبلغ'),
//               _buildPdfHeaderCell('ملاحظات'),
//             ],
//           ),
//           ..._getSortedExpenses()
//               .map(
//                 (expense) => pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(expense['المسلسل'].toString()),
//                     _buildPdfDataCell(expense['الشهر'].toString()),
//                     _buildPdfDataCell(expense['السنة'].toString()),
//                     _buildPdfDataCell(
//                       '${expense['المبلغ'].toStringAsFixed(2)} ريال',
//                     ),
//                     _buildPdfDataCell(expense['ملاحظات']?.toString() ?? '-'),
//                   ],
//                 ),
//               )
//               .toList(),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(5),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 12,
//           font: _arabicFont,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(5),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(fontSize: 10, font: _arabicFont),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   Future<void> _loadExpenses() async {
//     try {
//       final querySnapshot = await _firestore.collection('house_expenses').get();

//       setState(() {
//         expenses.clear();
//         for (var doc in querySnapshot.docs) {
//           expenses.add(doc.data());
//         }
//         if (expenses.isNotEmpty) {
//           serialNumber =
//               expenses
//                   .map((e) => e['المسلسل'] as int)
//                   .reduce((a, b) => a > b ? a : b) +
//               1;
//         }
//       });
//     } catch (e) {
//       print('Error loading expenses: $e');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في جلب البيانات: $e')));
//     }
//   }

//   void _showSuccessDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder:
//           (context) => AlertDialog(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             content: Container(
//               padding: EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.check_circle, color: Colors.green, size: 80),
//                   SizedBox(height: 20),
//                   Text(
//                     'تم الحفظ بنجاح ☺',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.green,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   SizedBox(height: 20),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 30,
//                         vertical: 12,
//                       ),
//                     ),
//                     onPressed: () => Navigator.pop(context),
//                     child: Text('حسناً', style: TextStyle(fontSize: 18)),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//     );
//   }

//   Future<void> _saveAllExpenses() async {
//     try {
//       final batch = _firestore.batch();
//       final oldExpenses = await _firestore.collection('house_expenses').get();
//       for (var doc in oldExpenses.docs) {
//         batch.delete(doc.reference);
//       }
//       await batch.commit();

//       for (var expense in expenses) {
//         await _firestore.collection('house_expenses').add(expense);
//       }

//       _showSuccessDialog();
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('تم حفظ جميع المصروفات بنجاح')));
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
//     }
//   }

//   void _addNewExpense() {
//     int selectedMonth = DateTime.now().month;
//     TextEditingController yearController = TextEditingController(
//       text: DateTime.now().year.toString(),
//     );
//     TextEditingController amountController = TextEditingController();
//     TextEditingController notesController = TextEditingController();
//     String? yearError;

//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (dialogContext, dialogSetState) {
//             return AlertDialog(
//               title: Text('إضافة مصروف جديد'),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     DropdownButtonFormField<int>(
//                       value: selectedMonth,
//                       items: List.generate(12, (index) {
//                         return DropdownMenuItem(
//                           value: index + 1,
//                           child: Text('${index + 1}'),
//                         );
//                       }),
//                       onChanged: (value) {
//                         if (value != null) selectedMonth = value;
//                       },
//                       decoration: InputDecoration(
//                         labelText: 'اختر الشهر (رقم)',
//                       ),
//                     ),
//                     SizedBox(height: 10),
//                     TextField(
//                       controller: yearController,
//                       decoration: InputDecoration(
//                         labelText: 'السنة',
//                         errorText: yearError,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       keyboardType: TextInputType.number,
//                       onChanged: (value) {
//                         if (value.isNotEmpty) {
//                           dialogSetState(() => yearError = null);
//                         }
//                       },
//                     ),
//                     SizedBox(height: 10),
//                     TextField(
//                       controller: amountController,
//                       decoration: InputDecoration(
//                         labelText: 'المبلغ',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       keyboardType: TextInputType.numberWithOptions(
//                         decimal: true,
//                       ),
//                     ),
//                     SizedBox(height: 10),
//                     TextField(
//                       controller: notesController,
//                       decoration: InputDecoration(
//                         labelText: 'ملاحظات (اختياري)',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       maxLines: 2,
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext),
//                   child: Text('إلغاء'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     if (yearController.text.isEmpty) {
//                       dialogSetState(() => yearError = 'يجب إدخال السنة');
//                       return;
//                     }

//                     final year = int.tryParse(yearController.text);
//                     if (year == null) {
//                       dialogSetState(() => yearError = 'يجب إدخال رقم صحيح');
//                       return;
//                     }

//                     if (year < 1400 || year > 2200) {
//                       dialogSetState(
//                         () => yearError = 'السنة يجب أن تكون بين 1400 و2200',
//                       );
//                       return;
//                     }

//                     if (amountController.text.isEmpty) {
//                       return;
//                     }

//                     final newExpense = {
//                       'المسلسل': serialNumber++,
//                       'الشهر': selectedMonth,
//                       'السنة': year,
//                       'المبلغ': double.parse(amountController.text),
//                       'ملاحظات': notesController.text,
//                       'timestamp': FieldValue.serverTimestamp(),
//                     };

//                     Navigator.pop(dialogContext);

//                     if (mounted) {
//                       setState(() {
//                         expenses.add(newExpense);
//                         searchQuery = '';
//                       });
//                     }

//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('تمت إضافة المصروف بنجاح')),
//                     );
//                   },
//                   child: Text('إضافة'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildExpensesTable() {
//     List<Map<String, dynamic>> displayedExpenses = _getSortedExpenses();

//     if (searchQuery.isNotEmpty) {
//       displayedExpenses =
//           displayedExpenses
//               .where(
//                 (expense) => expense['السنة'].toString().contains(searchQuery),
//               )
//               .toList();
//     }

//     return displayedExpenses.isEmpty
//         ? Container(
//           width: MediaQuery.of(context).size.width,
//           height: 100,
//           child: Center(
//             child: Text(
//               'لا توجد مصروفات مضافة',
//               style: TextStyle(fontSize: 16),
//             ),
//           ),
//         )
//         : Card(
//           elevation: 4,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(10.0),
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Container(
//                 width: MediaQuery.of(context).size.width * 0.95,
//                 child: DataTable(
//                   border: TableBorder.all(color: Colors.grey, width: 1.5),
//                   headingRowColor: MaterialStateColor.resolveWith(
//                     (states) => Colors.blue.shade100,
//                   ),
//                   columns: [
//                     DataColumn(
//                       label: Expanded(
//                         child: Center(
//                           child: Text(
//                             'م',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Expanded(
//                         child: Center(
//                           child: Text(
//                             'الشهر',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Expanded(
//                         child: Center(
//                           child: Text(
//                             'العام',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Expanded(
//                         child: Center(
//                           child: Text(
//                             'المبلغ',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     DataColumn(
//                       label: Expanded(
//                         child: Center(
//                           child: Text(
//                             'ملاحظات',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                   rows:
//                       displayedExpenses.map((expense) {
//                         return DataRow(
//                           cells: [
//                             DataCell(
//                               Center(
//                                 child: Text(
//                                   expense['المسلسل'].toString(),
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     color: Colors.black,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             DataCell(
//                               Center(
//                                 child: Text(
//                                   expense['الشهر'].toString(),
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     color: Colors.black,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             DataCell(
//                               Center(
//                                 child: Text(
//                                   expense['السنة'].toString(),
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     color: Colors.black,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             DataCell(
//                               Center(
//                                 child: Text(
//                                   formatNumber(expense['المبلغ']),
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     color: Colors.black,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),

//                             DataCell(
//                               Center(
//                                 child: Text(
//                                   expense['ملاحظات']?.toString() ?? '-',
//                                   style: TextStyle(
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.bold,
//                                     color:
//                                         expense['ملاحظات']
//                                                     ?.toString()
//                                                     .isNotEmpty ==
//                                                 true
//                                             ? Colors.blue.shade900
//                                             : Colors.grey,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         );
//                       }).toList(),
//                 ),
//               ),
//             ),
//           ),
//         );
//   }

//   Widget _buildTitle(String title, IconData icon) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Icon(icon, color: Colors.blue.shade800),
//         SizedBox(width: 8),
//         Expanded(
//           child: Center(
//             child: Text(
//               title,
//               style: TextStyle(
//                 fontSize: 30,
//                 fontWeight: FontWeight.w900,
//                 color: Colors.purple.shade900,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSearchField() {
//     return TextField(
//       decoration: InputDecoration(
//         hintText: 'ابحث عن المصروفات باستخدام العام فقط',
//         hintStyle: TextStyle(
//           fontSize: 22,
//           color: Colors.black87,
//           fontWeight: FontWeight.bold,
//         ),
//         prefixIcon: Icon(Icons.search),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//       keyboardType: TextInputType.number,
//       onChanged: (value) {
//         setState(() {
//           searchQuery = value;
//         });
//       },
//     );
//   }

//   Widget _buildSummaryCard(String title, double amount) {
//     return Card(
//       elevation: 3,
//       color: Colors.yellow.shade50,
//       child: ListTile(
//         leading: Icon(Icons.attach_money, color: Colors.red.shade700),
//         title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
//         trailing: Text(
//           '${formatNumber(amount)} ريال',
//           style: TextStyle(
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//             color: Colors.red.shade700,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryTable(String title, Map<String, double> data) {
//     var sortedEntries =
//         data.entries.toList()
//           ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: Container(
//             width: MediaQuery.of(context).size.width * 0.90,
//             child: DataTable(
//               border: TableBorder.all(color: Colors.grey, width: 1.5),
//               headingRowColor: MaterialStateColor.resolveWith(
//                 (states) => Colors.red.shade100,
//               ),
//               columns: [
//                 DataColumn(
//                   label: Expanded(
//                     child: Center(
//                       child: Text(
//                         'العام',
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: Colors.black,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 DataColumn(
//                   label: Expanded(
//                     child: Center(
//                       child: Text(
//                         'إجمالي المصروفات',
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: Colors.black,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//               rows:
//                   sortedEntries.map((entry) {
//                     return DataRow(
//                       cells: [
//                         DataCell(
//                           Center(
//                             child: Text(
//                               entry.key,
//                               style: TextStyle(
//                                 fontSize: 18,
//                                 color: Colors.black,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           Center(
//                             child: Text(
//                               '${formatNumber(entry.value)} ريال',
//                               style: TextStyle(
//                                 fontSize: 18,
//                                 color: Colors.black,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   }).toList(),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     Map<String, double> yearlyTotals = {};
//     double totalExpenses = 0;

//     for (var expense in _getSortedExpenses()) {
//       String year = '${expense['السنة']}';
//       yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
//       totalExpenses += expense['المبلغ'];
//     }

//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(
//           'مصروفات البيت',
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 30,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: IconThemeData(color: Colors.white),
//         leading: BackButton(color: Colors.white),
//       ),
//       drawer: DrawerMenu(),
//       body: Padding(
//         padding: EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildSummaryCard('إجمالي المصروفات الكلية', totalExpenses),
//             SizedBox(height: 10),
//             _buildSearchField(),
//             SizedBox(height: 10),
//             _buildTitle('المصاريف الشهرية', Icons.list),
//             SizedBox(height: 10),

//             // جدول المصروفات
//             Expanded(
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.vertical,
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: _buildExpensesTable(),
//                 ),
//               ),
//             ),

//             SizedBox(height: 8),

//             // قسم الإجماليات السنوية
//             Container(
//               height: 250,
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     _buildSummaryTable(
//                       'إجمالي المصروفات السنوية',
//                       yearlyTotals,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           SizedBox(width: 10),
//           FloatingActionButton(
//             heroTag: 'pdf_button',
//             backgroundColor: Colors.red,
//             onPressed: generateHouseExpensesPDF,
//             tooltip: 'انشاء ملف pdf',
//             child: Icon(Icons.picture_as_pdf, color: Colors.white),
//           ),
//           SizedBox(width: 10),
//           FloatingActionButton(
//             heroTag: 'save_button',
//             backgroundColor: Colors.green,
//             onPressed: _saveAllExpenses,
//             tooltip: 'حفظ المصروفات',
//             child: Icon(Icons.save, color: Colors.white),
//           ),
//           SizedBox(width: 10),
//           FloatingActionButton(
//             heroTag: 'add_button',
//             backgroundColor: Colors.blue.shade800,
//             onPressed: _addNewExpense,
//             tooltip: 'إضافة مصروف جديد',
//             child: Icon(Icons.add, color: Colors.white),
//           ),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat('#,##0.##', 'ar');

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
//         double? parsedValue = double.tryParse(cleanValue);
//         return parsedValue != null ? numberFormat.format(parsedValue) : '0';
//       }
//       return '0';
//     } catch (e) {
//       return '0';
//     }
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/drawer_menu.dart';

class HouseExpensesScreen extends StatefulWidget {
  const HouseExpensesScreen({super.key});

  @override
  _HouseExpensesScreenState createState() => _HouseExpensesScreenState();
}

class _HouseExpensesScreenState extends State<HouseExpensesScreen> {
  final List<Map<String, dynamic>> expenses = [];
  String searchQuery = '';
  int serialNumber = 1;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;
  final Map<String, String> docIds = {};

  @override
  void initState() {
    super.initState();
    _loadExpenses();
    _loadArabicFont();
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

  List<Map<String, dynamic>> _getSortedExpenses() {
    List<Map<String, dynamic>> sortedExpenses = List.from(expenses);

    sortedExpenses.sort((a, b) {
      int yearCompare = a['السنة'].compareTo(b['السنة']);
      if (yearCompare != 0) return yearCompare;
      return a['الشهر'].compareTo(b['الشهر']);
    });

    return sortedExpenses;
  }

  Future<void> generateHouseExpensesPDF() async {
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
        theme: pdfLib.ThemeData.withFont(
          base: _arabicFont!,
          bold: _arabicFont!,
        ),
      );

      Map<String, double> yearlyTotals = {};
      double totalExpenses = 0;
      for (var expense in _getSortedExpenses()) {
        String year = '${expense['السنة']}';
        yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
        totalExpenses += expense['المبلغ'];
      }

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Column(
                    crossAxisAlignment: pdfLib.CrossAxisAlignment.stretch,
                    children: [
                      pdfLib.Header(
                        level: 0,
                        child: pdfLib.Text(
                          'تقرير المصروفات الشهرية',
                          style: pdfLib.TextStyle(
                            fontSize: 24,
                            fontWeight: pdfLib.FontWeight.bold,
                            font: _arabicFont,
                          ),
                          textAlign: pdfLib.TextAlign.center,
                        ),
                      ),
                      pdfLib.SizedBox(height: 20),
                      pdfLib.Container(
                        decoration: pdfLib.BoxDecoration(
                          border: pdfLib.Border.all(color: PdfColors.blue),
                          borderRadius: pdfLib.BorderRadius.circular(5),
                        ),
                        padding: const pdfLib.EdgeInsets.all(10),
                        child: pdfLib.Row(
                          mainAxisAlignment:
                              pdfLib.MainAxisAlignment.spaceBetween,
                          children: [
                            pdfLib.Text(
                              'إجمالي المصروفات الكلية',
                              style: pdfLib.TextStyle(
                                fontWeight: pdfLib.FontWeight.bold,
                                fontSize: 16,
                                font: _arabicFont,
                              ),
                            ),
                            pdfLib.Text(
                              '${totalExpenses.toStringAsFixed(2)} ريال',
                              style: pdfLib.TextStyle(
                                fontSize: 16,
                                color: PdfColors.red,
                                font: _arabicFont,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pdfLib.SizedBox(height: 30),
                      pdfLib.Header(
                        level: 1,
                        child: pdfLib.Text(
                          'الإجماليات السنوية',
                          style: pdfLib.TextStyle(font: _arabicFont),
                        ),
                      ),
                      _buildYearlySummaryTable(yearlyTotals),
                      pdfLib.SizedBox(height: 30),
                      pdfLib.Header(
                        level: 1,
                        child: pdfLib.Text(
                          'المصروفات الشهرية',
                          style: pdfLib.TextStyle(font: _arabicFont),
                        ),
                      ),
                      _buildMonthlyExpensesTable(),
                    ],
                  ),
                ),
              ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'تقرير المصروفات_${DateTime.now().millisecondsSinceEpoch}',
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

  pdfLib.Widget _buildYearlySummaryTable(Map<String, double> yearlyTotals) {
    var sortedEntries =
        yearlyTotals.entries.toList()
          ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.blue),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FlexColumnWidth(3),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
            children: [
              _buildPdfHeaderCell('العام'),
              _buildPdfHeaderCell('الإجمالي'),
            ],
          ),
          ...sortedEntries
              .map(
                (entry) => pdfLib.TableRow(
                  children: [
                    _buildPdfDataCell(entry.key),
                    _buildPdfDataCell('${entry.value.toStringAsFixed(2)} ريال'),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  pdfLib.Widget _buildMonthlyExpensesTable() {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.blue),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1.2),
          1: pdfLib.FlexColumnWidth(1.2),
          2: pdfLib.FlexColumnWidth(1.5),
          3: pdfLib.FlexColumnWidth(2.0),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
            children: [
              _buildPdfHeaderCell('الشهر'),
              _buildPdfHeaderCell('العام'),
              _buildPdfHeaderCell('المبلغ'),
              _buildPdfHeaderCell('ملاحظات'),
            ],
          ),
          ..._getSortedExpenses()
              .map(
                (expense) => pdfLib.TableRow(
                  children: [
                    _buildPdfDataCell(expense['الشهر'].toString()),
                    _buildPdfDataCell(expense['السنة'].toString()),
                    _buildPdfDataCell(
                      '${expense['المبلغ'].toStringAsFixed(2)} ريال',
                    ),
                    _buildPdfDataCell(expense['ملاحظات']?.toString() ?? '-'),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfHeaderCell(String text) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(5),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          fontSize: 12,
          font: _arabicFont,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(5),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(fontSize: 10, font: _arabicFont),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  Future<void> _loadExpenses() async {
    try {
      final querySnapshot = await _firestore.collection('house_expenses').get();

      setState(() {
        expenses.clear();
        for (var doc in querySnapshot.docs) {
          final expense = doc.data();
          expense['id'] = doc.id; // إضافة حقل الـ ID للتعامل معه لاحقًا
          docIds[doc.id] = doc.id; // تخزين الـ ID في الماب
          expenses.add(expense);
        }
        if (expenses.isNotEmpty) {
          serialNumber =
              expenses
                  .map((e) => e['المسلسل'] as int)
                  .reduce((a, b) => a > b ? a : b) +
              1;
        }
      });
    } catch (e) {
      print('Error loading expenses: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في جلب البيانات: $e')));
    }
  }

  // Future<void> _deleteExpense(int index) async {
  //   try {
  //     final expense = expenses[index];
  //     final docId = docIds.keys.firstWhere(
  //       (id) => docIds[id] == expense['id'],
  //       orElse: () => '',
  //     );

  //     if (docId.isEmpty) {
  //       throw Exception('معرف المستند غير موجود');
  //     }

  //     await _firestore.collection('house_expenses').doc(docId).delete();

  //     setState(() {
  //       expenses.removeAt(index);
  //       docIds.remove(docId);
  //     });

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('تم حذف المصروف بنجاح'),
  //         backgroundColor: Colors.green,
  //       ),
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('❌ فشل في الحذف: ${e.toString()}'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //     debugPrint('Error deleting expense: $e');
  //   }
  // }
  Future<void> _deleteExpense(int originalIndex) async {
    try {
      final expense = expenses[originalIndex];
      final docId = docIds.keys.firstWhere(
        (id) => docIds[id] == expense['id'],
        orElse: () => '',
      );

      if (docId.isEmpty) {
        throw Exception('معرف المستند غير موجود');
      }

      await _firestore.collection('house_expenses').doc(docId).delete();

      setState(() {
        expenses.removeAt(originalIndex);
        docIds.remove(docId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف المصروف بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ فشل في الحذف: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      debugPrint('Error deleting expense: $e');
    }
  }
  // void _editExpense(int index) {
  //   final expense = expenses[index];
  //   int selectedMonth = expense['الشهر'];
  //   TextEditingController yearController = TextEditingController(
  //     text: expense['السنة'].toString(),
  //   );
  //   TextEditingController amountController = TextEditingController(
  //     text: expense['المبلغ'].toString(),
  //   );
  //   TextEditingController notesController = TextEditingController(
  //     text: expense['ملاحظات']?.toString() ?? '',
  //   );
  //   String? yearError;

  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return StatefulBuilder(
  //         builder: (dialogContext, dialogSetState) {
  //           return AlertDialog(
  //             title: Text('تعديل المصروف'),
  //             content: SingleChildScrollView(
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   DropdownButtonFormField<int>(
  //                     value: selectedMonth,
  //                     items: List.generate(12, (index) {
  //                       return DropdownMenuItem(
  //                         value: index + 1,
  //                         child: Text('${index + 1}'),
  //                       );
  //                     }),
  //                     onChanged: (value) {
  //                       if (value != null) selectedMonth = value;
  //                     },
  //                     decoration: InputDecoration(
  //                       labelText: 'اختر الشهر (رقم)',
  //                     ),
  //                   ),
  //                   SizedBox(height: 10),
  //                   TextField(
  //                     controller: yearController,
  //                     decoration: InputDecoration(
  //                       labelText: 'السنة',
  //                       errorText: yearError,
  //                       border: OutlineInputBorder(
  //                         borderRadius: BorderRadius.circular(10),
  //                       ),
  //                     ),
  //                     keyboardType: TextInputType.number,
  //                     onChanged: (value) {
  //                       if (value.isNotEmpty) {
  //                         dialogSetState(() => yearError = null);
  //                       }
  //                     },
  //                   ),
  //                   SizedBox(height: 10),
  //                   TextField(
  //                     controller: amountController,
  //                     decoration: InputDecoration(
  //                       labelText: 'المبلغ',
  //                       border: OutlineInputBorder(
  //                         borderRadius: BorderRadius.circular(10),
  //                       ),
  //                     ),
  //                     keyboardType: TextInputType.numberWithOptions(
  //                       decimal: true,
  //                     ),
  //                   ),
  //                   SizedBox(height: 10),
  //                   TextField(
  //                     controller: notesController,
  //                     decoration: InputDecoration(
  //                       labelText: 'ملاحظات (اختياري)',
  //                       border: OutlineInputBorder(
  //                         borderRadius: BorderRadius.circular(10),
  //                       ),
  //                     ),
  //                     maxLines: 2,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             actions: [
  //               TextButton(
  //                 onPressed: () => Navigator.pop(dialogContext),
  //                 child: Text('إلغاء'),
  //               ),
  //               ElevatedButton(
  //                 onPressed: () async {
  //                   if (yearController.text.isEmpty) {
  //                     dialogSetState(() => yearError = 'يجب إدخال السنة');
  //                     return;
  //                   }

  //                   final year = int.tryParse(yearController.text);
  //                   if (year == null) {
  //                     dialogSetState(() => yearError = 'يجب إدخال رقم صحيح');
  //                     return;
  //                   }

  //                   if (year < 1400 || year > 2200) {
  //                     dialogSetState(
  //                       () => yearError = 'السنة يجب أن تكون بين 1400 و2200',
  //                     );
  //                     return;
  //                   }

  //                   if (amountController.text.isEmpty) {
  //                     return;
  //                   }

  //                   final updatedExpense = {
  //                     'المسلسل': expense['المسلسل'],
  //                     'الشهر': selectedMonth,
  //                     'السنة': year,
  //                     'المبلغ': double.parse(amountController.text),
  //                     'ملاحظات': notesController.text,
  //                     'timestamp': FieldValue.serverTimestamp(),
  //                   };

  //                   try {
  //                     final docId = docIds.keys.firstWhere(
  //                       (id) => docIds[id] == expense['id'],
  //                       orElse: () => '',
  //                     );

  //                     if (docId.isEmpty) {
  //                       throw Exception('معرف المستند غير موجود');
  //                     }

  //                     await _firestore
  //                         .collection('house_expenses')
  //                         .doc(docId)
  //                         .update(updatedExpense);

  //                     setState(() {
  //                       expenses[index] = updatedExpense;
  //                     });

  //                     Navigator.pop(dialogContext);
  //                     ScaffoldMessenger.of(context).showSnackBar(
  //                       SnackBar(content: Text('تم تعديل المصروف بنجاح')),
  //                     );
  //                   } catch (e) {
  //                     ScaffoldMessenger.of(context).showSnackBar(
  //                       SnackBar(content: Text('حدث خطأ أثناء التعديل: $e')),
  //                     );
  //                   }
  //                 },
  //                 child: Text('حفظ التعديلات'),
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
  void _editExpense(int originalIndex) {
    final expense = expenses[originalIndex];
    int selectedMonth = expense['الشهر'];
    TextEditingController yearController = TextEditingController(
      text: expense['السنة'].toString(),
    );
    TextEditingController amountController = TextEditingController(
      text: expense['المبلغ'].toString(),
    );
    TextEditingController notesController = TextEditingController(
      text: expense['ملاحظات']?.toString() ?? '',
    );
    String? yearError;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return AlertDialog(
              title: Text('تعديل المصروفات'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: selectedMonth,
                      items: List.generate(12, (index) {
                        return DropdownMenuItem(
                          value: index + 1,
                          child: Text('${index + 1}'),
                        );
                      }),
                      onChanged: (value) {
                        if (value != null) selectedMonth = value;
                      },
                      decoration: InputDecoration(
                        labelText: 'اختر الشهر (رقم)',
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: yearController,
                      decoration: InputDecoration(
                        labelText: 'السنة',
                        errorText: yearError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          dialogSetState(() => yearError = null);
                        }
                      },
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: amountController,
                      decoration: InputDecoration(
                        labelText: 'المبلغ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: notesController,
                      decoration: InputDecoration(
                        labelText: 'ملاحظات (اختياري)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (yearController.text.isEmpty) {
                      dialogSetState(() => yearError = 'يجب إدخال السنة');
                      return;
                    }

                    final year = int.tryParse(yearController.text);
                    if (year == null) {
                      dialogSetState(() => yearError = 'يجب إدخال رقم صحيح');
                      return;
                    }

                    if (year < 1400 || year > 2200) {
                      dialogSetState(
                        () => yearError = 'السنة يجب أن تكون بين 1400 و2200',
                      );
                      return;
                    }

                    if (amountController.text.isEmpty) {
                      return;
                    }

                    final updatedExpense = {
                      ...expense, // الحفاظ على جميع البيانات الأصلية
                      'الشهر': selectedMonth,
                      'السنة': year,
                      'المبلغ': double.parse(amountController.text),
                      'ملاحظات': notesController.text,
                      'timestamp': FieldValue.serverTimestamp(),
                    };

                    try {
                      final docId = docIds.keys.firstWhere(
                        (id) => docIds[id] == expense['id'],
                        orElse: () => '',
                      );

                      if (docId.isEmpty) {
                        throw Exception('معرف المستند غير موجود');
                      }

                      await _firestore
                          .collection('house_expenses')
                          .doc(docId)
                          .update(updatedExpense);

                      setState(() {
                        expenses[originalIndex] = updatedExpense;
                      });

                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم تعديل المصروف بنجاح')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('حدث خطأ أثناء التعديل: $e')),
                      );
                    }
                  },
                  child: Text('حفظ التعديلات'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 80),
                  SizedBox(height: 20),
                  Text(
                    'تم الحفظ بنجاح ☺',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text('حسناً', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _saveAllExpenses() async {
    try {
      final batch = _firestore.batch();
      final oldExpenses = await _firestore.collection('house_expenses').get();
      for (var doc in oldExpenses.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      for (var expense in expenses) {
        await _firestore.collection('house_expenses').add(expense);
      }

      _showSuccessDialog();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم حفظ جميع المصروفات بنجاح')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
    }
  }

  void _addNewExpense() {
    int selectedMonth = DateTime.now().month;
    TextEditingController yearController = TextEditingController(
      text: DateTime.now().year.toString(),
    );
    TextEditingController amountController = TextEditingController();
    TextEditingController notesController = TextEditingController();
    String? yearError;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return AlertDialog(
              title: Text('إضافة مصروف جديد'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: selectedMonth,
                      items: List.generate(12, (index) {
                        return DropdownMenuItem(
                          value: index + 1,
                          child: Text('${index + 1}'),
                        );
                      }),
                      onChanged: (value) {
                        if (value != null) selectedMonth = value;
                      },
                      decoration: InputDecoration(
                        labelText: 'اختر الشهر (رقم)',
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: yearController,
                      decoration: InputDecoration(
                        labelText: 'السنة',
                        errorText: yearError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          dialogSetState(() => yearError = null);
                        }
                      },
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: amountController,
                      decoration: InputDecoration(
                        labelText: 'المبلغ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: notesController,
                      decoration: InputDecoration(
                        labelText: 'ملاحظات (اختياري)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (yearController.text.isEmpty) {
                      dialogSetState(() => yearError = 'يجب إدخال السنة');
                      return;
                    }

                    final year = int.tryParse(yearController.text);
                    if (year == null) {
                      dialogSetState(() => yearError = 'يجب إدخال رقم صحيح');
                      return;
                    }

                    if (year < 1400 || year > 2200) {
                      dialogSetState(
                        () => yearError = 'السنة يجب أن تكون بين 1400 و2200',
                      );
                      return;
                    }

                    if (amountController.text.isEmpty) {
                      return;
                    }

                    final newExpense = {
                      'المسلسل': serialNumber++,
                      'الشهر': selectedMonth,
                      'السنة': year,
                      'المبلغ': double.parse(amountController.text),
                      'ملاحظات': notesController.text,
                      'timestamp': FieldValue.serverTimestamp(),
                    };

                    Navigator.pop(dialogContext);

                    if (mounted) {
                      setState(() {
                        expenses.add(newExpense);
                        searchQuery = '';
                      });
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تمت إضافة المصروفات بنجاح')),
                    );
                  },
                  child: Text('إضافة'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Future<void> _confirmDelete(BuildContext context, int index) async {
  //   final expense = expenses[index];

  //   showDialog(
  //     context: context,
  //     builder:
  //         (context) => AlertDialog(
  //           title: const Text('تأكيد الحذف'),
  //           content: Text(
  //             'هل أنت متأكد من حذف المصروف الشهرى ${expense['الشهر']} سنة ${expense['السنة']}؟',
  //           ),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(context),
  //               child: const Text('إلغاء'),
  //             ),
  //             ElevatedButton(
  //               style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  //               onPressed: () async {
  //                 Navigator.pop(context);
  //                 await _deleteExpense(index);
  //               },
  //               child: const Text('حذف', style: TextStyle(color: Colors.white)),
  //             ),
  //           ],
  //         ),
  //   );
  // }
  Future<void> _confirmDelete(BuildContext context, int originalIndex) async {
    final expense = expenses[originalIndex];

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: Text(
              'هل أنت متأكد من حذف مصروف شهر  ${expense['الشهر']} سنة ${expense['السنة']}؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteExpense(originalIndex);
                },
                child: const Text('حذف', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }
  // Widget _buildExpensesTable() {
  //   List<Map<String, dynamic>> displayedExpenses = _getSortedExpenses();

  //   if (searchQuery.isNotEmpty) {
  //     displayedExpenses =
  //         displayedExpenses
  //             .where(
  //               (expense) => expense['السنة'].toString().contains(searchQuery),
  //             )
  //             .toList();
  //   }

  //   return displayedExpenses.isEmpty
  //       ? Container(
  //         width: MediaQuery.of(context).size.width,
  //         height: 100,
  //         child: Center(
  //           child: Text(
  //             'لا توجد اى مصروفات مضافة',
  //             style: TextStyle(fontSize: 16),
  //           ),
  //         ),
  //       )
  //       : Card(
  //         elevation: 4,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //         child: Padding(
  //           padding: const EdgeInsets.all(10.0),
  //           child: SingleChildScrollView(
  //             scrollDirection: Axis.horizontal,
  //             child: Container(
  //               width: MediaQuery.of(context).size.width * 0.95,
  //               child: DataTable(
  //                 border: TableBorder.all(color: Colors.grey, width: 1.5),
  //                 headingRowColor: MaterialStateColor.resolveWith(
  //                   (states) => Colors.blue.shade100,
  //                 ),
  //                 columns: [
  //                   DataColumn(
  //                     label: Expanded(
  //                       child: Center(
  //                         child: Text(
  //                           'الشهر',
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             color: Colors.black,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   DataColumn(
  //                     label: Expanded(
  //                       child: Center(
  //                         child: Text(
  //                           'العام',
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             color: Colors.black,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   DataColumn(
  //                     label: Expanded(
  //                       child: Center(
  //                         child: Text(
  //                           'المبلغ',
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             color: Colors.black,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   DataColumn(
  //                     label: Expanded(
  //                       child: Center(
  //                         child: Text(
  //                           'ملاحظات',
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             color: Colors.black,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   DataColumn(
  //                     label: Expanded(
  //                       child: Center(
  //                         child: Text(
  //                           'التحكم',
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             color: Colors.black,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //                 rows:
  //                     displayedExpenses.map((expense) {
  //                       return DataRow(
  //                         cells: [
  //                           DataCell(
  //                             Center(
  //                               child: Text(
  //                                 expense['الشهر'].toString(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   color: Colors.black,
  //                                   fontWeight: FontWeight.bold,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           DataCell(
  //                             Center(
  //                               child: Text(
  //                                 expense['السنة'].toString(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   color: Colors.black,
  //                                   fontWeight: FontWeight.bold,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           DataCell(
  //                             Center(
  //                               child: Text(
  //                                 formatNumber(expense['المبلغ']),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   color: Colors.black,
  //                                   fontWeight: FontWeight.bold,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           DataCell(
  //                             Center(
  //                               child: Text(
  //                                 expense['ملاحظات']?.toString() ?? '-',
  //                                 style: TextStyle(
  //                                   fontSize: 20,
  //                                   fontWeight: FontWeight.bold,
  //                                   color:
  //                                       expense['ملاحظات']
  //                                                   ?.toString()
  //                                                   .isNotEmpty ==
  //                                               true
  //                                           ? Colors.blue.shade900
  //                                           : Colors.grey,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           DataCell(
  //                             Row(
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 IconButton(
  //                                   icon: Icon(Icons.edit, color: Colors.blue),
  //                                   onPressed:
  //                                       () => _editExpense(
  //                                         displayedExpenses.indexOf(expense),
  //                                       ),
  //                                 ),
  //                                 IconButton(
  //                                   icon: Icon(Icons.delete, color: Colors.red),
  //                                   onPressed:
  //                                       () => _confirmDelete(
  //                                         context,
  //                                         displayedExpenses.indexOf(expense),
  //                                       ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ],
  //                       );
  //                     }).toList(),
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  // }
  Widget _buildExpensesTable() {
    List<Map<String, dynamic>> displayedExpenses = _getSortedExpenses();

    if (searchQuery.isNotEmpty) {
      displayedExpenses =
          displayedExpenses
              .where(
                (expense) => expense['السنة'].toString().contains(searchQuery),
              )
              .toList();
    }

    return displayedExpenses.isEmpty
        ? Container(
          width: MediaQuery.of(context).size.width,
          height: 100,
          child: Center(
            child: Text(
              'لا توجد اى مصروفات مضافة',
              style: TextStyle(fontSize: 16),
            ),
          ),
        )
        : Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.95,
                child: DataTable(
                  border: TableBorder.all(color: Colors.grey, width: 1.5),
                  headingRowColor: MaterialStateColor.resolveWith(
                    (states) => Colors.blue.shade100,
                  ),
                  columns: [
                    DataColumn(
                      label: Expanded(
                        child: Center(
                          child: Text(
                            'الشهر',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Expanded(
                        child: Center(
                          child: Text(
                            'العام',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Expanded(
                        child: Center(
                          child: Text(
                            'المبلغ',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Expanded(
                        child: Center(
                          child: Text(
                            'ملاحظات',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Expanded(
                        child: Center(
                          child: Text(
                            'التحكم',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  rows:
                      displayedExpenses.map((expense) {
                        // الحصول على الفهرس الحقيقي في القائمة الأصلية
                        final originalIndex = expenses.indexWhere(
                          (e) => e['id'] == expense['id'],
                        );
                        return DataRow(
                          cells: [
                            DataCell(
                              Center(
                                child: Text(
                                  expense['الشهر'].toString(),
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Center(
                                child: Text(
                                  expense['السنة'].toString(),
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Center(
                                child: Text(
                                  formatNumber(expense['المبلغ']),
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Center(
                                child: Text(
                                  expense['ملاحظات']?.toString() ?? '-',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        expense['ملاحظات']
                                                    ?.toString()
                                                    .isNotEmpty ==
                                                true
                                            ? Colors.blue.shade900
                                            : Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.blue),
                                    onPressed:
                                        () => _editExpense(originalIndex),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed:
                                        () => _confirmDelete(
                                          context,
                                          originalIndex,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                ),
              ),
            ),
          ),
        );
  }

  Widget _buildTitle(String title, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.blue.shade800),
        SizedBox(width: 8),
        Expanded(
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: Colors.purple.shade900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'ابحث عن المصروفات باستخدام العام فقط',
        hintStyle: TextStyle(
          fontSize: 22,
          color: Colors.black87,
          fontWeight: FontWeight.bold,
        ),
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      keyboardType: TextInputType.number,
      onChanged: (value) {
        setState(() {
          searchQuery = value;
        });
      },
    );
  }

  Widget _buildSummaryCard(String title, double amount) {
    return Card(
      elevation: 3,
      color: Colors.yellow.shade50,
      child: ListTile(
        leading: Icon(Icons.attach_money, color: Colors.red.shade700),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          '${formatNumber(amount)} ريال',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.red.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryTable(String title, Map<String, double> data) {
    var sortedEntries =
        data.entries.toList()
          ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.90,
            child: DataTable(
              border: TableBorder.all(color: Colors.grey, width: 1.5),
              headingRowColor: MaterialStateColor.resolveWith(
                (states) => Colors.red.shade100,
              ),
              columns: [
                DataColumn(
                  label: Expanded(
                    child: Center(
                      child: Text(
                        'العام',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                DataColumn(
                  label: Expanded(
                    child: Center(
                      child: Text(
                        'إجمالي المصروفات',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              rows:
                  sortedEntries.map((entry) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Center(
                            child: Text(
                              entry.key,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Center(
                            child: Text(
                              '${formatNumber(entry.value)} ريال',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Map<String, double> yearlyTotals = {};
    double totalExpenses = 0;

    for (var expense in _getSortedExpenses()) {
      String year = '${expense['السنة']}';
      yearlyTotals[year] = (yearlyTotals[year] ?? 0) + expense['المبلغ'];
      totalExpenses += expense['المبلغ'];
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'مصروفات البيت',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: IconThemeData(color: Colors.white),
        leading: BackButton(color: Colors.white),
      ),
      drawer: DrawerMenu(),
      body: Padding(
        padding: EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard('إجمالي المصروفات الكلية', totalExpenses),
            SizedBox(height: 10),
            _buildSearchField(),
            SizedBox(height: 10),
            _buildTitle('المصاريف الشهرية', Icons.list),
            SizedBox(height: 10),

            // جدول المصروفات
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildExpensesTable(),
                ),
              ),
            ),

            SizedBox(height: 8),

            // قسم الإجماليات السنوية
            Container(
              height: 250,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildSummaryTable(
                      'إجمالي المصروفات السنوية',
                      yearlyTotals,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'pdf_button',
            backgroundColor: Colors.red,
            onPressed: generateHouseExpensesPDF,
            tooltip: 'انشاء ملف pdf',
            child: Icon(Icons.picture_as_pdf, color: Colors.white),
          ),
          SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'save_button',
            backgroundColor: Colors.green,
            onPressed: _saveAllExpenses,
            tooltip: 'حفظ المصروفات',
            child: Icon(Icons.save, color: Colors.white),
          ),
          SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'add_button',
            backgroundColor: Colors.blue.shade800,
            onPressed: _addNewExpense,
            tooltip: 'إضافة مصروف جديد',
            child: Icon(Icons.add, color: Colors.white),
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
