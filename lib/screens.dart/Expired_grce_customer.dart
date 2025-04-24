// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:su_hesapey25/screens.dart/Expired_grace_customers_details%20.dart';

// // class ExpiredGrceCustomer extends StatelessWidget {
// //   ExpiredGrceCustomer({super.key});

// //   Future<void> _showDeleteConfirmationDialog(
// //     BuildContext context,
// //     String customerId,
// //   ) async {
// //     return showDialog<void>(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (BuildContext context) {
// //         return AlertDialog(
// //           title: const Text('تأكيد الحذف', textAlign: TextAlign.center),
// //           content: SingleChildScrollView(
// //             child: ListBody(
// //               children: const <Widget>[
// //                 Text(
// //                   'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
// //                   textAlign: TextAlign.center,
// //                 ),
// //                 SizedBox(height: 20),
// //                 Text(
// //                   '⚠️ هذا الإجراء لا يمكن التراجع عنه',
// //                   style: TextStyle(color: Colors.red, fontSize: 16),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           actionsAlignment: MainAxisAlignment.spaceAround,
// //           actions: <Widget>[
// //             TextButton(
// //               child: const Text(
// //                 'إلغاء',
// //                 style: TextStyle(color: Colors.blue, fontSize: 18),
// //               ),
// //               onPressed: () {
// //                 Navigator.of(context).pop();
// //               },
// //             ),
// //             TextButton(
// //               child: const Text(
// //                 'حذف',
// //                 style: TextStyle(color: Colors.red, fontSize: 18),
// //               ),
// //               onPressed: () async {
// //                 Navigator.of(context).pop();
// //                 await _deleteCustomer(customerId, context);
// //               },
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }

// //   Future<void> _deleteCustomer(String customerId, BuildContext context) async {
// //     try {
// //       await FirebaseFirestore.instance
// //           .collection('ex_grace')
// //           .doc(customerId)
// //           .delete();

// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('تم حذف العميل بنجاح'),
// //           duration: Duration(seconds: 2),
// //         ),
// //       );
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text('خطأ في حذف العميل: $e'),
// //           duration: Duration(seconds: 2),
// //         ),
// //       );
// //     }
// //   }

// //   Future<String> _getLastPaymentDate(String customerId) async {
// //     try {
// //       QuerySnapshot payments =
// //           await FirebaseFirestore.instance
// //               .collection('ex_grace')
// //               .doc(customerId)
// //               .collection('payments')
// //               .orderBy('payment_date', descending: true)
// //               .limit(1)
// //               .get();

// //       if (payments.docs.isNotEmpty) {
// //         return payments.docs.first['payment_date'] ?? "لا يوجد";
// //       }
// //       return "لا يوجد";
// //     } catch (e) {
// //       return "خطأ في التحميل";
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'عملاء المهلة المنتهية',
// //           style: TextStyle(color: Colors.white),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         leading: const BackButton(color: Colors.white),
// //       ),
// //       body: StreamBuilder<QuerySnapshot>(
// //         stream:
// //             FirebaseFirestore.instance
// //                 .collection("ex_grace")
// //                 .orderBy("timestamp", descending: true)
// //                 .snapshots(),
// //         builder: (context, snapshot) {
// //           if (snapshot.connectionState == ConnectionState.waiting) {
// //             return const Center(child: CircularProgressIndicator());
// //           }

// //           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// //             return const Center(child: Text("لا توجد بيانات متاحة"));
// //           }

// //           List<DocumentSnapshot> documents = snapshot.data!.docs;

// //           return Column(
// //             crossAxisAlignment: CrossAxisAlignment.center,
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               Expanded(
// //                 child: LayoutBuilder(
// //                   builder: (context, constraints) {
// //                     return SingleChildScrollView(
// //                       scrollDirection: Axis.horizontal,
// //                       child: ConstrainedBox(
// //                         constraints: BoxConstraints(
// //                           minWidth: constraints.maxWidth,
// //                         ),
// //                         child: Table(
// //                           border: TableBorder.all(
// //                             color: Colors.black,
// //                             width: 1,
// //                           ),
// //                           children: [
// //                             TableRow(
// //                               decoration: BoxDecoration(
// //                                 color: Colors.blueGrey[100],
// //                               ),
// //                               children: [
// //                                 _buildHeaderCell("المسلسل"),
// //                                 _buildHeaderCell("اسم العميل"),
// //                                 _buildHeaderCell("مبلغ الكمبيالة"),
// //                                 _buildHeaderCell("إجمالي الربح"),
// //                                 _buildHeaderCell("إجمالي المدفوع"),
// //                                 _buildHeaderCell("إجمالي المتبقي"),
// //                                 _buildHeaderCell("إجمالي المستحق"),
// //                                 _buildHeaderCell("إجمالي الخصم"),
// //                                 _buildHeaderCell("تاريخ آخر تعديل"),
// //                                 _buildHeaderCell("حذف"),
// //                               ],
// //                             ),
// //                             ...documents.map((doc) {
// //                               Map<String, dynamic> data =
// //                                   doc.data() as Map<String, dynamic>;
// //                               return TableRow(
// //                                 children: [
// //                                   _buildDataCell(
// //                                     (documents.indexOf(doc) + 1).toString(),
// //                                   ),
// //                                   _buildClickableNameCell(
// //                                     data["customer_name"] ?? "غير متوفر",
// //                                     onTap: () {
// //                                       Navigator.push(
// //                                         context,
// //                                         MaterialPageRoute(
// //                                           builder:
// //                                               (context) =>
// //                                                   ExpiredGraceCustomersDetails(
// //                                                     customerId: doc.id,
// //                                                   ),
// //                                         ),
// //                                       );
// //                                     },
// //                                   ),
// //                                   _buildDataCell(
// //                                     formatNumber(
// //                                       data["promissory_note_amount"],
// //                                     ),
// //                                   ),
// //                                   _buildDataCell(
// //                                     formatNumber(data["total_profit"]),
// //                                   ),
// //                                   _buildDataCell(
// //                                     formatNumber(data["total_paid"]),
// //                                   ),
// //                                   _buildDataCell(
// //                                     formatNumber(data["total_remaining"]),
// //                                   ),
// //                                   _buildDueCell(
// //                                     formatNumber(data["total_due"]),
// //                                   ),
// //                                   _buildDataCell(
// //                                     formatNumber(data["discount"]),
// //                                   ),
// //                                   FutureBuilder<String>(
// //                                     future: _getLastPaymentDate(doc.id),
// //                                     builder: (context, snapshot) {
// //                                       if (snapshot.connectionState ==
// //                                           ConnectionState.waiting) {
// //                                         return _buildDataCell("...");
// //                                       }
// //                                       return _buildDataCell(
// //                                         snapshot.data ?? "لا يوجد",
// //                                       );
// //                                     },
// //                                   ),
// //                                   _buildDeleteCell(doc.id, context),
// //                                 ],
// //                               );
// //                             }).toList(),
// //                           ],
// //                         ),
// //                       ),
// //                     );
// //                   },
// //                 ),
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   TableCell _buildHeaderCell(String text) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Text(
// //           text,
// //           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDataCell(String text) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Center(child: Text(text, style: const TextStyle(fontSize: 16))),
// //       ),
// //     );
// //   }

// //   TableCell _buildClickableNameCell(
// //     String text, {
// //     required VoidCallback onTap,
// //   }) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: GestureDetector(
// //           onTap: onTap,
// //           child: Center(
// //             child: Text(
// //               text,
// //               style: const TextStyle(
// //                 fontSize: 16,
// //                 fontWeight: FontWeight.bold,
// //                 color: Colors.blue,
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDueCell(String text) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Center(
// //           child: Text(
// //             text,
// //             style: const TextStyle(fontSize: 16, color: Colors.red),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDeleteCell(String customerId, BuildContext context) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: Center(
// //           child: IconButton(
// //             icon: const Icon(Icons.delete, color: Colors.red, size: 28),
// //             onPressed: () => _showDeleteConfirmationDialog(context, customerId),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   String formatNumber(dynamic value) {
// //     if (value is num) {
// //       return value.toStringAsFixed(2);
// //     } else if (value is String) {
// //       double? parsedValue = double.tryParse(value);
// //       return parsedValue != null ? parsedValue.toStringAsFixed(2) : "0.00";
// //     }
// //     return "0.00";
// //   }
// // }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:su_hesapey25/screens.dart/Expired_grace_customers_details%20.dart';

// class ExpiredGrceCustomer extends StatefulWidget {
//   ExpiredGrceCustomer({super.key});

//   @override
//   State<ExpiredGrceCustomer> createState() => _GraceCustomerState();
// }

// class _GraceCustomerState extends State<ExpiredGrceCustomer> {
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

//   Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() {
//       _isGeneratingPdf = true; // تفعيل حالة التحميل
//     });

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//       );

//       // ترتيب العملاء حسب التاريخ الأحدث أولاً
//       customers.sort((a, b) {
//         final aData = a.data() as Map<String, dynamic>;
//         final bData = b.data() as Map<String, dynamic>;
//         final aTimestamp = aData['timestamp'] ?? Timestamp.now();
//         final bTimestamp = bData['timestamp'] ?? Timestamp.now();
//         return bTimestamp.compareTo(aTimestamp); // ترتيب تنازلي
//       });

//       for (var customer in customers) {
//         final customerData = customer.data() as Map<String, dynamic>;

//         final paymentsSnapshot =
//             await FirebaseFirestore.instance
//                 .collection('ex_grace')
//                 .doc(customer.id)
//                 .collection('payments')
//                 .orderBy('month_number')
//                 .get();

//         final payments =
//             paymentsSnapshot.docs
//                 .map((doc) => doc.data() as Map<String, dynamic>)
//                 .toList();

//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//             build:
//                 (context) => [
//                   _buildPdfHeader(customerData),
//                   pdfLib.SizedBox(height: 20),
//                   _buildCustomerDataTable(customerData),
//                   pdfLib.SizedBox(height: 30),
//                   _buildPdfPaymentsTable(payments),
//                 ],
//           ),
//         );
//       }

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'كشف_حساب_العملاء_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() {
//         _isGeneratingPdf = false; // إلغاء تفعيل حالة التحميل
//       });
//     }
//   }

//   pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             'كشف حساب عميل المهلة الجارية',
//             style: pdfLib.TextStyle(
//               fontSize: 35,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             data['customer_name'] ?? 'غير معروف',
//             style: pdfLib.TextStyle(
//               fontSize: 22,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildCustomerDataTable(Map<String, dynamic> data) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'جدول البيانات الأساسية',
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
//               0: pdfLib.FlexColumnWidth(1.5),
//               1: pdfLib.FlexColumnWidth(1.5),
//               2: pdfLib.FlexColumnWidth(1.5),
//               3: pdfLib.FlexColumnWidth(1.5),
//               4: pdfLib.FlexColumnWidth(1.5),
//             },
//             children: [
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell('نوع السيارة', data['car_type'] ?? '-'),
//                   _buildDataTableCell('الموديل', data['model'] ?? '-'),
//                   _buildDataTableCell(
//                     'المواصفات',
//                     data['specifications'] ?? '-',
//                   ),
//                   _buildDataTableCell(
//                     'العدد',
//                     data['quantity']?.toString() ?? '0',
//                   ),
//                   _buildDataTableCell(
//                     'سعر السيارة',
//                     _formatPdfNumber(data['car_price']),
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'إجمالي المبلغ',
//                     _formatPdfNumber(data['total_amount']),
//                   ),
//                   _buildDataTableCell('المالك', data['owner'] ?? '-'),
//                   _buildDataTableCell(
//                     'رقم الكمبيالة',
//                     data['promissory_note_number'] ?? '-',
//                   ),
//                   _buildDataTableCell(
//                     'تاريخ الكمبيالة',
//                     data['promissory_note_date'] ?? '-',
//                   ),
//                   _buildDataTableCell(
//                     'تاريخ الاستحقاق',
//                     data['due_date'] ?? '-',
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'مبلغ الكمبيالة',
//                     _formatPdfNumber(data['promissory_note_amount']),
//                   ),
//                   _buildDataTableCell(
//                     'المقدم',
//                     _formatPdfNumber(data['advance_payment'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'الخصم',
//                     _formatPdfNumber(data['discount'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'صافي الكمبيالة',
//                     _formatPdfNumber(data['net_promissory_note'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'مبلغ الدفعة',
//                     _formatPdfNumber(data['payment_amount'] ?? 0),
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'المدة بالشهر',
//                     _formatPdfNumber(data['duration_months'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'المدة بالسنوات',
//                     _formatPdfNumber(data['duration_years'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي المدفوع',
//                     _formatPdfNumber(data['total_paid'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي المتبقي',
//                     _formatPdfNumber(data['total_remaining'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي المستحق',
//                     _formatPdfNumber(data['total_due'] ?? 0),
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'الربح الشهري',
//                     _formatPdfNumber(data['monthly_profit'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'الربح السنوي',
//                     _formatPdfNumber(data['annual_profit'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'النسبة المئوية',
//                     _formatPdfNumber(data['percentage'] ?? 0),
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي الربح',
//                     _formatPdfNumber(data['total_profit'] ?? 0),
//                   ),
//                   _buildDataTableCell('الملاحظات', data['notes'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildDataTableCell(String label, String value) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       decoration: pdfLib.BoxDecoration(
//         border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
//       ),
//       child: pdfLib.Column(
//         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             label,
//             style: pdfLib.TextStyle(
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//               fontSize: 10,
//             ),
//           ),
//           pdfLib.SizedBox(height: 4),
//           pdfLib.Text(
//             value,
//             style: pdfLib.TextStyle(font: _arabicFont, fontSize: 10),
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfPaymentsTable(List<Map<String, dynamic>> payments) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(0.8),
//           1: pdfLib.FlexColumnWidth(1.2),
//           2: pdfLib.FlexColumnWidth(1.2),
//           3: pdfLib.FlexColumnWidth(1.2),
//           4: pdfLib.FlexColumnWidth(1.5),
//           5: pdfLib.FlexColumnWidth(1.2),
//           6: pdfLib.FlexColumnWidth(1.2),
//           7: pdfLib.FlexColumnWidth(1.2),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
//             children: [
//               _buildPdfHeaderCell('م'),
//               _buildPdfHeaderCell('الشهر'),
//               _buildPdfHeaderCell('مبلغ الدفعة'),
//               _buildPdfHeaderCell('السداد'),
//               _buildPdfHeaderCell('تاريخ السداد'),
//               _buildPdfHeaderCell('المدفوع'),
//               _buildPdfHeaderCell('المتبقي'),
//               _buildPdfHeaderCell('المستحق'),
//             ],
//           ),
//           ...payments
//               .map(
//                 (payment) => pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(
//                       (payments.indexOf(payment) + 1).toString(),
//                     ),
//                     _buildPdfDataCell(payment['month_name'] ?? '-'),
//                     _buildPdfDataCell(
//                       _formatPdfNumber(payment['payment_amount']),
//                     ),
//                     _buildPdfDataCell(_formatPdfNumber(payment['paid_amount'])),
//                     _buildPdfDataCell(
//                       payment['payment_date']?.toString() ?? '-',
//                     ),
//                     _buildPdfDataCell(
//                       _formatPdfNumber(payment['amount_paid'] ?? 0),
//                     ),
//                     _buildPdfDataCell(
//                       _formatPdfNumber(payment['remaining_amount'] ?? 0),
//                     ),
//                     _buildPdfStatusCell(
//                       _formatPdfNumber(payment['due_amount'] ?? 0),
//                     ),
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
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: _arabicFont,
//           fontSize: 14,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfStatusCell(String text) {
//     double value = double.tryParse(text) ?? 0;
//     PdfColor color = PdfColors.black;

//     if (value > 0) {
//       color = PdfColors.red;
//     } else if (value < 0) {
//       color = PdfColors.green;
//     }

//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12, color: color),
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

//   Future<void> _showDeleteConfirmationDialog(
//     BuildContext context,
//     String customerId,
//   ) async {
//     return showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('تأكيد الحذف', textAlign: TextAlign.center),
//           content: SingleChildScrollView(
//             child: ListBody(
//               children: const <Widget>[
//                 Text(
//                   'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 20),
//                 Text(
//                   '⚠️ هذا الإجراء لا يمكن التراجع عنه',
//                   style: TextStyle(color: Colors.red, fontSize: 16),
//                 ),
//               ],
//             ),
//           ),
//           actionsAlignment: MainAxisAlignment.spaceAround,
//           actions: <Widget>[
//             TextButton(
//               child: const Text(
//                 'إلغاء',
//                 style: TextStyle(color: Colors.blue, fontSize: 18),
//               ),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: const Text(
//                 'حذف',
//                 style: TextStyle(color: Colors.red, fontSize: 18),
//               ),
//               onPressed: () async {
//                 Navigator.of(context).pop();
//                 await _deleteCustomer(customerId, context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _deleteCustomer(String customerId, BuildContext context) async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('ex_grace')
//           .doc(customerId)
//           .delete();

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('تم حذف العميل بنجاح'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('خطأ في حذف العميل: $e'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     }
//   }

//   Future<String> _getLastPaymentDate(String customerId) async {
//     try {
//       QuerySnapshot payments =
//           await FirebaseFirestore.instance
//               .collection('ex_grace')
//               .doc(customerId)
//               .collection('payments')
//               .orderBy('payment_date', descending: true)
//               .limit(1)
//               .get();

//       if (payments.docs.isNotEmpty) {
//         return payments.docs.first['payment_date'] ?? "لا يوجد";
//       }
//       return "لا يوجد";
//     } catch (e) {
//       return "خطأ في التحميل";
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'عملاء المهلة المنتهية',
//           style: TextStyle(
//             fontSize: 35,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: const BackButton(color: Colors.white),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream:
//             FirebaseFirestore.instance
//                 .collection("ex_grace")
//                 .orderBy("timestamp", descending: true)
//                 .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("لا توجد بيانات متاحة"));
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
//                       scrollDirection: Axis.vertical,
//                       child: SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: ConstrainedBox(
//                           constraints: BoxConstraints(
//                             minWidth: constraints.maxWidth,
//                           ),
//                           child: Table(
//                             border: TableBorder.all(
//                               color: Colors.black,
//                               width: 1,
//                             ),
//                             columnWidths: {
//                               0: FixedColumnWidth(50.0), // المسلسل
//                               1: FlexColumnWidth(
//                                 1.5,
//                               ), // اسم العميل (أوسع من البقية)
//                               2: FixedColumnWidth(120.0), // مبلغ الكمبيالة
//                               3: FixedColumnWidth(120.0), // إجمالي الربح
//                               4: FixedColumnWidth(120.0), // إجمالي المدفوع
//                               5: FixedColumnWidth(120.0), // إجمالي المتبقي
//                               6: FixedColumnWidth(120.0), // إجمالي المستحق
//                               7: FixedColumnWidth(100.0), // الخصم
//                               8: FlexColumnWidth(1), // تاريخ التعديل
//                               9: FixedColumnWidth(60.0), // حذف
//                             },
//                             children: [
//                               TableRow(
//                                 decoration: BoxDecoration(
//                                   color: Colors.blueGrey[100],
//                                 ),
//                                 children: [
//                                   _buildHeaderCell("م"),
//                                   _buildHeaderCell("اسم العميل"),
//                                   _buildHeaderCell("مبلغ الكمبيالة"),
//                                   _buildHeaderCell("إجمالي الربح"),
//                                   _buildHeaderCell("إجمالي المدفوع"),
//                                   _buildHeaderCell("إجمالي المتبقي"),
//                                   _buildHeaderCell("إجمالي المستحق"),
//                                   _buildHeaderCell("إجمالي الخصم"),
//                                   _buildHeaderCell("تاريخ آخر تعديل"),
//                                   _buildHeaderCell("حذف"),
//                                 ],
//                               ),
//                               ...documents.map((doc) {
//                                 Map<String, dynamic> data =
//                                     doc.data() as Map<String, dynamic>;
//                                 return TableRow(
//                                   children: [
//                                     _buildDataCell(
//                                       (documents.indexOf(doc) + 1).toString(),
//                                     ),
//                                     _buildClickableNameCell(
//                                       data["customer_name"] ?? "غير متوفر",
//                                       onTap: () {
//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder:
//                                                 (context) =>
//                                                     ExpiredGraceCustomersDetails(
//                                                       customerId: doc.id,
//                                                     ),
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                     _buildDataCell(
//                                       formatNumber(data["net_promissory_note"]),
//                                     ),
//                                     _buildDataCell(
//                                       formatNumber(data["total_profit"]),
//                                     ),
//                                     _buildDataCell(
//                                       formatNumber(data["total_paid"]),
//                                     ),
//                                     _buildDataCell(
//                                       formatNumber(data["total_remaining"]),
//                                     ),
//                                     _buildDueCell(
//                                       formatNumber(data["total_due"]),
//                                     ),
//                                     _buildDataCell(
//                                       formatNumber(data["discount"]),
//                                     ),
//                                     FutureBuilder<String>(
//                                       future: _getLastPaymentDate(doc.id),
//                                       builder: (context, snapshot) {
//                                         if (snapshot.connectionState ==
//                                             ConnectionState.waiting) {
//                                           return _buildDataCell("...");
//                                         }
//                                         return _buildDataCell(
//                                           snapshot.data ?? "لا يوجد",
//                                         );
//                                       },
//                                     ),
//                                     _buildDeleteCell(doc.id, context),
//                                   ],
//                                 );
//                               }).toList(),
//                             ],
//                           ),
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
//       floatingActionButton: FloatingActionButton(
//         onPressed:
//             _isGeneratingPdf
//                 ? null
//                 : () async {
//                   final query =
//                       await FirebaseFirestore.instance
//                           .collection('ex_grace')
//                           .get();
//                   await generateCustomersPDF(query.docs);
//                 },
//         child: const Icon(Icons.picture_as_pdf),
//         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
//         tooltip: 'إنشاء PDF لجميع العملاء',
//       ),
//     );
//   }

//   // TableCell _buildHeaderCell(String text) {
//   //   return TableCell(
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(8.0),
//   //       child: Text(
//   //         text,
//   //         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//   //       ),
//   //     ),
//   //   );
//   // }

//   // TableCell _buildDataCell(String text) {
//   //   return TableCell(
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(8.0),
//   //       child: Center(child: Text(text, style: const TextStyle(fontSize: 16))),
//   //     ),
//   //   );
//   // }

//   // TableCell _buildClickableNameCell(
//   //   String text, {
//   //   required VoidCallback onTap,
//   // }) {
//   //   return TableCell(
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(8.0),
//   //       child: GestureDetector(
//   //         onTap: onTap,
//   //         child: Center(
//   //           child: Text(
//   //             text,
//   //             style: const TextStyle(
//   //               fontSize: 16,
//   //               fontWeight: FontWeight.bold,
//   //               color: Colors.blue,
//   //             ),
//   //           ),
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   // }

//   // TableCell _buildDueCell(String text) {
//   //   return TableCell(
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(8.0),
//   //       child: Center(
//   //         child: Text(
//   //           text,
//   //           style: const TextStyle(fontSize: 16, color: Colors.red),
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   // }

//   // TableCell _buildDeleteCell(String customerId, BuildContext context) {
//   //   return TableCell(
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(8.0),
//   //       child: Center(
//   //         child: IconButton(
//   //           icon: const Icon(Icons.delete, color: Colors.red, size: 28),
//   //           onPressed: () => _showDeleteConfirmationDialog(context, customerId),
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(0),
//           child: Text(
//             text,
//             style: const TextStyle(
//               color: Colors.black,
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDataCell(String text) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               color: Colors.black,
//               fontSize: 17,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildClickableNameCell(
//     String text, {
//     required VoidCallback onTap,
//   }) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(1),
//         child: GestureDetector(
//           onTap: onTap,
//           child: Center(
//             child: Text(
//               text,
//               style: const TextStyle(
//                 fontSize: 17,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDueCell(String text) {
//     // تحويل النص إلى رقم
//     double value = double.tryParse(text.replaceAll(',', '')) ?? 0;

//     // تحديد اللون بناءً على القيمة
//     Color textColor;
//     if (value > 0) {
//       textColor = Colors.red;
//     } else if (value < 0) {
//       textColor = Colors.green;
//     } else {
//       textColor = Colors.black;
//     }

//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Center(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 17,
//               color: textColor,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDeleteCell(String customerId, BuildContext context) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Center(
//           child: IconButton(
//             icon: const Icon(Icons.delete, color: Colors.red, size: 25),
//             onPressed: () => _showDeleteConfirmationDialog(context, customerId),
//           ),
//         ),
//       ),
//     );
//   }

//   // String formatNumber(dynamic value) {
//   //   if (value is num) {
//   //     return value.toStringAsFixed(2);
//   //   } else if (value is String) {
//   //     double? parsedValue = double.tryParse(value);
//   //     return parsedValue != null ? parsedValue.toStringAsFixed(2) : "0.00";
//   //   }
//   //   return "0.00";
//   // }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:su_hesapey25/screens.dart/Expired_grace_customers_details%20.dart';

class ExpiredGrceCustomer extends StatefulWidget {
  ExpiredGrceCustomer({super.key});

  @override
  State<ExpiredGrceCustomer> createState() => _GraceCustomerState();
}

class _GraceCustomerState extends State<ExpiredGrceCustomer> {
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;
  @override
  void initState() {
    super.initState();
    _loadArabicFont();
  }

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

  //   Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
  //     if (_arabicFont == null) {
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
  //       return;
  //     }

  //     setState(() {
  //       _isGeneratingPdf = true; // تفعيل حالة التحميل
  //     });

  //     try {
  //       final pdf = pdfLib.Document(
  //         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
  //       );

  //       // ترتيب العملاء حسب التاريخ الأحدث أولاً
  //       customers.sort((a, b) {
  //         final aData = a.data() as Map<String, dynamic>;
  //         final bData = b.data() as Map<String, dynamic>;
  //         final aTimestamp = aData['timestamp'] ?? Timestamp.now();
  //         final bTimestamp = bData['timestamp'] ?? Timestamp.now();
  //         return bTimestamp.compareTo(aTimestamp); // ترتيب تنازلي
  //       });

  //       for (var customer in customers) {
  //         final customerData = customer.data() as Map<String, dynamic>;

  //         final paymentsSnapshot =
  //             await FirebaseFirestore.instance
  //                 .collection('ex_grace')
  //                 .doc(customer.id)
  //                 .collection('payments')
  //                 .orderBy('month_number')
  //                 .get();

  //         final payments =
  //             paymentsSnapshot.docs
  //                 .map((doc) => doc.data() as Map<String, dynamic>)
  //                 .toList();

  //         pdf.addPage(
  //           pdfLib.MultiPage(
  //             pageFormat: PdfPageFormat.a4,
  //             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
  //             build:
  //                 (context) => [
  //                   _buildPdfHeader(customerData),
  //                   pdfLib.SizedBox(height: 20),
  //                   _buildCustomerDataTable(customerData),
  //                   pdfLib.SizedBox(height: 30),
  //                   _buildPdfPaymentsTable(payments),
  //                 ],
  //           ),
  //         );
  //       }

  //       await Printing.layoutPdf(
  //         onLayout: (PdfPageFormat format) async => pdf.save(),
  //         name: 'كشف_حساب_العملاء_${DateTime.now().millisecondsSinceEpoch}',
  //       );
  //     } catch (e) {
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
  //     } finally {
  //       setState(() {
  //         _isGeneratingPdf = false; // إلغاء تفعيل حالة التحميل
  //       });
  //     }
  //   }

  //   pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
  //     return pdfLib.Directionality(
  //       textDirection: pdfLib.TextDirection.rtl,
  //       child: pdfLib.Column(
  //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
  //         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
  //         children: [
  //           pdfLib.Text(
  //             'كشف حساب عميل المهلة المنتهية',
  //             style: pdfLib.TextStyle(
  //               fontSize: 35,
  //               fontWeight: pdfLib.FontWeight.bold,
  //               font: _arabicFont,
  //             ),
  //           ),
  //           pdfLib.SizedBox(height: 10),
  //           pdfLib.Text(
  //             data['customer_name'] ?? 'غير معروف',
  //             style: pdfLib.TextStyle(
  //               fontSize: 22,
  //               fontWeight: pdfLib.FontWeight.bold,
  //               font: _arabicFont,
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   }

  //   pdfLib.Widget _buildCustomerDataTable(Map<String, dynamic> data) {
  //     return pdfLib.Directionality(
  //       textDirection: pdfLib.TextDirection.rtl,
  //       child: pdfLib.Column(
  //         children: [
  //           pdfLib.Text(
  //             'جدول البيانات الأساسية',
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
  //               0: pdfLib.FlexColumnWidth(1.5),
  //               1: pdfLib.FlexColumnWidth(1.5),
  //               2: pdfLib.FlexColumnWidth(1.5),
  //               3: pdfLib.FlexColumnWidth(1.5),
  //               4: pdfLib.FlexColumnWidth(1.5),
  //             },
  //             children: [
  //               pdfLib.TableRow(
  //                 children: [
  //                   _buildDataTableCell('نوع السيارة', data['car_type'] ?? '-'),
  //                   _buildDataTableCell('الموديل', data['model'] ?? '-'),
  //                   _buildDataTableCell(
  //                     'المواصفات',
  //                     data['specifications'] ?? '-',
  //                   ),
  //                   _buildDataTableCell(
  //                     'العدد',
  //                     data['quantity']?.toString() ?? '0',
  //                   ),
  //                   _buildDataTableCell(
  //                     'سعر السيارة',
  //                     _formatPdfNumber(data['car_price']),
  //                   ),
  //                 ],
  //               ),
  //               pdfLib.TableRow(
  //                 children: [
  //                   _buildDataTableCell(
  //                     'إجمالي المبلغ',
  //                     _formatPdfNumber(data['total_amount']),
  //                   ),
  //                   _buildDataTableCell('المالك', data['owner'] ?? '-'),
  //                   _buildDataTableCell(
  //                     'رقم الكمبيالة',
  //                     data['promissory_note_number'] ?? '-',
  //                   ),
  //                   _buildDataTableCell(
  //                     'تاريخ الكمبيالة',
  //                     data['promissory_note_date'] ?? '-',
  //                   ),
  //                   _buildDataTableCell(
  //                     'تاريخ الاستحقاق',
  //                     data['due_date'] ?? '-',
  //                   ),
  //                 ],
  //               ),
  //               pdfLib.TableRow(
  //                 children: [
  //                   _buildDataTableCell(
  //                     'مبلغ الكمبيالة',
  //                     _formatPdfNumber(data['promissory_note_amount']),
  //                   ),
  //                   _buildDataTableCell(
  //                     'المقدم',
  //                     _formatPdfNumber(data['advance_payment'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'الخصم',
  //                     _formatPdfNumber(data['discount'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'صافي الكمبيالة',
  //                     _formatPdfNumber(data['net_promissory_note'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'مبلغ الدفعة',
  //                     _formatPdfNumber(data['payment_amount'] ?? 0),
  //                   ),
  //                 ],
  //               ),
  //               pdfLib.TableRow(
  //                 children: [
  //                   _buildDataTableCell(
  //                     'المدة بالشهر',
  //                     _formatPdfNumber(data['duration_months'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'المدة بالسنوات',
  //                     _formatPdfNumber(data['duration_years'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'إجمالي المدفوع',
  //                     _formatPdfNumber(data['total_paid'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'إجمالي المتبقي',
  //                     _formatPdfNumber(data['total_remaining'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'إجمالي المستحق',
  //                     _formatPdfNumber(data['total_due'] ?? 0),
  //                   ),
  //                 ],
  //               ),
  //               pdfLib.TableRow(
  //                 children: [
  //                   _buildDataTableCell(
  //                     'الربح الشهري',
  //                     _formatPdfNumber(data['monthly_profit'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'الربح السنوي',
  //                     _formatPdfNumber(data['annual_profit'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'النسبة المئوية',
  //                     _formatPdfNumber(data['percentage'] ?? 0),
  //                   ),
  //                   _buildDataTableCell(
  //                     'إجمالي الربح',
  //                     _formatPdfNumber(data['total_profit'] ?? 0),
  //                   ),
  //                   _buildDataTableCell('الملاحظات', data['notes'] ?? '-'),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     );
  //   }

  //   pdfLib.Widget _buildDataTableCell(String label, String value) {
  //     return pdfLib.Container(
  //       padding: const pdfLib.EdgeInsets.all(6),
  //       decoration: pdfLib.BoxDecoration(
  //         border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
  //       ),
  //       child: pdfLib.Column(
  //         crossAxisAlignment: pdfLib.CrossAxisAlignment.start,
  //         children: [
  //           pdfLib.Text(
  //             label,
  //             style: pdfLib.TextStyle(
  //               fontWeight: pdfLib.FontWeight.bold,
  //               font: _arabicFont,
  //               fontSize: 10,
  //             ),
  //           ),
  //           pdfLib.SizedBox(height: 4),
  //           pdfLib.Text(
  //             value,
  //             style: pdfLib.TextStyle(font: _arabicFont, fontSize: 10),
  //           ),
  //         ],
  //       ),
  //     );
  //   }

  //   pdfLib.Widget _buildPdfPaymentsTable(List<Map<String, dynamic>> payments) {
  //     return pdfLib.Directionality(
  //       textDirection: pdfLib.TextDirection.rtl,
  //       child: pdfLib.Table(
  //         border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
  //         columnWidths: {
  //           0: pdfLib.FlexColumnWidth(0.8),
  //           1: pdfLib.FlexColumnWidth(1.2),
  //           2: pdfLib.FlexColumnWidth(1.2),
  //           3: pdfLib.FlexColumnWidth(1.2),
  //           4: pdfLib.FlexColumnWidth(1.5),
  //           5: pdfLib.FlexColumnWidth(1.2),
  //           6: pdfLib.FlexColumnWidth(1.2),
  //           7: pdfLib.FlexColumnWidth(1.2),
  //         },
  //         children: [
  //           pdfLib.TableRow(
  //             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
  //             children: [
  //               _buildPdfHeaderCell('م'),
  //               _buildPdfHeaderCell('الشهر'),
  //               _buildPdfHeaderCell('مبلغ الدفعة'),
  //               _buildPdfHeaderCell('السداد'),
  //               _buildPdfHeaderCell('تاريخ السداد'),
  //               _buildPdfHeaderCell('المدفوع'),
  //               _buildPdfHeaderCell('المتبقي'),
  //               _buildPdfHeaderCell('المستحق'),
  //             ],
  //           ),
  //           ...payments
  //               .map(
  //                 (payment) => pdfLib.TableRow(
  //                   children: [
  //                     _buildPdfDataCell(
  //                       (payments.indexOf(payment) + 1).toString(),
  //                     ),
  //                     _buildPdfDataCell(payment['month_name'] ?? '-'),
  //                     _buildPdfDataCell(
  //                       _formatPdfNumber(payment['payment_amount']),
  //                     ),
  //                     _buildPdfDataCell(_formatPdfNumber(payment['paid_amount'])),
  //                     _buildPdfDataCell(
  //                       payment['payment_date']?.toString() ?? '-',
  //                     ),
  //                     _buildPdfDataCell(
  //                       _formatPdfNumber(payment['amount_paid'] ?? 0),
  //                     ),
  //                     _buildPdfDataCell(
  //                       _formatPdfNumber(payment['remaining_amount'] ?? 0),
  //                     ),
  //                     _buildPdfStatusCell(
  //                       _formatPdfNumber(payment['due_amount'] ?? 0),
  //                     ),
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
  //       padding: const pdfLib.EdgeInsets.all(8),
  //       child: pdfLib.Text(
  //         text,
  //         style: pdfLib.TextStyle(
  //           fontWeight: pdfLib.FontWeight.bold,
  //           font: _arabicFont,
  //           fontSize: 14,
  //         ),
  //         textAlign: pdfLib.TextAlign.center,
  //       ),
  //     );
  //   }

  //   pdfLib.Widget _buildPdfDataCell(String text) {
  //     return pdfLib.Container(
  //       padding: const pdfLib.EdgeInsets.all(6),
  //       child: pdfLib.Text(
  //         text,
  //         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
  //         textAlign: pdfLib.TextAlign.center,
  //       ),
  //     );
  //   }

  //   pdfLib.Widget _buildPdfStatusCell(String text) {
  //     double value = double.tryParse(text) ?? 0;
  //     PdfColor color = PdfColors.black;

  //     if (value > 0) {
  //       color = PdfColors.red;
  //     } else if (value < 0) {
  //       color = PdfColors.green;
  //     }

  //     return pdfLib.Container(
  //       padding: const pdfLib.EdgeInsets.all(6),
  //       child: pdfLib.Text(
  //         text,
  //         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12, color: color),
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

  //   Future<void> _showDeleteConfirmationDialog(
  //     BuildContext context,
  //     String customerId,
  //   ) async {
  //     return showDialog<void>(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (BuildContext context) {
  //         return AlertDialog(
  //           title: const Text('تأكيد الحذف', textAlign: TextAlign.center),
  //           content: SingleChildScrollView(
  //             child: ListBody(
  //               children: const <Widget>[
  //                 Text(
  //                   'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
  //                   textAlign: TextAlign.center,
  //                 ),
  //                 SizedBox(height: 20),
  //                 Text(
  //                   '⚠️ هذا الإجراء لا يمكن التراجع عنه',
  //                   style: TextStyle(color: Colors.red, fontSize: 16),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           actionsAlignment: MainAxisAlignment.spaceAround,
  //           actions: <Widget>[
  //             TextButton(
  //               child: const Text(
  //                 'إلغاء',
  //                 style: TextStyle(color: Colors.blue, fontSize: 18),
  //               ),
  //               onPressed: () {
  //                 Navigator.of(context).pop();
  //               },
  //             ),
  //             TextButton(
  //               child: const Text(
  //                 'حذف',
  //                 style: TextStyle(color: Colors.red, fontSize: 18),
  //               ),
  //               onPressed: () async {
  //                 Navigator.of(context).pop();
  //                 await _deleteCustomer(customerId, context);
  //               },
  //             ),
  //           ],
  //         );
  //       },
  //     );
  //   }

  //   Future<void> _deleteCustomer(String customerId, BuildContext context) async {
  //     // try {
  //     await FirebaseFirestore.instance
  //         .collection('ex_grace')
  //         .doc(customerId)
  //         .delete();

  //     // ScaffoldMessenger.of(context).showSnackBar(
  //     //   const SnackBar(
  //     //     content: Text('تم حذف العميل بنجاح'),
  //     //     duration: Duration(seconds: 2),
  //     //   ),
  //     // );
  //     // }
  //     // catch (e) {
  //     //   ScaffoldMessenger.of(context).showSnackBar(
  //     //     SnackBar(
  //     //       content: Text('خطأ في حذف العميل: $e'),
  //     //       duration: Duration(seconds: 2),
  //     //     ),
  //     //   );
  //     // }
  //   }

  //   Future<String> _getLastPaymentDate(String customerId) async {
  //     try {
  //       QuerySnapshot payments =
  //           await FirebaseFirestore.instance
  //               .collection('ex_grace')
  //               .doc(customerId)
  //               .collection('payments')
  //               .orderBy('payment_date', descending: true)
  //               .limit(1)
  //               .get();

  //       if (payments.docs.isNotEmpty) {
  //         return payments.docs.first['payment_date'] ?? "لا يوجد";
  //       }
  //       return "لا يوجد";
  //     } catch (e) {
  //       return "خطأ في التحميل";
  //     }
  //   }

  //   @override
  //   Widget build(BuildContext context) {
  //     return Scaffold(
  //       appBar: AppBar(
  //         title: const Text(
  //           'عملاء المهلة المنتهية',
  //           style: TextStyle(color: Colors.white),
  //         ),
  //         backgroundColor: Colors.blue.shade800,
  //         iconTheme: const IconThemeData(color: Colors.white),
  //         leading: const BackButton(color: Colors.white),
  //       ),
  //       body: StreamBuilder<QuerySnapshot>(
  //         stream:
  //             FirebaseFirestore.instance
  //                 .collection("ex_grace")
  //                 .orderBy("timestamp", descending: true)
  //                 .snapshots(),
  //         builder: (context, snapshot) {
  //           if (snapshot.connectionState == ConnectionState.waiting) {
  //             return const Center(child: CircularProgressIndicator());
  //           }

  //           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
  //             return const Center(child: Text("لا توجد بيانات متاحة"));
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
  //                       scrollDirection: Axis.vertical,
  //                       child: SingleChildScrollView(
  //                         scrollDirection: Axis.horizontal,
  //                         child: ConstrainedBox(
  //                           constraints: BoxConstraints(
  //                             minWidth: constraints.maxWidth,
  //                           ),
  //                           child: Table(
  //                             border: TableBorder.all(
  //                               color: Colors.black,
  //                               width: 1,
  //                             ),
  //                             columnWidths: {
  //                               0: FixedColumnWidth(50.0), // المسلسل
  //                               1: FlexColumnWidth(
  //                                 1.5,
  //                               ), // اسم العميل (أوسع من البقية)
  //                               2: FixedColumnWidth(120.0), // مبلغ الكمبيالة
  //                               3: FixedColumnWidth(120.0), // إجمالي الربح
  //                               4: FixedColumnWidth(120.0), // إجمالي المدفوع
  //                               5: FixedColumnWidth(120.0), // إجمالي المتبقي
  //                               6: FixedColumnWidth(120.0), // إجمالي المستحق
  //                               7: FixedColumnWidth(100.0), // الخصم
  //                               8: FlexColumnWidth(1), // تاريخ التعديل
  //                               9: FixedColumnWidth(60.0), // حذف
  //                             },
  //                             children: [
  //                               TableRow(
  //                                 decoration: BoxDecoration(
  //                                   color: Colors.blueGrey[100],
  //                                 ),
  //                                 children: [
  //                                   _buildHeaderCell("م"),
  //                                   _buildHeaderCell("اسم العميل"),
  //                                   _buildHeaderCell("مبلغ الكمبيالة"),
  //                                   _buildHeaderCell("إجمالي الربح"),
  //                                   _buildHeaderCell("إجمالي المدفوع"),
  //                                   _buildHeaderCell("إجمالي المتبقي"),
  //                                   _buildHeaderCell("إجمالي المستحق"),
  //                                   _buildHeaderCell("إجمالي الخصم"),
  //                                   _buildHeaderCell("تاريخ  تعديل"),
  //                                   _buildHeaderCell("حذف"),
  //                                 ],
  //                               ),
  //                               ...documents.map((doc) {
  //                                 Map<String, dynamic> data =
  //                                     doc.data() as Map<String, dynamic>;
  //                                 return TableRow(
  //                                   children: [
  //                                     _buildDataCell(
  //                                       (documents.indexOf(doc) + 1).toString(),
  //                                     ),
  //                                     _buildClickableNameCell(
  //                                       data["customer_name"] ?? "غير متوفر",
  //                                       onTap: () {
  //                                         Navigator.push(
  //                                           context,
  //                                           MaterialPageRoute(
  //                                             builder:
  //                                                 (context) =>
  //                                                     ExpiredGraceCustomersDetails(
  //                                                       customerId: doc.id,
  //                                                     ),
  //                                           ),
  //                                         );
  //                                       },
  //                                     ),
  //                                     _buildDataCell(
  //                                       formatNumber(data["net_promissory_note"]),
  //                                     ),
  //                                     _buildDataCell(
  //                                       formatNumber(data["total_profit"]),
  //                                     ),
  //                                     _buildDataCell(
  //                                       formatNumber(data["total_paid"]),
  //                                     ),
  //                                     _buildDataCell(
  //                                       formatNumber(data["total_remaining"]),
  //                                     ),
  //                                     _buildDueCell(
  //                                       formatNumber(data["total_due"]),
  //                                     ),
  //                                     _buildDataCell(
  //                                       formatNumber(data["discount"]),
  //                                     ),
  //                                     FutureBuilder<String>(
  //                                       future: _getLastPaymentDate(doc.id),
  //                                       builder: (context, snapshot) {
  //                                         if (snapshot.connectionState ==
  //                                             ConnectionState.waiting) {
  //                                           return _buildDataCell("...");
  //                                         }
  //                                         return _buildDataCell(
  //                                           snapshot.data ?? "لا يوجد",
  //                                         );
  //                                       },
  //                                     ),
  //                                     _buildDeleteCell(doc.id, context),
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ],
  //                           ),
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

  //       floatingActionButton: FloatingActionButton(
  //         onPressed:
  //             _isGeneratingPdf
  //                 ? null
  //                 : () async {
  //                   final query =
  //                       await FirebaseFirestore.instance
  //                           .collection('ex_grace')
  //                           .get();
  //                   await generateCustomersPDF(query.docs);
  //                 },
  //         child: const Icon(Icons.picture_as_pdf),
  //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
  //         tooltip: 'إنشاء PDF لجميع العملاء',
  //       ),
  //     );
  //   }

  //   // TableCell _buildHeaderCell(String text) {
  //   //   return TableCell(
  //   //     child: Padding(
  //   //       padding: const EdgeInsets.all(8.0),
  //   //       child: Text(
  //   //         text,
  //   //         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //   //       ),
  //   //     ),
  //   //   );
  //   // }

  //   // TableCell _buildDataCell(String text) {
  //   //   return TableCell(
  //   //     child: Padding(
  //   //       padding: const EdgeInsets.all(8.0),
  //   //       child: Center(child: Text(text, style: const TextStyle(fontSize: 16))),
  //   //     ),
  //   //   );
  //   // }

  //   // TableCell _buildClickableNameCell(
  //   //   String text, {
  //   //   required VoidCallback onTap,
  //   // }) {
  //   //   return TableCell(
  //   //     child: Padding(
  //   //       padding: const EdgeInsets.all(8.0),
  //   //       child: GestureDetector(
  //   //         onTap: onTap,
  //   //         child: Center(
  //   //           child: Text(
  //   //             text,
  //   //             style: const TextStyle(
  //   //               fontSize: 16,
  //   //               fontWeight: FontWeight.bold,
  //   //               color: Colors.blue,
  //   //             ),
  //   //           ),
  //   //         ),
  //   //       ),
  //   //     ),
  //   //   );
  //   // }

  //   // TableCell _buildDueCell(String text) {
  //   //   return TableCell(
  //   //     child: Padding(
  //   //       padding: const EdgeInsets.all(8.0),
  //   //       child: Center(
  //   //         child: Text(
  //   //           text,
  //   //           style: const TextStyle(fontSize: 16, color: Colors.red),
  //   //         ),
  //   //       ),
  //   //     ),
  //   //   );
  //   // }

  //   // TableCell _buildDeleteCell(String customerId, BuildContext context) {
  //   //   return TableCell(
  //   //     child: Padding(
  //   //       padding: const EdgeInsets.all(8.0),
  //   //       child: Center(
  //   //         child: IconButton(
  //   //           icon: const Icon(Icons.delete, color: Colors.red, size: 28),
  //   //           onPressed: () => _showDeleteConfirmationDialog(context, customerId),
  //   //         ),
  //   //       ),
  //   //     ),
  //   //   );
  //   TableCell _buildHeaderCell(String text) {
  //     return TableCell(
  //       child: Center(
  //         child: Padding(
  //           padding: const EdgeInsets.all(0),
  //           child: Text(
  //             text,
  //             style: const TextStyle(
  //               color: Colors.black,
  //               fontSize: 16,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  //   TableCell _buildDataCell(String text) {
  //     return TableCell(
  //       child: Padding(
  //         padding: const EdgeInsets.all(8.0),
  //         child: Center(
  //           child: Text(
  //             text,
  //             style: const TextStyle(
  //               color: Colors.black,
  //               fontSize: 17,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  //   TableCell _buildClickableNameCell(
  //     String text, {
  //     required VoidCallback onTap,
  //   }) {
  //     return TableCell(
  //       child: Padding(
  //         padding: const EdgeInsets.all(1),
  //         child: GestureDetector(
  //           onTap: onTap,
  //           child: Center(
  //             child: Text(
  //               text,
  //               style: const TextStyle(
  //                 fontSize: 17,
  //                 fontWeight: FontWeight.bold,
  //                 color: Colors.blue,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  //   TableCell _buildDueCell(String text) {
  //     // تحويل النص إلى رقم
  //     double value = double.tryParse(text.replaceAll(',', '')) ?? 0;

  //     // تحديد اللون بناءً على القيمة
  //     Color textColor;
  //     if (value > 0) {
  //       textColor = Colors.red;
  //     } else if (value < 0) {
  //       textColor = Colors.green;
  //     } else {
  //       textColor = Colors.black;
  //     }

  //     return TableCell(
  //       child: Padding(
  //         padding: const EdgeInsets.all(8.0),
  //         child: Center(
  //           child: Text(
  //             text,
  //             style: TextStyle(
  //               fontWeight: FontWeight.bold,
  //               fontSize: 17,
  //               color: textColor,
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  //   TableCell _buildDeleteCell(String customerId, BuildContext context) {
  //     return TableCell(
  //       child: Padding(
  //         padding: const EdgeInsets.all(8.0),
  //         child: Center(
  //           child: IconButton(
  //             icon: const Icon(Icons.delete, color: Colors.red, size: 25),
  //             onPressed: () => _showDeleteConfirmationDialog(context, customerId),
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  //   // String formatNumber(dynamic value) {
  //   //   if (value is num) {
  //   //     return value.toStringAsFixed(2);
  //   //   } else if (value is String) {
  //   //     double? parsedValue = double.tryParse(value);
  //   //     return parsedValue != null ? parsedValue.toStringAsFixed(2) : "0.00";
  //   //   }
  //   //   return "0.00";
  //   // }
  // }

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

  Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() {
      _isGeneratingPdf = true; // تفعيل حالة التحميل
    });

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
      );

      // ترتيب العملاء حسب التاريخ الأحدث أولاً
      customers.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;
        final aTimestamp = aData['timestamp'] ?? Timestamp.now();
        final bTimestamp = bData['timestamp'] ?? Timestamp.now();
        return bTimestamp.compareTo(aTimestamp); // ترتيب تنازلي
      });

      for (var customer in customers) {
        final customerData = customer.data() as Map<String, dynamic>;

        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('ex_grace')
                .doc(customer.id)
                .collection('payments')
                .orderBy('month_number')
                .get();

        final payments =
            paymentsSnapshot.docs
                .map((doc) => doc.data() as Map<String, dynamic>)
                .toList();

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => [
                  _buildPdfHeader(customerData),
                  pdfLib.SizedBox(height: 20),
                  _buildCustomerDataTable(customerData),
                  pdfLib.SizedBox(height: 30),
                  _buildPdfPaymentsTable(payments),
                ],
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'كشف_حساب_العملاء_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() {
        _isGeneratingPdf = false; // إلغاء تفعيل حالة التحميل
      });
    }
  }

  pdfLib.Widget _buildPdfHeader(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        mainAxisAlignment: pdfLib.MainAxisAlignment.center,
        children: [
          pdfLib.Text(
            'كشف حساب عميل المهلة المنتهية',
            style: pdfLib.TextStyle(
              fontSize: 35,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 22,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildCustomerDataTable(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'جدول البيانات الأساسية',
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
              0: pdfLib.FlexColumnWidth(1.5),
              1: pdfLib.FlexColumnWidth(1.5),
              2: pdfLib.FlexColumnWidth(1.5),
              3: pdfLib.FlexColumnWidth(1.5),
              4: pdfLib.FlexColumnWidth(1.5),
            },
            children: [
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell('نوع السيارة', data['car_type'] ?? '-'),
                  _buildDataTableCell('الموديل', data['model'] ?? '-'),
                  _buildDataTableCell(
                    'المواصفات',
                    data['specifications'] ?? '-',
                  ),
                  _buildDataTableCell(
                    'العدد',
                    data['quantity']?.toString() ?? '0',
                  ),
                  _buildDataTableCell(
                    'سعر السيارة',
                    _formatPdfNumber(data['car_price']),
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'إجمالي المبلغ',
                    _formatPdfNumber(data['total_amount']),
                  ),
                  _buildDataTableCell('المالك', data['owner'] ?? '-'),
                  _buildDataTableCell(
                    'رقم الكمبيالة',
                    data['promissory_note_number'] ?? '-',
                  ),
                  _buildDataTableCell(
                    'تاريخ الكمبيالة',
                    data['promissory_note_date'] ?? '-',
                  ),
                  _buildDataTableCell(
                    'تاريخ الاستحقاق',
                    data['due_date'] ?? '-',
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'مبلغ الكمبيالة',
                    _formatPdfNumber(data['promissory_note_amount']),
                  ),
                  _buildDataTableCell(
                    'المقدم',
                    _formatPdfNumber(data['advance_payment'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'الخصم',
                    _formatPdfNumber(data['discount'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'صافي الكمبيالة',
                    _formatPdfNumber(data['net_promissory_note'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'مبلغ الدفعة',
                    _formatPdfNumber(data['payment_amount'] ?? 0),
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'المدة بالشهر',
                    _formatPdfNumber(data['duration_months'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'المدة بالسنوات',
                    _formatPdfNumber(data['duration_years'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي المدفوع',
                    _formatPdfNumber(data['total_paid'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي المتبقي',
                    _formatPdfNumber(data['total_remaining'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي المستحق',
                    _formatPdfNumber(data['total_due'] ?? 0),
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'الربح الشهري',
                    _formatPdfNumber(data['monthly_profit'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'الربح السنوي',
                    _formatPdfNumber(data['annual_profit'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'النسبة المئوية',
                    _formatPdfNumber(data['percentage'] ?? 0),
                  ),
                  _buildDataTableCell(
                    'إجمالي الربح',
                    _formatPdfNumber(data['total_profit'] ?? 0),
                  ),
                  _buildDataTableCell('الملاحظات', data['notes'] ?? '-'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildDataTableCell(String label, String value) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      decoration: pdfLib.BoxDecoration(
        border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
      ),
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.start,
        children: [
          pdfLib.Text(
            label,
            style: pdfLib.TextStyle(
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
              fontSize: 10,
            ),
          ),
          pdfLib.SizedBox(height: 4),
          pdfLib.Text(
            value,
            style: pdfLib.TextStyle(font: _arabicFont, fontSize: 10),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfPaymentsTable(List<Map<String, dynamic>> payments) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(0.8),
          1: pdfLib.FlexColumnWidth(1.2),
          2: pdfLib.FlexColumnWidth(1.2),
          3: pdfLib.FlexColumnWidth(1.2),
          4: pdfLib.FlexColumnWidth(1.5),
          5: pdfLib.FlexColumnWidth(1.2),
          6: pdfLib.FlexColumnWidth(1.2),
          7: pdfLib.FlexColumnWidth(1.2),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('م'),
              _buildPdfHeaderCell('الشهر'),
              _buildPdfHeaderCell('مبلغ الدفعة'),
              _buildPdfHeaderCell('السداد'),
              _buildPdfHeaderCell('تاريخ السداد'),
              _buildPdfHeaderCell('المدفوع'),
              _buildPdfHeaderCell('المتبقي'),
              _buildPdfHeaderCell('المستحق'),
            ],
          ),
          ...payments.map((payment) {
            bool hasPayment = payment['paid_amount'] != null;
            String paymentText =
                hasPayment
                    ? _formatPdfNumber(payment['paid_amount'])
                    : 'غير مسدد';

            String paidText =
                hasPayment
                    ? _formatPdfNumber(payment['amount_paid'] ?? 0)
                    : '-';

            String remainingText =
                hasPayment
                    ? _formatPdfNumber(payment['remaining_amount'] ?? 0)
                    : '-';

            String dueText =
                hasPayment ? _formatPdfNumber(payment['due_amount'] ?? 0) : '-';

            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell((payments.indexOf(payment) + 1).toString()),
                _buildPdfDataCell(payment['month_name'] ?? '-'),
                _buildPdfDataCell(_formatPdfNumber(payment['payment_amount'])),
                _buildPdfDataCell(paymentText),
                _buildPdfDataCell(payment['payment_date']?.toString() ?? '-'),
                _buildPdfDataCell(paidText),
                _buildPdfDataCell(remainingText),
                _buildPdfStatusCell(dueText, hasPayment: hasPayment),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfStatusCell(String text, {bool hasPayment = false}) {
    if (!hasPayment) {
      return _buildPdfDataCell('-');
    }

    double value = double.tryParse(text) ?? 0;
    PdfColor color = PdfColors.black;

    if (value > 0) {
      color = PdfColors.red;
    } else if (value < 0) {
      color = PdfColors.green;
    }

    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12, color: color),
        textAlign: pdfLib.TextAlign.center,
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
          fontSize: 14,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  // pdfLib.Widget _buildPdfStatusCell(String text) {
  //   double value = double.tryParse(text) ?? 0;
  //   PdfColor color = PdfColors.black;

  //   if (value > 0) {
  //     color = PdfColors.red;
  //   } else if (value < 0) {
  //     color = PdfColors.green;
  //   }

  //   return pdfLib.Container(
  //     padding: const pdfLib.EdgeInsets.all(6),
  //     child: pdfLib.Text(
  //       text,
  //       style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12, color: color),
  //       textAlign: pdfLib.TextAlign.center,
  //     ),
  //   );
  // }

  String _formatPdfNumber
  // (dynamic value) {
  //   if (value == null) return '0.00';
  //   if (value is num) return value.toStringAsFixed(2);
  //   if (value is String) {
  //     final parsed = double.tryParse(value);
  //     return parsed?.toStringAsFixed(2) ?? '0.00';
  //   }
  //   return '0.00';
  // }
  (dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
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

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    String customerId,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف', textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text(
                  'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Text(
                  '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                  style: TextStyle(color: Colors.red, fontSize: 16),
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
                await _deleteCustomer(customerId, context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteCustomer(String customerId, BuildContext context) async {
    // try {
    await FirebaseFirestore.instance
        .collection('ex_grace')
        .doc(customerId)
        .delete();

    // ScaffoldMessenger.of(context).showSnackBar(
    //   const SnackBar(
    //     content: Text('تم حذف العميل بنجاح'),
    //     duration: Duration(seconds: 2),
    //   ),
    // );
    // }
    // catch (e) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text('خطأ في حذف العميل: $e'),
    //       duration: Duration(seconds: 2),
    //     ),
    //   );
    // }
  }

  Future<String> _getLastPaymentDate(String customerId) async {
    try {
      QuerySnapshot payments =
          await FirebaseFirestore.instance
              .collection('ex_grace')
              .doc(customerId)
              .collection('payments')
              .orderBy('payment_date', descending: true)
              .limit(1)
              .get();

      if (payments.docs.isNotEmpty) {
        return payments.docs.first['payment_date'] ?? "لا يوجد";
      }
      return "لا يوجد";
    } catch (e) {
      return "خطأ في التحميل";
    }
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '---';
    final date = timestamp.toDate();
    return '${date.day}-${date.month}-${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'عملاء المهلة المنتهية',
          style: TextStyle(color: Colors.yellow, fontSize: 30),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: const BackButton(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection("ex_grace")
                .orderBy("timestamp", descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("لا توجد بيانات متاحة"));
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
                              0: FixedColumnWidth(50.0), // المسلسل
                              1: FlexColumnWidth(
                                1.5,
                              ), // اسم العميل (أوسع من البقية)
                              2: FixedColumnWidth(120.0), // مبلغ الكمبيالة
                              3: FixedColumnWidth(120.0), // إجمالي الربح
                              4: FixedColumnWidth(120.0), // إجمالي المدفوع
                              5: FixedColumnWidth(120.0), // إجمالي المتبقي
                              6: FixedColumnWidth(120.0), // إجمالي المستحق
                              7: FixedColumnWidth(100.0), // الخصم
                              8: FlexColumnWidth(1), // تاريخ التعديل
                              9: FixedColumnWidth(60.0), // حذف
                            },
                            children: [
                              TableRow(
                                decoration: BoxDecoration(
                                  color: Colors.blueGrey[100],
                                ),
                                children: [
                                  _buildHeaderCell("م"),
                                  _buildHeaderCell("اسم العميل"),
                                  _buildHeaderCell("مبلغ الكمبيالة"),
                                  _buildHeaderCell("إجمالي الربح"),
                                  _buildHeaderCell("إجمالي المدفوع"),
                                  _buildHeaderCell("إجمالي المتبقي"),
                                  _buildHeaderCell("إجمالي المستحق"),
                                  _buildHeaderCell("إجمالي الخصم"),
                                  _buildHeaderCell("تاريخ  تعديل"),
                                  _buildHeaderCell("حذف"),
                                ],
                              ),
                              ...documents.map((doc) {
                                Map<String, dynamic> data =
                                    doc.data() as Map<String, dynamic>;
                                return TableRow(
                                  children: [
                                    _buildDataCell(
                                      (documents.indexOf(doc) + 1).toString(),
                                    ),
                                    _buildClickableNameCell(
                                      data["customer_name"] ?? "غير متوفر",
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    ExpiredGraceCustomersDetails(
                                                      customerId: doc.id,
                                                    ),
                                          ),
                                        );
                                      },
                                    ),
                                    _buildDataCell(
                                      formatNumber(data["net_promissory_note"]),
                                    ),
                                    _buildDataCell(
                                      formatNumber(data["total_profit"]),
                                    ),
                                    _buildDataCell(
                                      formatNumber(data["total_paid"]),
                                    ),
                                    _buildDataCell(
                                      formatNumber(data["total_remaining"]),
                                    ),
                                    _buildDueCell(
                                      formatNumber(data["total_due"]),
                                    ),
                                    _buildDataCell(
                                      formatNumber(data["discount"]),
                                    ),
                                    // FutureBuilder<String>(
                                    //   future: _getLastPaymentDate(doc.id),
                                    //   builder: (context, snapshot) {
                                    //     if (snapshot.connectionState ==
                                    //         ConnectionState.waiting) {
                                    //       return _buildDataCell("...");
                                    //     }
                                    //     return _buildDataCell(
                                    //       snapshot.data ?? "لا يوجد",
                                    //     );
                                    //   },
                                    // ),
                                    _buildDataCell(
                                      data["last_update"],
                                    ), // سيتم التعامل مع جميع الأنواع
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

      floatingActionButton: FloatingActionButton(
        onPressed:
            _isGeneratingPdf
                ? null
                : () async {
                  final query =
                      await FirebaseFirestore.instance
                          .collection('ex_grace')
                          .get();
                  await generateCustomersPDF(query.docs);
                },
        child: const Icon(Icons.picture_as_pdf),
        backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
        tooltip: 'إنشاء PDF لجميع العملاء',
      ),
    );
  }

  // TableCell _buildHeaderCell(String text) {
  //   return TableCell(
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: Text(
  //         text,
  //         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //       ),
  //     ),
  //   );
  // }

  // TableCell _buildDataCell(String text) {
  //   return TableCell(
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: Center(child: Text(text, style: const TextStyle(fontSize: 16))),
  //     ),
  //   );
  // }

  // TableCell _buildClickableNameCell(
  //   String text, {
  //   required VoidCallback onTap,
  // }) {
  //   return TableCell(
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: GestureDetector(
  //         onTap: onTap,
  //         child: Center(
  //           child: Text(
  //             text,
  //             style: const TextStyle(
  //               fontSize: 16,
  //               fontWeight: FontWeight.bold,
  //               color: Colors.blue,
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // TableCell _buildDueCell(String text) {
  //   return TableCell(
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: Center(
  //         child: Text(
  //           text,
  //           style: const TextStyle(fontSize: 16, color: Colors.red),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // TableCell _buildDeleteCell(String customerId, BuildContext context) {
  //   return TableCell(
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: Center(
  //         child: IconButton(
  //           icon: const Icon(Icons.delete, color: Colors.red, size: 28),
  //           onPressed: () => _showDeleteConfirmationDialog(context, customerId),
  //         ),
  //       ),
  //     ),
  //   );
  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(dynamic value) {
    String text;

    if (value == null) {
      text = "---";
    } else if (value is Timestamp) {
      text = _formatTimestamp(value);
    } else if (value is String) {
      text = value;
    } else {
      text = value.toString();
    }

    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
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
        padding: const EdgeInsets.all(1),
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDueCell(String text) {
    // تحويل النص إلى رقم
    double value = double.tryParse(text.replaceAll(',', '')) ?? 0;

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
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDeleteCell(String customerId, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 25),
            onPressed: () => _showDeleteConfirmationDialog(context, customerId),
          ),
        ),
      ),
    );
  }

  // String formatNumber(dynamic value) {
  //   if (value is num) {
  //     return value.toStringAsFixed(2);
  //   } else if (value is String) {
  //     double? parsedValue = double.tryParse(value);
  //     return parsedValue != null ? parsedValue.toStringAsFixed(2) : "0.00";
  //   }
  //   return "0.00";
  // }
}
