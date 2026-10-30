// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';

// class LoansScreen extends StatefulWidget {
//   const LoansScreen({super.key});

//   @override
//   _LoansScreenState createState() => _LoansScreenState();
// }

// class _LoansScreenState extends State<LoansScreen> {
//   final List<TextEditingController> controllers = List.generate(
//     8, // ✅ زيادة العدد لإضافة رقم الهوية
//     (index) => TextEditingController(),
//   );

//   bool isSaving = false;
//   bool showSuccessDialog = false;

//   final List<String> columnNames = [
//     "اسم العميل", // 0
//     "المبلغ", // 1
//     "تاريخ القرض", // 2
//     "تاريخ بداية السداد", // 3
//     "المجموع", // 4
//     "الباقى", // 5
//     "رقم الهوية", // 6 ✅ جديد (قبل الملاحظات)
//     "الملاحظات", // 7
//   ];

//   // ✅ الحقول اللي هياخد عليها تنسيق الفواصل التلقائي
//   // 1: المبلغ، 4: المجموع، 5: الباقي
//   final List<int> _formattedFields = [1, 4, 5];

//   @override
//   void initState() {
//     super.initState();
//     controllers[1].addListener(_updateCalculatedFields); // المبلغ
//   }

//   // ✅ دالة مساعدة لإزالة الفواصل قبل التحويل
//   double _parseNum(String text) {
//     if (text.isEmpty) return 0;
//     final cleaned = text
//         .replaceAll(',', '')
//         .replaceAll('٬', '')
//         .replaceAll('،', '')
//         .replaceAll(' ', '');
//     return double.tryParse(cleaned) ?? 0;
//   }

//   // ✅ تنسيق الأرقام بفواصل عربية بأقصى رقمين عشريين
//   String _formatNumber(dynamic value) {
//     try {
//       final number =
//           value is num ? value.toDouble() : _parseNum(value.toString());
//       return NumberFormat('#,##0.##', 'ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   void _updateCalculatedFields() {
//     setState(() {
//       if (controllers[1].text.isNotEmpty) {
//         final amount = _parseNum(controllers[1].text);
//         // ✅ تنسيق المجموع والباقي بفواصل
//         controllers[4].text = _formatNumber(amount);
//         controllers[5].text = _formatNumber(amount);
//       } else {
//         controllers[4].text = '';
//         controllers[5].text = '';
//       }
//     });
//   }

//   void saveLoanData() async {
//     // التحقق من الحقول المطلوبة
//     bool hasEmptyFields = false;
//     String emptyFields = '';

//     // التحقق من كل حقل ما عدا الملاحظات (index 7)
//     for (int i = 0; i < controllers.length; i++) {
//       if (i == 7) continue; // تجاهل الملاحظات
//       if (controllers[i].text.isEmpty) {
//         hasEmptyFields = true;
//         emptyFields += '${columnNames[i]}\n';
//       }
//     }

//     if (hasEmptyFields) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             '⚠️ يرجى إكمال الحقول التالية:\n$emptyFields',
//             style: TextStyle(fontSize: 16),
//           ),
//           backgroundColor: Colors.red,
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     if (isSaving) return;

//     setState(() => isSaving = true);

//     FirebaseFirestore firestore = FirebaseFirestore.instance;
//     Map<String, dynamic> loanData = {
//       "customer_name": controllers[0].text,
//       "amount": _parseNum(controllers[1].text),
//       "loan_date": controllers[2].text,
//       "payment_start_date": controllers[3].text,
//       "total": _parseNum(controllers[4].text),
//       "remaining": _parseNum(controllers[5].text),
//       "id_number": controllers[6].text, // ✅ رقم الهوية
//       "search": controllers[6].text, // ✅ للبحث برقم الهوية
//       "notes": controllers[7].text,
//       "timestamp": FieldValue.serverTimestamp(),
//     };

//     try {
//       await firestore.collection("loans").add(loanData);
//       setState(() => showSuccessDialog = true);

//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) {
//           setState(() {
//             showSuccessDialog = false;
//             isSaving = false;
//             for (var controller in controllers) {
//               controller.clear();
//             }
//           });
//         }
//       });
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
//       );
//     }
//   }

//   Future<void> _selectDate(BuildContext context, int index) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//       builder: (BuildContext context, Widget? child) {
//         return Theme(
//           data: ThemeData.light().copyWith(
//             colorScheme: ColorScheme.light(
//               primary: Colors.blue.shade800,
//               onPrimary: Colors.white,
//               surface: Colors.white,
//               onSurface: Colors.black,
//             ),
//             dialogBackgroundColor: Colors.white,
//           ),
//           child: child!,
//         );
//       },
//     );
//     if (picked != null) {
//       setState(() {
//         controllers[index].text = DateFormat('yyyy-MM-dd').format(picked);
//       });
//     }
//   }

//   int _convertArabicMonthToNumber(String month) {
//     Map<String, int> arabicMonths = {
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
//     int index,
//   ) async {
//     TextEditingController dayController = TextEditingController();
//     TextEditingController monthController = TextEditingController();
//     TextEditingController yearController = TextEditingController();

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text("أدخل التاريخ يدويًا", textAlign: TextAlign.center),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: dayController,
//                 decoration: InputDecoration(
//                   labelText: "اليوم (رقم)",
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(height: 10),
//               TextField(
//                 controller: monthController,
//                 decoration: InputDecoration(
//                   labelText: "الشهر (اسم أو رقم)",
//                   border: OutlineInputBorder(),
//                   hintText: "مثال: ربيع الأول أو 3",
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(height: 10),
//               TextField(
//                 controller: yearController,
//                 decoration: InputDecoration(
//                   labelText: "السنة (رقم)",
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//           actions: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text("إلغاء", style: TextStyle(color: Colors.red)),
//                 ),
//                 TextButton(
//                   onPressed: () {
//                     final date = _parseManualDate(
//                       dayController.text,
//                       monthController.text,
//                       yearController.text,
//                     );

//                     if (date != null) {
//                       setState(() {
//                         controllers[index].text = DateFormat(
//                           'yyyy-MM-dd',
//                         ).format(date);
//                       });
//                       Navigator.pop(context);
//                     } else {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(
//                             "⚠️ تاريخ غير صحيح. يرجى التحقق من المدخلات",
//                           ),
//                         ),
//                       );
//                     }
//                   },
//                   child: Text(
//                     "حفظ",
//                     style: TextStyle(color: Colors.blue.shade800),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         );
//       },
//     );
//   }

//   DateTime? _parseManualDate(String day, String month, String year) {
//     try {
//       int dayInt = int.tryParse(day) ?? 0;
//       int monthInt = int.tryParse(month) ?? _convertArabicMonthToNumber(month);
//       int yearInt = int.tryParse(year) ?? 0;

//       if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
//         return DateTime(yearInt, monthInt, dayInt);
//       }
//       return null;
//     } catch (e) {
//       return null;
//     }
//   }

//   // ✅ بناء الحقول النصية (مع تنسيق الفواصل للحقول الرقمية)
//   Widget _buildTextField(
//     String label,
//     IconData icon,
//     int index, {
//     bool isNumber = false,
//   }) {
//     final shouldFormat = _formattedFields.contains(index);

//     return TextField(
//       controller: controllers[index],
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(),
//         contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//       ),
//       keyboardType:
//           isNumber
//               ? TextInputType.numberWithOptions(decimal: true)
//               : TextInputType.text,
//       inputFormatters:
//           isNumber && shouldFormat
//               ? [ThousandsSeparatorInputFormatter()] // ✅ تنسيق تلقائي
//               : null,
//       textAlign: TextAlign.right,
//     );
//   }

//   // ✅ حقل خاص لرقم الهوية (أرقام فقط، بدون فواصل)
//   Widget _buildIdNumberField(String label, IconData icon, int index) {
//     return TextField(
//       controller: controllers[index],
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(),
//         contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//       ),
//       keyboardType: TextInputType.number,
//       inputFormatters: [
//         FilteringTextInputFormatter.digitsOnly, // ✅ أرقام فقط
//         LengthLimitingTextInputFormatter(20), // ✅ حد أقصى 20 رقم
//       ],
//       textAlign: TextAlign.right,
//     );
//   }

//   Widget _buildDateField(String label, IconData icon, int index) {
//     return TextFormField(
//       controller: controllers[index],
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(),
//         contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//         suffixIcon: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
//               onPressed: () => _selectDate(context, index),
//             ),
//             IconButton(
//               icon: Icon(Icons.edit, color: Colors.blue.shade800),
//               onPressed: () => _showManualDateInputDialog(context, index),
//             ),
//           ],
//         ),
//       ),
//       readOnly: true,
//       textAlign: TextAlign.right,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(
//           'إدارة القروض',
//           style: TextStyle(fontSize: 30, color: Colors.white),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: IconThemeData(color: Colors.white),
//       ),
//       body: Stack(
//         children: [
//           Padding(
//             padding: EdgeInsets.all(16.0),
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     margin: EdgeInsets.only(bottom: 15),
//                     child: Padding(
//                       padding: EdgeInsets.all(12),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             'بيانات العميل والقرض',
//                             style: TextStyle(
//                               fontSize: 25,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue.shade800,
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           _buildTextField('اسم العميل', Icons.person, 0),
//                           SizedBox(height: 10),
//                           _buildTextField(
//                             'المبلغ',
//                             Icons.attach_money,
//                             1,
//                             isNumber: true,
//                           ),
//                           SizedBox(height: 10),
//                           _buildDateField('تاريخ القرض', Icons.date_range, 2),
//                           SizedBox(height: 10),
//                           _buildDateField(
//                             'تاريخ بداية السداد',
//                             Icons.calendar_today,
//                             3,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Padding(
//                       padding: EdgeInsets.all(12),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             'ملاحظات إضافية',
//                             style: TextStyle(
//                               fontSize: 25,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue.shade800,
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           // ✅ رقم الهوية قبل الملاحظات
//                           _buildIdNumberField('رقم الهوية', Icons.badge, 6),
//                           SizedBox(height: 10),
//                           TextField(
//                             controller: controllers[7],
//                             decoration: InputDecoration(
//                               labelText: 'الملاحظات',
//                               prefixIcon: Icon(Icons.note),
//                               border: OutlineInputBorder(),
//                               contentPadding: EdgeInsets.symmetric(
//                                 vertical: 12,
//                                 horizontal: 10,
//                               ),
//                             ),
//                             maxLines: 3,
//                             textAlign: TextAlign.right,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: isSaving ? null : saveLoanData,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor:
//                           isSaving
//                               ? const Color.fromARGB(255, 154, 118, 118)
//                               : Colors.blue.shade800,
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 40,
//                         vertical: 15,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: Text(
//                       isSaving ? 'جاري الحفظ...' : 'حفظ بيانات القرض',
//                       style: TextStyle(fontSize: 16),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           if (isSaving) Center(child: CircularProgressIndicator()),

//           if (showSuccessDialog)
//             Center(
//               child: Container(
//                 padding: EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(15),
//                   boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.check_circle, color: Colors.green, size: 50),
//                     SizedBox(height: 15),
//                     Text(
//                       'تم حفظ بيانات القرض بنجاح',
//                       style: TextStyle(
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

// // ===================================================================
// // ✅ TextInputFormatter لإضافة الفواصل العربية تلقائياً أثناء الكتابة
// // ===================================================================
// class ThousandsSeparatorInputFormatter extends TextInputFormatter {
//   final NumberFormat _formatter = NumberFormat('#,##0.##', 'ar');

//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     // لو المستخدم فضّى الحقل
//     if (newValue.text.isEmpty) {
//       return newValue.copyWith(text: '');
//     }

//     // ✅ إزالة كل الفواصل العربية والإنجليزية والمسافات
//     String cleanedText = newValue.text
//         .replaceAll(',', '')
//         .replaceAll('٬', '')
//         .replaceAll('،', '')
//         .replaceAll(' ', '');

//     // لو فيه نقطة عشرية، احتفظ بالجزء العشري (بحد أقصى رقمين)
//     if (cleanedText.contains('.')) {
//       final parts = cleanedText.split('.');
//       final intPart = double.tryParse(parts[0])?.toInt() ?? 0;
//       final formattedInt = _formatter.format(intPart);

//       String decimalPart = parts[1];
//       if (decimalPart.length > 2) {
//         decimalPart = decimalPart.substring(0, 2);
//       }

//       final finalText = '$formattedInt.$decimalPart';
//       return TextEditingValue(
//         text: finalText,
//         selection: TextSelection.collapsed(offset: finalText.length),
//       );
//     }

//     // رقم صحيح بدون عشرية
//     final number = double.tryParse(cleanedText);
//     if (number == null) {
//       return oldValue;
//     }

//     final formatted = _formatter.format(number.toInt());
//     return TextEditingValue(
//       text: formatted,
//       selection: TextSelection.collapsed(offset: formatted.length),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  _LoansScreenState createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  // ✅ 13 حقل (كان 8 + 5 حقول جديدة)
  final List<TextEditingController> controllers = List.generate(
    14,
    (index) => TextEditingController(),
  );

  bool isSaving = false;
  bool showSuccessDialog = false;

  final List<String> columnNames = [
    "اسم العميل", // 0
    "المبلغ", // 1
    "تاريخ القرض", // 2
    "تاريخ بداية السداد", // 3
    "المجموع", // 4
    "الباقى", // 5
    "رقم الهوية", // 6
    "الملاحظات", // 7
    "رقم الجوال", // 8 ✅ جديد
    "اسم الكفيل", // 9 ✅ جديد
    "رقم السجل", // 10 ✅ جديد
    "رقم جوال الكفيل", // 11 ✅ جديد
    "تاريخ السند", // 12 ✅ جديد
    "تاريخ انتهاء السند", // 13 ✅ جديد (للعرض فقط)
  ];

  // ✅ الحقول اللي هياخد عليها تنسيق الفواصل التلقائي
  final List<int> _formattedFields = [1, 4, 5];

  // ✅ الحقول للقراءة فقط
  final List<int> _readOnlyFields = [4, 5, 13];

  @override
  void initState() {
    super.initState();
    controllers[1].addListener(_updateCalculatedFields); // المبلغ
    controllers[12].addListener(_updateExpiryDate); // ✅ تاريخ السند
  }

  // ✅ دالة مساعدة لإزالة الفواصل قبل التحويل
  double _parseNum(String text) {
    if (text.isEmpty) return 0;
    final cleaned = text
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAll('،', '')
        .replaceAll(' ', '');
    return double.tryParse(cleaned) ?? 0;
  }

  // ✅ تنسيق الأرقام بفواصل عربية
  String _formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value.toDouble() : _parseNum(value.toString());
      return NumberFormat('#,##0.##', 'ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  void _updateCalculatedFields() {
    setState(() {
      if (controllers[1].text.isNotEmpty) {
        final amount = _parseNum(controllers[1].text);
        controllers[4].text = _formatNumber(amount);
        controllers[5].text = _formatNumber(amount);
      } else {
        controllers[4].text = '';
        controllers[5].text = '';
      }
    });
  }

  // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
  void _updateExpiryDate() {
    final dateText = controllers[12].text;
    if (dateText.isEmpty) {
      controllers[13].text = '';
      return;
    }

    try {
      final startDate = DateTime.parse(dateText);
      final expiryDate = DateTime(
        startDate.year + 4,
        startDate.month,
        startDate.day,
      );
      setState(() {
        controllers[13].text = DateFormat('yyyy-MM-dd').format(expiryDate);
      });
    } catch (e) {
      controllers[13].text = '';
    }
  }

  void saveLoanData() async {
    // ✅ التحقق من الحقول المطلوبة فقط (تخطي الملاحظات والحقول المحسوبة)
    final requiredFields = [0, 1, 2, 3, 6, 8, 9, 10, 11];

    bool hasEmptyFields = false;
    String emptyFields = '';

    for (int i in requiredFields) {
      if (controllers[i].text.isEmpty) {
        hasEmptyFields = true;
        emptyFields += '${columnNames[i]}\n';
      }
    }

    if (hasEmptyFields) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚠️ يرجى إكمال الحقول التالية:\n$emptyFields',
            style: TextStyle(fontSize: 16),
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (isSaving) return;

    setState(() => isSaving = true);

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    Map<String, dynamic> loanData = {
      "customer_name": controllers[0].text,
      "amount": _parseNum(controllers[1].text),
      "loan_date": controllers[2].text,
      "payment_start_date": controllers[3].text,
      "total": _parseNum(controllers[4].text),
      "remaining": _parseNum(controllers[5].text),
      "id_number": controllers[6].text,
      "notes": controllers[7].text,
      "search": controllers[6].text,
      // ✅ بيانات جديدة
      "phone_number": controllers[8].text,
      "guarantor_name": controllers[9].text,
      "guarantor_registry": controllers[10].text,
      "guarantor_phone": controllers[11].text,
      "bond_date": controllers[12].text,
      "bond_expiry_date": controllers[13].text,
      "timestamp": FieldValue.serverTimestamp(),
    };

    try {
      await firestore.collection("loans").add(loanData);
      setState(() => showSuccessDialog = true);

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
            showSuccessDialog = false;
            isSaving = false;
            for (var controller in controllers) {
              controller.clear();
            }
          });
        }
      });
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
      );
    }
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    if (_readOnlyFields.contains(index)) return;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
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
        );
      },
    );
    if (picked != null) {
      setState(() {
        controllers[index].text = DateFormat('yyyy-MM-dd').format(picked);
      });
      // ✅ لو الحقل هو تاريخ السند، حدّث تاريخ الانتهاء
      if (index == 12) {
        _updateExpiryDate();
      }
    }
  }

  int _convertArabicMonthToNumber(String month) {
    Map<String, int> arabicMonths = {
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
    int index,
  ) async {
    if (_readOnlyFields.contains(index)) return;

    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("أدخل التاريخ يدويًا", textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dayController,
                decoration: InputDecoration(
                  labelText: "اليوم (رقم)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              TextField(
                controller: monthController,
                decoration: InputDecoration(
                  labelText: "الشهر (اسم أو رقم)",
                  border: OutlineInputBorder(),
                  hintText: "مثال: ربيع الأول أو 3",
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              TextField(
                controller: yearController,
                decoration: InputDecoration(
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
                  child: Text("إلغاء", style: TextStyle(color: Colors.red)),
                ),
                TextButton(
                  onPressed: () {
                    final date = _parseManualDate(
                      dayController.text,
                      monthController.text,
                      yearController.text,
                    );

                    if (date != null) {
                      setState(() {
                        controllers[index].text = DateFormat(
                          'yyyy-MM-dd',
                        ).format(date);
                      });
                      // ✅ لو الحقل هو تاريخ السند، حدّث تاريخ الانتهاء
                      if (index == 12) {
                        _updateExpiryDate();
                      }
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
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
        );
      },
    );
  }

  DateTime? _parseManualDate(String day, String month, String year) {
    try {
      int dayInt = int.tryParse(day) ?? 0;
      int monthInt = int.tryParse(month) ?? _convertArabicMonthToNumber(month);
      int yearInt = int.tryParse(year) ?? 0;

      if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
        return DateTime(yearInt, monthInt, dayInt);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ✅ بناء الحقول النصية
  Widget _buildTextField(
    String label,
    IconData icon,
    int index, {
    bool isNumber = false,
  }) {
    final shouldFormat = _formattedFields.contains(index);
    final isReadOnly = _readOnlyFields.contains(index);

    return TextField(
      controller: controllers[index],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        filled: isReadOnly,
        fillColor: isReadOnly ? Colors.grey[200] : null,
      ),
      readOnly: isReadOnly,
      style:
          isReadOnly
              ? TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
              : null,
      keyboardType:
          isNumber
              ? TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
      inputFormatters:
          isNumber && shouldFormat
              ? [ThousandsSeparatorInputFormatter()]
              : null,
      textAlign: TextAlign.right,
    );
  }

  // ✅ حقل خاص بالأرقام الصحيحة فقط (هوية، جوال، سجل)
  Widget _buildIdNumberField(
    String label,
    IconData icon,
    int index, {
    bool isPhone = false,
  }) {
    return TextField(
      controller: controllers[index],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      ),
      keyboardType: isPhone ? TextInputType.phone : TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), // ✅ أرقام فقط
        LengthLimitingTextInputFormatter(isPhone ? 15 : 20),
      ],
      textAlign: TextAlign.right,
    );
  }

  Widget _buildDateField(String label, IconData icon, int index) {
    final isReadOnly = _readOnlyFields.contains(index);

    return TextFormField(
      controller: controllers[index],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        filled: isReadOnly,
        fillColor: isReadOnly ? Colors.grey[200] : null,
        suffixIcon:
            !isReadOnly
                ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.calendar_today,
                        color: Colors.blue.shade800,
                      ),
                      onPressed: () => _selectDate(context, index),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue.shade800),
                      onPressed:
                          () => _showManualDateInputDialog(context, index),
                    ),
                  ],
                )
                : null,
      ),
      readOnly: true,
      style:
          isReadOnly
              ? TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
              : null,
      textAlign: TextAlign.right,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'إدارة القروض',
          style: TextStyle(fontSize: 30, color: Colors.white),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ✅ بطاقة بيانات العميل والقرض
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'بيانات العميل والقرض',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          SizedBox(height: 10),
                          _buildTextField('اسم العميل', Icons.person, 0),
                          SizedBox(height: 10),
                          // ✅ رقم الهوية تحت اسم العميل مباشرة
                          _buildIdNumberField('رقم الهوية', Icons.badge, 6),
                          SizedBox(height: 10),
                          // ✅ رقم الجوال تحت رقم الهوية
                          _buildIdNumberField(
                            'رقم الجوال',
                            Icons.phone,
                            8,
                            isPhone: true,
                          ),
                          SizedBox(height: 10),
                          _buildTextField(
                            'المبلغ',
                            Icons.attach_money,
                            1,
                            isNumber: true,
                          ),
                          SizedBox(height: 10),
                          _buildDateField('تاريخ القرض', Icons.date_range, 2),
                          SizedBox(height: 10),
                          _buildDateField(
                            'تاريخ بداية السداد',
                            Icons.calendar_today,
                            3,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ✅ بطاقة معلومات الكفيل (جديدة)
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'معلومات الكفيل',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          SizedBox(height: 10),
                          _buildTextField('اسم الكفيل', Icons.person, 9),
                          SizedBox(height: 10),
                          _buildIdNumberField('رقم السجل', Icons.badge, 10),
                          SizedBox(height: 10),
                          _buildIdNumberField(
                            'رقم جوال الكفيل',
                            Icons.phone,
                            11,
                            isPhone: true,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ✅ بطاقة الملاحظات + تاريخ السند
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'ملاحظات إضافية',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          SizedBox(height: 10),
                          TextField(
                            controller: controllers[7],
                            decoration: InputDecoration(
                              labelText: 'الملاحظات',
                              prefixIcon: Icon(Icons.note),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 10,
                              ),
                            ),
                            maxLines: 3,
                            textAlign: TextAlign.right,
                          ),
                          SizedBox(height: 10),
                          // ✅ تاريخ السند (أسفل الملاحظات)
                          _buildDateField('تاريخ السند', Icons.event, 12),
                          SizedBox(height: 10),
                          // ✅ تاريخ انتهاء السند (عرض فقط)
                          _buildTextField(
                            'تاريخ انتهاء السند (4 سنوات)',
                            Icons.event_available,
                            13,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: isSaving ? null : saveLoanData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isSaving
                              ? const Color.fromARGB(255, 154, 118, 118)
                              : Colors.blue.shade800,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      isSaving ? 'جاري الحفظ...' : 'حفظ بيانات القرض',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (isSaving) Center(child: CircularProgressIndicator()),

          if (showSuccessDialog)
            Center(
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 50),
                    SizedBox(height: 15),
                    Text(
                      'تم حفظ بيانات القرض بنجاح',
                      style: TextStyle(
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

// ===================================================================
// ✅ TextInputFormatter لإضافة الفواصل العربية تلقائياً أثناء الكتابة
// ===================================================================
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,##0.##', 'ar');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    String cleanedText = newValue.text
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAll('،', '')
        .replaceAll(' ', '');

    if (cleanedText.contains('.')) {
      final parts = cleanedText.split('.');
      final intPart = double.tryParse(parts[0])?.toInt() ?? 0;
      final formattedInt = _formatter.format(intPart);

      String decimalPart = parts[1];
      if (decimalPart.length > 2) {
        decimalPart = decimalPart.substring(0, 2);
      }

      final finalText = '$formattedInt.$decimalPart';
      return TextEditingValue(
        text: finalText,
        selection: TextSelection.collapsed(offset: finalText.length),
      );
    }

    final number = double.tryParse(cleanedText);
    if (number == null) {
      return oldValue;
    }

    final formatted = _formatter.format(number.toInt());
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
