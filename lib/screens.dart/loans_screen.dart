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
//     7,
//     (index) => TextEditingController(),
//   );

//   bool isSaving = false;
//   bool showSuccessDialog = false;

//   final List<String> columnNames = [
//     "اسم العميل", // الفهرس 0
//     "المبلغ", // الفهرس 1
//     "تاريخ القرض", // الفهرس 2
//     "تاريخ بداية السداد", // الفهرس 3
//     "المجموع", // الفهرس 4
//     "الباقى", // الفهرس 5
//     "الملاحظات", // الفهرس 6
//   ];

//   @override
//   void initState() {
//     super.initState();
//     // يمكنك إضافة مستمعين للحقول التي تحتاج لحسابات تلقائية
//     controllers[1].addListener(_updateCalculatedFields);
//   }

//   void _updateCalculatedFields() {
//     setState(() {
//       // يمكنك إضافة أي حسابات تلقائية هنا إذا لزم الأمر
//       // مثلاً إذا كان المجموع يساوي المبلغ في البداية
//       if (controllers[1].text.isNotEmpty) {
//         controllers[4].text = controllers[1].text;
//         controllers[5].text = controllers[1].text;
//       }
//     });
//   }

//   void saveLoanData() async {
//     if (isSaving) return;

//     setState(() => isSaving = true);

//     FirebaseFirestore firestore = FirebaseFirestore.instance;
//     Map<String, dynamic> loanData = {
//       "customer_name": controllers[0].text,
//       "amount": double.tryParse(controllers[1].text) ?? 0,
//       "loan_date": controllers[2].text,
//       "payment_start_date": controllers[3].text,
//       "total": double.tryParse(controllers[4].text) ?? 0,
//       "remaining": double.tryParse(controllers[5].text) ?? 0,
//       "notes": controllers[6].text,
//       "timestamp": FieldValue.serverTimestamp(),
//     };

//     try {
//       await firestore.collection("loans").add(loanData);

//       // عرض رسالة النجاح
//       setState(() => showSuccessDialog = true);

//       // إعادة تعيين الحقول بعد الحفظ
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
//     );
//     if (picked != null) {
//       setState(() {
//         controllers[index].text = DateFormat('yyyy-MM-dd').format(picked);
//       });
//     }
//   }

//   Widget _buildTextField(
//     String label,
//     IconData icon,
//     int index, {
//     bool isNumber = false,
//   }) {
//     return TextField(
//       controller: controllers[index],
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(),
//         contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//       ),
//       keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//       inputFormatters:
//           isNumber ? [FilteringTextInputFormatter.digitsOnly] : null,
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
//         suffixIcon: IconButton(
//           icon: Icon(Icons.calendar_today),
//           onPressed: () => _selectDate(context, index),
//         ),
//       ),
//       readOnly: true,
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
//                         crossAxisAlignment: CrossAxisAlignment.start,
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

//                   // Card(
//                   //   elevation: 3,
//                   //   shape: RoundedRectangleBorder(
//                   //     borderRadius: BorderRadius.circular(10),
//                   //   ),
//                   //   margin: EdgeInsets.only(bottom: 15),
//                   //   child: Padding(
//                   //     padding: EdgeInsets.all(12),
//                   //     child: Column(
//                   //       crossAxisAlignment: CrossAxisAlignment.start,
//                   //       children: [
//                   //         Text(
//                   //           'المبالغ المالية',
//                   //           style: TextStyle(
//                   //             fontSize: 25,
//                   //             fontWeight: FontWeight.bold,
//                   //             color: Colors.blue.shade800,
//                   //           ),
//                   //         ),
//                   //         SizedBox(height: 10),
//                   //         _buildTextField(
//                   //           'المجموع',
//                   //           Icons.calculate,
//                   //           4,
//                   //           isNumber: true,
//                   //         ),
//                   //         SizedBox(height: 10),
//                   //         _buildTextField(
//                   //           'الباقى',
//                   //           Icons.money_off,
//                   //           5,
//                   //           isNumber: true,
//                   //         ),
//                   //       ],
//                   //     ),
//                   //   ),
//                   // ),
//                   Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Padding(
//                       padding: EdgeInsets.all(12),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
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
//                           TextField(
//                             controller: controllers[6],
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
  final List<TextEditingController> controllers = List.generate(
    7,
    (index) => TextEditingController(),
  );

  bool isSaving = false;
  bool showSuccessDialog = false;

  final List<String> columnNames = [
    "اسم العميل", // الفهرس 0
    "المبلغ", // الفهرس 1
    "تاريخ القرض", // الفهرس 2
    "تاريخ بداية السداد", // الفهرس 3
    "المجموع", // الفهرس 4
    "الباقى", // الفهرس 5
    "الملاحظات", // الفهرس 6
  ];

  @override
  void initState() {
    super.initState();
    controllers[1].addListener(_updateCalculatedFields);
  }

  void _updateCalculatedFields() {
    setState(() {
      if (controllers[1].text.isNotEmpty) {
        controllers[4].text = controllers[1].text;
        controllers[5].text = controllers[1].text;
      }
    });
  }

  void saveLoanData() async {
    if (isSaving) return;

    setState(() => isSaving = true);

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    Map<String, dynamic> loanData = {
      "customer_name": controllers[0].text,
      "amount": double.tryParse(controllers[1].text) ?? 0,
      "loan_date": controllers[2].text,
      "payment_start_date": controllers[3].text,
      "total": double.tryParse(controllers[4].text) ?? 0,
      "remaining": double.tryParse(controllers[5].text) ?? 0,
      "notes": controllers[6].text,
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

  Widget _buildTextField(
    String label,
    IconData icon,
    int index, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: controllers[index],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters:
          isNumber ? [FilteringTextInputFormatter.digitsOnly] : null,
      textAlign: TextAlign.right,
    );
  }

  Widget _buildDateField(String label, IconData icon, int index) {
    return TextFormField(
      controller: controllers[index],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.calendar_today, color: Colors.blue.shade800),
              onPressed: () => _selectDate(context, index),
            ),
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue.shade800),
              onPressed: () => _showManualDateInputDialog(context, index),
            ),
          ],
        ),
      ),
      readOnly: true,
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
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                            controller: controllers[6],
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
