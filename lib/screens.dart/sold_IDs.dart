// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:su_hesapey25/screens.dart/go_sold.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class SoldIds extends StatefulWidget {
//   const SoldIds({super.key});

//   @override
//   _SoldHomesState createState() => _SoldHomesState();
// }

// class _SoldHomesState extends State<SoldIds> {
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

//       // تقسيم السجلات الكبيرة إلى صفحات متعددة
//       int pageSize = 20; // عدد السجلات في كل صفحة (يمكن تعديل العدد حسب الحاجة)
//       for (int i = 0; i < cars.length; i += pageSize) {
//         int endIndex =
//             (i + pageSize) < cars.length ? (i + pageSize) : cars.length;
//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//             build: (context) => [_buildPdfTablePage(cars.sublist(i, endIndex))],
//           ),
//         );
//       }

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name: 'كشف_البطاقات_المباعة_${DateTime.now().millisecondsSinceEpoch}',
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
//             'إدارة البطاقات',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             'البطاقات المباعة',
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
//             'تفاصيل البطاقات المباعة',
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
//                   _buildPdfHeaderCell('النوع'),
//                   _buildPdfHeaderCell('المواصفات'),
//                   _buildPdfHeaderCell('الملاحظات'),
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
//     setState(() => isSaving = true);

//     try {
//       final firestore = FirebaseFirestore.instance;
//       final batch = firestore.batch();

//       // حذف البيانات القديمة
//       final querySnapshot = await firestore.collection("sold_ids").get();
//       for (final doc in querySnapshot.docs) {
//         batch.delete(doc.reference);
//       }

//       // حفظ البيانات الجديدة
//       for (var car in soldCars) {
//         if (_isRowEmpty(car)) continue;

//         // إزالة التنسيق قبل الحفظ
//         String rawPrice = car['السعر']?.toString().replaceAll(',', '') ?? '0';
//         String rawTotal =
//             car['الإجمالي']?.toString().replaceAll(',', '') ?? '0';

//         batch.set(firestore.collection("sold_ids").doc(), {
//           'المسلسل': car['المسلسل'],
//           'نوع السيارة': car['نوع السيارة'],
//           'المواصفات': car['المواصفات'],
//           'الموديل': car['الموديل'],
//           'السعر': rawPrice, // حفظ بدون تنسيق
//           'العدد': car['العدد'],
//           'الإجمالي': rawTotal, // حفظ بدون تنسيق
//           'المالك': car['المالك'],
//           "timestamp": FieldValue.serverTimestamp(),
//         });
//       }

//       await batch.commit();
//       _showSuccessAndNavigate();
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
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

//   void _showSuccessAndNavigate() {
//     setState(() {
//       isSaving = false;
//       showSuccessDialog = true;
//     });

//     Future.delayed(const Duration(seconds: 1), () {
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => Go_Sold()),
//         );
//       }
//     });
//   }

//   String formatDecimalNumber(String value) {
//     if (value.isEmpty) return '0';

//     // إزالة أي تنسيق موجود
//     String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');

//     // التحقق من وجود فاصلة عشرية
//     bool hasDecimal = cleanValue.contains('.');
//     List<String> parts = hasDecimal ? cleanValue.split('.') : [cleanValue];

//     // تنسيق الجزء الصحيح
//     String integerPart = parts[0];
//     String formattedInteger = NumberFormat(
//       '#,###',
//       'ar',
//     ).format(int.tryParse(integerPart) ?? 0);

//     // إضافة الجزء العشري إذا موجود
//     return parts.length > 1
//         ? '$formattedInteger.${parts[1]}'
//         : formattedInteger;
//   }

//   void _loadData() async {
//     FirebaseFirestore firestore = FirebaseFirestore.instance;

//     try {
//       QuerySnapshot querySnapshot =
//           await firestore.collection("sold_ids").get();
//       List<Map<String, dynamic>> loadedCars = [];
//       docIds.clear();

//       for (var doc in querySnapshot.docs) {
//         // تنسيق الأرقام عند التحميل من Firestore
//         String total = doc['الإجمالي']?.toString() ?? '0';
//         String price = doc['السعر']?.toString() ?? '0';

//         loadedCars.add({
//           'id': doc.id,
//           'المسلسل': doc['المسلسل']?.toString() ?? '',
//           'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
//           'المواصفات': doc['المواصفات']?.toString() ?? '',
//           'الموديل': doc['الموديل']?.toString() ?? '',
//           'السعر': formatDecimalNumber(price), // تنسيق السعر
//           'العدد': doc['العدد']?.toString() ?? '',
//           'الإجمالي': formatDecimalNumber(total), // تنسيق الإجمالي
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
//             .collection("sold_ids")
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
//     String priceStr = soldCars[rowIndex]['السعر']?.toString() ?? '0';
//     priceStr = priceStr.replaceAll(',', ''); // إزالة التنسيق للحساب

//     double price = double.tryParse(priceStr) ?? 0.0;
//     int quantity =
//         int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
//     double total = price * quantity;

//     setState(() {
//       // حفظ القيمة الرقمية بدون تنسيق في البيانات الأساسية
//       soldCars[rowIndex]['الإجمالي'] = total.toString();

//       // تحديث واجهة المستخدم بقيمة منسقة
//       String controllerKey = '${rowIndex}_الإجمالي';
//       if (_controllers.containsKey(controllerKey)) {
//         _controllers[controllerKey]!.text = formatDecimalNumber(
//           total.toStringAsFixed(2),
//         );
//       }
//     });
//   }

//   int _calculateTotalQuantity() {
//     return soldCars.fold(0, (sum, row) {
//       return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
//     });
//   }

//   double _calculateGrandTotal() {
//     return soldCars.fold(0.0, (sum, row) {
//       try {
//         // إزالة التنسيق (الفاصلة) من القيمة قبل التحويل
//         String totalStr =
//             row['الإجمالي']?.toString().replaceAll(',', '') ?? '0';
//         return sum + (double.tryParse(totalStr) ?? 0.0);
//       } catch (e) {
//         debugPrint('Error calculating total for row: $e');
//         return sum;
//       }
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
//               style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text(
//                   "إلغاء",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontFamily: 'Amiri',
//                     color: Colors.blue,
//                   ),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   _deleteRow(index);
//                 },
//                 child: Text(
//                   "حذف",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontFamily: 'Amiri',
//                     color: Colors.red,
//                   ),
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
//               'اضافة عملية بيع جديدة',
//               textAlign: TextAlign.center,
//             ),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _buildDialogTextField(
//                     'النوع',
//                     dialogControllers['نوع السيارة']!,
//                   ),
//                   _buildDialogTextField(
//                     'المواصفات',
//                     dialogControllers['المواصفات']!,
//                   ),
//                   _buildDialogTextField(
//                     'الملاحظات',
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

//   void _confirmSave() {
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: Text("تأكيد الحفظ"),
//             content: Text(
//               "هل أنت متأكد أنك تريد حفظ البيانات؟",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontFamily: 'Amiri',
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text(
//                   "إلغاء",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontFamily: 'Amiri',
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
//                     fontSize: 16,
//                     fontFamily: 'Amiri',
//                     color: Colors.green,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           ),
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
//               fontFamily: 'Amiri',
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 14,
//               fontFamily: 'Amiri',
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeaderCell(String title, double flexValue) {
//     return Expanded(
//       flex: (flexValue * 10).round(),
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         decoration: BoxDecoration(
//           border: Border(
//             right: BorderSide(color: Colors.black, width: 1),
//             bottom: BorderSide(color: Colors.black, width: 1),
//           ),
//         ),
//         child: Text(
//           title,
//           textAlign: TextAlign.center,
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//             fontFamily: 'Amiri',
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//       ),
//     );
//   }

//   Widget _buildDataCell(int index, String key, double flexValue) {
//     // تحويل مفتاح الواجهة إلى مفتاح البيانات
//     String dataKey = key == 'النوع' ? 'نوع السيارة' : key;

//     String controllerKey = '${index}_$dataKey';
//     bool isEditing = editingIndex == index;
//     bool isReadOnly = dataKey == 'الإجمالي';
//     bool shouldFormat = dataKey == 'السعر' || dataKey == 'الإجمالي';

//     if (!_controllers.containsKey(controllerKey)) {
//       String initialValue = soldCars[index][dataKey]?.toString() ?? '';
//       if (shouldFormat && initialValue.isNotEmpty) {
//         initialValue = formatNumber(initialValue);
//       }
//       _controllers[controllerKey] = TextEditingController(text: initialValue);
//     }

//     return Expanded(
//       flex: (flexValue * 10).round(),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
//         decoration: BoxDecoration(
//           border: Border(
//             right: BorderSide(color: Colors.black, width: 1),
//             bottom: BorderSide(color: Colors.black, width: 1),
//           ),
//           color: index.isEven ? Colors.grey.shade50 : Colors.white,
//         ),
//         child:
//             isReadOnly
//                 ? Text(
//                   _controllers[controllerKey]!.text,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontFamily: 'Amiri',
//                     color: Colors.deepPurple,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 )
//                 : TextFormField(
//                   controller: _controllers[controllerKey],
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     color: Colors.black,
//                     fontSize: 16,
//                     fontFamily: 'Amiri',
//                     fontWeight: FontWeight.bold,
//                   ),
//                   keyboardType:
//                       shouldFormat
//                           ? const TextInputType.numberWithOptions(decimal: true)
//                           : TextInputType.text,
//                   decoration: const InputDecoration(
//                     border: InputBorder.none,
//                     isDense: true,
//                     contentPadding: EdgeInsets.zero,
//                   ),
//                   enabled: isEditing,
//                   onChanged: (value) {
//                     String newValue = value.replaceAll(',', '');
//                     if (shouldFormat) {
//                       double? parsed = double.tryParse(newValue);
//                       if (parsed != null) {
//                         String formatted = formatNumber(parsed.toString());
//                         _controllers[controllerKey]!.value = TextEditingValue(
//                           text: formatted,
//                           selection: TextSelection.collapsed(
//                             offset: formatted.length,
//                           ),
//                         );
//                         _onCellChanged(index, dataKey, parsed.toString());
//                         return;
//                       }
//                     }
//                     _onCellChanged(index, dataKey, newValue);
//                   },
//                 ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final columns = [
//       'النوع',
//       'المواصفات',
//       'الملاحظات',
//       'السعر',
//       'العدد',
//       'الإجمالي',
//       'المالك',
//     ];

//     final flexValues = [1.0, 1.5, 1.5, 0.75, 0.4, 1.0, 1.0];

//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'البطاقات المباعة',
//           style: TextStyle(
//             fontSize: 30,
//             color: Colors.yellow,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: const BackButton(color: Colors.white),
//       ),

//       body: Stack(
//         children: [
//           Column(
//             children: [
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.black, width: 1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Column(
//                       children: [
//                         // Header
//                         Container(
//                           color: Colors.grey.shade300,
//                           child: Row(
//                             children: [
//                               for (int i = 0; i < columns.length; i++)
//                                 _buildHeaderCell(columns[i], flexValues[i]),
//                               Container(
//                                 width: 100,
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 8,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   border: Border(
//                                     right: BorderSide(
//                                       color: Colors.black,
//                                       width: 1,
//                                     ),
//                                     bottom: BorderSide(
//                                       color: Colors.black,
//                                       width: 1,
//                                     ),
//                                   ),
//                                 ),
//                                 child: const Center(
//                                   child: Text(
//                                     'خيارات',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 16,
//                                       fontFamily: 'Amiri',
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         // Table Body
//                         Expanded(
//                           child: ListView.builder(
//                             itemCount: soldCars.length,
//                             itemBuilder: (context, index) {
//                               if (_isRowEmpty(soldCars[index])) {
//                                 return const SizedBox.shrink();
//                               }

//                               bool isEditing = editingIndex == index;
//                               return Row(
//                                 children: [
//                                   for (int i = 0; i < columns.length; i++)
//                                     _buildDataCell(
//                                       index,
//                                       columns[i],
//                                       flexValues[i],
//                                     ),
//                                   Container(
//                                     width: 100,
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 4,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       border: Border(
//                                         right: BorderSide(
//                                           color: Colors.black,
//                                           width: 1,
//                                         ),
//                                         bottom: BorderSide(
//                                           color: Colors.black,
//                                           width: 1,
//                                         ),
//                                       ),
//                                       color:
//                                           index.isEven
//                                               ? Colors.grey.shade50
//                                               : Colors.white,
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         isEditing
//                                             ? IconButton(
//                                               icon: const Icon(
//                                                 Icons.check,
//                                                 color: Colors.green,
//                                                 size: 20,
//                                               ),
//                                               onPressed: _cancelEditing,
//                                             )
//                                             : IconButton(
//                                               icon: const Icon(
//                                                 Icons.edit,
//                                                 color: Colors.blue,
//                                                 size: 20,
//                                               ),
//                                               onPressed:
//                                                   () => _enableEditing(index),
//                                             ),
//                                         IconButton(
//                                           icon: const Icon(
//                                             Icons.delete,
//                                             color: Colors.red,
//                                             size: 20,
//                                           ),
//                                           onPressed:
//                                               () => _confirmDelete(index),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               // Footer with Summary Cards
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
//                       formatNumber(_calculateTotalQuantity()),
//                     ),
//                     _buildSummaryCard(
//                       'مجموع الكل',
//                       formatNumber(_calculateGrandTotal()),
//                     ),
//                     Row(
//                       children: [
//                         FloatingActionButton(
//                           mini: true,
//                           onPressed: _showAddCarDialog,
//                           child: const Icon(Icons.add),
//                           backgroundColor: Colors.blue,
//                         ),
//                         const SizedBox(width: 10),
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
//                                   ? const CircularProgressIndicator(
//                                     color: Colors.white,
//                                   )
//                                   : const Icon(
//                                     Icons.picture_as_pdf,
//                                     color: Colors.white,
//                                   ),
//                         ),
//                         const SizedBox(width: 10),
//                         FloatingActionButton(
//                           heroTag: 'save_button',
//                           onPressed: isSaving ? null : _confirmSave,
//                           backgroundColor:
//                               isSaving ? Colors.grey : Colors.green,
//                           mini: true,
//                           child:
//                               isSaving
//                                   ? const CircularProgressIndicator(
//                                     color: Colors.white,
//                                   )
//                                   : const Icon(Icons.save, color: Colors.white),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           if (isSaving) const Center(child: CircularProgressIndicator()),

//           if (showSuccessDialog)
//             Center(
//               child: Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(15),
//                   boxShadow: [
//                     const BoxShadow(color: Colors.black26, blurRadius: 10),
//                   ],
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
//                         fontFamily: 'Amiri',
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'سيتم الانتقال الآن...',
//                       style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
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
//                         fontSize: 16,
//                         fontFamily: 'Amiri',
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

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/go_sold.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class SoldIds extends StatefulWidget {
  const SoldIds({super.key});

  @override
  _SoldHomesState createState() => _SoldHomesState();
}

class _SoldHomesState extends State<SoldIds> {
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

  // ============================ PDF ============================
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

      int pageSize = 20;
      for (int i = 0; i < cars.length; i += pageSize) {
        int endIndex =
            (i + pageSize) < cars.length ? (i + pageSize) : cars.length;
        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build: (context) => [_buildPdfTablePage(cars.sublist(i, endIndex))],
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'كشف_البطاقات_المباعة_${DateTime.now().millisecondsSinceEpoch}',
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
            'إدارة البطاقات',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            'البطاقات المباعة',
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
            'تفاصيل البطاقات المباعة',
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
                  _buildPdfHeaderCell('النوع'),
                  _buildPdfHeaderCell('المواصفات'),
                  _buildPdfHeaderCell('الملاحظات'),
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

  // ============================ SAVE ============================
  Future<void> _saveData() async {
    setState(() => isSaving = true);

    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      // جلب الـ IDs الموجودة حالياً في الفايربيس
      final querySnapshot = await firestore.collection("sold_ids").get();
      final existingIds = querySnapshot.docs.map((d) => d.id).toSet();

      // الصفوف الفعلية اللي فيها بيانات
      final validRows = soldCars.where((car) => !_isRowEmpty(car)).toList();

      final currentIds = <String>{};

      for (var car in validRows) {
        String rawPrice = car['السعر']?.toString().replaceAll(',', '') ?? '0';
        String rawTotal =
            car['الإجمالي']?.toString().replaceAll(',', '') ?? '0';

        final data = {
          'المسلسل': car['المسلسل'],
          'نوع السيارة': car['نوع السيارة'],
          'المواصفات': car['المواصفات'],
          'الموديل': car['الموديل'],
          'السعر': rawPrice,
          'العدد': car['العدد'],
          'الإجمالي': rawTotal,
          'المالك': car['المالك'],
          'timestamp': FieldValue.serverTimestamp(),
        };

        if (car['id'] != null && existingIds.contains(car['id'])) {
          // تحديث فقط
          batch.update(firestore.collection("sold_ids").doc(car['id']), data);
          currentIds.add(car['id']);
        } else {
          // إضافة جديدة
          final newDoc = firestore.collection("sold_ids").doc();
          batch.set(newDoc, data);
          currentIds.add(newDoc.id);
        }
      }

      // حذف الصفوف اللي اتشالت من الجدول فقط
      for (final oldId in existingIds) {
        if (!currentIds.contains(oldId)) {
          batch.delete(firestore.collection("sold_ids").doc(oldId));
        }
      }

      await batch.commit();
      _showSuccessAndNavigate();
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ حدث خطأ أثناء الحفظ: $e")));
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

  // void _showSuccessAndNavigate() {
  //   setState(() {
  //     isSaving = false;
  //     showSuccessDialog = true;
  //   });

  //   Future.delayed(const Duration(seconds: 1), () {
  //     if (mounted) {
  //       Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(builder: (context) => Go_Sold()),
  //       );
  //     }
  //   });
  // }
  void _showSuccessAndNavigate() {
    setState(() {
      isSaving = false;
      showSuccessDialog = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        // ✅ الرجوع للصفحة اللي قبل صفحة البطاقات مباشرة
        Navigator.pop(context);
      }
    });
  }

  String formatDecimalNumber(String value) {
    if (value.isEmpty) return '0';

    String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');

    bool hasDecimal = cleanValue.contains('.');
    List<String> parts = hasDecimal ? cleanValue.split('.') : [cleanValue];

    String integerPart = parts[0];
    String formattedInteger = NumberFormat(
      '#,###',
      'ar',
    ).format(int.tryParse(integerPart) ?? 0);

    return parts.length > 1
        ? '$formattedInteger.${parts[1]}'
        : formattedInteger;
  }

  // ============================ LOAD ============================
  void _loadData() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      QuerySnapshot querySnapshot =
          await firestore.collection("sold_ids").get();
      List<Map<String, dynamic>> loadedCars = [];
      docIds.clear();

      // ✅ مسح الـ controllers القديمة علشان تتعمل من جديد بالقيم الجديدة
      _controllers.values.forEach((c) => c.dispose());
      _controllers.clear();

      for (var doc in querySnapshot.docs) {
        String total = doc['الإجمالي']?.toString() ?? '0';
        String price = doc['السعر']?.toString() ?? '0';

        loadedCars.add({
          'id': doc.id,
          'المسلسل': doc['المسلسل']?.toString() ?? '',
          'نوع السيارة': doc['نوع السيارة']?.toString() ?? '',
          'المواصفات': doc['المواصفات']?.toString() ?? '',
          'الموديل': doc['الموديل']?.toString() ?? '',
          'السعر': formatDecimalNumber(price),
          'العدد': doc['العدد']?.toString() ?? '',
          'الإجمالي': formatDecimalNumber(total),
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
            .collection("sold_ids")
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
    String priceStr = soldCars[rowIndex]['السعر']?.toString() ?? '0';
    priceStr = priceStr.replaceAll(',', '');

    double price = double.tryParse(priceStr) ?? 0.0;
    int quantity =
        int.tryParse(soldCars[rowIndex]['العدد']?.toString() ?? '0') ?? 0;
    double total = price * quantity;

    setState(() {
      soldCars[rowIndex]['الإجمالي'] = total.toString();

      String controllerKey = '${rowIndex}_الإجمالي';
      if (_controllers.containsKey(controllerKey)) {
        _controllers[controllerKey]!.text = formatDecimalNumber(
          total.toStringAsFixed(2),
        );
      }
    });
  }

  int _calculateTotalQuantity() {
    return soldCars.fold(0, (sum, row) {
      return sum + (int.tryParse(row['العدد']?.toString() ?? '0') ?? 0);
    });
  }

  double _calculateGrandTotal() {
    return soldCars.fold(0.0, (sum, row) {
      try {
        String totalStr =
            row['الإجمالي']?.toString().replaceAll(',', '') ?? '0';
        return sum + (double.tryParse(totalStr) ?? 0.0);
      } catch (e) {
        debugPrint('Error calculating total for row: $e');
        return sum;
      }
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
              style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "إلغاء",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    color: Colors.blue,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _deleteRow(index);
                },
                child: Text(
                  "حذف",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    color: Colors.red,
                  ),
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
              'اضافة عملية بيع جديدة',
              textAlign: TextAlign.center,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDialogTextField(
                    'النوع',
                    dialogControllers['نوع السيارة']!,
                  ),
                  _buildDialogTextField(
                    'المواصفات',
                    dialogControllers['المواصفات']!,
                  ),
                  _buildDialogTextField(
                    'الملاحظات',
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

  void _confirmSave() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("تأكيد الحفظ"),
            content: Text(
              "هل أنت متأكد أنك تريد حفظ البيانات؟",
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "إلغاء",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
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
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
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
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title, double flexValue) {
    return Expanded(
      flex: (flexValue * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.black, width: 1),
            bottom: BorderSide(color: Colors.black, width: 1),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFamily: 'Amiri',
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildDataCell(int index, String key, double flexValue) {
    // ✅ ربط أعمدة الـ UI بحقول الفايربيس
    String dataKey = key;
    if (key == 'النوع') dataKey = 'نوع السيارة';
    if (key == 'الملاحظات') dataKey = 'الموديل';

    String controllerKey = '${index}_$dataKey';
    bool isEditing = editingIndex == index;
    // ✅ المسلسل والإجمالي للقراءة فقط
    bool isReadOnly = dataKey == 'الإجمالي' || dataKey == 'المسلسل';
    bool shouldFormat = dataKey == 'السعر' || dataKey == 'الإجمالي';

    if (!_controllers.containsKey(controllerKey)) {
      String initialValue = soldCars[index][dataKey]?.toString() ?? '';
      if (shouldFormat && initialValue.isNotEmpty) {
        initialValue = formatNumber(initialValue);
      }
      _controllers[controllerKey] = TextEditingController(text: initialValue);
    }

    return Expanded(
      flex: (flexValue * 10).round(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.black, width: 1),
            bottom: BorderSide(color: Colors.black, width: 1),
          ),
          color: index.isEven ? Colors.grey.shade50 : Colors.white,
        ),
        child:
            isReadOnly
                ? Text(
                  _controllers[controllerKey]!.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                )
                : TextFormField(
                  controller: _controllers[controllerKey],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Amiri',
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
                        _controllers[controllerKey]!.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(
                            offset: formatted.length,
                          ),
                        );
                        _onCellChanged(index, dataKey, parsed.toString());
                        return;
                      }
                    }
                    _onCellChanged(index, dataKey, newValue);
                  },
                ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ إضافة المسلسل كأول عمود + ربط الأسماء
    final columns = [
      'المسلسل',
      'النوع',
      'المواصفات',
      'الملاحظات',
      'السعر',
      'العدد',
      'الإجمالي',
      'المالك',
    ];

    final flexValues = [0.4, 1.0, 1.5, 1.5, 0.75, 0.4, 1.0, 1.0];

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'البطاقات المباعة',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: const BackButton(color: Colors.white),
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
                      border: Border.all(color: Colors.black, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        // Header
                        Container(
                          color: Colors.grey.shade300,
                          child: Row(
                            children: [
                              for (int i = 0; i < columns.length; i++)
                                _buildHeaderCell(columns[i], flexValues[i]),
                              Container(
                                width: 100,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    right: BorderSide(
                                      color: Colors.black,
                                      width: 1,
                                    ),
                                    bottom: BorderSide(
                                      color: Colors.black,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'خيارات',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      fontFamily: 'Amiri',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Table Body
                        Expanded(
                          child: ListView.builder(
                            itemCount: soldCars.length,
                            itemBuilder: (context, index) {
                              if (_isRowEmpty(soldCars[index])) {
                                return const SizedBox.shrink();
                              }

                              bool isEditing = editingIndex == index;
                              return Row(
                                children: [
                                  for (int i = 0; i < columns.length; i++)
                                    _buildDataCell(
                                      index,
                                      columns[i],
                                      flexValues[i],
                                    ),
                                  Container(
                                    width: 100,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(
                                          color: Colors.black,
                                          width: 1,
                                        ),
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
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        isEditing
                                            ? IconButton(
                                              icon: const Icon(
                                                Icons.check,
                                                color: Colors.green,
                                                size: 20,
                                              ),
                                              onPressed: _cancelEditing,
                                            )
                                            : IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                                size: 20,
                                              ),
                                              onPressed:
                                                  () => _enableEditing(index),
                                            ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                          onPressed:
                                              () => _confirmDelete(index),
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
                  ),
                ),
              ),

              // Footer with Summary Cards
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
                          child: const Icon(Icons.add),
                          backgroundColor: Colors.blue,
                        ),
                        const SizedBox(width: 10),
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
                          onPressed: isSaving ? null : _confirmSave,
                          backgroundColor:
                              isSaving ? Colors.grey : Colors.green,
                          mini: true,
                          child:
                              isSaving
                                  ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                  : const Icon(Icons.save, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (isSaving) const Center(child: CircularProgressIndicator()),

          if (showSuccessDialog)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    const BoxShadow(color: Colors.black26, blurRadius: 10),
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
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'سيتم الانتقال الآن...',
                      style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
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
                        fontSize: 16,
                        fontFamily: 'Amiri',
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
