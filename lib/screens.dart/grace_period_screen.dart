import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/drawer_menu.dart';
import 'package:su_hesapey25/screens.dart/go_grace.dart';

class GracePeriodScreen extends StatefulWidget {
  const GracePeriodScreen({super.key});

  @override
  _GracePeriodScreenState createState() => _GracePeriodScreenState();
}

class _GracePeriodScreenState extends State<GracePeriodScreen> {
  // بيانات المهلة وبيانات العميل والكفيل.
  final List<TextEditingController> controllers = List.generate(
    39,
    (index) => TextEditingController(),
  );

  bool isSaving = false;
  bool showSuccessDialog = false;

  final List<String> columnNames = [
    "اسم العميل", // 0
    "نوع السيارة", // 1
    "الموديل", // 2
    "المواصفات", // 3
    "العدد", // 4
    "سعر السيارة", // 5
    "المبلغ الاجمالى", // 6
    "المالك", // 7
    "رقم الكمبيالة", // 8
    "تاريخ الكمبيالة", // 9
    "تاريخ الاستحقاق", // 10
    "مبلغ الكمبيالة", // 11
    "المقدم", // 12
    "الخصم", // 13
    "صافي الكمبيالة", // 14
    "عدد الاشهر", // 15
    "عدد الدفعات", // 16
    "المدة بالسنوات", // 17
    "إجمالي المدفوع", // 18
    "إجمالي المتبقي", // 19
    "إجمالي المستحق", // 20
    "الربح الشهرى", // 21
    "الربح السنوي", // 22
    "النسبة المئوية", // 23
    "اجمالى الربح", // 24
    "الملاحظات", // 25
    "رقم الهوية", // 26
    "رقم الجوال", // 27 ✅ جديد
    "اسم الكفيل", // 28 ✅ جديد
    "رقم السجل", // 29 ✅ جديد
    "رقم جوال الكفيل", // 30 ✅ جديد
    "تاريخ السند", // 31 ✅ جديد
    "تاريخ انتهاء السند", // 32
    "شيك", // 33
    "رهن", // 34
    "تاريخ السند (الكفيل)", // 35
    "تاريخ انتهاء السند (الكفيل)", // 36
    "شيك", // 37
    "رهن", // 38
  ];

  // ✅ الحقول اللي هياخد عليها تنسيق الفواصل التلقائي
  final List<int> _formattedFields = [
    5,
    6,
    11,
    12,
    13,
    14,
    18,
    19,
    20,
    21,
    22,
    24,
  ];
  final List<int> _optionalFields = [33, 34, 35, 37, 38];

  @override
  void initState() {
    super.initState();
    controllers[4].addListener(_updateCalculatedFields); // العدد
    controllers[5].addListener(_updateCalculatedFields); // سعر السيارة
    controllers[11].addListener(_updateCalculatedFields); // مبلغ الكمبيالة
    controllers[12].addListener(_updateCalculatedFields); // المقدم
    controllers[13].addListener(_updateCalculatedFields); // الخصم
    controllers[15].addListener(_updateCalculatedFields); // عدد الأشهر
    controllers[31].addListener(() => _updateExpiryDate(31, 32));
    controllers[35].addListener(() => _updateExpiryDate(35, 36));
    controllers[20].text = "0";
  }

  bool _isReadOnlyField(int index) {
    // تواريخ انتهاء السند والقيم المحسوبة للقراءة فقط.
    final readOnlyFields = [6, 14, 17, 18, 19, 20, 21, 22, 23, 24, 32, 36];
    return readOnlyFields.contains(index);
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

  // ✅ تنسيق الأرقام بفواصل عربية بأقصى رقمين عشريين
  String _formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value.toDouble() : _parseNum(value.toString());
      return NumberFormat('#,##0.##', 'ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  // ✅ تعيين قيمة منسقة في controller معين
  void _setFormattedValue(int index, double value) {
    if (value == 0) {
      controllers[index].text = '0';
    } else {
      controllers[index].text = _formatNumber(value);
    }
  }

  // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
  void _updateExpiryDate(int bondDateIndex, int expiryDateIndex) {
    final dateText = controllers[bondDateIndex].text;
    if (dateText.isEmpty) {
      controllers[expiryDateIndex].text = '';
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
        controllers[expiryDateIndex].text = DateFormat(
          'yyyy-MM-dd',
        ).format(expiryDate);
      });
    } catch (e) {
      controllers[expiryDateIndex].text = '';
    }
  }

  void saveGracePeriodData() async {
    if (isSaving) return;

    if (!_validateFields()) {
      return;
    }

    setState(() => isSaving = true);

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    Map<String, dynamic> gracePeriodData = {
      "customer_name": controllers[0].text,
      "car_type": controllers[1].text,
      "model": controllers[2].text,
      "specifications": controllers[3].text,
      "owner": controllers[7].text,
      "promissory_note_number": controllers[8].text,
      "promissory_note_date": controllers[9].text,
      "due_date": controllers[10].text,
      "notes": controllers[25].text,
      "id_number": controllers[26].text,
      "search": controllers[26].text,
      // ✅ بيانات جديدة
      "phone_number": controllers[27].text,
      "guarantor_name": controllers[28].text,
      "guarantor_registry": controllers[29].text,
      "guarantor_phone": controllers[30].text,
      "bond_date": controllers[31].text,
      "bond_expiry_date": controllers[32].text,
      "customer_check": controllers[33].text,
      "customer_mortgage": controllers[34].text,
      "guarantor_bond_date": controllers[35].text,
      "guarantor_bond_expiry_date": controllers[36].text,
      "guarantor_check": controllers[37].text,
      "guarantor_mortgage": controllers[38].text,
      // القيم الرقمية
      "quantity": _parseNum(controllers[4].text),
      "car_price": _parseNum(controllers[5].text),
      "total_amount": _parseNum(controllers[6].text),
      "promissory_note_amount": _parseNum(controllers[11].text),
      "advance_payment": _parseNum(controllers[12].text),
      "discount": _parseNum(controllers[13].text),
      "net_promissory_note": _parseNum(controllers[14].text),
      "duration_months": _parseNum(controllers[15].text),
      "number_of_payments": _parseNum(controllers[16].text),
      "duration_years": _parseNum(controllers[17].text),
      "total_paid": _parseNum(controllers[18].text),
      "total_remaining": _parseNum(controllers[19].text),
      "total_due": _parseNum(controllers[20].text),
      "monthly_profit": _parseNum(controllers[21].text),
      "annual_profit": _parseNum(controllers[22].text),
      "percentage": _parseNum(controllers[23].text),
      "total_profit": _parseNum(controllers[24].text),
      "timestamp": FieldValue.serverTimestamp(),
    };

    try {
      await firestore.collection("grace_periods").add(gracePeriodData);

      setState(() => showSuccessDialog = true);

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Go_grace()),
          );
        }
      });
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ حدث خطأ أثناء حفظ البيانات: $e")),
      );
    }
  }

  void _updateCalculatedFields() {
    setState(() {
      double quantity = _parseNum(controllers[4].text);
      double price = _parseNum(controllers[5].text);
      double totalAmount = quantity * price;

      double billAmount = _parseNum(controllers[11].text);
      double discount = _parseNum(controllers[13].text);
      double netBill = billAmount - discount;

      double months = _parseNum(controllers[15].text);
      double years = months / 12;

      double totalProfit = netBill - totalAmount;
      double monthlyProfit = months > 0 ? totalProfit / months : 0;
      double yearlyProfit = monthlyProfit * 12;
      double percentage =
          totalAmount > 0 ? (yearlyProfit * 100) / totalAmount : 0;

      double advance = _parseNum(controllers[12].text);
      double totalPaid = advance;
      double totalRemaining = netBill - totalPaid;

      _setFormattedValue(6, totalAmount);
      _setFormattedValue(14, netBill);
      controllers[17].text = years.toStringAsFixed(2);
      _setFormattedValue(24, totalProfit);
      _setFormattedValue(21, monthlyProfit);
      _setFormattedValue(22, yearlyProfit);
      controllers[23].text = percentage.toStringAsFixed(2);
      _setFormattedValue(18, totalPaid);
      _setFormattedValue(19, totalRemaining);
    });
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    if (_isReadOnlyField(index)) return;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        controllers[index].text = DateFormat('yyyy-MM-dd').format(picked);
      });
      // ✅ لو الحقل هو تاريخ السند، حدّث تاريخ الانتهاء
      if (index == 31 || index == 35) {
        _updateExpiryDate(index, index + 1);
      }
    }
  }

  Widget _buildDateField(String label, IconData icon, int index) {
    final isReadOnly = _isReadOnlyField(index);
    final fieldLabel =
        _optionalFields.contains(index) ? label : '$label *';

    if (isReadOnly) {
      return TextFormField(
        controller: controllers[index],
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          filled: true,
          fillColor: Colors.grey[200],
        ),
        readOnly: true,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      );
    } else {
      return TextFormField(
        style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
        controller: controllers[index],
        decoration: InputDecoration(
          labelText: fieldLabel,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.calendar_today),
                onPressed: () => _selectDate(context, index),
              ),
              IconButton(
                icon: Icon(Icons.edit),
                onPressed: () => _showManualDateInputDialog(context, index),
              ),
            ],
          ),
        ),
        readOnly: true,
        textAlign: TextAlign.right,
      );
    }
  }

  Widget _buildTextField(String label, IconData icon, int index) {
    final isReadOnly = _isReadOnlyField(index);
    final isNumeric = [4, 5, 11, 12, 13, 15, 16].contains(index);
    final shouldFormat = _formattedFields.contains(index);

    // ✅ حقول الأرقام الصحيحة فقط (هوية، جوال، سجل، جوال كفيل)
    final isPhoneField = [26, 27, 29, 30].contains(index);

    if (isReadOnly) {
      return TextFormField(
        controller: controllers[index],
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          filled: true,
          fillColor: Colors.grey[200],
        ),
        readOnly: true,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      );
    } else {
      return TextField(
        style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
        controller: controllers[index],
        decoration: InputDecoration(
          labelText:
              _optionalFields.contains(index) ? label : '$label *',
          prefixIcon: Icon(
            isPhoneField
                ? (index == 27 || index == 30 ? Icons.phone : Icons.badge)
                : icon,
          ),
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        ),
        keyboardType:
            isNumeric
                ? TextInputType.numberWithOptions(decimal: true)
                : isPhoneField
                ? TextInputType.phone
                : TextInputType.text,
        inputFormatters:
            isPhoneField
                ? [
                  // ✅ أرقام إنجليزية فقط
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                ]
                : (isNumeric && shouldFormat)
                ? [ThousandsSeparatorInputFormatter()]
                : (isNumeric
                    ? [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ]
                    : null),
        textAlign: TextAlign.right,
        onChanged: (value) {
          if ([4, 5, 11, 12, 13, 15].contains(index)) {
            _updateCalculatedFields();
          }
        },
      );
    }
  }

  Widget _buildSectionCard(String title, List<int> fieldIndexes) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            SizedBox(height: 10),
            Column(
              children:
                  fieldIndexes
                      .map(
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child:
                              // ✅ الحقول اللي هي تاريخ (9, 10, 31, 32)
                              (index == 9 ||
                                      index == 10 ||
                                      index == 31 ||
                                      index == 32 ||
                                      index == 35 ||
                                      index == 36)
                                  ? _buildDateField(
                                    columnNames[index],
                                    Icons.date_range,
                                    index,
                                  )
                                  : _buildTextField(
                                    columnNames[index],
                                    Icons.edit,
                                    index,
                                  ),
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showManualDateInputDialog(
    BuildContext context,
    int index,
  ) async {
    if (_isReadOnlyField(index)) return;

    TextEditingController dayController = TextEditingController();
    TextEditingController monthController = TextEditingController();
    TextEditingController yearController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("أدخل التاريخ يدويًا"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dayController,
                decoration: InputDecoration(labelText: "اليوم (dd)"),
                textAlign: TextAlign.right,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              TextField(
                controller: monthController,
                decoration: InputDecoration(
                  labelText: "الشهر (اسم الشهر أو رقمه)",
                ),
                textAlign: TextAlign.right,
              ),
              TextField(
                controller: yearController,
                decoration: InputDecoration(labelText: "العام (yyyy)"),
                textAlign: TextAlign.right,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("إلغاء"),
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
                  // ✅ حدّث تاريخ انتهاء سند العميل أو الكفيل.
                  if (index == 31 || index == 35) {
                    _updateExpiryDate(index, index + 1);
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
              child: Text("حفظ"),
            ),
          ],
        );
      },
    );
  }

  DateTime? _parseManualDate(String day, String month, String year) {
    try {
      int dayInt = int.tryParse(day) ?? 0;
      int yearInt = int.tryParse(year) ?? 0;
      int monthInt = int.tryParse(month) ?? 0;

      if (monthInt == 0) {
        monthInt = _convertArabicMonthToNumber(month);
      }

      if (dayInt > 0 && monthInt > 0 && yearInt > 0) {
        return DateTime(yearInt, monthInt, dayInt);
      }
      return null;
    } catch (e) {
      return null;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'المهلة',
          style: TextStyle(
            color: Colors.yellow,
            fontFamily: 'Amiri',
            fontSize: 30,
          ),
        ),
        backgroundColor: Color(0xFF1E3A8A),
        iconTheme: IconThemeData(color: Colors.white),
        leading: BackButton(color: Colors.white),
      ),
      drawer: DrawerMenu(),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  children: [
                    // ✅ بطاقة معلومات العميل (اسم + هوية + جوال)
                    _buildSectionCard('معلومات العميل', [
                      0,
                      26,
                      27,
                      31,
                      32,
                      33,
                      34,
                    ]),

                    // ✅ بطاقة معلومات الكفيل
                    _buildSectionCard('معلومات الكفيل', [
                      28,
                      29,
                      30,
                      35,
                      36,
                      37,
                      38,
                    ]),

                    _buildSectionCard('تفاصيل السيارة', [1, 2, 3, 4, 5, 6, 7]),
                    _buildSectionCard('تفاصيل الكمبيالة', [
                      8,
                      9,
                      10,
                      11,
                      12,
                      13,
                      14,
                    ]),
                    _buildSectionCard('مدة الدفع', [15, 16, 17]),
                    _buildSectionCard('التفاصيل المالية', [18, 19, 20]),

                    // ✅ الأرباح والملاحظات
                    _buildSectionCard('الأرباح والملاحظات', [
                      21,
                      22,
                      23,
                      24,
                      25,
                    ]),

                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: isSaving ? null : saveGracePeriodData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSaving ? Colors.grey : Color(0xFF1E3A8A),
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
                        isSaving ? 'جاري الحفظ...' : 'حفظ البيانات',
                        style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
                      ),
                    ),
                  ],
                ),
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
                      'تم الحفظ بنجاح ☺',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'سيتم الانتقال الآن...',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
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

  bool _validateFields() {
    // ✅ الحقول المطلوبة يدوياً فقط (تخطي الحقول المحسوبة تلقائياً)
    final requiredFields = [
      0,
      1,
      2,
      3,
      4,
      5,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      15,
      16,
      25,
      26,
      27,
      28,
      29,
      30,
      31,
    ];

    for (int i in requiredFields) {
      if (controllers[i].text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ يجب ملء حقل ${columnNames[i]}"),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }
    }

    final numericFields = [4, 5, 11, 12, 13, 15];
    for (int i in numericFields) {
      final cleanedText = controllers[i].text
          .replaceAll(',', '')
          .replaceAll('٬', '')
          .replaceAll('،', '');
      if (double.tryParse(cleanedText) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ حقل ${columnNames[i]} يجب أن يحتوي على رقم صحيح"),
            duration: Duration(seconds: 2),
          ),
        );
        return false;
      }
    }

    return true;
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
