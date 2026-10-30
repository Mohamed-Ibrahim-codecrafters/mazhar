// import 'dart:ui';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/drawer_menu.dart';

// class SummaryScreen extends StatefulWidget {
//   const SummaryScreen({super.key});

//   @override
//   _SummaryScreenState createState() => _SummaryScreenState();
// }

// class _SummaryScreenState extends State<SummaryScreen> {
//   // ألوان خلفيات الجداول
//   final List<Color> tableBodyColors = [
//     Colors.blue.shade50,
//     Colors.green.shade50,
//     Colors.orange.shade50,
//     Colors.purple.shade50,
//     Colors.teal.shade50,
//     Colors.indigo.shade50,
//     Colors.deepOrange.shade50,
//     Colors.cyan.shade50,
//     Colors.pink.shade50,
//   ];

//   // ألوان رؤوس الجداول
//   final List<Color> tableHeaderColors = [
//     Colors.blue.shade700,
//     Colors.green.shade700,
//     Colors.orange.shade700,
//     Colors.purple.shade700,
//     Colors.teal.shade700,
//     Colors.indigo.shade700,
//     Colors.deepOrange.shade700,
//     Colors.cyan.shade700,
//     Colors.pink.shade700,
//   ];

//   final ScrollController _scrollController = ScrollController();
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
//       setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
//     }
//   }

//   Future<void> _generateSummaryPdf() async {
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

//       // دالة لتنسيق الأرقام
//       String _formatNumber(dynamic value) {
//         final number =
//             value is num ? value : double.tryParse(value.toString()) ?? 0;
//         return NumberFormat.decimalPattern('ar').format(number);
//       }

//       // دالة مساعدة لإنشاء خلايا الجدول
//       pdfLib.Widget _buildPdfCell(
//         String text, [
//         bool isHeader = false,
//         int colspan = 1,
//       ]) {
//         return pdfLib.Container(
//           padding: const pdfLib.EdgeInsets.only(top: 8, bottom: 8),
//           child: pdfLib.Center(
//             child: pdfLib.Text(
//               text,
//               style: pdfLib.TextStyle(
//                 fontSize: isHeader ? 10 : 10,
//                 fontWeight:
//                     isHeader
//                         ? pdfLib.FontWeight.bold
//                         : pdfLib.FontWeight.normal,
//                 color: isHeader ? PdfColors.white : PdfColors.black,
//               ),
//               textAlign: pdfLib.TextAlign.center,
//             ),
//           ),
//         );
//       }

//       // دالة لإنشاء لون فاتح من لون أساسي
//       PdfColor _getLightColor(PdfColor baseColor) {
//         if (baseColor == PdfColors.blue) return PdfColors.lightBlue;
//         if (baseColor == PdfColors.green) return PdfColors.lightGreen;
//         if (baseColor == PdfColors.orange) return PdfColors.orangeAccent;
//         if (baseColor == PdfColors.purple) return PdfColors.purpleAccent;
//         if (baseColor == PdfColors.teal) return PdfColors.teal;
//         if (baseColor == PdfColors.indigo) return PdfColors.indigoAccent;
//         if (baseColor == PdfColors.deepOrange)
//           return PdfColors.deepOrangeAccent;
//         if (baseColor == PdfColors.deepPurple)
//           return PdfColors.deepPurpleAccent;
//         if (baseColor == PdfColors.pink) return PdfColors.pinkAccent;
//         return PdfColors
//             .grey200; // لون افتراضي إذا لم يتم التعرف على اللون الأساسي
//       }

//       // دالة مساعدة لإنشاء جداول مطابقة للتطبيق
//       pdfLib.Widget _buildMatchingTable(
//         String title,
//         Map<String, dynamic> data,
//         PdfColor color,
//         bool isCashTable,
//         bool isSalesTable,
//       ) {
//         final PdfColor lightColor = _getLightColor(color);

//         if (isCashTable) {
//           return pdfLib.Container(
//             margin: const pdfLib.EdgeInsets.only(bottom: 12),
//             decoration: pdfLib.BoxDecoration(
//               border: pdfLib.Border.all(color: PdfColors.black, width: 2.2),
//               borderRadius: pdfLib.BorderRadius.circular(0),
//             ),
//             child: pdfLib.Column(
//               children: [
//                 // Header
//                 pdfLib.Container(
//                   padding: const pdfLib.EdgeInsets.all(12),
//                   decoration: pdfLib.BoxDecoration(color: color),
//                   child: pdfLib.Text(
//                     title,
//                     style: pdfLib.TextStyle(
//                       fontSize: 14,
//                       fontWeight: pdfLib.FontWeight.bold,
//                       color: PdfColors.white,
//                     ),
//                     textAlign: pdfLib.TextAlign.center,
//                   ),
//                 ),
//                 // Table
//                 pdfLib.Table(
//                   border: pdfLib.TableBorder.all(
//                     color: PdfColors.black,
//                     width: 1.8,
//                   ),
//                   columnWidths: {
//                     0: const pdfLib.FixedColumnWidth(280),
//                     1: const pdfLib.FixedColumnWidth(280),
//                     2: const pdfLib.FixedColumnWidth(280),
//                   },
//                   children: [
//                     pdfLib.TableRow(
//                       decoration: pdfLib.BoxDecoration(color: lightColor),
//                       children: [
//                         _buildPdfCell('صافي الشراء', true),
//                         _buildPdfCell('صافي البيع', true),
//                         _buildPdfCell('الربح', true),
//                       ],
//                     ),
//                     pdfLib.TableRow(
//                       children: [
//                         _buildPdfCell(_formatNumber(data['netPurchase'])),
//                         _buildPdfCell(_formatNumber(data['netSale'])),
//                         _buildPdfCell(_formatNumber(data['profit'])),
//                       ],
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         } else if (isSalesTable) {
//           return pdfLib.Container(
//             margin: const pdfLib.EdgeInsets.only(bottom: 12),
//             decoration: pdfLib.BoxDecoration(
//               border: pdfLib.Border.all(color: PdfColors.black, width: 2.2),
//               borderRadius: pdfLib.BorderRadius.circular(0),
//             ),
//             child: pdfLib.Column(
//               children: [
//                 // Header
//                 pdfLib.Container(
//                   padding: const pdfLib.EdgeInsets.all(12),
//                   decoration: pdfLib.BoxDecoration(color: color),
//                   child: pdfLib.Text(
//                     title,
//                     style: pdfLib.TextStyle(
//                       fontSize: 14,
//                       fontWeight: pdfLib.FontWeight.bold,
//                       color: PdfColors.white,
//                     ),
//                     textAlign: pdfLib.TextAlign.center,
//                   ),
//                 ),
//                 // Table
//                 pdfLib.Table(
//                   border: pdfLib.TableBorder.all(
//                     color: PdfColors.black,
//                     width: 1.8,
//                   ),
//                   columnWidths: {
//                     0: const pdfLib.FixedColumnWidth(120),
//                     1: const pdfLib.FixedColumnWidth(120),
//                     2: const pdfLib.FixedColumnWidth(120),
//                     3: const pdfLib.FixedColumnWidth(120),
//                     4: const pdfLib.FixedColumnWidth(120),
//                     5: const pdfLib.FixedColumnWidth(120),
//                     6: const pdfLib.FixedColumnWidth(120),
//                     7: const pdfLib.FixedColumnWidth(120),
//                   },
//                   children: [
//                     // First row - merged headers
//                     pdfLib.TableRow(
//                       decoration: pdfLib.BoxDecoration(color: lightColor),
//                       children: [
//                         _buildPdfCell('السيارات', true, 2),
//                         _buildPdfCell('', true),
//                         _buildPdfCell('العقارات', true, 2),
//                         _buildPdfCell('', true),
//                         _buildPdfCell('الجوالات', true, 2),
//                         _buildPdfCell('', true),
//                         _buildPdfCell('البطاقات', true, 2),
//                         _buildPdfCell('', true),
//                       ],
//                     ),
//                     // Second row - sub headers
//                     pdfLib.TableRow(
//                       decoration: pdfLib.BoxDecoration(color: lightColor),
//                       children: [
//                         _buildPdfCell('عدد السيارات', true),
//                         _buildPdfCell('السعر', true),
//                         _buildPdfCell('عدد العقارات', true),
//                         _buildPdfCell('السعر', true),
//                         _buildPdfCell('عدد الجوالات', true),
//                         _buildPdfCell('السعر', true),
//                         _buildPdfCell('عدد البطاقات', true),
//                         _buildPdfCell('السعر', true),
//                       ],
//                     ),
//                     // Data row
//                     pdfLib.TableRow(
//                       children: [
//                         _buildPdfCell(data['carsCount'].toString()),
//                         _buildPdfCell(_formatNumber(data['carsTotal'])),
//                         _buildPdfCell(data['homesCount'].toString()),
//                         _buildPdfCell(_formatNumber(data['homesTotal'])),
//                         _buildPdfCell(data['phonesCount'].toString()),
//                         _buildPdfCell(_formatNumber(data['phonesTotal'])),
//                         _buildPdfCell(data['idsCount'].toString()),
//                         _buildPdfCell(_formatNumber(data['idsTotal'])),
//                       ],
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         } else {
//           // Default table (for installment and grace period)
//           return pdfLib.Container(
//             margin: const pdfLib.EdgeInsets.only(bottom: 12),
//             decoration: pdfLib.BoxDecoration(
//               border: pdfLib.Border.all(color: PdfColors.black, width: 2.2),
//               borderRadius: pdfLib.BorderRadius.circular(0),
//             ),
//             child: pdfLib.Column(
//               children: [
//                 // Header
//                 pdfLib.Container(
//                   padding: const pdfLib.EdgeInsets.all(12),
//                   decoration: pdfLib.BoxDecoration(color: color),
//                   child: pdfLib.Text(
//                     title,
//                     style: pdfLib.TextStyle(
//                       fontSize: 14,
//                       fontWeight: pdfLib.FontWeight.bold,
//                       color: PdfColors.white,
//                     ),
//                     textAlign: pdfLib.TextAlign.center,
//                   ),
//                 ),
//                 // Table
//                 pdfLib.Table(
//                   border: pdfLib.TableBorder.all(
//                     color: PdfColors.black,
//                     width: 1.8,
//                   ),
//                   columnWidths:
//                       title.contains('الأقساط')
//                           ? {
//                             0: const pdfLib.FixedColumnWidth(125),
//                             1: const pdfLib.FixedColumnWidth(125),
//                             2: const pdfLib.FixedColumnWidth(125),
//                             3: const pdfLib.FixedColumnWidth(125),
//                             4: const pdfLib.FixedColumnWidth(125),
//                             5: const pdfLib.FixedColumnWidth(125),
//                             6: const pdfLib.FixedColumnWidth(125),
//                           }
//                           : {
//                             0: const pdfLib.FixedColumnWidth(140),
//                             1: const pdfLib.FixedColumnWidth(140),
//                             2: const pdfLib.FixedColumnWidth(140),
//                             3: const pdfLib.FixedColumnWidth(140),
//                             4: const pdfLib.FixedColumnWidth(140),
//                             5: const pdfLib.FixedColumnWidth(140),
//                           },
//                   children: [
//                     pdfLib.TableRow(
//                       decoration: pdfLib.BoxDecoration(color: lightColor),
//                       children:
//                           title.contains('الأقساط')
//                               ? [
//                                 _buildPdfCell('اجمالي الأقساط', true),
//                                 _buildPdfCell('المدفوع اجمالاً', true),
//                                 _buildPdfCell('الباقي اجمالاً', true),
//                                 _buildPdfCell('المستحق اجمالاً', true),
//                                 _buildPdfCell('الخصم اجمالاً', true),
//                                 _buildPdfCell('الربح اجمالاً', true),
//                                 _buildPdfCell('الجميع', true),
//                               ]
//                               : [
//                                 _buildPdfCell('المدفوع اجمالاً', true),
//                                 _buildPdfCell('الباقي اجمالاً', true),
//                                 _buildPdfCell('المستحق اجمالاً', true),
//                                 _buildPdfCell('الخصم اجمالاً', true),
//                                 _buildPdfCell('الربح اجمالاً', true),
//                                 _buildPdfCell('الجميع', true),
//                               ],
//                     ),
//                     pdfLib.TableRow(
//                       children:
//                           title.contains('الأقساط')
//                               ? [
//                                 _buildPdfCell(
//                                   _formatNumber(data['installments']),
//                                 ),
//                                 _buildPdfCell(_formatNumber(data['paid'])),
//                                 _buildPdfCell(_formatNumber(data['remaining'])),
//                                 _buildPdfCell(_formatNumber(data['due'])),
//                                 _buildPdfCell(_formatNumber(data['discount'])),
//                                 _buildPdfCell(_formatNumber(data['profit'])),
//                                 _buildPdfCell(_formatNumber(data['all'])),
//                               ]
//                               : [
//                                 _buildPdfCell(_formatNumber(data['paid'])),
//                                 _buildPdfCell(_formatNumber(data['remaining'])),
//                                 _buildPdfCell(_formatNumber(data['due'])),
//                                 _buildPdfCell(_formatNumber(data['discount'])),
//                                 _buildPdfCell(_formatNumber(data['profit'])),
//                                 _buildPdfCell(_formatNumber(data['all'])),
//                               ],
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         }
//       }

//       // جلب جميع البيانات المطلوبة
//       final results = await Future.wait([
//         _fetchInstallmentDataForPdf(false), // الأقساط النشطة
//         _fetchInstallmentDataForPdf(true), // الأقساط المنتهية
//         _fetchGracePeriodDataForPdf(false), // المهلة النشطة
//         _fetchGracePeriodDataForPdf(true), // المهلة المنتهية
//         _fetchCashDataForPdf(), // النقدي
//         _fetchSalesDataForPdf(), // المبيعات
//       ]);

//       final activeInstallments = results[0] as Map<String, dynamic>;
//       final endedInstallments = results[1] as Map<String, dynamic>;
//       final activeGracePeriods = results[2] as Map<String, dynamic>;
//       final endedGracePeriods = results[3] as Map<String, dynamic>;
//       final cashData = results[4] as Map<String, dynamic>;
//       final salesData = results[5] as Map<String, dynamic>;

//       // إضافة صفحة العنوان
//       pdf.addPage(
//         pdfLib.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pdfLib.Context context) {
//             return pdfLib.Directionality(
//               textDirection: pdfLib.TextDirection.rtl,
//               child: pdfLib.Center(
//                 child: pdfLib.Text(
//                   'ملخص الحسابات',
//                   style: pdfLib.TextStyle(
//                     fontSize: 24,
//                     fontWeight: pdfLib.FontWeight.bold,
//                     color: PdfColors.blue900,
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       );

//       // إضافة الجداول بالترتيب المطلوب
//       pdf.addPage(
//         pdfLib.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pdfLib.Context context) {
//             return pdfLib.Directionality(
//               textDirection: pdfLib.TextDirection.rtl,
//               child: pdfLib.Column(
//                 children: [
//                   // 1. جدول البيع بالأقساط (النشطة)
//                   _buildMatchingTable(
//                     'البيع بالأقساط',
//                     activeInstallments,
//                     PdfColors.blue,
//                     false,
//                     false,
//                   ),
//                   pdfLib.SizedBox(height: 20),

//                   // 2. جدول البيع بالأقساط (المنتهي)
//                   _buildMatchingTable(
//                     'البيع بالأقساط (المنتهي)',
//                     endedInstallments,
//                     PdfColors.green,
//                     false,
//                     false,
//                   ),
//                   pdfLib.SizedBox(height: 20),

//                   // 3. جدول البيع بالأقساط إجمالاً
//                   _buildMatchingTable(
//                     'البيع بالأقساط إجمالاً',
//                     {
//                       'installments':
//                           activeInstallments['installments'] +
//                           endedInstallments['installments'],
//                       'paid':
//                           activeInstallments['paid'] +
//                           endedInstallments['paid'],
//                       'remaining':
//                           activeInstallments['remaining'] +
//                           endedInstallments['remaining'],
//                       'due':
//                           activeInstallments['due'] + endedInstallments['due'],
//                       'discount':
//                           activeInstallments['discount'] +
//                           endedInstallments['discount'],
//                       'profit':
//                           activeInstallments['profit'] +
//                           endedInstallments['profit'],
//                       'all':
//                           activeInstallments['all'] + endedInstallments['all'],
//                     },
//                     PdfColors.orange,
//                     false,
//                     false,
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );

//       pdf.addPage(
//         pdfLib.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pdfLib.Context context) {
//             return pdfLib.Directionality(
//               textDirection: pdfLib.TextDirection.rtl,
//               child: pdfLib.Column(
//                 children: [
//                   // 4. جدول البيع بالمهلة (النشطة)
//                   _buildMatchingTable(
//                     'البيع بالمهلة',
//                     activeGracePeriods,
//                     PdfColors.purple,
//                     false,
//                     false,
//                   ),
//                   pdfLib.SizedBox(height: 20),

//                   // 5. جدول البيع بالمهلة (المنتهي)
//                   _buildMatchingTable(
//                     'البيع بالمهلة (المنتهي)',
//                     endedGracePeriods,
//                     PdfColors.teal,
//                     false,
//                     false,
//                   ),
//                   pdfLib.SizedBox(height: 20),

//                   // 6. جدول البيع بالمهلة إجمالاً
//                   _buildMatchingTable(
//                     'البيع بالمهلة إجمالاً',
//                     {
//                       'paid':
//                           activeGracePeriods['paid'] +
//                           endedGracePeriods['paid'],
//                       'remaining':
//                           activeGracePeriods['remaining'] +
//                           endedGracePeriods['remaining'],
//                       'due':
//                           activeGracePeriods['due'] + endedGracePeriods['due'],
//                       'discount':
//                           activeGracePeriods['discount'] +
//                           endedGracePeriods['discount'],
//                       'profit':
//                           activeGracePeriods['profit'] +
//                           endedGracePeriods['profit'],
//                       'all':
//                           activeGracePeriods['all'] + endedGracePeriods['all'],
//                     },
//                     PdfColors.indigo,
//                     false,
//                     false,
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );

//       pdf.addPage(
//         pdfLib.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pdfLib.Context context) {
//             return pdfLib.Directionality(
//               textDirection: pdfLib.TextDirection.rtl,
//               child: pdfLib.Column(
//                 children: [
//                   // 7. جدول البيع النقدي
//                   _buildMatchingTable(
//                     'البيع النقدي',
//                     cashData,
//                     PdfColors.deepOrange,
//                     true,
//                     false,
//                   ),
//                   pdfLib.SizedBox(height: 20),

//                   // 8. جدول جميع البيوع
//                   _buildMatchingTable(
//                     'جميع البيوع',
//                     {
//                       'paid':
//                           (activeInstallments['paid'] +
//                               endedInstallments['paid'] +
//                               activeGracePeriods['paid'] +
//                               endedGracePeriods['paid'] +
//                               cashData['netSale']),
//                       'remaining':
//                           (activeInstallments['remaining'] +
//                               endedInstallments['remaining'] +
//                               activeGracePeriods['remaining'] +
//                               endedGracePeriods['remaining']),
//                       'due':
//                           (activeInstallments['due'] +
//                               endedInstallments['due'] +
//                               activeGracePeriods['due'] +
//                               endedGracePeriods['due']),
//                       'discount':
//                           (activeInstallments['discount'] +
//                               endedInstallments['discount'] +
//                               activeGracePeriods['discount'] +
//                               endedGracePeriods['discount']),
//                       'profit':
//                           (activeInstallments['profit'] +
//                               endedInstallments['profit'] +
//                               activeGracePeriods['profit'] +
//                               endedGracePeriods['profit'] +
//                               cashData['profit']),
//                       'all':
//                           (activeInstallments['all'] +
//                               endedInstallments['all'] +
//                               activeGracePeriods['all'] +
//                               endedGracePeriods['all']),
//                     },
//                     PdfColors.deepPurple,
//                     false,
//                     false,
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );

//       pdf.addPage(
//         pdfLib.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pdfLib.Context context) {
//             return pdfLib.Directionality(
//               textDirection: pdfLib.TextDirection.rtl,
//               child: pdfLib.Column(
//                 children: [
//                   // 9. جدول المبيعات
//                   _buildMatchingTable(
//                     'المبيعات',
//                     salesData,
//                     PdfColors.pink,
//                     false,
//                     true,
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name:
//             'ملخص_الحسابات_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() => _isGeneratingPdf = false);
//     }
//   }

//   Future<Map<String, dynamic>> _fetchInstallmentDataForPdf(bool isEnded) async {
//     String collectionName = isEnded ? 'ex_installments' : 'installments';
//     QuerySnapshot snapshot =
//         await FirebaseFirestore.instance.collection(collectionName).get();

//     double installments = 0;
//     double paid = 0;
//     double remaining = 0;
//     double due = 0;
//     double discount = 0;
//     double profit = 0;

//     for (var doc in snapshot.docs) {
//       var data = doc.data() as Map<String, dynamic>;
//       installments += (data['monthly_installment'] ?? 0);
//       paid += data['total_paid'] ?? 0;
//       remaining += data['total_remaining'] ?? 0;
//       due += data['total_due'] ?? 0;
//       discount += data['discount'] ?? 0;
//       profit += data['total_profit'] ?? 0;
//     }

//     return {
//       'installments': installments,
//       'paid': paid,
//       'remaining': remaining,
//       'due': due,
//       'discount': discount,
//       'profit': profit,
//       'all': paid + remaining,
//       'isEnded': isEnded,
//     };
//   }

//   Future<Map<String, dynamic>> _fetchGracePeriodDataForPdf(bool isEnded) async {
//     String collectionName = isEnded ? 'ex_grace' : 'grace_periods';
//     QuerySnapshot snapshot =
//         await FirebaseFirestore.instance.collection(collectionName).get();

//     double paid = 0;
//     double remaining = 0;
//     double due = 0;
//     double discount = 0;
//     double profit = 0;

//     for (var doc in snapshot.docs) {
//       var data = doc.data() as Map<String, dynamic>;
//       paid += data['total_paid'] ?? 0;
//       remaining += data['total_remaining'] ?? 0;
//       due += data['total_due'] ?? 0;
//       discount += data['discount'] ?? 0;
//       profit += data['total_profit'] ?? 0;
//     }

//     return {
//       'paid': paid,
//       'remaining': remaining,
//       'due': due,
//       'discount': discount,
//       'profit': profit,
//       'all': paid + remaining,
//       'isEnded': isEnded,
//     };
//   }

//   Future<Map<String, dynamic>> _fetchCashDataForPdf() async {
//     QuerySnapshot snapshot =
//         await FirebaseFirestore.instance.collection('cash').get();

//     double netPurchase = 0;
//     double netSale = 0;

//     for (var doc in snapshot.docs) {
//       var data = doc.data() as Map<String, dynamic>;
//       netPurchase += data['net_purchase'] ?? 0;
//       netSale += data['net_sale'] ?? 0;
//     }

//     return {
//       'netPurchase': netPurchase,
//       'netSale': netSale,
//       'profit': netSale - netPurchase,
//     };
//   }

//   Future<Map<String, dynamic>> _fetchSalesDataForPdf() async {
//     // جلب بيانات السيارات
//     var carsSnapshot =
//         await FirebaseFirestore.instance.collection('sold_cars').get();
//     int carsCount = carsSnapshot.docs.fold(
//       0,
//       (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
//     );
//     double carsTotal = carsSnapshot.docs.fold(
//       0.0,
//       (sum, doc) =>
//           sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
//     );

//     // جلب بيانات العقارات
//     var homesSnapshot =
//         await FirebaseFirestore.instance.collection('sold_homes').get();
//     int homesCount = homesSnapshot.docs.fold(
//       0,
//       (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
//     );
//     double homesTotal = homesSnapshot.docs.fold(
//       0.0,
//       (sum, doc) =>
//           sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
//     );

//     // جلب بيانات الجوالات
//     var phonesSnapshot =
//         await FirebaseFirestore.instance.collection('sold_phones').get();
//     int phonesCount = phonesSnapshot.docs.fold(
//       0,
//       (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
//     );
//     double phonesTotal = phonesSnapshot.docs.fold(
//       0.0,
//       (sum, doc) =>
//           sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
//     );

//     // جلب بيانات البطاقات
//     var idsSnapshot =
//         await FirebaseFirestore.instance.collection('sold_ids').get();
//     int idsCount = idsSnapshot.docs.fold(
//       0,
//       (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
//     );
//     double idsTotal = idsSnapshot.docs.fold(
//       0.0,
//       (sum, doc) =>
//           sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
//     );

//     return {
//       'carsCount': carsCount,
//       'carsTotal': carsTotal,
//       'homesCount': homesCount,
//       'homesTotal': homesTotal,
//       'phonesCount': phonesCount,
//       'phonesTotal': phonesTotal,
//       'idsCount': idsCount,
//       'idsTotal': idsTotal,
//     };
//   }

//   pdfLib.Widget _buildPdfTitle() {
//     return pdfLib.Center(
//       child: pdfLib.Text(
//         '📊 ملخص الحسابات',
//         style: pdfLib.TextStyle(
//           fontSize: 24,
//           fontWeight: pdfLib.FontWeight.bold,
//           font: _arabicFont,
//         ),
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfTable({
//     required String title,
//     required List<String> headers,
//     required List<List<String>> data,
//     required PdfColor headerColor,
//   }) {
//     final cellAlignments = <int, pdfLib.Alignment>{};
//     for (int i = 0; i < headers.length; i++) {
//       cellAlignments[i] = pdfLib.Alignment.center;
//     }

//     return pdfLib.Column(
//       children: [
//         pdfLib.Container(
//           padding: const pdfLib.EdgeInsets.all(8),
//           decoration: pdfLib.BoxDecoration(
//             color: headerColor,
//             borderRadius: pdfLib.BorderRadius.circular(4),
//           ),
//           child: pdfLib.Center(
//             child: pdfLib.Text(
//               title,
//               style: pdfLib.TextStyle(
//                 fontSize: 16,
//                 fontWeight: pdfLib.FontWeight.bold,
//                 font: _arabicFont,
//                 color: PdfColors.white,
//               ),
//             ),
//           ),
//         ),
//         pdfLib.Table.fromTextArray(
//           headers: headers,
//           data: data,
//           headerStyle: pdfLib.TextStyle(
//             fontWeight: pdfLib.FontWeight.bold,
//             font: _arabicFont,
//             color: PdfColors.white,
//           ),
//           headerDecoration: pdfLib.BoxDecoration(color: headerColor),
//           cellStyle: pdfLib.TextStyle(
//             font: _arabicFont,
//             color: PdfColors.black,
//           ),
//           border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
//           cellAlignments: cellAlignments,
//         ),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPdfInstallmentTables(
//     Map<String, dynamic> activeData,
//     Map<String, dynamic> endedData,
//   ) {
//     // حساب الإجماليات الكلية
//     double totalAll = activeData['all'] + endedData['all'];
//     double totalPaid = activeData['paid'] + endedData['paid'];
//     double totalRemaining = activeData['remaining'] + endedData['remaining'];
//     double totalDue = activeData['due'] + endedData['due'];
//     double totalDiscount = activeData['discount'] + endedData['discount'];
//     double totalProfit = activeData['profit'] + endedData['profit'];

//     return pdfLib.Column(
//       children: [
//         _buildPdfTable(
//           title: 'البيع بالأقساط',
//           headers: [
//             'الجميع',
//             'المدفوع إجمالاً',
//             'الخصم إجمالاً',
//             'المستحق إجمالاً',
//             'الباقي إجمالاً',
//             'الربح إجمالاً',
//           ],
//           data: [
//             [
//               activeData['all'].toStringAsFixed(2),
//               activeData['paid'].toStringAsFixed(2),
//               activeData['discount'].toStringAsFixed(2),
//               activeData['due'].toStringAsFixed(2),
//               activeData['remaining'].toStringAsFixed(2),
//               activeData['profit'].toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.blue,
//         ),
//         pdfLib.SizedBox(height: 10),
//         _buildPdfTable(
//           title: 'البيع بالأقساط (المنتهي)',
//           headers: [
//             'الجميع',
//             'المدفوع إجمالاً',
//             'الخصم إجمالاً',
//             'المستحق إجمالاً',
//             'الباقي إجمالاً',
//             'الربح إجمالاً',
//           ],
//           data: [
//             [
//               endedData['all'].toStringAsFixed(2),
//               endedData['paid'].toStringAsFixed(2),
//               endedData['discount'].toStringAsFixed(2),
//               endedData['due'].toStringAsFixed(2),
//               endedData['remaining'].toStringAsFixed(2),
//               endedData['profit'].toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.green,
//         ),
//         pdfLib.SizedBox(height: 10),
//         _buildPdfTable(
//           title: 'البيع بالأقساط إجمالاً',
//           headers: [
//             'الجميع',
//             'المدفوع إجمالاً',
//             'الخصم إجمالاً',
//             'المستحق إجمالاً',
//             'الباقي إجمالاً',
//             'الربح إجمالاً',
//           ],
//           data: [
//             [
//               totalAll.toStringAsFixed(2),
//               totalPaid.toStringAsFixed(2),
//               totalDiscount.toStringAsFixed(2),
//               totalDue.toStringAsFixed(2),
//               totalRemaining.toStringAsFixed(2),
//               totalProfit.toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.orange,
//         ),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPdfGracePeriodTables(
//     Map<String, dynamic> activeData,
//     Map<String, dynamic> endedData,
//   ) {
//     // حساب الإجماليات الكلية
//     double totalPaid = activeData['paid'] + endedData['paid'];
//     double totalRemaining = activeData['remaining'] + endedData['remaining'];
//     double totalDue = activeData['due'] + endedData['due'];
//     double totalDiscount = activeData['discount'] + endedData['discount'];
//     double totalProfit = activeData['profit'] + endedData['profit'];
//     double totalAll = activeData['all'] + endedData['all'];

//     return pdfLib.Column(
//       children: [
//         _buildPdfTable(
//           title: 'البيع بالمهلة',
//           headers: [
//             'المدفوع اجمالاً',
//             'الباقي اجمالاً',
//             'المستحق اجمالاً',
//             'الخصم اجمالاً',
//             'الربح اجمالاً',
//             'الجميع',
//           ],
//           data: [
//             [
//               activeData['paid'].toStringAsFixed(2),
//               activeData['remaining'].toStringAsFixed(2),
//               activeData['due'].toStringAsFixed(2),
//               activeData['discount'].toStringAsFixed(2),
//               activeData['profit'].toStringAsFixed(2),
//               activeData['all'].toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.purple,
//         ),
//         pdfLib.SizedBox(height: 10),
//         _buildPdfTable(
//           title: 'البيع بالمهلة (المنتهي)',
//           headers: [
//             'المدفوع اجمالاً',
//             'الباقي اجمالاً',
//             'المستحق اجمالاً',
//             'الخصم اجمالاً',
//             'الربح اجمالاً',
//             'الجميع',
//           ],
//           data: [
//             [
//               endedData['paid'].toStringAsFixed(2),
//               endedData['remaining'].toStringAsFixed(2),
//               endedData['due'].toStringAsFixed(2),
//               endedData['discount'].toStringAsFixed(2),
//               endedData['profit'].toStringAsFixed(2),
//               endedData['all'].toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.teal,
//         ),
//         pdfLib.SizedBox(height: 10),
//         _buildPdfTable(
//           title: 'البيع بالمهلة اجمالاً',
//           headers: [
//             'المدفوع اجمالاً',
//             'الباقي اجمالاً',
//             'المستحق اجمالاً',
//             'الخصم اجمالاً',
//             'الربح اجمالاً',
//             'الجميع',
//           ],
//           data: [
//             [
//               totalPaid.toStringAsFixed(2),
//               totalRemaining.toStringAsFixed(2),
//               totalDue.toStringAsFixed(2),
//               totalDiscount.toStringAsFixed(2),
//               totalProfit.toStringAsFixed(2),
//               totalAll.toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.indigo,
//         ),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPdfCashTable(Map<String, dynamic> data) {
//     return _buildPdfTable(
//       title: 'البيع النقدي',
//       headers: ['صافي الشراء', 'صافي البيع', 'الربح'],
//       data: [
//         [
//           data['netPurchase'].toStringAsFixed(2),
//           data['netSale'].toStringAsFixed(2),
//           data['profit'].toStringAsFixed(2),
//         ],
//       ],
//       headerColor: PdfColors.deepOrange,
//     );
//   }

//   pdfLib.Widget _buildPdfTotalSalesTable(
//     Map<String, dynamic> activeInstallments,
//     Map<String, dynamic> endedInstallments,
//     Map<String, dynamic> activeGracePeriods,
//     Map<String, dynamic> endedGracePeriods,
//     Map<String, dynamic> cashData,
//   ) {
//     // حساب إجماليات الأقساط
//     double installmentsPaid =
//         activeInstallments['paid'] + endedInstallments['paid'];
//     double installmentsRemaining =
//         activeInstallments['remaining'] + endedInstallments['remaining'];
//     double installmentsDue =
//         activeInstallments['due'] + endedInstallments['due'];
//     double installmentsDiscount =
//         activeInstallments['discount'] + endedInstallments['discount'];
//     double installmentsProfit =
//         activeInstallments['profit'] + endedInstallments['profit'];
//     double installmentsAll =
//         activeInstallments['all'] + endedInstallments['all'];

//     // حساب إجماليات المهلة
//     double gracePeriodsPaid =
//         activeGracePeriods['paid'] + endedGracePeriods['paid'];
//     double gracePeriodsRemaining =
//         activeGracePeriods['remaining'] + endedGracePeriods['remaining'];
//     double gracePeriodsDue =
//         activeGracePeriods['due'] + endedGracePeriods['due'];
//     double gracePeriodsDiscount =
//         activeGracePeriods['discount'] + endedGracePeriods['discount'];
//     double gracePeriodsProfit =
//         activeGracePeriods['profit'] + endedGracePeriods['profit'];
//     double gracePeriodsAll =
//         activeGracePeriods['all'] + endedGracePeriods['all'];

//     // حساب إجماليات النقدي
//     double cashNetSale = cashData['netSale'];
//     double cashProfit = cashData['profit'];

//     // حساب الإجماليات الكلية
//     double totalPaid = installmentsPaid + gracePeriodsPaid + cashNetSale;
//     double totalRemaining = installmentsRemaining + gracePeriodsRemaining;
//     double totalDue = installmentsDue + gracePeriodsDue;
//     double totalDiscount = installmentsDiscount + gracePeriodsDiscount;
//     double totalProfit = installmentsProfit + gracePeriodsProfit + cashProfit;
//     double totalAll = installmentsAll + gracePeriodsAll;

//     return _buildPdfTable(
//       title: 'جميع البيوع',
//       headers: [
//         'المدفوع اجمالاً',
//         'الباقي اجمالاً',
//         'المستحق اجمالاً',
//         'الخصم اجمالاً',
//         'الربح اجمالاً',
//         'الجميع',
//       ],
//       data: [
//         [
//           totalPaid.toStringAsFixed(2),
//           totalRemaining.toStringAsFixed(2),
//           totalDue.toStringAsFixed(2),
//           totalDiscount.toStringAsFixed(2),
//           totalProfit.toStringAsFixed(2),
//           totalAll.toStringAsFixed(2),
//         ],
//       ],
//       headerColor: PdfColors.deepPurple,
//     );
//   }

//   pdfLib.Widget _buildPdfSalesTables(Map<String, dynamic> data) {
//     return pdfLib.Column(
//       children: [
//         _buildPdfTable(
//           title: 'المبيعات',
//           headers: [
//             'عدد السيارات',
//             'السعر',
//             'عدد العقارات',
//             'السعر',
//             'عدد الجوالات',
//             'السعر',
//             'عدد البطاقات',
//             'السعر',
//           ],
//           data: [
//             [
//               data['carsCount'].toString(),
//               data['carsTotal'].toStringAsFixed(2),
//               data['homesCount'].toString(),
//               data['homesTotal'].toStringAsFixed(2),
//               data['phonesCount'].toString(),
//               data['phonesTotal'].toStringAsFixed(2),
//               data['idsCount'].toString(),
//               data['idsTotal'].toStringAsFixed(2),
//             ],
//           ],
//           headerColor: PdfColors.pink,
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(255, 238, 233, 233),
//       appBar: AppBar(
//         title: const Text(
//           'الملخص',
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             color: Colors.yellow,
//             fontSize: 30,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade900,
//         iconTheme: const IconThemeData(color: Colors.white),
//         centerTitle: true,
//       ),
//       drawer: const DrawerMenu(),
//       body: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           children: [
//             Text(
//               '📊 ملخص الحسابات',
//               style: TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue.shade900,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 20),

//             Expanded(
//               child: SingleChildScrollView(
//                 controller: _scrollController,
//                 child: Center(
//                   child: Column(
//                     children: [
//                       InstallmentSummaryTable(
//                         color: tableBodyColors[0],
//                         headerColor: tableHeaderColors[0],
//                         isEnded: false,
//                       ),
//                       const SizedBox(height: 20),
//                       InstallmentSummaryTable(
//                         color: tableBodyColors[1],
//                         headerColor: tableHeaderColors[1],
//                         isEnded: true,
//                       ),
//                       const SizedBox(height: 20),
//                       TotalInstallmentSummaryTable(
//                         color: tableBodyColors[2],
//                         headerColor: tableHeaderColors[2],
//                       ),
//                       const SizedBox(height: 20),
//                       GracePeriodSummaryTable(
//                         color: tableBodyColors[3],
//                         headerColor: tableHeaderColors[3],
//                         isEnded: false,
//                       ),
//                       const SizedBox(height: 20),
//                       GracePeriodSummaryTable(
//                         color: tableBodyColors[4],
//                         headerColor: tableHeaderColors[4],
//                         isEnded: true,
//                       ),
//                       const SizedBox(height: 20),
//                       TotalGracePeriodSummaryTable(
//                         color: tableBodyColors[5],
//                         headerColor: tableHeaderColors[5],
//                       ),
//                       const SizedBox(height: 20),
//                       CashTableWidget(
//                         color: tableBodyColors[6],
//                         headerColor: tableHeaderColors[6],
//                       ),
//                       const SizedBox(height: 20),
//                       TotalSalesTableWidget(
//                         color: tableBodyColors[7],
//                         headerColor: tableHeaderColors[7],
//                       ),
//                       const SizedBox(height: 20),
//                       SalesTableWidget(
//                         color: tableBodyColors[8],
//                         headerColor: tableHeaderColors[8],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: Padding(
//         padding: const EdgeInsets.only(bottom: 50),
//         child: FloatingActionButton(
//           mini: true,
//           onPressed: _generateSummaryPdf,
//           backgroundColor: Colors.red,
//           child:
//               _isGeneratingPdf
//                   ? const CircularProgressIndicator(color: Colors.white)
//                   : const Icon(Icons.picture_as_pdf, color: Colors.white),
//         ),
//       ),
//     );
//   }
// }

// class GracePeriodSummaryTable extends StatefulWidget {
//   final Color color;
//   final Color headerColor;
//   final bool isEnded;

//   const GracePeriodSummaryTable({
//     super.key,
//     required this.color,
//     required this.headerColor,
//     this.isEnded = false,
//   });

//   @override
//   _GracePeriodSummaryTableState createState() =>
//       _GracePeriodSummaryTableState();
// }

// class _GracePeriodSummaryTableState extends State<GracePeriodSummaryTable> {
//   double totalPaid = 0;
//   double totalRemaining = 0;
//   double totalDue = 0;
//   double totalDiscount = 0;
//   double totalProfit = 0;
//   double totalAll = 0;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchGracePeriodData();
//   }

//   Future<void> _fetchGracePeriodData() async {
//     try {
//       String collectionName = widget.isEnded ? 'ex_grace' : 'grace_periods';

//       QuerySnapshot snapshot =
//           await FirebaseFirestore.instance.collection(collectionName).get();

//       double paid = 0;
//       double remaining = 0;
//       double due = 0;
//       double discount = 0;
//       double profit = 0;

//       for (var doc in snapshot.docs) {
//         var data = doc.data() as Map<String, dynamic>;
//         paid += data['total_paid'] ?? 0;
//         remaining += data['total_remaining'] ?? 0;
//         due += data['total_due'] ?? 0;
//         discount += data['discount'] ?? 0;
//         profit += data['total_profit'] ?? 0;
//       }

//       setState(() {
//         totalPaid = paid;
//         totalRemaining = remaining;
//         totalDue = due;
//         totalDiscount = discount;
//         totalProfit = profit;
//         totalAll = paid + remaining;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('حدث خطأ في جلب بيانات المهلة: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: widget.headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: Text(
//             widget.isEnded ? 'البيع بالمهلة (المنتهي)' : 'البيع بالمهلة',
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: widget.color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(140),
//               1: FixedColumnWidth(140),
//               2: FixedColumnWidth(140),
//               3: FixedColumnWidth(140),
//               4: FixedColumnWidth(140),
//               5: FixedColumnWidth(140),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(
//                   color: widget.headerColor.withOpacity(0.8),
//                 ),
//                 children: [
//                   _buildHeaderCell('المدفوع اجمالاً'),
//                   _buildHeaderCell('الباقي اجمالاً'),
//                   _buildHeaderCell('المستحق اجمالاً'),
//                   _buildHeaderCell('الخصم اجمالاً'),
//                   _buildHeaderCell('الربح اجمالاً'),
//                   _buildHeaderCell('الجميع'),
//                 ],
//               ),
//               if (isLoading)
//                 TableRow(
//                   children: List.generate(
//                     6,
//                     (index) => _buildCell('جاري التحميل...', false),
//                   ),
//                 )
//               else
//                 TableRow(
//                   children: [
//                     _buildCell(_formatNumber(totalPaid)),
//                     _buildCell(_formatNumber(totalRemaining)),
//                     _buildCell(_formatNumber(totalDue)),
//                     _buildCell(_formatNumber(totalDiscount)),
//                     _buildCell(_formatNumber(totalProfit)),
//                     _buildCell(_formatNumber(totalAll)),
//                     // _buildCell(totalPaid.toStringAsFixed(2)),
//                     // _buildCell(totalRemaining.toStringAsFixed(2)),
//                     // _buildCell(totalDue.toStringAsFixed(2)),
//                     // _buildCell(totalDiscount.toStringAsFixed(2)),
//                     // _buildCell(totalProfit.toStringAsFixed(2)),
//                     // _buildCell(totalAll.toStringAsFixed(2)),
//                   ],
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildCell(String text, [bool isHeader = false]) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: isHeader ? 14 : 14,
//               fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
//               color: isHeader ? Colors.black : Colors.black87,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class TotalGracePeriodSummaryTable extends StatelessWidget {
//   final Color color;
//   final Color headerColor;

//   const TotalGracePeriodSummaryTable({
//     super.key,
//     required this.color,
//     required this.headerColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder(
//       future: Future.wait([
//         FirebaseFirestore.instance.collection('grace_periods').get(),
//         FirebaseFirestore.instance.collection('ex_grace').get(),
//       ]),
//       builder: (context, AsyncSnapshot<List<QuerySnapshot>> snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return _buildLoadingTable();
//         }

//         if (snapshot.hasError) {
//           return _buildErrorTable(snapshot.error.toString());
//         }

//         // حساب إجماليات المهلة النشطة
//         double activePaid = 0;
//         double activeRemaining = 0;
//         double activeDue = 0;
//         double activeDiscount = 0;
//         double activeProfit = 0;

//         for (var doc in snapshot.data![0].docs) {
//           var data = doc.data() as Map<String, dynamic>;
//           activePaid += data['total_paid'] ?? 0;
//           activeRemaining += data['total_remaining'] ?? 0;
//           activeDue += data['total_due'] ?? 0;
//           activeDiscount += data['discount'] ?? 0;
//           activeProfit += data['total_profit'] ?? 0;
//         }

//         // حساب إجماليات المهلة المنتهية
//         double endedPaid = 0;
//         double endedRemaining = 0;
//         double endedDue = 0;
//         double endedDiscount = 0;
//         double endedProfit = 0;

//         for (var doc in snapshot.data![1].docs) {
//           var data = doc.data() as Map<String, dynamic>;
//           endedPaid += data['total_paid'] ?? 0;
//           endedRemaining += data['total_remaining'] ?? 0;
//           endedDue += data['total_due'] ?? 0;
//           endedDiscount += data['discount'] ?? 0;
//           endedProfit += data['total_profit'] ?? 0;
//         }

//         // حساب الإجماليات الكلية
//         double totalPaid = activePaid + endedPaid;
//         double totalRemaining = activeRemaining + endedRemaining;
//         double totalDue = activeDue + endedDue;
//         double totalDiscount = activeDiscount + endedDiscount;
//         double totalProfit = activeProfit + endedProfit;
//         double totalAll = totalPaid + totalRemaining;

//         return Column(
//           children: [
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//               decoration: BoxDecoration(
//                 color: headerColor,
//                 borderRadius: const BorderRadius.vertical(
//                   top: Radius.circular(8),
//                 ),
//               ),
//               child: const Text(
//                 'البيع بالمهلة اجمالاً',
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             Container(
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: color,
//                 borderRadius: const BorderRadius.vertical(
//                   bottom: Radius.circular(8),
//                 ),
//                 border: Border.all(color: Colors.black, width: 2.2),
//               ),
//               child: Table(
//                 border: TableBorder.all(color: Colors.black, width: 1.8),
//                 columnWidths: const {
//                   0: FixedColumnWidth(140),
//                   1: FixedColumnWidth(140),
//                   2: FixedColumnWidth(140),
//                   3: FixedColumnWidth(140),
//                   4: FixedColumnWidth(140),
//                   5: FixedColumnWidth(140),
//                 },
//                 children: [
//                   TableRow(
//                     decoration: BoxDecoration(
//                       color: headerColor.withOpacity(0.8),
//                     ),
//                     children: [
//                       _buildHeaderCell('المدفوع اجمالاً'),
//                       _buildHeaderCell('الباقي اجمالاً'),
//                       _buildHeaderCell('المستحق اجمالاً'),
//                       _buildHeaderCell('الخصم اجمالاً'),
//                       _buildHeaderCell('الربح اجمالاً'),
//                       _buildHeaderCell('الجميع'),
//                     ],
//                   ),
//                   TableRow(
//                     children: [
//                       _buildCell(_formatNumber(totalPaid)),
//                       _buildCell(_formatNumber(totalRemaining)),
//                       _buildCell(_formatNumber(totalDue)),
//                       _buildCell(_formatNumber(totalDiscount)),
//                       _buildCell(_formatNumber(totalProfit)),
//                       _buildCell(_formatNumber(totalAll)),
//                       // _buildCell(totalPaid.toStringAsFixed(2)),
//                       // _buildCell(totalRemaining.toStringAsFixed(2)),
//                       // _buildCell(totalDue.toStringAsFixed(2)),
//                       // _buildCell(totalDiscount.toStringAsFixed(2)),
//                       // _buildCell(totalProfit.toStringAsFixed(2)),
//                       // _buildCell(totalAll.toStringAsFixed(2)),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildLoadingTable() {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'البيع بالمهلة اجمالاً',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(140),
//               1: FixedColumnWidth(140),
//               2: FixedColumnWidth(140),
//               3: FixedColumnWidth(140),
//               4: FixedColumnWidth(140),
//               5: FixedColumnWidth(140),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(color: headerColor.withOpacity(0.8)),
//                 children: List.generate(6, (index) => _buildHeaderCell('...')),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildErrorTable(String error) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'البيع بالمهلة اجمالاً',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Center(
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Text('خطأ في جلب البيانات: $error'),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontSize: 14,
//               fontFamily: 'Amiri',
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               color: Colors.black,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class InstallmentSummaryTable extends StatefulWidget {
//   final Color color;
//   final Color headerColor;
//   final bool isEnded;

//   const InstallmentSummaryTable({
//     super.key,
//     required this.color,
//     required this.headerColor,
//     this.isEnded = false,
//   });

//   @override
//   _InstallmentSummaryTableState createState() =>
//       _InstallmentSummaryTableState();
// }

// class _InstallmentSummaryTableState extends State<InstallmentSummaryTable> {
//   double totalInstallments = 0;
//   double totalPaid = 0;
//   double totalRemaining = 0;
//   double totalDue = 0;
//   double totalDiscount = 0;
//   double totalProfit = 0;
//   double totalAll = 0;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchInstallmentData();
//   }

//   Future<void> _fetchInstallmentData() async {
//     try {
//       String collectionName =
//           widget.isEnded ? 'ex_installments' : 'installments';

//       QuerySnapshot snapshot =
//           await FirebaseFirestore.instance.collection(collectionName).get();

//       double installments = 0;
//       double paid = 0;
//       double remaining = 0;
//       double due = 0;
//       double discount = 0;
//       double profit = 0;

//       for (var doc in snapshot.docs) {
//         var data = doc.data() as Map<String, dynamic>;
//         installments += (data['monthly_installment'] ?? 0);
//         paid += data['total_paid'] ?? 0;
//         remaining += data['total_remaining'] ?? 0;
//         due += data['total_due'] ?? 0;
//         discount += data['discount'] ?? 0;
//         profit += data['total_profit'] ?? 0;
//       }

//       setState(() {
//         totalInstallments = installments;
//         totalPaid = paid;
//         totalRemaining = remaining;
//         totalDue = due;
//         totalDiscount = discount;
//         totalProfit = profit;
//         totalAll = paid + remaining;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في جلب البيانات: $e')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: widget.headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: Text(
//             widget.isEnded ? 'البيع بالأقساط (المنتهي)' : 'البيع بالأقساط',
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: widget.color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(120),
//               1: FixedColumnWidth(120),
//               2: FixedColumnWidth(120),
//               3: FixedColumnWidth(120),
//               4: FixedColumnWidth(120),
//               5: FixedColumnWidth(120),
//               6: FixedColumnWidth(120),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(
//                   color: widget.headerColor.withOpacity(0.8),
//                 ),
//                 children: [
//                   _buildHeaderCell('اجمالي الأقساط'),
//                   _buildHeaderCell('المدفوع اجمالاً'),
//                   _buildHeaderCell('الباقي اجمالاً'),
//                   _buildHeaderCell('المستحق اجمالاً'),
//                   _buildHeaderCell('الخصم اجمالاً'),
//                   _buildHeaderCell('الربح اجمالاً'),
//                   _buildHeaderCell('الجميع'),
//                 ],
//               ),
//               if (isLoading)
//                 TableRow(
//                   children: List.generate(
//                     7,
//                     (index) => _buildCell('جاري التحميل...', false),
//                   ),
//                 )
//               else
//                 TableRow(
//                   children: [
//                     _buildCell(_formatNumber(totalInstallments)),
//                     _buildCell(_formatNumber(totalPaid)),
//                     _buildCell(_formatNumber(totalRemaining)),
//                     _buildCell(_formatNumber(totalDue)),
//                     _buildCell(_formatNumber(totalDiscount)),
//                     _buildCell(_formatNumber(totalProfit)),
//                     _buildCell(_formatNumber(totalAll)),
//                     // _buildCell(totalInstallments.toStringAsFixed(2)),
//                     // _buildCell(totalPaid.toStringAsFixed(2)),
//                     // _buildCell(totalRemaining.toStringAsFixed(2)),
//                     // _buildCell(totalDue.toStringAsFixed(2)),
//                     // _buildCell(totalDiscount.toStringAsFixed(2)),
//                     // _buildCell(totalProfit.toStringAsFixed(2)),
//                     // _buildCell(totalAll.toStringAsFixed(2)),
//                   ],
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildCell(String text, [bool isHeader = false]) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Amiri',

//               fontSize: isHeader ? 14 : 14,
//               fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
//               color: isHeader ? Colors.black : Colors.black87,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// String _formatNumber(dynamic value) {
//   try {
//     final number =
//         value is num ? value : double.tryParse(value.toString()) ?? 0;
//     return NumberFormat.decimalPattern('ar').format(number);
//   } catch (e) {
//     return '0';
//   }
// }

// class TotalInstallmentSummaryTable extends StatelessWidget {
//   final Color color;
//   final Color headerColor;

//   const TotalInstallmentSummaryTable({
//     super.key,
//     required this.color,
//     required this.headerColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder(
//       future: Future.wait([
//         FirebaseFirestore.instance.collection('installments').get(),
//         FirebaseFirestore.instance.collection('ex_installments').get(),
//       ]),
//       builder: (context, AsyncSnapshot<List<QuerySnapshot>> snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return _buildLoadingTable();
//         }

//         if (snapshot.hasError) {
//           return _buildErrorTable(snapshot.error.toString());
//         }

//         // حساب إجماليات الأقساط النشطة
//         double activeInstallments = 0;
//         double activePaid = 0;
//         double activeRemaining = 0;
//         double activeDue = 0;
//         double activeDiscount = 0;
//         double activeProfit = 0;

//         for (var doc in snapshot.data![0].docs) {
//           var data = doc.data() as Map<String, dynamic>;
//           activeInstallments += (data['monthly_installment'] ?? 0);
//           activePaid += data['total_paid'] ?? 0;
//           activeRemaining += data['total_remaining'] ?? 0;
//           activeDue += data['total_due'] ?? 0;
//           activeDiscount += data['discount'] ?? 0;
//           activeProfit += data['total_profit'] ?? 0;
//         }

//         // حساب إجماليات الأقساط المنتهية
//         double endedInstallments = 0;
//         double endedPaid = 0;
//         double endedRemaining = 0;
//         double endedDue = 0;
//         double endedDiscount = 0;
//         double endedProfit = 0;

//         for (var doc in snapshot.data![1].docs) {
//           var data = doc.data() as Map<String, dynamic>;
//           endedInstallments += (data['monthly_installment'] ?? 0);
//           endedPaid += data['total_paid'] ?? 0;
//           endedRemaining += data['total_remaining'] ?? 0;
//           endedDue += data['total_due'] ?? 0;
//           endedDiscount += data['discount'] ?? 0;
//           endedProfit += data['total_profit'] ?? 0;
//         }

//         // حساب الإجماليات الكلية
//         double totalInstallments = activeInstallments + endedInstallments;
//         double totalPaid = activePaid + endedPaid;
//         double totalRemaining = activeRemaining + endedRemaining;
//         double totalDue = activeDue + endedDue;
//         double totalDiscount = activeDiscount + endedDiscount;
//         double totalProfit = activeProfit + endedProfit;
//         double totalAll = totalPaid + totalRemaining;

//         return Column(
//           children: [
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//               decoration: BoxDecoration(
//                 color: headerColor,
//                 borderRadius: const BorderRadius.vertical(
//                   top: Radius.circular(8),
//                 ),
//               ),
//               child: const Text(
//                 'البيع بالأقساط اجمالاً',
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             Container(
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: color,
//                 borderRadius: const BorderRadius.vertical(
//                   bottom: Radius.circular(8),
//                 ),
//                 border: Border.all(color: Colors.black, width: 2.2),
//               ),
//               child: Table(
//                 border: TableBorder.all(color: Colors.black, width: 1.8),
//                 columnWidths: const {
//                   0: FixedColumnWidth(120),
//                   1: FixedColumnWidth(120),
//                   2: FixedColumnWidth(120),
//                   3: FixedColumnWidth(120),
//                   4: FixedColumnWidth(120),
//                   5: FixedColumnWidth(120),
//                   6: FixedColumnWidth(120),
//                 },
//                 children: [
//                   TableRow(
//                     decoration: BoxDecoration(
//                       color: headerColor.withOpacity(0.8),
//                     ),
//                     children: [
//                       _buildHeaderCell('اجمالي الأقساط'),
//                       _buildHeaderCell('المدفوع اجمالاً'),
//                       _buildHeaderCell('الباقي اجمالاً'),
//                       _buildHeaderCell('المستحق اجمالاً'),
//                       _buildHeaderCell('الخصم اجمالاً'),
//                       _buildHeaderCell('الربح اجمالاً'),
//                       _buildHeaderCell('الجميع'),
//                     ],
//                   ),
//                   TableRow(
//                     children: [
//                       _buildCell(_formatNumber(totalInstallments)),
//                       _buildCell(_formatNumber(totalPaid)),
//                       _buildCell(_formatNumber(totalRemaining)),
//                       _buildCell(_formatNumber(totalDue)),
//                       _buildCell(_formatNumber(totalDiscount)),
//                       _buildCell(_formatNumber(totalProfit)),
//                       _buildCell(_formatNumber(totalAll)),
//                       // _buildCell(totalInstallments.toStringAsFixed(2)),
//                       // _buildCell(totalPaid.toStringAsFixed(2)),
//                       // _buildCell(totalRemaining.toStringAsFixed(2)),
//                       // _buildCell(totalDue.toStringAsFixed(2)),
//                       // _buildCell(totalDiscount.toStringAsFixed(2)),
//                       // _buildCell(totalProfit.toStringAsFixed(2)),
//                       // _buildCell(totalAll.toStringAsFixed(2)),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildLoadingTable() {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'البيع بالأقساط اجمالاً',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(120),
//               1: FixedColumnWidth(120),
//               2: FixedColumnWidth(120),
//               3: FixedColumnWidth(120),
//               4: FixedColumnWidth(120),
//               5: FixedColumnWidth(120),
//               6: FixedColumnWidth(120),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(color: headerColor.withOpacity(0.8)),
//                 children: List.generate(7, (index) => _buildHeaderCell('...')),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildErrorTable(String error) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'البيع بالأقساط اجمالاً',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Center(
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Text('خطأ في جلب البيانات: $error'),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               color: Colors.black,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class CashTableWidget extends StatefulWidget {
//   final Color color;
//   final Color headerColor;

//   const CashTableWidget({
//     super.key,
//     required this.color,
//     required this.headerColor,
//   });

//   @override
//   _CashTableWidgetState createState() => _CashTableWidgetState();
// }

// class _CashTableWidgetState extends State<CashTableWidget> {
//   double totalNetPurchase = 0;
//   double totalNetSale = 0;
//   double totalProfit = 0;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchCashData();
//   }

//   Future<void> _fetchCashData() async {
//     try {
//       QuerySnapshot snapshot =
//           await FirebaseFirestore.instance.collection('cash').get();

//       double netPurchase = 0;
//       double netSale = 0;

//       for (var doc in snapshot.docs) {
//         var data = doc.data() as Map<String, dynamic>;
//         netPurchase += data['net_purchase'] ?? 0;
//         netSale += data['net_sale'] ?? 0;
//       }

//       setState(() {
//         totalNetPurchase = netPurchase;
//         totalNetSale = netSale;
//         totalProfit = netSale - netPurchase;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('حدث خطأ في جلب بيانات النقدي: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: widget.headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'البيع النقدي',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: widget.color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(280),
//               1: FixedColumnWidth(280),
//               2: FixedColumnWidth(280),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(
//                   color: widget.headerColor.withOpacity(0.8),
//                 ),
//                 children: [
//                   _buildHeaderCell('صافي الشراء'),
//                   _buildHeaderCell('صافي البيع'),
//                   _buildHeaderCell('الربح'),
//                 ],
//               ),
//               if (isLoading)
//                 TableRow(
//                   children: List.generate(
//                     3,
//                     (index) => _buildCell('جاري التحميل...', false),
//                   ),
//                 )
//               else
//                 TableRow(
//                   children: [
//                     _buildCell(_formatNumber(totalNetPurchase)),
//                     _buildCell(_formatNumber(totalNetSale)),
//                     _buildCell(_formatNumber(totalProfit)),

//                     // _buildCell(totalNetPurchase.toStringAsFixed(2)),
//                     // _buildCell(totalNetSale.toStringAsFixed(2)),
//                     // _buildCell(totalProfit.toStringAsFixed(2)),
//                   ],
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildCell(String text, [bool isHeader = false]) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Amiri',

//               fontSize: isHeader ? 14 : 14,
//               fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
//               color: isHeader ? Colors.black : Colors.black87,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class TotalSalesTableWidget extends StatefulWidget {
//   final Color color;
//   final Color headerColor;

//   const TotalSalesTableWidget({
//     super.key,
//     required this.color,
//     required this.headerColor,
//   });

//   @override
//   _TotalSalesTableWidgetState createState() => _TotalSalesTableWidgetState();
// }

// class _TotalSalesTableWidgetState extends State<TotalSalesTableWidget> {
//   double totalPaid = 0;
//   double totalRemaining = 0;
//   double totalDue = 0;
//   double totalDiscount = 0;
//   double totalProfit = 0;
//   double totalAll = 0;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAllData();
//   }

//   Future<void> _fetchAllData() async {
//     try {
//       // 1. جلب بيانات الأقساط (النشطة + المنتهية)
//       final installmentsSnapshots = await Future.wait([
//         FirebaseFirestore.instance.collection('installments').get(),
//         FirebaseFirestore.instance.collection('ex_installments').get(),
//       ]);

//       // 2. جلب بيانات المهلة (النشطة + المنتهية)
//       final gracePeriodsSnapshots = await Future.wait([
//         FirebaseFirestore.instance.collection('grace_periods').get(),
//         FirebaseFirestore.instance.collection('ex_grace').get(),
//       ]);

//       // 3. جلب بيانات النقدي
//       final cashSnapshot =
//           await FirebaseFirestore.instance.collection('cash').get();

//       // حساب إجماليات الأقساط (النشطة + المنتهية)
//       double installmentsPaid = 0;
//       double installmentsRemaining = 0;
//       double installmentsDue = 0;
//       double installmentsDiscount = 0;
//       double installmentsProfit = 0;
//       double installmentsAll = 0;

//       for (var snapshot in installmentsSnapshots) {
//         for (var doc in snapshot.docs) {
//           final data = doc.data() as Map<String, dynamic>;
//           installmentsPaid += data['total_paid'] ?? 0;
//           installmentsRemaining += data['total_remaining'] ?? 0;
//           installmentsDue += data['total_due'] ?? 0;
//           installmentsDiscount += data['discount'] ?? 0;
//           installmentsProfit += data['total_profit'] ?? 0;
//         }
//       }
//       installmentsAll = installmentsPaid + installmentsRemaining;

//       // حساب إجماليات المهلة (النشطة + المنتهية)
//       double gracePeriodsPaid = 0;
//       double gracePeriodsRemaining = 0;
//       double gracePeriodsDue = 0;
//       double gracePeriodsDiscount = 0;
//       double gracePeriodsProfit = 0;
//       double gracePeriodsAll = 0;

//       for (var snapshot in gracePeriodsSnapshots) {
//         for (var doc in snapshot.docs) {
//           final data = doc.data() as Map<String, dynamic>;
//           gracePeriodsPaid += data['total_paid'] ?? 0;
//           gracePeriodsRemaining += data['total_remaining'] ?? 0;
//           gracePeriodsDue += data['total_due'] ?? 0;
//           gracePeriodsDiscount += data['discount'] ?? 0;
//           gracePeriodsProfit += data['total_profit'] ?? 0;
//         }
//       }
//       gracePeriodsAll = gracePeriodsPaid + gracePeriodsRemaining;

//       // حساب إجماليات النقدي
//       double cashNetSale = 0;
//       double cashProfit = 0;

//       for (var doc in cashSnapshot.docs) {
//         final data = doc.data() as Map<String, dynamic>;
//         cashNetSale += data['net_sale'] ?? 0;
//         cashProfit += (data['net_sale'] ?? 0) - (data['net_purchase'] ?? 0);
//       }

//       // تطبيق القواعد الحسابية الصحيحة لجدول "جميع البيوع"
//       setState(() {
//         totalPaid =
//             installmentsPaid +
//             gracePeriodsPaid +
//             cashNetSale; // ✅ المدفوع = (أقساط + مهلة + نقدي)
//         totalRemaining =
//             installmentsRemaining +
//             gracePeriodsRemaining; // ✅ الباقي = (أقساط + مهلة)
//         totalDue =
//             installmentsDue + gracePeriodsDue; // ✅ المستحق = (أقساط + مهلة)
//         totalDiscount =
//             installmentsDiscount +
//             gracePeriodsDiscount; // ✅ الخصم = (أقساط + مهلة)
//         totalProfit =
//             installmentsProfit +
//             gracePeriodsProfit +
//             cashProfit; // ✅ الربح = (أقساط + مهلة + نقدي)
//         totalAll =
//             installmentsAll + gracePeriodsAll; // ✅ الجميع = (أقساط + مهلة)
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في جلب البيانات: $e')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: widget.headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'جميع البيوع',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: widget.color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(140),
//               1: FixedColumnWidth(140),
//               2: FixedColumnWidth(140),
//               3: FixedColumnWidth(140),
//               4: FixedColumnWidth(140),
//               5: FixedColumnWidth(140),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(
//                   color: widget.headerColor.withOpacity(0.8),
//                 ),
//                 children: [
//                   _buildHeaderCell('المدفوع اجمالاً'),
//                   _buildHeaderCell('الباقي اجمالاً'),
//                   _buildHeaderCell('المستحق اجمالاً'),
//                   _buildHeaderCell('الخصم اجمالاً'),
//                   _buildHeaderCell('الربح اجمالاً'),
//                   _buildHeaderCell('الجميع'),
//                 ],
//               ),
//               if (isLoading)
//                 TableRow(
//                   children: List.generate(
//                     6,
//                     (index) => _buildCell('جاري التحميل...', false),
//                   ),
//                 )
//               else
//                 TableRow(
//                   children: [
//                     _buildCell(_formatNumber(totalPaid)),
//                     _buildCell(_formatNumber(totalRemaining)),
//                     _buildCell(_formatNumber(totalDue)),
//                     _buildCell(_formatNumber(totalDiscount)),
//                     _buildCell(_formatNumber(totalProfit)),
//                     _buildCell(_formatNumber(totalAll)),
//                     // _buildCell(totalPaid.toStringAsFixed(2)),
//                     // _buildCell(totalRemaining.toStringAsFixed(2)),
//                     // _buildCell(totalDue.toStringAsFixed(2)),
//                     // _buildCell(totalDiscount.toStringAsFixed(2)),
//                     // _buildCell(totalProfit.toStringAsFixed(2)),
//                     // _buildCell(totalAll.toStringAsFixed(2)),
//                   ],
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildCell(String text, [bool isHeader = false]) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         child: Center(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Amiri',

//               fontSize: isHeader ? 14 : 14,
//               fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
//               color: isHeader ? Colors.black : Colors.black87,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class SalesTableWidget extends StatefulWidget {
//   final Color color;
//   final Color headerColor;

//   const SalesTableWidget({
//     super.key,
//     required this.color,
//     required this.headerColor,
//   });

//   @override
//   _SalesTableWidgetState createState() => _SalesTableWidgetState();
// }

// class _SalesTableWidgetState extends State<SalesTableWidget> {
//   int carsCount = 0;
//   double carsTotal = 0;
//   int homesCount = 0;
//   double homesTotal = 0;
//   int phonesCount = 0;
//   double phonesTotal = 0;
//   int idsCount = 0;
//   double idsTotal = 0;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAllData();
//   }

//   Future<void> _fetchAllData() async {
//     try {
//       // جلب بيانات السيارات من sold_cars
//       var carsSnapshot =
//           await FirebaseFirestore.instance.collection('sold_cars').get();

//       // جلب بيانات العقارات من sold_homes
//       var homesSnapshot =
//           await FirebaseFirestore.instance.collection('sold_homes').get();

//       // جلب بيانات الجوالات من sold_phones
//       var phonesSnapshot =
//           await FirebaseFirestore.instance.collection('sold_phones').get();

//       // جلب بيانات البطاقات من sold_ids
//       var idsSnapshot =
//           await FirebaseFirestore.instance.collection('sold_ids').get();

//       // حساب إجماليات السيارات
//       carsCount = carsSnapshot.docs.fold(0, (sum, doc) {
//         return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
//       });
//       carsTotal = carsSnapshot.docs.fold(0.0, (sum, doc) {
//         return sum +
//             (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
//       });

//       // حساب إجماليات العقارات
//       homesCount = homesSnapshot.docs.fold(0, (sum, doc) {
//         return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
//       });
//       homesTotal = homesSnapshot.docs.fold(0.0, (sum, doc) {
//         return sum +
//             (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
//       });

//       // حساب إجماليات الجوالات
//       phonesCount = phonesSnapshot.docs.fold(0, (sum, doc) {
//         return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
//       });
//       phonesTotal = phonesSnapshot.docs.fold(0.0, (sum, doc) {
//         return sum +
//             (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
//       });

//       // حساب إجماليات البطاقات
//       idsCount = idsSnapshot.docs.fold(0, (sum, doc) {
//         return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
//       });
//       idsTotal = idsSnapshot.docs.fold(0.0, (sum, doc) {
//         return sum +
//             (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
//       });

//       setState(() {
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('حدث خطأ في جلب بيانات المبيعات: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//           decoration: BoxDecoration(
//             color: widget.headerColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
//           ),
//           child: const Text(
//             'المبيعات',
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//         Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: widget.color,
//             borderRadius: const BorderRadius.vertical(
//               bottom: Radius.circular(8),
//             ),
//             border: Border.all(color: Colors.black, width: 2.2),
//           ),
//           child: Table(
//             border: TableBorder.all(color: Colors.black, width: 1.8),
//             columnWidths: const {
//               0: FixedColumnWidth(120),
//               1: FixedColumnWidth(120),
//               2: FixedColumnWidth(120),
//               3: FixedColumnWidth(120),
//               4: FixedColumnWidth(120),
//               5: FixedColumnWidth(120),
//               6: FixedColumnWidth(120),
//               7: FixedColumnWidth(120),
//             },
//             children: [
//               TableRow(
//                 decoration: BoxDecoration(
//                   color: widget.headerColor.withOpacity(0.8),
//                 ),
//                 children: [
//                   _buildMergedHeaderCell('السيارات'),
//                   _buildEmptyCell(),
//                   _buildMergedHeaderCell('العقارات'),
//                   _buildEmptyCell(),
//                   _buildMergedHeaderCell('الجوالات'),
//                   _buildEmptyCell(),
//                   _buildMergedHeaderCell('البطاقات'),
//                   _buildEmptyCell(),
//                 ],
//               ),
//               TableRow(
//                 children: [
//                   _buildCell('عدد السيارات', true),
//                   _buildCell('السعر', true),
//                   _buildCell('عدد العقارات', true),
//                   _buildCell('السعر', true),
//                   _buildCell('عدد الجوالات', true),
//                   _buildCell('السعر', true),
//                   _buildCell('عدد البطاقات', true),
//                   _buildCell('السعر', true),
//                 ],
//               ),
//               if (isLoading)
//                 TableRow(
//                   children: List.generate(
//                     8,
//                     (index) => _buildCell('جاري التحميل...', false),
//                   ),
//                 )
//               else
//                 TableRow(
//                   children: [
//                     _buildCell(carsCount.toString()),
//                     _buildCell(_formatNumber(carsTotal)),
//                     _buildCell(homesCount.toString()),
//                     _buildCell(_formatNumber(homesTotal)),
//                     _buildCell(phonesCount.toString()),
//                     _buildCell(_formatNumber(phonesTotal)),
//                     _buildCell(idsCount.toString()),
//                     _buildCell(_formatNumber(idsTotal)),

//                     // _buildCell(carsCount.toString()),
//                     // _buildCell(carsTotal.toStringAsFixed(2)),
//                     // _buildCell(homesCount.toString()),
//                     // _buildCell(homesTotal.toStringAsFixed(2)),
//                     // _buildCell(phonesCount.toString()),
//                     // _buildCell(phonesTotal.toStringAsFixed(2)),
//                     // _buildCell(idsCount.toString()),
//                     // _buildCell(idsTotal.toStringAsFixed(2)),
//                   ],
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   TableCell _buildMergedHeaderCell(String text) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           border: const Border(
//             right: BorderSide(color: Colors.white, width: 1.0),
//           ),
//           color: widget.headerColor.withOpacity(0.8),
//         ),
//         child: Center(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   TableCell _buildEmptyCell() {
//     return const TableCell(child: SizedBox.shrink());
//   }

//   TableCell _buildCell(String text, [bool isHeader = false]) {
//     return TableCell(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         color: isHeader ? widget.color.withOpacity(0.9) : widget.color,
//         child: Center(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Amiri',

//               fontSize: isHeader ? 14 : 14,
//               fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
//               color: isHeader ? Colors.black : Colors.black87,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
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

import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/drawer_menu.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  _SummaryScreenState createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  // ألوان خلفيات الجداول
  final List<Color> tableBodyColors = [
    Colors.blue.shade50,
    Colors.green.shade50,
    Colors.green.shade50,
    Colors.orange.shade50,
    Colors.purple.shade50,
    Colors.teal.shade50,
    Colors.indigo.shade50,
    Colors.deepOrange.shade50,
    Colors.cyan.shade50,
    Colors.pink.shade50,
  ];

  // ألوان رؤوس الجداول
  final List<Color> tableHeaderColors = [
    Colors.blue.shade700,
    Colors.green.shade700,
    Colors.orange.shade700,
    Colors.purple.shade700,
    Colors.teal.shade700,
    Colors.indigo.shade700,
    Colors.deepOrange.shade700,
    Colors.cyan.shade700,
    Colors.pink.shade700,
  ];

  final ScrollController _scrollController = ScrollController();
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
      setState(() => _arabicFont = pdfLib.Font.ttf(fontData));
    } catch (e) {
      debugPrint('Failed to load font: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحميل الخط العربي: $e')));
    }
  }

  Future<void> _generateSummaryPdf() async {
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

      // دالة لتنسيق الأرقام
      String _formatNumber(dynamic value) {
        final number =
            value is num ? value : double.tryParse(value.toString()) ?? 0;
        return NumberFormat.decimalPattern('ar').format(number);
      }

      // دالة مساعدة لإنشاء خلايا الجدول
      pdfLib.Widget _buildPdfCell(
        String text, [
        bool isHeader = false,
        int colspan = 1,
      ]) {
        return pdfLib.Container(
          padding: const pdfLib.EdgeInsets.only(top: 8, bottom: 8),
          child: pdfLib.Center(
            child: pdfLib.Text(
              text,
              style: pdfLib.TextStyle(
                fontSize: isHeader ? 10 : 10,
                fontWeight:
                    isHeader
                        ? pdfLib.FontWeight.bold
                        : pdfLib.FontWeight.normal,
                color: isHeader ? PdfColors.white : PdfColors.black,
              ),
              textAlign: pdfLib.TextAlign.center,
            ),
          ),
        );
      }

      // دالة لإنشاء لون فاتح من لون أساسي
      PdfColor _getLightColor(PdfColor baseColor) {
        if (baseColor == PdfColors.blue) return PdfColors.lightBlue;
        if (baseColor == PdfColors.green) return PdfColors.lightGreen;
        if (baseColor == PdfColors.orange) return PdfColors.orangeAccent;
        if (baseColor == PdfColors.purple) return PdfColors.purpleAccent;
        if (baseColor == PdfColors.teal) return PdfColors.teal;
        if (baseColor == PdfColors.indigo) return PdfColors.indigoAccent;
        if (baseColor == PdfColors.deepOrange)
          return PdfColors.deepOrangeAccent;
        if (baseColor == PdfColors.deepPurple)
          return PdfColors.deepPurpleAccent;
        if (baseColor == PdfColors.pink) return PdfColors.pinkAccent;
        return PdfColors
            .grey200; // لون افتراضي إذا لم يتم التعرف على اللون الأساسي
      }

      // دالة مساعدة لإنشاء جداول مطابقة للتطبيق
      pdfLib.Widget _buildMatchingTable(
        String title,
        Map<String, dynamic> data,
        PdfColor color,
        bool isCashTable,
        bool isSalesTable,
      ) {
        final PdfColor lightColor = _getLightColor(color);

        if (isCashTable) {
          return pdfLib.Container(
            margin: const pdfLib.EdgeInsets.only(bottom: 12),
            decoration: pdfLib.BoxDecoration(
              border: pdfLib.Border.all(color: PdfColors.black, width: 2.2),
              borderRadius: pdfLib.BorderRadius.circular(0),
            ),
            child: pdfLib.Column(
              children: [
                // Header
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(12),
                  decoration: pdfLib.BoxDecoration(color: color),
                  child: pdfLib.Text(
                    title,
                    style: pdfLib.TextStyle(
                      fontSize: 14,
                      fontWeight: pdfLib.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                // Table
                pdfLib.Table(
                  border: pdfLib.TableBorder.all(
                    color: PdfColors.black,
                    width: 1.8,
                  ),
                  columnWidths: {
                    0: const pdfLib.FixedColumnWidth(280),
                    1: const pdfLib.FixedColumnWidth(280),
                    2: const pdfLib.FixedColumnWidth(280),
                  },
                  children: [
                    pdfLib.TableRow(
                      decoration: pdfLib.BoxDecoration(color: lightColor),
                      children: [
                        _buildPdfCell('صافي الشراء', true),
                        _buildPdfCell('صافي البيع', true),
                        _buildPdfCell('الربح', true),
                      ],
                    ),
                    pdfLib.TableRow(
                      children: [
                        _buildPdfCell(_formatNumber(data['netPurchase'])),
                        _buildPdfCell(_formatNumber(data['netSale'])),
                        _buildPdfCell(_formatNumber(data['profit'])),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        } else if (isSalesTable) {
          return pdfLib.Container(
            margin: const pdfLib.EdgeInsets.only(bottom: 12),
            decoration: pdfLib.BoxDecoration(
              border: pdfLib.Border.all(color: PdfColors.black, width: 2.2),
              borderRadius: pdfLib.BorderRadius.circular(0),
            ),
            child: pdfLib.Column(
              children: [
                // Header
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(12),
                  decoration: pdfLib.BoxDecoration(color: color),
                  child: pdfLib.Text(
                    title,
                    style: pdfLib.TextStyle(
                      fontSize: 14,
                      fontWeight: pdfLib.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                // Table
                pdfLib.Table(
                  border: pdfLib.TableBorder.all(
                    color: PdfColors.black,
                    width: 1.8,
                  ),
                  columnWidths: {
                    0: const pdfLib.FixedColumnWidth(100),
                    1: const pdfLib.FixedColumnWidth(140),
                    2: const pdfLib.FixedColumnWidth(100),
                    3: const pdfLib.FixedColumnWidth(140),
                    4: const pdfLib.FixedColumnWidth(100),
                    5: const pdfLib.FixedColumnWidth(140),
                    6: const pdfLib.FixedColumnWidth(100),
                    7: const pdfLib.FixedColumnWidth(140),
                  },
                  children: [
                    // First row - merged headers
                    pdfLib.TableRow(
                      decoration: pdfLib.BoxDecoration(color: lightColor),
                      children: [
                        _buildPdfCell('السيارات', true, 2),
                        _buildPdfCell('', true),
                        _buildPdfCell('العقارات', true, 2),
                        _buildPdfCell('', true),
                        _buildPdfCell('الجوالات', true, 2),
                        _buildPdfCell('', true),
                        _buildPdfCell('البطاقات', true, 2),
                        _buildPdfCell('', true),
                      ],
                    ),
                    // Second row - sub headers
                    pdfLib.TableRow(
                      decoration: pdfLib.BoxDecoration(color: lightColor),
                      children: [
                        _buildPdfCell('عدد السيارات', true),
                        _buildPdfCell('السعر', true),
                        _buildPdfCell('عدد العقارات', true),
                        _buildPdfCell('السعر', true),
                        _buildPdfCell('عدد الجوالات', true),
                        _buildPdfCell('السعر', true),
                        _buildPdfCell('عدد البطاقات', true),
                        _buildPdfCell('السعر', true),
                      ],
                    ),
                    // Data row
                    pdfLib.TableRow(
                      children: [
                        _buildPdfCell(data['carsCount'].toString()),
                        _buildPdfCell(_formatNumber(data['carsTotal'])),
                        _buildPdfCell(data['homesCount'].toString()),
                        _buildPdfCell(_formatNumber(data['homesTotal'])),
                        _buildPdfCell(data['phonesCount'].toString()),
                        _buildPdfCell(_formatNumber(data['phonesTotal'])),
                        _buildPdfCell(data['idsCount'].toString()),
                        _buildPdfCell(_formatNumber(data['idsTotal'])),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        } else {
          // Default table (for installment and grace period)
          return pdfLib.Container(
            margin: const pdfLib.EdgeInsets.only(bottom: 12),
            decoration: pdfLib.BoxDecoration(
              border: pdfLib.Border.all(color: PdfColors.black, width: 2.2),
              borderRadius: pdfLib.BorderRadius.circular(0),
            ),
            child: pdfLib.Column(
              children: [
                // Header
                pdfLib.Container(
                  padding: const pdfLib.EdgeInsets.all(12),
                  decoration: pdfLib.BoxDecoration(color: color),
                  child: pdfLib.Text(
                    title,
                    style: pdfLib.TextStyle(
                      fontSize: 14,
                      fontWeight: pdfLib.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                    textAlign: pdfLib.TextAlign.center,
                  ),
                ),
                // Table
                pdfLib.Table(
                  border: pdfLib.TableBorder.all(
                    color: PdfColors.black,
                    width: 1.8,
                  ),
                  columnWidths:
                      title.contains('الأقساط')
                          ? {
                            0: const pdfLib.FixedColumnWidth(125),
                            1: const pdfLib.FixedColumnWidth(125),
                            2: const pdfLib.FixedColumnWidth(125),
                            3: const pdfLib.FixedColumnWidth(125),
                            4: const pdfLib.FixedColumnWidth(125),
                            5: const pdfLib.FixedColumnWidth(125),
                            6: const pdfLib.FixedColumnWidth(125),
                          }
                          : {
                            0: const pdfLib.FixedColumnWidth(140),
                            1: const pdfLib.FixedColumnWidth(140),
                            2: const pdfLib.FixedColumnWidth(140),
                            3: const pdfLib.FixedColumnWidth(140),
                            4: const pdfLib.FixedColumnWidth(140),
                            5: const pdfLib.FixedColumnWidth(140),
                          },
                  children: [
                    pdfLib.TableRow(
                      decoration: pdfLib.BoxDecoration(color: lightColor),
                      children:
                          title.contains('الأقساط')
                              ? [
                                _buildPdfCell('اجمالي الأقساط', true),
                                _buildPdfCell('المدفوع اجمالاً', true),
                                _buildPdfCell('الباقي اجمالاً', true),
                                _buildPdfCell('المستحق اجمالاً', true),
                                _buildPdfCell('الخصم اجمالاً', true),
                                _buildPdfCell('الربح اجمالاً', true),
                                _buildPdfCell('الجميع', true),
                              ]
                              : [
                                _buildPdfCell('المدفوع اجمالاً', true),
                                _buildPdfCell('الباقي اجمالاً', true),
                                _buildPdfCell('المستحق اجمالاً', true),
                                _buildPdfCell('الخصم اجمالاً', true),
                                _buildPdfCell('الربح اجمالاً', true),
                                _buildPdfCell('الجميع', true),
                              ],
                    ),
                    pdfLib.TableRow(
                      children:
                          title.contains('الأقساط')
                              ? [
                                _buildPdfCell(
                                  _formatNumber(data['installments']),
                                ),
                                _buildPdfCell(_formatNumber(data['paid'])),
                                _buildPdfCell(_formatNumber(data['remaining'])),
                                _buildPdfCell(_formatNumber(data['due'])),
                                _buildPdfCell(_formatNumber(data['discount'])),
                                _buildPdfCell(_formatNumber(data['profit'])),
                                _buildPdfCell(_formatNumber(data['all'])),
                              ]
                              : [
                                _buildPdfCell(_formatNumber(data['paid'])),
                                _buildPdfCell(_formatNumber(data['remaining'])),
                                _buildPdfCell(_formatNumber(data['due'])),
                                _buildPdfCell(_formatNumber(data['discount'])),
                                _buildPdfCell(_formatNumber(data['profit'])),
                                _buildPdfCell(_formatNumber(data['all'])),
                              ],
                    ),
                  ],
                ),
              ],
            ),
          );
        }
      }

      // جلب جميع البيانات المطلوبة
      final results = await Future.wait([
        _fetchInstallmentDataForPdf(false), // الأقساط النشطة
        _fetchInstallmentDataForPdf(true), // الأقساط المنتهية
        _fetchInstallmentDataForPdf(
          false,
          isDelinquent: true,
        ), // الأقساط المتعثرة
        _fetchGracePeriodDataForPdf(false), // المهلة النشطة
        _fetchGracePeriodDataForPdf(true), // المهلة المنتهية
        _fetchGracePeriodDataForPdf(
          false,
          isDelinquent: true,
        ), // المهلة المتعثرة
        _fetchCashDataForPdf(), // النقدي
        _fetchSalesDataForPdf(), // المبيعات
      ]);

      final activeInstallments = results[0] as Map<String, dynamic>;
      final endedInstallments = results[1] as Map<String, dynamic>;
      final delinquentInstallments = results[2] as Map<String, dynamic>;
      final activeGracePeriods = results[3] as Map<String, dynamic>;
      final endedGracePeriods = results[4] as Map<String, dynamic>;
      final delinquentGracePeriods = results[5] as Map<String, dynamic>;
      final cashData = results[6] as Map<String, dynamic>;
      final salesData = results[7] as Map<String, dynamic>;

      // إضافة صفحة العنوان
      pdf.addPage(
        pdfLib.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pdfLib.Context context) {
            return pdfLib.Directionality(
              textDirection: pdfLib.TextDirection.rtl,
              child: pdfLib.Center(
                child: pdfLib.Text(
                  'ملخص الحسابات',
                  style: pdfLib.TextStyle(
                    fontSize: 24,
                    fontWeight: pdfLib.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),
            );
          },
        ),
      );

      // إضافة الجداول بالترتيب المطلوب
      pdf.addPage(
        pdfLib.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pdfLib.Context context) {
            return pdfLib.Directionality(
              textDirection: pdfLib.TextDirection.rtl,
              child: pdfLib.Column(
                children: [
                  // 1. جدول البيع بالأقساط (النشطة)
                  _buildMatchingTable(
                    'البيع بالأقساط',
                    activeInstallments,
                    PdfColors.blue,
                    false,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),

                  // 2. جدول البيع بالأقساط (المنتهي)
                  _buildMatchingTable(
                    'البيع بالأقساط (المنتهي)',
                    endedInstallments,
                    PdfColors.green,
                    false,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),
                  _buildMatchingTable(
                    'البيع بالأقساط (المتعثرة)',
                    delinquentInstallments,
                    PdfColors.pink,
                    false,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),

                  // 3. جدول البيع بالأقساط إجمالاً
                  _buildMatchingTable(
                    'البيع بالأقساط إجمالاً',
                    {
                      'installments':
                          activeInstallments['installments'] +
                          endedInstallments['installments'] +
                          delinquentInstallments['installments'],
                      'paid':
                          activeInstallments['paid'] +
                          endedInstallments['paid'] +
                          delinquentInstallments['paid'],
                      'remaining':
                          activeInstallments['remaining'] +
                          endedInstallments['remaining'] +
                          delinquentInstallments['remaining'],
                      'due':
                          activeInstallments['due'] +
                          endedInstallments['due'] +
                          delinquentInstallments['due'],
                      'discount':
                          activeInstallments['discount'] +
                          endedInstallments['discount'] +
                          delinquentInstallments['discount'],
                      'profit':
                          activeInstallments['profit'] +
                          endedInstallments['profit'] +
                          delinquentInstallments['profit'],
                      'all':
                          activeInstallments['all'] +
                          endedInstallments['all'] +
                          delinquentInstallments['all'],
                    },
                    PdfColors.orange,
                    false,
                    false,
                  ),
                ],
              ),
            );
          },
        ),
      );

      pdf.addPage(
        pdfLib.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pdfLib.Context context) {
            return pdfLib.Directionality(
              textDirection: pdfLib.TextDirection.rtl,
              child: pdfLib.Column(
                children: [
                  // 4. جدول البيع بالمهلة (النشطة)
                  _buildMatchingTable(
                    'البيع بالمهلة',
                    activeGracePeriods,
                    PdfColors.purple,
                    false,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),

                  // 5. جدول البيع بالمهلة (المنتهي)
                  _buildMatchingTable(
                    'البيع بالمهلة (المنتهي)',
                    endedGracePeriods,
                    PdfColors.teal,
                    false,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),
                  _buildMatchingTable(
                    'البيع بالمهلة (المتعثرة)',
                    delinquentGracePeriods,
                    PdfColors.pink,
                    false,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),

                  // 6. جدول البيع بالمهلة إجمالاً
                  _buildMatchingTable(
                    'البيع بالمهلة إجمالاً',
                    {
                      'paid':
                          activeGracePeriods['paid'] +
                          endedGracePeriods['paid'] +
                          delinquentGracePeriods['paid'],
                      'remaining':
                          activeGracePeriods['remaining'] +
                          endedGracePeriods['remaining'] +
                          delinquentGracePeriods['remaining'],
                      'due':
                          activeGracePeriods['due'] +
                          endedGracePeriods['due'] +
                          delinquentGracePeriods['due'],
                      'discount':
                          activeGracePeriods['discount'] +
                          endedGracePeriods['discount'] +
                          delinquentGracePeriods['discount'],
                      'profit':
                          activeGracePeriods['profit'] +
                          endedGracePeriods['profit'] +
                          delinquentGracePeriods['profit'],
                      'all':
                          activeGracePeriods['all'] +
                          endedGracePeriods['all'] +
                          delinquentGracePeriods['all'],
                    },
                    PdfColors.indigo,
                    false,
                    false,
                  ),
                ],
              ),
            );
          },
        ),
      );

      pdf.addPage(
        pdfLib.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pdfLib.Context context) {
            return pdfLib.Directionality(
              textDirection: pdfLib.TextDirection.rtl,
              child: pdfLib.Column(
                children: [
                  // 7. جدول البيع النقدي
                  _buildMatchingTable(
                    'البيع النقدي',
                    cashData,
                    PdfColors.deepOrange,
                    true,
                    false,
                  ),
                  pdfLib.SizedBox(height: 20),

                  // 8. جدول جميع البيوع
                  _buildMatchingTable(
                    'جميع البيوع',
                    {
                      'paid':
                          (activeInstallments['paid'] +
                              endedInstallments['paid'] +
                              delinquentInstallments['paid'] +
                              activeGracePeriods['paid'] +
                              endedGracePeriods['paid'] +
                              delinquentGracePeriods['paid'] +
                              cashData['netSale']),
                      'remaining':
                          (activeInstallments['remaining'] +
                              endedInstallments['remaining'] +
                              delinquentInstallments['remaining'] +
                              activeGracePeriods['remaining'] +
                              endedGracePeriods['remaining'] +
                              delinquentGracePeriods['remaining']),
                      'due':
                          (activeInstallments['due'] +
                              endedInstallments['due'] +
                              delinquentInstallments['due'] +
                              activeGracePeriods['due'] +
                              endedGracePeriods['due'] +
                              delinquentGracePeriods['due']),
                      'discount':
                          (activeInstallments['discount'] +
                              endedInstallments['discount'] +
                              delinquentInstallments['discount'] +
                              activeGracePeriods['discount'] +
                              endedGracePeriods['discount'] +
                              delinquentGracePeriods['discount']),
                      'profit':
                          (activeInstallments['profit'] +
                              endedInstallments['profit'] +
                              delinquentInstallments['profit'] +
                              activeGracePeriods['profit'] +
                              endedGracePeriods['profit'] +
                              delinquentGracePeriods['profit'] +
                              cashData['profit']),
                      'all':
                          (activeInstallments['all'] +
                              endedInstallments['all'] +
                              delinquentInstallments['all'] +
                              activeGracePeriods['all'] +
                              endedGracePeriods['all'] +
                              delinquentGracePeriods['all']),
                    },
                    PdfColors.deepPurple,
                    false,
                    false,
                  ),
                ],
              ),
            );
          },
        ),
      );

      pdf.addPage(
        pdfLib.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pdfLib.Context context) {
            return pdfLib.Directionality(
              textDirection: pdfLib.TextDirection.rtl,
              child: pdfLib.Column(
                children: [
                  // 9. جدول المبيعات
                  _buildMatchingTable(
                    'المبيعات',
                    salesData,
                    PdfColors.pink,
                    false,
                    true,
                  ),
                ],
              ),
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name:
            'ملخص_الحسابات_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  Future<Map<String, dynamic>> _fetchInstallmentDataForPdf(
    bool isEnded, {
    bool isDelinquent = false,
  }) async {
    String collectionName =
        isDelinquent
            ? 'm_installments'
            : (isEnded ? 'ex_installments' : 'installments');
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection(collectionName).get();

    double installments = 0;
    double paid = 0;
    double remaining = 0;
    double due = 0;
    double discount = 0;
    double profit = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      installments += (data['monthly_installment'] ?? 0);
      paid += data['total_paid'] ?? 0;
      remaining += data['total_remaining'] ?? 0;
      due += data['total_due'] ?? 0;
      discount += data['discount'] ?? 0;
      profit += data['total_profit'] ?? 0;
    }

    return {
      'installments': installments,
      'paid': paid,
      'remaining': remaining,
      'due': due,
      'discount': discount,
      'profit': profit,
      'all': paid + remaining,
      'isEnded': isEnded,
    };
  }

  Future<Map<String, dynamic>> _fetchGracePeriodDataForPdf(
    bool isEnded, {
    bool isDelinquent = false,
  }) async {
    String collectionName =
        isDelinquent
            ? 'm_grace_periods'
            : (isEnded ? 'ex_grace' : 'grace_periods');
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection(collectionName).get();

    double paid = 0;
    double remaining = 0;
    double due = 0;
    double discount = 0;
    double profit = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      paid += data['total_paid'] ?? 0;
      remaining += data['total_remaining'] ?? 0;
      due += data['total_due'] ?? 0;
      discount += data['discount'] ?? 0;
      profit += data['total_profit'] ?? 0;
    }

    return {
      'paid': paid,
      'remaining': remaining,
      'due': due,
      'discount': discount,
      'profit': profit,
      'all': paid + remaining,
      'isEnded': isEnded,
    };
  }

  Future<Map<String, dynamic>> _fetchCashDataForPdf() async {
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection('cash').get();

    double netPurchase = 0;
    double netSale = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      netPurchase += data['net_purchase'] ?? 0;
      netSale += data['net_sale'] ?? 0;
    }

    return {
      'netPurchase': netPurchase,
      'netSale': netSale,
      'profit': netSale - netPurchase,
    };
  }

  Future<Map<String, dynamic>> _fetchSalesDataForPdf() async {
    // جلب بيانات السيارات
    var carsSnapshot =
        await FirebaseFirestore.instance.collection('sold_cars').get();
    int carsCount = carsSnapshot.docs.fold(
      0,
      (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
    );
    double carsTotal = carsSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    // جلب بيانات العقارات
    var homesSnapshot =
        await FirebaseFirestore.instance.collection('sold_homes').get();
    int homesCount = homesSnapshot.docs.fold(
      0,
      (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
    );
    double homesTotal = homesSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    // جلب بيانات الجوالات
    var phonesSnapshot =
        await FirebaseFirestore.instance.collection('sold_phones').get();
    int phonesCount = phonesSnapshot.docs.fold(
      0,
      (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
    );
    double phonesTotal = phonesSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    // جلب بيانات البطاقات
    var idsSnapshot =
        await FirebaseFirestore.instance.collection('sold_ids').get();
    int idsCount = idsSnapshot.docs.fold(
      0,
      (sum, doc) => sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
    );
    double idsTotal = idsSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    return {
      'carsCount': carsCount,
      'carsTotal': carsTotal,
      'homesCount': homesCount,
      'homesTotal': homesTotal,
      'phonesCount': phonesCount,
      'phonesTotal': phonesTotal,
      'idsCount': idsCount,
      'idsTotal': idsTotal,
    };
  }

  pdfLib.Widget _buildPdfTitle() {
    return pdfLib.Center(
      child: pdfLib.Text(
        '📊 ملخص الحسابات',
        style: pdfLib.TextStyle(
          fontSize: 24,
          fontWeight: pdfLib.FontWeight.bold,
          font: _arabicFont,
        ),
      ),
    );
  }

  pdfLib.Widget _buildPdfTable({
    required String title,
    required List<String> headers,
    required List<List<String>> data,
    required PdfColor headerColor,
  }) {
    final cellAlignments = <int, pdfLib.Alignment>{};
    for (int i = 0; i < headers.length; i++) {
      cellAlignments[i] = pdfLib.Alignment.center;
    }

    return pdfLib.Column(
      children: [
        pdfLib.Container(
          padding: const pdfLib.EdgeInsets.all(8),
          decoration: pdfLib.BoxDecoration(
            color: headerColor,
            borderRadius: pdfLib.BorderRadius.circular(4),
          ),
          child: pdfLib.Center(
            child: pdfLib.Text(
              title,
              style: pdfLib.TextStyle(
                fontSize: 16,
                fontWeight: pdfLib.FontWeight.bold,
                font: _arabicFont,
                color: PdfColors.white,
              ),
            ),
          ),
        ),
        pdfLib.Table.fromTextArray(
          headers: headers,
          data: data,
          headerStyle: pdfLib.TextStyle(
            fontWeight: pdfLib.FontWeight.bold,
            font: _arabicFont,
            color: PdfColors.white,
          ),
          headerDecoration: pdfLib.BoxDecoration(color: headerColor),
          cellStyle: pdfLib.TextStyle(
            font: _arabicFont,
            color: PdfColors.black,
          ),
          border: pdfLib.TableBorder.all(color: PdfColors.black, width: 1),
          cellAlignments: cellAlignments,
        ),
      ],
    );
  }

  pdfLib.Widget _buildPdfInstallmentTables(
    Map<String, dynamic> activeData,
    Map<String, dynamic> endedData,
  ) {
    // حساب الإجماليات الكلية
    double totalAll = activeData['all'] + endedData['all'];
    double totalPaid = activeData['paid'] + endedData['paid'];
    double totalRemaining = activeData['remaining'] + endedData['remaining'];
    double totalDue = activeData['due'] + endedData['due'];
    double totalDiscount = activeData['discount'] + endedData['discount'];
    double totalProfit = activeData['profit'] + endedData['profit'];

    return pdfLib.Column(
      children: [
        _buildPdfTable(
          title: 'البيع بالأقساط',
          headers: [
            'الجميع',
            'المدفوع إجمالاً',
            'الخصم إجمالاً',
            'المستحق إجمالاً',
            'الباقي إجمالاً',
            'الربح إجمالاً',
          ],
          data: [
            [
              activeData['all'].toStringAsFixed(2),
              activeData['paid'].toStringAsFixed(2),
              activeData['discount'].toStringAsFixed(2),
              activeData['due'].toStringAsFixed(2),
              activeData['remaining'].toStringAsFixed(2),
              activeData['profit'].toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.blue,
        ),
        pdfLib.SizedBox(height: 10),
        _buildPdfTable(
          title: 'البيع بالأقساط (المنتهي)',
          headers: [
            'الجميع',
            'المدفوع إجمالاً',
            'الخصم إجمالاً',
            'المستحق إجمالاً',
            'الباقي إجمالاً',
            'الربح إجمالاً',
          ],
          data: [
            [
              endedData['all'].toStringAsFixed(2),
              endedData['paid'].toStringAsFixed(2),
              endedData['discount'].toStringAsFixed(2),
              endedData['due'].toStringAsFixed(2),
              endedData['remaining'].toStringAsFixed(2),
              endedData['profit'].toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.green,
        ),
        pdfLib.SizedBox(height: 10),
        _buildPdfTable(
          title: 'البيع بالأقساط إجمالاً',
          headers: [
            'الجميع',
            'المدفوع إجمالاً',
            'الخصم إجمالاً',
            'المستحق إجمالاً',
            'الباقي إجمالاً',
            'الربح إجمالاً',
          ],
          data: [
            [
              totalAll.toStringAsFixed(2),
              totalPaid.toStringAsFixed(2),
              totalDiscount.toStringAsFixed(2),
              totalDue.toStringAsFixed(2),
              totalRemaining.toStringAsFixed(2),
              totalProfit.toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.orange,
        ),
      ],
    );
  }

  pdfLib.Widget _buildPdfGracePeriodTables(
    Map<String, dynamic> activeData,
    Map<String, dynamic> endedData,
  ) {
    // حساب الإجماليات الكلية
    double totalPaid = activeData['paid'] + endedData['paid'];
    double totalRemaining = activeData['remaining'] + endedData['remaining'];
    double totalDue = activeData['due'] + endedData['due'];
    double totalDiscount = activeData['discount'] + endedData['discount'];
    double totalProfit = activeData['profit'] + endedData['profit'];
    double totalAll = activeData['all'] + endedData['all'];

    return pdfLib.Column(
      children: [
        _buildPdfTable(
          title: 'البيع بالمهلة',
          headers: [
            'المدفوع اجمالاً',
            'الباقي اجمالاً',
            'المستحق اجمالاً',
            'الخصم اجمالاً',
            'الربح اجمالاً',
            'الجميع',
          ],
          data: [
            [
              activeData['paid'].toStringAsFixed(2),
              activeData['remaining'].toStringAsFixed(2),
              activeData['due'].toStringAsFixed(2),
              activeData['discount'].toStringAsFixed(2),
              activeData['profit'].toStringAsFixed(2),
              activeData['all'].toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.purple,
        ),
        pdfLib.SizedBox(height: 10),
        _buildPdfTable(
          title: 'البيع بالمهلة (المنتهي)',
          headers: [
            'المدفوع اجمالاً',
            'الباقي اجمالاً',
            'المستحق اجمالاً',
            'الخصم اجمالاً',
            'الربح اجمالاً',
            'الجميع',
          ],
          data: [
            [
              endedData['paid'].toStringAsFixed(2),
              endedData['remaining'].toStringAsFixed(2),
              endedData['due'].toStringAsFixed(2),
              endedData['discount'].toStringAsFixed(2),
              endedData['profit'].toStringAsFixed(2),
              endedData['all'].toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.teal,
        ),
        pdfLib.SizedBox(height: 10),
        _buildPdfTable(
          title: 'البيع بالمهلة اجمالاً',
          headers: [
            'المدفوع اجمالاً',
            'الباقي اجمالاً',
            'المستحق اجمالاً',
            'الخصم اجمالاً',
            'الربح اجمالاً',
            'الجميع',
          ],
          data: [
            [
              totalPaid.toStringAsFixed(2),
              totalRemaining.toStringAsFixed(2),
              totalDue.toStringAsFixed(2),
              totalDiscount.toStringAsFixed(2),
              totalProfit.toStringAsFixed(2),
              totalAll.toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.indigo,
        ),
      ],
    );
  }

  pdfLib.Widget _buildPdfCashTable(Map<String, dynamic> data) {
    return _buildPdfTable(
      title: 'البيع النقدي',
      headers: ['صافي الشراء', 'صافي البيع', 'الربح'],
      data: [
        [
          data['netPurchase'].toStringAsFixed(2),
          data['netSale'].toStringAsFixed(2),
          data['profit'].toStringAsFixed(2),
        ],
      ],
      headerColor: PdfColors.deepOrange,
    );
  }

  pdfLib.Widget _buildPdfTotalSalesTable(
    Map<String, dynamic> activeInstallments,
    Map<String, dynamic> endedInstallments,
    Map<String, dynamic> activeGracePeriods,
    Map<String, dynamic> endedGracePeriods,
    Map<String, dynamic> cashData,
  ) {
    // حساب إجماليات الأقساط
    double installmentsPaid =
        activeInstallments['paid'] + endedInstallments['paid'];
    double installmentsRemaining =
        activeInstallments['remaining'] + endedInstallments['remaining'];
    double installmentsDue =
        activeInstallments['due'] + endedInstallments['due'];
    double installmentsDiscount =
        activeInstallments['discount'] + endedInstallments['discount'];
    double installmentsProfit =
        activeInstallments['profit'] + endedInstallments['profit'];
    double installmentsAll =
        activeInstallments['all'] + endedInstallments['all'];

    // حساب إجماليات المهلة
    double gracePeriodsPaid =
        activeGracePeriods['paid'] + endedGracePeriods['paid'];
    double gracePeriodsRemaining =
        activeGracePeriods['remaining'] + endedGracePeriods['remaining'];
    double gracePeriodsDue =
        activeGracePeriods['due'] + endedGracePeriods['due'];
    double gracePeriodsDiscount =
        activeGracePeriods['discount'] + endedGracePeriods['discount'];
    double gracePeriodsProfit =
        activeGracePeriods['profit'] + endedGracePeriods['profit'];
    double gracePeriodsAll =
        activeGracePeriods['all'] + endedGracePeriods['all'];

    // حساب إجماليات النقدي
    double cashNetSale = cashData['netSale'];
    double cashProfit = cashData['profit'];

    // حساب الإجماليات الكلية
    double totalPaid = installmentsPaid + gracePeriodsPaid + cashNetSale;
    double totalRemaining = installmentsRemaining + gracePeriodsRemaining;
    double totalDue = installmentsDue + gracePeriodsDue;
    double totalDiscount = installmentsDiscount + gracePeriodsDiscount;
    double totalProfit = installmentsProfit + gracePeriodsProfit + cashProfit;
    double totalAll = installmentsAll + gracePeriodsAll;

    return _buildPdfTable(
      title: 'جميع البيوع',
      headers: [
        'المدفوع اجمالاً',
        'الباقي اجمالاً',
        'المستحق اجمالاً',
        'الخصم اجمالاً',
        'الربح اجمالاً',
        'الجميع',
      ],
      data: [
        [
          totalPaid.toStringAsFixed(2),
          totalRemaining.toStringAsFixed(2),
          totalDue.toStringAsFixed(2),
          totalDiscount.toStringAsFixed(2),
          totalProfit.toStringAsFixed(2),
          totalAll.toStringAsFixed(2),
        ],
      ],
      headerColor: PdfColors.deepPurple,
    );
  }

  pdfLib.Widget _buildPdfSalesTables(Map<String, dynamic> data) {
    return pdfLib.Column(
      children: [
        _buildPdfTable(
          title: 'المبيعات',
          headers: [
            'عدد السيارات',
            'السعر',
            'عدد العقارات',
            'السعر',
            'عدد الجوالات',
            'السعر',
            'عدد البطاقات',
            'السعر',
          ],
          data: [
            [
              data['carsCount'].toString(),
              data['carsTotal'].toStringAsFixed(2),
              data['homesCount'].toString(),
              data['homesTotal'].toStringAsFixed(2),
              data['phonesCount'].toString(),
              data['phonesTotal'].toStringAsFixed(2),
              data['idsCount'].toString(),
              data['idsTotal'].toStringAsFixed(2),
            ],
          ],
          headerColor: PdfColors.pink,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 238, 233, 233),
      appBar: AppBar(
        title: const Text(
          'الملخص',
          style: TextStyle(
            fontFamily: 'Amiri',
            color: Colors.yellow,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.blue.shade900,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      drawer: const DrawerMenu(),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              '📊 ملخص الحسابات',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Center(
                  child: Column(
                    children: [
                      InstallmentSummaryTable(
                        color: tableBodyColors[0],
                        headerColor: tableHeaderColors[0],
                        isEnded: false,
                      ),
                      const SizedBox(height: 20),
                      InstallmentSummaryTable(
                        color: tableBodyColors[1],
                        headerColor: tableHeaderColors[1],
                        isEnded: true,
                      ),
                      const SizedBox(height: 20),
                      InstallmentSummaryTable(
                        color: tableBodyColors[2],
                        headerColor: tableHeaderColors[2],
                        isDelinquent: true,
                      ),
                      const SizedBox(height: 20),
                      TotalInstallmentSummaryTable(
                        color: tableBodyColors[2],
                        headerColor: tableHeaderColors[2],
                      ),
                      const SizedBox(height: 20),
                      GracePeriodSummaryTable(
                        color: tableBodyColors[3],
                        headerColor: tableHeaderColors[3],
                        isEnded: false,
                      ),
                      const SizedBox(height: 20),
                      GracePeriodSummaryTable(
                        color: tableBodyColors[4],
                        headerColor: tableHeaderColors[4],
                        isEnded: true,
                      ),
                      const SizedBox(height: 20),
                      GracePeriodSummaryTable(
                        color: tableBodyColors[5],
                        headerColor: tableHeaderColors[5],
                        isDelinquent: true,
                      ),
                      const SizedBox(height: 20),
                      TotalGracePeriodSummaryTable(
                        color: tableBodyColors[5],
                        headerColor: tableHeaderColors[5],
                      ),
                      const SizedBox(height: 20),
                      CashTableWidget(
                        color: tableBodyColors[6],
                        headerColor: tableHeaderColors[6],
                      ),
                      const SizedBox(height: 20),
                      TotalSalesTableWidget(
                        color: tableBodyColors[7],
                        headerColor: tableHeaderColors[7],
                      ),
                      const SizedBox(height: 20),
                      SalesTableWidget(
                        color: tableBodyColors[8],
                        headerColor: tableHeaderColors[8],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 50),
        child: FloatingActionButton(
          mini: true,
          onPressed: _generateSummaryPdf,
          backgroundColor: Colors.red,
          child:
              _isGeneratingPdf
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Icon(Icons.picture_as_pdf, color: Colors.white),
        ),
      ),
    );
  }
}

class GracePeriodSummaryTable extends StatefulWidget {
  final Color color;
  final Color headerColor;
  final bool isEnded;
  final bool isDelinquent;

  const GracePeriodSummaryTable({
    super.key,
    required this.color,
    required this.headerColor,
    this.isEnded = false,
    this.isDelinquent = false,
  });

  @override
  _GracePeriodSummaryTableState createState() =>
      _GracePeriodSummaryTableState();
}

class _GracePeriodSummaryTableState extends State<GracePeriodSummaryTable> {
  double totalPaid = 0;
  double totalRemaining = 0;
  double totalDue = 0;
  double totalDiscount = 0;
  double totalProfit = 0;
  double totalAll = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGracePeriodData();
  }

  Future<void> _fetchGracePeriodData() async {
    try {
      String collectionName =
          widget.isDelinquent
              ? 'm_grace_periods'
              : (widget.isEnded ? 'ex_grace' : 'grace_periods');

      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection(collectionName).get();

      double paid = 0;
      double remaining = 0;
      double due = 0;
      double discount = 0;
      double profit = 0;

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        paid += data['total_paid'] ?? 0;
        remaining += data['total_remaining'] ?? 0;
        due += data['total_due'] ?? 0;
        discount += data['discount'] ?? 0;
        profit += data['total_profit'] ?? 0;
      }

      setState(() {
        totalPaid = paid;
        totalRemaining = remaining;
        totalDue = due;
        totalDiscount = discount;
        totalProfit = profit;
        totalAll = paid + remaining;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في جلب بيانات المهلة: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: widget.headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Text(
            widget.isDelinquent
                ? 'البيع بالمهلة (المتعثرة)'
                : (widget.isEnded
                    ? 'البيع بالمهلة (المنتهي)'
                    : 'البيع بالمهلة'),
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(140),
              1: FixedColumnWidth(140),
              2: FixedColumnWidth(140),
              3: FixedColumnWidth(140),
              4: FixedColumnWidth(140),
              5: FixedColumnWidth(140),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: widget.headerColor.withOpacity(0.8),
                ),
                children: [
                  _buildHeaderCell('المدفوع اجمالاً'),
                  _buildHeaderCell('الباقي اجمالاً'),
                  _buildHeaderCell('المستحق اجمالاً'),
                  _buildHeaderCell('الخصم اجمالاً'),
                  _buildHeaderCell('الربح اجمالاً'),
                  _buildHeaderCell('الجميع'),
                ],
              ),
              if (isLoading)
                TableRow(
                  children: List.generate(
                    6,
                    (index) => _buildCell('جاري التحميل...', false),
                  ),
                )
              else
                TableRow(
                  children: [
                    _buildCell(_formatNumber(totalPaid)),
                    _buildCell(_formatNumber(totalRemaining)),
                    _buildCell(_formatNumber(totalDue)),
                    _buildCell(_formatNumber(totalDiscount)),
                    _buildCell(_formatNumber(totalProfit)),
                    _buildCell(_formatNumber(totalAll)),
                    // _buildCell(totalPaid.toStringAsFixed(2)),
                    // _buildCell(totalRemaining.toStringAsFixed(2)),
                    // _buildCell(totalDue.toStringAsFixed(2)),
                    // _buildCell(totalDiscount.toStringAsFixed(2)),
                    // _buildCell(totalProfit.toStringAsFixed(2)),
                    // _buildCell(totalAll.toStringAsFixed(2)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildCell(String text, [bool isHeader = false]) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: isHeader ? 14 : 14,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.black : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class TotalGracePeriodSummaryTable extends StatelessWidget {
  final Color color;
  final Color headerColor;

  const TotalGracePeriodSummaryTable({
    super.key,
    required this.color,
    required this.headerColor,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([
        FirebaseFirestore.instance.collection('grace_periods').get(),
        FirebaseFirestore.instance.collection('ex_grace').get(),
        FirebaseFirestore.instance.collection('m_grace_periods').get(),
      ]),
      builder: (context, AsyncSnapshot<List<QuerySnapshot>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingTable();
        }

        if (snapshot.hasError) {
          return _buildErrorTable(snapshot.error.toString());
        }

        // حساب إجماليات المهلة النشطة
        double activePaid = 0;
        double activeRemaining = 0;
        double activeDue = 0;
        double activeDiscount = 0;
        double activeProfit = 0;

        for (var doc in snapshot.data![0].docs) {
          var data = doc.data() as Map<String, dynamic>;
          activePaid += data['total_paid'] ?? 0;
          activeRemaining += data['total_remaining'] ?? 0;
          activeDue += data['total_due'] ?? 0;
          activeDiscount += data['discount'] ?? 0;
          activeProfit += data['total_profit'] ?? 0;
        }

        // حساب إجماليات المهلة المنتهية
        double endedPaid = 0;
        double endedRemaining = 0;
        double endedDue = 0;
        double endedDiscount = 0;
        double endedProfit = 0;

        for (var doc in snapshot.data![1].docs) {
          var data = doc.data() as Map<String, dynamic>;
          endedPaid += data['total_paid'] ?? 0;
          endedRemaining += data['total_remaining'] ?? 0;
          endedDue += data['total_due'] ?? 0;
          endedDiscount += data['discount'] ?? 0;
          endedProfit += data['total_profit'] ?? 0;
        }
        for (var doc in snapshot.data![2].docs) {
          var data = doc.data() as Map<String, dynamic>;
          endedPaid += data['total_paid'] ?? 0;
          endedRemaining += data['total_remaining'] ?? 0;
          endedDue += data['total_due'] ?? 0;
          endedDiscount += data['discount'] ?? 0;
          endedProfit += data['total_profit'] ?? 0;
        }

        // حساب الإجماليات الكلية
        double totalPaid = activePaid + endedPaid;
        double totalRemaining = activeRemaining + endedRemaining;
        double totalDue = activeDue + endedDue;
        double totalDiscount = activeDiscount + endedDiscount;
        double totalProfit = activeProfit + endedProfit;
        double totalAll = totalPaid + totalRemaining;

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              child: const Text(
                'البيع بالمهلة اجمالاً',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(8),
                ),
                border: Border.all(color: Colors.black, width: 2.2),
              ),
              child: Table(
                border: TableBorder.all(color: Colors.black, width: 1.8),
                columnWidths: const {
                  0: FixedColumnWidth(140),
                  1: FixedColumnWidth(140),
                  2: FixedColumnWidth(140),
                  3: FixedColumnWidth(140),
                  4: FixedColumnWidth(140),
                  5: FixedColumnWidth(140),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: headerColor.withOpacity(0.8),
                    ),
                    children: [
                      _buildHeaderCell('المدفوع اجمالاً'),
                      _buildHeaderCell('الباقي اجمالاً'),
                      _buildHeaderCell('المستحق اجمالاً'),
                      _buildHeaderCell('الخصم اجمالاً'),
                      _buildHeaderCell('الربح اجمالاً'),
                      _buildHeaderCell('الجميع'),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildCell(_formatNumber(totalPaid)),
                      _buildCell(_formatNumber(totalRemaining)),
                      _buildCell(_formatNumber(totalDue)),
                      _buildCell(_formatNumber(totalDiscount)),
                      _buildCell(_formatNumber(totalProfit)),
                      _buildCell(_formatNumber(totalAll)),
                      // _buildCell(totalPaid.toStringAsFixed(2)),
                      // _buildCell(totalRemaining.toStringAsFixed(2)),
                      // _buildCell(totalDue.toStringAsFixed(2)),
                      // _buildCell(totalDiscount.toStringAsFixed(2)),
                      // _buildCell(totalProfit.toStringAsFixed(2)),
                      // _buildCell(totalAll.toStringAsFixed(2)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingTable() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'البيع بالمهلة اجمالاً',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(140),
              1: FixedColumnWidth(140),
              2: FixedColumnWidth(140),
              3: FixedColumnWidth(140),
              4: FixedColumnWidth(140),
              5: FixedColumnWidth(140),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: headerColor.withOpacity(0.8)),
                children: List.generate(6, (index) => _buildHeaderCell('...')),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorTable(String error) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'البيع بالمهلة اجمالاً',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text('خطأ في جلب البيانات: $error'),
            ),
          ),
        ),
      ],
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class InstallmentSummaryTable extends StatefulWidget {
  final Color color;
  final Color headerColor;
  final bool isEnded;
  final bool isDelinquent;

  const InstallmentSummaryTable({
    super.key,
    required this.color,
    required this.headerColor,
    this.isEnded = false,
    this.isDelinquent = false,
  });

  @override
  _InstallmentSummaryTableState createState() =>
      _InstallmentSummaryTableState();
}

class _InstallmentSummaryTableState extends State<InstallmentSummaryTable> {
  double totalInstallments = 0;
  double totalPaid = 0;
  double totalRemaining = 0;
  double totalDue = 0;
  double totalDiscount = 0;
  double totalProfit = 0;
  double totalAll = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchInstallmentData();
  }

  Future<void> _fetchInstallmentData() async {
    try {
      String collectionName =
          widget.isDelinquent
              ? 'm_installments'
              : (widget.isEnded ? 'ex_installments' : 'installments');

      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection(collectionName).get();

      double installments = 0;
      double paid = 0;
      double remaining = 0;
      double due = 0;
      double discount = 0;
      double profit = 0;

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        // installments += (data['monthly_installment'] ?? 0);
        installments += (data['net_promissory_note'] ?? 0);
        paid += data['total_paid'] ?? 0;
        remaining += data['total_remaining'] ?? 0;
        due += data['total_due'] ?? 0;
        discount += data['discount'] ?? 0;
        profit += data['total_profit'] ?? 0;
      }

      setState(() {
        totalInstallments = installments;
        totalPaid = paid;
        totalRemaining = remaining;
        totalDue = due;
        totalDiscount = discount;
        totalProfit = profit;
        totalAll = paid + remaining;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في جلب البيانات: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: widget.headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Text(
            widget.isDelinquent
                ? 'البيع بالأقساط (المتعثرة)'
                : (widget.isEnded
                    ? 'البيع بالأقساط (المنتهي)'
                    : 'البيع بالأقساط'),
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(120),
              1: FixedColumnWidth(120),
              2: FixedColumnWidth(120),
              3: FixedColumnWidth(120),
              4: FixedColumnWidth(120),
              5: FixedColumnWidth(120),
              6: FixedColumnWidth(120),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: widget.headerColor.withOpacity(0.8),
                ),
                children: [
                  _buildHeaderCell('اجمالي الأقساط'),
                  _buildHeaderCell('المدفوع اجمالاً'),
                  _buildHeaderCell('الباقي اجمالاً'),
                  _buildHeaderCell('المستحق اجمالاً'),
                  _buildHeaderCell('الخصم اجمالاً'),
                  _buildHeaderCell('الربح اجمالاً'),
                  _buildHeaderCell('الجميع'),
                ],
              ),
              if (isLoading)
                TableRow(
                  children: List.generate(
                    7,
                    (index) => _buildCell('جاري التحميل...', false),
                  ),
                )
              else
                TableRow(
                  children: [
                    _buildCell(_formatNumber(totalInstallments)),
                    _buildCell(_formatNumber(totalPaid)),
                    _buildCell(_formatNumber(totalRemaining)),
                    _buildCell(_formatNumber(totalDue)),
                    _buildCell(_formatNumber(totalDiscount)),
                    _buildCell(_formatNumber(totalProfit)),
                    _buildCell(_formatNumber(totalAll)),
                    // _buildCell(totalInstallments.toStringAsFixed(2)),
                    // _buildCell(totalPaid.toStringAsFixed(2)),
                    // _buildCell(totalRemaining.toStringAsFixed(2)),
                    // _buildCell(totalDue.toStringAsFixed(2)),
                    // _buildCell(totalDiscount.toStringAsFixed(2)),
                    // _buildCell(totalProfit.toStringAsFixed(2)),
                    // _buildCell(totalAll.toStringAsFixed(2)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildCell(String text, [bool isHeader = false]) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Amiri',

              fontSize: isHeader ? 14 : 14,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.black : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

String _formatNumber(dynamic value) {
  try {
    final number =
        value is num ? value : double.tryParse(value.toString()) ?? 0;
    return NumberFormat.decimalPattern('ar').format(number);
  } catch (e) {
    return '0';
  }
}

class TotalInstallmentSummaryTable extends StatelessWidget {
  final Color color;
  final Color headerColor;

  const TotalInstallmentSummaryTable({
    super.key,
    required this.color,
    required this.headerColor,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([
        FirebaseFirestore.instance.collection('installments').get(),
        FirebaseFirestore.instance.collection('ex_installments').get(),
        FirebaseFirestore.instance.collection('m_installments').get(),
      ]),
      builder: (context, AsyncSnapshot<List<QuerySnapshot>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingTable();
        }

        if (snapshot.hasError) {
          return _buildErrorTable(snapshot.error.toString());
        }

        // حساب إجماليات الأقساط النشطة
        double activeInstallments = 0;
        double activePaid = 0;
        double activeRemaining = 0;
        double activeDue = 0;
        double activeDiscount = 0;
        double activeProfit = 0;

        for (var doc in snapshot.data![0].docs) {
          var data = doc.data() as Map<String, dynamic>;
          activeInstallments += (data['monthly_installment'] ?? 0);
          activePaid += data['total_paid'] ?? 0;
          activeRemaining += data['total_remaining'] ?? 0;
          activeDue += data['total_due'] ?? 0;
          activeDiscount += data['discount'] ?? 0;
          activeProfit += data['total_profit'] ?? 0;
        }

        // حساب إجماليات الأقساط المنتهية
        double endedInstallments = 0;
        double endedPaid = 0;
        double endedRemaining = 0;
        double endedDue = 0;
        double endedDiscount = 0;
        double endedProfit = 0;

        for (var doc in snapshot.data![1].docs) {
          var data = doc.data() as Map<String, dynamic>;
          endedInstallments += (data['monthly_installment'] ?? 0);
          endedPaid += data['total_paid'] ?? 0;
          endedRemaining += data['total_remaining'] ?? 0;
          endedDue += data['total_due'] ?? 0;
          endedDiscount += data['discount'] ?? 0;
          endedProfit += data['total_profit'] ?? 0;
        }
        for (var doc in snapshot.data![2].docs) {
          var data = doc.data() as Map<String, dynamic>;
          endedInstallments += data['monthly_installment'] ?? 0;
          endedPaid += data['total_paid'] ?? 0;
          endedRemaining += data['total_remaining'] ?? 0;
          endedDue += data['total_due'] ?? 0;
          endedDiscount += data['discount'] ?? 0;
          endedProfit += data['total_profit'] ?? 0;
        }

        // حساب الإجماليات الكلية
        double totalInstallments = activeInstallments + endedInstallments;
        double totalPaid = activePaid + endedPaid;
        double totalRemaining = activeRemaining + endedRemaining;
        double totalDue = activeDue + endedDue;
        double totalDiscount = activeDiscount + endedDiscount;
        double totalProfit = activeProfit + endedProfit;
        double totalAll = totalPaid + totalRemaining;

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              child: const Text(
                'البيع بالأقساط اجمالاً',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(8),
                ),
                border: Border.all(color: Colors.black, width: 2.2),
              ),
              child: Table(
                border: TableBorder.all(color: Colors.black, width: 1.8),
                columnWidths: const {
                  0: FixedColumnWidth(120),
                  1: FixedColumnWidth(120),
                  2: FixedColumnWidth(120),
                  3: FixedColumnWidth(120),
                  4: FixedColumnWidth(120),
                  5: FixedColumnWidth(120),
                  6: FixedColumnWidth(120),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: headerColor.withOpacity(0.8),
                    ),
                    children: [
                      _buildHeaderCell('اجمالي الأقساط'),
                      _buildHeaderCell('المدفوع اجمالاً'),
                      _buildHeaderCell('الباقي اجمالاً'),
                      _buildHeaderCell('المستحق اجمالاً'),
                      _buildHeaderCell('الخصم اجمالاً'),
                      _buildHeaderCell('الربح اجمالاً'),
                      _buildHeaderCell('الجميع'),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildCell(_formatNumber(totalInstallments)),
                      _buildCell(_formatNumber(totalPaid)),
                      _buildCell(_formatNumber(totalRemaining)),
                      _buildCell(_formatNumber(totalDue)),
                      _buildCell(_formatNumber(totalDiscount)),
                      _buildCell(_formatNumber(totalProfit)),
                      _buildCell(_formatNumber(totalAll)),
                      // _buildCell(totalInstallments.toStringAsFixed(2)),
                      // _buildCell(totalPaid.toStringAsFixed(2)),
                      // _buildCell(totalRemaining.toStringAsFixed(2)),
                      // _buildCell(totalDue.toStringAsFixed(2)),
                      // _buildCell(totalDiscount.toStringAsFixed(2)),
                      // _buildCell(totalProfit.toStringAsFixed(2)),
                      // _buildCell(totalAll.toStringAsFixed(2)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingTable() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'البيع بالأقساط اجمالاً',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(120),
              1: FixedColumnWidth(120),
              2: FixedColumnWidth(120),
              3: FixedColumnWidth(120),
              4: FixedColumnWidth(120),
              5: FixedColumnWidth(120),
              6: FixedColumnWidth(120),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: headerColor.withOpacity(0.8)),
                children: List.generate(7, (index) => _buildHeaderCell('...')),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorTable(String error) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'البيع بالأقساط اجمالاً',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text('خطأ في جلب البيانات: $error'),
            ),
          ),
        ),
      ],
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class CashTableWidget extends StatefulWidget {
  final Color color;
  final Color headerColor;

  const CashTableWidget({
    super.key,
    required this.color,
    required this.headerColor,
  });

  @override
  _CashTableWidgetState createState() => _CashTableWidgetState();
}

class _CashTableWidgetState extends State<CashTableWidget> {
  double totalNetPurchase = 0;
  double totalNetSale = 0;
  double totalProfit = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCashData();
  }

  Future<void> _fetchCashData() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('cash').get();

      double netPurchase = 0;
      double netSale = 0;

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        netPurchase += data['net_purchase'] ?? 0;
        netSale += data['net_sale'] ?? 0;
      }

      setState(() {
        totalNetPurchase = netPurchase;
        totalNetSale = netSale;
        totalProfit = netSale - netPurchase;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في جلب بيانات النقدي: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: widget.headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'البيع النقدي',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(280),
              1: FixedColumnWidth(280),
              2: FixedColumnWidth(280),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: widget.headerColor.withOpacity(0.8),
                ),
                children: [
                  _buildHeaderCell('صافي الشراء'),
                  _buildHeaderCell('صافي البيع'),
                  _buildHeaderCell('الربح'),
                ],
              ),
              if (isLoading)
                TableRow(
                  children: List.generate(
                    3,
                    (index) => _buildCell('جاري التحميل...', false),
                  ),
                )
              else
                TableRow(
                  children: [
                    _buildCell(_formatNumber(totalNetPurchase)),
                    _buildCell(_formatNumber(totalNetSale)),
                    _buildCell(_formatNumber(totalProfit)),

                    // _buildCell(totalNetPurchase.toStringAsFixed(2)),
                    // _buildCell(totalNetSale.toStringAsFixed(2)),
                    // _buildCell(totalProfit.toStringAsFixed(2)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildCell(String text, [bool isHeader = false]) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Amiri',

              fontSize: isHeader ? 14 : 14,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.black : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class TotalSalesTableWidget extends StatefulWidget {
  final Color color;
  final Color headerColor;

  const TotalSalesTableWidget({
    super.key,
    required this.color,
    required this.headerColor,
  });

  @override
  _TotalSalesTableWidgetState createState() => _TotalSalesTableWidgetState();
}

class _TotalSalesTableWidgetState extends State<TotalSalesTableWidget> {
  double totalPaid = 0;
  double totalRemaining = 0;
  double totalDue = 0;
  double totalDiscount = 0;
  double totalProfit = 0;
  double totalAll = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    try {
      // 1. جلب بيانات الأقساط (النشطة + المنتهية)
      final installmentsSnapshots = await Future.wait([
        FirebaseFirestore.instance.collection('installments').get(),
        FirebaseFirestore.instance.collection('ex_installments').get(),
        FirebaseFirestore.instance.collection('m_installments').get(),
      ]);

      // 2. جلب بيانات المهلة (النشطة + المنتهية)
      final gracePeriodsSnapshots = await Future.wait([
        FirebaseFirestore.instance.collection('grace_periods').get(),
        FirebaseFirestore.instance.collection('ex_grace').get(),
        FirebaseFirestore.instance.collection('m_grace_periods').get(),
      ]);

      // 3. جلب بيانات النقدي
      final cashSnapshot =
          await FirebaseFirestore.instance.collection('cash').get();

      // حساب إجماليات الأقساط (النشطة + المنتهية)
      double installmentsPaid = 0;
      double installmentsRemaining = 0;
      double installmentsDue = 0;
      double installmentsDiscount = 0;
      double installmentsProfit = 0;
      double installmentsAll = 0;

      for (var snapshot in installmentsSnapshots) {
        for (var doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          installmentsPaid += data['total_paid'] ?? 0;
          installmentsRemaining += data['total_remaining'] ?? 0;
          installmentsDue += data['total_due'] ?? 0;
          installmentsDiscount += data['discount'] ?? 0;
          installmentsProfit += data['total_profit'] ?? 0;
        }
      }
      installmentsAll = installmentsPaid + installmentsRemaining;

      // حساب إجماليات المهلة (النشطة + المنتهية)
      double gracePeriodsPaid = 0;
      double gracePeriodsRemaining = 0;
      double gracePeriodsDue = 0;
      double gracePeriodsDiscount = 0;
      double gracePeriodsProfit = 0;
      double gracePeriodsAll = 0;

      for (var snapshot in gracePeriodsSnapshots) {
        for (var doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          gracePeriodsPaid += data['total_paid'] ?? 0;
          gracePeriodsRemaining += data['total_remaining'] ?? 0;
          gracePeriodsDue += data['total_due'] ?? 0;
          gracePeriodsDiscount += data['discount'] ?? 0;
          gracePeriodsProfit += data['total_profit'] ?? 0;
        }
      }
      gracePeriodsAll = gracePeriodsPaid + gracePeriodsRemaining;

      // حساب إجماليات النقدي
      double cashNetSale = 0;
      double cashProfit = 0;

      for (var doc in cashSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        cashNetSale += data['net_sale'] ?? 0;
        cashProfit += (data['net_sale'] ?? 0) - (data['net_purchase'] ?? 0);
      }

      // تطبيق القواعد الحسابية الصحيحة لجدول "جميع البيوع"
      setState(() {
        totalPaid =
            installmentsPaid +
            gracePeriodsPaid +
            cashNetSale; // ✅ المدفوع = (أقساط + مهلة + نقدي)
        totalRemaining =
            installmentsRemaining +
            gracePeriodsRemaining; // ✅ الباقي = (أقساط + مهلة)
        totalDue =
            installmentsDue + gracePeriodsDue; // ✅ المستحق = (أقساط + مهلة)
        totalDiscount =
            installmentsDiscount +
            gracePeriodsDiscount; // ✅ الخصم = (أقساط + مهلة)
        totalProfit =
            installmentsProfit +
            gracePeriodsProfit +
            cashProfit; // ✅ الربح = (أقساط + مهلة + نقدي)
        totalAll =
            installmentsAll + gracePeriodsAll; // ✅ الجميع = (أقساط + مهلة)
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في جلب البيانات: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: widget.headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'جميع البيوع',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(140),
              1: FixedColumnWidth(140),
              2: FixedColumnWidth(140),
              3: FixedColumnWidth(140),
              4: FixedColumnWidth(140),
              5: FixedColumnWidth(140),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: widget.headerColor.withOpacity(0.8),
                ),
                children: [
                  _buildHeaderCell('المدفوع اجمالاً'),
                  _buildHeaderCell('الباقي اجمالاً'),
                  _buildHeaderCell('المستحق اجمالاً'),
                  _buildHeaderCell('الخصم اجمالاً'),
                  _buildHeaderCell('الربح اجمالاً'),
                  _buildHeaderCell('الجميع'),
                ],
              ),
              if (isLoading)
                TableRow(
                  children: List.generate(
                    6,
                    (index) => _buildCell('جاري التحميل...', false),
                  ),
                )
              else
                TableRow(
                  children: [
                    _buildCell(_formatNumber(totalPaid)),
                    _buildCell(_formatNumber(totalRemaining)),
                    _buildCell(_formatNumber(totalDue)),
                    _buildCell(_formatNumber(totalDiscount)),
                    _buildCell(_formatNumber(totalProfit)),
                    _buildCell(_formatNumber(totalAll)),
                    // _buildCell(totalPaid.toStringAsFixed(2)),
                    // _buildCell(totalRemaining.toStringAsFixed(2)),
                    // _buildCell(totalDue.toStringAsFixed(2)),
                    // _buildCell(totalDiscount.toStringAsFixed(2)),
                    // _buildCell(totalProfit.toStringAsFixed(2)),
                    // _buildCell(totalAll.toStringAsFixed(2)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildCell(String text, [bool isHeader = false]) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Amiri',

              fontSize: isHeader ? 14 : 14,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.black : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class SalesTableWidget extends StatefulWidget {
  final Color color;
  final Color headerColor;

  const SalesTableWidget({
    super.key,
    required this.color,
    required this.headerColor,
  });

  @override
  _SalesTableWidgetState createState() => _SalesTableWidgetState();
}

class _SalesTableWidgetState extends State<SalesTableWidget> {
  int carsCount = 0;
  double carsTotal = 0;
  int homesCount = 0;
  double homesTotal = 0;
  int phonesCount = 0;
  double phonesTotal = 0;
  int idsCount = 0;
  double idsTotal = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    try {
      // جلب بيانات السيارات من sold_cars
      var carsSnapshot =
          await FirebaseFirestore.instance.collection('sold_cars').get();

      // جلب بيانات العقارات من sold_homes
      var homesSnapshot =
          await FirebaseFirestore.instance.collection('sold_homes').get();

      // جلب بيانات الجوالات من sold_phones
      var phonesSnapshot =
          await FirebaseFirestore.instance.collection('sold_phones').get();

      // جلب بيانات البطاقات من sold_ids
      var idsSnapshot =
          await FirebaseFirestore.instance.collection('sold_ids').get();

      // حساب إجماليات السيارات
      carsCount = carsSnapshot.docs.fold(0, (sum, doc) {
        return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
      });
      carsTotal = carsSnapshot.docs.fold(0.0, (sum, doc) {
        return sum +
            (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
      });

      // حساب إجماليات العقارات
      homesCount = homesSnapshot.docs.fold(0, (sum, doc) {
        return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
      });
      homesTotal = homesSnapshot.docs.fold(0.0, (sum, doc) {
        return sum +
            (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
      });

      // حساب إجماليات الجوالات
      phonesCount = phonesSnapshot.docs.fold(0, (sum, doc) {
        return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
      });
      phonesTotal = phonesSnapshot.docs.fold(0.0, (sum, doc) {
        return sum +
            (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
      });

      // حساب إجماليات البطاقات
      idsCount = idsSnapshot.docs.fold(0, (sum, doc) {
        return sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0);
      });
      idsTotal = idsSnapshot.docs.fold(0.0, (sum, doc) {
        return sum +
            (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0);
      });

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في جلب بيانات المبيعات: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: widget.headerColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Text(
            'المبيعات',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.black, width: 2.2),
          ),
          child: Table(
            border: TableBorder.all(color: Colors.black, width: 1.8),
            columnWidths: const {
              0: FixedColumnWidth(120),
              1: FixedColumnWidth(120),
              2: FixedColumnWidth(120),
              3: FixedColumnWidth(120),
              4: FixedColumnWidth(120),
              5: FixedColumnWidth(120),
              6: FixedColumnWidth(120),
              7: FixedColumnWidth(120),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: widget.headerColor.withOpacity(0.8),
                ),
                children: [
                  _buildMergedHeaderCell('السيارات'),
                  _buildEmptyCell(),
                  _buildMergedHeaderCell('العقارات'),
                  _buildEmptyCell(),
                  _buildMergedHeaderCell('الجوالات'),
                  _buildEmptyCell(),
                  _buildMergedHeaderCell('البطاقات'),
                  _buildEmptyCell(),
                ],
              ),
              TableRow(
                children: [
                  _buildCell('عدد السيارات', true),
                  _buildCell('السعر', true),
                  _buildCell('عدد العقارات', true),
                  _buildCell('السعر', true),
                  _buildCell('عدد الجوالات', true),
                  _buildCell('السعر', true),
                  _buildCell('عدد البطاقات', true),
                  _buildCell('السعر', true),
                ],
              ),
              if (isLoading)
                TableRow(
                  children: List.generate(
                    8,
                    (index) => _buildCell('جاري التحميل...', false),
                  ),
                )
              else
                TableRow(
                  children: [
                    _buildCell(carsCount.toString()),
                    _buildCell(_formatNumber(carsTotal)),
                    _buildCell(homesCount.toString()),
                    _buildCell(_formatNumber(homesTotal)),
                    _buildCell(phonesCount.toString()),
                    _buildCell(_formatNumber(phonesTotal)),
                    _buildCell(idsCount.toString()),
                    _buildCell(_formatNumber(idsTotal)),

                    // _buildCell(carsCount.toString()),
                    // _buildCell(carsTotal.toStringAsFixed(2)),
                    // _buildCell(homesCount.toString()),
                    // _buildCell(homesTotal.toStringAsFixed(2)),
                    // _buildCell(phonesCount.toString()),
                    // _buildCell(phonesTotal.toStringAsFixed(2)),
                    // _buildCell(idsCount.toString()),
                    // _buildCell(idsTotal.toStringAsFixed(2)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  TableCell _buildMergedHeaderCell(String text) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: const Border(
            right: BorderSide(color: Colors.white, width: 1.0),
          ),
          color: widget.headerColor.withOpacity(0.8),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  TableCell _buildEmptyCell() {
    return const TableCell(child: SizedBox.shrink());
  }

  TableCell _buildCell(String text, [bool isHeader = false]) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.all(12),
        color: isHeader ? widget.color.withOpacity(0.9) : widget.color,
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Amiri',

              fontSize: isHeader ? 14 : 14,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.black : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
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
