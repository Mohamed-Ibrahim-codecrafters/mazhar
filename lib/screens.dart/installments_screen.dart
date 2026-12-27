import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/drawer_menu.dart';
import 'package:su_hesapey25/screens.dart/go_installment.dart';
import 'package:su_hesapey25/screens.dart/installment_periods.dart';
import 'package:su_hesapey25/screens.dart/payment_decimal_input.dart';

class _PaymentPeriod {
  final months = TextEditingController();
  final amount = TextEditingController();

  void dispose() {
    months.dispose();
    amount.dispose();
  }
}

class InstallmentsScreen extends StatefulWidget {
  const InstallmentsScreen({super.key});

  @override
  _InstallmentsScreenState createState() => _InstallmentsScreenState();
}

class _InstallmentsScreenState extends State<InstallmentsScreen> {
  bool _usePeriods = false;
  final List<_PaymentPeriod> _periods = [_PaymentPeriod()];

  int get _periodMonths => _periods.fold(0, (sum, p) => sum + (int.tryParse(p.months.text) ?? 0));
  int get _periodTotalHalalas => _periods.fold(0, (sum, p) =>
      sum + (int.tryParse(p.months.text) ?? 0) * installmentHalalas(_parseNum(p.amount.text)));
  int get _remainingHalalas => installmentHalalas(_parseNum(_controllers[7].text) - _parseNum(_controllers[5].text)) - _periodTotalHalalas;

  List<Map<String, dynamic>> get _periodData => _periods.map((p) => <String, dynamic>{
    'months': int.tryParse(p.months.text) ?? 0,
    'amount': _parseNum(p.amount.text),
  }).toList();

  final List<TextEditingController> _controllers = [];
  final List<Map<String, dynamic>> _cars = [];

  bool _isSaving = false;
  bool _showSuccessDialog = false;

  final List<String> _fieldLabels = [
    "اسم العميل", // 0
    "رقم الكمبيالة", // 1
    "تاريخ الكمبيالة", // 2
    "تاريخ الاستحقاق", // 3
    "مبلغ الكمبيالة", // 4
    "المقدم", // 5
    "الخصم", // 6
    "صافي الكمبيالة", // 7
    "القسط الشهرى", // 8
    "المدة بالاشهر", // 9
    "المدة بالسنوات", // 10
    "إجمالي المدفوع", // 11
    "إجمالي المتبقي", // 12
    "إجمالي المستحق", // 13
    "الربح الشهرى", // 14
    "الربح السنوي", // 15
    "النسبة المئوية", // 16
    "اجمالى الربح", // 17
    "الملاحظات", // 18
    "رقم الهوية", // 19
    "رقم الجوال", // 20
    "اسم الكفيل", // 21
    "رقم السجل", // 22
    "رقم جوال الكفيل", // 23
    "تاريخ السند", // 24
    "تاريخ انتهاء السند", // 25
    "شيك", // 26
    "رهن", // 27
    "تاريخ السند (الكفيل)", // 28
    "تاريخ انتهاء السند (الكفيل)", // 29
    "شيك", // 30
    "رهن", // 31
  ];

  // ✅ الحقول اللي هياخد عليها تنسيق الفواصل التلقائي
  final List<int> _formattedFields = [4, 5, 6, 7, 8, 11, 12, 13, 14, 15, 17];

  // ✅ الحقول للقراءة فقط (بيتم حسابها تلقائياً) + حقل انتهاء السند
  final List<int> _readOnlyFields = [
    7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 25, 29,
  ];
  final List<int> _optionalFields = [26, 27, 30, 31];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _fieldLabels.length; i++) {
      _controllers.add(TextEditingController());
    }

    _addNewCar();

    // Set up listeners for auto-calculation
    _controllers[4].addListener(_updateCalculations); // مبلغ الكمبيالة
    _controllers[5].addListener(_updateCalculations); // المقدم
    _controllers[6].addListener(_updateCalculations); // الخصم
    _controllers[8].addListener(_updateCalculations); // القسط الشهرى
    _controllers[24].addListener(() => _updateExpiryDate(24, 25));
    _controllers[28].addListener(() => _updateExpiryDate(28, 29));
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

      _cars.last['quantity']!.addListener(_updateCarTotal);
      _cars.last['price']!.addListener(_updateCarTotal);
    });
  }

  void _removeCar(int index) {
    if (_cars.length <= 1) return;

    setState(() {
      _cars[index].values.forEach((controller) {
        if (controller is TextEditingController) {
          controller.dispose();
        }
      });
      _cars.removeAt(index);
    });
    _updateCalculations();
  }

  // ✅ دالة مساعدة لإزالة الفواصل قبل التحويل
  double _parseNum(String text) {
    if (text.isEmpty) return 0;
    final cleaned = text
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAll('،', '')
        .replaceAll('٫', '.')
        .replaceAllMapped(RegExp(r'[٠-٩]'), (m) => (m[0]!.codeUnitAt(0) - 0x660).toString());
    return double.tryParse(cleaned) ?? 0;
  }

  // ✅ تنسيق الأرقام بفواصل عربية
  String _formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value.toDouble() : _parseNum(value.toString());
      final formatted = NumberFormat('#,##0.##', 'ar').format(number);
      return formatted;
    } catch (e) {
      return '0';
    }
  }

  // ✅ دالة مساعدة لتعيين قيمة في controller بتنسيق الفواصل
  void _setFormattedValue(int index, double value) {
    if (value == 0) {
      _controllers[index].text = '0';
    } else {
      _controllers[index].text = _formatNumber(value);
    }
  }

  void _updateCarTotal() {
    setState(() {
      for (var car in _cars) {
        final quantity = int.tryParse(car['quantity']!.text) ?? 0;
        final price = _parseNum(car['price']!.text);
        final total = quantity * price;
        car['total']!.text = total == 0 ? '0' : _formatNumber(total);
      }
    });
    _updateCalculations();
  }

  // ✅ دالة حساب تاريخ انتهاء السند (4 سنوات كاملة من تاريخ السند)
  void _updateExpiryDate(int bondDateIndex, int expiryDateIndex) {
    final dateText = _controllers[bondDateIndex].text;
    if (dateText.isEmpty) {
      _controllers[expiryDateIndex].text = '';
      return;
    }

    try {
      final startDate = DateTime.parse(dateText);
      // إضافة 4 سنوات كاملة
      final expiryDate = DateTime(
        startDate.year + 4,
        startDate.month,
        startDate.day,
      );
      setState(() {
        _controllers[expiryDateIndex].text = DateFormat(
          'yyyy-MM-dd',
        ).format(expiryDate);
      });
    } catch (e) {
      _controllers[expiryDateIndex].text = '';
    }
  }

  void _updateCalculations() {
    setState(() {
      // Calculate total cars amount
      double totalCarsAmount = _cars.fold(0, (sum, car) {
        return sum + _parseNum(car['total']!.text);
      });

      // Bill calculations
      double billAmount = _parseNum(_controllers[4].text);
      double discount = _parseNum(_controllers[6].text);
      double netBill = billAmount - discount;

      double advance = _parseNum(_controllers[5].text);
      double installment = _parseNum(_controllers[8].text);

      // Duration calculations
      double months = _usePeriods ? _periodMonths.toDouble() : (installment > 0 ? (netBill - advance) / installment : 0);
      _controllers[9].text = months.toString();
      _controllers[10].text = (months / 12).toStringAsFixed(2);

      // Profit calculations
      double totalProfit = netBill - totalCarsAmount;

      double monthlyProfit = months > 0 ? totalProfit / months : 0;

      double yearlyProfit = monthlyProfit * 12;

      double denominator = totalCarsAmount - advance;
      double percentage =
          denominator > 0 ? (yearlyProfit * 100) / denominator : 0;
      _controllers[16].text = percentage.toStringAsFixed(4);

      // ✅ تعيين القيم المنسقة
      _setFormattedValue(7, netBill);
      _setFormattedValue(11, advance);
      _setFormattedValue(12, netBill - advance);
      _controllers[13].text = '0';
      _setFormattedValue(14, monthlyProfit);
      _setFormattedValue(15, yearlyProfit);
      _setFormattedValue(17, totalProfit);
    });
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    if (_readOnlyFields.contains(index)) return;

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
      // ✅ لو الحقل هو تاريخ السند، حدّث تاريخ الانتهاء
      if (index == 24 || index == 28) {
        _updateExpiryDate(index, index + 1);
      }
    }
  }

  Widget _buildDateField(int index) {
    final isReadOnly = _readOnlyFields.contains(index);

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
        textAlign: TextAlign.right,
      ),
    );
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
                    _controllers[index].text = DateFormat(
                      'yyyy-MM-dd',
                    ).format(date);
                  });
                  // ✅ لو الحقل هو تاريخ السند، حدّث تاريخ الانتهاء
                  if (index == 24 || index == 28) {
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
              'price': _parseNum(car['price']!.text),
              'total': _parseNum(car['total']!.text),
            };
          }).toList();

      double totalCarsAmount = _cars.fold(0, (sum, car) {
        return sum + _parseNum(car['total']!.text);
      });

      Map<String, dynamic> installmentData = {
        'customer_name': _controllers[0].text,
        'promissory_note_number': _controllers[1].text,
        'promissory_note_date': _controllers[2].text,
        'due_date': _controllers[3].text,
        'promissory_note_amount': _parseNum(_controllers[4].text),
        'advance_payment': _parseNum(_controllers[5].text),
        'discount': _parseNum(_controllers[6].text),
        'net_promissory_note': _parseNum(_controllers[7].text),
        'monthly_installment': _usePeriods ? 0 : _parseNum(_controllers[8].text),
        'payment_system': _usePeriods ? 'periods' : 'regular',
        if (_usePeriods) 'payment_periods': _periodData,
        if (_usePeriods) 'profit_ratio': _parseNum(_controllers[7].text) == 0
            ? 0.0
            : _parseNum(_controllers[17].text) / _parseNum(_controllers[7].text),
        'duration_months': _parseNum(_controllers[9].text),
        'duration_years': _parseNum(_controllers[10].text),
        'total_paid': _parseNum(_controllers[11].text),
        'total_remaining': _parseNum(_controllers[12].text),
        'total_due': _parseNum(_controllers[13].text),
        'monthly_profit': _parseNum(_controllers[14].text),
        'annual_profit': _parseNum(_controllers[15].text),
        'percentage': _parseNum(_controllers[16].text),
        'total_profit': _parseNum(_controllers[17].text),
        'notes': _controllers[18].text,
        'id_number': _controllers[19].text,
        'search': _controllers[19].text,
        // ✅ بيانات جديدة
        'phone_number': _controllers[20].text,
        'guarantor_name': _controllers[21].text,
        'guarantor_registry': _controllers[22].text,
        'guarantor_phone': _controllers[23].text,
        'bond_date': _controllers[24].text,
        'bond_expiry_date': _controllers[25].text,
        'customer_check': _controllers[26].text,
        'customer_mortgage': _controllers[27].text,
        'guarantor_bond_date': _controllers[28].text,
        'guarantor_bond_expiry_date': _controllers[29].text,
        'guarantor_check': _controllers[30].text,
        'guarantor_mortgage': _controllers[31].text,
        'cars': carsData,
        'total_cars_amount': totalCarsAmount,
        'timestamp': FieldValue.serverTimestamp(),
      };

      final collection = FirebaseFirestore.instance.collection("installments");
      if (_usePeriods) {
        final customer = collection.doc();
        final payments = buildPeriodPayments(
          periods: _periodData,
          firstMonth: DateTime.parse(_controllers[3].text),
          advance: _parseNum(_controllers[5].text),
          netBill: _parseNum(_controllers[7].text),
          totalProfit: _parseNum(_controllers[17].text),
        );
        final batch = FirebaseFirestore.instance.batch();
        batch.set(customer, installmentData);
        for (final payment in payments) {
          batch.set(customer.collection('payments').doc('month_${payment['month_number']}'), payment);
        }
        await batch.commit();
      } else {
        await collection.add(installmentData);
      }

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
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  // Widget _buildField(int index, {bool isDate = false}) {
  //   final isReadOnly = _readOnlyFields.contains(index);
  //   final isNumeric = [4, 5, 6, 8].contains(index);
  //   final shouldFormat = _formattedFields.contains(index);

  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //     child: TextFormField(
  //       controller: _controllers[index],
  //       decoration: InputDecoration(
  //         labelText: '${_fieldLabels[index]} *',
  //         border: OutlineInputBorder(),
  //         prefixIcon: Icon(isDate ? Icons.calendar_today : Icons.edit),
  //         suffixIcon:
  //             isDate && !isReadOnly
  //                 ? Row(
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     IconButton(
  //                       icon: Icon(Icons.calendar_today),
  //                       onPressed: () => _selectDate(context, index),
  //                     ),
  //                     IconButton(
  //                       icon: Icon(Icons.edit),
  //                       onPressed:
  //                           () => _showManualDateInputDialog(context, index),
  //                     ),
  //                   ],
  //                 )
  //                 : null,
  //         filled: isReadOnly,
  //         fillColor: Colors.grey[200],
  //       ),
  //       readOnly: isReadOnly || (isDate && !isReadOnly),
  //       style:
  //           isReadOnly
  //               ? TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
  //               : null,
  //       keyboardType:
  //           isNumeric
  //               ? TextInputType.numberWithOptions(decimal: true)
  //               : TextInputType.text,
  //       inputFormatters:
  //           isNumeric && shouldFormat
  //               ? [ThousandsSeparatorInputFormatter()]
  //               : (isNumeric
  //                   ? [
  //                     FilteringTextInputFormatter.allow(
  //                       RegExp(r'^\d*\.?\d{0,2}'),
  //                     ),
  //                   ]
  //                   : null),
  //       onChanged: (value) {
  //         if (isNumeric) {
  //           _updateCalculations();
  //         }
  //       },
  //     ),
  //   );
  // }
  Widget _buildField(int index, {bool isDate = false}) {
    final isReadOnly = _readOnlyFields.contains(index);
    final isNumeric = [4, 5, 6, 8].contains(index);
    final shouldFormat = _formattedFields.contains(index);

    // ✅ حقول الأرقام الصحيحة فقط (بدون فواصل، بدون عشرية)
    final isPhoneField = [
      19,
      20,
      22,
      23,
    ].contains(index); // هوية، جوال عميل، سجل كفيل، جوال كفيل

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _controllers[index],
        decoration: InputDecoration(
          labelText:
              '${_usePeriods && index == 14 ? 'متوسط الربح الشهري' : _usePeriods && index == 15 ? 'متوسط الربح السنوي' : _fieldLabels[index]}${_optionalFields.contains(index) ? '' : ' *'}',
          border: OutlineInputBorder(),
          prefixIcon: Icon(
            isDate
                ? Icons.calendar_today
                : isPhoneField
                ? (index == 20 || index == 23 ? Icons.phone : Icons.badge)
                : Icons.edit,
          ),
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
            isNumeric
                ? TextInputType.numberWithOptions(decimal: true)
                : isPhoneField
                ? TextInputType.phone
                : TextInputType.text,
        inputFormatters:
            isPhoneField
                ? [
                  // ✅ أرقام إنجليزية فقط، بدون علامات أو مسافات
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                ]
                : isNumeric && shouldFormat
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
          if (isNumeric) {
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
          crossAxisAlignment: CrossAxisAlignment.center,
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
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: "نوع السيارة *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['model'],
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: "الموديل *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['specs'],
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: "المواصفات *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['owner'],
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: "المالك *",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['quantity'],
              textAlign: TextAlign.right,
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
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: "سعر السيارة *",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [ThousandsSeparatorInputFormatter()],
              textInputAction: TextInputAction.done,
              onChanged: (value) => _updateCarTotal(),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _cars[index]['total'],
              textAlign: TextAlign.right,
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

  Widget _buildPaymentSystem() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('نظام السداد', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
            DropdownButton<bool>(
              isExpanded: true,
              value: _usePeriods,
              items: const [
                DropdownMenuItem(value: false, child: Text('قسط موحد')),
                DropdownMenuItem(value: true, child: Text('قسط متعدد المبالغ')),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _usePeriods = value);
                _updateCalculations();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriods() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('تفاصيل الفترات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Amiri', color: Color(0xFF1E3A8A))),
            if (_usePeriods) ...[
              for (int i = 0; i < _periods.length; i++)
                Padding(
                  key: ObjectKey(_periods[i]),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('الفترة ${i + 1}', textAlign: TextAlign.right,
                        style: const TextStyle(fontFamily: 'Amiri', fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: TextField(
                          controller: _periods[i].months,
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontFamily: 'Amiri'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(labelText: 'عدد الشهور', border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_month)),
                          onChanged: (_) => _updateCalculations(),
                        )),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(
                          controller: _periods[i].amount,
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontFamily: 'Amiri'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: const [PaymentDecimalInputFormatter()],
                          decoration: const InputDecoration(labelText: 'قيمة القسط', border: OutlineInputBorder(), prefixIcon: Icon(Icons.payments_outlined)),
                          onChanged: (_) => _updateCalculations(),
                        )),
                        if (_periods.length > 1)
                          IconButton(
                            tooltip: 'حذف الفترة',
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              final period = _periods.removeAt(i);
                              setState(() {});
                              // Dispose after the removed fields leave the tree.
                              WidgetsBinding.instance.addPostFrameCallback((_) => period.dispose());
                              _updateCalculations();
                            },
                          ),
                      ]),
                      const SizedBox(height: 8),
                      Text('إجمالي الفترة ${_formatNumber((int.tryParse(_periods[i].months.text) ?? 0) * _parseNum(_periods[i].amount.text))} ر.س',
                        textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Amiri', fontSize: 16)),
                      if (i < _periods.length - 1) const Divider(),
                    ],
                  ),
                ),
              TextButton.icon(
                onPressed: () => setState(() => _periods.add(_PaymentPeriod())),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF1E3A8A), textStyle: const TextStyle(fontFamily: 'Amiri', fontSize: 16)),
                icon: const Icon(Icons.add),
                label: const Text('إضافة فترة'),
              ),
              const Divider(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('إجمالي الشهور ${_periodMonths}', textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold)),
                    Text('إجمالي الأقساط ${_formatNumber(_periodTotalHalalas / 100)} ر.س', textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold)),
                    Text('المتبقي من مبلغ السداد ${_formatNumber(_remainingHalalas / 100)} ر.س',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold, color: _remainingHalalas < 0 ? Colors.red : const Color(0xFF1E3A8A))),
                  ],
                ),
              ),
            ],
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
                _buildPaymentSystem(),
                // ✅ بطاقة معلومات العميل (اسم + هوية + جوال)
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
                        _buildField(19), // رقم الهوية
                        _buildField(20), // رقم الجوال
                        _buildDateField(24), // تاريخ السند للعميل
                        _buildDateField(25), // تاريخ انتهاء سند العميل
                        _buildField(26), // شيك العميل
                        _buildField(27), // رهن العميل
                      ],
                    ),
                  ),
                ),

                // ✅ بطاقة معلومات الكفيل (بعد معلومات العميل مباشرة)
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          "معلومات الكفيل",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        _buildField(21), // اسم الكفيل
                        _buildField(22), // رقم السجل
                        _buildField(23), // رقم جوال الكفيل
                        _buildDateField(28), // تاريخ السند للكفيل
                        _buildDateField(29), // تاريخ انتهاء سند الكفيل
                        _buildField(30), // شيك الكفيل
                        _buildField(31), // رهن الكفيل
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
                          "إجمالي السيارات: ${_formatNumber(_cars.fold(0.0, (sum, car) => sum + _parseNum(car['total']!.text)))}",
                          textAlign: TextAlign.right,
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
                        _buildField(1),
                        _buildDateField(2),
                        _buildDateField(3),
                        _buildField(4),
                        _buildField(5),
                        _buildField(6),
                        _buildField(7),
                      ],
                    ),
                  ),
                ),

                if (_usePeriods) _buildPeriods(),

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
                        if (!_usePeriods) _buildField(8),
                        _buildField(9),
                        _buildField(10),
                        _buildField(11),
                        _buildField(12),
                        _buildField(13),
                      ],
                    ),
                  ),
                ),

                // ✅ الأرباح والملاحظات + تاريخ السند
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
                        _buildField(14),
                        _buildField(15),
                        _buildField(16),
                        _buildField(17),
                        _buildField(18), // الملاحظات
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
    for (final period in _periods) {
      period.dispose();
    }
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
    // ✅ الحقول المطلوبة يدوياً فقط (تخطي الحقول المحسوبة تلقائياً)
    final requiredFields = [0, 1, 2, 3, 4, 5, 6, if (!_usePeriods) 8, 18, 19, 20, 21, 22, 23];

    for (int i in requiredFields) {
      if (_controllers[i].text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ يجب ملء حقل ${_fieldLabels[i]}"),
            duration: Duration(seconds: 1),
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
            duration: Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }

      if (int.tryParse(car['quantity']!.text) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ كمية السيارة يجب أن تكون رقماً صحيحاً"),
            duration: Duration(seconds: 1),
          ),
        );
        return false;
      }

      if (double.tryParse(car['price']!.text.replaceAll(',', '')) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ سعر السيارة يجب أن يكون رقماً"),
            duration: Duration(seconds: 1),
          ),
        );
        return false;
      }
    }

    if (_usePeriods) {
      final valid = _periods.every((p) =>
          (int.tryParse(p.months.text) ?? 0) > 0 && _parseNum(p.amount.text) > 0);
      String? error;
      if (!valid) {
        error = 'أدخل عدد شهور وقيمة قسط موجبين لكل فترة';
      } else if (_periodMonths > 499) {
        error = 'الحد الأقصى لجدول السداد 499 شهرًا';
      } else if (_remainingHalalas != 0) {
        error = 'يجب أن يساوي مجموع الفترات صافي الكمبيالة بعد المقدم';
      } else if (DateTime.tryParse(_controllers[3].text) == null) {
        error = 'تاريخ الاستحقاق غير صالح';
      }
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        return false;
      }
    }

    final numericFields = [4, 5, 6, if (!_usePeriods) 8];
    for (int i in numericFields) {
      final cleanedText = _controllers[i].text.replaceAll(',', '');
      if (double.tryParse(cleanedText) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ حقل ${_fieldLabels[i]} يجب أن يحتوي على رقم"),
            duration: Duration(seconds: 1),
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
