import 'package:su_hesapey25/screens.dart/period_installment_cell.dart';
// // import 'dart:io';

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:file_picker/file_picker.dart';
// // import 'package:flutter/foundation.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pdfLib;
// // import 'package:printing/printing.dart';
// // import 'package:su_hesapey25/screens.dart/ExpiredInstallmentDetailsScreen.dart';

// // class Expiredinstallmentscustomersscreen extends StatefulWidget {
// //   const Expiredinstallmentscustomersscreen({super.key});

// //   @override
// //   State<Expiredinstallmentscustomersscreen> createState() =>
// //       _InstallmentCustomersScreenState();
// // }

// // class _InstallmentCustomersScreenState
// //     extends State<Expiredinstallmentscustomersscreen> {
// //   pdfLib.Font? _arabicFont;
// //   bool _isGeneratingPdf = false; // متغير حالة التحميل

// //   @override
// //   void initState() {
// //     super.initState();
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

// //   Future<void> _showDeleteConfirmationDialog(
// //     BuildContext context,
// //     String customerId,
// //   ) async {
// //     return showDialog<void>(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (BuildContext context) {
// //         return AlertDialog(
// //           title: const Text(
// //             'تأكيد الحذف',
// //             textAlign: TextAlign.center,
// //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //           ),
// //           content: SingleChildScrollView(
// //             child: ListBody(
// //               children: const <Widget>[
// //                 Text(
// //                   'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
// //                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                   textAlign: TextAlign.center,
// //                 ),
// //                 SizedBox(height: 20),
// //                 Text(
// //                   '⚠️ هذا الإجراء لا يمكن التراجع عنه',
// //                   style: TextStyle(
// //                     color: Colors.red,
// //                     fontSize: 18,
// //                     fontWeight: FontWeight.bold,
// //                   ),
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
// //           .collection('ex_installments')
// //           .doc(customerId)
// //           .delete();

// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('تم حذف العميل بنجاح'),
// //           duration: Duration(seconds: 1),
// //         ),
// //       );
// //     } catch (e) {}
// //   }

// //   Future<String> _getLastPaymentDate(String customerId) async {
// //     try {
// //       QuerySnapshot payments =
// //           await FirebaseFirestore.instance
// //               .collection('ex_installments')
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

// //   // 😁😁😁
// //   Future<void> savePdfWithPicker(Uint8List pdfData) async {
// //     final result = await FilePicker.platform.saveFile(
// //       dialogTitle: 'اختر مكان الحفظ',
// //       fileName: 'كشف عملاء الاقساط المنتهية.pdf',
// //       type: FileType.custom,
// //       allowedExtensions: ['pdf'],
// //     );

// //     if (result != null) {
// //       final file = File(result);
// //       await file.writeAsBytes(pdfData);
// //     }
// //   }

// //   Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
// //     if (_arabicFont == null) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );

// //       // 1. ترتيب العملاء حسب timestamp (الأقدم أولاً)
// //       customers.sort((a, b) {
// //         final aTimestamp =
// //             (a.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
// //         final bTimestamp =
// //             (b.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
// //         return aTimestamp.compareTo(bTimestamp);
// //       });

// //       // 2. جلب بيانات الدفعات لكل عميل قبل إرسالها إلى isolate
// //       final customersWithPayments = await Future.wait(
// //         customers.map((doc) async {
// //           final paymentsSnapshot =
// //               await FirebaseFirestore.instance
// //                   .collection('ex_installments')
// //                   .doc(doc.id)
// //                   .collection('payments')
// //                   .orderBy('month_number')
// //                   .get();

// //           return {
// //             'id': doc.id,
// //             'data': doc.data() as Map<String, dynamic>,
// //             'payments': paymentsSnapshot.docs.map((d) => d.data()).toList(),
// //           };
// //         }),
// //       );

// //       final pdfData = await compute(_generatePdfInBackground, {
// //         'customers': customersWithPayments,
// //         'fontData': fontData.buffer.asUint8List(),
// //       });

// //       // final directory = await getApplicationDocumentsDirectory();
// //       // final timestamp = DateTime.now().millisecondsSinceEpoch;
// //       // final file = File('${directory.path}/كشف_حساب_العملاء_$timestamp.pdf');
// //       // await file.writeAsBytes(pdfData);
// //       await savePdfWithPicker(pdfData);
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
// //     } finally {
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   static Future<Uint8List> _generatePdfInBackground(
// //     Map<String, dynamic> params,
// //   ) {
// //     try {
// //       final fontData = Uint8List.fromList(params['fontData']);
// //       final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());
// //       final customers = params['customers'] as List;

// //       final pdf = pdfLib.Document();

// //       for (var customer in customers) {
// //         final customerData = customer['data'] as Map<String, dynamic>;
// //         final payments = customer['payments'] as List<Map<String, dynamic>>;

// //         pdf.addPage(
// //           pdfLib.MultiPage(
// //             pageFormat: PdfPageFormat.a4,
// //             theme: pdfLib.ThemeData.withFont(base: arabicFont),
// //             build:
// //                 (context) => [
// //                   _buildPdfHeader(customerData, arabicFont),
// //                   pdfLib.SizedBox(height: 20),
// //                   _buildCustomerDataTable(customerData, arabicFont),
// //                   pdfLib.SizedBox(height: 30),
// //                   _buildPdfPaymentsTable(payments, arabicFont),
// //                 ],
// //           ),
// //         );
// //       }

// //       return pdf.save();
// //     } catch (e) {
// //       throw Exception('Failed to generate PDF: $e');
// //     }
// //   }

// //   static List<Map<String, dynamic>> _getPaymentsData(
// //     Map<String, dynamic> customerData,
// //   ) {
// //     // دالة مساعدة لتحضير بيانات الدفعات
// //     return [];
// //   }

// //   static pdfLib.Widget _buildPdfHeader(
// //     Map<String, dynamic> data,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             'كشف حساب عميل الأقساط المنتهية',
// //             style: pdfLib.TextStyle(
// //               fontSize: 35,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 10),
// //           pdfLib.Text(
// //             data['customer_name'] ?? 'غير معروف',
// //             style: pdfLib.TextStyle(
// //               fontSize: 22,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: arabicFont,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildCustomerDataTable(
// //     Map<String, dynamic> data,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     List<Map<String, dynamic>> cars = [];
// //     if (data['cars'] != null && data['cars'] is List) {
// //       cars = List<Map<String, dynamic>>.from(data['cars']);
// //     } else {
// //       cars.add({
// //         'type': data['car_type'] ?? '-',
// //         'model': data['model'] ?? '-',
// //         'specifications': data['specifications'] ?? '-',
// //         'owner': data['owner'] ?? '-',
// //         'quantity': data['quantity'] ?? 0,
// //         'price': data['car_price'] ?? 0.0,
// //         'total': data['total_amount'] ?? 0.0,
// //       });
// //     }

// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         children: [
// //           pdfLib.Text(
// //             "جدول السيارات",
// //             style: pdfLib.TextStyle(
// //               fontSize: 18,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 10),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(1),
// //               1: pdfLib.FlexColumnWidth(1),
// //               2: pdfLib.FlexColumnWidth(1.5),
// //               3: pdfLib.FlexColumnWidth(1),
// //               4: pdfLib.FlexColumnWidth(1),
// //               5: pdfLib.FlexColumnWidth(1),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
// //                 children: [
// //                   _buildPdfHeaderCell('نوع السيارة', arabicFont),
// //                   _buildPdfHeaderCell('الموديل', arabicFont),
// //                   _buildPdfHeaderCell('المواصفات', arabicFont),
// //                   _buildPdfHeaderCell('المالك', arabicFont),
// //                   _buildPdfHeaderCell('العدد', arabicFont),
// //                   _buildPdfHeaderCell('السعر', arabicFont),
// //                 ],
// //               ),
// //               ...cars
// //                   .map(
// //                     (car) => pdfLib.TableRow(
// //                       children: [
// //                         _buildPdfDataCell(
// //                           car['type']?.toString() ?? '-',
// //                           arabicFont,
// //                         ),
// //                         _buildPdfDataCell(
// //                           car['model']?.toString() ?? '-',
// //                           arabicFont,
// //                         ),
// //                         _buildPdfDataCell(
// //                           car['specifications']?.toString() ?? '-',
// //                           arabicFont,
// //                         ),
// //                         _buildPdfDataCell(
// //                           car['owner']?.toString() ?? '-',
// //                           arabicFont,
// //                         ),
// //                         _buildPdfDataCell(
// //                           car['quantity']?.toString() ?? '0',
// //                           arabicFont,
// //                         ),
// //                         _buildPdfDataCell(
// //                           _formatPdfNumber(car['price'] ?? 0),
// //                           arabicFont,
// //                         ),
// //                       ],
// //                     ),
// //                   )
// //                   .toList(),
// //             ],
// //           ),
// //           pdfLib.SizedBox(height: 20),
// //           pdfLib.Text(
// //             "جدول البيانات الأساسية",
// //             style: pdfLib.TextStyle(
// //               fontSize: 18,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: arabicFont,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 10),
// //           pdfLib.Table(
// //             border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
// //             columnWidths: {
// //               0: pdfLib.FlexColumnWidth(1.5),
// //               1: pdfLib.FlexColumnWidth(1.5),
// //               2: pdfLib.FlexColumnWidth(1.5),
// //               3: pdfLib.FlexColumnWidth(1.5),
// //               4: pdfLib.FlexColumnWidth(1.5),
// //             },
// //             children: [
// //               pdfLib.TableRow(
// //                 children: [
// //                   _buildDataTableCell(
// //                     'إجمالي المبلغ',
// //                     _formatPdfNumber(data['total_amount']),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'رقم الكمبيالة',
// //                     data['promissory_note_number'] ?? '-',
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'تاريخ الكمبيالة',
// //                     data['promissory_note_date'] ?? '-',
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'تاريخ الاستحقاق',
// //                     data['due_date'] ?? '-',
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'مبلغ الكمبيالة',
// //                     _formatPdfNumber(data['promissory_note_amount']),
// //                     arabicFont,
// //                   ),
// //                 ],
// //               ),
// //               pdfLib.TableRow(
// //                 children: [
// //                   _buildDataTableCell(
// //                     'المقدم',
// //                     _formatPdfNumber(data['advance_payment'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'الخصم',
// //                     _formatPdfNumber(data['discount'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'صافي الكمبيالة',
// //                     _formatPdfNumber(data['net_promissory_note'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'القسط الشهري',
// //                     _formatPdfNumber(data['monthly_installment'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'المدة بالشهر',
// //                     _formatPdfNumber(data['duration_months'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                 ],
// //               ),
// //               pdfLib.TableRow(
// //                 children: [
// //                   _buildDataTableCell(
// //                     'المدة بالسنوات',
// //                     _formatPdfNumber(data['duration_years'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'إجمالي المدفوع',
// //                     _formatPdfNumber(data['total_paid'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'إجمالي المتبقي',
// //                     _formatPdfNumber(data['total_remaining'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'إجمالي المستحق',
// //                     _formatPdfNumber(data['total_due'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'الربح الشهري',
// //                     _formatPdfNumber(data['monthly_profit'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                 ],
// //               ),
// //               pdfLib.TableRow(
// //                 children: [
// //                   _buildDataTableCell(
// //                     'الربح السنوي',
// //                     _formatPdfNumber(data['annual_profit'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'النسبة المئوية',
// //                     _formatPdfNumber(data['percentage'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'إجمالي الربح',
// //                     _formatPdfNumber(data['total_profit'] ?? 0),
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell(
// //                     'الملاحظات',
// //                     data['notes'] ?? '-',
// //                     arabicFont,
// //                   ),
// //                   _buildDataTableCell('', '', arabicFont),
// //                 ],
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildDataTableCell(
// //     String label,
// //     String value,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       decoration: pdfLib.BoxDecoration(
// //         border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
// //       ),
// //       child: pdfLib.Column(
// //         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //         children: [
// //           pdfLib.Text(
// //             label,
// //             style: pdfLib.TextStyle(
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: arabicFont,
// //               fontSize: 10,
// //             ),
// //           ),
// //           pdfLib.SizedBox(height: 4),
// //           pdfLib.Text(
// //             value,
// //             style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildPdfPaymentsTable(
// //     List<Map<String, dynamic>> payments,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(0.8),
// //           1: pdfLib.FlexColumnWidth(1.2),
// //           2: pdfLib.FlexColumnWidth(1.2),
// //           3: pdfLib.FlexColumnWidth(1.2),
// //           4: pdfLib.FlexColumnWidth(1.5),
// //           5: pdfLib.FlexColumnWidth(1.2),
// //           6: pdfLib.FlexColumnWidth(1.2),
// //           7: pdfLib.FlexColumnWidth(1.2),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
// //             children: [
// //               _buildPdfHeaderCell('م', arabicFont),
// //               _buildPdfHeaderCell('الشهر', arabicFont),
// //               _buildPdfHeaderCell('مبلغ القسط', arabicFont),
// //               _buildPdfHeaderCell('السداد', arabicFont),
// //               _buildPdfHeaderCell('تاريخ السداد', arabicFont),
// //               _buildPdfHeaderCell('المدفوع', arabicFont),
// //               _buildPdfHeaderCell('المتبقي', arabicFont),
// //               _buildPdfHeaderCell('المستحق', arabicFont),
// //             ],
// //           ),
// //           ...payments.map((payment) {
// //             bool hasPayment = payment['payment_amount'] != null;
// //             String paymentText =
// //                 hasPayment
// //                     ? _formatPdfNumber(payment['payment_amount'])
// //                     : 'غير مسدد';
// //             String paidText =
// //                 hasPayment
// //                     ? _formatPdfNumber(payment['amount_paid'] ?? 0)
// //                     : '-';
// //             String remainingText =
// //                 hasPayment
// //                     ? _formatPdfNumber(payment['remaining_amount'] ?? 0)
// //                     : '-';
// //             String dueText =
// //                 hasPayment ? _formatPdfNumber(payment['due_amount'] ?? 0) : '-';

// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(
// //                   (payments.indexOf(payment) + 1).toString(),
// //                   arabicFont,
// //                 ),
// //                 _buildPdfDataCell(payment['month_name'] ?? '-', arabicFont),
// //                 _buildPdfDataCell(
// //                   _formatPdfNumber(payment['installment_amount']),
// //                   arabicFont,
// //                 ),
// //                 _buildPdfDataCell(paymentText, arabicFont),
// //                 _buildPdfDataCell(
// //                   payment['payment_date']?.toString() ?? '-',
// //                   arabicFont,
// //                 ),
// //                 _buildPdfDataCell(paidText, arabicFont),
// //                 _buildPdfDataCell(remainingText, arabicFont),
// //                 _buildPdfStatusCell(
// //                   dueText,
// //                   arabicFont,
// //                   hasPayment: hasPayment,
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildPdfStatusCell(
// //     String text,
// //     pdfLib.Font arabicFont, {
// //     bool hasPayment = false,
// //   }) {
// //     if (!hasPayment) {
// //       return _buildPdfDataCell('-', arabicFont);
// //     }

// //     double value = double.tryParse(text) ?? 0;
// //     PdfColor color = PdfColors.black;

// //     if (value > 0) {
// //       color = PdfColors.red;
// //     } else if (value < 0) {
// //       color = PdfColors.green;
// //     }

// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(font: arabicFont, fontSize: 12, color: color),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildPdfHeaderCell(
// //     String text,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(8),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           font: arabicFont,
// //           fontSize: 14,
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildPdfDataCell(String text, pdfLib.Font arabicFont) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(6),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(font: arabicFont, fontSize: 12),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   static String _formatPdfNumber(dynamic value) {
// //     try {
// //       final number =
// //           value is num ? value : double.tryParse(value.toString()) ?? 0;
// //       return NumberFormat.decimalPattern('ar').format(number);
// //     } catch (e) {
// //       return '0';
// //     }
// //   }

// //   String formatNumber(dynamic value) {
// //     try {
// //       final number =
// //           value is num ? value : double.tryParse(value.toString()) ?? 0;
// //       return NumberFormat.decimalPattern('ar').format(number);
// //     } catch (e) {
// //       return '0';
// //     }
// //   }

// //   String _formatTimestamp(Timestamp? timestamp) {
// //     if (timestamp == null) return '---';
// //     final date = timestamp.toDate();
// //     return '${date.day}-${date.month}-${date.year}';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         centerTitle: true,
// //         title: const Text(
// //           'عملاء الأقساط المنتهية',
// //           style: TextStyle(
// //             fontSize: 30,
// //             color: Colors.yellow,
// //             fontFamily: 'Amiri',
// //           ),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //       ),
// //       body: Stack(
// //         children: [
// //           StreamBuilder<QuerySnapshot>(
// //             stream:
// //                 FirebaseFirestore.instance
// //                     .collection("ex_installments")
// //                     .orderBy("timestamp", descending: false)
// //                     .snapshots(),
// //             builder: (context, snapshot) {
// //               if (snapshot.connectionState == ConnectionState.waiting) {
// //                 return const Center(child: CircularProgressIndicator());
// //               }

// //               if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// //                 return const Center(child: Text("لا توجد بيانات متاحة"));
// //               }

// //               List<DocumentSnapshot> documents = snapshot.data!.docs;

// //               return Column(
// //                 crossAxisAlignment: CrossAxisAlignment.center,
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 children: [
// //                   Expanded(
// //                     child: Column(
// //                       children: [
// //                         // Header ثابت (بدون تغيير في الشكل)
// //                         Table(
// //                           border: TableBorder.all(
// //                             color: Colors.black,
// //                             width: 1,
// //                           ),
// //                           columnWidths: {
// //                             0: FixedColumnWidth(50.0),
// //                             1: FlexColumnWidth(2.0),
// //                             2: FixedColumnWidth(80.0),
// //                             3: FixedColumnWidth(70.0),
// //                             4: FixedColumnWidth(85.0),
// //                             5: FixedColumnWidth(100.0),
// //                             6: FixedColumnWidth(80.0),
// //                             7: FixedColumnWidth(90.0),
// //                             8: FixedColumnWidth(80.0),
// //                             9: FixedColumnWidth(80.0),
// //                             10: FixedColumnWidth(50.0),
// //                           },
// //                           children: [
// //                             TableRow(
// //                               decoration: BoxDecoration(
// //                                 color: Colors.blueGrey[100],
// //                               ),
// //                               children: [
// //                                 _buildHeaderCell("م"),
// //                                 _buildHeaderCell("اسم العميل"),
// //                                 _buildHeaderCell("مبلغ الكمبيالة"),
// //                                 _buildHeaderCell("القسط"),
// //                                 _buildHeaderCell("إجمالي الربح"),
// //                                 _buildHeaderCell("إجمالي المدفوع"),
// //                                 _buildHeaderCell("إجمالي المتبقي"),
// //                                 _buildHeaderCell("إجمالي المستحق"),
// //                                 _buildHeaderCell("إجمالي الخصم"),
// //                                 _buildHeaderCell(" آخر تعديل"),
// //                                 _buildHeaderCell("حذف"),
// //                               ],
// //                             ),
// //                           ],
// //                         ),

// //                         // Data مع إمكانية scroll
// //                         Expanded(
// //                           child: SingleChildScrollView(
// //                             child: Table(
// //                               border: TableBorder.all(
// //                                 color: Colors.black,
// //                                 width: 1,
// //                               ),
// //                               columnWidths: {
// //                                 0: FixedColumnWidth(50.0),
// //                                 1: FlexColumnWidth(2.0),
// //                                 2: FixedColumnWidth(80.0),
// //                                 3: FixedColumnWidth(70.0),
// //                                 4: FixedColumnWidth(85.0),
// //                                 5: FixedColumnWidth(100.0),
// //                                 6: FixedColumnWidth(80.0),
// //                                 7: FixedColumnWidth(90.0),
// //                                 8: FixedColumnWidth(80.0),
// //                                 9: FixedColumnWidth(80.0),
// //                                 10: FixedColumnWidth(50.0),
// //                               },
// //                               children:
// //                                   documents.map((doc) {
// //                                     Map<String, dynamic> data =
// //                                         doc.data() as Map<String, dynamic>;
// //                                     return TableRow(
// //                                       children: [
// //                                         _buildDataCell(
// //                                           (documents.indexOf(doc) + 1)
// //                                               .toString(),
// //                                         ),
// //                                         _buildClickableNameCell(
// //                                           data["customer_name"] ?? "غير متوفر",
// //                                           onTap: () {
// //                                             Navigator.push(
// //                                               context,
// //                                               MaterialPageRoute(
// //                                                 builder:
// //                                                     (context) =>
// //                                                         Expiredinstallmentdetailsscreen(
// //                                                           customerId: doc.id,
// //                                                         ),
// //                                               ),
// //                                             );
// //                                           },
// //                                         ),
// //                                         _buildDataCell(
// //                                           formatNumber(
// //                                             data["net_promissory_note"],
// //                                           ),
// //                                         ),
// //                                         _buildDataCell(
// //                                           formatNumber(
// //                                             data["monthly_installment"],
// //                                           ),
// //                                         ),
// //                                         _buildDataCell(
// //                                           formatNumber(data["total_profit"]),
// //                                         ),
// //                                         _buildDataCell(
// //                                           formatNumber(data["total_paid"]),
// //                                         ),
// //                                         _buildDataCell(
// //                                           formatNumber(data["total_remaining"]),
// //                                         ),
// //                                         _buildDueCell(
// //                                           formatNumber(data["total_due"]),
// //                                         ),
// //                                         _buildDataCell(
// //                                           formatNumber(data["discount"]),
// //                                         ),
// //                                         _buildDataCell(
// //                                           data["last_update"] ?? "---",
// //                                         ),
// //                                         _buildDeleteCell(doc.id, context),
// //                                       ],
// //                                     );
// //                                   }).toList(),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               );
// //             },
// //           ),
// //           // مؤشر التحميل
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

// //       floatingActionButton: Column(
// //         mainAxisAlignment: MainAxisAlignment.end,
// //         children: [
// //           Padding(
// //             padding: const EdgeInsets.only(top: 6.0, bottom: 6),
// //             child: FloatingActionButton(
// //               heroTag: 'pdf1',
// //               mini: true,
// //               onPressed:
// //                   _isGeneratingPdf
// //                       ? null
// //                       : () async {
// //                         final query =
// //                             await FirebaseFirestore.instance
// //                                 .collection('installments')
// //                                 .get();
// //                         await generateCustomersPDF(query.docs);
// //                       },
// //               child: const Icon(Icons.picture_as_pdf),
// //               backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
// //               tooltip: 'إنشاء PDF تفصيلي للعملاء',
// //             ),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.only(top: 6.0, bottom: 6),
// //             child: FloatingActionButton(
// //               heroTag: 'pdf2',
// //               mini: true,
// //               onPressed:
// //                   _isGeneratingPdf
// //                       ? null
// //                       : () async {
// //                         final query =
// //                             await FirebaseFirestore.instance
// //                                 .collection('ex_installments')
// //                                 .get();
// //                         await generateTablePDF(query.docs);
// //                       },
// //               child: const Icon(Icons.table_chart),
// //               backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
// //               tooltip: 'إنشاء PDF للجدول الحالي',
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   TableCell _buildHeaderCell(String text) {
// //     return TableCell(
// //       child: Center(
// //         child: Padding(
// //           padding: const EdgeInsets.all(4),
// //           child: Text(
// //             text,
// //             style: const TextStyle(
// //               color: Colors.black,
// //               fontSize: 15,
// //               fontFamily: 'Amiri',
// //               // fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDataCell(dynamic value) {
// //     String text;

// //     if (value == null) {
// //       text = "---";
// //     } else if (value is Timestamp) {
// //       text = _formatTimestamp(value);
// //     } else if (value is String) {
// //       text = value;
// //     } else {
// //       text = value.toString();
// //     }

// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.only(right: 8),
// //         child: Center(
// //           child: Text(
// //             text,
// //             style: const TextStyle(
// //               color: Colors.black,
// //               fontSize: 14,
// //               // fontFamily: 'Amiri',
// //               // fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildClickableNameCell(
// //     String text, {
// //     required VoidCallback onTap,
// //   }) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.all(8),
// //         child: GestureDetector(
// //           onTap: onTap,
// //           child: Center(
// //             child: Text(
// //               text,
// //               style: const TextStyle(
// //                 fontSize: 14,
// //                 // fontWeight: FontWeight.bold,
// //                 color: Colors.blue,
// //                 fontFamily: 'Amiri',
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDueCell(String text) {
// //     // تنظيف النص من أي رموز غير رقمية باستثناء النقطة وعلامة السالب
// //     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');

// //     // تحويل النص إلى رقم
// //     double value = double.tryParse(cleanedText) ?? 0;

// //     // تحديد اللون بناءً على القيمة
// //     Color textColor;
// //     if (value > 0) {
// //       textColor = Colors.red;
// //     } else if (value < 0) {
// //       textColor = Colors.green;
// //     } else {
// //       textColor = Colors.black;
// //     }

// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.only(top: 8),
// //         child: Center(
// //           child: Text(
// //             text, // نستخدم النص الأصلي للعرض
// //             style: TextStyle(
// //               // fontWeight: FontWeight.bold,
// //               fontSize: 14,
// //               color: textColor,
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   TableCell _buildDeleteCell(String customerId, BuildContext context) {
// //     return TableCell(
// //       child: Padding(
// //         padding: const EdgeInsets.only(top: 8),
// //         child: Center(
// //           child: IconButton(
// //             icon: const Icon(Icons.delete, color: Colors.red, size: 14),
// //             onPressed: () => _showDeleteConfirmationDialog(context, customerId),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Future<void> generateTablePDF(List<DocumentSnapshot> customers) async {
// //     if (_arabicFont == null) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
// //       return;
// //     }

// //     setState(() => _isGeneratingPdf = true);

// //     try {
// //       final fontData = await rootBundle.load(
// //         'assets/fonts/Amiri/Amiri-Regular.ttf',
// //       );

// //       final pdfData = await compute(_generateTablePdfInBackground, {
// //         'customers': customers,
// //         'fontData': fontData.buffer.asUint8List(),
// //       });

// //       await savetablePdfWithPicker(pdfData);
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
// //     } finally {
// //       setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   static Future<Uint8List> _generateTablePdfInBackground(
// //     Map<String, dynamic> params,
// //   ) {
// //     try {
// //       final fontData = Uint8List.fromList(params['fontData']);
// //       final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());
// //       var customers = params['customers'] as List<DocumentSnapshot>;

// //       // ترتيب العملاء من الأقدم إلى الأحدث حسب timestamp
// //       customers.sort((a, b) {
// //         final aTimestamp =
// //             (a.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
// //         final bTimestamp =
// //             (b.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
// //         return aTimestamp.compareTo(bTimestamp);
// //       });

// //       final pdf = pdfLib.Document();
// //       final totalPages = (customers.length / 10).ceil();
// //       int currentRow = 0;

// //       // صفحة الملخص الأولى
// //       pdf.addPage(
// //         pdfLib.Page(
// //           pageFormat: PdfPageFormat.a4.landscape,
// //           build: (context) {
// //             return pdfLib.Directionality(
// //               textDirection: pdfLib.TextDirection.rtl,
// //               child: pdfLib.Center(
// //                 child: pdfLib.Column(
// //                   mainAxisAlignment: pdfLib.MainAxisAlignment.center,
// //                   crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
// //                   children: [
// //                     pdfLib.Text(
// //                       'ملخص عملاء الأقساط المنتهية',
// //                       style: pdfLib.TextStyle(
// //                         fontSize: 28,
// //                         fontWeight: pdfLib.FontWeight.bold,
// //                         font: arabicFont,
// //                       ),
// //                     ),
// //                     pdfLib.SizedBox(height: 20),
// //                     pdfLib.Text(
// //                       'تاريخ الإصدار: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
// //                       style: pdfLib.TextStyle(fontSize: 18, font: arabicFont),
// //                     ),
// //                     pdfLib.SizedBox(height: 30),
// //                     _buildSummaryContent(customers, arabicFont),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           },
// //         ),
// //       );

// //       // صفحات الجدول الرئيسي
// //       while (currentRow < customers.length) {
// //         final end =
// //             (currentRow + 10 < customers.length)
// //                 ? currentRow + 10
// //                 : customers.length;
// //         final group = customers.sublist(currentRow, end);
// //         final pageNumber = (currentRow ~/ 10) + 1;

// //         pdf.addPage(
// //           pdfLib.MultiPage(
// //             pageFormat: PdfPageFormat.a4.landscape,
// //             theme: pdfLib.ThemeData.withFont(base: arabicFont),
// //             build:
// //                 (context) => [
// //                   _buildTablePdfHeader(
// //                     arabicFont,
// //                     currentPage: pageNumber,
// //                     totalPages: totalPages,
// //                   ),
// //                   pdfLib.SizedBox(height: 10),
// //                   _buildTablePdfContent(group, currentRow, arabicFont),
// //                 ],
// //           ),
// //         );

// //         currentRow = end;
// //       }

// //       return pdf.save();
// //     } catch (e) {
// //       throw Exception('Failed to generate PDF: $e');
// //     }
// //   }

// //   static pdfLib.Widget _buildSummaryContent(
// //     List<DocumentSnapshot> customers,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     // حساب الإجماليات
// //     double totalPromissory = 0;
// //     double totalPaid = 0;
// //     double totalRemaining = 0;
// //     double totalDue = 0;

// //     for (final doc in customers) {
// //       final data = doc.data() as Map<String, dynamic>;
// //       totalPromissory += (data['net_promissory_note'] as num).toDouble();
// //       totalPaid += (data['total_paid'] as num).toDouble();
// //       totalRemaining += (data['total_remaining'] as num).toDouble();
// //       totalDue += (data['total_due'] as num).toDouble();
// //     }

// //     return pdfLib.Container(
// //       width: double.infinity,
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
// //         columnWidths: {
// //           0: pdfLib.FlexColumnWidth(2),
// //           1: pdfLib.FlexColumnWidth(1),
// //           2: pdfLib.FlexColumnWidth(1),
// //           3: pdfLib.FlexColumnWidth(1),
// //           4: pdfLib.FlexColumnWidth(1),
// //         },
// //         children: [
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
// //             children: [
// //               _buildPdfHeaderCell('البند', arabicFont),
// //               _buildPdfHeaderCell('عدد العملاء', arabicFont),
// //               _buildPdfHeaderCell('إجمالي الكمبيالات', arabicFont),
// //               _buildPdfHeaderCell('إجمالي المدفوع', arabicFont),
// //               _buildPdfHeaderCell('إجمالي المتبقي', arabicFont),
// //             ],
// //           ),
// //           pdfLib.TableRow(
// //             children: [
// //               _buildPdfDataCell('إجمالي العملاء', arabicFont),
// //               _buildPdfDataCell(customers.length.toString(), arabicFont),
// //               _buildPdfDataCell(_formatPdfNumber(totalPromissory), arabicFont),
// //               _buildPdfDataCell(_formatPdfNumber(totalPaid), arabicFont),
// //               _buildPdfDataCell(_formatPdfNumber(totalRemaining), arabicFont),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildTablePdfHeader(
// //     pdfLib.Font arabicFont, {
// //     required int currentPage,
// //     required int totalPages,
// //   }) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Column(
// //         children: [
// //           pdfLib.Text(
// //             'كشف عملاء الأقساط المنتهية - التفاصيل',
// //             style: pdfLib.TextStyle(
// //               fontSize: 16,
// //               fontWeight: pdfLib.FontWeight.bold,
// //               font: arabicFont,
// //             ),
// //           ),
// //           pdfLib.Text(
// //             'الصفحة $currentPage من $totalPages',
// //             style: pdfLib.TextStyle(fontSize: 16, font: arabicFont),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildTablePdfContent(
// //     List<DocumentSnapshot> customers,
// //     int startIndex,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     return pdfLib.Directionality(
// //       textDirection: pdfLib.TextDirection.rtl,
// //       child: pdfLib.Table(
// //         border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
// //         columnWidths: {
// //           0: pdfLib.FixedColumnWidth(30),
// //           1: pdfLib.FlexColumnWidth(2),
// //           2: pdfLib.FixedColumnWidth(60),
// //           3: pdfLib.FixedColumnWidth(75),
// //           4: pdfLib.FixedColumnWidth(60),
// //           5: pdfLib.FixedColumnWidth(70),
// //           6: pdfLib.FixedColumnWidth(60),
// //           7: pdfLib.FixedColumnWidth(70),
// //           8: pdfLib.FixedColumnWidth(60),
// //           9: pdfLib.FixedColumnWidth(70),
// //         },
// //         children: [
// //           // Header Row
// //           pdfLib.TableRow(
// //             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
// //             children: [
// //               _buildtPdfHeaderCell('م', arabicFont),
// //               _buildtPdfHeaderCell('اسم العميل', arabicFont),
// //               _buildtPdfHeaderCell('مبلغ الكمبيالة', arabicFont),
// //               _buildtPdfHeaderCell('القسط', arabicFont),
// //               _buildtPdfHeaderCell('إجمالي الربح', arabicFont),
// //               _buildtPdfHeaderCell('إجمالي المدفوع', arabicFont),
// //               _buildtPdfHeaderCell('إجمالي المتبقي', arabicFont),
// //               _buildtPdfHeaderCell('إجمالي المستحق', arabicFont),
// //               _buildtPdfHeaderCell('إجمالي الخصم', arabicFont),
// //               _buildtPdfHeaderCell('آخر تعديل', arabicFont),
// //             ],
// //           ),
// //           // Data Rows
// //           ...customers.map((doc) {
// //             final data = doc.data() as Map<String, dynamic>;
// //             final dueAmount =
// //                 double.tryParse(data['total_due']?.toString() ?? '0') ?? 0;
// //             final dueColor =
// //                 dueAmount > 0
// //                     ? PdfColors.red
// //                     : dueAmount < 0
// //                     ? PdfColors.green
// //                     : PdfColors.black;

// //             // تنسيق تاريخ last_update
// //             String lastUpdate = '---';
// //             if (data['last_update'] != null) {
// //               if (data['last_update'] is Timestamp) {
// //                 final date = (data['last_update'] as Timestamp).toDate();
// //                 lastUpdate = '${date.day}/${date.month}/${date.year}';
// //               } else if (data['last_update'] is String) {
// //                 lastUpdate = data['last_update'];
// //               }
// //             }

// //             return pdfLib.TableRow(
// //               children: [
// //                 _buildPdfDataCell(
// //                   (startIndex + customers.indexOf(doc) + 1).toString(),
// //                   arabicFont,
// //                 ),
// //                 pdfLib.Container(
// //                   padding: const pdfLib.EdgeInsets.all(4),
// //                   child: pdfLib.Text(
// //                     data['customer_name'] ?? 'غير متوفر',
// //                     style: pdfLib.TextStyle(
// //                       font: arabicFont,
// //                       fontSize: 10,
// //                       color: PdfColors.blue,
// //                     ),
// //                     textAlign: pdfLib.TextAlign.center,
// //                   ),
// //                 ),
// //                 _buildtPdfDataCell(
// //                   _formatPdfNumber(data['net_promissory_note']),
// //                   arabicFont,
// //                 ),
// //                 _buildtPdfDataCell(
// //                   _formatPdfNumber(data['monthly_installment']),
// //                   arabicFont,
// //                 ),
// //                 _buildtPdfDataCell(
// //                   _formatPdfNumber(data['total_profit']),
// //                   arabicFont,
// //                 ),
// //                 _buildtPdfDataCell(
// //                   _formatPdfNumber(data['total_paid']),
// //                   arabicFont,
// //                 ),
// //                 _buildtPdfDataCell(
// //                   _formatPdfNumber(data['total_remaining']),
// //                   arabicFont,
// //                 ),
// //                 pdfLib.Container(
// //                   padding: const pdfLib.EdgeInsets.all(4),
// //                   child: pdfLib.Text(
// //                     _formatPdfNumber(data['total_due']),
// //                     style: pdfLib.TextStyle(
// //                       font: arabicFont,
// //                       fontSize: 10,
// //                       color: dueColor,
// //                     ),
// //                     textAlign: pdfLib.TextAlign.center,
// //                   ),
// //                 ),
// //                 _buildtPdfDataCell(
// //                   _formatPdfNumber(data['discount']),
// //                   arabicFont,
// //                 ),
// //                 _buildtPdfDataCell(lastUpdate, arabicFont),
// //               ],
// //             );
// //           }).toList(),
// //         ],
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildtPdfHeaderCell(
// //     String text,
// //     pdfLib.Font arabicFont,
// //   ) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(4),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           fontWeight: pdfLib.FontWeight.bold,
// //           font: arabicFont,
// //           fontSize: 10, // تم تعيين حجم الخط هنا مباشرة
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   static pdfLib.Widget _buildtPdfDataCell(String text, pdfLib.Font arabicFont) {
// //     return pdfLib.Container(
// //       padding: const pdfLib.EdgeInsets.all(4),
// //       child: pdfLib.Text(
// //         text,
// //         style: pdfLib.TextStyle(
// //           font: arabicFont,
// //           fontSize: 10, // تم تعيين حجم الخط هنا مباشرة
// //         ),
// //         textAlign: pdfLib.TextAlign.center,
// //       ),
// //     );
// //   }

// //   static String _formattPdfNumber(dynamic value) {
// //     try {
// //       final number =
// //           value is num ? value : double.tryParse(value.toString()) ?? 0;
// //       return NumberFormat.decimalPattern('ar').format(number);
// //     } catch (e) {
// //       return '0';
// //     }
// //   }

// //   Future<void> savetablePdfWithPicker(
// //     Uint8List pdfData, {
// //     String suffix = '',
// //   }) async {
// //     final result = await FilePicker.platform.saveFile(
// //       dialogTitle: 'اختر مكان الحفظ',
// //       fileName: 'ملخص عملاء الاقساط المنتهية$suffix.pdf',
// //       type: FileType.custom,
// //       allowedExtensions: ['pdf'],
// //     );

// //     if (result != null) {
// //       final file = File(result);
// //       await file.writeAsBytes(pdfData);
// //     }
// //   }
// // }

// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:su_hesapey25/screens.dart/ExpiredInstallmentDetailsScreen.dart';

// class Expiredinstallmentscustomersscreen extends StatefulWidget {
//   const Expiredinstallmentscustomersscreen({super.key});

//   @override
//   State<Expiredinstallmentscustomersscreen> createState() =>
//       _InstallmentCustomersScreenState();
// }

// class _InstallmentCustomersScreenState
//     extends State<Expiredinstallmentscustomersscreen> {
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   // البحث
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _searchFocusNode = FocusNode();
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadArabicFont();
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _searchFocusNode.dispose();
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

//   Future<void> _showDeleteConfirmationDialog(
//     BuildContext context,
//     String customerId,
//   ) async {
//     return showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text(
//             'تأكيد الحذف',
//             textAlign: TextAlign.center,
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           content: const SingleChildScrollView(
//             child: ListBody(
//               children: <Widget>[
//                 Text(
//                   'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 20),
//                 Text(
//                   '⚠️ هذا الإجراء لا يمكن التراجع عنه',
//                   style: TextStyle(
//                     color: Colors.red,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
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
//           .collection('ex_installments')
//           .doc(customerId)
//           .delete();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('تم حذف العميل بنجاح'),
//           duration: Duration(seconds: 1),
//         ),
//       );
//     } catch (e) {}
//   }

//   Future<String> _getLastPaymentDate(String customerId) async {
//     try {
//       QuerySnapshot payments =
//           await FirebaseFirestore.instance
//               .collection('ex_installments')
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

//   // حفظ PDF
//   Future<void> savePdfWithPicker(Uint8List pdfData) async {
//     final result = await FilePicker.platform.saveFile(
//       dialogTitle: 'اختر مكان الحفظ',
//       fileName: 'كشف عملاء الاقساط المنتهية.pdf',
//       type: FileType.custom,
//       allowedExtensions: ['pdf'],
//     );
//     if (result != null) {
//       final file = File(result);
//       await file.writeAsBytes(pdfData);
//     }
//   }

//   Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }
//     setState(() => _isGeneratingPdf = true);
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );

//       // ترتيب العملاء حسب timestamp (الأقدم أولاً)
//       customers.sort((a, b) {
//         final aTimestamp =
//             (a.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
//         final bTimestamp =
//             (b.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
//         return aTimestamp.compareTo(bTimestamp);
//       });

//       // جلب الدفعات لكل عميل
//       final customersWithPayments = await Future.wait(
//         customers.map((doc) async {
//           final paymentsSnapshot =
//               await FirebaseFirestore.instance
//                   .collection('ex_installments')
//                   .doc(doc.id)
//                   .collection('payments')
//                   .orderBy('month_number')
//                   .get();
//           return {
//             'id': doc.id,
//             'data': doc.data() as Map<String, dynamic>,
//             'payments': paymentsSnapshot.docs.map((d) => d.data()).toList(),
//           };
//         }),
//       );

//       final pdfData = await compute(_generatePdfInBackground, {
//         'customers': customersWithPayments,
//         'fontData': fontData.buffer.asUint8List(),
//       });

//       await savePdfWithPicker(pdfData);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
//     } finally {
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   static Future<Uint8List> _generatePdfInBackground(
//     Map<String, dynamic> params,
//   ) {
//     try {
//       final fontData = Uint8List.fromList(params['fontData']);
//       final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());
//       final customers = params['customers'] as List;
//       final pdf = pdfLib.Document();

//       for (var customer in customers) {
//         final customerData = customer['data'] as Map<String, dynamic>;
//         final payments = customer['payments'] as List<Map<String, dynamic>>;

//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: arabicFont),
//             build:
//                 (context) => [
//                   _buildPdfHeader(customerData, arabicFont),
//                   pdfLib.SizedBox(height: 20),
//                   _buildCustomerDataTable(customerData, arabicFont),
//                   pdfLib.SizedBox(height: 30),
//                   _buildPdfPaymentsTable(payments, arabicFont),
//                 ],
//           ),
//         );
//       }

//       return pdf.save();
//     } catch (e) {
//       throw Exception('Failed to generate PDF: $e');
//     }
//   }

//   static List<Map<String, dynamic>> _getPaymentsData(
//     Map<String, dynamic> customerData,
//   ) {
//     return [];
//   }

//   static pdfLib.Widget _buildPdfHeader(
//     Map<String, dynamic> data,
//     pdfLib.Font arabicFont,
//   ) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//         mainAxisAlignment: pdfLib.MainAxisAlignment.center,
//         children: [
//           pdfLib.Text(
//             'كشف حساب عميل الأقساط المنتهية',
//             style: pdfLib.TextStyle(
//               fontSize: 35,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             data['customer_name'] ?? 'غير معروف',
//             style: pdfLib.TextStyle(
//               fontSize: 22,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: arabicFont,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildCustomerDataTable(
//     Map<String, dynamic> data,
//     pdfLib.Font arabicFont,
//   ) {
//     List<Map<String, dynamic>> cars = [];
//     if (data['cars'] != null && data['cars'] is List) {
//       cars = List<Map<String, dynamic>>.from(data['cars']);
//     } else {
//       cars.add({
//         'type': data['car_type'] ?? '-',
//         'model': data['model'] ?? '-',
//         'specifications': data['specifications'] ?? '-',
//         'owner': data['owner'] ?? '-',
//         'quantity': data['quantity'] ?? 0,
//         'price': data['car_price'] ?? 0.0,
//         'total': data['total_amount'] ?? 0.0,
//       });
//     }

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             "جدول السيارات",
//             style: pdfLib.TextStyle(
//               fontSize: 18,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1.5),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
//                 children: [
//                   _buildPdfHeaderCell('نوع السيارة', arabicFont),
//                   _buildPdfHeaderCell('الموديل', arabicFont),
//                   _buildPdfHeaderCell('المواصفات', arabicFont),
//                   _buildPdfHeaderCell('المالك', arabicFont),
//                   _buildPdfHeaderCell('العدد', arabicFont),
//                   _buildPdfHeaderCell('السعر', arabicFont),
//                 ],
//               ),
//               ...cars.map(
//                 (car) => pdfLib.TableRow(
//                   children: [
//                     _buildPdfDataCell(
//                       car['type']?.toString() ?? '-',
//                       arabicFont,
//                     ),
//                     _buildPdfDataCell(
//                       car['model']?.toString() ?? '-',
//                       arabicFont,
//                     ),
//                     _buildPdfDataCell(
//                       car['specifications']?.toString() ?? '-',
//                       arabicFont,
//                     ),
//                     _buildPdfDataCell(
//                       car['owner']?.toString() ?? '-',
//                       arabicFont,
//                     ),
//                     _buildPdfDataCell(
//                       car['quantity']?.toString() ?? '0',
//                       arabicFont,
//                     ),
//                     _buildPdfDataCell(
//                       _formatPdfNumber(car['price'] ?? 0),
//                       arabicFont,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Text(
//             "جدول البيانات الأساسية",
//             style: pdfLib.TextStyle(
//               fontSize: 18,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: arabicFont,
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
//                   _buildDataTableCell(
//                     'إجمالي المبلغ',
//                     _formatPdfNumber(data['total_amount']),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'رقم الكمبيالة',
//                     data['promissory_note_number'] ?? '-',
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'تاريخ الكمبيالة',
//                     data['promissory_note_date'] ?? '-',
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'تاريخ الاستحقاق',
//                     data['due_date'] ?? '-',
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'مبلغ الكمبيالة',
//                     _formatPdfNumber(data['promissory_note_amount']),
//                     arabicFont,
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'المقدم',
//                     _formatPdfNumber(data['advance_payment'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'الخصم',
//                     _formatPdfNumber(data['discount'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'صافي الكمبيالة',
//                     _formatPdfNumber(data['net_promissory_note'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'القسط الشهري',
//                     _formatPdfNumber(data['monthly_installment'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'المدة بالشهر',
//                     _formatPdfNumber(data['duration_months'] ?? 0),
//                     arabicFont,
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'المدة بالسنوات',
//                     _formatPdfNumber(data['duration_years'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي المدفوع',
//                     _formatPdfNumber(data['total_paid'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي المتبقي',
//                     _formatPdfNumber(data['total_remaining'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي المستحق',
//                     _formatPdfNumber(data['total_due'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'الربح الشهري',
//                     _formatPdfNumber(data['monthly_profit'] ?? 0),
//                     arabicFont,
//                   ),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildDataTableCell(
//                     'الربح السنوي',
//                     _formatPdfNumber(data['annual_profit'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'النسبة المئوية',
//                     _formatPdfNumber(data['percentage'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'إجمالي الربح',
//                     _formatPdfNumber(data['total_profit'] ?? 0),
//                     arabicFont,
//                   ),
//                   _buildDataTableCell(
//                     'الملاحظات',
//                     data['notes'] ?? '-',
//                     arabicFont,
//                   ),
//                   _buildDataTableCell('', '', arabicFont),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildDataTableCell(
//     String label,
//     String value,
//     pdfLib.Font arabicFont,
//   ) {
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
//               font: arabicFont,
//               fontSize: 10,
//             ),
//           ),
//           pdfLib.SizedBox(height: 4),
//           pdfLib.Text(
//             value,
//             style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
//           ),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildPdfPaymentsTable(
//     List<Map<String, dynamic>> payments,
//     pdfLib.Font arabicFont,
//   ) {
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
//               _buildPdfHeaderCell('م', arabicFont),
//               _buildPdfHeaderCell('الشهر', arabicFont),
//               _buildPdfHeaderCell('مبلغ القسط', arabicFont),
//               _buildPdfHeaderCell('السداد', arabicFont),
//               _buildPdfHeaderCell('تاريخ السداد', arabicFont),
//               _buildPdfHeaderCell('المدفوع', arabicFont),
//               _buildPdfHeaderCell('المتبقي', arabicFont),
//               _buildPdfHeaderCell('المستحق', arabicFont),
//             ],
//           ),
//           ...payments.map((payment) {
//             bool hasPayment = payment['payment_amount'] != null;
//             String paymentText =
//                 hasPayment
//                     ? _formatPdfNumber(payment['payment_amount'])
//                     : 'غير مسدد';
//             String paidText =
//                 hasPayment
//                     ? _formatPdfNumber(payment['amount_paid'] ?? 0)
//                     : '-';
//             String remainingText =
//                 hasPayment
//                     ? _formatPdfNumber(payment['remaining_amount'] ?? 0)
//                     : '-';
//             String dueText =
//                 hasPayment ? _formatPdfNumber(payment['due_amount'] ?? 0) : '-';
//             return pdfLib.TableRow(
//               children: [
//                 _buildPdfDataCell(
//                   (payments.indexOf(payment) + 1).toString(),
//                   arabicFont,
//                 ),
//                 _buildPdfDataCell(payment['month_name'] ?? '-', arabicFont),
//                 _buildPdfDataCell(
//                   _formatPdfNumber(payment['installment_amount']),
//                   arabicFont,
//                 ),
//                 _buildPdfDataCell(paymentText, arabicFont),
//                 _buildPdfDataCell(
//                   payment['payment_date']?.toString() ?? '-',
//                   arabicFont,
//                 ),
//                 _buildPdfDataCell(paidText, arabicFont),
//                 _buildPdfDataCell(remainingText, arabicFont),
//                 _buildPdfStatusCell(
//                   dueText,
//                   arabicFont,
//                   hasPayment: hasPayment,
//                 ),
//               ],
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildPdfStatusCell(
//     String text,
//     pdfLib.Font arabicFont, {
//     bool hasPayment = false,
//   }) {
//     if (!hasPayment) {
//       return _buildPdfDataCell('-', arabicFont);
//     }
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
//         style: pdfLib.TextStyle(font: arabicFont, fontSize: 12, color: color),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   static pdfLib.Widget _buildPdfHeaderCell(
//     String text,
//     pdfLib.Font arabicFont,
//   ) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: arabicFont,
//           fontSize: 14,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   static pdfLib.Widget _buildPdfDataCell(String text, pdfLib.Font arabicFont) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(6),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: arabicFont, fontSize: 12),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   static String _formatPdfNumber(dynamic value) {
//     try {
//       final number =
//           value is num ? value : double.tryParse(value.toString()) ?? 0;
//       return NumberFormat.decimalPattern('ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   String formatNumber(dynamic value) {
//     try {
//       final number =
//           value is num ? value : double.tryParse(value.toString()) ?? 0;
//       return NumberFormat.decimalPattern('ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   String _formatTimestamp(Timestamp? timestamp) {
//     if (timestamp == null) return '---';
//     final date = timestamp.toDate();
//     return '${date.day}-${date.month}-${date.year}';
//   }

//   // تطبيع النص العربي للبحث (إزالة التشكيل + توحيد الألف/الياء/التاء المربوطة)
//   String _normalizeArabic(String input) {
//     var s = input.trim();
//     s = s.replaceAll(RegExp('[\u064B-\u0652\u0640]'), ''); // تشكيل + تطويل
//     s = s.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا'); // ألف
//     s = s.replaceAll('ى', 'ي'); // ياء/ألف مقصورة
//     s = s.replaceAll('ة', 'ه'); // تاء مربوطة
//     s = s.replaceAll(RegExp(r'\s+'), ' '); // مسافات زائدة
//     return s.toLowerCase();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'عملاء الأقساط المنتهية',
//           style: TextStyle(
//             fontSize: 30,
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: Stack(
//         children: [
//           Column(
//             children: [
//               // خانة البحث خارج StreamBuilder للحفاظ على الـ focus
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
//                 child: TextField(
//                   focusNode: _searchFocusNode,
//                   controller: _searchController,
//                   // textDirection: TextDirection.rtl,
//                   textAlign: TextAlign.right,
//                   decoration: InputDecoration(
//                     hintText: 'ابحث باسم العميل',
//                     prefixIcon: const Icon(Icons.search),
//                     suffixIcon:
//                         _searchQuery.isNotEmpty
//                             ? IconButton(
//                               icon: const Icon(Icons.clear),
//                               onPressed: () {
//                                 _searchController.clear();
//                                 setState(() => _searchQuery = '');
//                                 _searchFocusNode.requestFocus();
//                               },
//                             )
//                             : null,
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 10,
//                     ),
//                   ),
//                   onChanged: (value) {
//                     setState(() {
//                       _searchQuery = value;
//                     });
//                   },
//                 ),
//               ),
//               Expanded(
//                 child: StreamBuilder<QuerySnapshot>(
//                   stream:
//                       FirebaseFirestore.instance
//                           .collection("ex_installments")
//                           .orderBy("timestamp", descending: false)
//                           .snapshots(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const Center(child: CircularProgressIndicator());
//                     }
//                     if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                       return const Center(child: Text("لا توجد بيانات متاحة"));
//                     }

//                     List<DocumentSnapshot> documents = snapshot.data!.docs;

//                     // فلترة من بداية الاسم فقط + تطبيع عربي
//                     final q = _normalizeArabic(_searchQuery);
//                     final filteredDocs =
//                         q.isEmpty
//                             ? documents
//                             : documents.where((doc) {
//                               final data = doc.data() as Map<String, dynamic>;
//                               final name =
//                                   (data['customer_name'] ?? '').toString();
//                               final normalizedName = _normalizeArabic(name);
//                               return normalizedNamecentersWith(q);
//                               // للبحث داخل كل كلمة:
//                               // return normalizedName.split(' ').any((w) => wcentersWith(q));
//                             }).toList();

//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Expanded(
//                           child: Column(
//                             children: [
//                               // Header ثابت
//                               Table(
//                                 border: TableBorder.all(
//                                   color: Colors.black,
//                                   width: 1,
//                                 ),
//                                 columnWidths: const {
//                                   0: FixedColumnWidth(50.0),
//                                   1: FlexColumnWidth(2.0),
//                                   2: FixedColumnWidth(80.0),
//                                   3: FixedColumnWidth(70.0),
//                                   4: FixedColumnWidth(85.0),
//                                   5: FixedColumnWidth(100.0),
//                                   6: FixedColumnWidth(80.0),
//                                   7: FixedColumnWidth(90.0),
//                                   8: FixedColumnWidth(80.0),
//                                   9: FixedColumnWidth(80.0),
//                                   10: FixedColumnWidth(50.0),
//                                 },
//                                 children: [
//                                   TableRow(
//                                     decoration: BoxDecoration(
//                                       color: Colors.blueGrey[100],
//                                     ),
//                                     children: [
//                                       _buildHeaderCell("م"),
//                                       _buildHeaderCell("اسم العميل"),
//                                       _buildHeaderCell("مبلغ الكمبيالة"),
//                                       _buildHeaderCell("القسط"),
//                                       _buildHeaderCell("إجمالي الربح"),
//                                       _buildHeaderCell("إجمالي المدفوع"),
//                                       _buildHeaderCell("إجمالي المتبقي"),
//                                       _buildHeaderCell("إجمالي المستحق"),
//                                       _buildHeaderCell("إجمالي الخصم"),
//                                       _buildHeaderCell(" آخر تعديل"),
//                                       _buildHeaderCell("حذف"),
//                                     ],
//                                   ),
//                                 ],
//                               ),

//                               // Data مع إمكانية scroll
//                               Expanded(
//                                 child: SingleChildScrollView(
//                                   child: Table(
//                                     border: TableBorder.all(
//                                       color: Colors.black,
//                                       width: 1,
//                                     ),
//                                     columnWidths: const {
//                                       0: FixedColumnWidth(50.0),
//                                       1: FlexColumnWidth(2.0),
//                                       2: FixedColumnWidth(80.0),
//                                       3: FixedColumnWidth(70.0),
//                                       4: FixedColumnWidth(85.0),
//                                       5: FixedColumnWidth(100.0),
//                                       6: FixedColumnWidth(80.0),
//                                       7: FixedColumnWidth(90.0),
//                                       8: FixedColumnWidth(80.0),
//                                       9: FixedColumnWidth(80.0),
//                                       10: FixedColumnWidth(50.0),
//                                     },
//                                     children:
//                                         filteredDocs.isEmpty
//                                             ? [
//                                               const TableRow(
//                                                 children: [
//                                                   TableCell(
//                                                     child: Padding(
//                                                       padding: EdgeInsets.all(
//                                                         16,
//                                                       ),
//                                                       child: Center(
//                                                         child: Text(
//                                                           'لا توجد نتائج مطابقة',
//                                                           style: TextStyle(
//                                                             fontFamily: 'Amiri',
//                                                             fontSize: 14,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                   TableCell(child: SizedBox()),
//                                                 ],
//                                               ),
//                                             ]
//                                             : filteredDocs.map((doc) {
//                                               final Map<String, dynamic> data =
//                                                   doc.data()
//                                                       as Map<String, dynamic>;
//                                               return TableRow(
//                                                 children: [
//                                                   _buildDataCell(
//                                                     (filteredDocs.indexOf(doc) +
//                                                             1)
//                                                         .toString(),
//                                                   ),
//                                                   _buildClickableNameCell(
//                                                     data["customer_name"] ??
//                                                         "غير متوفر",
//                                                     onTap: () {
//                                                       Navigator.push(
//                                                         context,
//                                                         MaterialPageRoute(
//                                                           builder:
//                                                               (context) =>
//                                                                   Expiredinstallmentdetailsscreen(
//                                                                     customerId:
//                                                                         doc.id,
//                                                                   ),
//                                                         ),
//                                                       );
//                                                     },
//                                                   ),
//                                                   _buildDataCell(
//                                                     formatNumber(
//                                                       data["net_promissory_note"],
//                                                     ),
//                                                   ),
//                                                   _buildDataCell(
//                                                     formatNumber(
//                                                       data["monthly_installment"],
//                                                     ),
//                                                   ),
//                                                   _buildDataCell(
//                                                     formatNumber(
//                                                       data["total_profit"],
//                                                     ),
//                                                   ),
//                                                   _buildDataCell(
//                                                     formatNumber(
//                                                       data["total_paid"],
//                                                     ),
//                                                   ),
//                                                   _buildDataCell(
//                                                     formatNumber(
//                                                       data["total_remaining"],
//                                                     ),
//                                                   ),
//                                                   _buildDueCell(
//                                                     formatNumber(
//                                                       data["total_due"],
//                                                     ),
//                                                   ),
//                                                   _buildDataCell(
//                                                     formatNumber(
//                                                       data["discount"],
//                                                     ),
//                                                   ),
//                                                   _buildDataCell(
//                                                     data["last_update"] ??
//                                                         "---",
//                                                   ),
//                                                   _buildDeleteCell(
//                                                     doc.id,
//                                                     context,
//                                                   ),
//                                                 ],
//                                               );
//                                             }).toList(),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//             ],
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
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(top: 6.0, bottom: 6),
//             child: FloatingActionButton(
//               heroTag: 'pdf1',
//               mini: true,
//               onPressed:
//                   _isGeneratingPdf
//                       ? null
//                       : () async {
//                         // إصلاح: اجلب من ex_installments
//                         final query =
//                             await FirebaseFirestore.instance
//                                 .collection('ex_installments')
//                                 .get();
//                         await generateCustomersPDF(query.docs);
//                       },
//               child: const Icon(Icons.picture_as_pdf),
//               backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
//               tooltip: 'إنشاء PDF تفصيلي للعملاء',
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.only(top: 6.0, bottom: 6),
//             child: FloatingActionButton(
//               heroTag: 'pdf2',
//               mini: true,
//               onPressed:
//                   _isGeneratingPdf
//                       ? null
//                       : () async {
//                         final query =
//                             await FirebaseFirestore.instance
//                                 .collection('ex_installments')
//                                 .get();
//                         await generateTablePDF(query.docs);
//                       },
//               child: const Icon(Icons.table_chart),
//               backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
//               tooltip: 'إنشاء PDF للجدول الحالي',
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(4),
//           child: Text(
//             text,
//             style: const TextStyle(
//               color: Colors.black,
//               fontSize: 15,
//               fontFamily: 'Amiri',
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDataCell(dynamic value) {
//     String text;
//     if (value == null) {
//       text = "---";
//     } else if (value is Timestamp) {
//       text = _formatTimestamp(value);
//     } else if (value is String) {
//       text = value;
//     } else {
//       text = value.toString();
//     }
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.only(right: 8),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(color: Colors.black, fontSize: 14),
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
//         padding: const EdgeInsets.all(8),
//         child: GestureDetector(
//           onTap: onTap,
//           child: Center(
//             child: Text(
//               text,
//               style: const TextStyle(
//                 fontSize: 18,
//                 color: Colors.black,
//                 fontFamily: 'Amiri',
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDueCell(String text) {
//     String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
//     double value = double.tryParse(cleanedText) ?? 0;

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
//         padding: const EdgeInsets.only(top: 8),
//         child: Center(
//           child: Text(text, style: TextStyle(fontSize: 14, color: textColor)),
//         ),
//       ),
//     );
//   }

//   TableCell _buildDeleteCell(String customerId, BuildContext context) {
//     return TableCell(
//       child: Padding(
//         padding: const EdgeInsets.only(top: 8),
//         child: Center(
//           child: IconButton(
//             icon: const Icon(Icons.delete, color: Colors.red, size: 14),
//             onPressed: () => _showDeleteConfirmationDialog(context, customerId),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> generateTablePDF(List<DocumentSnapshot> customers) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }
//     setState(() => _isGeneratingPdf = true);
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );

//       final pdfData = await compute(_generateTablePdfInBackground, {
//         'customers': customers,
//         'fontData': fontData.buffer.asUint8List(),
//       });

//       await savetablePdfWithPicker(pdfData);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
//     } finally {
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   static Future<Uint8List> _generateTablePdfInBackground(
//     Map<String, dynamic> params,
//   ) {
//     try {
//       final fontData = Uint8List.fromList(params['fontData']);
//       final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());
//       var customers = params['customers'] as List<DocumentSnapshot>;

//       customers.sort((a, b) {
//         final aTimestamp =
//             (a.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
//         final bTimestamp =
//             (b.data() as Map<String, dynamic>)['timestamp'] ?? Timestamp(0, 0);
//         return aTimestamp.compareTo(bTimestamp);
//       });

//       final pdf = pdfLib.Document();
//       final totalPages = (customers.length / 10).ceil();
//       int currentRow = 0;

//       // صفحة الملخص
//       pdf.addPage(
//         pdfLib.Page(
//           pageFormat: PdfPageFormat.a4.landscape,
//           build: (context) {
//             return pdfLib.Directionality(
//               textDirection: pdfLib.TextDirection.rtl,
//               child: pdfLib.Center(
//                 child: pdfLib.Column(
//                   mainAxisAlignment: pdfLib.MainAxisAlignment.center,
//                   crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
//                   children: [
//                     pdfLib.Text(
//                       'ملخص عملاء الأقساط المنتهية',
//                       style: pdfLib.TextStyle(
//                         fontSize: 28,
//                         fontWeight: pdfLib.FontWeight.bold,
//                         font: arabicFont,
//                       ),
//                     ),
//                     pdfLib.SizedBox(height: 20),
//                     pdfLib.Text(
//                       'تاريخ الإصدار: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
//                       style: pdfLib.TextStyle(fontSize: 18, font: arabicFont),
//                     ),
//                     pdfLib.SizedBox(height: 30),
//                     _buildSummaryContent(customers, arabicFont),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       );

//       // صفحات الجدول
//       while (currentRow < customers.length) {
//         final end =
//             (currentRow + 10 < customers.length)
//                 ? currentRow + 10
//                 : customers.length;
//         final group = customers.sublist(currentRow, end);
//         final pageNumber = (currentRow ~/ 10) + 1;

//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4.landscape,
//             theme: pdfLib.ThemeData.withFont(base: arabicFont),
//             build:
//                 (context) => [
//                   _buildTablePdfHeader(
//                     arabicFont,
//                     currentPage: pageNumber,
//                     totalPages: totalPages,
//                   ),
//                   pdfLib.SizedBox(height: 10),
//                   _buildTablePdfContent(group, currentRow, arabicFont),
//                 ],
//           ),
//         );
//         currentRow = end;
//       }

//       return pdf.save();
//     } catch (e) {
//       throw Exception('Failed to generate PDF: $e');
//     }
//   }

//   static pdfLib.Widget _buildSummaryContent(
//     List<DocumentSnapshot> customers,
//     pdfLib.Font arabicFont,
//   ) {
//     double totalPromissory = 0;
//     double totalPaid = 0;
//     double totalRemaining = 0;

//     for (final doc in customers) {
//       final data = doc.data() as Map<String, dynamic>;
//       totalPromissory += (data['net_promissory_note'] as num).toDouble();
//       totalPaid += (data['total_paid'] as num).toDouble();
//       totalRemaining += (data['total_remaining'] as num).toDouble();
//     }

//     return pdfLib.Container(
//       width: double.infinity,
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
//         columnWidths: {
//           0: pdfLib.FlexColumnWidth(2),
//           1: pdfLib.FlexColumnWidth(1),
//           2: pdfLib.FlexColumnWidth(1),
//           3: pdfLib.FlexColumnWidth(1),
//           4: pdfLib.FlexColumnWidth(1),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
//             children: [
//               _buildPdfHeaderCell('البند', arabicFont),
//               _buildPdfHeaderCell('عدد العملاء', arabicFont),
//               _buildPdfHeaderCell('إجمالي الكمبيالات', arabicFont),
//               _buildPdfHeaderCell('إجمالي المدفوع', arabicFont),
//               _buildPdfHeaderCell('إجمالي المتبقي', arabicFont),
//             ],
//           ),
//           pdfLib.TableRow(
//             children: [
//               _buildPdfDataCell('إجمالي العملاء', arabicFont),
//               _buildPdfDataCell(customers.length.toString(), arabicFont),
//               _buildPdfDataCell(_formatPdfNumber(totalPromissory), arabicFont),
//               _buildPdfDataCell(_formatPdfNumber(totalPaid), arabicFont),
//               _buildPdfDataCell(_formatPdfNumber(totalRemaining), arabicFont),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildTablePdfHeader(
//     pdfLib.Font arabicFont, {
//     required int currentPage,
//     required int totalPages,
//   }) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'كشف عملاء الأقساط المنتهية - التفاصيل',
//             style: pdfLib.TextStyle(
//               fontSize: 16,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: arabicFont,
//             ),
//           ),
//           pdfLib.Text(
//             'الصفحة $currentPage من $totalPages',
//             style: pdfLib.TextStyle(fontSize: 16, font: arabicFont),
//           ),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildTablePdfContent(
//     List<DocumentSnapshot> customers,
//     int startIndex,
//     pdfLib.Font arabicFont,
//   ) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Table(
//         border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
//         columnWidths: {
//           0: pdfLib.FixedColumnWidth(30),
//           1: pdfLib.FlexColumnWidth(2),
//           2: pdfLib.FixedColumnWidth(60),
//           3: pdfLib.FixedColumnWidth(75),
//           4: pdfLib.FixedColumnWidth(60),
//           5: pdfLib.FixedColumnWidth(70),
//           6: pdfLib.FixedColumnWidth(60),
//           7: pdfLib.FixedColumnWidth(70),
//           8: pdfLib.FixedColumnWidth(60),
//           9: pdfLib.FixedColumnWidth(70),
//         },
//         children: [
//           pdfLib.TableRow(
//             decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
//             children: [
//               _buildtPdfHeaderCell('م', arabicFont),
//               _buildtPdfHeaderCell('اسم العميل', arabicFont),
//               _buildtPdfHeaderCell('مبلغ الكمبيالة', arabicFont),
//               _buildtPdfHeaderCell('القسط', arabicFont),
//               _buildtPdfHeaderCell('إجمالي الربح', arabicFont),
//               _buildtPdfHeaderCell('إجمالي المدفوع', arabicFont),
//               _buildtPdfHeaderCell('إجمالي المتبقي', arabicFont),
//               _buildtPdfHeaderCell('إجمالي المستحق', arabicFont),
//               _buildtPdfHeaderCell('إجمالي الخصم', arabicFont),
//               _buildtPdfHeaderCell('آخر تعديل', arabicFont),
//             ],
//           ),
//           ...customers.map((doc) {
//             final data = doc.data() as Map<String, dynamic>;
//             final dueAmount =
//                 double.tryParse(data['total_due']?.toString() ?? '0') ?? 0;
//             final dueColor =
//                 dueAmount > 0
//                     ? PdfColors.red
//                     : dueAmount < 0
//                     ? PdfColors.green
//                     : PdfColors.black;

//             String lastUpdate = '---';
//             if (data['last_update'] != null) {
//               if (data['last_update'] is Timestamp) {
//                 final date = (data['last_update'] as Timestamp).toDate();
//                 lastUpdate = '${date.day}/${date.month}/${date.year}';
//               } else if (data['last_update'] is String) {
//                 lastUpdate = data['last_update'];
//               }
//             }

//             return pdfLib.TableRow(
//               children: [
//                 _buildPdfDataCell(
//                   (startIndex + customers.indexOf(doc) + 1).toString(),
//                   arabicFont,
//                 ),
//                 pdfLib.Container(
//                   padding: const pdfLib.EdgeInsets.all(4),
//                   child: pdfLib.Text(
//                     data['customer_name'] ?? 'غير متوفر',
//                     style: pdfLib.TextStyle(
//                       font: arabicFont,
//                       fontSize: 10,
//                       color: PdfColors.blue,
//                     ),
//                     textAlign: pdfLib.TextAlign.center,
//                   ),
//                 ),
//                 _buildtPdfDataCell(
//                   _formatPdfNumber(data['net_promissory_note']),
//                   arabicFont,
//                 ),
//                 _buildtPdfDataCell(
//                   _formatPdfNumber(data['monthly_installment']),
//                   arabicFont,
//                 ),
//                 _buildtPdfDataCell(
//                   _formatPdfNumber(data['total_profit']),
//                   arabicFont,
//                 ),
//                 _buildtPdfDataCell(
//                   _formatPdfNumber(data['total_paid']),
//                   arabicFont,
//                 ),
//                 _buildtPdfDataCell(
//                   _formatPdfNumber(data['total_remaining']),
//                   arabicFont,
//                 ),
//                 pdfLib.Container(
//                   padding: const pdfLib.EdgeInsets.all(4),
//                   child: pdfLib.Text(
//                     _formatPdfNumber(data['total_due']),
//                     style: pdfLib.TextStyle(
//                       font: arabicFont,
//                       fontSize: 10,
//                       color: dueColor,
//                     ),
//                     textAlign: pdfLib.TextAlign.center,
//                   ),
//                 ),
//                 _buildtPdfDataCell(
//                   _formatPdfNumber(data['discount']),
//                   arabicFont,
//                 ),
//                 _buildtPdfDataCell(lastUpdate, arabicFont),
//               ],
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   static pdfLib.Widget _buildtPdfHeaderCell(
//     String text,
//     pdfLib.Font arabicFont,
//   ) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(4),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: arabicFont,
//           fontSize: 10,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   static pdfLib.Widget _buildtPdfDataCell(String text, pdfLib.Font arabicFont) {
//     return pdfLib.Container(
//       padding: const pdfLib.EdgeInsets.all(4),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   static String _formattPdfNumber(dynamic value) {
//     try {
//       final number =
//           value is num ? value : double.tryParse(value.toString()) ?? 0;
//       return NumberFormat.decimalPattern('ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   Future<void> savetablePdfWithPicker(
//     Uint8List pdfData, {
//     String suffix = '',
//   }) async {
//     final result = await FilePicker.platform.saveFile(
//       dialogTitle: 'اختر مكان الحفظ',
//       fileName: 'ملخص عملاء الاقساط المنتهية$suffix.pdf',
//       type: FileType.custom,
//       allowedExtensions: ['pdf'],
//     );
//     if (result != null) {
//       final file = File(result);
//       await file.writeAsBytes(pdfData);
//     }
//   }
// }

import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:su_hesapey25/screens.dart/ExpiredInstallmentDetailsScreen.dart';

class Expiredinstallmentscustomersscreen extends StatefulWidget {
  const Expiredinstallmentscustomersscreen({super.key});

  @override
  State<Expiredinstallmentscustomersscreen> createState() =>
      _InstallmentCustomersScreenState();
}

class _InstallmentCustomersScreenState
    extends State<Expiredinstallmentscustomersscreen> {
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;

  // البحث
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadArabicFont();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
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

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    String customerId,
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
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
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
                await _deleteCustomer(customerId, context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteCustomer(String customerId, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('ex_installments')
          .doc(customerId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف العميل بنجاح'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(SnackBar(content: Text('فشل الحذف: $e')));
    }
  }

  Future<String> _getLastPaymentDate(String customerId) async {
    try {
      QuerySnapshot payments =
          await FirebaseFirestore.instance
              .collection('ex_installments')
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

  // حفظ PDF
  Future<void> savePdfWithPicker(Uint8List pdfData) async {
    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'اختر مكان الحفظ',
      fileName: 'كشف عملاء الاقساط المنتهية.pdf',
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      final file = File(result);
      await file.writeAsBytes(pdfData);
    }
  }

  // Comparator عام: (1) transferred_at desc أولاً، (2) الباقي timestamp/original_created_at asc
  int _expiredComparator(DocumentSnapshot a, DocumentSnapshot b) {
    final aData = a.data() as Map<String, dynamic>;
    final bData = b.data() as Map<String, dynamic>;

    final Timestamp? aTransfer =
        aData['transferred_at'] is Timestamp
            ? aData['transferred_at'] as Timestamp
            : null;
    final Timestamp? bTransfer =
        bData['transferred_at'] is Timestamp
            ? bData['transferred_at'] as Timestamp
            : null;

    if (aTransfer != null && bTransfer != null) {
      return bTransfer.compareTo(aTransfer); // الأحدث نقلاً أولاً
    }
    if (aTransfer != null) return -1; // a لديه نقل، يسبق
    if (bTransfer != null) return 1; // b لديه نقل، يسبق

    // لا يوجد transferred_at لكلاهما: رتب حسب وقت الإضافة الأساسي (timestamp أو original_created_at) تصاعدي
    final Timestamp? aCreated =
        (aData['timestamp'] is Timestamp
            ? aData['timestamp'] as Timestamp
            : null) ??
        (aData['original_created_at'] is Timestamp
            ? aData['original_created_at'] as Timestamp
            : null);
    final Timestamp? bCreated =
        (bData['timestamp'] is Timestamp
            ? bData['timestamp'] as Timestamp
            : null) ??
        (bData['original_created_at'] is Timestamp
            ? bData['original_created_at'] as Timestamp
            : null);

    final aTs = aCreated ?? Timestamp(0, 0);
    final bTs = bCreated ?? Timestamp(0, 0);
    return aTs.compareTo(bTs); // الأقدم أولاً (يحافظ على ترتيب الإضافة)
  }

  Future<void> generateCustomersPDF(List<DocumentSnapshot> customers) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() => _isGeneratingPdf = true);
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );

      // نفس منطق الترتيب المستخدم في الشاشة
      final sortedCustomers = List<DocumentSnapshot>.from(customers)
        ..sort(_expiredComparator);

      // جلب الدفعات لكل عميل
      final customersWithPayments = await Future.wait(
        sortedCustomers.map((doc) async {
          final paymentsSnapshot =
              await FirebaseFirestore.instance
                  .collection('ex_installments')
                  .doc(doc.id)
                  .collection('payments')
                  .orderBy('month_number')
                  .get();
          return {
            'id': doc.id,
            'data': doc.data() as Map<String, dynamic>,
            'payments': paymentsSnapshot.docs.map((d) => d.data()).toList(),
          };
        }),
      );

      final pdfData = await compute(_generatePdfInBackground, {
        'customers': customersWithPayments,
        'fontData': fontData.buffer.asUint8List(),
      });

      await savePdfWithPicker(pdfData);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  static Future<Uint8List> _generatePdfInBackground(
    Map<String, dynamic> params,
  ) {
    try {
      final fontData = Uint8List.fromList(params['fontData']);
      final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());
      final customers = params['customers'] as List;
      final pdf = pdfLib.Document();

      for (var customer in customers) {
        final customerData = customer['data'] as Map<String, dynamic>;
        final payments = customer['payments'] as List<Map<String, dynamic>>;
        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: arabicFont),
            build:
                (context) => [
                  _buildPdfHeader(customerData, arabicFont),
                  pdfLib.SizedBox(height: 20),
                  _buildCustomerDataTable(customerData, arabicFont),
                  pdfLib.SizedBox(height: 30),
                  _buildPdfPaymentsTable(payments, arabicFont),
                ],
          ),
        );
      }
      return pdf.save();
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }

  static List<Map<String, dynamic>> _getPaymentsData(
    Map<String, dynamic> customerData,
  ) {
    return [];
  }

  static pdfLib.Widget _buildPdfHeader(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        mainAxisAlignment: pdfLib.MainAxisAlignment.center,
        children: [
          pdfLib.Text(
            'كشف حساب عميل الأقساط المنتهية',
            style: pdfLib.TextStyle(
              fontSize: 35,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 22,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildCustomerDataTable(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    List<Map<String, dynamic>> cars = [];
    if (data['cars'] != null && data['cars'] is List) {
      cars = List<Map<String, dynamic>>.from(data['cars']);
    } else {
      cars.add({
        'type': data['car_type'] ?? '-',
        'model': data['model'] ?? '-',
        'specifications': data['specifications'] ?? '-',
        'owner': data['owner'] ?? '-',
        'quantity': data['quantity'] ?? 0,
        'price': data['car_price'] ?? 0.0,
        'total': data['total_amount'] ?? 0.0,
      });
    }

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            "جدول السيارات",
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.grey, width: 1),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(1.5),
              3: pdfLib.FlexColumnWidth(1),
              4: pdfLib.FlexColumnWidth(1),
              5: pdfLib.FlexColumnWidth(1),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _buildPdfHeaderCell('نوع السيارة', arabicFont),
                  _buildPdfHeaderCell('الموديل', arabicFont),
                  _buildPdfHeaderCell('المواصفات', arabicFont),
                  _buildPdfHeaderCell('المالك', arabicFont),
                  _buildPdfHeaderCell('العدد', arabicFont),
                  _buildPdfHeaderCell('السعر', arabicFont),
                ],
              ),
              ...cars.map(
                (car) => pdfLib.TableRow(
                  children: [
                    _buildPdfDataCell(
                      car['type']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildPdfDataCell(
                      car['model']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildPdfDataCell(
                      car['specifications']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildPdfDataCell(
                      car['owner']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildPdfDataCell(
                      car['quantity']?.toString() ?? '0',
                      arabicFont,
                    ),
                    _buildPdfDataCell(
                      _formatPdfNumber(car['price'] ?? 0),
                      arabicFont,
                    ),
                  ],
                ),
              ),
            ],
          ),
          pdfLib.SizedBox(height: 20),
          pdfLib.Text(
            "جدول البيانات الأساسية",
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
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
                  _buildDataTableCell(
                    'إجمالي المبلغ',
                    _formatPdfNumber(data['total_amount']),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'رقم الكمبيالة',
                    data['promissory_note_number'] ?? '-',
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'تاريخ الكمبيالة',
                    data['promissory_note_date'] ?? '-',
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'تاريخ الاستحقاق',
                    data['due_date'] ?? '-',
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'مبلغ الكمبيالة',
                    _formatPdfNumber(data['promissory_note_amount']),
                    arabicFont,
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'المقدم',
                    _formatPdfNumber(data['advance_payment'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'الخصم',
                    _formatPdfNumber(data['discount'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'صافي الكمبيالة',
                    _formatPdfNumber(data['net_promissory_note'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'القسط الشهري',
                    _formatPdfNumber(data['monthly_installment'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'المدة بالشهر',
                    _formatPdfNumber(data['duration_months'] ?? 0),
                    arabicFont,
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'المدة بالسنوات',
                    _formatPdfNumber(data['duration_years'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'إجمالي المدفوع',
                    _formatPdfNumber(data['total_paid'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'إجمالي المتبقي',
                    _formatPdfNumber(data['total_remaining'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'إجمالي المستحق',
                    _formatPdfNumber(data['total_due'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'الربح الشهري',
                    _formatPdfNumber(data['monthly_profit'] ?? 0),
                    arabicFont,
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildDataTableCell(
                    'الربح السنوي',
                    _formatPdfNumber(data['annual_profit'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'النسبة المئوية',
                    _formatPdfNumber(data['percentage'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'إجمالي الربح',
                    _formatPdfNumber(data['total_profit'] ?? 0),
                    arabicFont,
                  ),
                  _buildDataTableCell(
                    'الملاحظات',
                    data['notes'] ?? '-',
                    arabicFont,
                  ),
                  _buildDataTableCell('', '', arabicFont),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildDataTableCell(
    String label,
    String value,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      decoration: pdfLib.BoxDecoration(
        border: pdfLib.Border.all(color: PdfColors.grey, width: 0.5),
      ),
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            label,
            style: pdfLib.TextStyle(
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
              fontSize: 10,
            ),
          ),
          pdfLib.SizedBox(height: 4),
          pdfLib.Text(
            value,
            style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildPdfPaymentsTable(
    List<Map<String, dynamic>> payments,
    pdfLib.Font arabicFont,
  ) {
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
              _buildPdfHeaderCell('م', arabicFont),
              _buildPdfHeaderCell('الشهر', arabicFont),
              _buildPdfHeaderCell('مبلغ القسط', arabicFont),
              _buildPdfHeaderCell('السداد', arabicFont),
              _buildPdfHeaderCell('تاريخ السداد', arabicFont),
              _buildPdfHeaderCell('المدفوع', arabicFont),
              _buildPdfHeaderCell('المتبقي', arabicFont),
              _buildPdfHeaderCell('المستحق', arabicFont),
            ],
          ),
          ...payments.map((payment) {
            bool hasPayment = payment['payment_amount'] != null;
            String paymentText =
                hasPayment
                    ? _formatPdfNumber(payment['payment_amount'])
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
                _buildPdfDataCell(
                  (payments.indexOf(payment) + 1).toString(),
                  arabicFont,
                ),
                _buildPdfDataCell(payment['month_name'] ?? '-', arabicFont),
                _buildPdfDataCell(
                  _formatPdfNumber(payment['installment_amount']),
                  arabicFont,
                ),
                _buildPdfDataCell(paymentText, arabicFont),
                _buildPdfDataCell(
                  payment['payment_date']?.toString() ?? '-',
                  arabicFont,
                ),
                _buildPdfDataCell(paidText, arabicFont),
                _buildPdfDataCell(remainingText, arabicFont),
                _buildPdfStatusCell(
                  dueText,
                  arabicFont,
                  hasPayment: hasPayment,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildPdfStatusCell(
    String text,
    pdfLib.Font arabicFont, {
    bool hasPayment = false,
  }) {
    if (!hasPayment) {
      return _buildPdfDataCell('-', arabicFont);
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
        style: pdfLib.TextStyle(font: arabicFont, fontSize: 12, color: color),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  static pdfLib.Widget _buildPdfHeaderCell(
    String text,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: arabicFont,
          fontSize: 14,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  static pdfLib.Widget _buildPdfDataCell(String text, pdfLib.Font arabicFont) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(6),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: arabicFont, fontSize: 12),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  static String _formatPdfNumber(dynamic value) {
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

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '---';
    final date = timestamp.toDate();
    return '${date.day}-${date.month}-${date.year}';
  }

  // تطبيع النص العربي للبحث (إزالة التشكيل + توحيد الألف/الياء/التاء المربوطة)
  String _normalizeArabic(String input) {
    var s = input.trim();
    s = s.replaceAll(RegExp('[\u064B-\u0652\u0640]'), ''); // تشكيل + تطويل
    s = s.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا'); // ألف
    s = s.replaceAll('ى', 'ي'); // ياء/ألف مقصورة
    s = s.replaceAll('ة', 'ه'); // تاء مربوطة
    s = s.replaceAll(RegExp(r'\s+'), ' '); // مسافات زائدة
    return s.toLowerCase();
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     appBar: AppBar(
  //       centerTitle: true,
  //       title: const Text(
  //         'عملاء الأقساط المنتهية',
  //         style: TextStyle(
  //           fontSize: 30,
  //           color: Colors.yellow,
  //           fontFamily: 'Amiri',
  //         ),
  //       ),
  //       backgroundColor: Colors.blue.shade800,
  //       iconTheme: const IconThemeData(color: Colors.white),
  //     ),
  //     body: Stack(
  //       children: [
  //         Column(
  //           children: [
  //             // خانة البحث خارج StreamBuilder للحفاظ على الـ focus
  //             Padding(
  //               padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
  //               child: TextField(
  //                 focusNode: _searchFocusNode,
  //                 controller: _searchController,
  //                 textAlign: TextAlign.right,
  //                 decoration: InputDecoration(
  //                   hintText: 'ابحث باسم العميل',
  //                   prefixIcon: const Icon(Icons.search),
  //                   suffixIcon:
  //                       _searchQuery.isNotEmpty
  //                           ? IconButton(
  //                             icon: const Icon(Icons.clear),
  //                             onPressed: () {
  //                               _searchController.clear();
  //                               setState(() => _searchQuery = '');
  //                               _searchFocusNode.requestFocus();
  //                             },
  //                           )
  //                           : null,
  //                   border: OutlineInputBorder(
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                   contentPadding: const EdgeInsets.symmetric(
  //                     horizontal: 12,
  //                     vertical: 10,
  //                   ),
  //                 ),
  //                 onChanged: (value) {
  //                   setState(() {
  //                     _searchQuery = value;
  //                   });
  //                 },
  //               ),
  //             ),
  //             Expanded(
  //               child: StreamBuilder<QuerySnapshot>(
  //                 stream:
  //                     FirebaseFirestore.instance
  //                         .collection("ex_installments")
  //                         .orderBy("", descending: false) // الأقدم أولاً
  //                         .snapshots(),
  //                 builder: (context, snapshot) {
  //                   if (snapshot.hasError) {
  //                     return const Center(
  //                       child: Text("حدث خطأ أثناء تحميل البيانات."),
  //                     );
  //                   }
  //                   if (snapshot.connectionState == ConnectionState.waiting) {
  //                     return const Center(child: CircularProgressIndicator());
  //                   }
  //                   if (!snapshot.hasData) {
  //                     return const Center(child: CircularProgressIndicator());
  //                   }
  //                   if (snapshot.data!.docs.isEmpty) {
  //                     return const Center(child: Text("لا توجد بيانات متاحة"));
  //                   }

  //                   // نسخ وترتيب محلي: transferred_at desc ثم timestamp/original_created_at asc
  //                   List<DocumentSnapshot> documents =
  //                       List<DocumentSnapshot>.from(snapshot.data!.docs);
  //                   documents.sort(_expiredComparator);

  //                   // فلترة من بداية الاسم فقط + تطبيع عربي
  //                   final q = _normalizeArabic(_searchQuery);
  //                   final filteredDocs =
  //                       q.isEmpty
  //                           ? documents
  //                           : documents.where((doc) {
  //                             final data =
  //                                 doc.data() as Map<String, dynamic>? ?? {};
  //                             final name =
  //                                 (data['customer_name'] ?? '').toString();
  //                             final normalizedName = _normalizeArabic(name);
  //                             return normalizedNamecentersWith(q);
  //                             // للبحث داخل كل كلمة:
  //                             // return normalizedName.split(' ').any((w) => wcentersWith(q));
  //                           }).toList();

  //                   return Column(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           children: [
  //                             // Header ثابت
  //                             Table(
  //                               border: TableBorder.all(
  //                                 color: Colors.black,
  //                                 width: 1,
  //                               ),
  //                               columnWidths: const {
  //                                 0: FixedColumnWidth(50.0),
  //                                 1: FlexColumnWidth(2.0),
  //                                 2: FixedColumnWidth(80.0),
  //                                 3: FixedColumnWidth(70.0),
  //                                 4: FixedColumnWidth(85.0),
  //                                 5: FixedColumnWidth(100.0),
  //                                 6: FixedColumnWidth(80.0),
  //                                 7: FixedColumnWidth(90.0),
  //                                 8: FixedColumnWidth(80.0),
  //                                 9: FixedColumnWidth(80.0),
  //                                 10: FixedColumnWidth(50.0),
  //                               },
  //                               children: [
  //                                 TableRow(
  //                                   decoration: BoxDecoration(
  //                                     color: Colors.blueGrey[100],
  //                                   ),
  //                                   children: [
  //                                     _buildHeaderCell("م"),
  //                                     _buildHeaderCell("اسم العميل"),
  //                                     _buildHeaderCell("مبلغ الكمبيالة"),
  //                                     _buildHeaderCell("القسط"),
  //                                     _buildHeaderCell("إجمالي الربح"),
  //                                     _buildHeaderCell("إجمالي المدفوع"),
  //                                     _buildHeaderCell("إجمالي المتبقي"),
  //                                     _buildHeaderCell("إجمالي المستحق"),
  //                                     _buildHeaderCell("إجمالي الخصم"),
  //                                     _buildHeaderCell(" آخر تعديل"),
  //                                     _buildHeaderCell("حذف"),
  //                                   ],
  //                                 ),
  //                               ],
  //                             ),
  //                             // Data مع إمكانية scroll
  //                             Expanded(
  //                               child: SingleChildScrollView(
  //                                 child: Table(
  //                                   border: TableBorder.all(
  //                                     color: Colors.black,
  //                                     width: 1,
  //                                   ),
  //                                   columnWidths: const {
  //                                     0: FixedColumnWidth(50.0),
  //                                     1: FlexColumnWidth(2.0),
  //                                     2: FixedColumnWidth(80.0),
  //                                     3: FixedColumnWidth(70.0),
  //                                     4: FixedColumnWidth(85.0),
  //                                     5: FixedColumnWidth(100.0),
  //                                     6: FixedColumnWidth(80.0),
  //                                     7: FixedColumnWidth(90.0),
  //                                     8: FixedColumnWidth(80.0),
  //                                     9: FixedColumnWidth(80.0),
  //                                     10: FixedColumnWidth(50.0),
  //                                   },
  //                                   children:
  //                                       filteredDocs.isEmpty
  //                                           ? const [
  //                                             TableRow(
  //                                               children: [
  //                                                 TableCell(
  //                                                   child: Padding(
  //                                                     padding: EdgeInsets.all(
  //                                                       16,
  //                                                     ),
  //                                                     child: Center(
  //                                                       child: Text(
  //                                                         'لا توجد نتائج مطابقة',
  //                                                         style: TextStyle(
  //                                                           fontFamily: 'Amiri',
  //                                                           fontSize: 14,
  //                                                         ),
  //                                                       ),
  //                                                     ),
  //                                                   ),
  //                                                 ),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                                 TableCell(child: SizedBox()),
  //                                               ],
  //                                             ),
  //                                           ]
  //                                           : filteredDocs.map((doc) {
  //                                             final Map<String, dynamic> data =
  //                                                 (doc.data()
  //                                                     as Map<
  //                                                       String,
  //                                                       dynamic
  //                                                     >?) ??
  //                                                 {};

  //                                             return TableRow(
  //                                               children: [
  //                                                 _buildDataCell(
  //                                                   (filteredDocs.indexOf(doc) +
  //                                                           1)
  //                                                       .toString(),
  //                                                 ),
  //                                                 _buildClickableNameCell(
  //                                                   data["customer_name"] ??
  //                                                       "غير متوفر",
  //                                                   onTap: () {
  //                                                     Navigator.push(
  //                                                       context,
  //                                                       MaterialPageRoute(
  //                                                         builder:
  //                                                             (context) =>
  //                                                                 Expiredinstallmentdetailsscreen(
  //                                                                   customerId:
  //                                                                       doc.id,
  //                                                                 ),
  //                                                       ),
  //                                                     );
  //                                                   },
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   formatNumber(
  //                                                     data["net_promissory_note"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   formatNumber(
  //                                                     data["monthly_installment"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   formatNumber(
  //                                                     data["total_profit"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   formatNumber(
  //                                                     data["total_paid"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   formatNumber(
  //                                                     data["total_remaining"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDueCell(
  //                                                   formatNumber(
  //                                                     data["total_due"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   formatNumber(
  //                                                     data["discount"],
  //                                                   ),
  //                                                 ),
  //                                                 _buildDataCell(
  //                                                   data["last_update"] ??
  //                                                       "---",
  //                                                 ),
  //                                                 _buildDeleteCell(
  //                                                   doc.id,
  //                                                   context,
  //                                                 ),
  //                                               ],
  //                                             );
  //                                           }).toList(),
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   );
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //         if (_isGeneratingPdf)
  //           Container(
  //             color: Colors.black.withOpacity(0.5),
  //             child: const Center(
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   CircularProgressIndicator(
  //                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
  //                     strokeWidth: 5,
  //                   ),
  //                   SizedBox(height: 20),
  //                   Text(
  //                     'جارٍ إنشاء الملف... من فضلك انتظر',
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 20,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //       ],
  //     ),
  //     floatingActionButton: Column(
  //       mainAxisAlignment: MainAxisAlignment.end,
  //       children: [
  //         Padding(
  //           padding: const EdgeInsets.only(top: 6.0, bottom: 6),
  //           child: FloatingActionButton(
  //             heroTag: 'pdf1',
  //             mini: true,
  //             onPressed:
  //                 _isGeneratingPdf
  //                     ? null
  //                     : () async {
  //                       final query =
  //                           await FirebaseFirestore.instance
  //                               .collection('ex_installments')
  //                               .get();
  //                       await generateCustomersPDF(query.docs);
  //                     },
  //             backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
  //             tooltip: 'إنشاء PDF تفصيلي للعملاء',
  //             child: const Icon(Icons.picture_as_pdf),
  //           ),
  //         ),
  //         Padding(
  //           padding: const EdgeInsets.only(top: 6.0, bottom: 6),
  //           child: FloatingActionButton(
  //             heroTag: 'pdf2',
  //             mini: true,
  //             onPressed:
  //                 _isGeneratingPdf
  //                     ? null
  //                     : () async {
  //                       final query =
  //                           await FirebaseFirestore.instance
  //                               .collection('ex_installments')
  //                               .get();
  //                       await generateTablePDF(query.docs);
  //                     },
  //             backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
  //             tooltip: 'إنشاء PDF للجدول الحالي',
  //             child: const Icon(Icons.table_chart),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'عملاء الأقساط المنتهية',
      //     style: TextStyle(
      //       fontSize: 30,
      //       color: Colors.yellow,
      //       fontFamily: 'Amiri',
      //     ),
      //   ),
      //   backgroundColor: Colors.blue.shade800,
      //   iconTheme: const IconThemeData(color: Colors.white),
      // ),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'عملاء الأقساط المنتهية',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // ✅ زر PDF تفصيلي للعملاء
          IconButton(
            icon:
                _isGeneratingPdf
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Icon(Icons.picture_as_pdf, size: 28),
            color: Colors.white,
            tooltip: 'إنشاء PDF تفصيلي للعملاء',
            onPressed:
                _isGeneratingPdf
                    ? null
                    : () async {
                      final query =
                          await FirebaseFirestore.instance
                              .collection('ex_installments')
                              .get();
                      await generateCustomersPDF(query.docs);
                    },
          ),
          // ✅ زر PDF للجدول الحالي
          IconButton(
            icon: const Icon(Icons.table_chart, size: 28),
            color: Colors.white,
            tooltip: 'إنشاء PDF للجدول الحالي',
            onPressed:
                _isGeneratingPdf
                    ? null
                    : () async {
                      final query =
                          await FirebaseFirestore.instance
                              .collection('ex_installments')
                              .get();
                      await generateTablePDF(query.docs);
                    },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // خانة البحث خارج StreamBuilder للحفاظ على الـ focus
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: TextField(
                  focusNode: _searchFocusNode,
                  controller: _searchController,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم العميل',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon:
                        _searchQuery.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                                _searchFocusNode.requestFocus();
                              },
                            )
                            : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection("ex_installments")
                          .orderBy(
                            "transferred_at",
                            descending: false,
                          ) // الأقدم نقلاً أولاً
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text("حدث خطأ أثناء تحميل البيانات."),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("لا توجد بيانات متاحة"));
                    }

                    // نسخ وترتيب محلي: transferred_at تصاعدي ثم timestamp/original_created_at تصاعدي
                    List<DocumentSnapshot> documents =
                        List<DocumentSnapshot>.from(snapshot.data!.docs);

                    // مقارن تصاعدي: أصحاب transferred_at أولاً (الأقدم نقلاً أولاً)،
                    // ثم من دون transferred_at حسب وقت الإضافة الأصلي (الأقدم أولاً).
                    int _expiredComparatorAsc(
                      DocumentSnapshot a,
                      DocumentSnapshot b,
                    ) {
                      final aData = a.data() as Map<String, dynamic>? ?? {};
                      final bData = b.data() as Map<String, dynamic>? ?? {};

                      final Timestamp? aTransfer =
                          aData['transferred_at'] is Timestamp
                              ? aData['transferred_at'] as Timestamp
                              : null;
                      final Timestamp? bTransfer =
                          bData['transferred_at'] is Timestamp
                              ? bData['transferred_at'] as Timestamp
                              : null;

                      if (aTransfer != null && bTransfer != null) {
                        return aTransfer.compareTo(
                          bTransfer,
                        ); // الأقدم نقلاً أولاً
                      }
                      if (aTransfer != null) return -1; // a لديه وقت نقل => قبل
                      if (bTransfer != null) return 1; // b لديه وقت نقل => قبل

                      final Timestamp? aCreated =
                          (aData['timestamp'] is Timestamp
                              ? aData['timestamp'] as Timestamp
                              : null) ??
                          (aData['original_created_at'] is Timestamp
                              ? aData['original_created_at'] as Timestamp
                              : null);
                      final Timestamp? bCreated =
                          (bData['timestamp'] is Timestamp
                              ? bData['timestamp'] as Timestamp
                              : null) ??
                          (bData['original_created_at'] is Timestamp
                              ? bData['original_created_at'] as Timestamp
                              : null);

                      final aTs = aCreated ?? Timestamp(0, 0);
                      final bTs = bCreated ?? Timestamp(0, 0);
                      return aTs.compareTo(bTs); // الأقدم إضافةً أولاً
                    }

                    documents.sort(_expiredComparatorAsc);

                    // فلترة من بداية الاسم فقط + تطبيع عربي
                    final q = _normalizeArabic(_searchQuery);
                    // final filteredDocs =
                    //     q.isEmpty
                    //         ? documents
                    //         : documents.where((doc) {
                    //           final data =
                    //               doc.data() as Map<String, dynamic>? ?? {};
                    //           final name =
                    //               (data['customer_name'] ?? '').toString();
                    //           final normalizedName = _normalizeArabic(name);
                    //           return normalizedNamecentersWith(q);
                    //           // للبحث داخل كل كلمة:
                    //           // return normalizedName.split(' ').any((w) => wcentersWith(q));
                    //         }).toList();
                    final filteredDocs =
                        q.isEmpty
                            ? documents
                            : documents.where((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final name =
                                  (data['customer_name'] ?? '').toString();
                              final normalizedName = _normalizeArabic(name);

                              // تقسيم الاسم إلى كلمات
                              final nameWords = normalizedName.split(' ');

                              // تقسيم نص البحث إلى كلمات
                              final queryWords =
                                  q
                                      .split(' ')
                                      .where((w) => w.isNotEmpty)
                                      .toList();

                              // البحث: كل كلمة في نص البحث يجب أن تبدأ بها إحدى كلمات الاسم
                              return queryWords.every((queryWord) {
                                return nameWords.any(
                                  (nameWord) => nameWord.startsWith(queryWord),
                                );
                              });
                            }).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              // Header ثابت
                              Table(
                                border: TableBorder.all(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                columnWidths: const {
                                  0: FixedColumnWidth(50.0),
                                  1: FlexColumnWidth(2.0),
                                  2: FixedColumnWidth(80.0),
                                  3: FixedColumnWidth(125.0),
                                  4: FixedColumnWidth(85.0),
                                  5: FixedColumnWidth(100.0),
                                  6: FixedColumnWidth(80.0),
                                  7: FixedColumnWidth(90.0),
                                  8: FixedColumnWidth(80.0),
                                  9: FixedColumnWidth(80.0),
                                  10: FixedColumnWidth(90.0),
                                  11: FixedColumnWidth(50.0),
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
                                      _buildHeaderCell("القسط"),
                                      _buildHeaderCell("إجمالي الربح"),
                                      _buildHeaderCell("إجمالي المدفوع"),
                                      _buildHeaderCell("إجمالي المتبقي"),
                                      _buildHeaderCell("إجمالي المستحق"),
                                      _buildHeaderCell("إجمالي الخصم"),
                                      _buildHeaderCell("صافي الكمبيالة"),
                                      _buildHeaderCell(" آخر تعديل"),
                                      _buildHeaderCell("حذف"),
                                    ],
                                  ),
                                ],
                              ),
                              // Data مع إمكانية scroll
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Table(
                                    border: TableBorder.all(
                                      color: Colors.black,
                                      width: 1,
                                    ),
                                    columnWidths: const {
                                      0: FixedColumnWidth(50.0),
                                      1: FlexColumnWidth(2.0),
                                      2: FixedColumnWidth(80.0),
                                      3: FixedColumnWidth(125.0),
                                      4: FixedColumnWidth(85.0),
                                      5: FixedColumnWidth(100.0),
                                      6: FixedColumnWidth(80.0),
                                      7: FixedColumnWidth(90.0),
                                      8: FixedColumnWidth(80.0),
                                      9: FixedColumnWidth(80.0),
                                      10: FixedColumnWidth(90.0),
                                  11: FixedColumnWidth(50.0),
                                    },
                                    children:
                                        filteredDocs.isEmpty
                                            ? const [
                                              TableRow(
                                                children: [
                                                  TableCell(
                                                    child: Padding(
                                                      padding: EdgeInsets.all(
                                                        16,
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          'لا توجد نتائج مطابقة',
                                                          style: TextStyle(
                                                            fontFamily: 'Amiri',
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                  TableCell(child: SizedBox()),
                                                ],
                                              ),
                                            ]
                                            : filteredDocs.map((doc) {
                                              final Map<String, dynamic> data =
                                                  (doc.data()
                                                      as Map<
                                                        String,
                                                        dynamic
                                                      >?) ??
                                                  {};

                                              return TableRow(
                                                children: [
                                                  _buildDataCell(
                                                    (filteredDocs.indexOf(doc) +
                                                            1)
                                                        .toString(),
                                                  ),
                                                  _buildClickableNameCell(
                                                    data["customer_name"] ??
                                                        "غير متوفر",
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder:
                                                              (
                                                                context,
                                                              ) => Expiredinstallmentdetailsscreen(
                                                                customerId:
                                                                    doc.id,
                                                                serialNumber:
                                                                    filteredDocs
                                                                        .indexOf(
                                                                          doc,
                                                                        ) +
                                                                    1,
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  _buildDataCell(
                                                    formatNumber(
                                                      data["promissory_note_amount"],
                                                    ),
                                                  ),
                                                  data['payment_system'] == 'periods' ? buildPeriodInstallmentCell(data) : _buildDataCell(formatNumber(data['monthly_installment'])),
                                                  _buildDataCell(
                                                    formatNumber(
                                                      data["total_profit"],
                                                    ),
                                                  ),
                                                  _buildDataCell(
                                                    formatNumber(
                                                      data["total_paid"],
                                                    ),
                                                  ),
                                                  _buildDataCell(
                                                    formatNumber(
                                                      data["total_remaining"],
                                                    ),
                                                  ),
                                                  _buildDueCell(
                                                    formatNumber(
                                                      data["total_due"],
                                                    ),
                                                  ),
                                                  _buildDataCell(
                                                    formatNumber(
                                                      data["discount"],
                                                    ),
                                                  ),
                                                  _buildDataCell(formatNumber(data["net_promissory_note"])),
 _buildDataCell(data["last_update"] ??
                                                        "---",
                                                  ),
                                                  _buildDeleteCell(
                                                    doc.id,
                                                    context,
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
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
      // floatingActionButton: Column(
      //   mainAxisAlignment: MainAxisAlignment.end,
      //   children: [
      //     Padding(
      //       padding: const EdgeInsets.only(top: 6.0, bottom: 6),
      //       child: FloatingActionButton(
      //         heroTag: 'pdf1',
      //         mini: true,
      //         onPressed:
      //             _isGeneratingPdf
      //                 ? null
      //                 : () async {
      //                   final query =
      //                       await FirebaseFirestore.instance
      //                           .collection('ex_installments')
      //                           .get();
      //                   await generateCustomersPDF(query.docs);
      //                 },
      //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
      //         tooltip: 'إنشاء PDF تفصيلي للعملاء',
      //         child: const Icon(Icons.picture_as_pdf),
      //       ),
      //     ),
      //     Padding(
      //       padding: const EdgeInsets.only(top: 6.0, bottom: 6),
      //       child: FloatingActionButton(
      //         heroTag: 'pdf2',
      //         mini: true,
      //         onPressed:
      //             _isGeneratingPdf
      //                 ? null
      //                 : () async {
      //                   final query =
      //                       await FirebaseFirestore.instance
      //                           .collection('ex_installments')
      //                           .get();
      //                   await generateTablePDF(query.docs);
      //                 },
      //         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.blue,
      //         tooltip: 'إنشاء PDF للجدول الحالي',
      //         child: const Icon(Icons.table_chart),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontFamily: 'Amiri',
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
        padding: const EdgeInsets.only(right: 8),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(color: Colors.black, fontSize: 14),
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
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDueCell(String text) {
    String cleanedText = text.replaceAll(RegExp(r'[^0-9.-]'), '');
    double value = double.tryParse(cleanedText) ?? 0;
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
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(text, style: TextStyle(fontSize: 14, color: textColor)),
        ),
      ),
    );
  }

  TableCell _buildDeleteCell(String customerId, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 14),
            onPressed: () => _showDeleteConfirmationDialog(context, customerId),
          ),
        ),
      ),
    );
  }

  Future<void> generateTablePDF(List<DocumentSnapshot> customers) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() => _isGeneratingPdf = true);
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );

      final pdfData = await compute(_generateTablePdfInBackground, {
        'customers': customers,
        'fontData': fontData.buffer.asUint8List(),
      });

      await savetablePdfWithPicker(pdfData);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  static Future<Uint8List> _generateTablePdfInBackground(
    Map<String, dynamic> params,
  ) {
    try {
      final fontData = Uint8List.fromList(params['fontData']);
      final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());
      var customers = params['customers'] as List<DocumentSnapshot>;

      // نفس ترتيب العرض: transferred_at desc ثم timestamp/original_created_at asc
      customers.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;

        final Timestamp? aTransfer =
            aData['transferred_at'] is Timestamp
                ? aData['transferred_at'] as Timestamp
                : null;
        final Timestamp? bTransfer =
            bData['transferred_at'] is Timestamp
                ? bData['transferred_at'] as Timestamp
                : null;

        if (aTransfer != null && bTransfer != null) {
          return bTransfer.compareTo(aTransfer);
        }
        if (aTransfer != null) return -1;
        if (bTransfer != null) return 1;

        final Timestamp? aCreated =
            (aData['timestamp'] is Timestamp
                ? aData['timestamp'] as Timestamp
                : null) ??
            (aData['original_created_at'] is Timestamp
                ? aData['original_created_at'] as Timestamp
                : null);
        final Timestamp? bCreated =
            (bData['timestamp'] is Timestamp
                ? bData['timestamp'] as Timestamp
                : null) ??
            (bData['original_created_at'] is Timestamp
                ? bData['original_created_at'] as Timestamp
                : null);

        final aTs = aCreated ?? Timestamp(0, 0);
        final bTs = bCreated ?? Timestamp(0, 0);
        return aTs.compareTo(bTs);
      });

      final pdf = pdfLib.Document();
      final totalPages = (customers.length / 10).ceil();
      int currentRow = 0;

      // صفحة الملخص
      pdf.addPage(
        pdfLib.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (context) {
            return pdfLib.Directionality(
              textDirection: pdfLib.TextDirection.rtl,
              child: pdfLib.Center(
                child: pdfLib.Column(
                  mainAxisAlignment: pdfLib.MainAxisAlignment.center,
                  crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
                  children: [
                    pdfLib.Text(
                      'ملخص عملاء الأقساط المنتهية',
                      style: pdfLib.TextStyle(
                        fontSize: 28,
                        fontWeight: pdfLib.FontWeight.bold,
                        font: arabicFont,
                      ),
                    ),
                    pdfLib.SizedBox(height: 20),
                    pdfLib.Text(
                      'تاريخ الإصدار: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
                      style: pdfLib.TextStyle(fontSize: 18, font: arabicFont),
                    ),
                    pdfLib.SizedBox(height: 30),
                    _buildSummaryContent(customers, arabicFont),
                  ],
                ),
              ),
            );
          },
        ),
      );

      // صفحات الجدول
      while (currentRow < customers.length) {
        final end =
            (currentRow + 10 < customers.length)
                ? currentRow + 10
                : customers.length;
        final group = customers.sublist(currentRow, end);
        final pageNumber = (currentRow ~/ 10) + 1;

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4.landscape,
            theme: pdfLib.ThemeData.withFont(base: arabicFont),
            build:
                (context) => [
                  _buildTablePdfHeader(
                    arabicFont,
                    currentPage: pageNumber,
                    totalPages: totalPages,
                  ),
                  pdfLib.SizedBox(height: 10),
                  _buildTablePdfContent(group, currentRow, arabicFont),
                ],
          ),
        );
        currentRow = end;
      }

      return pdf.save();
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }

  static pdfLib.Widget _buildSummaryContent(
    List<DocumentSnapshot> customers,
    pdfLib.Font arabicFont,
  ) {
    double totalPromissory = 0;
    double totalPaid = 0;
    double totalRemaining = 0;

    for (final doc in customers) {
      final data = doc.data() as Map<String, dynamic>;
      totalPromissory += (data['net_promissory_note'] as num?)?.toDouble() ?? 0;
      totalPaid += (data['total_paid'] as num?)?.toDouble() ?? 0;
      totalRemaining += (data['total_remaining'] as num?)?.toDouble() ?? 0;
    }

    return pdfLib.Container(
      width: double.infinity,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FlexColumnWidth(1),
          2: pdfLib.FlexColumnWidth(1),
          3: pdfLib.FlexColumnWidth(1),
          4: pdfLib.FlexColumnWidth(1),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('البند', arabicFont),
              _buildPdfHeaderCell('عدد العملاء', arabicFont),
              _buildPdfHeaderCell('إجمالي الكمبيالات', arabicFont),
              _buildPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildPdfHeaderCell('إجمالي المتبقي', arabicFont),
            ],
          ),
          pdfLib.TableRow(
            children: [
              _buildPdfDataCell('إجمالي العملاء', arabicFont),
              _buildPdfDataCell(customers.length.toString(), arabicFont),
              _buildPdfDataCell(_formatPdfNumber(totalPromissory), arabicFont),
              _buildPdfDataCell(_formatPdfNumber(totalPaid), arabicFont),
              _buildPdfDataCell(_formatPdfNumber(totalRemaining), arabicFont),
            ],
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildTablePdfHeader(
    pdfLib.Font arabicFont, {
    required int currentPage,
    required int totalPages,
  }) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'كشف عملاء الأقساط المنتهية - التفاصيل',
            style: pdfLib.TextStyle(
              fontSize: 16,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.Text(
            'الصفحة $currentPage من $totalPages',
            style: pdfLib.TextStyle(fontSize: 16, font: arabicFont),
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildTablePdfContent(
    List<DocumentSnapshot> customers,
    int startIndex,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
        columnWidths: {
          0: pdfLib.FixedColumnWidth(30),
          1: pdfLib.FlexColumnWidth(2),
          2: pdfLib.FixedColumnWidth(60),
          3: pdfLib.FixedColumnWidth(75),
          4: pdfLib.FixedColumnWidth(60),
          5: pdfLib.FixedColumnWidth(70),
          6: pdfLib.FixedColumnWidth(60),
          7: pdfLib.FixedColumnWidth(70),
          8: pdfLib.FixedColumnWidth(60),
          9: pdfLib.FixedColumnWidth(70),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildtPdfHeaderCell('م', arabicFont),
              _buildtPdfHeaderCell('اسم العميل', arabicFont),
              _buildtPdfHeaderCell('مبلغ الكمبيالة', arabicFont),
              _buildtPdfHeaderCell('القسط', arabicFont),
              _buildtPdfHeaderCell('إجمالي الربح', arabicFont),
              _buildtPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildtPdfHeaderCell('إجمالي المتبقي', arabicFont),
              _buildtPdfHeaderCell('إجمالي المستحق', arabicFont),
              _buildtPdfHeaderCell('إجمالي الخصم', arabicFont),
              _buildtPdfHeaderCell('آخر تعديل', arabicFont),
            ],
          ),
          ...customers.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final dueAmount =
                double.tryParse(data['total_due']?.toString() ?? '0') ?? 0;
            final dueColor =
                dueAmount > 0
                    ? PdfColors.red
                    : dueAmount < 0
                    ? PdfColors.green
                    : PdfColors.black;

            String lastUpdate = '---';
            if (data['last_update'] != null) {
              if (data['last_update'] is Timestamp) {
                final date = (data['last_update'] as Timestamp).toDate();
                lastUpdate = '${date.day}/${date.month}/${date.year}';
              } else if (data['last_update'] is String) {
                lastUpdate = data['last_update'];
              }
            }

            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  (startIndex + customers.indexOf(doc) + 1).toString(),
                  arabicFont,
                ),
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(4),
                  child: pdfLib.Text(
                    data['customer_name'] ?? 'غير متوفر',
                    style: pdfLib.TextStyle(
                      font: arabicFont,
                      fontSize: 10,
                      color: PdfColors.blue,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['net_promissory_note']),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['monthly_installment']),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['total_profit']),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['total_paid']),
                  arabicFont,
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['total_remaining']),
                  arabicFont,
                ),
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(4),
                  child: pdfLib.Text(
                    _formatPdfNumber(data['total_due']),
                    style: pdfLib.TextStyle(
                      font: arabicFont,
                      fontSize: 10,
                      color: dueColor,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                _buildtPdfDataCell(
                  _formatPdfNumber(data['discount']),
                  arabicFont,
                ),
                _buildtPdfDataCell(lastUpdate, arabicFont),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildtPdfHeaderCell(
    String text,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(4),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: arabicFont,
          fontSize: 10,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  static pdfLib.Widget _buildtPdfDataCell(String text, pdfLib.Font arabicFont) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(4),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: arabicFont, fontSize: 10),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  static String _formattPdfNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  Future<void> savetablePdfWithPicker(
    Uint8List pdfData, {
    String suffix = '',
  }) async {
    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'اختر مكان الحفظ',
      fileName: 'ملخص عملاء الاقساط المنتهية$suffix.pdf',
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      final file = File(result);
      await file.writeAsBytes(pdfData);
    }
  }
}
