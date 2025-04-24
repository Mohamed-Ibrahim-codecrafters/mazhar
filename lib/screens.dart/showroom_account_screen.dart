// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:su_hesapey25/dashboard_screen.dart';
// // import 'package:su_hesapey25/drawer_menu.dart';

// // class ShowroomAccountScreen extends StatefulWidget {
// //   const ShowroomAccountScreen({super.key});

// //   @override
// //   _ShowroomAccountScreenState createState() => _ShowroomAccountScreenState();
// // }

// // class _ShowroomAccountScreenState extends State<ShowroomAccountScreen> {
// //   final List<Map<String, dynamic>> transactions = [];
// //   final Map<String, String> docIds = {};
// //   String searchQuery = '';
// //   int serialNumber = 1;
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   bool isSaving = false;
// //   bool showSuccessDialog = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadTransactions();
// //   }

// //   Future<void> _loadTransactions() async {
// //     try {
// //       final querySnapshot =
// //           await _firestore
// //               .collection('showroom_transactions')
// //               .orderBy(
// //                 'المسلسل',
// //                 descending: false,
// //               ) // ترتيب حسب المسلسل تصاعدياً
// //               .get();

// //       setState(() {
// //         transactions.clear();
// //         docIds.clear();
// //         for (var doc in querySnapshot.docs) {
// //           transactions.add(doc.data());
// //           docIds[doc.id] = doc.id;
// //         }
// //         if (transactions.isNotEmpty) {
// //           serialNumber = transactions.last['المسلسل'] + 1;
// //         }
// //       });
// //     } catch (e) {
// //       print('Error loading transactions: $e');
// //     }
// //   }

// //   Future<void> _deleteTransaction(int index) async {
// //     if (index < 0 || index >= transactions.length) return;

// //     final docId = docIds.keys.elementAt(index);
// //     final transaction = transactions[index];

// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: const Text('تأكيد الحذف'),
// //             content: Text('هل تريد حذف عملية "${transaction['البيان']}"؟'),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: const Text('إلغاء'),
// //               ),
// //               ElevatedButton(
// //                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
// //                 onPressed: () async {
// //                   Navigator.pop(context);
// //                   try {
// //                     await _firestore
// //                         .collection('showroom_transactions')
// //                         .doc(docId)
// //                         .delete();

// //                     setState(() {
// //                       transactions.removeAt(index);
// //                       docIds.remove(docId);
// //                     });

// //                     ScaffoldMessenger.of(context).showSnackBar(
// //                       const SnackBar(
// //                         content: Text('تم حذف العملية بنجاح'),
// //                         backgroundColor: Colors.green,
// //                       ),
// //                     );
// //                   } catch (e) {
// //                     ScaffoldMessenger.of(context).showSnackBar(
// //                       SnackBar(
// //                         content: Text('❌ حدث خطأ أثناء الحذف: $e'),
// //                         backgroundColor: Colors.red,
// //                       ),
// //                     );
// //                   }
// //                 },
// //                 child: const Text('حذف', style: TextStyle(color: Colors.white)),
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   Future<void> _saveAllTransactions() async {
// //     if (isSaving) return;

// //     setState(() => isSaving = true);

// //     try {
// //       final batch = _firestore.batch();
// //       final oldTransactions =
// //           await _firestore.collection('showroom_transactions').get();

// //       for (var doc in oldTransactions.docs) {
// //         batch.delete(doc.reference);
// //       }
// //       await batch.commit();

// //       for (var transaction in transactions) {
// //         await _firestore.collection('showroom_transactions').add(transaction);
// //       }

// //       setState(() => showSuccessDialog = true);

// //       await Future.delayed(const Duration(seconds: 1));

// //       if (mounted) {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(builder: (context) => DashboardScreen()),
// //         );
// //       }
// //     } catch (e) {
// //       setState(() => isSaving = false);
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e"),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //     } finally {
// //       if (mounted) {
// //         setState(() => isSaving = false);
// //       }
// //     }
// //   }

// //   void _addNewTransaction() {
// //     TextEditingController dayController = TextEditingController();
// //     TextEditingController monthController = TextEditingController();
// //     TextEditingController yearController = TextEditingController();
// //     TextEditingController descriptionController = TextEditingController();
// //     TextEditingController creditController = TextEditingController();
// //     TextEditingController debitController = TextEditingController();

// //     showDialog(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (dialogContext, dialogSetState) {
// //             return Dialog(
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(16),
// //               ),
// //               elevation: 4,
// //               child: Padding(
// //                 padding: const EdgeInsets.all(16),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Text(
// //                       'إضافة عملية جديدة',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                         color: Colors.blue.shade800,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 20),
// //                     Row(
// //                       children: [
// //                         Expanded(
// //                           child: TextField(
// //                             controller: dayController,
// //                             decoration: InputDecoration(
// //                               labelText: 'اليوم',
// //                               border: OutlineInputBorder(
// //                                 borderRadius: BorderRadius.circular(10),
// //                               ),
// //                               contentPadding: const EdgeInsets.symmetric(
// //                                 vertical: 12,
// //                                 horizontal: 12,
// //                               ),
// //                             ),
// //                             keyboardType: TextInputType.number,
// //                           ),
// //                         ),
// //                         const SizedBox(width: 10),
// //                         Expanded(
// //                           child: TextField(
// //                             controller: monthController,
// //                             decoration: InputDecoration(
// //                               labelText: 'الشهر',
// //                               border: OutlineInputBorder(
// //                                 borderRadius: BorderRadius.circular(10),
// //                               ),
// //                               contentPadding: const EdgeInsets.symmetric(
// //                                 vertical: 12,
// //                                 horizontal: 12,
// //                               ),
// //                             ),
// //                             keyboardType: TextInputType.number,
// //                           ),
// //                         ),
// //                         const SizedBox(width: 10),
// //                         Expanded(
// //                           child: TextField(
// //                             controller: yearController,
// //                             decoration: InputDecoration(
// //                               labelText: 'السنة',
// //                               border: OutlineInputBorder(
// //                                 borderRadius: BorderRadius.circular(10),
// //                               ),
// //                               contentPadding: const EdgeInsets.symmetric(
// //                                 vertical: 12,
// //                                 horizontal: 12,
// //                               ),
// //                             ),
// //                             keyboardType: TextInputType.number,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 12),
// //                     TextField(
// //                       controller: descriptionController,
// //                       decoration: InputDecoration(
// //                         labelText: 'البيان',
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                         contentPadding: const EdgeInsets.symmetric(
// //                           vertical: 12,
// //                           horizontal: 12,
// //                         ),
// //                       ),
// //                     ),
// //                     const SizedBox(height: 12),
// //                     TextField(
// //                       controller: creditController,
// //                       decoration: InputDecoration(
// //                         labelText: 'له',
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                         contentPadding: const EdgeInsets.symmetric(
// //                           vertical: 12,
// //                           horizontal: 12,
// //                         ),
// //                       ),
// //                       keyboardType: TextInputType.number,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     TextField(
// //                       controller: debitController,
// //                       decoration: InputDecoration(
// //                         labelText: 'عليه',
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                         contentPadding: const EdgeInsets.symmetric(
// //                           vertical: 12,
// //                           horizontal: 12,
// //                         ),
// //                       ),
// //                       keyboardType: TextInputType.number,
// //                     ),
// //                     const SizedBox(height: 20),
// //                     Row(
// //                       mainAxisAlignment: MainAxisAlignment.end,
// //                       children: [
// //                         TextButton(
// //                           onPressed: () => Navigator.pop(dialogContext),
// //                           child: const Text(
// //                             'إلغاء',
// //                             style: TextStyle(fontSize: 16),
// //                           ),
// //                           style: TextButton.styleFrom(
// //                             padding: const EdgeInsets.symmetric(
// //                               horizontal: 24,
// //                               vertical: 12,
// //                             ),
// //                           ),
// //                         ),
// //                         const SizedBox(width: 8),
// //                         ElevatedButton(
// //                           onPressed: () {
// //                             if (descriptionController.text.isNotEmpty &&
// //                                 (creditController.text.isNotEmpty ||
// //                                     debitController.text.isNotEmpty)) {
// //                               final newTransaction = {
// //                                 'المسلسل': serialNumber++,
// //                                 'التاريخ':
// //                                     '${dayController.text}/${monthController.text}/${yearController.text}',
// //                                 'البيان': descriptionController.text,
// //                                 'له':
// //                                     creditController.text.isEmpty
// //                                         ? 0
// //                                         : double.parse(creditController.text),
// //                                 'عليه':
// //                                     debitController.text.isEmpty
// //                                         ? 0
// //                                         : double.parse(debitController.text),
// //                                 'timestamp': FieldValue.serverTimestamp(),
// //                               };

// //                               Navigator.pop(dialogContext);

// //                               if (mounted) {
// //                                 setState(() {
// //                                   transactions.add(newTransaction);
// //                                   searchQuery = '';
// //                                 });
// //                               }

// //                               ScaffoldMessenger.of(context).showSnackBar(
// //                                 SnackBar(
// //                                   content: const Text(
// //                                     'تمت إضافة العملية بنجاح',
// //                                   ),
// //                                   backgroundColor: Colors.green,
// //                                   behavior: SnackBarBehavior.floating,
// //                                   shape: RoundedRectangleBorder(
// //                                     borderRadius: BorderRadius.circular(10),
// //                                   ),
// //                                 ),
// //                               );
// //                             }
// //                           },
// //                           child: const Text(
// //                             'إضافة',
// //                             style: TextStyle(fontSize: 16, color: Colors.white),
// //                           ),
// //                           style: ElevatedButton.styleFrom(
// //                             backgroundColor: Colors.blue.shade800,
// //                             padding: const EdgeInsets.symmetric(
// //                               horizontal: 24,
// //                               vertical: 12,
// //                             ),
// //                             shape: RoundedRectangleBorder(
// //                               borderRadius: BorderRadius.circular(10),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     double totalCredit = transactions.fold(
// //       0,
// //       (sum, item) => sum + (item['له'] ?? 0),
// //     );
// //     double totalDebit = transactions.fold(
// //       0,
// //       (sum, item) => sum + (item['عليه'] ?? 0),
// //     );
// //     double balance = totalCredit - totalDebit;

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text(
// //           'حساب المعرض',
// //           style: TextStyle(color: Colors.white, fontSize: 22),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.save, size: 28),
// //             onPressed: _saveAllTransactions,
// //             tooltip: 'حفظ جميع العمليات',
// //           ),
// //         ],
// //         elevation: 4,
// //         leading: const BackButton(color: Colors.white),
// //       ),
// //       drawer: const DrawerMenu(),
// //       body: Stack(
// //         children: [
// //           Padding(
// //             padding: const EdgeInsets.all(16.0),
// //             child: Column(
// //               children: [
// //                 Row(
// //                   children: [
// //                     Expanded(
// //                       child: _buildSummaryCard(
// //                         'إجمالي المستحق له',
// //                         totalCredit,
// //                         Colors.green,
// //                       ),
// //                     ),
// //                     const SizedBox(width: 12),
// //                     Expanded(
// //                       child: _buildSummaryCard(
// //                         'إجمالي المستحق عليه',
// //                         totalDebit,
// //                         Colors.red,
// //                       ),
// //                     ),
// //                     const SizedBox(width: 12),
// //                     Expanded(
// //                       child: _buildSummaryCard(
// //                         'صافى الحساب',
// //                         balance,
// //                         balance == 0
// //                             ? Colors.black
// //                             : (balance > 0 ? Colors.red : Colors.green),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 const SizedBox(height: 16),
// //                 _buildSearchField(),
// //                 const SizedBox(height: 16),
// //                 Expanded(
// //                   child: Container(
// //                     decoration: BoxDecoration(
// //                       color: Colors.white,
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.grey.withOpacity(0.2),
// //                           spreadRadius: 2,
// //                           blurRadius: 8,
// //                           offset: const Offset(0, 3),
// //                         ),
// //                       ],
// //                     ),
// //                     child: _buildTransactionsTable(),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           if (isSaving) const Center(child: CircularProgressIndicator()),

// //           if (showSuccessDialog)
// //             Center(
// //               child: Container(
// //                 padding: const EdgeInsets.all(20),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(15),
// //                   boxShadow: const [
// //                     BoxShadow(color: Colors.black26, blurRadius: 10),
// //                   ],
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
// //                       'سيتم الانتقال الآن...',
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
// //             onPressed: _saveAllTransactions,
// //             heroTag: ' حفظ ',
// //             child:
// //                 isSaving
// //                     ? const CircularProgressIndicator(color: Colors.white)
// //                     : const Icon(Icons.save),
// //             backgroundColor: isSaving ? Colors.black : Colors.green,
// //           ),
// //           const SizedBox(height: 16),
// //           FloatingActionButton(
// //             onPressed: _addNewTransaction,
// //             heroTag: 'اضافة عملية جديدة',
// //             child: const Icon(Icons.add),
// //             backgroundColor: Colors.blueAccent,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTransactionsTable() {
// //     List<Map<String, dynamic>> filteredTransactions =
// //         searchQuery.isEmpty
// //             ? List.from(transactions)
// //             : transactions
// //                 .where(
// //                   (t) => t['البيان'].toString().toLowerCase().contains(
// //                     searchQuery.toLowerCase(),
// //                   ),
// //                 )
// //                 .toList();

// //     // ترتيب البيانات حسب المسلسل تصاعدياً
// //     filteredTransactions.sort(
// //       (a, b) => (a['المسلسل'] as int).compareTo(b['المسلسل'] as int),
// //     );

// //     if (filteredTransactions.isEmpty) {
// //       return Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(Icons.receipt_long, size: 50, color: Colors.grey.shade400),
// //             const SizedBox(height: 8),
// //             Text(
// //               'لا توجد عمليات مضافة',
// //               style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
// //             ),
// //           ],
// //         ),
// //       );
// //     }

// //     return Container(
// //       height: 500,
// //       decoration: BoxDecoration(
// //         border: Border.all(color: Colors.black, width: 1.5),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: Scrollbar(
// //         child: SingleChildScrollView(
// //           scrollDirection: Axis.horizontal,
// //           child: SizedBox(
// //             width: 1200,
// //             child: Scrollbar(
// //               child: SingleChildScrollView(
// //                 scrollDirection: Axis.vertical,
// //                 child: DataTable(
// //                   columns: [
// //                     DataColumn(
// //                       label: Container(
// //                         width: 100,
// //                         padding: const EdgeInsets.all(12),
// //                         child: const Center(
// //                           child: Text(
// //                             'م',
// //                             style: TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               fontSize: 22,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Container(
// //                         width: 200,
// //                         padding: const EdgeInsets.all(12),
// //                         child: const Center(
// //                           child: Text(
// //                             'التاريخ',
// //                             style: TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               fontSize: 22,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Container(
// //                         width: 400,
// //                         padding: const EdgeInsets.all(12),
// //                         child: const Center(
// //                           child: Text(
// //                             'البيان',
// //                             style: TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               fontSize: 22,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Container(
// //                         width: 200,
// //                         padding: const EdgeInsets.all(12),
// //                         child: const Center(
// //                           child: Text(
// //                             'له',
// //                             style: TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               fontSize: 22,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Container(
// //                         width: 200,
// //                         padding: const EdgeInsets.all(12),
// //                         child: const Center(
// //                           child: Text(
// //                             'عليه',
// //                             style: TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               fontSize: 22,
// //                               color: Colors.blue,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     DataColumn(
// //                       label: Container(
// //                         width: 100,
// //                         padding: const EdgeInsets.all(12),
// //                         child: const Center(
// //                           child: Icon(
// //                             Icons.delete,
// //                             color: Colors.red,
// //                             size: 30,
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                   rows:
// //                       filteredTransactions.map((transaction) {
// //                         return DataRow(
// //                           cells: [
// //                             DataCell(
// //                               Container(
// //                                 width: 100,
// //                                 padding: const EdgeInsets.all(12),
// //                                 decoration: const BoxDecoration(
// //                                   border: Border(
// //                                     right: BorderSide(
// //                                       color: Colors.black,
// //                                       width: 1.0,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 child: Center(
// //                                   child: Text(
// //                                     transaction['المسلسل'].toString(),
// //                                     style: const TextStyle(
// //                                       fontWeight: FontWeight.bold,
// //                                       fontSize: 22,
// //                                       color: Colors.black,
// //                                     ),
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Container(
// //                                 width: 200,
// //                                 padding: const EdgeInsets.all(12),
// //                                 decoration: const BoxDecoration(
// //                                   border: Border(
// //                                     right: BorderSide(
// //                                       color: Colors.black,
// //                                       width: 1.0,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 child: Center(
// //                                   child: Text(
// //                                     transaction['التاريخ'],
// //                                     style: const TextStyle(
// //                                       fontWeight: FontWeight.bold,
// //                                       fontSize: 22,
// //                                       color: Colors.black,
// //                                     ),
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Container(
// //                                 width: 400,
// //                                 padding: const EdgeInsets.all(12),
// //                                 decoration: const BoxDecoration(
// //                                   border: Border(
// //                                     right: BorderSide(
// //                                       color: Colors.black,
// //                                       width: 1.0,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 child: Center(
// //                                   child: Text(
// //                                     transaction['البيان'],
// //                                     style: const TextStyle(
// //                                       fontWeight: FontWeight.bold,
// //                                       fontSize: 22,
// //                                       color: Colors.black,
// //                                     ),
// //                                     overflow: TextOverflow.ellipsis,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Container(
// //                                 width: 200,
// //                                 padding: const EdgeInsets.all(12),
// //                                 decoration: const BoxDecoration(
// //                                   border: Border(
// //                                     right: BorderSide(
// //                                       color: Colors.black,
// //                                       width: 1.0,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 child: Center(
// //                                   child: Text(
// //                                     '${transaction['له'].toStringAsFixed(2)} ريال',
// //                                     style: TextStyle(
// //                                       fontSize: 22,
// //                                       color: Colors.green.shade700,
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Container(
// //                                 width: 200,
// //                                 padding: const EdgeInsets.all(12),
// //                                 decoration: const BoxDecoration(
// //                                   border: Border(
// //                                     right: BorderSide(
// //                                       color: Colors.black,
// //                                       width: 1.0,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 child: Center(
// //                                   child: Text(
// //                                     '${transaction['عليه'].toStringAsFixed(2)} ريال',
// //                                     style: TextStyle(
// //                                       fontSize: 22,
// //                                       color: Colors.red.shade700,
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             DataCell(
// //                               Container(
// //                                 padding: const EdgeInsets.all(12),
// //                                 child: Center(
// //                                   child: IconButton(
// //                                     icon: const Icon(
// //                                       Icons.delete,
// //                                       color: Colors.red,
// //                                       size: 30,
// //                                     ),
// //                                     onPressed:
// //                                         () => _deleteTransaction(
// //                                           transactions.indexOf(transaction),
// //                                         ),
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                           ],
// //                         );
// //                       }).toList(),
// //                   dataRowHeight: 60,
// //                   headingRowHeight: 70,
// //                   headingRowColor: MaterialStateColor.resolveWith(
// //                     (states) => Colors.blue.shade50,
// //                   ),
// //                   dividerThickness: 1.5,
// //                   horizontalMargin: 0,
// //                   columnSpacing: 0,
// //                   border: TableBorder(
// //                     horizontalInside: BorderSide(
// //                       color: Colors.black,
// //                       width: 1.0,
// //                     ),
// //                     verticalInside: BorderSide(color: Colors.black, width: 1.0),
// //                     top: BorderSide(color: Colors.black, width: 1.5),
// //                     bottom: BorderSide(color: Colors.black, width: 1.5),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSearchField() {
// //     return TextField(
// //       decoration: InputDecoration(
// //         hintText: 'ابحث في العمليات...',
// //         hintStyle: TextStyle(color: Colors.grey.shade500),
// //         prefixIcon: Icon(Icons.search, color: Colors.blue.shade800),
// //         filled: true,
// //         fillColor: Colors.grey.shade50,
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide.none,
// //         ),
// //         contentPadding: const EdgeInsets.symmetric(
// //           vertical: 14,
// //           horizontal: 16,
// //         ),
// //       ),
// //       style: const TextStyle(fontSize: 16),
// //       onChanged: (value) => setState(() => searchQuery = value),
// //     );
// //   }

// //   Widget _buildSummaryCard(String title, double amount, Color color) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: color.withOpacity(0.05),
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: color.withOpacity(0.2), width: 1),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.grey.withOpacity(0.1),
// //             spreadRadius: 1,
// //             blurRadius: 4,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       padding: const EdgeInsets.all(16),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Container(
// //                 padding: const EdgeInsets.all(6),
// //                 decoration: BoxDecoration(
// //                   color: color.withOpacity(0.1),
// //                   shape: BoxShape.circle,
// //                 ),
// //                 child: Icon(Icons.attach_money, size: 20, color: color),
// //               ),
// //               const SizedBox(width: 8),
// //               Text(
// //                 title,
// //                 style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 12),
// //           Text(
// //             '${amount.toStringAsFixed(2)} ريال',
// //             style: TextStyle(
// //               fontSize: 20,
// //               fontWeight: FontWeight.bold,
// //               color: color,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'dart:ui';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/dashboard_screen.dart';
// import 'package:su_hesapey25/drawer_menu.dart';

// class ShowroomAccountScreen extends StatefulWidget {
//   const ShowroomAccountScreen({super.key});

//   @override
//   _ShowroomAccountScreenState createState() => _ShowroomAccountScreenState();
// }

// class _ShowroomAccountScreenState extends State<ShowroomAccountScreen> {
//   final List<Map<String, dynamic>> transactions = [];
//   final Map<String, String> docIds = {};
//   String searchQuery = '';
//   int serialNumber = 1;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   bool isSaving = false;
//   bool showSuccessDialog = false;
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   // أضف متحكمات التمرير
//   final ScrollController _verticalScrollController = ScrollController();
//   final ScrollController _horizontalScrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     _loadTransactions();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     _verticalScrollController.dispose();
//     _horizontalScrollController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   Future<void> _loadTransactions() async {
//     try {
//       final querySnapshot =
//           await _firestore
//               .collection('showroom_transactions')
//               .orderBy('المسلسل', descending: false)
//               .get();

//       setState(() {
//         transactions.clear();
//         docIds.clear();
//         for (var doc in querySnapshot.docs) {
//           transactions.add(doc.data());
//           docIds[doc.id] = doc.id;
//         }
//         if (transactions.isNotEmpty) {
//           serialNumber = transactions.last['المسلسل'] + 1;
//         }
//       });
//     } catch (e) {
//       print('Error loading transactions: $e');
//     }
//   }

//   Future<void> generateShowroomPDF() async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() => _isGeneratingPdf = true);

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(
//           base: _arabicFont!,
//           bold: _arabicFont!,
//         ),
//       );

//       double totalCredit = transactions.fold<double>(
//         0,
//         (sum, item) => sum + (item['له'] ?? 0),
//       );
//       double totalDebit = transactions.fold<double>(
//         0,
//         (sum, item) => sum + (item['عليه'] ?? 0),
//       );
//       double balance = totalCredit - totalDebit;

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           build:
//               (context) => [
//                 pdfLib.Directionality(
//                   textDirection: pdfLib.TextDirection.rtl,
//                   child: pdfLib.Column(
//                     children: [
//                       pdfLib.Center(
//                         child: pdfLib.Text(
//                           'كشف حساب المعرض',
//                           style: pdfLib.TextStyle(
//                             fontSize: 24,
//                             fontWeight: pdfLib.FontWeight.bold,
//                             font: _arabicFont,
//                           ),
//                         ),
//                       ),
//                       pdfLib.SizedBox(height: 20),
//                       pdfLib.Row(
//                         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
//                         children:
//                             [
//                               _buildPdfSummaryCard(
//                                 'إجمالي المستحق له',
//                                 totalCredit,
//                                 PdfColors.green,
//                               ),
//                               _buildPdfSummaryCard(
//                                 'إجمالي المستحق عليه',
//                                 totalDebit,
//                                 PdfColors.red,
//                               ),
//                               _buildPdfSummaryCard(
//                                 'صافي الحساب',
//                                 balance,
//                                 balance >= 0 ? PdfColors.green : PdfColors.red,
//                               ),
//                             ].map((e) => e).toList(),
//                       ),
//                       pdfLib.SizedBox(height: 30),
//                       pdfLib.Text(
//                         'تفاصيل العمليات',
//                         style: pdfLib.TextStyle(
//                           fontSize: 22,
//                           fontWeight: pdfLib.FontWeight.bold,
//                           font: _arabicFont,
//                         ),
//                       ),
//                       _buildPdfTransactionsTable(),
//                     ],
//                   ),
//                 ),
//               ],
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'حساب_المعرض_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   pdfLib.Widget _buildPdfSummaryCard(
//     String title,
//     double amount,
//     PdfColor color,
//   ) {
//     return pdfLib.Container(
//       width: 180,
//       padding: const pdfLib.EdgeInsets.all(12),
//       decoration: pdfLib.BoxDecoration(
//         border: pdfLib.Border.all(color: color, width: 1),
//         borderRadius: pdfLib.BorderRadius.circular(8),
//       ),
//       child: pdfLib.Column(
//         mainAxisSize: pdfLib.MainAxisSize.min,
//         children: [
//           pdfLib.Text(
//             title,
//             style: pdfLib.TextStyle(
//               fontSize: 14,
//               font: _arabicFont,
//               color: color,
//             ),
//           ),
//           pdfLib.SizedBox(height: 8),
//           pdfLib.Text(
//             '${amount.toStringAsFixed(2)} ريال',
//             style: pdfLib.TextStyle(
//               fontSize: 16,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfTransactionsTable() {
//     return pdfLib.Table(
//       border: pdfLib.TableBorder.all(color: PdfColors.blue800, width: 1),
//       columnWidths: {
//         0: pdfLib.FlexColumnWidth(0.8),
//         1: pdfLib.FlexColumnWidth(1.5),
//         2: pdfLib.FlexColumnWidth(3.0),
//         3: pdfLib.FlexColumnWidth(1.5),
//         4: pdfLib.FlexColumnWidth(1.5),
//       },
//       children: [
//         pdfLib.TableRow(
//           decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//           children: [
//             _buildPdfHeaderCell('م'),
//             _buildPdfHeaderCell('التاريخ'),
//             _buildPdfHeaderCell('البيان'),
//             _buildPdfHeaderCell('له'),
//             _buildPdfHeaderCell('عليه'),
//           ],
//         ),
//         ...transactions
//             .map(
//               (transaction) => pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(transaction['المسلسل'].toString()),
//                   _buildPdfDataCell(transaction['التاريخ'].toString()),
//                   _buildPdfDataCell(transaction['البيان'].toString()),
//                   _buildPdfDataCell(
//                     '${transaction['له'].toStringAsFixed(2)}',
//                     PdfColors.green,
//                   ),
//                   _buildPdfDataCell(
//                     '${transaction['عليه'].toStringAsFixed(2)}',
//                     PdfColors.red,
//                   ),
//                 ],
//               ),
//             )
//             .toList(),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           fontSize: 14,
//           font: _arabicFont,
//           color: PdfColors.blue800,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text, [PdfColor? color]) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontSize: 12,
//           font: _arabicFont,
//           color: color ?? PdfColors.black,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   Future<void> _deleteTransaction(int index) async {
//     if (index < 0 || index >= transactions.length) return;

//     final docId = docIds.keys.elementAt(index);
//     final transaction = transactions[index];

//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('تأكيد الحذف'),
//             content: Text('هل تريد حذف عملية "${transaction['البيان']}"؟'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('إلغاء'),
//               ),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                 onPressed: () async {
//                   Navigator.pop(context);
//                   try {
//                     await _firestore
//                         .collection('showroom_transactions')
//                         .doc(docId)
//                         .delete();

//                     setState(() {
//                       transactions.removeAt(index);
//                       docIds.remove(docId);
//                     });

//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('تم حذف العملية بنجاح'),
//                         backgroundColor: Colors.green,
//                       ),
//                     );
//                   } catch (e) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text('❌ حدث خطأ أثناء الحذف: $e'),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                   }
//                 },
//                 child: const Text('حذف', style: TextStyle(color: Colors.white)),
//               ),
//             ],
//           ),
//     );
//   }

//   Future<void> _saveAllTransactions() async {
//     if (isSaving) return;

//     setState(() => isSaving = true);

//     try {
//       final batch = _firestore.batch();
//       final oldTransactions =
//           await _firestore.collection('showroom_transactions').get();

//       for (var doc in oldTransactions.docs) {
//         batch.delete(doc.reference);
//       }
//       await batch.commit();

//       for (var transaction in transactions) {
//         await _firestore.collection('showroom_transactions').add(transaction);
//       }

//       setState(() => showSuccessDialog = true);

//       await Future.delayed(const Duration(seconds: 1));

//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardScreen()),
//         );
//       }
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => isSaving = false);
//       }
//     }
//   }

//   void _addNewTransaction() {
//     TextEditingController dayController = TextEditingController();
//     TextEditingController monthController = TextEditingController();
//     TextEditingController yearController = TextEditingController();
//     TextEditingController descriptionController = TextEditingController();
//     TextEditingController creditController = TextEditingController();
//     TextEditingController debitController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (dialogContext, dialogSetState) {
//             return Dialog(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               elevation: 4,
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'إضافة عملية جديدة',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.blue.shade800,
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: dayController,
//                             decoration: InputDecoration(
//                               labelText: 'اليوم',
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 vertical: 12,
//                                 horizontal: 12,
//                               ),
//                             ),
//                             keyboardType: TextInputType.number,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: TextField(
//                             controller: monthController,
//                             decoration: InputDecoration(
//                               labelText: 'الشهر',
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 vertical: 12,
//                                 horizontal: 12,
//                               ),
//                             ),
//                             keyboardType: TextInputType.number,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: TextField(
//                             controller: yearController,
//                             decoration: InputDecoration(
//                               labelText: 'السنة',
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 vertical: 12,
//                                 horizontal: 12,
//                               ),
//                             ),
//                             keyboardType: TextInputType.number,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: descriptionController,
//                       decoration: InputDecoration(
//                         labelText: 'البيان',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 12,
//                           horizontal: 12,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: creditController,
//                       decoration: InputDecoration(
//                         labelText: 'له',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 12,
//                           horizontal: 12,
//                         ),
//                       ),
//                       keyboardType: TextInputType.number,
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: debitController,
//                       decoration: InputDecoration(
//                         labelText: 'عليه',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 12,
//                           horizontal: 12,
//                         ),
//                       ),
//                       keyboardType: TextInputType.number,
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(dialogContext),
//                           child: const Text(
//                             'إلغاء',
//                             style: TextStyle(fontSize: 16),
//                           ),
//                           style: TextButton.styleFrom(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 24,
//                               vertical: 12,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: () {
//                             if (descriptionController.text.isNotEmpty &&
//                                 (creditController.text.isNotEmpty ||
//                                     debitController.text.isNotEmpty)) {
//                               final newTransaction = {
//                                 'المسلسل': serialNumber++,
//                                 'التاريخ':
//                                     '${dayController.text}/${monthController.text}/${yearController.text}',
//                                 'البيان': descriptionController.text,
//                                 'له':
//                                     creditController.text.isEmpty
//                                         ? 0
//                                         : double.parse(creditController.text),
//                                 'عليه':
//                                     debitController.text.isEmpty
//                                         ? 0
//                                         : double.parse(debitController.text),
//                                 'timestamp': FieldValue.serverTimestamp(),
//                               };

//                               Navigator.pop(dialogContext);

//                               if (mounted) {
//                                 setState(() {
//                                   transactions.add(newTransaction);
//                                   searchQuery = '';
//                                 });
//                               }

//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: const Text(
//                                     'تمت إضافة العملية بنجاح',
//                                   ),
//                                   backgroundColor: Colors.green,
//                                   behavior: SnackBarBehavior.fixed,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(10),
//                                   ),
//                                 ),
//                               );
//                             }
//                           },
//                           child: const Text(
//                             'إضافة',
//                             style: TextStyle(fontSize: 16, color: Colors.white),
//                           ),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.blue.shade800,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 24,
//                               vertical: 12,
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     double totalCredit = transactions.fold<double>(
//       0,
//       (sum, item) => sum + (item['له'] ?? 0),
//     );
//     double totalDebit = transactions.fold<double>(
//       0,
//       (sum, item) => sum + (item['عليه'] ?? 0),
//     );
//     double balance = totalCredit - totalDebit;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'حساب المعرض',
//           style: TextStyle(color: Colors.white, fontSize: 22),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf, size: 28),
//             onPressed: generateShowroomPDF,
//             tooltip: 'إنشاء ملف PDF',
//           ),
//           IconButton(
//             icon: const Icon(Icons.save, size: 28),
//             onPressed: _saveAllTransactions,
//             tooltip: 'حفظ جميع العمليات',
//           ),
//         ],
//         elevation: 4,
//         leading: const BackButton(color: Colors.white),
//       ),
//       drawer: const DrawerMenu(),
//       body: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildSummaryCard(
//                         'إجمالي المستحق له',
//                         totalCredit,
//                         Colors.green,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: _buildSummaryCard(
//                         'إجمالي المستحق عليه',
//                         totalDebit,
//                         Colors.red,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: _buildSummaryCard(
//                         'صافى الحساب',
//                         balance,
//                         balance == 0
//                             ? Colors.black
//                             : (balance > 0 ? Colors.red : Colors.green),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 _buildSearchField(),
//                 const SizedBox(height: 16),
//                 Expanded(
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.grey.withOpacity(0.2),
//                           spreadRadius: 2,
//                           blurRadius: 8,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: _buildTransactionsTable(),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (isSaving || _isGeneratingPdf)
//             const Center(child: CircularProgressIndicator()),
//           if (showSuccessDialog) _buildSuccessDialog(),
//         ],
//       ),
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           FloatingActionButton(
//             onPressed: generateShowroomPDF,
//             heroTag: 'generate_pdf',
//             backgroundColor: Colors.red,
//             child: const Icon(Icons.picture_as_pdf, color: Colors.white),
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _saveAllTransactions,
//             heroTag: 'save_transactions',
//             backgroundColor: Colors.green,
//             child:
//                 isSaving
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Icon(Icons.save, color: Colors.white),
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: _addNewTransaction,
//             heroTag: 'add_transaction',
//             backgroundColor: Colors.blueAccent,
//             child: const Icon(Icons.add, color: Colors.white),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSuccessDialog() {
//     return Center(
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(15),
//           boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.check_circle, color: Colors.green, size: 50),
//             const SizedBox(height: 15),
//             const Text(
//               'تم الحفظ بنجاح ☺',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             const Text('سيتم الانتقال الآن...', style: TextStyle(fontSize: 16)),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed:
//                   () => Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const DashboardScreen(),
//                     ),
//                   ),
//               child: const Text('حسناً'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTransactionsTable() {
//     List<Map<String, dynamic>> filteredTransactions =
//         searchQuery.isEmpty
//             ? List.from(transactions)
//             : transactions
//                 .where(
//                   (t) => t['البيان'].toString().toLowerCase().contains(
//                     searchQuery.toLowerCase(),
//                   ),
//                 )
//                 .toList();

//     filteredTransactions.sort(
//       (a, b) => (a['المسلسل'] as int).compareTo(b['المسلسل'] as int),
//     );

//     if (filteredTransactions.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.receipt_long, size: 50, color: Colors.grey.shade400),
//             const SizedBox(height: 8),
//             Text(
//               'لا توجد عمليات مضافة',
//               style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
//             ),
//           ],
//         ),
//       );
//     }

//     return Container(
//       height: 500,
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.black, width: 1.5),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: ScrollConfiguration(
//         behavior: ScrollConfiguration.of(context).copyWith(
//           scrollbars: true,
//           dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
//         ),
//         child: Scrollbar(
//           controller: _verticalScrollController,
//           thumbVisibility: true,
//           child: SingleChildScrollView(
//             controller: _verticalScrollController,
//             scrollDirection: Axis.horizontal,
//             child: SizedBox(
//               width: 1200,
//               child: Scrollbar(
//                 controller: _horizontalScrollController,
//                 thumbVisibility: true,
//                 child: SingleChildScrollView(
//                   controller: _horizontalScrollController,
//                   scrollDirection: Axis.vertical,
//                   child: DataTable(
//                     columns: [
//                       DataColumn(
//                         label: Container(
//                           width: 100,
//                           padding: const EdgeInsets.all(12),
//                           child: const Center(
//                             child: Text(
//                               'م',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                                 color: Colors.blue,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Container(
//                           width: 200,
//                           padding: const EdgeInsets.all(12),
//                           child: const Center(
//                             child: Text(
//                               'التاريخ',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                                 color: Colors.blue,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Container(
//                           width: 400,
//                           padding: const EdgeInsets.all(12),
//                           child: const Center(
//                             child: Text(
//                               'البيان',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                                 color: Colors.blue,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Container(
//                           width: 200,
//                           padding: const EdgeInsets.all(12),
//                           child: const Center(
//                             child: Text(
//                               'له',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                                 color: Colors.blue,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Container(
//                           width: 200,
//                           padding: const EdgeInsets.all(12),
//                           child: const Center(
//                             child: Text(
//                               'عليه',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                                 color: Colors.blue,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Container(
//                           width: 100,
//                           padding: const EdgeInsets.all(12),
//                           child: const Center(
//                             child: Icon(
//                               Icons.delete,
//                               color: Colors.red,
//                               size: 30,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                     rows:
//                         filteredTransactions
//                             .map(
//                               (transaction) => DataRow(
//                                 cells: [
//                                   DataCell(
//                                     Container(
//                                       width: 100,
//                                       padding: const EdgeInsets.all(12),
//                                       decoration: const BoxDecoration(
//                                         border: Border(
//                                           right: BorderSide(
//                                             color: Colors.black,
//                                             width: 1.0,
//                                           ),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           transaction['المسلسل'].toString(),
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 22,
//                                             color: Colors.black,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   DataCell(
//                                     Container(
//                                       width: 200,
//                                       padding: const EdgeInsets.all(12),
//                                       decoration: const BoxDecoration(
//                                         border: Border(
//                                           right: BorderSide(
//                                             color: Colors.black,
//                                             width: 1.0,
//                                           ),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           transaction['التاريخ'],
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 22,
//                                             color: Colors.black,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   DataCell(
//                                     Container(
//                                       width: 400,
//                                       padding: const EdgeInsets.all(12),
//                                       decoration: const BoxDecoration(
//                                         border: Border(
//                                           right: BorderSide(
//                                             color: Colors.black,
//                                             width: 1.0,
//                                           ),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           transaction['البيان'],
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 22,
//                                             color: Colors.black,
//                                           ),
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   DataCell(
//                                     Container(
//                                       width: 200,
//                                       padding: const EdgeInsets.all(12),
//                                       decoration: const BoxDecoration(
//                                         border: Border(
//                                           right: BorderSide(
//                                             color: Colors.black,
//                                             width: 1.0,
//                                           ),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           '${transaction['له'].toStringAsFixed(2)} ريال',
//                                           style: TextStyle(
//                                             fontSize: 22,
//                                             color: Colors.green.shade700,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   DataCell(
//                                     Container(
//                                       width: 200,
//                                       padding: const EdgeInsets.all(12),
//                                       decoration: const BoxDecoration(
//                                         border: Border(
//                                           right: BorderSide(
//                                             color: Colors.black,
//                                             width: 1.0,
//                                           ),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           '${transaction['عليه'].toStringAsFixed(2)} ريال',
//                                           style: TextStyle(
//                                             fontSize: 22,
//                                             color: Colors.red.shade700,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   DataCell(
//                                     Container(
//                                       padding: const EdgeInsets.all(12),
//                                       child: Center(
//                                         child: IconButton(
//                                           icon: const Icon(
//                                             Icons.delete,
//                                             color: Colors.red,
//                                             size: 30,
//                                           ),
//                                           onPressed:
//                                               () => _deleteTransaction(
//                                                 transactions.indexOf(
//                                                   transaction,
//                                                 ),
//                                               ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             )
//                             .toList(),
//                     dataRowHeight: 60,
//                     headingRowHeight: 70,
//                     headingRowColor: MaterialStateColor.resolveWith(
//                       (states) => Colors.blue.shade50,
//                     ),
//                     dividerThickness: 1.5,
//                     horizontalMargin: 0,
//                     columnSpacing: 0,
//                     border: TableBorder(
//                       horizontalInside: BorderSide(
//                         color: Colors.black,
//                         width: 1.0,
//                       ),
//                       verticalInside: BorderSide(
//                         color: Colors.black,
//                         width: 1.0,
//                       ),
//                       top: BorderSide(color: Colors.black, width: 1.5),
//                       bottom: BorderSide(color: Colors.black, width: 1.5),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSearchField() {
//     return TextField(
//       decoration: InputDecoration(
//         hintText: 'ابحث في العمليات...',
//         hintStyle: TextStyle(color: Colors.grey.shade500),
//         prefixIcon: Icon(Icons.search, color: Colors.blue.shade800),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         contentPadding: const EdgeInsets.symmetric(
//           vertical: 14,
//           horizontal: 16,
//         ),
//       ),
//       style: const TextStyle(fontSize: 16),
//       onChanged: (value) => setState(() => searchQuery = value),
//     );
//   }

//   Widget _buildSummaryCard(String title, double amount, Color color) {
//     return Container(
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.2), width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             spreadRadius: 1,
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(Icons.attach_money, size: 20, color: color),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 title,
//                 style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(
//             '${amount.toStringAsFixed(2)} ريال',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/dashboard_screen.dart';
import 'package:su_hesapey25/drawer_menu.dart';

class ShowroomAccountScreen extends StatefulWidget {
  const ShowroomAccountScreen({super.key});

  @override
  _ShowroomAccountScreenState createState() => _ShowroomAccountScreenState();
}

class _ShowroomAccountScreenState extends State<ShowroomAccountScreen> {
  final List<Map<String, dynamic>> incomeTransactions = [];
  final List<Map<String, dynamic>> expenseTransactions = [];
  final Map<String, String> docIds = {};
  String searchQuery = '';
  int serialNumber = 1;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isSaving = false;
  bool showSuccessDialog = false;
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _loadArabicFont();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
    } catch (e) {
      debugPrint('Failed to load font: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
    }
  }

  Future<void> _loadTransactions() async {
    try {
      final querySnapshot =
          await _firestore
              .collection('showroom_transactions')
              .orderBy('المسلسل', descending: false)
              .get();

      setState(() {
        incomeTransactions.clear();
        expenseTransactions.clear();
        docIds.clear();

        for (var doc in querySnapshot.docs) {
          final transaction = doc.data();
          transaction['id'] = doc.id; // إضافة حقل الـ ID للتعامل معه لاحقًا
          docIds[doc.id] = doc.id; // تخزين الـ ID في الماب

          if ((transaction['له'] ?? 0) > 0) {
            incomeTransactions.add(transaction);
          } else if ((transaction['عليه'] ?? 0) > 0) {
            expenseTransactions.add(transaction);
          }
        }

        // تحديث رقم المسلسل
        final lastIncome =
            incomeTransactions.isNotEmpty
                ? incomeTransactions.last['المسلسل']
                : 0;
        final lastExpense =
            expenseTransactions.isNotEmpty
                ? expenseTransactions.last['المسلسل']
                : 0;
        serialNumber =
            (lastIncome > lastExpense ? lastIncome : lastExpense) + 1;
      });
    } catch (e) {
      debugPrint('Error loading transactions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ في جلب البيانات: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> generateShowroomPDF() async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() => _isGeneratingPdf = true);

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(
          base: _arabicFont!,
          bold: _arabicFont!,
        ),
      );

      double totalIncome = incomeTransactions.fold<double>(
        0,
        (sum, item) => sum + (item['له'] ?? 0),
      );
      double totalExpense = expenseTransactions.fold<double>(
        0,
        (sum, item) => sum + (item['عليه'] ?? 0),
      );
      double balance = totalIncome - totalExpense;

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Column(
                    children: [
                      pdfLib.Center(
                        child: pdfLib.Text(
                          'كشف حساب المعرض',
                          style: pdfLib.TextStyle(
                            fontSize: 24,
                            fontWeight: pdfLib.FontWeight.bold,
                            font: _arabicFont,
                          ),
                        ),
                      ),
                      pdfLib.Center(
                        child: pdfLib.Column(
                          children: [
                            _buildPdfSummaryRow(
                              'إجمالي المستحق له',
                              totalIncome,
                              PdfColors.green,
                            ),
                            _buildPdfSummaryRow(
                              ' اجمالى المستحق عليه ',
                              totalExpense,
                              PdfColors.red,
                            ),
                            _buildPdfSummaryRow(
                              'صافي الحساب',
                              balance,
                              balance >= 0 ? PdfColors.green : PdfColors.red,
                            ),
                          ],
                        ),
                      ),

                      pdfLib.SizedBox(height: 30),

                      // جدولين متلاصقين
                      pdfLib.Row(
                        children: [
                          // جدول الإيرادات (له)
                          _buildIncomeTablePdf(),

                          // خط فاصل بين الجدولين
                          pdfLib.Container(width: 1, color: PdfColors.black),

                          // جدول المصروفات (عليه)
                          _buildExpenseTablePdf(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'حساب_المعرض_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  pdfLib.Widget _buildPdfSummaryRow(
    String title,
    double amount,
    PdfColor color,
  ) {
    return pdfLib.Container(
      width: 300,
      margin: pdfLib.EdgeInsets.symmetric(vertical: 4),
      child: pdfLib.Row(
        mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
        children: [
          pdfLib.Text(
            title,
            style: pdfLib.TextStyle(
              fontSize: 16,
              font: _arabicFont,
              color: color,
            ),
          ),
          pdfLib.Text(
            amount.toStringAsFixed(2),
            style: pdfLib.TextStyle(
              fontSize: 16,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // دالة لبناء جدول الإيرادات (له)
  pdfLib.Widget _buildIncomeTablePdf() {
    return pdfLib.Expanded(
      child: pdfLib.Table(
        border: pdfLib.TableBorder(
          left: pdfLib.BorderSide(color: PdfColors.green),
          right: pdfLib.BorderSide(color: PdfColors.green),
          top: pdfLib.BorderSide(color: PdfColors.green),
          bottom: pdfLib.BorderSide(color: PdfColors.green),
          verticalInside: pdfLib.BorderSide(color: PdfColors.green),
          horizontalInside: pdfLib.BorderSide(color: PdfColors.green),
        ),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1.5), // المبلغ
          1: pdfLib.FlexColumnWidth(3.0), // البيان
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.green100),
            children: [
              _buildPdfHeaderCell('المبلغ', PdfColors.green),
              _buildPdfHeaderCell('البيان', PdfColors.green),
            ],
          ),
          ...incomeTransactions.map((transaction) {
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  transaction['له'].toStringAsFixed(2),
                  PdfColors.black,
                ),
                _buildPdfDataCell(
                  transaction['البيان'].toString(),
                  PdfColors.black,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  // دالة لبناء جدول المصروفات (عليه)
  pdfLib.Widget _buildExpenseTablePdf() {
    return pdfLib.Expanded(
      child: pdfLib.Table(
        border: pdfLib.TableBorder(
          left: pdfLib.BorderSide(color: PdfColors.red),
          right: pdfLib.BorderSide(color: PdfColors.black),
          top: pdfLib.BorderSide(color: PdfColors.red),
          bottom: pdfLib.BorderSide(color: PdfColors.red),
          verticalInside: pdfLib.BorderSide(color: PdfColors.red),
          horizontalInside: pdfLib.BorderSide(color: PdfColors.red),
        ),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1.5), // المبلغ
          1: pdfLib.FlexColumnWidth(3.0), // البيان
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.red100),
            children: [
              _buildPdfHeaderCell('المبلغ', PdfColors.red),
              _buildPdfHeaderCell('البيان', PdfColors.red),
            ],
          ),
          ...expenseTransactions.map((transaction) {
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  transaction['عليه'].toStringAsFixed(2),
                  PdfColors.black,
                ),
                _buildPdfDataCell(
                  transaction['البيان'].toString(),
                  PdfColors.black,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  // تعديل دالة بناء خلية العنوان لتقبل اللون
  pdfLib.Widget _buildPdfHeaderCell(String text, [PdfColor? color]) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          fontSize: 14,
          font: _arabicFont,
          color: color ?? PdfColors.blue800,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  // دالة بناء خلية البيانات (موجودة بالفعل)
  pdfLib.Widget _buildPdfDataCell(String text, [PdfColor? color]) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontSize: 12,
          font: _arabicFont,
          color: color ?? PdfColors.black,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  Future<void> _deleteTransaction(int index, bool isIncome) async {
    try {
      final transactions = isIncome ? incomeTransactions : expenseTransactions;
      if (index < 0 || index >= transactions.length) return;

      final transaction = transactions[index];
      final docId = docIds.keys.firstWhere(
        (id) => docIds[id] == transaction['id'],
        orElse: () => '',
      );

      // التحقق من وجود معرف المستند
      if (docId.isEmpty) {
        throw Exception('معرف المستند غير موجود');
      }

      await _firestore.collection('showroom_transactions').doc(docId).delete();

      setState(() {
        if (isIncome) {
          incomeTransactions.removeAt(index);
        } else {
          expenseTransactions.removeAt(index);
        }
        docIds.remove(docId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف العملية بنجاح'),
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
      debugPrint('Error deleting transaction: $e');
    }
  }

  Future<void> _saveAllTransactions() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final batch = _firestore.batch();
      final oldTransactions =
          await _firestore.collection('showroom_transactions').get();

      for (var doc in oldTransactions.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      for (var transaction in [...incomeTransactions, ...expenseTransactions]) {
        await _firestore.collection('showroom_transactions').add(transaction);
      }

      setState(() => showSuccessDialog = true);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
      }
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void _addNewTransaction() {
    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    bool isIncome = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'إضافة عملية جديدة',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: dayController,
                            decoration: InputDecoration(
                              labelText: 'اليوم',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: monthController,
                            decoration: InputDecoration(
                              labelText: 'الشهر',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: yearController,
                            decoration: InputDecoration(
                              labelText: 'السنة',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: 'البيان',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountController,
                            decoration: InputDecoration(
                              labelText: 'المبلغ',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ToggleButtons(
                          isSelected: [isIncome, !isIncome],
                          onPressed: (index) {
                            dialogSetState(() {
                              isIncome = index == 0;
                            });
                          },
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('له', style: TextStyle(fontSize: 16)),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'عليه',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                          borderRadius: BorderRadius.circular(10),
                          selectedColor: Colors.white,
                          fillColor: Colors.blue.shade800,
                          color: Colors.blue.shade800,
                          constraints: const BoxConstraints(
                            minHeight: 50,
                            minWidth: 100,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text(
                            'إلغاء',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (descriptionController.text.isNotEmpty &&
                                amountController.text.isNotEmpty) {
                              final newTransaction = {
                                'المسلسل': serialNumber++,
                                'التاريخ':
                                    '${dayController.text}/${monthController.text}/${yearController.text}',
                                'البيان': descriptionController.text,
                                'له':
                                    isIncome
                                        ? double.parse(amountController.text)
                                        : 0,
                                'عليه':
                                    !isIncome
                                        ? double.parse(amountController.text)
                                        : 0,
                                'timestamp': FieldValue.serverTimestamp(),
                              };

                              Navigator.pop(dialogContext);
                              if (mounted) {
                                setState(() {
                                  if (isIncome) {
                                    incomeTransactions.add(newTransaction);
                                  } else {
                                    expenseTransactions.add(newTransaction);
                                  }
                                });
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'تمت إضافة العملية بنجاح',
                                  ),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.fixed,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text(
                            'إضافة',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade800,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ... (بقية الكود كما هو)
  Widget _buildTransactionsTable(
    List<Map<String, dynamic>> transactions,
    bool isIncome,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isIncome ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
                border: const Border(
                  // bottom: BorderSide(color: Colors.black, width: 1),
                ),
              ),
              child: Row(
                children: [
                  // التاريخ - يأخذ المساحة حسب المحتوى
                  Flexible(
                    fit: FlexFit.loose,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          // right: BorderSide(color: Colors.black, width: 1),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'التاريخ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                isIncome
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // البيان - يأخذ المساحة المتبقية
                  Expanded(
                    flex: 3,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          // right: BorderSide(color: Colors.black, width: 1),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'البيان',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                isIncome
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // المبلغ - عرض ثابت 65
                  SizedBox(
                    width: 100,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          // right: BorderSide(color: Colors.black, width: 1),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          isIncome ? 'له' : 'عليه',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                isIncome
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // التعديل - عرض ثابت 50
                  SizedBox(
                    width: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          // right: BorderSide(color: Colors.black, width: 1),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'تعديل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                isIncome
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // الحذف - عرض ثابت 50
                  SizedBox(
                    width: 50,
                    child: Center(
                      child: Text(
                        'حذف',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              isIncome
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Data Rows
            Expanded(
              child:
                  transactions.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 50,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'لا توجد عمليات مضافة',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                      : ListView.builder(
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final transaction = transactions[index];
                          bool isEditing = transaction['isEditing'] ?? false;

                          return Container(
                            decoration: BoxDecoration(
                              border: const Border(
                                bottom: BorderSide(
                                  color: Colors.black,
                                  width: 1,
                                ),
                              ),
                              color:
                                  index.isEven
                                      ? Colors.grey.shade50
                                      : Colors.white,
                            ),
                            child:
                                isEditing
                                    ? _buildEditRow(
                                      transaction,
                                      index,
                                      isIncome,
                                    )
                                    : _buildViewRow(
                                      transaction,
                                      index,
                                      isIncome,
                                    ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewRow(
    Map<String, dynamic> transaction,
    int index,
    bool isIncome,
  ) {
    return Row(
      children: [
        // التاريخ - يأخذ المساحة حسب المحتوى
        Flexible(
          fit: FlexFit.loose,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Center(
                child: Text(
                  transaction['التاريخ'].toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        // البيان - يأخذ المساحة المتبقية
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Center(
                child: Text(
                  transaction['البيان'].toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        // المبلغ - عرض ثابت 100
        SizedBox(
          width: 100,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Text(
                  isIncome
                      ? formatNumber(transaction['له']) // تنسيق "له"
                      : formatNumber(transaction['عليه']), // تنسيق "عليه"
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        // التعديل - عرض ثابت 50
        SizedBox(
          width: 50,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: IconButton(
              icon: const Icon(Icons.edit, size: 20),
              color: Colors.blue,
              onPressed: () => _toggleEditMode(index, isIncome),
            ),
          ),
        ),
        // الحذف - عرض ثابت 50
        SizedBox(
          width: 50,
          child: IconButton(
            icon: const Icon(Icons.delete, size: 20),
            color: Colors.red,
            onPressed:
                () => _confirmDeleteTransaction(context, index, isIncome),
          ),
        ),
      ],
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

  Widget _buildEditRow(
    Map<String, dynamic> transaction,
    int index,
    bool isIncome,
  ) {
    TextEditingController dateController = TextEditingController(
      text: transaction['التاريخ'].toString(),
    );
    TextEditingController descriptionController = TextEditingController(
      text: transaction['البيان'].toString(),
    );
    TextEditingController amountController = TextEditingController(
      text: (isIncome ? transaction['له'] : transaction['عليه'])
          .toStringAsFixed(2),
    );

    return Row(
      children: [
        // التاريخ - يأخذ المساحة حسب المحتوى
        Flexible(
          fit: FlexFit.loose,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: dateController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (value) => transaction['التاريخ'] = value,
              ),
            ),
          ),
        ),
        // البيان - يأخذ المساحة المتبقية
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: descriptionController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (value) => transaction['البيان'] = value,
              ),
            ),
          ),
        ),
        // المبلغ - عرض ثابت 100
        SizedBox(
          width: 100,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: amountController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (value) {
                  double? amount = double.tryParse(value);
                  if (amount != null) {
                    if (isIncome) {
                      transaction['له'] = amount;
                      transaction['عليه'] = 0;
                    } else {
                      transaction['عليه'] = amount;
                      transaction['له'] = 0;
                    }
                  }
                },
              ),
            ),
          ),
        ),
        // حفظ - عرض ثابت 50
        SizedBox(
          width: 50,
          child: Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.black, width: 1)),
            ),
            child: IconButton(
              icon: const Icon(Icons.check, size: 20),
              color: Colors.green,
              onPressed: () => _toggleEditMode(index, isIncome),
            ),
          ),
        ),
        // إلغاء - عرض ثابت 50
        SizedBox(
          width: 50,
          child: IconButton(
            icon: const Icon(Icons.close, size: 20),
            color: Colors.red,
            onPressed: () => _cancelEdit(index, isIncome),
          ),
        ),
      ],
    );
  }

  void _toggleEditMode(int index, bool isIncome) {
    setState(() {
      final transactions = isIncome ? incomeTransactions : expenseTransactions;
      if (index >= 0 && index < transactions.length) {
        transactions[index]['isEditing'] =
            !(transactions[index]['isEditing'] ?? false);
      }
    });
  }

  void _cancelEdit(int index, bool isIncome) {
    setState(() {
      final transactions = isIncome ? incomeTransactions : expenseTransactions;
      if (index >= 0 && index < transactions.length) {
        transactions[index]['isEditing'] = false;
        // يمكنك هنا استعادة القيم الأصلية إذا كنت تحتفظ بنسخة منها
      }
    });
  }

  // ... (بقية الكود كما هو)

  Future<void> _confirmDeleteTransaction(
    BuildContext context,
    int index,
    bool isIncome,
  ) async {
    final transactions = isIncome ? incomeTransactions : expenseTransactions;
    if (index < 0 || index >= transactions.length) return;

    final transaction = transactions[index];

    // التحقق من وجود معرف المستند
    if (transaction['id'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ لا يمكن حذف هذه العملية - المعرف غير موجود'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: Text(
              'هل أنت متأكد من حذف العملية "${transaction['البيان']}"؟',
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
                  await _deleteTransaction(index, isIncome);
                },
                child: const Text('حذف', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  Widget _buildTableHeaderCell(String text, double flex, bool isIncome) {
    return Expanded(
      flex: (flex * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        // decoration: BoxDecoration(
        //   border: Border(
        //     right: BorderSide(color: Colors.grey.shade400, width: 1),
        //   ),
        // ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isIncome ? Colors.green.shade800 : Colors.red.shade800,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildTableCell(
    String text,
    double flex,
    bool isIncome, {
    bool amount = false,
  }) {
    return Expanded(
      flex: (flex * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: Colors.black87, width: 1)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color:
                amount
                    ? (isIncome ? Colors.green.shade700 : Colors.red.shade700)
                    : Colors.black,
            fontWeight: amount ? FontWeight.w900 : FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String formattedValue, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.attach_money, size: 20, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$formattedValue ريال', // استخدام القيمة المنسقة مباشرة
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalIncome = incomeTransactions.fold<double>(
      0,
      (sum, item) => sum + (item['له'] ?? 0),
    );
    double totalExpense = expenseTransactions.fold<double>(
      0,
      (sum, item) => sum + (item['عليه'] ?? 0),
    );
    double balance = totalIncome - totalExpense;

    // تنسيق الأرقام
    String formattedIncome = formatNumber(totalIncome);
    String formattedExpense = formatNumber(totalExpense);
    String formattedBalance = formatNumber(balance);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'حساب المعرض',
          style: TextStyle(color: Colors.yellow, fontSize: 30),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),

        elevation: 4,
        leading: const BackButton(color: Colors.white),
      ),
      drawer: const DrawerMenu(),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        'إجمالي المستحق له',
                        formattedIncome,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'صافى الحساب',
                        formattedBalance,
                        balance == 0
                            ? Colors.black
                            : (balance > 0 ? Colors.green : Colors.red),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'إجمالي المستحق عليه',
                        formattedExpense,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTransactionsTable(incomeTransactions, true),
                      _buildTransactionsTable(expenseTransactions, false),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isSaving || _isGeneratingPdf)
            const Center(child: CircularProgressIndicator()),
          if (showSuccessDialog)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10),
                  ],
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
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed:
                          () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DashboardScreen(),
                            ),
                          ),
                      child: const Text('حسناً'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'Pdf',
            backgroundColor: Colors.red,
            onPressed: generateShowroomPDF,
            tooltip: '  انشاء ملف ',
            child: Icon(Icons.picture_as_pdf, color: Colors.white),
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'save_button',
            backgroundColor: Colors.green,
            onPressed: _saveAllTransactions,
            tooltip: 'حفظ العمليات',
            child: Icon(Icons.save, color: Colors.white),
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'Add',
            backgroundColor: Colors.blue.shade800,
            onPressed: _addNewTransaction,
            tooltip: 'اضافة عملية جديدة',
            child: Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
