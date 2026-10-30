import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import 'package:intl/intl.dart';
import 'package:su_hesapey25/homes/mainscafold.dart';

class AddExpense extends StatefulWidget {
  const AddExpense({super.key});

  @override
  State<AddExpense> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpense> {
  final TextEditingController _propertyController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  bool _isSaving = false;
  bool _showSuccessMessage = false;
  DateTime? _selectedDate;
  List<String> _properties = [];

  @override
  void initState() {
    super.initState();
    _fetchProperties();
  }

  Future<void> _fetchProperties() async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('added_homes')
              .orderBy('name')
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        setState(() {
          _properties =
              querySnapshot.docs.map((doc) => doc['name'].toString()).toList();
        });
      }
    } catch (e) {
      print('Error fetching properties: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ في جلب العقارات: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveExpenseToFirebase() async {
    if (_isSaving || !mounted) return;

    // التحقق من الحقول المطلوبة
    if (_propertyController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء ملء جميع الحقول المطلوبة'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // التحقق من أن المبلغ رقم
    if (double.tryParse(_amountController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('المبلغ يجب أن يكون رقماً'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('expenses').add({
        'property': _propertyController.text,
        'amount': double.parse(_amountController.text),
        'description': _descriptionController.text,
        'date': _selectedDate,
        'notes': _notesController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      // ✅ إظهار رسالة النجاح
      setState(() {
        _isSaving = false;
        _showSuccessMessage = true;
      });

      // ✅ الانتظار ثانيتين
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      // ✅ إخفاء الرسالة + تفريغ كل الحقول
      setState(() {
        _showSuccessMessage = false;
        _propertyController.clear();
        _amountController.clear();
        _descriptionController.clear();
        _notesController.clear();
        _dateController.clear();
        _selectedDate = null;
      });

      // ✅ إظهار رسالة SnackBar بسيطة للتأكيد (اختياري)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ المصروف بنجاح ✅'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("حدث خطأ أثناء الحفظ: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  // Future<void> _saveExpenseToFirebase() async {
  //   if (_isSaving || !mounted) return;

  //   // التحقق من الحقول المطلوبة
  //   if (_propertyController.text.isEmpty ||
  //       _amountController.text.isEmpty ||
  //       _descriptionController.text.isEmpty ||
  //       _selectedDate == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('الرجاء ملء جميع الحقول المطلوبة'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //     return;
  //   }

  //   // التحقق من أن المبلغ رقم
  //   if (double.tryParse(_amountController.text) == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('المبلغ يجب أن يكون رقماً'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //     return;
  //   }

  //   setState(() => _isSaving = true);

  //   try {
  //     await FirebaseFirestore.instance.collection('expenses').add({
  //       'property': _propertyController.text,
  //       'amount': double.parse(_amountController.text),
  //       'description': _descriptionController.text,
  //       'date': _selectedDate,
  //       'notes': _notesController.text,
  //       'timestamp': FieldValue.serverTimestamp(),
  //     });

  //     if (!mounted) return;

  //     setState(() {
  //       _isSaving = false;
  //       _showSuccessMessage = true;
  //     });

  //     await Future.delayed(const Duration(seconds: 2));

  //     if (!mounted) return;

  //     Navigator.pushAndRemoveUntil(
  //       context,
  //       MaterialPageRoute(builder: (context) => const MainScaffold()),
  //       (route) => false,
  //     );
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() => _isSaving = false);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text("حدث خطأ أثناء الحفظ: $e"),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _showPropertyDropdown(BuildContext context) async {
    if (_properties.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد عقارات مسجلة بعد'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'اختر العقار',
            style: TextStyle(fontFamily: 'Amiri'),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _properties.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  title: Text(
                    _properties[index],
                    style: const TextStyle(fontFamily: 'Amiri'),
                  ),
                  onTap: () {
                    setState(() {
                      _propertyController.text = _properties[index];
                    });
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _propertyController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E3A8A),
          fontFamily: 'Amiri',
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
    bool isDate = false,
    bool isProperty = false,
    bool isRequired = true,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        inputFormatters:
            isNumber
                ? [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))]
                : null,
        readOnly: isDate || isProperty,
        onTap:
            isDate
                ? () => _selectDate(context)
                : isProperty
                ? () => _showPropertyDropdown(context)
                : null,
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          border: const OutlineInputBorder(),
          prefixIcon: icon != null ? Icon(icon) : null,
          suffixIcon:
              isDate
                  ? const Icon(Icons.calendar_today)
                  : isProperty
                  ? const Icon(Icons.arrow_drop_down)
                  : null,
        ),
        style: const TextStyle(fontFamily: 'Amiri'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'إضافة مصروف جديد',
      //     style: TextStyle(
      //       fontSize: 25,
      //       color: Colors.white,
      //       fontFamily: 'Amiri',
      //     ),
      //   ),
      //   backgroundColor: const Color(0xFF1E3A8A),
      //   iconTheme: const IconThemeData(color: Colors.white),
      // ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // معلومات المصروف الأساسية
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('معلومات المصروف'),
                        _buildTextField(
                          'العقار',
                          _propertyController,
                          isProperty: true,
                          icon: Icons.home,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          'المبلغ',
                          _amountController,
                          isNumber: true,
                          icon: Icons.attach_money,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          'البيان',
                          _descriptionController,
                          icon: Icons.description,
                        ),
                      ],
                    ),
                  ),
                ),

                // معلومات إضافية
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('معلومات إضافية'),
                        _buildTextField(
                          'التاريخ',
                          _dateController,
                          isDate: true,
                          icon: Icons.date_range,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          'ملاحظات (اختياري)',
                          _notesController,
                          isRequired: false,
                          icon: Icons.note,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveExpenseToFirebase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _isSaving ? 'جاري الحفظ...' : 'حفظ المصروف',
                    style: const TextStyle(fontSize: 18, fontFamily: 'Amiri'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          if (_isSaving) const Center(child: CircularProgressIndicator()),

          if (_showSuccessMessage)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10),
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
                      'تم الحفظ بنجاح',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Amiri',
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
}
