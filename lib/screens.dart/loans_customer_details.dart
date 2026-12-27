// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:intl/intl.dart';

// // // class LoanDetailsScreen extends StatefulWidget {
// // //   final String loanId;
// // //   final String customerName;

// // //   const LoanDetailsScreen({
// // //     super.key,
// // //     required this.loanId,
// // //     required this.customerName,
// // //   });

// // //   @override
// // //   _LoanDetailsScreenState createState() => _LoanDetailsScreenState();
// // // }

// // // class _LoanDetailsScreenState extends State<LoanDetailsScreen> {
// // //   final List<Map<String, dynamic>> payments = [];
// // //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// // //   double totalPaid = 0;
// // //   double remainingAmount = 0;
// // //   Map<String, dynamic> loanData = {};
// // //   bool _isEditing = false;
// // //   TextEditingController _amountController = TextEditingController();
// // //   TextEditingController _loanDateController = TextEditingController();
// // //   TextEditingController _paymentDateController = TextEditingController();
// // //   TextEditingController _notesController = TextEditingController();
// // //   TextEditingController _idNumberController = TextEditingController(); // ✅ جديد

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadLoanData();
// // //     _loadPayments();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _amountController.dispose();
// // //     _loanDateController.dispose();
// // //     _paymentDateController.dispose();
// // //     _notesController.dispose();
// // //     _idNumberController.dispose(); // ✅
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadLoanData() async {
// // //     try {
// // //       DocumentSnapshot doc =
// // //           await _firestore.collection('loans').doc(widget.loanId).get();
// // //       if (doc.exists) {
// // //         setState(() {
// // //           loanData = doc.data() as Map<String, dynamic>;
// // //           _amountController.text = (loanData['amount'] ?? 0).toString();
// // //           _loanDateController.text = loanData['loan_date'] ?? '';
// // //           _paymentDateController.text = loanData['payment_start_date'] ?? '';
// // //           _notesController.text = loanData['notes'] ?? '';
// // //           // ✅ تحميل رقم الهوية
// // //           _idNumberController.text = loanData['id_number'] ?? '';
// // //           _calculateRemaining();
// // //         });
// // //       }
// // //     } catch (e) {
// // //       print('Error loading loan data: $e');
// // //     }
// // //   }

// // //   Future<void> _loadPayments() async {
// // //     try {
// // //       QuerySnapshot querySnapshot =
// // //           await _firestore
// // //               .collection('loans')
// // //               .doc(widget.loanId)
// // //               .collection('payments')
// // //               .orderBy('payment_date', descending: false)
// // //               .get();

// // //       setState(() {
// // //         payments.clear();
// // //         totalPaid = 0;

// // //         for (var doc in querySnapshot.docs) {
// // //           Map<String, dynamic> paymentData = doc.data() as Map<String, dynamic>;
// // //           payments.add({
// // //             'amount': paymentData['amount'],
// // //             'payment_date': paymentData['payment_date'],
// // //             'notes': paymentData['notes'] ?? '',
// // //           });
// // //           totalPaid += (paymentData['amount'] ?? 0);
// // //         }

// // //         _calculateRemaining();
// // //       });
// // //     } catch (e) {
// // //       print('Error loading payments: $e');
// // //     }
// // //   }

// // //   void _calculateRemaining() {
// // //     setState(() {
// // //       remainingAmount = (loanData['amount'] ?? 0) - totalPaid;
// // //     });
// // //   }

// // //   void _toggleEditing() {
// // //     setState(() {
// // //       _isEditing = !_isEditing;
// // //     });
// // //   }

// // //   Future<void> _saveLoanData() async {
// // //     try {
// // //       showDialog(
// // //         context: context,
// // //         barrierDismissible: false,
// // //         builder: (context) => Center(child: CircularProgressIndicator()),
// // //       );

// // //       await _firestore.collection('loans').doc(widget.loanId).update({
// // //         'amount': double.tryParse(_amountController.text) ?? 0,
// // //         'loan_date': _loanDateController.text,
// // //         'payment_start_date': _paymentDateController.text,
// // //         'notes': _notesController.text,
// // //         'id_number': _idNumberController.text, // ✅ حفظ رقم الهوية
// // //         'search': _idNumberController.text, // ✅ حفظ للبحث
// // //         'last_update': DateFormat('yyyy-MM-dd').format(DateTime.now()),
// // //       });

// // //       Navigator.of(context).pop();

// // //       setState(() {
// // //         loanData = {
// // //           ...loanData,
// // //           'amount': double.tryParse(_amountController.text) ?? 0,
// // //           'loan_date': _loanDateController.text,
// // //           'payment_start_date': _paymentDateController.text,
// // //           'notes': _notesController.text,
// // //           'id_number': _idNumberController.text, // ✅ تحديث محلي
// // //           'search': _idNumberController.text,
// // //         };
// // //         _calculateRemaining();
// // //       });

// // //       _showSuccessDialog('تم حفظ بيانات القرض بنجاح');
// // //       _toggleEditing();
// // //     } catch (e) {
// // //       Navigator.of(context).pop();
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
// // //     }
// // //   }

// // //   void _showSuccessDialog(String message) {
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
// // //                     message,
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

// // //   Future<DateTime?> _selectDate(
// // //     BuildContext context,
// // //     TextEditingController controller,
// // //   ) async {
// // //     final DateTime? picked = await showDatePicker(
// // //       context: context,
// // //       initialDate: DateTime.now(),
// // //       firstDate: DateTime(2000),
// // //       lastDate: DateTime(2100),
// // //       builder: (BuildContext context, Widget? child) {
// // //         return Theme(
// // //           data: ThemeData.light().copyWith(
// // //             colorScheme: ColorScheme.light(
// // //               primary: Colors.blue.shade800,
// // //               onPrimary: Colors.white,
// // //               surface: Colors.white,
// // //               onSurface: Colors.black,
// // //             ),
// // //             dialogBackgroundColor: Colors.white,
// // //           ),
// // //           child: child!,
// // //         );
// // //       },
// // //     );

// // //     if (picked != null) {
// // //       controller.text = DateFormat('yyyy-MM-dd').format(picked);
// // //       return picked;
// // //     }
// // //     return null;
// // //   }

// // //   int _convertArabicMonthToNumber(String month) {
// // //     Map<String, int> arabicMonths = {
// // //       "محرم": 1,
// // //       "صفر": 2,
// // //       "ربيع الأول": 3,
// // //       "ربيع الثاني": 4,
// // //       "جمادى الأولى": 5,
// // //       "جمادى الآخرة": 6,
// // //       "رجب": 7,
// // //       "شعبان": 8,
// // //       "رمضان": 9,
// // //       "شوال": 10,
// // //       "ذو القعدة": 11,
// // //       "ذو الحجة": 12,
// // //     };
// // //     return arabicMonths[month] ?? 0;
// // //   }

// // //   Future<void> _showManualDateInputDialog(
// // //     BuildContext context,
// // //     TextEditingController controller,
// // //   ) async {
// // //     TextEditingController dayController = TextEditingController();
// // //     TextEditingController monthController = TextEditingController();
// // //     TextEditingController yearController = TextEditingController();

// // //     await showDialog(
// // //       context: context,
// // //       builder: (context) {
// // //         return AlertDialog(
// // //           title: Text("أدخل تاريخ السداد يدويًا", textAlign: TextAlign.center),
// // //           content: Column(
// // //             mainAxisSize: MainAxisSize.min,
// // //             children: [
// // //               TextField(
// // //                 controller: dayController,
// // //                 decoration: InputDecoration(
// // //                   labelText: "اليوم (رقم)",
// // //                   border: OutlineInputBorder(),
// // //                 ),
// // //                 keyboardType: TextInputType.number,
// // //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// // //                 textAlign: TextAlign.center,
// // //               ),
// // //               SizedBox(height: 10),
// // //               TextField(
// // //                 controller: monthController,
// // //                 decoration: InputDecoration(
// // //                   labelText: "الشهر (اسم أو رقم)",
// // //                   border: OutlineInputBorder(),
// // //                   hintText: "مثال: ربيع الأول أو 3",
// // //                 ),
// // //                 textAlign: TextAlign.center,
// // //               ),
// // //               SizedBox(height: 10),
// // //               TextField(
// // //                 controller: yearController,
// // //                 decoration: InputDecoration(
// // //                   labelText: "السنة (رقم)",
// // //                   border: OutlineInputBorder(),
// // //                 ),
// // //                 keyboardType: TextInputType.number,
// // //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// // //                 textAlign: TextAlign.center,
// // //               ),
// // //             ],
// // //           ),
// // //           actions: [
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // //               children: [
// // //                 TextButton(
// // //                   onPressed: () => Navigator.pop(context),
// // //                   child: Text("إلغاء", style: TextStyle(color: Colors.red)),
// // //                 ),
// // //                 TextButton(
// // //                   onPressed: () {
// // //                     final date = _parseManualDate(
// // //                       dayController.text,
// // //                       monthController.text,
// // //                       yearController.text,
// // //                     );

// // //                     if (date != null) {
// // //                       controller.text = DateFormat('yyyy-MM-dd').format(date);
// // //                       Navigator.pop(context);
// // //                     } else {
// // //                       ScaffoldMessenger.of(context).showSnackBar(
// // //                         SnackBar(
// // //                           content: Text(
// // //                             "⚠️ تاريخ غير صحيح. يرجى التحقق من المدخلات",
// // //                           ),
// // //                         ),
// // //                       );
// // //                     }
// // //                   },
// // //                   child: Text(
// // //                     "حفظ",
// // //                     style: TextStyle(color: Colors.blue.shade800),
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ],
// // //         );
// // //       },
// // //     );
// // //   }

// // //   DateTime? _parseManualDate(String day, String month, String year) {
// // //     try {
// // //       int dayInt = int.tryParse(day) ?? 0;
// // //       int monthInt = int.tryParse(month) ?? _convertArabicMonthToNumber(month);
// // //       int yearInt = int.tryParse(year) ?? 0;

// // //       if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
// // //         return DateTime(yearInt, monthInt, dayInt);
// // //       }
// // //       return null;
// // //     } catch (e) {
// // //       return null;
// // //     }
// // //   }

// // //   Widget _buildDateField(
// // //     String label,
// // //     TextEditingController controller, {
// // //     Function(String)? onChanged,
// // //   }) {
// // //     return TextFormField(
// // //       controller: controller,
// // //       decoration: InputDecoration(
// // //         labelText: label,
// // //         border: OutlineInputBorder(),
// // //         suffixIcon: Row(
// // //           mainAxisSize: MainAxisSize.min,
// // //           children: [
// // //             IconButton(
// // //               icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
// // //               onPressed: () async {
// // //                 final date = await _selectDate(context, controller);
// // //                 if (date != null && onChanged != null) {
// // //                   onChanged(controller.text);
// // //                 }
// // //               },
// // //             ),
// // //             IconButton(
// // //               icon: Icon(Icons.edit, color: Colors.blue.shade800),
// // //               onPressed: () async {
// // //                 await _showManualDateInputDialog(context, controller);
// // //                 if (onChanged != null) {
// // //                   onChanged(controller.text);
// // //                 }
// // //               },
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //       readOnly: true,
// // //       textAlign: TextAlign.right,
// // //     );
// // //   }

// // //   void _addNewPayment() {
// // //     TextEditingController amountController = TextEditingController();
// // //     TextEditingController dateController = TextEditingController(
// // //       text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
// // //     );
// // //     TextEditingController notesController = TextEditingController();

// // //     showDialog(
// // //       context: context,
// // //       builder: (context) {
// // //         return AlertDialog(
// // //           title: Text('إضافة سداد جديد', textAlign: TextAlign.center),
// // //           content: SingleChildScrollView(
// // //             child: Column(
// // //               mainAxisSize: MainAxisSize.min,
// // //               children: [
// // //                 TextField(
// // //                   controller: amountController,
// // //                   decoration: InputDecoration(
// // //                     labelText: 'المبلغ ',
// // //                     border: OutlineInputBorder(),
// // //                     hintText: 'إذا تركت فارغًا، سيتم تسجيل السداد بدون مبلغ',
// // //                   ),
// // //                   keyboardType: TextInputType.numberWithOptions(decimal: true),
// // //                   textAlign: TextAlign.right,
// // //                 ),
// // //                 SizedBox(height: 10),
// // //                 _buildDateField('تاريخ السداد ', dateController),
// // //                 SizedBox(height: 10),
// // //                 TextField(
// // //                   controller: notesController,
// // //                   decoration: InputDecoration(
// // //                     labelText: 'ملاحظات إضافية (اختياري)',
// // //                     border: OutlineInputBorder(),
// // //                   ),
// // //                   textAlign: TextAlign.right,
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           actions: [
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // //               children: [
// // //                 TextButton(
// // //                   onPressed: () => Navigator.pop(context),
// // //                   child: Text('إلغاء', style: TextStyle(color: Colors.red)),
// // //                 ),
// // //                 ElevatedButton(
// // //                   style: ElevatedButton.styleFrom(
// // //                     backgroundColor: Colors.green,
// // //                     padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
// // //                   ),
// // //                   onPressed: () async {
// // //                     try {
// // //                       final amount =
// // //                           amountController.text.isEmpty
// // //                               ? 0
// // //                               : double.parse(amountController.text);

// // //                       final paymentDate =
// // //                           dateController.text.isEmpty
// // //                               ? DateFormat('yyyy-MM-dd').format(DateTime.now())
// // //                               : dateController.text;

// // //                       await _firestore
// // //                           .collection('loans')
// // //                           .doc(widget.loanId)
// // //                           .collection('payments')
// // //                           .add({
// // //                             'amount': amount,
// // //                             'payment_date': paymentDate,
// // //                             'notes': notesController.text,
// // //                             'timestamp': FieldValue.serverTimestamp(),
// // //                           });

// // //                       Navigator.pop(context);
// // //                       _showSuccessDialog('تم إضافة السداد بنجاح');
// // //                       _loadPayments();
// // //                     } catch (e) {
// // //                       ScaffoldMessenger.of(
// // //                         context,
// // //                       ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
// // //                     }
// // //                   },
// // //                   child: Text('حفظ', style: TextStyle(fontSize: 18)),
// // //                 ),
// // //               ],
// // //             ),
// // //           ],
// // //         );
// // //       },
// // //     );
// // //   }

// // //   Future<void> _editPayment(Map<String, dynamic> payment) async {
// // //     TextEditingController amountController = TextEditingController(
// // //       text: (payment['amount'] ?? 0).toString(),
// // //     );
// // //     TextEditingController dateController = TextEditingController(
// // //       text: payment['payment_date'] ?? '',
// // //     );
// // //     TextEditingController notesController = TextEditingController(
// // //       text: payment['notes'] ?? '',
// // //     );

// // //     await showDialog(
// // //       context: context,
// // //       builder: (context) {
// // //         return AlertDialog(
// // //           title: Text('تعديل السداد', textAlign: TextAlign.center),
// // //           content: SingleChildScrollView(
// // //             child: Column(
// // //               mainAxisSize: MainAxisSize.min,
// // //               children: [
// // //                 TextField(
// // //                   controller: amountController,
// // //                   decoration: InputDecoration(
// // //                     labelText: 'المبلغ',
// // //                     border: OutlineInputBorder(),
// // //                   ),
// // //                   keyboardType: TextInputType.numberWithOptions(decimal: true),
// // //                   textAlign: TextAlign.right,
// // //                 ),
// // //                 SizedBox(height: 10),
// // //                 _buildDateField('تاريخ السداد', dateController),
// // //                 SizedBox(height: 10),
// // //                 TextField(
// // //                   controller: notesController,
// // //                   decoration: InputDecoration(
// // //                     labelText: 'ملاحظات إضافية',
// // //                     border: OutlineInputBorder(),
// // //                   ),
// // //                   textAlign: TextAlign.right,
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           actions: [
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // //               children: [
// // //                 TextButton(
// // //                   onPressed: () => Navigator.pop(context),
// // //                   child: Text('إلغاء', style: TextStyle(color: Colors.red)),
// // //                 ),
// // //                 ElevatedButton(
// // //                   style: ElevatedButton.styleFrom(
// // //                     backgroundColor: Colors.green,
// // //                     padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
// // //                   ),
// // //                   onPressed: () async {
// // //                     if (amountController.text.isEmpty) {
// // //                       ScaffoldMessenger.of(context).showSnackBar(
// // //                         SnackBar(content: Text('يجب إدخال مبلغ السداد')),
// // //                       );
// // //                       return;
// // //                     }

// // //                     try {
// // //                       final amount = double.parse(amountController.text);

// // //                       QuerySnapshot querySnapshot =
// // //                           await _firestore
// // //                               .collection('loans')
// // //                               .doc(widget.loanId)
// // //                               .collection('payments')
// // //                               .where(
// // //                                 'payment_date',
// // //                                 isEqualTo: payment['payment_date'],
// // //                               )
// // //                               .where('amount', isEqualTo: payment['amount'])
// // //                               .get();

// // //                       if (querySnapshot.docs.isNotEmpty) {
// // //                         String paymentId = querySnapshot.docs.first.id;

// // //                         await _firestore
// // //                             .collection('loans')
// // //                             .doc(widget.loanId)
// // //                             .collection('payments')
// // //                             .doc(paymentId)
// // //                             .update({
// // //                               'amount': amount,
// // //                               'payment_date': dateController.text,
// // //                               'notes': notesController.text,
// // //                             });

// // //                         Navigator.pop(context);
// // //                         _showSuccessDialog('تم تعديل السداد بنجاح');
// // //                         _loadPayments();
// // //                       }
// // //                     } catch (e) {
// // //                       ScaffoldMessenger.of(
// // //                         context,
// // //                       ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
// // //                     }
// // //                   },
// // //                   child: Text('حفظ', style: TextStyle(fontSize: 18)),
// // //                 ),
// // //               ],
// // //             ),
// // //           ],
// // //         );
// // //       },
// // //     );
// // //   }

// // //   void _confirmDeletePayment(Map<String, dynamic> payment) {
// // //     showDialog(
// // //       context: context,
// // //       builder:
// // //           (context) => AlertDialog(
// // //             title: Text('تأكيد الحذف'),
// // //             content: Text(
// // //               'هل أنت متأكد من حذف سداد ${payment['payment_date']} بقيمة ${formatNumber(payment['amount'])}؟',
// // //             ),
// // //             actions: [
// // //               TextButton(
// // //                 onPressed: () => Navigator.pop(context),
// // //                 child: Text('إلغاء'),
// // //               ),
// // //               ElevatedButton(
// // //                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
// // //                 onPressed: () async {
// // //                   Navigator.pop(context);
// // //                   await _deletePayment(payment);
// // //                 },
// // //                 child: Text('حذف', style: TextStyle(color: Colors.white)),
// // //               ),
// // //             ],
// // //           ),
// // //     );
// // //   }

// // //   Future<void> _deletePayment(Map<String, dynamic> payment) async {
// // //     try {
// // //       QuerySnapshot querySnapshot =
// // //           await _firestore
// // //               .collection('loans')
// // //               .doc(widget.loanId)
// // //               .collection('payments')
// // //               .where('payment_date', isEqualTo: payment['payment_date'])
// // //               .where('amount', isEqualTo: payment['amount'])
// // //               .get();

// // //       if (querySnapshot.docs.isNotEmpty) {
// // //         String paymentId = querySnapshot.docs.first.id;

// // //         await _firestore
// // //             .collection('loans')
// // //             .doc(widget.loanId)
// // //             .collection('payments')
// // //             .doc(paymentId)
// // //             .delete();

// // //         _showSuccessDialog('تم حذف السداد بنجاح');
// // //         _loadPayments();
// // //       }
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
// // //     }
// // //   }

// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       // appBar: AppBar(
// // //       //   centerTitle: true,
// // //       //   title: Text(
// // //       //     'إدارة القروض الحسنة (الجارية)',
// // //       //     style: TextStyle(
// // //       //       color: Colors.yellow,
// // //       //       fontWeight: FontWeight.bold,
// // //       //       fontSize: 30,
// // //       //       fontFamily: 'Amiri',
// // //       //     ),
// // //       //   ),
// // //       //   backgroundColor: Colors.blue.shade800,
// // //       //   iconTheme: IconThemeData(color: Colors.white),
// // //       //   leading: BackButton(color: Colors.white),
// // //       //   actions: [
// // //       //     // ✅ زر نقل إلى القروض المنتهية
// // //       //     IconButton(
// // //       //       icon: const Icon(
// // //       //         Icons.archive_outlined,
// // //       //         color: Colors.yellow,
// // //       //         size: 28,
// // //       //       ),
// // //       //       tooltip: 'نقل إلى القروض المنتهية',
// // //       //       onPressed: _moveToExLoans,
// // //       //     ),
// // //       //     const SizedBox(width: 8),
// // //       //   ],
// // //       // ),
// // //       appBar: AppBar(
// // //         centerTitle: true,
// // //         title: Text(
// // //           'إدارة القروض الحسنة (الجارية)',
// // //           style: TextStyle(
// // //             color: Colors.yellow,
// // //             fontWeight: FontWeight.bold,
// // //             fontSize: 30,
// // //             fontFamily: 'Amiri',
// // //           ),
// // //         ),
// // //         backgroundColor: Colors.blue.shade800,
// // //         iconTheme: IconThemeData(color: Colors.white),
// // //         leading: BackButton(color: Colors.white),
// // //         actions: [
// // //           // ✅ زر إضافة دفعة جديدة
// // //           IconButton(
// // //             icon: const Icon(Icons.add, color: Colors.white, size: 28),
// // //             tooltip: 'إضافة دفعة',
// // //             onPressed: _addNewPayment,
// // //           ),
// // //           // ✅ زر حفظ البيانات
// // //           IconButton(
// // //             icon: const Icon(Icons.save, color: Colors.white, size: 28),
// // //             tooltip: 'حفظ البيانات',
// // //             onPressed: _saveLoanData,
// // //           ),
// // //           // ✅ زر نقل إلى القروض المنتهية
// // //           IconButton(
// // //             icon: const Icon(
// // //               Icons.archive_outlined,
// // //               color: Colors.yellow,
// // //               size: 28,
// // //             ),
// // //             tooltip: 'نقل إلى القروض المنتهية',
// // //             onPressed: _moveToExLoans,
// // //           ),
// // //           const SizedBox(width: 8),
// // //         ],
// // //       ),
// // //       body: Padding(
// // //         padding: EdgeInsets.all(4.0),
// // //         child: Column(
// // //           crossAxisAlignment: CrossAxisAlignment.center,
// // //           children: [
// // //             Center(
// // //               child: Text(
// // //                 ' تفاصيل قرض الأستاذ: ${widget.customerName}',
// // //                 style: TextStyle(
// // //                   fontFamily: 'Amiri',
// // //                   fontSize: 16,
// // //                   fontWeight: FontWeight.bold,
// // //                   color: Colors.blue.shade800,
// // //                 ),
// // //               ),
// // //             ),
// // //             SizedBox(height: 5),

// // //             // ==================== بيانات القرض ====================
// // //             Card(
// // //               elevation: 3,
// // //               child: Padding(
// // //                 padding: EdgeInsets.all(4),
// // //                 child: Column(
// // //                   children: [
// // //                     Row(
// // //                       mainAxisAlignment: MainAxisAlignment.center,
// // //                       children: [
// // //                         Text(
// // //                           'بيانات القرض',
// // //                           style: TextStyle(
// // //                             fontFamily: 'Amiri',
// // //                             fontSize: 15,
// // //                             fontWeight: FontWeight.bold,
// // //                           ),
// // //                         ),
// // //                         SizedBox(width: 10),
// // //                         _isEditing
// // //                             ? IconButton(
// // //                               icon: Icon(Icons.save, color: Colors.green),
// // //                               onPressed: _saveLoanData,
// // //                             )
// // //                             : IconButton(
// // //                               icon: Icon(Icons.edit, color: Colors.blue),
// // //                               onPressed: _toggleEditing,
// // //                             ),
// // //                       ],
// // //                     ),
// // //                     SizedBox(height: 5),
// // //                     Container(
// // //                       decoration: BoxDecoration(
// // //                         border: Border.all(color: Colors.grey),
// // //                       ),
// // //                       child: Table(
// // //                         border: TableBorder.all(color: Colors.grey),
// // //                         columnWidths: {
// // //                           0: FlexColumnWidth(1),
// // //                           1: FlexColumnWidth(1),
// // //                           2: FlexColumnWidth(1),
// // //                           3: FlexColumnWidth(1),
// // //                         },
// // //                         children: [
// // //                           TableRow(
// // //                             decoration: BoxDecoration(
// // //                               color: Colors.blue.shade100,
// // //                             ),
// // //                             children: [
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child: Text(
// // //                                       'المبلغ',
// // //                                       style: TextStyle(
// // //                                         fontFamily: 'Amiri',
// // //                                         fontSize: 14,
// // //                                         fontWeight: FontWeight.bold,
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child: Text(
// // //                                       'تاريخ القرض',
// // //                                       style: TextStyle(
// // //                                         fontFamily: 'Amiri',
// // //                                         fontSize: 14,
// // //                                         fontWeight: FontWeight.bold,
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child: Text(
// // //                                       'تاريخ السداد',
// // //                                       style: TextStyle(
// // //                                         fontFamily: 'Amiri',
// // //                                         fontSize: 14,
// // //                                         fontWeight: FontWeight.bold,
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child: Text(
// // //                                       'ملاحظات',
// // //                                       style: TextStyle(
// // //                                         fontFamily: 'Amiri',
// // //                                         fontSize: 14,
// // //                                         fontWeight: FontWeight.bold,
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ],
// // //                           ),
// // //                           TableRow(
// // //                             children: [
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child:
// // //                                         _isEditing
// // //                                             ? TextFormField(
// // //                                               controller: _amountController,
// // //                                               keyboardType:
// // //                                                   TextInputType.numberWithOptions(
// // //                                                     decimal: true,
// // //                                                   ),
// // //                                               textAlign: TextAlign.center,
// // //                                               decoration: InputDecoration(
// // //                                                 border: OutlineInputBorder(),
// // //                                               ),
// // //                                               onChanged: (value) {
// // //                                                 setState(() {
// // //                                                   loanData['amount'] =
// // //                                                       double.tryParse(value) ??
// // //                                                       0;
// // //                                                   _calculateRemaining();
// // //                                                 });
// // //                                               },
// // //                                             )
// // //                                             : Text(
// // //                                               formatNumber(
// // //                                                 loanData['amount'] ?? 0,
// // //                                               ),
// // //                                               style: TextStyle(
// // //                                                 fontSize: 14,
// // //                                                 fontWeight: FontWeight.bold,
// // //                                               ),
// // //                                             ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child:
// // //                                         _isEditing
// // //                                             ? _buildDateField(
// // //                                               '',
// // //                                               _loanDateController,
// // //                                               onChanged: (value) {
// // //                                                 setState(() {
// // //                                                   loanData['loan_date'] = value;
// // //                                                 });
// // //                                               },
// // //                                             )
// // //                                             : Text(
// // //                                               loanData['loan_date'] ??
// // //                                                   'غير محدد',
// // //                                               style: TextStyle(
// // //                                                 fontFamily: 'Amiri',
// // //                                                 fontSize: 14,
// // //                                                 fontWeight: FontWeight.bold,
// // //                                               ),
// // //                                             ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child:
// // //                                         _isEditing
// // //                                             ? _buildDateField(
// // //                                               '',
// // //                                               _paymentDateController,
// // //                                             )
// // //                                             : Text(
// // //                                               loanData['payment_start_date'] ??
// // //                                                   'غير محدد',
// // //                                               style: TextStyle(
// // //                                                 fontFamily: 'Amiri',
// // //                                                 fontSize: 14,
// // //                                                 fontWeight: FontWeight.bold,
// // //                                               ),
// // //                                             ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               TableCell(
// // //                                 child: Padding(
// // //                                   padding: EdgeInsets.all(4),
// // //                                   child: Center(
// // //                                     child:
// // //                                         _isEditing
// // //                                             ? TextFormField(
// // //                                               controller: _notesController,
// // //                                               textAlign: TextAlign.center,
// // //                                               decoration: InputDecoration(
// // //                                                 border: OutlineInputBorder(),
// // //                                               ),
// // //                                             )
// // //                                             : Text(
// // //                                               loanData['notes'] ?? 'لا يوجد',
// // //                                               style: TextStyle(
// // //                                                 fontFamily: 'Amiri',
// // //                                                 fontSize: 14,
// // //                                                 fontWeight: FontWeight.bold,
// // //                                               ),
// // //                                             ),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ],
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //             SizedBox(height: 5),

// // //             // ==================== رقم الهوية ====================
// // //             Card(
// // //               elevation: 3,
// // //               child: Padding(
// // //                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// // //                 child: Row(
// // //                   children: [
// // //                     Icon(Icons.badge, color: Colors.blue.shade800),
// // //                     SizedBox(width: 10),
// // //                     Expanded(
// // //                       flex: 2,
// // //                       child: Text(
// // //                         'رقم الهوية',
// // //                         style: TextStyle(
// // //                           fontFamily: 'Amiri',
// // //                           fontSize: 16,
// // //                           fontWeight: FontWeight.bold,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     Expanded(
// // //                       flex: 3,
// // //                       child:
// // //                           _isEditing
// // //                               ? TextFormField(
// // //                                 controller: _idNumberController,
// // //                                 keyboardType: TextInputType.number,
// // //                                 inputFormatters: [
// // //                                   FilteringTextInputFormatter.digitsOnly,
// // //                                   LengthLimitingTextInputFormatter(20),
// // //                                 ],
// // //                                 textAlign: TextAlign.center,
// // //                                 decoration: InputDecoration(
// // //                                   border: OutlineInputBorder(),
// // //                                   contentPadding: EdgeInsets.symmetric(
// // //                                     horizontal: 10,
// // //                                     vertical: 8,
// // //                                   ),
// // //                                 ),
// // //                                 style: TextStyle(
// // //                                   fontFamily: 'Amiri',
// // //                                   fontSize: 16,
// // //                                   fontWeight: FontWeight.bold,
// // //                                 ),
// // //                               )
// // //                               : Container(
// // //                                 padding: EdgeInsets.symmetric(
// // //                                   horizontal: 10,
// // //                                   vertical: 10,
// // //                                 ),
// // //                                 decoration: BoxDecoration(
// // //                                   color: Colors.grey[200],
// // //                                   borderRadius: BorderRadius.circular(6),
// // //                                   border: Border.all(color: Colors.grey),
// // //                                 ),
// // //                                 child: Text(
// // //                                   (loanData['id_number'] ?? '')
// // //                                           .toString()
// // //                                           .isEmpty
// // //                                       ? 'غير محدد'
// // //                                       : loanData['id_number'].toString(),
// // //                                   textAlign: TextAlign.center,
// // //                                   style: TextStyle(
// // //                                     fontFamily: 'Amiri',
// // //                                     fontSize: 16,
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color: Colors.black,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //             SizedBox(height: 5),

// // //             Center(
// // //               child: Text(
// // //                 'السداد',
// // //                 style: TextStyle(
// // //                   fontFamily: 'Amiri',
// // //                   fontSize: 16,
// // //                   fontWeight: FontWeight.w900,
// // //                 ),
// // //               ),
// // //             ),
// // //             SizedBox(height: 5),

// // //             // ==================== جدول السداد ====================
// // //             Expanded(
// // //               child: Card(
// // //                 elevation: 1,
// // //                 shape: RoundedRectangleBorder(
// // //                   borderRadius: BorderRadius.circular(12),
// // //                 ),
// // //                 child: Padding(
// // //                   padding: const EdgeInsets.all(4),
// // //                   child: SingleChildScrollView(
// // //                     scrollDirection: Axis.vertical,
// // //                     child: Container(
// // //                       width: MediaQuery.of(context).size.width * 1,
// // //                       child: DataTable(
// // //                         border: TableBorder.all(color: Colors.grey, width: 1.5),
// // //                         headingRowColor: MaterialStateColor.resolveWith(
// // //                           (states) => Colors.blue.shade100,
// // //                         ),
// // //                         columns: [
// // //                           DataColumn(
// // //                             label: Expanded(
// // //                               child: Center(
// // //                                 child: Text(
// // //                                   'المبلغ',
// // //                                   style: TextStyle(
// // //                                     fontFamily: 'Amiri',
// // //                                     fontSize: 15,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                           DataColumn(
// // //                             label: Expanded(
// // //                               child: Center(
// // //                                 child: Text(
// // //                                   'التاريخ',
// // //                                   style: TextStyle(
// // //                                     fontFamily: 'Amiri',
// // //                                     fontSize: 15,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                           DataColumn(
// // //                             label: Expanded(
// // //                               child: Center(
// // //                                 child: Text(
// // //                                   'ملاحظات إضافية',
// // //                                   style: TextStyle(
// // //                                     fontFamily: 'Amiri',
// // //                                     fontSize: 15,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                           DataColumn(
// // //                             label: Expanded(
// // //                               child: Center(
// // //                                 child: Text(
// // //                                   'إجراءات',
// // //                                   style: TextStyle(
// // //                                     fontFamily: 'Amiri',
// // //                                     fontSize: 15,
// // //                                     fontWeight: FontWeight.bold,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ],
// // //                         rows:
// // //                             payments.map((payment) {
// // //                               return DataRow(
// // //                                 cells: [
// // //                                   DataCell(
// // //                                     Center(
// // //                                       child: Text(
// // //                                         formatNumber(payment['amount'] ?? 0),
// // //                                         style: TextStyle(
// // //                                           fontFamily: 'Amiri',
// // //                                           fontSize: 14,
// // //                                           fontWeight: FontWeight.bold,
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                   DataCell(
// // //                                     Center(
// // //                                       child: Text(
// // //                                         payment['payment_date'] ?? '',
// // //                                         style: TextStyle(
// // //                                           fontFamily: 'Amiri',
// // //                                           fontSize: 14,
// // //                                           fontWeight: FontWeight.bold,
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                   DataCell(
// // //                                     Center(
// // //                                       child: Text(
// // //                                         payment['notes'] ?? 'لا يوجد',
// // //                                         style: TextStyle(
// // //                                           fontFamily: 'Amiri',
// // //                                           fontSize: 14,
// // //                                           fontWeight: FontWeight.bold,
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                   DataCell(
// // //                                     Center(
// // //                                       child: Row(
// // //                                         mainAxisAlignment:
// // //                                             MainAxisAlignment.center,
// // //                                         children: [
// // //                                           IconButton(
// // //                                             icon: Icon(
// // //                                               Icons.edit,
// // //                                               color: Colors.blue,
// // //                                             ),
// // //                                             onPressed:
// // //                                                 () => _editPayment(payment),
// // //                                           ),
// // //                                           IconButton(
// // //                                             icon: Icon(
// // //                                               Icons.delete,
// // //                                               color: Colors.red,
// // //                                             ),
// // //                                             onPressed:
// // //                                                 () => _confirmDeletePayment(
// // //                                                   payment,
// // //                                                 ),
// // //                                           ),
// // //                                         ],
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ],
// // //                               );
// // //                             }).toList(),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //             SizedBox(height: 5),

// // //             Row(
// // //               children: [
// // //                 Expanded(
// // //                   child: _buildSummaryCard('المجموع', totalPaid, Colors.green),
// // //                 ),
// // //                 SizedBox(width: 10),
// // //                 Expanded(
// // //                   child: _buildSummaryCard(
// // //                     'المتبقى',
// // //                     remainingAmount,
// // //                     Colors.red,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //       // floatingActionButton: Column(
// // //       //   mainAxisAlignment: MainAxisAlignment.end,
// // //       //   children: [
// // //       //     FloatingActionButton(
// // //       //       mini: true,
// // //       //       heroTag: 'add_button',
// // //       //       onPressed: _addNewPayment,
// // //       //       backgroundColor: Colors.blueGrey[800],
// // //       //       child: Icon(Icons.add, color: Colors.white),
// // //       //     ),
// // //       //     SizedBox(height: 10),
// // //       //     FloatingActionButton(
// // //       //       mini: true,
// // //       //       heroTag: 'save_button',
// // //       //       backgroundColor: Colors.green,
// // //       //       onPressed: _saveLoanData,
// // //       //       tooltip: 'حفظ البيانات',
// // //       //       child: Icon(Icons.save, color: Colors.white),
// // //       //     ),
// // //       //   ],
// // //       // ),
// // //     );
// // //   }

// // //   Widget _buildLoanDetailRow(String label, String value) {
// // //     return Padding(
// // //       padding: EdgeInsets.symmetric(vertical: 8),
// // //       child: Row(
// // //         children: [
// // //           Text(
// // //             '$label: ',
// // //             style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
// // //           ),
// // //           Expanded(child: Text(value)),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildSummaryCard(String title, double amount, Color color) {
// // //     return Card(
// // //       elevation: 3,
// // //       color: const Color.fromARGB(255, 205, 216, 221),
// // //       child: Padding(
// // //         padding: EdgeInsets.all(4),
// // //         child: Column(
// // //           crossAxisAlignment: CrossAxisAlignment.center,
// // //           children: [
// // //             Text(
// // //               title,
// // //               style: TextStyle(
// // //                 fontFamily: 'Amiri',
// // //                 fontSize: 15,
// // //                 fontWeight: FontWeight.bold,
// // //               ),
// // //             ),
// // //             SizedBox(height: 5),
// // //             Text(
// // //               formatNumber(amount),
// // //               style: TextStyle(
// // //                 fontSize: 14,
// // //                 fontFamily: 'Amiri',
// // //                 fontWeight: FontWeight.bold,
// // //                 color: color,
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   String formatNumber(dynamic value) {
// // //     final numberFormat = NumberFormat('#,##0.##', 'ar');

// // //     try {
// // //       if (value is num) {
// // //         return numberFormat.format(value);
// // //       } else if (value is String) {
// // //         String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
// // //         double? parsedValue = double.tryParse(cleanValue);
// // //         return parsedValue != null ? numberFormat.format(parsedValue) : '0';
// // //       }
// // //       return '0';
// // //     } catch (e) {
// // //       return '0';
// // //     }
// // //   }

// // //   Future<void> _moveToExLoans() async {
// // //     // مربع تأكيد
// // //     final bool? confirmed = await showDialog<bool>(
// // //       context: context,
// // //       barrierDismissible: false,
// // //       builder: (BuildContext context) {
// // //         return AlertDialog(
// // //           title: const Text(
// // //             'تأكيد النقل',
// // //             textAlign: TextAlign.center,
// // //             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
// // //           ),
// // //           content: SingleChildScrollView(
// // //             child: ListBody(
// // //               children: <Widget>[
// // //                 Text(
// // //                   'هل أنت متأكد من نقل قرض الأستاذ/ ${widget.customerName} إلى القروض المنتهية؟',
// // //                   style: const TextStyle(
// // //                     fontSize: 16,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                   textAlign: TextAlign.center,
// // //                 ),
// // //                 const SizedBox(height: 15),
// // //                 const Text(
// // //                   '📦 سيتم نقل القرض مع كل تفاصيله ومدفوعاته',
// // //                   style: TextStyle(
// // //                     color: Colors.blue,
// // //                     fontSize: 14,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                   textAlign: TextAlign.center,
// // //                 ),
// // //                 const SizedBox(height: 10),
// // //                 const Text(
// // //                   '⚠️ سيتم حذفه من القروض الجارية نهائياً',
// // //                   style: TextStyle(
// // //                     color: Colors.red,
// // //                     fontSize: 14,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                   textAlign: TextAlign.center,
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           actionsAlignment: MainAxisAlignment.spaceAround,
// // //           actions: <Widget>[
// // //             TextButton(
// // //               child: const Text(
// // //                 'إلغاء',
// // //                 style: TextStyle(color: Colors.blue, fontSize: 18),
// // //               ),
// // //               onPressed: () => Navigator.of(context).pop(false),
// // //             ),
// // //             TextButton(
// // //               child: const Text(
// // //                 'نقل',
// // //                 style: TextStyle(color: Colors.green, fontSize: 18),
// // //               ),
// // //               onPressed: () => Navigator.of(context).pop(true),
// // //             ),
// // //           ],
// // //         );
// // //       },
// // //     );

// // //     if (confirmed != true) return;

// // //     // إظهار مؤشر التحميل
// // //     if (!mounted) return;
// // //     showDialog(
// // //       context: context,
// // //       barrierDismissible: false,
// // //       builder: (context) => const Center(child: CircularProgressIndicator()),
// // //     );

// // //     try {
// // //       final firestore = FirebaseFirestore.instance;

// // //       // 1) قراءة بيانات القرض الأصلي
// // //       final loanDoc =
// // //           await firestore.collection('loans').doc(widget.loanId).get();

// // //       if (!loanDoc.exists) {
// // //         throw Exception('القرض غير موجود');
// // //       }

// // //       final loanDataMap = loanDoc.data() as Map<String, dynamic>;

// // //       // 2) قراءة كل المدفوعات
// // //       final paymentsSnapshot =
// // //           await firestore
// // //               .collection('loans')
// // //               .doc(widget.loanId)
// // //               .collection('payments')
// // //               .get();

// // //       // 3) إنشاء مستند جديد في ex_loans بنفس الـ ID
// // //       await firestore.collection('ex_loans').doc(widget.loanId).set({
// // //         ...loanDataMap,
// // //         'moved_at': FieldValue.serverTimestamp(),
// // //         'moved_from': 'loans',
// // //         'ex_loan_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
// // //       });

// // //       // 4) نقل كل المدفوعات إلى ex_loans
// // //       for (var paymentDoc in paymentsSnapshot.docs) {
// // //         await firestore
// // //             .collection('ex_loans')
// // //             .doc(widget.loanId)
// // //             .collection('payments')
// // //             .doc(paymentDoc.id)
// // //             .set(paymentDoc.data());
// // //       }

// // //       // 5) حذف المدفوعات من loans
// // //       for (var paymentDoc in paymentsSnapshot.docs) {
// // //         await paymentDoc.reference.delete();
// // //       }

// // //       // 6) حذف القرض الأصلي من loans
// // //       await firestore.collection('loans').doc(widget.loanId).delete();

// // //       // إغلاق مؤشر التحميل
// // //       if (!mounted) return;
// // //       Navigator.of(context).pop();

// // //       // رسالة نجاح
// // //       _showSuccessDialog('تم نقل القرض إلى القروض المنتهية بنجاح');

// // //       // رجوع للصفحة السابقة بعد ثانية ونصف
// // //       await Future.delayed(const Duration(seconds: 1));
// // //       if (!mounted) return;
// // //       Navigator.of(context).pop();
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       Navigator.of(context).pop(); // إغلاق مؤشر التحميل
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(
// // //           content: Text('حدث خطأ أثناء النقل: $e'),
// // //           backgroundColor: Colors.red,
// // //         ),
// // //       );
// // //     }
// // //   }
// // // }

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:intl/intl.dart';

// // class LoanDetailsScreen extends StatefulWidget {
// //   final String loanId;
// //   final String customerName;

// //   const LoanDetailsScreen({
// //     super.key,
// //     required this.loanId,
// //     required this.customerName,
// //   });

// //   @override
// //   _LoanDetailsScreenState createState() => _LoanDetailsScreenState();
// // }

// // class _LoanDetailsScreenState extends State<LoanDetailsScreen> {
// //   final List<Map<String, dynamic>> payments = [];
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   double totalPaid = 0;
// //   double remainingAmount = 0;
// //   Map<String, dynamic> loanData = {};
// //   bool _isEditing = false;

// //   // Controllers
// //   final TextEditingController _amountController = TextEditingController();
// //   final TextEditingController _loanDateController = TextEditingController();
// //   final TextEditingController _paymentDateController = TextEditingController();
// //   final TextEditingController _notesController = TextEditingController();
// //   final TextEditingController _idNumberController = TextEditingController();
// //   final TextEditingController _phoneController = TextEditingController();
// //   final TextEditingController _guarantorNameController =
// //       TextEditingController();
// //   final TextEditingController _guarantorRegistryController =
// //       TextEditingController();
// //   final TextEditingController _guarantorPhoneController =
// //       TextEditingController();
// //   final TextEditingController _bondDateController = TextEditingController();
// //   final TextEditingController _bondExpiryDateController =
// //       TextEditingController();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadLoanData();
// //     _loadPayments();
// //   }

// //   @override
// //   void dispose() {
// //     _amountController.dispose();
// //     _loanDateController.dispose();
// //     _paymentDateController.dispose();
// //     _notesController.dispose();
// //     _idNumberController.dispose();
// //     _phoneController.dispose();
// //     _guarantorNameController.dispose();
// //     _guarantorRegistryController.dispose();
// //     _guarantorPhoneController.dispose();
// //     _bondDateController.dispose();
// //     _bondExpiryDateController.dispose();
// //     super.dispose();
// //   }

// //   // ============================ تحميل البيانات ============================
// //   Future<void> _loadLoanData() async {
// //     try {
// //       final doc = await _firestore.collection('loans').doc(widget.loanId).get();
// //       if (doc.exists) {
// //         setState(() {
// //           loanData = doc.data() as Map<String, dynamic>;

// //           _amountController.text = (loanData['amount'] ?? 0).toString();
// //           _loanDateController.text = loanData['loan_date'] ?? '';
// //           _paymentDateController.text = loanData['payment_start_date'] ?? '';
// //           _notesController.text = loanData['notes'] ?? '';
// //           _idNumberController.text = loanData['id_number'] ?? '';
// //           _phoneController.text = loanData['phone_number'] ?? '';
// //           _guarantorNameController.text = loanData['guarantor_name'] ?? '';
// //           _guarantorRegistryController.text =
// //               loanData['guarantor_registry'] ?? '';
// //           _guarantorPhoneController.text = loanData['guarantor_phone'] ?? '';
// //           _bondDateController.text = loanData['bond_date'] ?? '';
// //           _bondExpiryDateController.text = loanData['bond_expiry_date'] ?? '';

// //           _calculateRemaining();
// //         });
// //       }
// //     } catch (e) {
// //       debugPrint('Error loading loan data: $e');
// //     }
// //   }

// //   Future<void> _loadPayments() async {
// //     try {
// //       final querySnapshot =
// //           await _firestore
// //               .collection('loans')
// //               .doc(widget.loanId)
// //               .collection('payments')
// //               .orderBy('payment_date', descending: false)
// //               .get();

// //       setState(() {
// //         payments.clear();
// //         totalPaid = 0;

// //         for (var doc in querySnapshot.docs) {
// //           final paymentData = doc.data();
// //           payments.add({
// //             'amount': paymentData['amount'],
// //             'payment_date': paymentData['payment_date'],
// //             'notes': paymentData['notes'] ?? '',
// //           });
// //           totalPaid += (paymentData['amount'] ?? 0);
// //         }

// //         _calculateRemaining();
// //       });
// //     } catch (e) {
// //       debugPrint('Error loading payments: $e');
// //     }
// //   }

// //   void _calculateRemaining() {
// //     setState(() {
// //       remainingAmount = (loanData['amount'] ?? 0) - totalPaid;
// //     });
// //   }

// //   void _toggleEditing() {
// //     setState(() => _isEditing = !_isEditing);
// //   }

// //   // ============================ حفظ البيانات ============================
// //   Future<void> _saveLoanData() async {
// //     try {
// //       showDialog(
// //         context: context,
// //         barrierDismissible: false,
// //         builder: (context) => const Center(child: CircularProgressIndicator()),
// //       );

// //       await _firestore.collection('loans').doc(widget.loanId).update({
// //         'amount': double.tryParse(_amountController.text) ?? 0,
// //         'loan_date': _loanDateController.text,
// //         'payment_start_date': _paymentDateController.text,
// //         'notes': _notesController.text,
// //         'id_number': _idNumberController.text,
// //         'search': _idNumberController.text,
// //         'phone_number': _phoneController.text,
// //         'guarantor_name': _guarantorNameController.text,
// //         'guarantor_registry': _guarantorRegistryController.text,
// //         'guarantor_phone': _guarantorPhoneController.text,
// //         'bond_date': _bondDateController.text,
// //         'bond_expiry_date': _bondExpiryDateController.text,
// //         'last_update': DateFormat('yyyy-MM-dd').format(DateTime.now()),
// //       });

// //       if (!mounted) return;
// //       Navigator.of(context).pop();

// //       setState(() {
// //         loanData = {
// //           ...loanData,
// //           'amount': double.tryParse(_amountController.text) ?? 0,
// //           'loan_date': _loanDateController.text,
// //           'payment_start_date': _paymentDateController.text,
// //           'notes': _notesController.text,
// //           'id_number': _idNumberController.text,
// //           'search': _idNumberController.text,
// //           'phone_number': _phoneController.text,
// //           'guarantor_name': _guarantorNameController.text,
// //           'guarantor_registry': _guarantorRegistryController.text,
// //           'guarantor_phone': _guarantorPhoneController.text,
// //           'bond_date': _bondDateController.text,
// //           'bond_expiry_date': _bondExpiryDateController.text,
// //         };
// //         _calculateRemaining();
// //       });

// //       _showSuccessDialog('تم حفظ بيانات القرض بنجاح');
// //       _toggleEditing();
// //     } catch (e) {
// //       if (!mounted) return;
// //       Navigator.of(context).pop();
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
// //     }
// //   }

// //   void _showSuccessDialog(String message) {
// //     showDialog(
// //       context: context,
// //       barrierDismissible: false,
// //       builder:
// //           (context) => AlertDialog(
// //             backgroundColor: Colors.transparent,
// //             elevation: 0,
// //             content: Container(
// //               padding: const EdgeInsets.all(20),
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(20),
// //               ),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   const Icon(Icons.check_circle, color: Colors.green, size: 80),
// //                   const SizedBox(height: 20),
// //                   Text(
// //                     message,
// //                     style: const TextStyle(
// //                       fontSize: 24,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.green,
// //                     ),
// //                     textAlign: TextAlign.center,
// //                   ),
// //                   const SizedBox(height: 20),
// //                   ElevatedButton(
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Colors.green,
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 30,
// //                         vertical: 12,
// //                       ),
// //                     ),
// //                     onPressed: () => Navigator.pop(context),
// //                     child: const Text('حسناً', style: TextStyle(fontSize: 18)),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //     );
// //   }

// //   // ============================ أدوات التاريخ ============================
// //   Future<DateTime?> _selectDate(
// //     BuildContext context,
// //     TextEditingController controller,
// //   ) async {
// //     final picked = await showDatePicker(
// //       context: context,
// //       initialDate: DateTime.now(),
// //       firstDate: DateTime(2000),
// //       lastDate: DateTime(2100),
// //       builder:
// //           (context, child) => Theme(
// //             data: ThemeData.light().copyWith(
// //               colorScheme: ColorScheme.light(
// //                 primary: Colors.blue.shade800,
// //                 onPrimary: Colors.white,
// //                 surface: Colors.white,
// //                 onSurface: Colors.black,
// //               ),
// //               dialogBackgroundColor: Colors.white,
// //             ),
// //             child: child!,
// //           ),
// //     );

// //     if (picked != null) {
// //       controller.text = DateFormat('yyyy-MM-dd').format(picked);
// //       return picked;
// //     }
// //     return null;
// //   }

// //   int _convertArabicMonthToNumber(String month) {
// //     const arabicMonths = {
// //       "محرم": 1,
// //       "صفر": 2,
// //       "ربيع الأول": 3,
// //       "ربيع الثاني": 4,
// //       "جمادى الأولى": 5,
// //       "جمادى الآخرة": 6,
// //       "رجب": 7,
// //       "شعبان": 8,
// //       "رمضان": 9,
// //       "شوال": 10,
// //       "ذو القعدة": 11,
// //       "ذو الحجة": 12,
// //     };
// //     return arabicMonths[month] ?? 0;
// //   }

// //   Future<void> _showManualDateInputDialog(
// //     BuildContext context,
// //     TextEditingController controller,
// //   ) async {
// //     final dayController = TextEditingController();
// //     final monthController = TextEditingController();
// //     final yearController = TextEditingController();

// //     await showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: const Text(
// //               "أدخل تاريخ السداد يدويًا",
// //               textAlign: TextAlign.center,
// //             ),
// //             content: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 TextField(
// //                   controller: dayController,
// //                   decoration: const InputDecoration(
// //                     labelText: "اليوم (رقم)",
// //                     border: OutlineInputBorder(),
// //                   ),
// //                   keyboardType: TextInputType.number,
// //                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// //                   textAlign: TextAlign.center,
// //                 ),
// //                 const SizedBox(height: 10),
// //                 TextField(
// //                   controller: monthController,
// //                   decoration: const InputDecoration(
// //                     labelText: "الشهر (اسم أو رقم)",
// //                     border: OutlineInputBorder(),
// //                     hintText: "مثال: ربيع الأول أو 3",
// //                   ),
// //                   textAlign: TextAlign.center,
// //                 ),
// //                 const SizedBox(height: 10),
// //                 TextField(
// //                   controller: yearController,
// //                   decoration: const InputDecoration(
// //                     labelText: "السنة (رقم)",
// //                     border: OutlineInputBorder(),
// //                   ),
// //                   keyboardType: TextInputType.number,
// //                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
// //                   textAlign: TextAlign.center,
// //                 ),
// //               ],
// //             ),
// //             actions: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
// //                 children: [
// //                   TextButton(
// //                     onPressed: () => Navigator.pop(context),
// //                     child: const Text(
// //                       "إلغاء",
// //                       style: TextStyle(color: Colors.red),
// //                     ),
// //                   ),
// //                   TextButton(
// //                     onPressed: () {
// //                       final dayInt = int.tryParse(dayController.text) ?? 0;
// //                       final monthInt =
// //                           int.tryParse(monthController.text) ??
// //                           _convertArabicMonthToNumber(monthController.text);
// //                       final yearInt = int.tryParse(yearController.text) ?? 0;

// //                       if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
// //                         final date = DateTime(yearInt, monthInt, dayInt);
// //                         controller.text = DateFormat('yyyy-MM-dd').format(date);
// //                         Navigator.pop(context);
// //                       } else {
// //                         ScaffoldMessenger.of(context).showSnackBar(
// //                           const SnackBar(
// //                             content: Text(
// //                               "⚠️ تاريخ غير صحيح. يرجى التحقق من المدخلات",
// //                             ),
// //                           ),
// //                         );
// //                       }
// //                     },
// //                     child: Text(
// //                       "حفظ",
// //                       style: TextStyle(color: Colors.blue.shade800),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   Widget _buildDateField(
// //     String label,
// //     TextEditingController controller, {
// //     Function(String)? onChanged,
// //   }) {
// //     return TextFormField(
// //       controller: controller,
// //       decoration: InputDecoration(
// //         labelText: label,
// //         border: const OutlineInputBorder(),
// //         suffixIcon: Row(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             IconButton(
// //               icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
// //               onPressed: () async {
// //                 final date = await _selectDate(context, controller);
// //                 if (date != null && onChanged != null)
// //                   onChanged(controller.text);
// //               },
// //             ),
// //             IconButton(
// //               icon: Icon(Icons.edit, color: Colors.blue.shade800),
// //               onPressed: () async {
// //                 await _showManualDateInputDialog(context, controller);
// //                 if (onChanged != null) onChanged(controller.text);
// //               },
// //             ),
// //           ],
// //         ),
// //       ),
// //       readOnly: true,
// //       textAlign: TextAlign.right,
// //     );
// //   }

// //   // ============================ السداد ============================
// //   void _addNewPayment() {
// //     final amountController = TextEditingController();
// //     final dateController = TextEditingController(
// //       text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
// //     );
// //     final notesController = TextEditingController();

// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: const Text('إضافة سداد جديد', textAlign: TextAlign.center),
// //             content: SingleChildScrollView(
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   TextField(
// //                     controller: amountController,
// //                     decoration: const InputDecoration(
// //                       labelText: 'المبلغ ',
// //                       border: OutlineInputBorder(),
// //                       hintText: 'إذا تركت فارغًا، سيتم تسجيل السداد بدون مبلغ',
// //                     ),
// //                     keyboardType: const TextInputType.numberWithOptions(
// //                       decimal: true,
// //                     ),
// //                     textAlign: TextAlign.right,
// //                   ),
// //                   const SizedBox(height: 10),
// //                   _buildDateField('تاريخ السداد ', dateController),
// //                   const SizedBox(height: 10),
// //                   TextField(
// //                     controller: notesController,
// //                     decoration: const InputDecoration(
// //                       labelText: 'ملاحظات إضافية (اختياري)',
// //                       border: OutlineInputBorder(),
// //                     ),
// //                     textAlign: TextAlign.right,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             actions: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
// //                 children: [
// //                   TextButton(
// //                     onPressed: () => Navigator.pop(context),
// //                     child: const Text(
// //                       'إلغاء',
// //                       style: TextStyle(color: Colors.red),
// //                     ),
// //                   ),
// //                   ElevatedButton(
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Colors.green,
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 30,
// //                         vertical: 12,
// //                       ),
// //                     ),
// //                     onPressed: () async {
// //                       try {
// //                         final amount =
// //                             amountController.text.isEmpty
// //                                 ? 0
// //                                 : double.parse(amountController.text);
// //                         final paymentDate =
// //                             dateController.text.isEmpty
// //                                 ? DateFormat(
// //                                   'yyyy-MM-dd',
// //                                 ).format(DateTime.now())
// //                                 : dateController.text;

// //                         await _firestore
// //                             .collection('loans')
// //                             .doc(widget.loanId)
// //                             .collection('payments')
// //                             .add({
// //                               'amount': amount,
// //                               'payment_date': paymentDate,
// //                               'notes': notesController.text,
// //                               'timestamp': FieldValue.serverTimestamp(),
// //                             });

// //                         if (!mounted) return;
// //                         Navigator.pop(context);
// //                         _showSuccessDialog('تم إضافة السداد بنجاح');
// //                         _loadPayments();
// //                       } catch (e) {
// //                         ScaffoldMessenger.of(
// //                           context,
// //                         ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
// //                       }
// //                     },
// //                     child: const Text('حفظ', style: TextStyle(fontSize: 18)),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   Future<void> _editPayment(Map<String, dynamic> payment) async {
// //     final amountController = TextEditingController(
// //       text: (payment['amount'] ?? 0).toString(),
// //     );
// //     final dateController = TextEditingController(
// //       text: payment['payment_date'] ?? '',
// //     );
// //     final notesController = TextEditingController(text: payment['notes'] ?? '');

// //     await showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: const Text('تعديل السداد', textAlign: TextAlign.center),
// //             content: SingleChildScrollView(
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   TextField(
// //                     controller: amountController,
// //                     decoration: const InputDecoration(
// //                       labelText: 'المبلغ',
// //                       border: OutlineInputBorder(),
// //                     ),
// //                     keyboardType: const TextInputType.numberWithOptions(
// //                       decimal: true,
// //                     ),
// //                     textAlign: TextAlign.right,
// //                   ),
// //                   const SizedBox(height: 10),
// //                   _buildDateField('تاريخ السداد', dateController),
// //                   const SizedBox(height: 10),
// //                   TextField(
// //                     controller: notesController,
// //                     decoration: const InputDecoration(
// //                       labelText: 'ملاحظات إضافية',
// //                       border: OutlineInputBorder(),
// //                     ),
// //                     textAlign: TextAlign.right,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             actions: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
// //                 children: [
// //                   TextButton(
// //                     onPressed: () => Navigator.pop(context),
// //                     child: const Text(
// //                       'إلغاء',
// //                       style: TextStyle(color: Colors.red),
// //                     ),
// //                   ),
// //                   ElevatedButton(
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Colors.green,
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 30,
// //                         vertical: 12,
// //                       ),
// //                     ),
// //                     onPressed: () async {
// //                       if (amountController.text.isEmpty) {
// //                         ScaffoldMessenger.of(context).showSnackBar(
// //                           const SnackBar(
// //                             content: Text('يجب إدخال مبلغ السداد'),
// //                           ),
// //                         );
// //                         return;
// //                       }
// //                       try {
// //                         final amount = double.parse(amountController.text);
// //                         final querySnapshot =
// //                             await _firestore
// //                                 .collection('loans')
// //                                 .doc(widget.loanId)
// //                                 .collection('payments')
// //                                 .where(
// //                                   'payment_date',
// //                                   isEqualTo: payment['payment_date'],
// //                                 )
// //                                 .where('amount', isEqualTo: payment['amount'])
// //                                 .get();

// //                         if (querySnapshot.docs.isNotEmpty) {
// //                           final paymentId = querySnapshot.docs.first.id;
// //                           await _firestore
// //                               .collection('loans')
// //                               .doc(widget.loanId)
// //                               .collection('payments')
// //                               .doc(paymentId)
// //                               .update({
// //                                 'amount': amount,
// //                                 'payment_date': dateController.text,
// //                                 'notes': notesController.text,
// //                               });

// //                           if (!mounted) return;
// //                           Navigator.pop(context);
// //                           _showSuccessDialog('تم تعديل السداد بنجاح');
// //                           _loadPayments();
// //                         }
// //                       } catch (e) {
// //                         ScaffoldMessenger.of(
// //                           context,
// //                         ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
// //                       }
// //                     },
// //                     child: const Text('حفظ', style: TextStyle(fontSize: 18)),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   void _confirmDeletePayment(Map<String, dynamic> payment) {
// //     showDialog(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             title: const Text('تأكيد الحذف'),
// //             content: Text(
// //               'هل أنت متأكد من حذف سداد ${payment['payment_date']} بقيمة ${formatNumber(payment['amount'])}؟',
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: const Text('إلغاء'),
// //               ),
// //               ElevatedButton(
// //                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
// //                 onPressed: () async {
// //                   Navigator.pop(context);
// //                   await _deletePayment(payment);
// //                 },
// //                 child: const Text('حذف', style: TextStyle(color: Colors.white)),
// //               ),
// //             ],
// //           ),
// //     );
// //   }

// //   Future<void> _deletePayment(Map<String, dynamic> payment) async {
// //     try {
// //       final querySnapshot =
// //           await _firestore
// //               .collection('loans')
// //               .doc(widget.loanId)
// //               .collection('payments')
// //               .where('payment_date', isEqualTo: payment['payment_date'])
// //               .where('amount', isEqualTo: payment['amount'])
// //               .get();

// //       if (querySnapshot.docs.isNotEmpty) {
// //         final paymentId = querySnapshot.docs.first.id;
// //         await _firestore
// //             .collection('loans')
// //             .doc(widget.loanId)
// //             .collection('payments')
// //             .doc(paymentId)
// //             .delete();

// //         _showSuccessDialog('تم حذف السداد بنجاح');
// //         _loadPayments();
// //       }
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
// //     }
// //   }

// //   // ============================ BottomSheet: بيانات القرض ============================
// //   void _showLoanDetailsSheet() {
// //     showModalBottomSheet(
// //       context: context,
// //       isScrollControlled: true,
// //       backgroundColor: Colors.transparent,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setSheetState) {
// //             return Container(
// //               height: MediaQuery.of(context).size.height * 0.85,
// //               decoration: const BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
// //               ),
// //               child: Column(
// //                 children: [
// //                   // Header
// //                   Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 12,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: Colors.blue.shade800,
// //                       borderRadius: const BorderRadius.vertical(
// //                         top: Radius.circular(20),
// //                       ),
// //                     ),
// //                     child: Row(
// //                       children: [
// //                         const Icon(
// //                           Icons.info_outline,
// //                           color: Colors.white,
// //                           size: 24,
// //                         ),
// //                         const SizedBox(width: 8),
// //                         Expanded(
// //                           child: Text(
// //                             'بيانات القرض - ${widget.customerName}',
// //                             style: const TextStyle(
// //                               color: Colors.white,
// //                               fontSize: 18,
// //                               fontWeight: FontWeight.bold,
// //                               fontFamily: 'Amiri',
// //                             ),
// //                           ),
// //                         ),
// //                         // زر التعديل / الحفظ
// //                         IconButton(
// //                           icon: Icon(
// //                             _isEditing ? Icons.save : Icons.edit,
// //                             color: _isEditing ? Colors.green : Colors.yellow,
// //                           ),
// //                           tooltip: _isEditing ? 'حفظ' : 'تعديل',
// //                           onPressed: () {
// //                             if (_isEditing) {
// //                               _saveLoanData();
// //                             } else {
// //                               setState(() => _isEditing = true);
// //                               setSheetState(() {});
// //                             }
// //                           },
// //                         ),
// //                         IconButton(
// //                           icon: const Icon(Icons.close, color: Colors.white),
// //                           onPressed: () => Navigator.pop(context),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   // Body
// //                   Expanded(
// //                     child: SingleChildScrollView(
// //                       padding: const EdgeInsets.all(12),
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.stretch,
// //                         children: [
// //                           _buildLoanBasicCard(),
// //                           const SizedBox(height: 8),
// //                           _buildCustomerInfoCard(),
// //                           const SizedBox(height: 8),
// //                           _buildGuarantorCard(),
// //                           const SizedBox(height: 8),
// //                           _buildBondCard(),
// //                           const SizedBox(height: 8),
// //                           _buildNotesCard(),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     ).whenComplete(() {
// //       if (mounted && _isEditing) setState(() => _isEditing = false);
// //     });
// //   }

// //   // ============================ بناء الواجهة الرئيسية ============================
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: CustomScrollView(
// //         slivers: [
// //           // ==================== هيدر ثابت ====================
// //           SliverAppBar(
// //             pinned: true,
// //             floating: false,
// //             backgroundColor: Colors.blue.shade800,
// //             expandedHeight: 110,
// //             iconTheme: const IconThemeData(color: Colors.white),
// //             leading: const BackButton(color: Colors.white),
// //             actions: [
// //               IconButton(
// //                 icon: const Icon(Icons.add, color: Colors.white, size: 26),
// //                 tooltip: 'إضافة دفعة',
// //                 onPressed: _addNewPayment,
// //               ),
// //               IconButton(
// //                 icon: const Icon(
// //                   Icons.info_outline,
// //                   color: Colors.yellow,
// //                   size: 26,
// //                 ),
// //                 tooltip: 'بيانات القرض',
// //                 onPressed: _showLoanDetailsSheet,
// //               ),
// //               IconButton(
// //                 icon: const Icon(
// //                   Icons.archive_outlined,
// //                   color: Colors.yellow,
// //                   size: 26,
// //                 ),
// //                 tooltip: 'نقل إلى القروض المنتهية',
// //                 onPressed: _moveToExLoans,
// //               ),
// //               const SizedBox(width: 4),
// //             ],
// //             flexibleSpace: FlexibleSpaceBar(
// //               centerTitle: true,
// //               titlePadding: const EdgeInsets.symmetric(
// //                 horizontal: 50,
// //                 vertical: 12,
// //               ),
// //               title: Text(
// //                 'تفاصيل قرض: ${widget.customerName}',
// //                 style: const TextStyle(
// //                   color: Colors.yellow,
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 16,
// //                   fontFamily: 'Amiri',
// //                 ),
// //                 maxLines: 1,
// //                 overflow: TextOverflow.ellipsis,
// //               ),
// //             ),
// //           ),

// //           // ==================== الإجماليات ====================
// //           SliverToBoxAdapter(
// //             child: Padding(
// //               padding: const EdgeInsets.all(12),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     child: _buildSummaryCard(
// //                       'إجمالي المسدد',
// //                       totalPaid,
// //                       Colors.green,
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Expanded(
// //                     child: _buildSummaryCard(
// //                       'المتبقي',
// //                       remainingAmount,
// //                       Colors.red,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),

// //           // ==================== عنوان جدول السداد ====================
// //           SliverToBoxAdapter(
// //             child: Padding(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //               child: Row(
// //                 children: [
// //                   Icon(Icons.list_alt, color: Colors.blue.shade800),
// //                   const SizedBox(width: 6),
// //                   Text(
// //                     'جدول السداد (${payments.length})',
// //                     style: TextStyle(
// //                       fontFamily: 'Amiri',
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.blue.shade800,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),

// //           // ==================== جدول السداد (SliverList) ====================
// //           if (payments.isEmpty)
// //             const SliverToBoxAdapter(
// //               child: Padding(
// //                 padding: EdgeInsets.all(24),
// //                 child: Center(
// //                   child: Text(
// //                     'لا توجد مدفوعات مسجلة بعد',
// //                     style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
// //                   ),
// //                 ),
// //               ),
// //             )
// //           else
// //             SliverToBoxAdapter(
// //               child: Padding(
// //                 padding: const EdgeInsets.symmetric(horizontal: 12),
// //                 child: _buildPaymentsTableCard(),
// //               ),
// //             ),

// //           // مساحة سفلية
// //           const SliverToBoxAdapter(child: SizedBox(height: 24)),
// //         ],
// //       ),
// //     );
// //   }

// //   // ============================ جدول السداد ============================
// //   Widget _buildPaymentsTableCard() {
// //     return Card(
// //       elevation: 2,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.stretch,
// //         children: [
// //           // Header (ثابت)
// //           Container(
// //             color: Colors.blue.shade100,
// //             child: Row(
// //               children: [
// //                 _tableHeaderCell('المبلغ', flex: 2),
// //                 _tableHeaderCell('التاريخ', flex: 3),
// //                 _tableHeaderCell('ملاحظات', flex: 3),
// //                 _tableHeaderCell('إجراءات', flex: 2),
// //               ],
// //             ),
// //           ),
// //           // Body
// //           ...payments.asMap().entries.map((entry) {
// //             final index = entry.key;
// //             final payment = entry.value;
// //             return Container(
// //               decoration: BoxDecoration(
// //                 color: index.isEven ? Colors.white : Colors.grey.shade50,
// //                 border: Border(
// //                   top: BorderSide(color: Colors.grey.shade300, width: 0.6),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   _tableDataCell(
// //                     formatNumber(payment['amount'] ?? 0),
// //                     flex: 2,
// //                     color: Colors.green.shade900,
// //                   ),
// //                   _tableDataCell(payment['payment_date'] ?? '', flex: 3),
// //                   _tableDataCell(payment['notes'] ?? 'لا يوجد', flex: 3),
// //                   Expanded(
// //                     flex: 2,
// //                     child: Row(
// //                       mainAxisAlignment: MainAxisAlignment.center,
// //                       children: [
// //                         IconButton(
// //                           icon: const Icon(
// //                             Icons.edit,
// //                             color: Colors.blue,
// //                             size: 20,
// //                           ),
// //                           tooltip: 'تعديل',
// //                           onPressed: () => _editPayment(payment),
// //                         ),
// //                         IconButton(
// //                           icon: const Icon(
// //                             Icons.delete,
// //                             color: Colors.red,
// //                             size: 20,
// //                           ),
// //                           tooltip: 'حذف',
// //                           onPressed: () => _confirmDeletePayment(payment),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             );
// //           }),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _tableHeaderCell(String text, {int flex = 1}) {
// //     return Expanded(
// //       flex: flex,
// //       child: Container(
// //         padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
// //         decoration: BoxDecoration(
// //           border: Border(
// //             left: BorderSide(color: Colors.grey.shade400, width: 0.6),
// //           ),
// //         ),
// //         child: Text(
// //           text,
// //           textAlign: TextAlign.center,
// //           style: const TextStyle(
// //             fontFamily: 'Amiri',
// //             fontWeight: FontWeight.bold,
// //             fontSize: 14,
// //             color: Colors.black87,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _tableDataCell(String text, {int flex = 1, Color? color}) {
// //     return Expanded(
// //       flex: flex,
// //       child: Container(
// //         padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
// //         decoration: BoxDecoration(
// //           border: Border(
// //             left: BorderSide(color: Colors.grey.shade300, width: 0.6),
// //           ),
// //         ),
// //         child: Text(
// //           text,
// //           textAlign: TextAlign.center,
// //           maxLines: 2,
// //           overflow: TextOverflow.ellipsis,
// //           style: TextStyle(
// //             fontFamily: 'Amiri',
// //             fontWeight: FontWeight.bold,
// //             fontSize: 13,
// //             color: color ?? Colors.black87,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSummaryCard(String title, double amount, Color color) {
// //     return Card(
// //       elevation: 3,
// //       color: const Color.fromARGB(255, 205, 216, 221),
// //       child: Padding(
// //         padding: const EdgeInsets.all(12),
// //         child: Column(
// //           children: [
// //             Text(
// //               title,
// //               style: const TextStyle(
// //                 fontFamily: 'Amiri',
// //                 fontSize: 15,
// //                 fontWeight: FontWeight.bold,
// //               ),
// //             ),
// //             const SizedBox(height: 5),
// //             Text(
// //               formatNumber(amount),
// //               style: TextStyle(
// //                 fontSize: 18,
// //                 fontFamily: 'Amiri',
// //                 fontWeight: FontWeight.bold,
// //                 color: color,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================ البطاقات (داخل BottomSheet) ============================
// //   Widget _buildLoanBasicCard() {
// //     return _sectionCard(
// //       title: 'بيانات القرض',
// //       icon: Icons.info_outline,
// //       child: Column(
// //         children: [
// //           _infoRow(
// //             label: 'المبلغ',
// //             value: formatNumber(loanData['amount'] ?? 0),
// //             editing: _isEditing,
// //             field: TextFormField(
// //               controller: _amountController,
// //               keyboardType: const TextInputType.numberWithOptions(
// //                 decimal: true,
// //               ),
// //               textAlign: TextAlign.center,
// //               decoration: const InputDecoration(
// //                 border: OutlineInputBorder(),
// //                 isDense: true,
// //               ),
// //               onChanged: (value) {
// //                 setState(() {
// //                   loanData['amount'] = double.tryParse(value) ?? 0;
// //                   _calculateRemaining();
// //                 });
// //               },
// //             ),
// //           ),
// //           _infoRow(
// //             label: 'تاريخ القرض',
// //             value: loanData['loan_date'] ?? 'غير محدد',
// //             editing: _isEditing,
// //             field: _buildDateField(
// //               '',
// //               _loanDateController,
// //               onChanged: (v) {
// //                 setState(() => loanData['loan_date'] = v);
// //               },
// //             ),
// //           ),
// //           _infoRow(
// //             label: 'تاريخ بداية السداد',
// //             value: loanData['payment_start_date'] ?? 'غير محدد',
// //             editing: _isEditing,
// //             field: _buildDateField(
// //               '',
// //               _paymentDateController,
// //               onChanged: (v) {
// //                 setState(() => loanData['payment_start_date'] = v);
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildCustomerInfoCard() {
// //     return _sectionCard(
// //       title: 'بيانات العميل',
// //       icon: Icons.person,
// //       child: Column(
// //         children: [
// //           _infoRow(
// //             label: 'اسم العميل',
// //             value: loanData['customer_name'] ?? widget.customerName,
// //           ),
// //           _infoRow(
// //             label: 'رقم الهوية',
// //             value:
// //                 (loanData['id_number'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['id_number'].toString(),
// //             editing: _isEditing,
// //             field: TextFormField(
// //               controller: _idNumberController,
// //               keyboardType: TextInputType.number,
// //               inputFormatters: [
// //                 FilteringTextInputFormatter.digitsOnly,
// //                 LengthLimitingTextInputFormatter(20),
// //               ],
// //               textAlign: TextAlign.center,
// //               decoration: const InputDecoration(
// //                 border: OutlineInputBorder(),
// //                 isDense: true,
// //               ),
// //             ),
// //           ),
// //           _infoRow(
// //             label: 'رقم الجوال',
// //             value:
// //                 (loanData['phone_number'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['phone_number'].toString(),
// //             editing: _isEditing,
// //             field: TextFormField(
// //               controller: _phoneController,
// //               keyboardType: TextInputType.phone,
// //               inputFormatters: [
// //                 FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
// //                 LengthLimitingTextInputFormatter(15),
// //               ],
// //               textAlign: TextAlign.center,
// //               decoration: const InputDecoration(
// //                 border: OutlineInputBorder(),
// //                 isDense: true,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildGuarantorCard() {
// //     return _sectionCard(
// //       title: 'معلومات الكفيل',
// //       icon: Icons.supervisor_account,
// //       child: Column(
// //         children: [
// //           _infoRow(
// //             label: 'اسم الكفيل',
// //             value:
// //                 (loanData['guarantor_name'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['guarantor_name'].toString(),
// //             editing: _isEditing,
// //             field: TextFormField(
// //               controller: _guarantorNameController,
// //               textAlign: TextAlign.center,
// //               decoration: const InputDecoration(
// //                 border: OutlineInputBorder(),
// //                 isDense: true,
// //               ),
// //             ),
// //           ),
// //           _infoRow(
// //             label: 'رقم السجل',
// //             value:
// //                 (loanData['guarantor_registry'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['guarantor_registry'].toString(),
// //             editing: _isEditing,
// //             field: TextFormField(
// //               controller: _guarantorRegistryController,
// //               keyboardType: TextInputType.number,
// //               inputFormatters: [
// //                 FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
// //                 LengthLimitingTextInputFormatter(20),
// //               ],
// //               textAlign: TextAlign.center,
// //               decoration: const InputDecoration(
// //                 border: OutlineInputBorder(),
// //                 isDense: true,
// //               ),
// //             ),
// //           ),
// //           _infoRow(
// //             label: 'رقم جوال الكفيل',
// //             value:
// //                 (loanData['guarantor_phone'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['guarantor_phone'].toString(),
// //             editing: _isEditing,
// //             field: TextFormField(
// //               controller: _guarantorPhoneController,
// //               keyboardType: TextInputType.phone,
// //               inputFormatters: [
// //                 FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
// //                 LengthLimitingTextInputFormatter(15),
// //               ],
// //               textAlign: TextAlign.center,
// //               decoration: const InputDecoration(
// //                 border: OutlineInputBorder(),
// //                 isDense: true,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildBondCard() {
// //     return _sectionCard(
// //       title: 'بيانات السند',
// //       icon: Icons.receipt_long,
// //       child: Column(
// //         children: [
// //           _infoRow(
// //             label: 'تاريخ السند',
// //             value:
// //                 (loanData['bond_date'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['bond_date'].toString(),
// //             editing: _isEditing,
// //             field: _buildDateField(
// //               '',
// //               _bondDateController,
// //               onChanged: (v) {
// //                 setState(() => loanData['bond_date'] = v);
// //               },
// //             ),
// //           ),
// //           _infoRow(
// //             label: 'تاريخ انتهاء السند',
// //             value:
// //                 (loanData['bond_expiry_date'] ?? '').toString().isEmpty
// //                     ? 'غير محدد'
// //                     : loanData['bond_expiry_date'].toString(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildNotesCard() {
// //     return _sectionCard(
// //       title: 'ملاحظات',
// //       icon: Icons.note,
// //       child: _infoRow(
// //         label: 'الملاحظات',
// //         value:
// //             (loanData['notes'] ?? '').toString().isEmpty
// //                 ? 'لا يوجد'
// //                 : loanData['notes'].toString(),
// //         editing: _isEditing,
// //         field: TextFormField(
// //           controller: _notesController,
// //           textAlign: TextAlign.center,
// //           maxLines: 2,
// //           decoration: const InputDecoration(
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _sectionCard({
// //     required String title,
// //     required IconData icon,
// //     required Widget child,
// //   }) {
// //     return Card(
// //       elevation: 2,
// //       margin: EdgeInsets.zero,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// //       child: Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.stretch,
// //           children: [
// //             Row(
// //               children: [
// //                 Icon(icon, color: Colors.blue.shade800, size: 20),
// //                 const SizedBox(width: 6),
// //                 Text(
// //                   title,
// //                   style: TextStyle(
// //                     fontFamily: 'Amiri',
// //                     fontSize: 15,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.blue.shade800,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const Divider(height: 12),
// //             child,
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _infoRow({
// //     required String label,
// //     required String value,
// //     bool editing = false,
// //     Widget? field,
// //   }) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             flex: 2,
// //             child: Text(
// //               label,
// //               style: const TextStyle(
// //                 fontFamily: 'Amiri',
// //                 fontSize: 13,
// //                 fontWeight: FontWeight.bold,
// //               ),
// //             ),
// //           ),
// //           Expanded(
// //             flex: 3,
// //             child:
// //                 editing && field != null
// //                     ? field
// //                     : Container(
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 8,
// //                         vertical: 8,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: Colors.grey[200],
// //                         borderRadius: BorderRadius.circular(6),
// //                         border: Border.all(color: Colors.grey.shade400),
// //                       ),
// //                       child: Text(
// //                         value,
// //                         textAlign: TextAlign.center,
// //                         style: const TextStyle(
// //                           fontFamily: 'Amiri',
// //                           fontSize: 13,
// //                           fontWeight: FontWeight.bold,
// //                           color: Colors.black,
// //                         ),
// //                       ),
// //                     ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   String formatNumber(dynamic value) {
// //     final numberFormat = NumberFormat('#,##0.##', 'ar');
// //     try {
// //       if (value is num) return numberFormat.format(value);
// //       if (value is String) {
// //         final clean = value.replaceAll(',', '').replaceAll('٬', '');
// //         final parsed = double.tryParse(clean);
// //         return parsed != null ? numberFormat.format(parsed) : '0';
// //       }
// //       return '0';
// //     } catch (_) {
// //       return '0';
// //     }
// //   }

// //   // ============================ النقل للقروض المنتهية ============================
// //   Future<void> _moveToExLoans() async {
// //     final confirmed = await showDialog<bool>(
// //       context: context,
// //       barrierDismissible: false,
// //       builder:
// //           (context) => AlertDialog(
// //             title: const Text(
// //               'تأكيد النقل',
// //               textAlign: TextAlign.center,
// //               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
// //             ),
// //             content: SingleChildScrollView(
// //               child: ListBody(
// //                 children: [
// //                   Text(
// //                     'هل أنت متأكد من نقل قرض الأستاذ/ ${widget.customerName} إلى القروض المنتهية؟',
// //                     style: const TextStyle(
// //                       fontSize: 16,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                     textAlign: TextAlign.center,
// //                   ),
// //                   const SizedBox(height: 15),
// //                   const Text(
// //                     '📦 سيتم نقل القرض مع كل تفاصيله ومدفوعاته',
// //                     style: TextStyle(
// //                       color: Colors.blue,
// //                       fontSize: 14,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                     textAlign: TextAlign.center,
// //                   ),
// //                   const SizedBox(height: 10),
// //                   const Text(
// //                     '⚠️ سيتم حذفه من القروض الجارية نهائياً',
// //                     style: TextStyle(
// //                       color: Colors.red,
// //                       fontSize: 14,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                     textAlign: TextAlign.center,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             actionsAlignment: MainAxisAlignment.spaceAround,
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context, false),
// //                 child: const Text(
// //                   'إلغاء',
// //                   style: TextStyle(color: Colors.blue, fontSize: 18),
// //                 ),
// //               ),
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context, true),
// //                 child: const Text(
// //                   'نقل',
// //                   style: TextStyle(color: Colors.green, fontSize: 18),
// //                 ),
// //               ),
// //             ],
// //           ),
// //     );

// //     if (confirmed != true) return;

// //     if (!mounted) return;
// //     showDialog(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (context) => const Center(child: CircularProgressIndicator()),
// //     );

// //     try {
// //       final firestore = FirebaseFirestore.instance;
// //       final loanDoc =
// //           await firestore.collection('loans').doc(widget.loanId).get();
// //       if (!loanDoc.exists) throw Exception('القرض غير موجود');

// //       final loanDataMap = loanDoc.data() as Map<String, dynamic>;
// //       final paymentsSnapshot =
// //           await firestore
// //               .collection('loans')
// //               .doc(widget.loanId)
// //               .collection('payments')
// //               .get();

// //       await firestore.collection('ex_loans').doc(widget.loanId).set({
// //         ...loanDataMap,
// //         'moved_at': FieldValue.serverTimestamp(),
// //         'moved_from': 'loans',
// //         'ex_loan_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
// //       });

// //       for (var p in paymentsSnapshot.docs) {
// //         await firestore
// //             .collection('ex_loans')
// //             .doc(widget.loanId)
// //             .collection('payments')
// //             .doc(p.id)
// //             .set(p.data());
// //       }

// //       for (var p in paymentsSnapshot.docs) {
// //         await p.reference.delete();
// //       }

// //       await firestore.collection('loans').doc(widget.loanId).delete();

// //       if (!mounted) return;
// //       Navigator.of(context).pop();
// //       _showSuccessDialog('تم نقل القرض إلى القروض المنتهية بنجاح');

// //       await Future.delayed(const Duration(seconds: 1));
// //       if (!mounted) return;
// //       Navigator.of(context).pop();
// //     } catch (e) {
// //       if (!mounted) return;
// //       Navigator.of(context).pop();
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text('حدث خطأ أثناء النقل: $e'),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //     }
// //   }
// // }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';

// class LoanDetailsScreen extends StatefulWidget {
//   final String loanId;
//   final String customerName;

//   const LoanDetailsScreen({
//     super.key,
//     required this.loanId,
//     required this.customerName,
//   });

//   @override
//   _LoanDetailsScreenState createState() => _LoanDetailsScreenState();
// }

// class _LoanDetailsScreenState extends State<LoanDetailsScreen> {
//   final List<Map<String, dynamic>> payments = [];
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   double totalPaid = 0;
//   double remainingAmount = 0;
//   Map<String, dynamic> loanData = {};
//   bool _isEditing = false;

//   // Controllers
//   final TextEditingController _amountController = TextEditingController();
//   final TextEditingController _loanDateController = TextEditingController();
//   final TextEditingController _paymentDateController = TextEditingController();
//   final TextEditingController _notesController = TextEditingController();
//   final TextEditingController _idNumberController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _guarantorNameController =
//       TextEditingController();
//   final TextEditingController _guarantorRegistryController =
//       TextEditingController();
//   final TextEditingController _guarantorPhoneController =
//       TextEditingController();
//   final TextEditingController _bondDateController = TextEditingController();
//   final TextEditingController _bondExpiryDateController =
//       TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _loadLoanData();
//     _loadPayments();
//   }

//   @override
//   void dispose() {
//     _amountController.dispose();
//     _loanDateController.dispose();
//     _paymentDateController.dispose();
//     _notesController.dispose();
//     _idNumberController.dispose();
//     _phoneController.dispose();
//     _guarantorNameController.dispose();
//     _guarantorRegistryController.dispose();
//     _guarantorPhoneController.dispose();
//     _bondDateController.dispose();
//     _bondExpiryDateController.dispose();
//     super.dispose();
//   }

//   // ============================ تحميل البيانات ============================
//   Future<void> _loadLoanData() async {
//     try {
//       final doc = await _firestore.collection('loans').doc(widget.loanId).get();
//       if (doc.exists) {
//         setState(() {
//           loanData = doc.data() as Map<String, dynamic>;

//           _amountController.text = (loanData['amount'] ?? 0).toString();
//           _loanDateController.text = loanData['loan_date'] ?? '';
//           _paymentDateController.text = loanData['payment_start_date'] ?? '';
//           _notesController.text = loanData['notes'] ?? '';
//           _idNumberController.text = loanData['id_number'] ?? '';
//           _phoneController.text = loanData['phone_number'] ?? '';
//           _guarantorNameController.text = loanData['guarantor_name'] ?? '';
//           _guarantorRegistryController.text =
//               loanData['guarantor_registry'] ?? '';
//           _guarantorPhoneController.text = loanData['guarantor_phone'] ?? '';
//           _bondDateController.text = loanData['bond_date'] ?? '';
//           _bondExpiryDateController.text = loanData['bond_expiry_date'] ?? '';

//           _calculateRemaining();
//         });
//       }
//     } catch (e) {
//       debugPrint('Error loading loan data: $e');
//     }
//   }

//   Future<void> _loadPayments() async {
//     try {
//       final querySnapshot =
//           await _firestore
//               .collection('loans')
//               .doc(widget.loanId)
//               .collection('payments')
//               .orderBy('payment_date', descending: false)
//               .get();

//       setState(() {
//         payments.clear();
//         totalPaid = 0;

//         for (var doc in querySnapshot.docs) {
//           final paymentData = doc.data();
//           payments.add({
//             'amount': paymentData['amount'],
//             'payment_date': paymentData['payment_date'],
//             'notes': paymentData['notes'] ?? '',
//           });
//           totalPaid += (paymentData['amount'] ?? 0);
//         }

//         _calculateRemaining();
//       });
//     } catch (e) {
//       debugPrint('Error loading payments: $e');
//     }
//   }

//   void _calculateRemaining() {
//     setState(() {
//       remainingAmount = (loanData['amount'] ?? 0) - totalPaid;
//     });
//   }

//   void _toggleEditing() {
//     setState(() => _isEditing = !_isEditing);
//   }

//   // ============================ حساب تاريخ انتهاء السند ============================
//   // ✅ تاريخ انتهاء السند = تاريخ السند + 4 سنوات بالظبط
//   String _calculateBondExpiryDate(String bondDate) {
//     if (bondDate.trim().isEmpty) return '';
//     try {
//       final parts = bondDate.split('-');
//       if (parts.length != 3) return '';
//       final year = int.parse(parts[0]);
//       final month = int.parse(parts[1]);
//       final day = int.parse(parts[2]);
//       final date = DateTime(year, month, day);
//       final expiry = DateTime(date.year + 4, date.month, date.day);
//       return DateFormat('yyyy-MM-dd').format(expiry);
//     } catch (_) {
//       return '';
//     }
//   }

//   // ============================ حفظ البيانات ============================
//   Future<void> _saveLoanData() async {
//     try {
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => const Center(child: CircularProgressIndicator()),
//       );

//       await _firestore.collection('loans').doc(widget.loanId).update({
//         'amount': double.tryParse(_amountController.text) ?? 0,
//         'loan_date': _loanDateController.text,
//         'payment_start_date': _paymentDateController.text,
//         'notes': _notesController.text,
//         'id_number': _idNumberController.text,
//         'search': _idNumberController.text,
//         'phone_number': _phoneController.text,
//         'guarantor_name': _guarantorNameController.text,
//         'guarantor_registry': _guarantorRegistryController.text,
//         'guarantor_phone': _guarantorPhoneController.text,
//         'bond_date': _bondDateController.text,
//         'bond_expiry_date': _bondExpiryDateController.text,
//         'last_update': DateFormat('yyyy-MM-dd').format(DateTime.now()),
//       });

//       if (!mounted) return;
//       Navigator.of(context).pop();

//       setState(() {
//         loanData = {
//           ...loanData,
//           'amount': double.tryParse(_amountController.text) ?? 0,
//           'loan_date': _loanDateController.text,
//           'payment_start_date': _paymentDateController.text,
//           'notes': _notesController.text,
//           'id_number': _idNumberController.text,
//           'search': _idNumberController.text,
//           'phone_number': _phoneController.text,
//           'guarantor_name': _guarantorNameController.text,
//           'guarantor_registry': _guarantorRegistryController.text,
//           'guarantor_phone': _guarantorPhoneController.text,
//           'bond_date': _bondDateController.text,
//           'bond_expiry_date': _bondExpiryDateController.text,
//         };
//         _calculateRemaining();
//       });

//       _showSuccessDialog('تم حفظ بيانات القرض بنجاح');
//       _toggleEditing();
//     } catch (e) {
//       if (!mounted) return;
//       Navigator.of(context).pop();
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
//     }
//   }

//   void _showSuccessDialog(String message) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder:
//           (context) => AlertDialog(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             content: Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(Icons.check_circle, color: Colors.green, size: 80),
//                   const SizedBox(height: 20),
//                   Text(
//                     message,
//                     style: const TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.green,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 30,
//                         vertical: 12,
//                       ),
//                     ),
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text('حسناً', style: TextStyle(fontSize: 18)),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//     );
//   }

//   // ============================ أدوات التاريخ ============================
//   Future<DateTime?> _selectDate(
//     BuildContext context,
//     TextEditingController controller,
//   ) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//       builder:
//           (context, child) => Theme(
//             data: ThemeData.light().copyWith(
//               colorScheme: ColorScheme.light(
//                 primary: Colors.blue.shade800,
//                 onPrimary: Colors.white,
//                 surface: Colors.white,
//                 onSurface: Colors.black,
//               ),
//               dialogBackgroundColor: Colors.white,
//             ),
//             child: child!,
//           ),
//     );

//     if (picked != null) {
//       controller.text = DateFormat('yyyy-MM-dd').format(picked);
//       return picked;
//     }
//     return null;
//   }

//   int _convertArabicMonthToNumber(String month) {
//     const arabicMonths = {
//       "محرم": 1,
//       "صفر": 2,
//       "ربيع الأول": 3,
//       "ربيع الثاني": 4,
//       "جمادى الأولى": 5,
//       "جمادى الآخرة": 6,
//       "رجب": 7,
//       "شعبان": 8,
//       "رمضان": 9,
//       "شوال": 10,
//       "ذو القعدة": 11,
//       "ذو الحجة": 12,
//     };
//     return arabicMonths[month] ?? 0;
//   }

//   Future<void> _showManualDateInputDialog(
//     BuildContext context,
//     TextEditingController controller,
//   ) async {
//     final dayController = TextEditingController();
//     final monthController = TextEditingController();
//     final yearController = TextEditingController();

//     await showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text(
//               "أدخل تاريخ السداد يدويًا",
//               textAlign: TextAlign.center,
//             ),
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: dayController,
//                   decoration: const InputDecoration(
//                     labelText: "اليوم (رقم)",
//                     border: OutlineInputBorder(),
//                   ),
//                   keyboardType: TextInputType.number,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: monthController,
//                   decoration: const InputDecoration(
//                     labelText: "الشهر (اسم أو رقم)",
//                     border: OutlineInputBorder(),
//                     hintText: "مثال: ربيع الأول أو 3",
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: yearController,
//                   decoration: const InputDecoration(
//                     labelText: "السنة (رقم)",
//                     border: OutlineInputBorder(),
//                   ),
//                   keyboardType: TextInputType.number,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//             actions: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text(
//                       "إلغاء",
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () {
//                       final dayInt = int.tryParse(dayController.text) ?? 0;
//                       final monthInt =
//                           int.tryParse(monthController.text) ??
//                           _convertArabicMonthToNumber(monthController.text);
//                       final yearInt = int.tryParse(yearController.text) ?? 0;

//                       if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
//                         final date = DateTime(yearInt, monthInt, dayInt);
//                         controller.text = DateFormat('yyyy-MM-dd').format(date);
//                         Navigator.pop(context);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text(
//                               "⚠️ تاريخ غير صحيح. يرجى التحقق من المدخلات",
//                             ),
//                           ),
//                         );
//                       }
//                     },
//                     child: Text(
//                       "حفظ",
//                       style: TextStyle(color: Colors.blue.shade800),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//     );
//   }

//   Widget _buildDateField(
//     String label,
//     TextEditingController controller, {
//     Function(String)? onChanged,
//   }) {
//     return TextFormField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         border: const OutlineInputBorder(),
//         suffixIcon: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
//               onPressed: () async {
//                 final date = await _selectDate(context, controller);
//                 if (date != null && onChanged != null)
//                   onChanged(controller.text);
//               },
//             ),
//             IconButton(
//               icon: Icon(Icons.edit, color: Colors.blue.shade800),
//               onPressed: () async {
//                 await _showManualDateInputDialog(context, controller);
//                 if (onChanged != null) onChanged(controller.text);
//               },
//             ),
//           ],
//         ),
//       ),
//       readOnly: true,
//       textAlign: TextAlign.right,
//     );
//   }

//   // ============================ السداد ============================
//   void _addNewPayment() {
//     final amountController = TextEditingController();
//     final dateController = TextEditingController(
//       text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
//     );
//     final notesController = TextEditingController();

//     showDialog(
//       context: context,
//       builder:
//           (dialogContext) => AlertDialog(
//             title: const Text('إضافة سداد جديد', textAlign: TextAlign.center),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     controller: amountController,
//                     decoration: const InputDecoration(
//                       labelText: 'المبلغ ',
//                       border: OutlineInputBorder(),
//                       hintText: 'إذا تركت فارغًا، سيتم تسجيل السداد بدون مبلغ',
//                     ),
//                     keyboardType: const TextInputType.numberWithOptions(
//                       decimal: true,
//                     ),
//                     textAlign: TextAlign.right,
//                   ),
//                   const SizedBox(height: 10),
//                   _buildDateField('تاريخ السداد ', dateController),
//                   const SizedBox(height: 10),
//                   TextField(
//                     controller: notesController,
//                     decoration: const InputDecoration(
//                       labelText: 'ملاحظات إضافية (اختياري)',
//                       border: OutlineInputBorder(),
//                     ),
//                     textAlign: TextAlign.right,
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(dialogContext),
//                     child: const Text(
//                       'إلغاء',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 30,
//                         vertical: 12,
//                       ),
//                     ),
//                     onPressed: () async {
//                       try {
//                         final amount =
//                             amountController.text.isEmpty
//                                 ? 0.0
//                                 : double.parse(amountController.text);
//                         final paymentDate =
//                             dateController.text.isEmpty
//                                 ? DateFormat(
//                                   'yyyy-MM-dd',
//                                 ).format(DateTime.now())
//                                 : dateController.text;

//                         // ✅ إغلاق dialog الإدخال
//                         if (!mounted) return;
//                         Navigator.pop(dialogContext);

//                         // ✅ سؤال المستخدم: حفظ فقط أم حفظ مع تنبيه
//                         final action = await _askSaveAction();
//                         if (action == null) return;

//                         // ✅ الحفظ
//                         await _firestore
//                             .collection('loans')
//                             .doc(widget.loanId)
//                             .collection('payments')
//                             .add({
//                               'amount': amount,
//                               'payment_date': paymentDate,
//                               'notes': notesController.text,
//                               'timestamp': FieldValue.serverTimestamp(),
//                             });

//                         if (!mounted) return;
//                         _showSuccessDialog('تم إضافة السداد بنجاح');
//                         _loadPayments();

//                         // ✅ لو اختار إرسال تنبيه
//                         if (action == 'save_with_notify') {
//                           await _sendLoanWhatsAppNotification();
//                         }
//                       } catch (e) {
//                         if (!mounted) return;
//                         ScaffoldMessenger.of(
//                           context,
//                         ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
//                       }
//                     },
//                     child: const Text('حفظ', style: TextStyle(fontSize: 18)),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//     );
//   }

//   // ✅ Dialog اختيار: حفظ فقط / حفظ مع إرسال تنبيه
//   Future<String?> _askSaveAction() async {
//     String selectedAction = 'save_with_notify';

//     return showDialog<String>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: const Text(
//                 'حفظ السداد',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.blue,
//                 ),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'اختر طريقة الحفظ:',
//                       style: TextStyle(
//                         fontFamily: 'Amiri',
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),

//                     // ✅ حفظ فقط
//                     RadioListTile<String>(
//                       value: 'save_only',
//                       groupValue: selectedAction,
//                       onChanged: (value) {
//                         setDialogState(() => selectedAction = value!);
//                       },
//                       title: const Text(
//                         'حفظ فقط',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       secondary: const Icon(Icons.save, color: Colors.blue),
//                       activeColor: Colors.blue,
//                       contentPadding: EdgeInsets.zero,
//                     ),

//                     // ✅ حفظ + إرسال تنبيه
//                     RadioListTile<String>(
//                       value: 'save_with_notify',
//                       groupValue: selectedAction,
//                       onChanged: (value) {
//                         setDialogState(() => selectedAction = value!);
//                       },
//                       title: const Text(
//                         'حفظ مع إرسال تنبيه للعميل',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       subtitle: const Text(
//                         'سيتم إرسال رسالة واتساب للعميل',
//                         style: TextStyle(
//                           fontFamily: 'Amiri',
//                           fontSize: 12,
//                           color: Colors.grey,
//                         ),
//                       ),
//                       secondary: const Icon(
//                         Icons.notifications_active,
//                         color: Colors.green,
//                       ),
//                       activeColor: Colors.green,
//                       contentPadding: EdgeInsets.zero,
//                     ),

//                     // ✅ تحذير لو مفيش رقم
//                     if (selectedAction == 'save_with_notify' &&
//                         (_phoneController.text.trim().isEmpty &&
//                             (loanData["phone_number"] ?? "")
//                                 .toString()
//                                 .trim()
//                                 .isEmpty)) ...[
//                       const SizedBox(height: 10),
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: Colors.orange[50],
//                           border: Border.all(color: Colors.orange),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Row(
//                           children: [
//                             Icon(
//                               Icons.warning_amber_rounded,
//                               color: Colors.orange,
//                               size: 20,
//                             ),
//                             SizedBox(width: 8),
//                             Expanded(
//                               child: Text(
//                                 '⚠️ رقم الجوال غير مسجل - سيتم الحفظ فقط',
//                                 style: TextStyle(
//                                   fontFamily: 'Amiri',
//                                   fontSize: 12,
//                                   color: Colors.orange,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               actionsAlignment: MainAxisAlignment.spaceAround,
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext, null),
//                   child: const Text(
//                     'إلغاء',
//                     style: TextStyle(
//                       fontFamily: 'Amiri',
//                       fontSize: 16,
//                       color: Colors.grey,
//                     ),
//                   ),
//                 ),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 20,
//                       vertical: 10,
//                     ),
//                   ),
//                   onPressed: () {
//                     Navigator.pop(dialogContext, selectedAction);
//                   },
//                   child: const Text(
//                     'تنفيذ',
//                     style: TextStyle(
//                       fontFamily: 'Amiri',
//                       fontSize: 16,
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   // ✅ إرسال رسالة واتساب للعميل بعد تحديث السداد
//   Future<void> _sendLoanWhatsAppNotification() async {
//     try {
//       // ✅ البحث في عدة مفاتيح محتملة
//       String rawPhone =
//           (_phoneController.text.trim().isNotEmpty
//                   ? _phoneController.text
//                   : (loanData["phone_number"] ??
//                       loanData["رقم الجوال"] ??
//                       loanData["phone"] ??
//                       loanData["mobile"] ??
//                       ""))
//               .toString()
//               .trim();

//       // ✅ لو لسه فاضي، نقرأ مباشرة من Firestore
//       if (rawPhone.isEmpty) {
//         try {
//           final doc =
//               await FirebaseFirestore.instance
//                   .collection("loans")
//                   .doc(widget.loanId)
//                   .get();
//           if (doc.exists) {
//             final data = doc.data()!;
//             rawPhone =
//                 (data["phone_number"] ?? data["رقم الجوال"] ?? "")
//                     .toString()
//                     .trim();
//           }
//         } catch (e) {
//           debugPrint("خطأ في قراءة رقم الجوال من Firestore: $e");
//         }
//       }

//       if (rawPhone.isEmpty) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text(
//                 '⚠️ رقم الجوال غير مسجل - لم يتم إرسال التنبيه',
//                 style: TextStyle(fontFamily: 'Amiri'),
//               ),
//               backgroundColor: Colors.orange,
//             ),
//           );
//         }
//         return;
//       }

//       // ✅ تنضيف الرقم: شيل أي رموز وخلي الأرقام بس
//       String phone = rawPhone.replaceAll(RegExp(r'[^\d]'), '').trim();

//       // ✅ لو الرقم يبدأ بـ 0، شيل الصفر
//       if (phone.startsWith('0')) {
//         phone = phone.substring(1);
//       }

//       // ✅ ضيف كود الدولة (السعودية = 966) لو مش موجود
//       const String countryCode = '966';
//       if (!phone.startsWith(countryCode)) {
//         phone = '$countryCode$phone';
//       }

//       debugPrint("📱 الرقم النهائي: $phone"); // للتشخيص

//       // ✅ نص الرسالة
//       const String message =
//           'عزيزى العميل ..... تم تحديث سداد القرض الحسن الخاص بكم ؛ يمكنكم مراجعة ذلك الرابط للتاكد:\n'
//           'https://al-mazhar25.web.app/';

//       // ✅ بناء رابط الواتساب
//       final String whatsappUrl =
//           'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';

//       final Uri uri = Uri.parse(whatsappUrl);

//       if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
//         throw Exception('Could not launch WhatsApp');
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//               '✅ تم إرسال التنبيه للعميل عبر واتساب',
//               style: TextStyle(fontFamily: 'Amiri'),
//             ),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       debugPrint("❌ خطأ في إرسال الواتساب: $e");
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               '⚠️ لم نتمكن من فتح واتساب: $e',
//               style: const TextStyle(fontFamily: 'Amiri'),
//             ),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _editPayment(Map<String, dynamic> payment) async {
//     final amountController = TextEditingController(
//       text: (payment['amount'] ?? 0).toString(),
//     );
//     final dateController = TextEditingController(
//       text: payment['payment_date'] ?? '',
//     );
//     final notesController = TextEditingController(text: payment['notes'] ?? '');

//     await showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('تعديل السداد', textAlign: TextAlign.center),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     controller: amountController,
//                     decoration: const InputDecoration(
//                       labelText: 'المبلغ',
//                       border: OutlineInputBorder(),
//                     ),
//                     keyboardType: const TextInputType.numberWithOptions(
//                       decimal: true,
//                     ),
//                     textAlign: TextAlign.right,
//                   ),
//                   const SizedBox(height: 10),
//                   _buildDateField('تاريخ السداد', dateController),
//                   const SizedBox(height: 10),
//                   TextField(
//                     controller: notesController,
//                     decoration: const InputDecoration(
//                       labelText: 'ملاحظات إضافية',
//                       border: OutlineInputBorder(),
//                     ),
//                     textAlign: TextAlign.right,
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text(
//                       'إلغاء',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 30,
//                         vertical: 12,
//                       ),
//                     ),
//                     onPressed: () async {
//                       if (amountController.text.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('يجب إدخال مبلغ السداد'),
//                           ),
//                         );
//                         return;
//                       }
//                       try {
//                         final amount = double.parse(amountController.text);
//                         final querySnapshot =
//                             await _firestore
//                                 .collection('loans')
//                                 .doc(widget.loanId)
//                                 .collection('payments')
//                                 .where(
//                                   'payment_date',
//                                   isEqualTo: payment['payment_date'],
//                                 )
//                                 .where('amount', isEqualTo: payment['amount'])
//                                 .get();

//                         if (querySnapshot.docs.isNotEmpty) {
//                           final paymentId = querySnapshot.docs.first.id;
//                           await _firestore
//                               .collection('loans')
//                               .doc(widget.loanId)
//                               .collection('payments')
//                               .doc(paymentId)
//                               .update({
//                                 'amount': amount,
//                                 'payment_date': dateController.text,
//                                 'notes': notesController.text,
//                               });

//                           if (!mounted) return;
//                           Navigator.pop(context);
//                           _showSuccessDialog('تم تعديل السداد بنجاح');
//                           _loadPayments();
//                         }
//                       } catch (e) {
//                         ScaffoldMessenger.of(
//                           context,
//                         ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
//                       }
//                     },
//                     child: const Text('حفظ', style: TextStyle(fontSize: 18)),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//     );
//   }

//   void _confirmDeletePayment(Map<String, dynamic> payment) {
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('تأكيد الحذف'),
//             content: Text(
//               'هل أنت متأكد من حذف سداد ${payment['payment_date']} بقيمة ${formatNumber(payment['amount'])}؟',
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('إلغاء'),
//               ),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                 onPressed: () async {
//                   Navigator.pop(context);
//                   await _deletePayment(payment);
//                 },
//                 child: const Text('حذف', style: TextStyle(color: Colors.white)),
//               ),
//             ],
//           ),
//     );
//   }

//   Future<void> _deletePayment(Map<String, dynamic> payment) async {
//     try {
//       final querySnapshot =
//           await _firestore
//               .collection('loans')
//               .doc(widget.loanId)
//               .collection('payments')
//               .where('payment_date', isEqualTo: payment['payment_date'])
//               .where('amount', isEqualTo: payment['amount'])
//               .get();

//       if (querySnapshot.docs.isNotEmpty) {
//         final paymentId = querySnapshot.docs.first.id;
//         await _firestore
//             .collection('loans')
//             .doc(widget.loanId)
//             .collection('payments')
//             .doc(paymentId)
//             .delete();

//         _showSuccessDialog('تم حذف السداد بنجاح');
//         _loadPayments();
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
//     }
//   }

//   // ============================ BottomSheet: بيانات القرض ============================
//   void _showLoanDetailsSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setSheetState) {
//             return Container(
//               height: MediaQuery.of(context).size.height * 0.85,
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//               ),
//               child: Column(
//                 children: [
//                   // Header
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 12,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.shade800,
//                       borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(20),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.info_outline,
//                           color: Colors.white,
//                           size: 24,
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             'بيانات القرض - ${widget.customerName}',
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               fontFamily: 'Amiri',
//                             ),
//                           ),
//                         ),
//                         // زر التعديل / الحفظ
//                         IconButton(
//                           icon: Icon(
//                             _isEditing ? Icons.save : Icons.edit,
//                             color: _isEditing ? Colors.green : Colors.yellow,
//                           ),
//                           tooltip: _isEditing ? 'حفظ' : 'تعديل',
//                           onPressed: () {
//                             if (_isEditing) {
//                               _saveLoanData();
//                             } else {
//                               setState(() => _isEditing = true);
//                               setSheetState(() {});
//                             }
//                           },
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.close, color: Colors.white),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                       ],
//                     ),
//                   ),
//                   // Body
//                   Expanded(
//                     child: SingleChildScrollView(
//                       padding: const EdgeInsets.all(12),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           _buildLoanBasicCard(),
//                           const SizedBox(height: 8),
//                           _buildCustomerInfoCard(),
//                           const SizedBox(height: 8),
//                           _buildGuarantorCard(),
//                           const SizedBox(height: 8),
//                           _buildBondCard(),
//                           const SizedBox(height: 8),
//                           _buildNotesCard(),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     ).whenComplete(() {
//       if (mounted && _isEditing) setState(() => _isEditing = false);
//     });
//   }

//   // ============================ بناء الواجهة الرئيسية ============================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: CustomScrollView(
//         slivers: [
//           // ==================== هيدر ثابت ====================
//           SliverAppBar(
//             pinned: true,
//             floating: false,
//             backgroundColor: Colors.blue.shade800,
//             expandedHeight: 110,
//             iconTheme: const IconThemeData(color: Colors.white),
//             leading: const BackButton(color: Colors.white),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.add, color: Colors.white, size: 26),
//                 tooltip: 'إضافة دفعة',
//                 onPressed: _addNewPayment,
//               ),
//               IconButton(
//                 icon: const Icon(
//                   Icons.info_outline,
//                   color: Colors.yellow,
//                   size: 26,
//                 ),
//                 tooltip: 'بيانات القرض',
//                 onPressed: _showLoanDetailsSheet,
//               ),
//               IconButton(
//                 icon: const Icon(
//                   Icons.archive_outlined,
//                   color: Colors.yellow,
//                   size: 26,
//                 ),
//                 tooltip: 'نقل إلى القروض المنتهية',
//                 onPressed: _moveToExLoans,
//               ),
//               const SizedBox(width: 4),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               centerTitle: true,
//               titlePadding: const EdgeInsets.symmetric(
//                 horizontal: 50,
//                 vertical: 12,
//               ),
//               title: Text(
//                 'تفاصيل قرض: ${widget.customerName}',
//                 style: const TextStyle(
//                   color: Colors.yellow,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                   fontFamily: 'Amiri',
//                 ),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ),

//           // ==================== الإجماليات ====================
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: _buildSummaryCard(
//                       'إجمالي المسدد',
//                       totalPaid,
//                       Colors.green,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _buildSummaryCard(
//                       'المتبقي',
//                       remainingAmount,
//                       Colors.red,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // ==================== عنوان جدول السداد ====================
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               child: Row(
//                 children: [
//                   Icon(Icons.list_alt, color: Colors.blue.shade800),
//                   const SizedBox(width: 6),
//                   Text(
//                     'جدول السداد (${payments.length})',
//                     style: TextStyle(
//                       fontFamily: 'Amiri',
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.blue.shade800,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // ==================== جدول السداد (SliverList) ====================
//           if (payments.isEmpty)
//             const SliverToBoxAdapter(
//               child: Padding(
//                 padding: EdgeInsets.all(24),
//                 child: Center(
//                   child: Text(
//                     'لا توجد مدفوعات مسجلة بعد',
//                     style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
//                   ),
//                 ),
//               ),
//             )
//           else
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                 child: _buildPaymentsTableCard(),
//               ),
//             ),

//           // مساحة سفلية
//           const SliverToBoxAdapter(child: SizedBox(height: 24)),
//         ],
//       ),
//     );
//   }

//   // ============================ جدول السداد ============================
//   Widget _buildPaymentsTableCard() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       clipBehavior: Clip.antiAlias,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           // Header (ثابت)
//           Container(
//             color: Colors.blue.shade100,
//             child: Row(
//               children: [
//                 _tableHeaderCell('المبلغ', flex: 2),
//                 _tableHeaderCell('التاريخ', flex: 3),
//                 _tableHeaderCell('ملاحظات', flex: 3),
//                 _tableHeaderCell('إجراءات', flex: 2),
//               ],
//             ),
//           ),
//           // Body
//           ...payments.asMap().entries.map((entry) {
//             final index = entry.key;
//             final payment = entry.value;
//             return Container(
//               decoration: BoxDecoration(
//                 color: index.isEven ? Colors.white : Colors.grey.shade50,
//                 border: Border(
//                   top: BorderSide(color: Colors.grey.shade300, width: 0.6),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   _tableDataCell(
//                     formatNumber(payment['amount'] ?? 0),
//                     flex: 2,
//                     color: Colors.green.shade900,
//                   ),
//                   _tableDataCell(payment['payment_date'] ?? '', flex: 3),
//                   _tableDataCell(payment['notes'] ?? 'لا يوجد', flex: 3),
//                   Expanded(
//                     flex: 2,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         IconButton(
//                           icon: const Icon(
//                             Icons.edit,
//                             color: Colors.blue,
//                             size: 20,
//                           ),
//                           tooltip: 'تعديل',
//                           onPressed: () => _editPayment(payment),
//                         ),
//                         IconButton(
//                           icon: const Icon(
//                             Icons.delete,
//                             color: Colors.red,
//                             size: 20,
//                           ),
//                           tooltip: 'حذف',
//                           onPressed: () => _confirmDeletePayment(payment),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }),
//         ],
//       ),
//     );
//   }

//   Widget _tableHeaderCell(String text, {int flex = 1}) {
//     return Expanded(
//       flex: flex,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
//         decoration: BoxDecoration(
//           border: Border(
//             left: BorderSide(color: Colors.grey.shade400, width: 0.6),
//           ),
//         ),
//         child: Text(
//           text,
//           textAlign: TextAlign.center,
//           style: const TextStyle(
//             fontFamily: 'Amiri',
//             fontWeight: FontWeight.bold,
//             fontSize: 14,
//             color: Colors.black87,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _tableDataCell(String text, {int flex = 1, Color? color}) {
//     return Expanded(
//       flex: flex,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
//         decoration: BoxDecoration(
//           border: Border(
//             left: BorderSide(color: Colors.grey.shade300, width: 0.6),
//           ),
//         ),
//         child: Text(
//           text,
//           textAlign: TextAlign.center,
//           maxLines: 2,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontWeight: FontWeight.bold,
//             fontSize: 13,
//             color: color ?? Colors.black87,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryCard(String title, double amount, Color color) {
//     return Card(
//       elevation: 3,
//       color: const Color.fromARGB(255, 205, 216, 221),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Text(
//               title,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 15,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 5),
//             Text(
//               formatNumber(amount),
//               style: TextStyle(
//                 fontSize: 18,
//                 fontFamily: 'Amiri',
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================ البطاقات (داخل BottomSheet) ============================
//   Widget _buildLoanBasicCard() {
//     return _sectionCard(
//       title: 'بيانات القرض',
//       icon: Icons.info_outline,
//       child: Column(
//         children: [
//           _infoRow(
//             label: 'المبلغ',
//             value: formatNumber(loanData['amount'] ?? 0),
//             editing: _isEditing,
//             field: TextFormField(
//               controller: _amountController,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               textAlign: TextAlign.center,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 isDense: true,
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   loanData['amount'] = double.tryParse(value) ?? 0;
//                   _calculateRemaining();
//                 });
//               },
//             ),
//           ),
//           _infoRow(
//             label: 'تاريخ القرض',
//             value: loanData['loan_date'] ?? 'غير محدد',
//             editing: _isEditing,
//             field: _buildDateField(
//               '',
//               _loanDateController,
//               onChanged: (v) {
//                 setState(() => loanData['loan_date'] = v);
//               },
//             ),
//           ),
//           _infoRow(
//             label: 'تاريخ بداية السداد',
//             value: loanData['payment_start_date'] ?? 'غير محدد',
//             editing: _isEditing,
//             field: _buildDateField(
//               '',
//               _paymentDateController,
//               onChanged: (v) {
//                 setState(() => loanData['payment_start_date'] = v);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomerInfoCard() {
//     return _sectionCard(
//       title: 'بيانات العميل',
//       icon: Icons.person,
//       child: Column(
//         children: [
//           _infoRow(
//             label: 'اسم العميل',
//             value: loanData['customer_name'] ?? widget.customerName,
//           ),
//           _infoRow(
//             label: 'رقم الهوية',
//             value:
//                 (loanData['id_number'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['id_number'].toString(),
//             editing: _isEditing,
//             field: TextFormField(
//               controller: _idNumberController,
//               keyboardType: TextInputType.number,
//               inputFormatters: [
//                 FilteringTextInputFormatter.digitsOnly,
//                 LengthLimitingTextInputFormatter(20),
//               ],
//               textAlign: TextAlign.center,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 isDense: true,
//               ),
//             ),
//           ),
//           _infoRow(
//             label: 'رقم الجوال',
//             value:
//                 (loanData['phone_number'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['phone_number'].toString(),
//             editing: _isEditing,
//             field: TextFormField(
//               controller: _phoneController,
//               keyboardType: TextInputType.phone,
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
//                 LengthLimitingTextInputFormatter(15),
//               ],
//               textAlign: TextAlign.center,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 isDense: true,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGuarantorCard() {
//     return _sectionCard(
//       title: 'معلومات الكفيل',
//       icon: Icons.supervisor_account,
//       child: Column(
//         children: [
//           _infoRow(
//             label: 'اسم الكفيل',
//             value:
//                 (loanData['guarantor_name'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['guarantor_name'].toString(),
//             editing: _isEditing,
//             field: TextFormField(
//               controller: _guarantorNameController,
//               textAlign: TextAlign.center,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 isDense: true,
//               ),
//             ),
//           ),
//           _infoRow(
//             label: 'رقم السجل',
//             value:
//                 (loanData['guarantor_registry'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['guarantor_registry'].toString(),
//             editing: _isEditing,
//             field: TextFormField(
//               controller: _guarantorRegistryController,
//               keyboardType: TextInputType.number,
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
//                 LengthLimitingTextInputFormatter(20),
//               ],
//               textAlign: TextAlign.center,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 isDense: true,
//               ),
//             ),
//           ),
//           _infoRow(
//             label: 'رقم جوال الكفيل',
//             value:
//                 (loanData['guarantor_phone'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['guarantor_phone'].toString(),
//             editing: _isEditing,
//             field: TextFormField(
//               controller: _guarantorPhoneController,
//               keyboardType: TextInputType.phone,
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
//                 LengthLimitingTextInputFormatter(15),
//               ],
//               textAlign: TextAlign.center,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 isDense: true,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBondCard() {
//     return _sectionCard(
//       title: 'بيانات السند',
//       icon: Icons.receipt_long,
//       child: Column(
//         children: [
//           _infoRow(
//             label: 'تاريخ السند',
//             value:
//                 (loanData['bond_date'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['bond_date'].toString(),
//             editing: _isEditing,
//             field: _buildDateField(
//               '',
//               _bondDateController,
//               onChanged: (v) {
//                 setState(() {
//                   loanData['bond_date'] = v;
//                   // ✅ حساب تاريخ الانتهاء تلقائياً (بعد 4 سنوات)
//                   final expiry = _calculateBondExpiryDate(v);
//                   _bondExpiryDateController.text = expiry;
//                   loanData['bond_expiry_date'] = expiry;
//                 });
//               },
//             ),
//           ),
//           _infoRow(
//             label: 'تاريخ انتهاء السند',
//             value:
//                 (loanData['bond_expiry_date'] ?? '').toString().isEmpty
//                     ? 'غير محدد'
//                     : loanData['bond_expiry_date'].toString(),
//             editing: _isEditing,
//             field: _buildDateField(
//               '',
//               _bondExpiryDateController,
//               onChanged: (v) {
//                 setState(() => loanData['bond_expiry_date'] = v);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNotesCard() {
//     return _sectionCard(
//       title: 'ملاحظات',
//       icon: Icons.note,
//       child: _infoRow(
//         label: 'الملاحظات',
//         value:
//             (loanData['notes'] ?? '').toString().isEmpty
//                 ? 'لا يوجد'
//                 : loanData['notes'].toString(),
//         editing: _isEditing,
//         field: TextFormField(
//           controller: _notesController,
//           textAlign: TextAlign.center,
//           maxLines: 2,
//           decoration: const InputDecoration(
//             border: OutlineInputBorder(),
//             isDense: true,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _sectionCard({
//     required String title,
//     required IconData icon,
//     required Widget child,
//   }) {
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Row(
//               children: [
//                 Icon(icon, color: Colors.blue.shade800, size: 20),
//                 const SizedBox(width: 6),
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontFamily: 'Amiri',
//                     fontSize: 15,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.blue.shade800,
//                   ),
//                 ),
//               ],
//             ),
//             const Divider(height: 12),
//             child,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _infoRow({
//     required String label,
//     required String value,
//     bool editing = false,
//     Widget? field,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 13,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child:
//                 editing && field != null
//                     ? field
//                     : Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 8,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[200],
//                         borderRadius: BorderRadius.circular(6),
//                         border: Border.all(color: Colors.grey.shade400),
//                       ),
//                       child: Text(
//                         value,
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(
//                           fontFamily: 'Amiri',
//                           fontSize: 13,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black,
//                         ),
//                       ),
//                     ),
//           ),
//         ],
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat('#,##0.##', 'ar');
//     try {
//       if (value is num) return numberFormat.format(value);
//       if (value is String) {
//         final clean = value.replaceAll(',', '').replaceAll('٬', '');
//         final parsed = double.tryParse(clean);
//         return parsed != null ? numberFormat.format(parsed) : '0';
//       }
//       return '0';
//     } catch (_) {
//       return '0';
//     }
//   }

//   // ============================ النقل للقروض المنتهية ============================
//   Future<void> _moveToExLoans() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder:
//           (context) => AlertDialog(
//             title: const Text(
//               'تأكيد النقل',
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             content: SingleChildScrollView(
//               child: ListBody(
//                 children: [
//                   Text(
//                     'هل أنت متأكد من نقل قرض الأستاذ/ ${widget.customerName} إلى القروض المنتهية؟',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 15),
//                   const Text(
//                     '📦 سيتم نقل القرض مع كل تفاصيله ومدفوعاته',
//                     style: TextStyle(
//                       color: Colors.blue,
//                       fontSize: 14,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 10),
//                   const Text(
//                     '⚠️ سيتم حذفه من القروض الجارية نهائياً',
//                     style: TextStyle(
//                       color: Colors.red,
//                       fontSize: 14,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//             actionsAlignment: MainAxisAlignment.spaceAround,
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text(
//                   'إلغاء',
//                   style: TextStyle(color: Colors.blue, fontSize: 18),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: const Text(
//                   'نقل',
//                   style: TextStyle(color: Colors.green, fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//     );

//     if (confirmed != true) return;

//     if (!mounted) return;
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Center(child: CircularProgressIndicator()),
//     );

//     try {
//       final firestore = FirebaseFirestore.instance;
//       final loanDoc =
//           await firestore.collection('loans').doc(widget.loanId).get();
//       if (!loanDoc.exists) throw Exception('القرض غير موجود');

//       final loanDataMap = loanDoc.data() as Map<String, dynamic>;
//       final originalTimestamp =
//           (loanDataMap['created_at'] is Timestamp
//               ? loanDataMap['created_at'] as Timestamp
//               : null) ??
//           (loanDataMap['timestamp'] is Timestamp
//               ? loanDataMap['timestamp'] as Timestamp
//               : Timestamp.now());
//       final paymentsSnapshot =
//           await firestore
//               .collection('loans')
//               .doc(widget.loanId)
//               .collection('payments')
//               .get();

//       await firestore.collection('ex_loans').doc(widget.loanId).set({
//         ...loanDataMap,
//         'created_at': originalTimestamp,
//         'moved_at': FieldValue.serverTimestamp(),
//         'moved_from': 'loans',
//         'ex_loan_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
//       });

//       for (var p in paymentsSnapshot.docs) {
//         await firestore
//             .collection('ex_loans')
//             .doc(widget.loanId)
//             .collection('payments')
//             .doc(p.id)
//             .set(p.data());
//       }

//       for (var p in paymentsSnapshot.docs) {
//         await p.reference.delete();
//       }

//       await firestore.collection('loans').doc(widget.loanId).delete();

//       if (!mounted) return;
//       Navigator.of(context).pop();
//       _showSuccessDialog('تم نقل القرض إلى القروض المنتهية بنجاح');

//       await Future.delayed(const Duration(seconds: 1));
//       if (!mounted) return;
//       Navigator.of(context).pop();
//     } catch (e) {
//       if (!mounted) return;
//       Navigator.of(context).pop();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('حدث خطأ أثناء النقل: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class LoanDetailsScreen extends StatefulWidget {
  final String loanId;
  final String customerName;
  final int? serialNumber;

  const LoanDetailsScreen({
    super.key,
    required this.loanId,
    required this.customerName,
    this.serialNumber,
  });

  @override
  _LoanDetailsScreenState createState() => _LoanDetailsScreenState();
}

class _LoanDetailsScreenState extends State<LoanDetailsScreen> {
  final List<Map<String, dynamic>> payments = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  double totalPaid = 0;
  double remainingAmount = 0;
  Map<String, dynamic> loanData = {};
  bool _isEditing = false;

  // Controllers
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _loanDateController = TextEditingController();
  final TextEditingController _paymentDateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _guarantorNameController =
      TextEditingController();
  final TextEditingController _guarantorRegistryController =
      TextEditingController();
  final TextEditingController _guarantorPhoneController =
      TextEditingController();
  final TextEditingController _bondDateController = TextEditingController();
  final TextEditingController _bondExpiryDateController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLoanData();
    _loadPayments();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _loanDateController.dispose();
    _paymentDateController.dispose();
    _notesController.dispose();
    _idNumberController.dispose();
    _phoneController.dispose();
    _guarantorNameController.dispose();
    _guarantorRegistryController.dispose();
    _guarantorPhoneController.dispose();
    _bondDateController.dispose();
    _bondExpiryDateController.dispose();
    super.dispose();
  }

  // ============================ تحميل البيانات ============================
  Future<void> _loadLoanData() async {
    try {
      final doc = await _firestore.collection('loans').doc(widget.loanId).get();
      if (doc.exists) {
        setState(() {
          loanData = doc.data() as Map<String, dynamic>;

          _amountController.text = (loanData['amount'] ?? 0).toString();
          _loanDateController.text = loanData['loan_date'] ?? '';
          _paymentDateController.text = loanData['payment_start_date'] ?? '';
          _notesController.text = loanData['notes'] ?? '';
          _idNumberController.text = loanData['id_number'] ?? '';
          _phoneController.text = loanData['phone_number'] ?? '';
          _guarantorNameController.text = loanData['guarantor_name'] ?? '';
          _guarantorRegistryController.text =
              loanData['guarantor_registry'] ?? '';
          _guarantorPhoneController.text = loanData['guarantor_phone'] ?? '';
          _bondDateController.text = loanData['bond_date'] ?? '';
          _bondExpiryDateController.text = loanData['bond_expiry_date'] ?? '';

          _calculateRemaining();
        });
      }
    } catch (e) {
      debugPrint('Error loading loan data: $e');
    }
  }

  Future<void> _loadPayments() async {
    try {
      final querySnapshot =
          await _firestore
              .collection('loans')
              .doc(widget.loanId)
              .collection('payments')
              .orderBy('payment_date', descending: false)
              .get();

      setState(() {
        payments.clear();
        totalPaid = 0;

        for (var doc in querySnapshot.docs) {
          final paymentData = doc.data();
          payments.add({
            'amount': paymentData['amount'],
            'payment_date': paymentData['payment_date'],
            'notes': paymentData['notes'] ?? '',
          });
          totalPaid += (paymentData['amount'] ?? 0);
        }

        _calculateRemaining();
      });
    } catch (e) {
      debugPrint('Error loading payments: $e');
    }
  }

  void _calculateRemaining() {
    setState(() {
      remainingAmount = (loanData['amount'] ?? 0) - totalPaid;
    });
  }

  void _toggleEditing() {
    setState(() => _isEditing = !_isEditing);
  }

  // ============================ حساب تاريخ انتهاء السند ============================
  // ✅ تاريخ انتهاء السند = تاريخ السند + 4 سنوات بالظبط
  String _calculateBondExpiryDate(String bondDate) {
    if (bondDate.trim().isEmpty) return '';
    try {
      final parts = bondDate.split('-');
      if (parts.length != 3) return '';
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      final date = DateTime(year, month, day);
      final expiry = DateTime(date.year + 4, date.month, date.day);
      return DateFormat('yyyy-MM-dd').format(expiry);
    } catch (_) {
      return '';
    }
  }

  // ============================ حفظ البيانات ============================
  Future<void> _saveLoanData() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _firestore.collection('loans').doc(widget.loanId).update({
        'amount': double.tryParse(_amountController.text) ?? 0,
        'loan_date': _loanDateController.text,
        'payment_start_date': _paymentDateController.text,
        'notes': _notesController.text,
        'id_number': _idNumberController.text,
        'search': _idNumberController.text,
        'phone_number': _phoneController.text,
        'guarantor_name': _guarantorNameController.text,
        'guarantor_registry': _guarantorRegistryController.text,
        'guarantor_phone': _guarantorPhoneController.text,
        'bond_date': _bondDateController.text,
        'bond_expiry_date': _bondExpiryDateController.text,
        'last_update': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });

      if (!mounted) return;
      Navigator.of(context).pop();

      setState(() {
        loanData = {
          ...loanData,
          'amount': double.tryParse(_amountController.text) ?? 0,
          'loan_date': _loanDateController.text,
          'payment_start_date': _paymentDateController.text,
          'notes': _notesController.text,
          'id_number': _idNumberController.text,
          'search': _idNumberController.text,
          'phone_number': _phoneController.text,
          'guarantor_name': _guarantorNameController.text,
          'guarantor_registry': _guarantorRegistryController.text,
          'guarantor_phone': _guarantorPhoneController.text,
          'bond_date': _bondDateController.text,
          'bond_expiry_date': _bondExpiryDateController.text,
        };
        _calculateRemaining();
      });

      _showSuccessDialog('تم حفظ بيانات القرض بنجاح');
      _toggleEditing();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 80),
                  const SizedBox(height: 20),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('حسناً', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  // ============================ أدوات التاريخ ============================
  Future<DateTime?> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder:
          (context, child) => Theme(
            data: ThemeData.light().copyWith(
              colorScheme: ColorScheme.light(
                primary: Colors.blue.shade800,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black,
              ),
              dialogBackgroundColor: Colors.white,
            ),
            child: child!,
          ),
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
      return picked;
    }
    return null;
  }

  int _convertArabicMonthToNumber(String month) {
    const arabicMonths = {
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

  Future<void> _showManualDateInputDialog(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final dayController = TextEditingController();
    final monthController = TextEditingController();
    final yearController = TextEditingController();

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              "أدخل تاريخ السداد يدويًا",
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: dayController,
                  decoration: const InputDecoration(
                    labelText: "اليوم (رقم)",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: monthController,
                  decoration: const InputDecoration(
                    labelText: "الشهر (اسم أو رقم)",
                    border: OutlineInputBorder(),
                    hintText: "مثال: ربيع الأول أو 3",
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: yearController,
                  decoration: const InputDecoration(
                    labelText: "السنة (رقم)",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "إلغاء",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final dayInt = int.tryParse(dayController.text) ?? 0;
                      final monthInt =
                          int.tryParse(monthController.text) ??
                          _convertArabicMonthToNumber(monthController.text);
                      final yearInt = int.tryParse(yearController.text) ?? 0;

                      if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
                        final date = DateTime(yearInt, monthInt, dayInt);
                        controller.text = DateFormat('yyyy-MM-dd').format(date);
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "⚠️ تاريخ غير صحيح. يرجى التحقق من المدخلات",
                            ),
                          ),
                        );
                      }
                    },
                    child: Text(
                      "حفظ",
                      style: TextStyle(color: Colors.blue.shade800),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }

  // ✅ حقل تاريخ مع زر مسح (X) + تقويم + إدخال يدوي
  Widget _buildDateField(
    String label,
    TextEditingController controller, {
    Function(String)? onChanged,
  }) {
    // ✅ التحقق من وجود قيمة لعرض زر المسح
    final bool hasValue = controller.text.trim().isNotEmpty;

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        hintText: 'اختر تاريخ',
        hintStyle: const TextStyle(fontFamily: 'Amiri', color: Colors.grey),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ زر المسح (X) - يظهر فقط عند وجود قيمة
            if (hasValue)
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.red),
                tooltip: 'مسح التاريخ',
                onPressed: () {
                  controller.clear();
                  // لو الحقل هو تاريخ السند، امسح تاريخ الانتهاء كمان
                  if (identical(controller, _bondDateController)) {
                    _bondExpiryDateController.clear();
                    loanData['bond_expiry_date'] = '';
                  }
                  if (onChanged != null) onChanged('');
                  setState(() {});
                },
              ),
            // ✅ زر التقويم
            IconButton(
              icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
              onPressed: () async {
                final date = await _selectDate(context, controller);
                if (date != null && onChanged != null) {
                  onChanged(controller.text);
                }
                if (mounted) setState(() {});
              },
            ),
            // ✅ زر الإدخال اليدوي
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue.shade800),
              onPressed: () async {
                await _showManualDateInputDialog(context, controller);
                if (onChanged != null) onChanged(controller.text);
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
      ),
      readOnly: true,
      textAlign: TextAlign.right,
    );
  }

  // ============================ السداد ============================
  void _addNewPayment() {
    final amountController = TextEditingController();
    final dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final notesController = TextEditingController();

    Future<void> savePayment({
      required BuildContext dialogContext,
      required bool notify,
    }) async {
      try {
        final amount =
            amountController.text.isEmpty
                ? 0.0
                : double.parse(amountController.text);
        final paymentDate =
            dateController.text.isEmpty
                ? DateFormat('yyyy-MM-dd').format(DateTime.now())
                : dateController.text;

        if (!mounted) return;
        Navigator.pop(dialogContext);

        await _firestore
            .collection('loans')
            .doc(widget.loanId)
            .collection('payments')
            .add({
              'amount': amount,
              'payment_date': paymentDate,
              'notes': notesController.text,
              'timestamp': FieldValue.serverTimestamp(),
            });

        if (!mounted) return;
        _showSuccessDialog('تم إضافة السداد بنجاح');
        _loadPayments();

        if (notify) await _sendLoanWhatsAppNotification();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
      }
    }

    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('إضافة سداد جديد', textAlign: TextAlign.center),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'المبلغ ',
                      border: OutlineInputBorder(),
                      hintText: 'إذا تركت فارغًا، سيتم تسجيل السداد بدون مبلغ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 10),
                  _buildDateField('تاريخ السداد ', dateController),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات إضافية (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  IconButton(
                    tooltip: 'حفظ فقط',
                    onPressed:
                        () => savePayment(
                          dialogContext: dialogContext,
                          notify: false,
                        ),
                    icon: const Icon(
                      Icons.description,
                      color: Colors.blue,
                      size: 28,
                    ),
                  ),
                  IconButton(
                    tooltip: 'حفظ وإرسال إشعار واتساب',
                    onPressed:
                        () => savePayment(
                          dialogContext: dialogContext,
                          notify: true,
                        ),
                    icon: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble,
                          color: Color(0xFF25D366),
                          size: 30,
                        ),
                        Icon(Icons.call, color: Colors.white, size: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }

  // ✅ إرسال رسالة واتساب للعميل بعد تحديث السداد
  Future<void> _sendLoanWhatsAppNotification() async {
    try {
      // ✅ البحث في عدة مفاتيح محتملة
      String rawPhone =
          (_phoneController.text.trim().isNotEmpty
                  ? _phoneController.text
                  : (loanData["phone_number"] ??
                      loanData["رقم الجوال"] ??
                      loanData["phone"] ??
                      loanData["mobile"] ??
                      ""))
              .toString()
              .trim();

      // ✅ لو لسه فاضي، نقرأ مباشرة من Firestore
      if (rawPhone.isEmpty) {
        try {
          final doc =
              await FirebaseFirestore.instance
                  .collection("loans")
                  .doc(widget.loanId)
                  .get();
          if (doc.exists) {
            final data = doc.data()!;
            rawPhone =
                (data["phone_number"] ?? data["رقم الجوال"] ?? "")
                    .toString()
                    .trim();
          }
        } catch (e) {
          debugPrint("خطأ في قراءة رقم الجوال من Firestore: $e");
        }
      }

      if (rawPhone.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '⚠️ رقم الجوال غير مسجل - لم يتم إرسال التنبيه',
                style: TextStyle(fontFamily: 'Amiri'),
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // ✅ تنضيف الرقم: شيل أي رموز وخلي الأرقام بس
      String phone = rawPhone.replaceAll(RegExp(r'[^\d]'), '').trim();

      // ✅ لو الرقم يبدأ بـ 0، شيل الصفر
      if (phone.startsWith('0')) {
        phone = phone.substring(1);
      }

      // ✅ ضيف كود الدولة (السعودية = 966) لو مش موجود
      const String countryCode = '966';
      if (!phone.startsWith(countryCode)) {
        phone = '$countryCode$phone';
      }

      debugPrint("📱 الرقم النهائي: $phone"); // للتشخيص

      // ✅ نص الرسالة
      const String message =
          'عزيزى العميل ..... تم تحديث سداد القرض الحسن الخاص بكم ؛ يمكنكم مراجعة ذلك الرابط للتاكد:\n'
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
              '✅ تم إرسال التنبيه للعميل عبر واتساب',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ خطأ في إرسال الواتساب: $e");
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

  Future<void> _editPayment(Map<String, dynamic> payment) async {
    final amountController = TextEditingController(
      text: (payment['amount'] ?? 0).toString(),
    );
    final dateController = TextEditingController(
      text: payment['payment_date'] ?? '',
    );
    final notesController = TextEditingController(text: payment['notes'] ?? '');

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تعديل السداد', textAlign: TextAlign.center),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'المبلغ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 10),
                  _buildDateField('تاريخ السداد', dateController),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات إضافية',
                      border: OutlineInputBorder(),
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () async {
                      if (amountController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('يجب إدخال مبلغ السداد'),
                          ),
                        );
                        return;
                      }
                      try {
                        final amount = double.parse(amountController.text);
                        final querySnapshot =
                            await _firestore
                                .collection('loans')
                                .doc(widget.loanId)
                                .collection('payments')
                                .where(
                                  'payment_date',
                                  isEqualTo: payment['payment_date'],
                                )
                                .where('amount', isEqualTo: payment['amount'])
                                .get();

                        if (querySnapshot.docs.isNotEmpty) {
                          final paymentId = querySnapshot.docs.first.id;
                          await _firestore
                              .collection('loans')
                              .doc(widget.loanId)
                              .collection('payments')
                              .doc(paymentId)
                              .update({
                                'amount': amount,
                                'payment_date': dateController.text,
                                'notes': notesController.text,
                              });

                          if (!mounted) return;
                          Navigator.pop(context);
                          _showSuccessDialog('تم تعديل السداد بنجاح');
                          _loadPayments();
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
                      }
                    },
                    child: const Text('حفظ', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ],
          ),
    );
  }

  void _confirmDeletePayment(Map<String, dynamic> payment) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: Text(
              'هل أنت متأكد من حذف سداد ${payment['payment_date']} بقيمة ${formatNumber(payment['amount'])}؟',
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
                  await _deletePayment(payment);
                },
                child: const Text('حذف', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  Future<void> _deletePayment(Map<String, dynamic> payment) async {
    try {
      final querySnapshot =
          await _firestore
              .collection('loans')
              .doc(widget.loanId)
              .collection('payments')
              .where('payment_date', isEqualTo: payment['payment_date'])
              .where('amount', isEqualTo: payment['amount'])
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final paymentId = querySnapshot.docs.first.id;
        await _firestore
            .collection('loans')
            .doc(widget.loanId)
            .collection('payments')
            .doc(paymentId)
            .delete();

        _showSuccessDialog('تم حذف السداد بنجاح');
        _loadPayments();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
    }
  }

  // ============================ BottomSheet: بيانات القرض ============================
  void _showLoanDetailsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade800,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'بيانات القرض - ${widget.customerName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Amiri',
                            ),
                          ),
                        ),
                        // زر التعديل / الحفظ
                        IconButton(
                          icon: Icon(
                            _isEditing ? Icons.save : Icons.edit,
                            color: _isEditing ? Colors.green : Colors.yellow,
                          ),
                          tooltip: _isEditing ? 'حفظ' : 'تعديل',
                          onPressed: () {
                            if (_isEditing) {
                              _saveLoanData();
                            } else {
                              setState(() => _isEditing = true);
                              setSheetState(() {});
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  // Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildLoanBasicCard(),
                          const SizedBox(height: 8),
                          _buildCustomerInfoCard(),
                          const SizedBox(height: 8),
                          _buildGuarantorCard(),
                          const SizedBox(height: 8),
                          _buildBondCard(),
                          const SizedBox(height: 8),
                          _buildNotesCard(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      if (mounted && _isEditing) setState(() => _isEditing = false);
    });
  }

  // ============================ بناء الواجهة الرئيسية ============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ==================== هيدر ثابت ====================
          SliverAppBar(
            pinned: true,
            floating: false,
            backgroundColor: Colors.blue.shade800,
            expandedHeight: 110,
            iconTheme: const IconThemeData(color: Colors.white),
            leading: const BackButton(color: Colors.white),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white, size: 26),
                tooltip: 'إضافة دفعة',
                onPressed: _addNewPayment,
              ),
              IconButton(
                icon: const Icon(
                  Icons.info_outline,
                  color: Colors.yellow,
                  size: 26,
                ),
                tooltip: 'بيانات القرض',
                onPressed: _showLoanDetailsSheet,
              ),
              IconButton(
                icon: const Icon(
                  Icons.archive_outlined,
                  color: Colors.yellow,
                  size: 26,
                ),
                tooltip: 'نقل إلى القروض المنتهية',
                onPressed: _moveToExLoans,
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.symmetric(
                horizontal: 50,
                vertical: 12,
              ),
              title: Text(
          'تفاصيل قرض: ${widget.serialNumber == null ? '' : '( ${widget.serialNumber} ) - '}${widget.customerName}',
                style: const TextStyle(
                  color: Colors.yellow,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  fontFamily: 'Amiri',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // ==================== الإجماليات ====================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'إجمالي المسدد',
                      totalPaid,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      'المتبقي',
                      remainingAmount,
                      Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==================== عنوان جدول السداد ====================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.list_alt, color: Colors.blue.shade800),
                  const SizedBox(width: 6),
                  Text(
                    'جدول السداد (${payments.length})',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==================== جدول السداد (SliverList) ====================
          if (payments.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'لا توجد مدفوعات مسجلة بعد',
                    style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _buildPaymentsTableCard(),
              ),
            ),

          // مساحة سفلية
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  // ============================ جدول السداد ============================
  Widget _buildPaymentsTableCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header (ثابت)
          Container(
            color: Colors.blue.shade100,
            child: Row(
              children: [
                _tableHeaderCell('المبلغ', flex: 2),
                _tableHeaderCell('التاريخ', flex: 3),
                _tableHeaderCell('ملاحظات', flex: 3),
                _tableHeaderCell('إجراءات', flex: 2),
              ],
            ),
          ),
          // Body
          ...payments.asMap().entries.map((entry) {
            final index = entry.key;
            final payment = entry.value;
            return Container(
              decoration: BoxDecoration(
                color: index.isEven ? Colors.white : Colors.grey.shade50,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300, width: 0.6),
                ),
              ),
              child: Row(
                children: [
                  _tableDataCell(
                    formatNumber(payment['amount'] ?? 0),
                    flex: 2,
                    color: Colors.green.shade900,
                  ),
                  _tableDataCell(payment['payment_date'] ?? '', flex: 3),
                  _tableDataCell(payment['notes'] ?? 'لا يوجد', flex: 3),
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                            size: 20,
                          ),
                          tooltip: 'تعديل',
                          onPressed: () => _editPayment(payment),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 20,
                          ),
                          tooltip: 'حذف',
                          onPressed: () => _confirmDeletePayment(payment),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _tableHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: Colors.grey.shade400, width: 0.6),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _tableDataCell(String text, {int flex = 1, Color? color}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: Colors.grey.shade300, width: 0.6),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: color ?? Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Card(
      elevation: 3,
      color: const Color.fromARGB(255, 205, 216, 221),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formatNumber(amount),
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================ البطاقات (داخل BottomSheet) ============================
  Widget _buildLoanBasicCard() {
    return _sectionCard(
      title: 'بيانات القرض',
      icon: Icons.info_outline,
      child: Column(
        children: [
          _infoRow(
            label: 'المبلغ',
            value: formatNumber(loanData['amount'] ?? 0),
            editing: _isEditing,
            field: TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) {
                setState(() {
                  loanData['amount'] = double.tryParse(value) ?? 0;
                  _calculateRemaining();
                });
              },
            ),
          ),
          _infoRow(
            label: 'تاريخ القرض',
            value: loanData['loan_date'] ?? 'غير محدد',
            editing: _isEditing,
            field: _buildDateField(
              '',
              _loanDateController,
              onChanged: (v) {
                setState(() => loanData['loan_date'] = v);
              },
            ),
          ),
          _infoRow(
            label: 'تاريخ بداية السداد',
            value: loanData['payment_start_date'] ?? 'غير محدد',
            editing: _isEditing,
            field: _buildDateField(
              '',
              _paymentDateController,
              onChanged: (v) {
                setState(() => loanData['payment_start_date'] = v);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoCard() {
    return _sectionCard(
      title: 'بيانات العميل',
      icon: Icons.person,
      child: Column(
        children: [
          _infoRow(
            label: 'اسم العميل',
            value: loanData['customer_name'] ?? widget.customerName,
          ),
          _infoRow(
            label: 'رقم الهوية',
            value:
                (loanData['id_number'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['id_number'].toString(),
            editing: _isEditing,
            field: TextFormField(
              controller: _idNumberController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(20),
              ],
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          _infoRow(
            label: 'رقم الجوال',
            value:
                (loanData['phone_number'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['phone_number'].toString(),
            editing: _isEditing,
            field: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                LengthLimitingTextInputFormatter(15),
              ],
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuarantorCard() {
    return _sectionCard(
      title: 'معلومات الكفيل',
      icon: Icons.supervisor_account,
      child: Column(
        children: [
          _infoRow(
            label: 'اسم الكفيل',
            value:
                (loanData['guarantor_name'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['guarantor_name'].toString(),
            editing: _isEditing,
            field: TextFormField(
              controller: _guarantorNameController,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          _infoRow(
            label: 'رقم السجل',
            value:
                (loanData['guarantor_registry'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['guarantor_registry'].toString(),
            editing: _isEditing,
            field: TextFormField(
              controller: _guarantorRegistryController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                LengthLimitingTextInputFormatter(20),
              ],
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          _infoRow(
            label: 'رقم جوال الكفيل',
            value:
                (loanData['guarantor_phone'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['guarantor_phone'].toString(),
            editing: _isEditing,
            field: TextFormField(
              controller: _guarantorPhoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                LengthLimitingTextInputFormatter(15),
              ],
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBondCard() {
    return _sectionCard(
      title: 'بيانات السند',
      icon: Icons.receipt_long,
      child: Column(
        children: [
          _infoRow(
            label: 'تاريخ السند',
            value:
                (loanData['bond_date'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['bond_date'].toString(),
            editing: _isEditing,
            field: _buildDateField(
              '',
              _bondDateController,
              onChanged: (v) {
                setState(() {
                  loanData['bond_date'] = v;
                  // ✅ حساب تاريخ الانتهاء تلقائياً (بعد 4 سنوات)
                  final expiry = _calculateBondExpiryDate(v);
                  _bondExpiryDateController.text = expiry;
                  loanData['bond_expiry_date'] = expiry;
                });
              },
            ),
          ),
          _infoRow(
            label: 'تاريخ انتهاء السند',
            value:
                (loanData['bond_expiry_date'] ?? '').toString().isEmpty
                    ? 'غير محدد'
                    : loanData['bond_expiry_date'].toString(),
            editing: _isEditing,
            field: _buildDateField(
              '',
              _bondExpiryDateController,
              onChanged: (v) {
                setState(() => loanData['bond_expiry_date'] = v);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return _sectionCard(
      title: 'ملاحظات',
      icon: Icons.note,
      child: _infoRow(
        label: 'الملاحظات',
        value:
            (loanData['notes'] ?? '').toString().isEmpty
                ? 'لا يوجد'
                : loanData['notes'].toString(),
        editing: _isEditing,
        field: TextFormField(
          controller: _notesController,
          textAlign: TextAlign.center,
          maxLines: 2,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue.shade800, size: 20),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
            const Divider(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    bool editing = false,
    Widget? field,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child:
                editing && field != null
                    ? field
                    : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Text(
                        value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  String formatNumber(dynamic value) {
    final numberFormat = NumberFormat('#,##0.##', 'ar');
    try {
      if (value is num) return numberFormat.format(value);
      if (value is String) {
        final clean = value.replaceAll(',', '').replaceAll('٬', '');
        final parsed = double.tryParse(clean);
        return parsed != null ? numberFormat.format(parsed) : '0';
      }
      return '0';
    } catch (_) {
      return '0';
    }
  }

  // ============================ النقل للقروض المنتهية ============================
  Future<void> _moveToExLoans() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'تأكيد النقل',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  Text(
                    'هل أنت متأكد من نقل قرض الأستاذ/ ${widget.customerName} إلى القروض المنتهية؟',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    '📦 سيتم نقل القرض مع كل تفاصيله ومدفوعاته',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '⚠️ سيتم حذفه من القروض الجارية نهائياً',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceAround,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'إلغاء',
                  style: TextStyle(color: Colors.blue, fontSize: 18),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'نقل',
                  style: TextStyle(color: Colors.green, fontSize: 18),
                ),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final firestore = FirebaseFirestore.instance;
      final loanDoc =
          await firestore.collection('loans').doc(widget.loanId).get();
      if (!loanDoc.exists) throw Exception('القرض غير موجود');

      final loanDataMap = loanDoc.data() as Map<String, dynamic>;
      final originalTimestamp =
          (loanDataMap['created_at'] is Timestamp
              ? loanDataMap['created_at'] as Timestamp
              : null) ??
          (loanDataMap['timestamp'] is Timestamp
              ? loanDataMap['timestamp'] as Timestamp
              : Timestamp.now());
      final paymentsSnapshot =
          await firestore
              .collection('loans')
              .doc(widget.loanId)
              .collection('payments')
              .get();

      await firestore.collection('ex_loans').doc(widget.loanId).set({
        ...loanDataMap,
        'created_at': originalTimestamp,
        'timestamp': FieldValue.serverTimestamp(),
        'moved_at': FieldValue.serverTimestamp(),
        'moved_from': 'loans',
        'ex_loan_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });

      for (var p in paymentsSnapshot.docs) {
        await firestore
            .collection('ex_loans')
            .doc(widget.loanId)
            .collection('payments')
            .doc(p.id)
            .set(p.data());
      }

      for (var p in paymentsSnapshot.docs) {
        await p.reference.delete();
      }

      await firestore.collection('loans').doc(widget.loanId).delete();

      if (!mounted) return;
      Navigator.of(context).pop();
      _showSuccessDialog('تم نقل القرض إلى القروض المنتهية بنجاح');

      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء النقل: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
