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
  final List<TextEditingController> controllers = List.generate(
    27, // تم زيادة العدد لإضافة خانة رقم الهوية
    (index) => TextEditingController(),
  );

  bool isSaving = false;
  bool showSuccessDialog = false;

  final List<String> columnNames = [
    "اسم العميل",
    "نوع السيارة",
    "الموديل",
    "المواصفات",
    "العدد",
    "سعر السيارة",
    "المبلغ الاجمالى",
    "المالك",
    "رقم الكمبيالة",
    "تاريخ الكمبيالة",
    "تاريخ الاستحقاق",
    "مبلغ الكمبيالة",
    "المقدم",
    "الخصم",
    "صافي الكمبيالة",
    "عدد الاشهر",
    "عدد الدفعات",
    "المدة بالسنوات",
    "إجمالي المدفوع",
    "إجمالي المتبقي",
    "إجمالي المستحق",
    "الربح الشهرى",
    "الربح السنوي",
    "النسبة المئوية",
    "اجمالى الربح",
    "الملاحظات",
    "رقم الهوية", // تمت إضافته هنا
  ];

  @override
  void initState() {
    super.initState();
    controllers[4].addListener(_updateCalculatedFields);
    controllers[5].addListener(_updateCalculatedFields);
    controllers[11].addListener(_updateCalculatedFields);
    controllers[12].addListener(_updateCalculatedFields);
    controllers[13].addListener(_updateCalculatedFields);
    controllers[15].addListener(_updateCalculatedFields);
    controllers[20].text = "0";
  }

  bool _isReadOnlyField(int index) {
    final readOnlyFields = [6, 14, 17, 18, 19, 20, 21, 22, 23, 24];
    return readOnlyFields.contains(index);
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
      "id_number": controllers[26].text, // حفظ رقم الهوية
      "search": controllers[26].text, // حفظ في حقل search للبحث
      "quantity": double.tryParse(controllers[4].text) ?? 0,
      "car_price": double.tryParse(controllers[5].text) ?? 0,
      "total_amount": double.tryParse(controllers[6].text) ?? 0,
      "promissory_note_amount": double.tryParse(controllers[11].text) ?? 0,
      "advance_payment": double.tryParse(controllers[12].text) ?? 0,
      "discount": double.tryParse(controllers[13].text) ?? 0,
      "net_promissory_note": double.tryParse(controllers[14].text) ?? 0,
      "duration_months": double.tryParse(controllers[15].text) ?? 0,
      "number_of_payments": double.tryParse(controllers[16].text) ?? 0,
      "duration_years": double.tryParse(controllers[17].text) ?? 0,
      "total_paid": double.tryParse(controllers[18].text) ?? 0,
      "total_remaining": double.tryParse(controllers[19].text) ?? 0,
      "total_due": double.tryParse(controllers[20].text) ?? 0,
      "monthly_profit": double.tryParse(controllers[21].text) ?? 0,
      "annual_profit": double.tryParse(controllers[22].text) ?? 0,
      "percentage": double.tryParse(controllers[23].text) ?? 0,
      "total_profit": double.tryParse(controllers[24].text) ?? 0,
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
      double quantity = double.tryParse(controllers[4].text) ?? 0;
      double price = double.tryParse(controllers[5].text) ?? 0;
      double totalAmount = quantity * price;
      controllers[6].text = totalAmount.toStringAsFixed(2);

      double billAmount = double.tryParse(controllers[11].text) ?? 0;
      double discount = double.tryParse(controllers[13].text) ?? 0;
      double netBill = billAmount - discount;
      controllers[14].text = netBill.toStringAsFixed(2);

      double months = double.tryParse(controllers[15].text) ?? 0;
      double years = months / 12;
      controllers[17].text = years.toStringAsFixed(2);

      double totalProfit = netBill - totalAmount;
      controllers[24].text = totalProfit.toStringAsFixed(2);

      double monthlyProfit = months > 0 ? totalProfit / months : 0;
      controllers[21].text = monthlyProfit.toStringAsFixed(2);

      double yearlyProfit = monthlyProfit * 12;
      controllers[22].text = yearlyProfit.toStringAsFixed(2);

      double percentage =
          totalAmount > 0 ? (yearlyProfit * 100) / totalAmount : 0;
      controllers[23].text = percentage.toStringAsFixed(2);

      double advance = double.tryParse(controllers[12].text) ?? 0;
      controllers[18].text = advance.toStringAsFixed(2);

      double totalPaid = double.tryParse(controllers[18].text) ?? 0;
      double totalRemaining = netBill - totalPaid;
      controllers[19].text = totalRemaining.toStringAsFixed(2);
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
    }
  }

  Widget _buildDateField(String label, IconData icon, int index) {
    if (_isReadOnlyField(index)) {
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
          labelText: '$label *',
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
      );
    }
  }

  Widget _buildTextField(String label, IconData icon, int index) {
    if (_isReadOnlyField(index)) {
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
          labelText: '$label *',
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        ),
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
                              index == 9 || index == 10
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
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              TextField(
                controller: monthController,
                decoration: InputDecoration(
                  labelText: "الشهر (اسم الشهر أو رقمه)",
                ),
              ),
              TextField(
                controller: yearController,
                decoration: InputDecoration(labelText: "العام (yyyy)"),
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
              child: Column(
                children: [
                  _buildTextField('اسم العميل', Icons.person, 0),
                  SizedBox(height: 20),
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
                  _buildSectionCard('الأرباح والملاحظات', [
                    21,
                    22,
                    23,
                    24,
                    25,
                    26,
                  ]), // تمت إضافة رقم الهوية هنا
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
    for (int i = 0; i < controllers.length; i++) {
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
      if (double.tryParse(controllers[i].text) == null) {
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
