import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/drawer_menu.dart';
import 'package:su_hesapey25/screens.dart/go_installment.dart';

class InstallmentsScreen extends StatefulWidget {
  const InstallmentsScreen({super.key});

  @override
  _InstallmentsScreenState createState() => _InstallmentsScreenState();
}

class _InstallmentsScreenState extends State<InstallmentsScreen> {
  final List<TextEditingController> _controllers = [];
  final List<Map<String, dynamic>> _cars = [];

  bool _isSaving = false;
  bool _showSuccessDialog = false;

  final List<String> _fieldLabels = [
    "اسم العميل",
    "رقم الكمبيالة",
    "تاريخ الكمبيالة",
    "تاريخ الاستحقاق",
    "مبلغ الكمبيالة",
    "المقدم",
    "الخصم",
    "صافي الكمبيالة",
    "القسط الشهرى",
    "المدة بالاشهر",
    "المدة بالسنوات",
    "إجمالي المدفوع",
    "إجمالي المتبقي",
    "إجمالي المستحق",
    "الربح الشهرى",
    "الربح السنوي",
    "النسبة المئوية",
    "اجمالى الربح",
    "الملاحظات",
    "رقم الهوية", // تم نقل رقم الهوية إلى النهاية
  ];

  @override
  void initState() {
    super.initState();
    // Initialize controllers for main fields
    for (int i = 0; i < _fieldLabels.length; i++) {
      _controllers.add(TextEditingController());
    }

    // Initialize first car
    _addNewCar();

    // Set up listeners for auto-calculation
    _controllers[4].addListener(_updateCalculations); // مبلغ الكمبيالة
    _controllers[5].addListener(_updateCalculations); // المقدم
    _controllers[6].addListener(_updateCalculations); // الخصم
    _controllers[8].addListener(_updateCalculations); // القسط الشهرى
  }

  void _addNewCar() {
    setState(() {
      _cars.add({
        'type': TextEditingController(),
        'model': TextEditingController(),
        'specs': TextEditingController(),
        'owner': TextEditingController(),
        'quantity': TextEditingController(text: '1'),
        'price': TextEditingController(),
        'total': TextEditingController(),
      });

      // Add listeners for car fields
      _cars.last['quantity']!.addListener(_updateCarTotal);
      _cars.last['price']!.addListener(_updateCarTotal);
    });
  }

  void _removeCar(int index) {
    if (_cars.length <= 1) return;

    setState(() {
      // Dispose controllers before removing
      _cars[index].values.forEach((controller) {
        if (controller is TextEditingController) {
          controller.dispose();
        }
      });
      _cars.removeAt(index);
    });
    _updateCalculations();
  }

  void _updateCarTotal() {
    setState(() {
      for (var car in _cars) {
        final quantity = int.tryParse(car['quantity']!.text) ?? 0;
        final price = double.tryParse(car['price']!.text) ?? 0;
        final total = quantity * price;
        // تقريب النتيجة إلى منزلتين عشريتين
        car['total']!.text = total.toStringAsFixed(2);
      }
    });
    _updateCalculations();
  }

  void _updateCalculations() {
    setState(() {
      // Calculate total cars amount
      double totalCarsAmount = _cars.fold(0, (sum, car) {
        return sum + (double.tryParse(car['total']!.text) ?? 0);
      });

      // Bill calculations
      double billAmount = double.tryParse(_controllers[4].text) ?? 0;
      double discount = double.tryParse(_controllers[6].text) ?? 0;
      double netBill = billAmount - discount;
      _controllers[7].text = netBill.toStringAsFixed(2);

      double advance = double.tryParse(_controllers[5].text) ?? 0;
      double installment = double.tryParse(_controllers[8].text) ?? 0;

      // Duration calculations
      double months = installment > 0 ? (netBill - advance) / installment : 0;
      _controllers[9].text = months.toString();
      _controllers[10].text = (months / 12).toStringAsFixed(2);

      // Profit calculations
      double totalProfit = netBill - totalCarsAmount;
      _controllers[17].text = totalProfit.toStringAsFixed(2);

      double monthlyProfit = months > 0 ? totalProfit / months : 0;
      _controllers[14].text = monthlyProfit.toStringAsFixed(2);

      double yearlyProfit = monthlyProfit * 12;
      _controllers[15].text = yearlyProfit.toStringAsFixed(2);

      double denominator = totalCarsAmount - advance;
      double percentage =
          denominator > 0 ? (yearlyProfit * 100) / denominator : 0;
      _controllers[16].text = percentage.toStringAsFixed(4);

      // Payment calculations
      _controllers[11].text = advance.toStringAsFixed(2);
      _controllers[12].text = (netBill - advance).toStringAsFixed(2);
      _controllers[13].text = "0";
    });
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    final readOnlyFields = [7, 9, 10, 11, 12, 13, 14, 15, 16, 17];
    if (readOnlyFields.contains(index)) return;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _controllers[index].text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Widget _buildDateField(int index) {
    final readOnlyFields = [7, 9, 10, 11, 12, 13, 14, 15, 16, 17];
    final isReadOnly = readOnlyFields.contains(index);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _controllers[index],
        decoration: InputDecoration(
          labelText: _fieldLabels[index],
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.date_range),
          suffixIcon:
              !isReadOnly
                  ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.calendar_today),
                        onPressed: () => _selectDate(context, index),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed:
                            () => _showManualDateInputDialog(context, index),
                      ),
                    ],
                  )
                  : null,
          filled: isReadOnly,
          fillColor: Colors.grey[200],
        ),
        readOnly: true,
        style:
            isReadOnly
                ? TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
                : null,
      ),
    );
  }

  Future<void> _showManualDateInputDialog(
    BuildContext context,
    int index,
  ) async {
    final readOnlyFields = [7, 9, 10, 11, 12, 13, 14, 15, 16, 17];
    if (readOnlyFields.contains(index)) return;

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
                    _controllers[index].text = DateFormat(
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

  Future<void> _saveData() async {
    if (_isSaving) return;

    if (!_validateFields()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      List<Map<String, dynamic>> carsData =
          _cars.map((car) {
            return {
              'type': car['type']!.text,
              'model': car['model']!.text,
              'specifications': car['specs']!.text,
              'owner': car['owner']!.text,
              'quantity': int.tryParse(car['quantity']!.text) ?? 0,
              'price': double.tryParse(car['price']!.text) ?? 0,
              'total': double.tryParse(car['total']!.text) ?? 0,
            };
          }).toList();

      double totalCarsAmount = _cars.fold(0, (sum, car) {
        return sum + (double.tryParse(car['total']!.text) ?? 0);
      });

      Map<String, dynamic> installmentData = {
        'customer_name': _controllers[0].text,
        'promissory_note_number': _controllers[1].text,
        'promissory_note_date': _controllers[2].text,
        'due_date': _controllers[3].text,
        'promissory_note_amount': double.tryParse(_controllers[4].text) ?? 0,
        'advance_payment': double.tryParse(_controllers[5].text) ?? 0,
        'discount': double.tryParse(_controllers[6].text) ?? 0,
        'net_promissory_note': double.tryParse(_controllers[7].text) ?? 0,
        'monthly_installment': double.tryParse(_controllers[8].text) ?? 0,
        'duration_months': double.tryParse(_controllers[9].text) ?? 0,
        'duration_years': double.tryParse(_controllers[10].text) ?? 0,
        'total_paid': double.tryParse(_controllers[11].text) ?? 0,
        'total_remaining': double.tryParse(_controllers[12].text) ?? 0,
        'total_due': double.tryParse(_controllers[13].text) ?? 0,
        'monthly_profit': double.tryParse(_controllers[14].text) ?? 0,
        'annual_profit': double.tryParse(_controllers[15].text) ?? 0,
        'percentage': double.tryParse(_controllers[16].text) ?? 0,
        'total_profit': double.tryParse(_controllers[17].text) ?? 0,
        'notes': _controllers[18].text,
        'id_number': _controllers[19].text, // رقم الهوية
        'search': _controllers[19].text, // سيتم استخدام رقم الهوية للبحث
        'cars': carsData,
        'total_cars_amount': totalCarsAmount,
        'timestamp': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection("installments")
          .add(installmentData);

      setState(() => _showSuccessDialog = true);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Go_installment()),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ حدث خطأ أثناء الحفظ: $e"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildField(int index, {bool isDate = false}) {
    final readOnlyFields = [7, 9, 10, 11, 12, 13, 14, 15, 16, 17];
    final isReadOnly = readOnlyFields.contains(index);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _controllers[index],
        decoration: InputDecoration(
          labelText: '${_fieldLabels[index]} *',
          border: OutlineInputBorder(),
          prefixIcon: Icon(isDate ? Icons.calendar_today : Icons.edit),
          suffixIcon:
              isDate && !isReadOnly
                  ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.calendar_today),
                        onPressed: () => _selectDate(context, index),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed:
                            () => _showManualDateInputDialog(context, index),
                      ),
                    ],
                  )
                  : null,
          filled: isReadOnly,
          fillColor: Colors.grey[200],
        ),
        readOnly: isReadOnly || (isDate && !isReadOnly),
        style:
            isReadOnly
                ? TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
                : null,
        keyboardType:
            [4, 5, 6, 8].contains(index)
                ? TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
        inputFormatters:
            [4, 5, 6, 8].contains(index)
                ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))]
                : null,
        onChanged: (value) {
          if ([4, 5, 6, 8].contains(index)) {
            _updateCalculations();
          }
        },
      ),
    );
  }

  Widget _buildCarCard(int index) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "السيارة ${index + 1}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                if (_cars.length > 1)
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeCar(index),
                    tooltip: 'حذف السيارة',
                  ),
              ],
            ),
            Divider(thickness: 1),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['type'],
              decoration: InputDecoration(
                labelText: "نوع السيارة *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['model'],
              decoration: InputDecoration(
                labelText: "الموديل *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['specs'],
              decoration: InputDecoration(
                labelText: "المواصفات *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['owner'],
              decoration: InputDecoration(
                labelText: "المالك *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['quantity'],
              decoration: InputDecoration(
                labelText: "العدد *",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              onChanged: (value) => _updateCarTotal(),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['price'],
              decoration: InputDecoration(
                labelText: "سعر السيارة *",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              textInputAction: TextInputAction.done,
              onChanged: (value) => _updateCarTotal(),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['total'],
              decoration: InputDecoration(
                labelText: "الإجمالي",
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              readOnly: true,
              style: TextStyle(fontWeight: FontWeight.bold),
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
          'إدارة الأقساط',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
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
          SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Customer Info
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          "معلومات العميل",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        _buildField(0), // اسم العميل
                      ],
                    ),
                  ),
                ),

                // Cars Section
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "تفاصيل السيارات",
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.add_circle, color: Colors.green),
                              onPressed: _addNewCar,
                            ),
                          ],
                        ),
                        ...List.generate(
                          _cars.length,
                          (index) => _buildCarCard(index),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "إجمالي السيارات: ${_cars.fold(0.0, (sum, car) => sum + (double.tryParse(car['total']!.text) ?? 0))}",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bill Details
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          "تفاصيل الكمبيالة",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        _buildField(1), // رقم الكمبيالة
                        _buildDateField(2), // تاريخ الكمبيالة
                        _buildDateField(3), // تاريخ الاستحقاق
                        _buildField(4), // مبلغ الكمبيالة
                        _buildField(5), // المقدم
                        _buildField(6), // الخصم
                        _buildField(7), // صافي الكمبيالة
                      ],
                    ),
                  ),
                ),

                // Payment Details
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          "تفاصيل الدفع",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        _buildField(8), // القسط الشهرى
                        _buildField(9), // المدة بالاشهر
                        _buildField(10), // المدة بالسنوات
                        _buildField(11), // إجمالي المدفوع
                        _buildField(12), // إجمالي المتبقي
                        _buildField(13), // إجمالي المستحق
                      ],
                    ),
                  ),
                ),

                // Profit and Notes
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          "الأرباح والملاحظات",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        _buildField(14), // الربح الشهرى
                        _buildField(15), // الربح السنوي
                        _buildField(16), // النسبة المئوية
                        _buildField(17), // اجمالى الربح
                        _buildField(18), // الملاحظات
                        _buildField(19), // رقم الهوية (تم نقله إلى النهاية)
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isSaving ? Colors.grey : Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _isSaving ? 'جاري الحفظ...' : 'حفظ البيانات',
                    style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),

          if (_isSaving) Center(child: CircularProgressIndicator()),

          if (_showSuccessDialog)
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
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'سيتم الانتقال الآن...',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var car in _cars) {
      car.values.forEach((controller) {
        if (controller is TextEditingController) {
          controller.dispose();
        }
      });
    }
    super.dispose();
  }

  bool _validateFields() {
    for (int i = 0; i < _controllers.length; i++) {
      if (_controllers[i].text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ يجب ملء حقل ${_fieldLabels[i]}"),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }
    }

    for (var car in _cars) {
      if (car['type']!.text.isEmpty ||
          car['model']!.text.isEmpty ||
          car['specs']!.text.isEmpty ||
          car['owner']!.text.isEmpty ||
          car['quantity']!.text.isEmpty ||
          car['price']!.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ يجب ملء جميع حقول السيارات"),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }

      if (int.tryParse(car['quantity']!.text) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ كمية السيارة يجب أن تكون رقماً صحيحاً"),
            duration: Duration(seconds: 2),
          ),
        );
        return false;
      }

      if (double.tryParse(car['price']!.text) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ سعر السيارة يجب أن يكون رقماً"),
            duration: Duration(seconds: 2),
          ),
        );
        return false;
      }
    }

    final numericFields = [4, 5, 6, 8];
    for (int i in numericFields) {
      if (double.tryParse(_controllers[i].text) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ حقل ${_fieldLabels[i]} يجب أن يحتوي على رقم"),
            duration: Duration(seconds: 2),
          ),
        );
        return false;
      }
    }

    return true;
  }
}
