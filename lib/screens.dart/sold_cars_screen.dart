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

//       // إضافة صفحة الملخص
//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//           build: (context) => [_buildPdfSummaryPage(cars)],
//         ),
//       );

//       // تقسيم البيانات إلى صفحات أصغر (مثلاً 50 صفاً لكل صفحة)
//       final totalPages = (cars.length / 50).ceil(); // حساب عدد الصفحات

//       for (int i = 1; i <= totalPages; i++) {
//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//             build: (context) => [_buildPdfTablePage(cars, i)],
//           ),
//         );
//       }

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

//   pdfLib.Widget _buildPdfTablePage(
//     List<Map<String, dynamic>> cars,
//     int pageNumber,
//   ) {
//     int itemsPerPage = 35; // عدد العناصر في كل صفحة
//     int startIndex = (pageNumber - 1) * itemsPerPage;
//     int endIndex =
//         (pageNumber * itemsPerPage) < cars.length
//             ? pageNumber * itemsPerPage
//             : cars.length;

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'تفاصيل السيارات المباعة - الصفحة $pageNumber',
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
//                   .sublist(startIndex, endIndex) // اختيار جزء من البيانات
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

//   Widget _buildDataCell(int index, String key, double flexValue) {
//     String controllerKey = '${index}_$key';

//     bool isEditing = editingIndex == index;
//     bool isReadOnly = key == 'المسلسل' || key == 'الإجمالي';
//     bool shouldFormat = key == 'السعر' || key == 'الإجمالي';

//     // Init controller if needed
//     if (!_controllers.containsKey(controllerKey)) {
//       String initialValue = soldCars[index][key]?.toString() ?? '';
//       if (shouldFormat && initialValue.isNotEmpty) {
//         initialValue = formatNumber(initialValue);
//       }
//       _controllers[controllerKey] = TextEditingController(text: initialValue);
//     }

//     final controller = _controllers[controllerKey]!;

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
//                   controller.text,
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
//                   controller: controller,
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
//                         controller.value = TextEditingValue(
//                           text: formatted,
//                           selection: TextSelection.collapsed(
//                             offset: formatted.length,
//                           ),
//                         );
//                         _onCellChanged(index, key, parsed.toString());
//                         return;
//                       }
//                     }
//                     _onCellChanged(index, key, newValue);
//                   },
//                 ),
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
//                 fontSize: 18,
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

//   @override
//   Widget build(BuildContext context) {
//     final columns = [
//       'نوع السيارة',
//       'المواصفات',
//       'الموديل',
//       'السعر',
//       'العدد',
//       'الإجمالي',
//       'المالك',
//     ];

//     final flexValues = [1.0, 1.5, 0.8, 0.75, 0.4, 1.0, 2.0];

//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text(
//           'السيارات المباعة',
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
//                           child: Table(
//                             border:
//                                 TableBorder(), // إزالة جميع الحدود من الهيدر
//                             columnWidths: {
//                               for (int i = 0; i < columns.length; i++)
//                                 i: FlexColumnWidth(flexValues[i]),
//                               columns.length: const FixedColumnWidth(100),
//                             },
//                             children: [
//                               TableRow(
//                                 children: [
//                                   for (int i = 0; i < columns.length; i++)
//                                     _buildHeaderCell(columns[i]),
//                                   _buildHeaderCell('خيارات'),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),

//                         // Table Body
//                         Expanded(
//                           child: SingleChildScrollView(
//                             child: Table(
//                               border: TableBorder(
//                                 horizontalInside: BorderSide(
//                                   color: Colors.black,
//                                   width: 1,
//                                 ),
//                                 verticalInside: BorderSide(
//                                   color: Colors.black,
//                                   width: 1,
//                                 ),
//                                 left: BorderSide(color: Colors.black, width: 1),
//                                 right: BorderSide(
//                                   color: Colors.black,
//                                   width: 1,
//                                 ),
//                                 bottom: BorderSide(
//                                   color: Colors.black,
//                                   width: 1,
//                                 ),
//                               ),
//                               columnWidths: {
//                                 for (int i = 0; i < columns.length; i++)
//                                   i: FlexColumnWidth(flexValues[i]),
//                                 columns.length: const FixedColumnWidth(100),
//                               },
//                               children: [
//                                 for (
//                                   int index = 0;
//                                   index < soldCars.length;
//                                   index++
//                                 )
//                                   if (!_isRowEmpty(soldCars[index]))
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color:
//                                             index.isEven
//                                                 ? Colors.grey.shade50
//                                                 : Colors.white,
//                                       ),
//                                       children: [
//                                         for (int i = 0; i < columns.length; i++)
//                                           _buildTableCell(index, columns[i]),
//                                         _buildActionCell(index),
//                                       ],
//                                     ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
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

//   Widget _buildHeaderCell(String title, {double? width}) {
//     return Container(
//       width: width,
//       padding: const EdgeInsets.symmetric(vertical: 12),
//       child: Text(
//         title,
//         textAlign: TextAlign.center,
//         style: const TextStyle(
//           fontWeight: FontWeight.bold,
//           fontSize: 16,
//           fontFamily: 'Amiri',
//         ),
//       ),
//     );
//   }

//   Widget _buildTableCell(int index, String key) {
//     bool isEditing = editingIndex == index;
//     bool isReadOnly = key == 'المسلسل' || key == 'الإجمالي';
//     bool shouldFormat = key == 'السعر' || key == 'الإجمالي';

//     String controllerKey = '${index}_$key';
//     if (!_controllers.containsKey(controllerKey)) {
//       String initialValue = soldCars[index][key]?.toString() ?? '';
//       if (shouldFormat && initialValue.isNotEmpty) {
//         initialValue = formatNumber(initialValue);
//       }
//       _controllers[controllerKey] = TextEditingController(text: initialValue);
//     }

//     final controller = _controllers[controllerKey]!;

//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child:
//           isReadOnly
//               ? Text(
//                 controller.text,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontFamily: 'Amiri',
//                   color: Colors.deepPurple,
//                   fontWeight: FontWeight.bold,
//                 ),
//               )
//               : TextFormField(
//                 controller: controller,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   color: Colors.black,
//                   fontSize: 16,
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                 ),
//                 keyboardType:
//                     shouldFormat
//                         ? const TextInputType.numberWithOptions(decimal: true)
//                         : TextInputType.text,
//                 decoration: const InputDecoration(
//                   border: InputBorder.none,
//                   isDense: true,
//                   contentPadding: EdgeInsets.zero,
//                 ),
//                 enabled: isEditing,
//                 onChanged: (value) {
//                   String newValue = value.replaceAll(',', '');
//                   if (shouldFormat) {
//                     double? parsed = double.tryParse(newValue);
//                     if (parsed != null) {
//                       String formatted = formatNumber(parsed.toString());
//                       controller.value = TextEditingValue(
//                         text: formatted,
//                         selection: TextSelection.collapsed(
//                           offset: formatted.length,
//                         ),
//                       );
//                       _onCellChanged(index, key, parsed.toString());
//                       return;
//                     }
//                   }
//                   _onCellChanged(index, key, newValue);
//                 },
//               ),
//     );
//   }

//   Widget _buildActionCell(int index) {
//     bool isEditing = editingIndex == index;

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           isEditing
//               ? IconButton(
//                 icon: const Icon(Icons.check, color: Colors.green),
//                 onPressed: _cancelEditing,
//               )
//               : IconButton(
//                 iconSize: 14,
//                 icon: const Icon(Icons.edit, color: Colors.blue),
//                 onPressed: () => _enableEditing(index),
//               ),
//           IconButton(
//             iconSize: 14,
//             icon: const Icon(Icons.delete, color: Colors.red),
//             onPressed: () => _confirmDelete(index),
//           ),
//         ],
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

      final totalPages = (cars.length / 50).ceil();

      for (int i = 1; i <= totalPages; i++) {
        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build: (context) => [_buildPdfTablePage(cars, i)],
          ),
        );
      }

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

  pdfLib.Widget _buildPdfTablePage(
    List<Map<String, dynamic>> cars,
    int pageNumber,
  ) {
    int itemsPerPage = 35;
    int startIndex = (pageNumber - 1) * itemsPerPage;
    int endIndex =
        (pageNumber * itemsPerPage) < cars.length
            ? pageNumber * itemsPerPage
            : cars.length;

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'تفاصيل السيارات المباعة - الصفحة $pageNumber',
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
                  .sublist(startIndex, endIndex)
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
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      // جلب الـ IDs الموجودة حالياً في الفايربيس
      final querySnapshot = await firestore.collection("sold_cars").get();
      final existingIds = querySnapshot.docs.map((d) => d.id).toSet();

      final batch = firestore.batch();
      final currentIds = <String>{};

      for (var i = 0; i < soldCars.length; i++) {
        if (_isRowEmpty(soldCars[i])) continue;

        final car = soldCars[i];
        final data = {
          'المسلسل': car['المسلسل'],
          'نوع السيارة': car['نوع السيارة'],
          'المواصفات': car['المواصفات'],
          'الموديل': car['الموديل'],
          'السعر': car['السعر']?.toString().replaceAll(',', '') ?? '0',
          'العدد': car['العدد'],
          'الإجمالي': car['الإجمالي']?.toString().replaceAll(',', '') ?? '0',
          'المالك': car['المالك'],
          'timestamp': FieldValue.serverTimestamp(),
        };

        if (car['id'] != null && existingIds.contains(car['id'])) {
          // تحديث فقط
          batch.update(firestore.collection("sold_cars").doc(car['id']), data);
          currentIds.add(car['id']);
        } else {
          // إضافة جديدة
          final newDoc = firestore.collection("sold_cars").doc();
          batch.set(newDoc, data);
          currentIds.add(newDoc.id);
        }
      }

      // حذف فقط الصفوف اللي اتشالت
      for (final oldId in existingIds) {
        if (!currentIds.contains(oldId)) {
          batch.delete(firestore.collection("sold_cars").doc(oldId));
        }
      }

      await batch.commit();

      setState(() {
        showSuccessDialog = true;
        isSaving = false;
        editingIndex = null;
      });

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          // ✅ الرجوع للصفحة السابقة مباشرة
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Go_Sold()),
            );
          }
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

  // ============================ LOAD ============================
  Future<void> _loadData() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      QuerySnapshot querySnapshot =
          await firestore.collection("sold_cars").get();
      List<Map<String, dynamic>> loadedCars = [];
      docIds.clear();

      // ✅ مسح الـ controllers القديمة
      _controllers.values.forEach((c) => c.dispose());
      _controllers.clear();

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

      String controllerKey = '${rowIndex}_الإجمالي';
      if (_controllers.containsKey(controllerKey)) {
        _controllers[controllerKey]!.text = formatNumber(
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

  Widget _buildDataCell(int index, String key, double flexValue) {
    String controllerKey = '${index}_$key';

    bool isEditing = editingIndex == index;
    bool isReadOnly = key == 'المسلسل' || key == 'الإجمالي';
    bool shouldFormat = key == 'السعر' || key == 'الإجمالي';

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
                    fontFamily: 'Amiri',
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
              style: TextStyle(
                fontSize: 18,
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

  @override
  Widget build(BuildContext context) {
    // ✅ إضافة المسلسل كأول عمود
    final columns = [
      'المسلسل',
      'نوع السيارة',
      'المواصفات',
      'الموديل',
      'السعر',
      'العدد',
      'الإجمالي',
      'المالك',
    ];

    final flexValues = [0.4, 1.0, 1.5, 0.8, 0.75, 0.4, 1.0, 2.0];

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'السيارات المباعة',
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
                          child: Table(
                            border: TableBorder(),
                            columnWidths: {
                              for (int i = 0; i < columns.length; i++)
                                i: FlexColumnWidth(flexValues[i]),
                              columns.length: const FixedColumnWidth(100),
                            },
                            children: [
                              TableRow(
                                children: [
                                  for (int i = 0; i < columns.length; i++)
                                    _buildHeaderCell(columns[i]),
                                  _buildHeaderCell('خيارات'),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Table Body
                        Expanded(
                          child: SingleChildScrollView(
                            child: Table(
                              border: TableBorder(
                                horizontalInside: BorderSide(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                verticalInside: BorderSide(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                left: BorderSide(color: Colors.black, width: 1),
                                right: BorderSide(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                bottom: BorderSide(
                                  color: Colors.black,
                                  width: 1,
                                ),
                              ),
                              columnWidths: {
                                for (int i = 0; i < columns.length; i++)
                                  i: FlexColumnWidth(flexValues[i]),
                                columns.length: const FixedColumnWidth(100),
                              },
                              children: [
                                for (
                                  int index = 0;
                                  index < soldCars.length;
                                  index++
                                )
                                  if (!_isRowEmpty(soldCars[index]))
                                    TableRow(
                                      decoration: BoxDecoration(
                                        color:
                                            index.isEven
                                                ? Colors.grey.shade50
                                                : Colors.white,
                                      ),
                                      children: [
                                        for (int i = 0; i < columns.length; i++)
                                          _buildTableCell(index, columns[i]),
                                        _buildActionCell(index),
                                      ],
                                    ),
                              ],
                            ),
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

  Widget _buildHeaderCell(String title, {double? width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          fontFamily: 'Amiri',
        ),
      ),
    );
  }

  Widget _buildTableCell(int index, String key) {
    bool isEditing = editingIndex == index;
    bool isReadOnly = key == 'المسلسل' || key == 'الإجمالي';
    bool shouldFormat = key == 'السعر' || key == 'الإجمالي';

    String controllerKey = '${index}_$key';
    if (!_controllers.containsKey(controllerKey)) {
      String initialValue = soldCars[index][key]?.toString() ?? '';
      if (shouldFormat && initialValue.isNotEmpty) {
        initialValue = formatNumber(initialValue);
      }
      _controllers[controllerKey] = TextEditingController(text: initialValue);
    }

    final controller = _controllers[controllerKey]!;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child:
          isReadOnly
              ? Text(
                controller.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Amiri',
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                ),
              )
              : TextFormField(
                controller: controller,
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
    );
  }

  Widget _buildActionCell(int index) {
    bool isEditing = editingIndex == index;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isEditing
              ? IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: _cancelEditing,
              )
              : IconButton(
                iconSize: 14,
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _enableEditing(index),
              ),
          IconButton(
            iconSize: 14,
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _confirmDelete(index),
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
