// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:su_hesapey25/screens.dart/loans_customer_details.dart';

// class LoansListScreen extends StatelessWidget {
//   LoansListScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'عملاء القروض',
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: const BackButton(color: Colors.white),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream:
//             FirebaseFirestore.instance
//                 .collection("loans")
//                 .orderBy("timestamp", descending: true)
//                 .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("لا توجد قروض مسجلة"));
//           }

//           List<DocumentSnapshot> documents = snapshot.data!.docs;

//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: LayoutBuilder(
//                   builder: (context, constraints) {
//                     return SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: ConstrainedBox(
//                         constraints: BoxConstraints(
//                           minWidth: constraints.maxWidth,
//                         ),
//                         child: Table(
//                           border: TableBorder.all(
//                             color: Colors.black,
//                             width: 1,
//                           ),
//                           children: [
//                             TableRow(
//                               decoration: BoxDecoration(
//                                 color: Colors.blueGrey[100],
//                               ),
//                               children: [
//                                 _buildHeaderCell("المسلسل"),
//                                 _buildHeaderCell("اسم العميل"),
//                                 _buildHeaderCell("المبلغ"),
//                                 _buildHeaderCell("تاريخ القرض"),
//                                 _buildHeaderCell("تاريخ بداية السداد"),
//                                 _buildHeaderCell("السداد"),
//                                 _buildHeaderCell("المتبقى"),
//                               ],
//                             ),
//                             ...documents
//                                 .map(
//                                   (doc) => TableRow(
//                                     children: [
//                                       _buildDataCell(
//                                         (documents.indexOf(doc) + 1).toString(),
//                                       ),
//                                       _buildClickableNameCell(
//                                         doc['customer_name'] ?? "غير معروف",
//                                         onTap: () {
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(
//                                               builder:
//                                                   (
//                                                     context,
//                                                   ) => LoanDetailsScreen(
//                                                     loanId: doc.id,
//                                                     customerName:
//                                                         doc['customer_name'] ??
//                                                         "غير معروف",
//                                                   ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                       _buildDataCell(
//                                         formatNumber(doc['amount']),
//                                       ),
//                                       _buildDataCell(
//                                         doc['loan_date'] ?? "غير محدد",
//                                       ),
//                                       _buildDataCell(
//                                         doc['payment_start_date'] ?? "غير محدد",
//                                       ),
//                                       _buildPaymentCell(doc.id, isPaid: true),
//                                       _buildPaymentCell(doc.id, isPaid: false),
//                                     ],
//                                   ),
//                                 )
//                                 .toList(),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Text(
//           text,
//           style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDataCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Text(text, style: const TextStyle(fontSize: 20)),
//       ),
//     );
//   }

//   TableCell _buildClickableNameCell(
//     String text, {
//     required VoidCallback onTap,
//   }) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: GestureDetector(
//           onTap: onTap,
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildPaymentCell(String loanId, {required bool isPaid}) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: FutureBuilder<double>(
//           future: _calculateTotalPayments(loanId),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Text('...', style: TextStyle(fontSize: 20));
//             }
//             double totalPaid = snapshot.data ?? 0;
//             double amount =
//                 isPaid ? totalPaid : ( /* get loan amount */ -totalPaid);

//             return Text(
//               formatNumber(amount),
//               style: TextStyle(
//                 fontSize: 20,
//                 color: isPaid ? Colors.green : Colors.red,
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Future<double> _calculateTotalPayments(String loanId) async {
//     try {
//       QuerySnapshot paymentsSnapshot =
//           await FirebaseFirestore.instance
//               .collection('loans')
//               .doc(loanId)
//               .collection('payments')
//               .get();

//       double total = 0;
//       for (var doc in paymentsSnapshot.docs) {
//         total += (doc['amount'] ?? 0);
//       }
//       return total;
//     } catch (e) {
//       print('Error calculating payments total: $e');
//       return 0;
//     }
//   }

//   String formatNumber(dynamic value) {
//     if (value is num) {
//       return value.toStringAsFixed(2);
//     } else if (value is String) {
//       double? parsedValue = double.tryParse(value);
//       return parsedValue != null ? parsedValue.toStringAsFixed(2) : "0.00";
//     }
//     return "0.00";
//   }
// }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:su_hesapey25/screens.dart/loans_customer_details.dart';

// class LoansListScreen extends StatelessWidget {
//   LoansListScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'عملاء القروض',
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: const BackButton(color: Colors.white),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream:
//             FirebaseFirestore.instance
//                 .collection("loans")
//                 .orderBy("timestamp", descending: true)
//                 .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("لا توجد قروض مسجلة"));
//           }

//           List<DocumentSnapshot> documents = snapshot.data!.docs;

//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: LayoutBuilder(
//                   builder: (context, constraints) {
//                     return SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: ConstrainedBox(
//                         constraints: BoxConstraints(
//                           minWidth: constraints.maxWidth,
//                         ),
//                         child: Table(
//                           border: TableBorder.all(
//                             color: Colors.black,
//                             width: 1,
//                           ),
//                           children: [
//                             TableRow(
//                               decoration: BoxDecoration(
//                                 color: Colors.blueGrey[100],
//                               ),
//                               children: [
//                                 _buildHeaderCell("المسلسل"),
//                                 _buildHeaderCell("اسم العميل"),
//                                 _buildHeaderCell("المبلغ"),
//                                 _buildHeaderCell("تاريخ القرض"),
//                                 _buildHeaderCell("تاريخ بداية السداد"),
//                                 _buildHeaderCell("السداد"),
//                                 _buildHeaderCell("المتبقى"),
//                               ],
//                             ),
//                             ...documents.map((doc) {
//                               double loanAmount =
//                                   (doc['amount'] as num?)?.toDouble() ?? 0;
//                               return TableRow(
//                                 children: [
//                                   _buildDataCell(
//                                     (documents.indexOf(doc) + 1).toString(),
//                                   ),
//                                   _buildClickableNameCell(
//                                     doc['customer_name'] ?? "غير معروف",
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder:
//                                               (context) => LoanDetailsScreen(
//                                                 loanId: doc.id,
//                                                 customerName:
//                                                     doc['customer_name'] ??
//                                                     "غير معروف",
//                                               ),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                   _buildDataCell(formatNumber(loanAmount)),
//                                   _buildDataCell(
//                                     doc['loan_date'] ?? "غير محدد",
//                                   ),
//                                   _buildDataCell(
//                                     doc['payment_start_date'] ?? "غير محدد",
//                                   ),
//                                   _buildPaymentCell(
//                                     doc.id,
//                                     isPaid: true,
//                                     loanAmount: loanAmount,
//                                   ),
//                                   _buildPaymentCell(
//                                     doc.id,
//                                     isPaid: false,
//                                     loanAmount: loanAmount,
//                                   ),
//                                 ],
//                               );
//                             }).toList(),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Text(
//           text,
//           style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDataCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Text(text, style: const TextStyle(fontSize: 20)),
//       ),
//     );
//   }

//   TableCell _buildClickableNameCell(
//     String text, {
//     required VoidCallback onTap,
//   }) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: GestureDetector(
//           onTap: onTap,
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildPaymentCell(
//     String loanId, {
//     required bool isPaid,
//     required double loanAmount,
//   }) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: FutureBuilder<double>(
//           future: _calculateTotalPayments(loanId),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Text('...', style: TextStyle(fontSize: 20));
//             }

//             double totalPaid = snapshot.data ?? 0;
//             double amount = isPaid ? totalPaid : (loanAmount - totalPaid);

//             return Text(
//               formatNumber(amount),
//               style: TextStyle(
//                 fontSize: 20,
//                 color: isPaid ? Colors.green : Colors.red,
//                 fontWeight: FontWeight.bold,
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Future<double> _calculateTotalPayments(String loanId) async {
//     try {
//       QuerySnapshot paymentsSnapshot =
//           await FirebaseFirestore.instance
//               .collection('loans')
//               .doc(loanId)
//               .collection('payments')
//               .get();

//       double total = 0;
//       for (var doc in paymentsSnapshot.docs) {
//         total += (doc['amount'] as num?)?.toDouble() ?? 0;
//       }
//       return total;
//     } catch (e) {
//       print('Error calculating payments total: $e');
//       return 0;
//     }
//   }

//   String formatNumber(dynamic value) {
//     if (value is num) {
//       return value.toStringAsFixed(2);
//     } else if (value is String) {
//       double? parsedValue = double.tryParse(value);
//       return parsedValue != null ? parsedValue.toStringAsFixed(2) : "0.00";
//     }
//     return "0.00";
//   }
// }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:su_hesapey25/screens.dart/loans_customer_details.dart';

// class LoansListScreen extends StatefulWidget {
//   const LoansListScreen({super.key});

//   @override
//   State<LoansListScreen> createState() => _LoansListScreenState();
// }

// class _LoansListScreenState extends State<LoansListScreen> {
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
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

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           ' القروض الحسنة',
//           style: TextStyle(color: Colors.yellow, fontSize: 30),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: const BackButton(color: Colors.white),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed:
//             _isGeneratingPdf
//                 ? null
//                 : () async {
//                   setState(() {
//                     _isGeneratingPdf = true;
//                   });
//                   final query =
//                       await FirebaseFirestore.instance
//                           .collection("loans")
//                           .orderBy("timestamp", descending: true)
//                           .get();
//                   await generateLoansPDF(query.docs);
//                   setState(() {
//                     _isGeneratingPdf = false;
//                   });
//                 },
//         child:
//             _isGeneratingPdf
//                 ? const CircularProgressIndicator(color: Colors.white)
//                 : const Icon(Icons.picture_as_pdf),
//         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
//         tooltip: 'إنشاء PDF لجميع القروض',
//       ),
//       body: Stack(
//         children: [
//           StreamBuilder<QuerySnapshot>(
//             stream:
//                 FirebaseFirestore.instance
//                     .collection("loans")
//                     .orderBy("timestamp", descending: true)
//                     .snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                 return const Center(child: Text("لا توجد قروض مسجلة"));
//               }

//               List<DocumentSnapshot> documents = snapshot.data!.docs;

//               return Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Expanded(
//                     child: LayoutBuilder(
//                       builder: (context, constraints) {
//                         return SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               minWidth: constraints.maxWidth,
//                             ),
//                             child: Table(
//                               border: TableBorder.all(
//                                 color: Colors.black,
//                                 width: 1,
//                               ),
//                               children: [
//                                 TableRow(
//                                   decoration: BoxDecoration(
//                                     color: Colors.blueGrey[100],
//                                   ),
//                                   children: [
//                                     _buildHeaderCell("م"),
//                                     _buildHeaderCell(" العميل"),
//                                     _buildHeaderCell("المبلغ"),
//                                     _buildHeaderCell("تاريخ القرض"),
//                                     _buildHeaderCell("تاريخ بداية السداد"),
//                                     _buildHeaderCell("اجمالى السداد"),
//                                     _buildHeaderCell("المتبقى"),
//                                   ],
//                                 ),
//                                 ...documents.map((doc) {
//                                   double loanAmount =
//                                       (doc['amount'] as num?)?.toDouble() ?? 0;
//                                   return TableRow(
//                                     children: [
//                                       _buildDataCell(
//                                         (documents.indexOf(doc) + 1).toString(),
//                                       ),
//                                       _buildClickableNameCell(
//                                         doc['customer_name'] ?? "غير معروف",
//                                         onTap: () {
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(
//                                               builder:
//                                                   (
//                                                     context,
//                                                   ) => LoanDetailsScreen(
//                                                     loanId: doc.id,
//                                                     customerName:
//                                                         doc['customer_name'] ??
//                                                         "غير معروف",
//                                                   ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                       _buildDataCell(formatNumber(loanAmount)),
//                                       _buildDataCell(
//                                         doc['loan_date'] ?? "غير محدد",
//                                       ),
//                                       _buildDataCell(
//                                         doc['payment_start_date'] ?? "غير محدد",
//                                       ),
//                                       _buildPaymentCell(
//                                         doc.id,
//                                         isPaid: true,
//                                         loanAmount: loanAmount,
//                                       ),
//                                       _buildPaymentCell(
//                                         doc.id,
//                                         isPaid: false,
//                                         loanAmount: loanAmount,
//                                       ),
//                                     ],
//                                   );
//                                 }).toList(),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//           if (_isGeneratingPdf)
//             Container(
//               color: Colors.black.withOpacity(0.5),
//               child: const Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                       strokeWidth: 5,
//                     ),
//                     SizedBox(height: 20),
//                     Text(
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

//   Future<void> generateLoansPDF(List<DocumentSnapshot> loans) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//       );

//       // ترتيب القروض حسب التاريخ الأحدث أولاً
//       loans.sort((a, b) {
//         final aData = a.data() as Map<String, dynamic>;
//         final bData = b.data() as Map<String, dynamic>;
//         final aTimestamp = aData['timestamp'] ?? Timestamp.now();
//         final bTimestamp = bData['timestamp'] ?? Timestamp.now();
//         return bTimestamp.compareTo(aTimestamp);
//       });

//       for (var loan in loans) {
//         final loanData = loan.data() as Map<String, dynamic>;
//         final loanId = loan.id;

//         // حساب المدفوعات
//         double totalPaid = 0;
//         final paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection('loans')
//                 .doc(loanId)
//                 .collection('payments')
//                 .get();

//         for (var doc in paymentsSnapshot.docs) {
//           totalPaid += (doc['amount'] as num?)?.toDouble() ?? 0;
//         }

//         double loanAmount = (loanData['amount'] as num?)?.toDouble() ?? 0;
//         double remainingAmount = loanAmount - totalPaid;

//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//             build:
//                 (context) => [
//                   _buildPdfHeader(loanData),
//                   pdfLib.SizedBox(height: 20),
//                   _buildLoanInfoTable(loanData, totalPaid, remainingAmount),
//                   pdfLib.SizedBox(height: 30),
//                   _buildPaymentsTable(paymentsSnapshot.docs),
//                 ],
//           ),
//         );
//       }

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'كشف_قروض_العملاء_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     }
//   }

//   pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             'كشف حساب قرض العميل',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             data['customer_name'] ?? 'غير معروف',
//             style: pdfLib.TextStyle(
//               fontSize: 20,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildLoanInfoTable(
//     Map<String, dynamic> data,
//     double totalPaid,
//     double remainingAmount,
//   ) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(1),
//           1: pdfLib.FlexColumnWidth(2),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
//             children: [
//               _buildPdfHeaderCell('معلومات القرض'),
//               _buildPdfHeaderCell('القيمة'),
//             ],
//           ),
//           _buildLoanInfoRow('مبلغ القرض', _formatPdfNumber(data['amount'])),
//           _buildLoanInfoRow('تاريخ القرض', data['loan_date'] ?? 'غير محدد'),
//           _buildLoanInfoRow(
//             'تاريخ بداية السداد',
//             data['payment_start_date'] ?? 'غير محدد',
//           ),
//           _buildLoanInfoRow('الملاحظات', data['notes'] ?? 'لا يوجد'),
//           _buildLoanInfoRow('إجمالي المدفوع', _formatPdfNumber(totalPaid)),
//           _buildLoanInfoRow(
//             'إجمالي المتبقي',
//             _formatPdfNumber(remainingAmount),
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.TableRow _buildLoanInfoRow(String label, String value) {
//     return pdfLib.TableRow(
//       children: [
//         _buildPdfDataCell(label, isBold: true),
//         _buildPdfDataCell(value),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPaymentsTable(List<DocumentSnapshot> payments) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'سجل السداد',
//             style: pdfLib.TextStyle(
//               fontSize: 18,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(2),
//               2: pdfLib.FlexColumnWidth(2),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   _buildPdfHeaderCell('م'),
//                   _buildPdfHeaderCell('التاريخ'),
//                   _buildPdfHeaderCell('المبلغ'),
//                 ],
//               ),
//               ...payments
//                   .map(
//                     (payment) => pdfLib.TableRow(
//                       children: [
//                         _buildPdfDataCell(
//                           (payments.indexOf(payment) + 1).toString(),
//                         ),
//                         _buildPdfDataCell(payment['payment_date'] ?? '-'),
//                         _buildPdfDataCell(_formatPdfNumber(payment['amount'])),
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
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: _arabicFont,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text, {bool isBold = false}) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           font: _arabicFont,
//           fontWeight:
//               isBold ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   String _formatPdfNumber(dynamic value) {
//     if (value == null) return '0.00';
//     if (value is num) return value.toStringAsFixed(2);
//     if (value is String) {
//       final parsed = double.tryParse(value);
//       return parsed?.toStringAsFixed(2) ?? '0.00';
//     }
//     return '0.00';
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Text(
//           text,
//           style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDataCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Text(text, style: const TextStyle(fontSize: 20)),
//       ),
//     );
//   }

//   TableCell _buildClickableNameCell(
//     String text, {
//     required VoidCallback onTap,
//   }) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: GestureDetector(
//           onTap: onTap,
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildPaymentCell(
//     String loanId, {
//     required bool isPaid,
//     required double loanAmount,
//   }) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: FutureBuilder<double>(
//           future: _calculateTotalPayments(loanId),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Text('...', style: TextStyle(fontSize: 20));
//             }

//             double totalPaid = snapshot.data ?? 0;
//             double amount = isPaid ? totalPaid : (loanAmount - totalPaid);

//             return Text(
//               formatNumber(amount),
//               style: TextStyle(
//                 fontSize: 20,
//                 color: isPaid ? Colors.green : Colors.red,
//                 fontWeight: FontWeight.bold,
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Future<double> _calculateTotalPayments(String loanId) async {
//     try {
//       QuerySnapshot paymentsSnapshot =
//           await FirebaseFirestore.instance
//               .collection('loans')
//               .doc(loanId)
//               .collection('payments')
//               .get();

//       double total = 0;
//       for (var doc in paymentsSnapshot.docs) {
//         total += (doc['amount'] as num?)?.toDouble() ?? 0;
//       }
//       return total;
//     } catch (e) {
//       print('Error calculating payments total: $e');
//       return 0;
//     }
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
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:su_hesapey25/screens.dart/loans_customer_details.dart';

class LoansListScreen extends StatefulWidget {
  const LoansListScreen({super.key});

  @override
  State<LoansListScreen> createState() => _LoansListScreenState();
}

class _LoansListScreenState extends State<LoansListScreen> {
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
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

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    String loanId,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'تأكيد الحذف',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text(
                  'هل أنت متأكد من رغبتك في حذف هذا القرض؟',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Text(
                  '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceAround,
          actions: <Widget>[
            TextButton(
              child: const Text(
                'إلغاء',
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text(
                'حذف',
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteLoan(loanId, context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteLoan(String loanId, BuildContext context) async {
    // try {
    // First delete all payments under this loan
    final paymentsSnapshot =
        await FirebaseFirestore.instance
            .collection('loans')
            .doc(loanId)
            .collection('payments')
            .get();

    for (var doc in paymentsSnapshot.docs) {
      await doc.reference.delete();
    }

    // Then delete the loan itself
    await FirebaseFirestore.instance.collection('loans').doc(loanId).delete();

    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text('تم حذف القرض بنجاح'),
    //       duration: Duration(seconds: 2),
    //     ),
    //   );
    // }
    // catch (e) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text('خطأ في حذف القرض: $e'),
    //       duration: const Duration(seconds: 2),
    //     ),
    //   );
    // }
  }

  Future<void> generateLoansPDF(List<DocumentSnapshot> loans) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
      );

      // ترتيب القروض حسب التاريخ الأحدث أولاً
      loans.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;
        final aTimestamp = aData['timestamp'] ?? Timestamp.now();
        final bTimestamp = bData['timestamp'] ?? Timestamp.now();
        return bTimestamp.compareTo(aTimestamp);
      });

      for (var loan in loans) {
        final loanData = loan.data() as Map<String, dynamic>;
        final loanId = loan.id;

        // حساب المدفوعات
        double totalPaid = 0;
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('loans')
                .doc(loanId)
                .collection('payments')
                .get();

        for (var doc in paymentsSnapshot.docs) {
          totalPaid += (doc['amount'] as num?)?.toDouble() ?? 0;
        }

        double loanAmount = (loanData['amount'] as num?)?.toDouble() ?? 0;
        double remainingAmount = loanAmount - totalPaid;

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => [
                  _buildPdfHeader(loanData),
                  pdfLib.SizedBox(height: 20),
                  _buildLoanInfoTable(loanData, totalPaid, remainingAmount),
                  pdfLib.SizedBox(height: 30),
                  _buildPaymentsTable(paymentsSnapshot.docs),
                ],
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'كشف_قروض_العملاء_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    }
  }

  pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            'كشف حساب قرض العميل',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildLoanInfoTable(
    Map<String, dynamic> data,
    double totalPaid,
    double remainingAmount,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(2),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
            children: [
              _buildPdfHeaderCell('معلومات القرض'),
              _buildPdfHeaderCell('القيمة'),
            ],
          ),
          _buildLoanInfoRow('مبلغ القرض', _formatPdfNumber(data['amount'])),
          _buildLoanInfoRow('تاريخ القرض', data['loan_date'] ?? 'غير محدد'),
          _buildLoanInfoRow(
            'تاريخ بداية السداد',
            data['payment_start_date'] ?? 'غير محدد',
          ),
          _buildLoanInfoRow('الملاحظات', data['notes'] ?? 'لا يوجد'),
          _buildLoanInfoRow('إجمالي المدفوع', _formatPdfNumber(totalPaid)),
          _buildLoanInfoRow(
            'إجمالي المتبقي',
            _formatPdfNumber(remainingAmount),
          ),
        ],
      ),
    );
  }

  pdfLib.TableRow _buildLoanInfoRow(String label, String value) {
    return pdfLib.TableRow(
      children: [
        _buildPdfDataCell(label, isBold: true),
        _buildPdfDataCell(value),
      ],
    );
  }

  pdfLib.Widget _buildPaymentsTable(List<DocumentSnapshot> payments) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'سجل السداد',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(2),
              2: pdfLib.FlexColumnWidth(2),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildPdfHeaderCell('م'),
                  _buildPdfHeaderCell('التاريخ'),
                  _buildPdfHeaderCell('المبلغ'),
                ],
              ),
              ...payments
                  .map(
                    (payment) => pdfLib.TableRow(
                      children: [
                        _buildPdfDataCell(
                          (payments.indexOf(payment) + 1).toString(),
                        ),
                        _buildPdfDataCell(payment['payment_date'] ?? '-'),
                        _buildPdfDataCell(_formatPdfNumber(payment['amount'])),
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
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: _arabicFont,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text, {bool isBold = false}) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          font: _arabicFont,
          fontWeight:
              isBold ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  String _formatPdfNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          ' القروض الحسنة',
          style: TextStyle(color: Colors.yellow, fontSize: 30),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: const BackButton(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            _isGeneratingPdf
                ? null
                : () async {
                  setState(() {
                    _isGeneratingPdf = true;
                  });
                  final query =
                      await FirebaseFirestore.instance
                          .collection("loans")
                          .orderBy("timestamp", descending: true)
                          .get();
                  await generateLoansPDF(query.docs);
                  setState(() {
                    _isGeneratingPdf = false;
                  });
                },
        child:
            _isGeneratingPdf
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.picture_as_pdf),
        backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
        tooltip: 'إنشاء PDF لجميع القروض',
      ),
      body: Stack(
        children: [
          StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection("loans")
                    .orderBy("timestamp", descending: true)
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text("لا توجد قروض مسجلة"));
              }

              List<DocumentSnapshot> documents = snapshot.data!.docs;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: constraints.maxWidth,
                              ),
                              child: Table(
                                border: TableBorder.all(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                columnWidths: {
                                  0: FixedColumnWidth(50), // العمود الأول (م)
                                  1: FlexColumnWidth(
                                    1.5,
                                  ), // اسم العميل (ديناميكي)
                                  2: FixedColumnWidth(150), // المبلغ
                                  3: FlexColumnWidth(0.65), // تاريخ القرض
                                  4: FlexColumnWidth(
                                    0.65,
                                  ), // تاريخ بداية السداد
                                  5: FixedColumnWidth(150), // إجمالي السداد
                                  6: FixedColumnWidth(150), // المتبقي
                                  7: FixedColumnWidth(85), // عمود الحذف
                                },
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(
                                      color: Colors.blueGrey[100],
                                    ),
                                    children: [
                                      _buildHeaderCell("م"),
                                      _buildHeaderCell("العميل"),
                                      _buildHeaderCell("المبلغ"),
                                      _buildHeaderCell("تاريخ القرض"),
                                      _buildHeaderCell("تاريخ بداية السداد"),
                                      _buildHeaderCell("اجمالى السداد"),
                                      _buildHeaderCell("المتبقى"),
                                      _buildHeaderCell("حذف"),
                                    ],
                                  ),
                                  ...documents.map((doc) {
                                    double loanAmount =
                                        (doc['amount'] as num?)?.toDouble() ??
                                        0;
                                    return TableRow(
                                      children: [
                                        _buildDataCell(
                                          (documents.indexOf(doc) + 1)
                                              .toString(),
                                        ),
                                        _buildClickableNameCell(
                                          doc['customer_name'] ?? "غير معروف",
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (
                                                      context,
                                                    ) => LoanDetailsScreen(
                                                      loanId: doc.id,
                                                      customerName:
                                                          doc['customer_name'] ??
                                                          "غير معروف",
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                        _buildDataCell(
                                          formatNumber(loanAmount),
                                        ),
                                        _buildDataCell(
                                          doc['loan_date'] ?? "غير محدد",
                                        ),
                                        _buildDataCell(
                                          doc['payment_start_date'] ??
                                              "غير محدد",
                                        ),
                                        _buildPaymentCell(
                                          doc.id,
                                          isPaid: true,
                                          loanAmount: loanAmount,
                                        ),
                                        _buildPaymentCell(
                                          doc.id,
                                          isPaid: false,
                                          loanAmount: loanAmount,
                                        ),
                                        _buildDeleteCell(doc.id, context),
                                      ],
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          if (_isGeneratingPdf)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 5,
                    ),
                    SizedBox(height: 20),
                    Text(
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

  // ... باقي الدوال الموجودة في الكود الأصلي (generateLoansPDF, _buildPdfHeader, etc.) ...

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  TableCell _buildClickableNameCell(
    String text, {
    required VoidCallback onTap,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildPaymentCell(
    String loanId, {
    required bool isPaid,
    required double loanAmount,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder<double>(
          future: _calculateTotalPayments(loanId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('...', style: TextStyle(fontSize: 18));
            }

            double totalPaid = snapshot.data ?? 0;
            double amount = isPaid ? totalPaid : (loanAmount - totalPaid);

            return Center(
              child: Text(
                formatNumber(amount),
                style: TextStyle(
                  fontSize: 18,
                  color: isPaid ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  TableCell _buildDeleteCell(String loanId, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red, size: 35),
          onPressed: () => _showDeleteConfirmationDialog(context, loanId),
        ),
      ),
    );
  }

  Future<double> _calculateTotalPayments(String loanId) async {
    try {
      QuerySnapshot paymentsSnapshot =
          await FirebaseFirestore.instance
              .collection('loans')
              .doc(loanId)
              .collection('payments')
              .get();

      double total = 0;
      for (var doc in paymentsSnapshot.docs) {
        total += (doc['amount'] as num?)?.toDouble() ?? 0;
      }
      return total;
    } catch (e) {
      print('Error calculating payments total: $e');
      return 0;
    }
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
