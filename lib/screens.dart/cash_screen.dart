import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/drawer_menu.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:su_hesapey25/screens.dart/go_cash.dart';
import 'package:su_hesapey25/screens.dart/thousands_separator_input_formatter.dart';

class CashScreen extends StatefulWidget {
  CashScreen({super.key});

  @override
  _CashScreenState createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  final List<TextEditingController> controllers = List.generate(
    23,
    (index) => TextEditingController(),
  );

  final TextEditingController carNameController = TextEditingController();
  final TextEditingController modelController = TextEditingController();

  bool isSaving = false;
  bool showSuccessDialog = false;

  final List<String> columnNames = [
    "الموديل",
    "العدد",
    "المواصفات",
    "المالك",
    "معرض الشراء",
    "تاريخ الشراء",
    "قيمة الشراء",
    "مصروفات",
    "صافي الشراء",
    "المشترى",
    "معرض البيع",
    "تاريخ البيع",
    "قيمة البيع",
    "مصروفات",
    "صافي البيع",
    "الربح الشهري",
    "الربح السنوي",
    "الربح الكلى",
    "مدة البقاء باليوم",
    "مدة البقاء بالشهر",
    "مدة البقاء بالسنة",
    "النسبة المئوية",
    "ملاحظات",
  ];

  @override
  void initState() {
    super.initState();
    controllers[1].addListener(_calculateValues);
    controllers[6].addListener(_calculateValues);
    controllers[7].addListener(_calculateValues);
    controllers[12].addListener(_calculateValues);
    controllers[13].addListener(_calculateValues);
    controllers[5].addListener(_calculateStayDuration);
    controllers[11].addListener(_calculateStayDuration);
    controllers[8].addListener(_calculateTotalProfit);
    controllers[14].addListener(_calculateTotalProfit);
    controllers[17].addListener(_calculateAnnualAndMonthlyProfit);
    controllers[18].addListener(_calculateAnnualAndMonthlyProfit);
  }

  @override
  void dispose() {
    carNameController.dispose();
    modelController.dispose();
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _isReadOnlyField(int index) {
    final readOnlyFields = [8, 14, 15, 16, 17, 18, 19, 20, 21];
    return readOnlyFields.contains(index);
  }

  void _calculateValues() {
    setState(() {
      double count = parseFormattedNumber(controllers[1].text);
      double purchaseValue = parseFormattedNumber(controllers[6].text);
      double purchaseExpenses = parseFormattedNumber(controllers[7].text);
      double saleValue = parseFormattedNumber(controllers[12].text);
      double saleExpenses = parseFormattedNumber(controllers[13].text);

      double netPurchase = (purchaseValue * count) + purchaseExpenses;
      controllers[8].text = _formatMoney(netPurchase);

      double netSale = (saleValue * count) - saleExpenses;
      controllers[14].text = _formatMoney(netSale);
    });
  }

  void _calculateStayDuration() {
    setState(() {
      String purchaseDateStr = controllers[5].text;
      String saleDateStr = controllers[11].text;

      if (purchaseDateStr.isNotEmpty && saleDateStr.isNotEmpty) {
        try {
          DateTime purchaseDate = DateFormat(
            'yyyy-MM-dd',
          ).parse(purchaseDateStr);
          DateTime saleDate = DateFormat('yyyy-MM-dd').parse(saleDateStr);

          Duration difference = saleDate.difference(purchaseDate);
          controllers[18].text = difference.inDays.toString();
          _calculateStayDurationInMonthsAndYears(difference.inDays);
        } catch (e) {
          print("❌ حدث خطأ في تحويل التاريخ: $e");
        }
      } else {
        controllers[18].text = "";
      }
    });
  }

  void _calculateStayDurationInMonthsAndYears(int days) {
    double months = days / 30;
    double years = days / 365;
    controllers[19].text = months.toStringAsFixed(2);
    controllers[20].text = years.toStringAsFixed(2);
  }

  void _calculateTotalProfit() {
    setState(() {
      double netPurchase = parseFormattedNumber(controllers[8].text);
      double netSale = parseFormattedNumber(controllers[14].text);
      double totalProfit = netSale - netPurchase;
      controllers[17].text = _formatMoney(totalProfit);
      _calculateAnnualAndMonthlyProfit();
    });
  }

  void _calculateAnnualAndMonthlyProfit() {
    setState(() {
      double totalProfit = parseFormattedNumber(controllers[17].text);
      double stayDurationInDays = parseFormattedNumber(controllers[18].text);
      double netPurchase = parseFormattedNumber(controllers[8].text);

      // حساب النسبة المئوية بغض النظر عن مدة البقاء
      if (netPurchase > 0) {
        double percentage = (totalProfit / netPurchase) * 100;
        controllers[21].text = percentage.toStringAsFixed(2);
      } else {
        controllers[21].text = "";
      }

      // حساب الأرباح الشهرية والسنوية فقط إذا كانت مدة البقاء أكبر من صفر
      if (stayDurationInDays > 0) {
        double stayDurationInMonths = stayDurationInDays / 30;
        double stayDurationInYears = stayDurationInDays / 365;
        double annualProfit = totalProfit / stayDurationInYears;
        double monthlyProfit = totalProfit / stayDurationInMonths;

        if (stayDurationInYears < 1) {
          controllers[16].text = "-";
        } else {
          controllers[16].text = _formatMoney(annualProfit);
        }

        if (stayDurationInMonths < 1) {
          controllers[15].text = "-";
        } else {
          controllers[15].text = _formatMoney(monthlyProfit);
        }
      } else {
        controllers[16].text = "";
        controllers[15].text = "";
      }
    });
  }

  void saveCashData() async {
    if (isSaving) return;

    setState(() => isSaving = true);

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    Map<String, dynamic> cashData = {
      "car_name": carNameController.text,
      "model": modelController.text,
      "specifications": controllers[2].text,
      "owner": controllers[3].text,
      "showroom_purchase": controllers[4].text,
      "purchase_date": controllers[5].text,
      "sale_date": controllers[11].text,
      "showroom_sale": controllers[10].text,
      "buyer": controllers[9].text,
      "notes": controllers[22].text,
      "quantity": parseFormattedNumber(controllers[1].text),
      "purchase_value": parseFormattedNumber(controllers[6].text),
      "purchase_expenses": parseFormattedNumber(controllers[7].text),
      "net_purchase": parseFormattedNumber(controllers[8].text),
      "sale_value": parseFormattedNumber(controllers[12].text),
      "sale_expenses": parseFormattedNumber(controllers[13].text),
      "net_sale": parseFormattedNumber(controllers[14].text),
      "monthly_profit": parseFormattedNumber(controllers[15].text),
      "annual_profit": parseFormattedNumber(controllers[16].text),
      "total_profit": parseFormattedNumber(controllers[17].text),
      "stay_duration_days": parseFormattedNumber(controllers[18].text),
      "stay_duration_months": parseFormattedNumber(controllers[19].text),
      "stay_duration_years": parseFormattedNumber(controllers[20].text),
      "percentage": parseFormattedNumber(controllers[21].text),
      "timestamp": FieldValue.serverTimestamp(),
    };

    try {
      await firestore.collection("cash").add(cashData);
      setState(() => showSuccessDialog = true);

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Go_Cash()),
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
                  labelText: "الشهر (اسم الشهر أو رقم)",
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
                String day = dayController.text.padLeft(2, '0');
                String month = monthController.text.trim();
                String year = yearController.text;

                int monthNumber;
                if (int.tryParse(month) != null) {
                  monthNumber = int.parse(month);
                } else {
                  monthNumber = _convertArabicMonthToNumber(month);
                }

                if (monthNumber < 1 || monthNumber > 12) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("❌ الشهر غير صحيح!")));
                  return;
                }

                int dayNumber = int.tryParse(day) ?? 0;
                if (dayNumber < 1 || dayNumber > 31) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("❌ اليوم غير صحيح!")));
                  return;
                }

                int yearNumber = int.tryParse(year) ?? 0;
                if (yearNumber < 1400 || yearNumber > 1500) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("❌ العام غير صحيح!")));
                  return;
                }

                String formattedDate =
                    "$yearNumber-${monthNumber.toString().padLeft(2, '0')}-$day";

                setState(() {
                  controllers[index].text = formattedDate;
                });
                Navigator.pop(context);
              },
              child: Text("حفظ"),
            ),
          ],
        );
      },
    );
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
          fontFamily: 'Amiri',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      );
    } else {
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

  Widget _buildCustomTextField(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      ),
      style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
    );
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
          fontFamily: 'Amiri',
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
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        ),
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        inputFormatters:
            [6, 7, 12, 13].contains(index)
                ? [ThousandsSeparatorInputFormatter()]
                : const [],
        onChanged: (value) {
          if ([1, 6, 7, 12, 13].contains(index)) {
            _calculateValues();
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
                              index == 5 || index == 11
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'إدارة النقدي',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontWeight: FontWeight.bold,
            fontFamily: 'Amiri',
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
                  _buildCustomTextField(
                    'اسم السيارة',
                    Icons.car_rental,
                    carNameController,
                  ),
                  SizedBox(height: 20),
                  _buildCustomTextField(
                    'الموديل',
                    Icons.car_repair,
                    modelController,
                  ),
                  SizedBox(height: 20),
                  _buildSectionCard('تفاصيل السيارة', [1, 2]),
                  _buildSectionCard('تفاصيل الشراء', [3, 4, 5, 6, 7, 8]),
                  _buildSectionCard('تفاصيل البيع', [9, 10, 11, 12, 13, 14]),
                  _buildSectionCard('الأرباح', [15, 16, 17]),
                  _buildSectionCard('مدة البقاء', [18, 19, 20]),
                  _buildSectionCard('الملاحظات', [21, 22]),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: isSaving ? null : saveCashData,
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
                      style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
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
                        fontSize: 16,
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'سيتم الانتقال الآن...',
                      style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatMoney(double value) =>
      NumberFormat('#,##0.##', 'en_US').format(value);

  String formatNumber(dynamic value) {
    final numberFormat = NumberFormat('#,##0.##', 'en_US');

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
