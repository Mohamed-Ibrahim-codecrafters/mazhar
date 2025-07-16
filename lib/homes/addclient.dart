import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/homes/mainscafold.dart';

class AddClientPage extends StatefulWidget {
  const AddClientPage({super.key});

  @override
  State<AddClientPage> createState() => _AddClientPageState();
}

class _AddClientPageState extends State<AddClientPage> {
  final TextEditingController _tenantNameController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _propertyNameController = TextEditingController();
  final TextEditingController _apartmentNumberController =
      TextEditingController();
  final TextEditingController _contractDateController = TextEditingController();
  final TextEditingController _leaseStartController = TextEditingController();
  final TextEditingController _leaseEndController = TextEditingController();
  final TextEditingController _contractPlaceController =
      TextEditingController();
  final TextEditingController _contractTypeController = TextEditingController();
  final TextEditingController _paymentMethodController =
      TextEditingController();
  final TextEditingController _depositAmountController =
      TextEditingController();
  final TextEditingController _annualRentController = TextEditingController();
  final TextEditingController _periodicPaymentController =
      TextEditingController();
  final TextEditingController _fixedChargesController = TextEditingController();
  final TextEditingController _totalPaidController = TextEditingController();
  final TextEditingController _totalRemainingController =
      TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _fixedAmountsController = TextEditingController();
  final TextEditingController _additionalAmountsController =
      TextEditingController();
  final TextEditingController _contractNumberController =
      TextEditingController();

  bool _isSaving = false;
  bool _showSuccessMessage = false;
  List<String> _properties = [];
  List<int> _apartments = [];
  int? _selectedPropertyUnits;

  @override
  void initState() {
    super.initState();
    _fetchProperties();
    _periodicPaymentController.addListener(_calculateAnnualRent);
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
    }
  }

  Future<void> _fetchPropertyUnits(String propertyName) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('added_homes')
              .where('name', isEqualTo: propertyName)
              .limit(1)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final units = querySnapshot.docs.first['units'] as int;
        setState(() {
          _selectedPropertyUnits = units;
          _apartments = List.generate(units, (index) => index + 1);
        });
      }
    } catch (e) {
      print('Error fetching property units: $e');
    }
  }

  void _calculateAnnualRent() {
    if (_periodicPaymentController.text.isNotEmpty) {
      try {
        final periodicPayment = double.parse(_periodicPaymentController.text);
        final annualRent = periodicPayment * 12;
        _annualRentController.text = annualRent.toStringAsFixed(2);
      } catch (e) {
        _annualRentController.clear();
      }
    } else {
      _annualRentController.clear();
    }
  }

  Future<void> _saveClientToFirebase() async {
    // قائمة بالحقول المطلوبة
    final requiredFields = [
      _tenantNameController,
      _idNumberController,
      _phoneController,
      _propertyNameController,
      _apartmentNumberController,
      _contractDateController,
      _leaseStartController,
      _leaseEndController,
      _contractPlaceController,
      _contractTypeController,
      _paymentMethodController,
      _depositAmountController,
      _periodicPaymentController,
      _contractNumberController,
    ];

    // التحقق من أن جميع الحقول المطلوبة ممتلئة
    for (final controller in requiredFields) {
      if (controller.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('الرجاء ملء جميع الحقول المطلوبة')),
        );
        return;
      }
    }

    if (_isSaving || !mounted) return;

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('added_clients').add({
        'tenantName': _tenantNameController.text,
        'idNumber': _idNumberController.text,
        'phone': _phoneController.text,
        'propertyName': _propertyNameController.text,
        'apartmentNumber': _apartmentNumberController.text,
        'contractDate': _contractDateController.text,
        'leaseStart': _leaseStartController.text,
        'leaseEnd': _leaseEndController.text,
        'contractPlace': _contractPlaceController.text,
        'contractType': _contractTypeController.text,
        'paymentMethod': _paymentMethodController.text,
        'depositAmount': _depositAmountController.text,
        'annualRent': _annualRentController.text,
        'periodicPayment': _periodicPaymentController.text,
        'fixedCharges': _fixedChargesController.text,
        'totalPaid': _totalPaidController.text,
        'totalRemaining': _totalRemainingController.text,
        'dueDate': _dueDateController.text,
        'fixedAmounts': _fixedAmountsController.text,
        'additionalAmounts': _additionalAmountsController.text,
        'contractNumber': _contractNumberController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _showSuccessMessage = true;
      });

      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainScaffold()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء الحفظ: $e")));
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2021),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _showPropertyDropdown(BuildContext context) async {
    if (_properties.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا توجد عقارات مسجلة بعد')));
      return;
    }

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('اختر العقار'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _properties.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  title: Text(_properties[index]),
                  onTap: () {
                    setState(() {
                      _propertyNameController.text = _properties[index];
                      _apartmentNumberController.clear();
                      _fetchPropertyUnits(_properties[index]);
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

  Future<void> _showApartmentsDialog(BuildContext context) async {
    if (_propertyNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار العقار أولاً')),
      );
      return;
    }

    if (_apartments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد شقق متاحة لهذا العقار')),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('اختر رقم الشقة (${_propertyNameController.text})'),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _apartments.length,
              itemBuilder: (BuildContext context, int index) {
                return ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _apartmentNumberController.text =
                          _apartments[index].toString();
                    });
                    Navigator.of(context).pop();
                  },
                  child: Text(_apartments[index].toString()),
                );
              },
            ),
          ),
        );
      },
    );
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
    bool isDate = false,
    bool isReadOnly = false,
    bool isProperty = false,
    bool isApartment = false,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          border: const OutlineInputBorder(),
          filled: isReadOnly,
          fillColor: Colors.grey[200],
          suffixIcon:
              isDate
                  ? IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context, controller),
                  )
                  : isProperty
                  ? IconButton(
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: () => _showPropertyDropdown(context),
                  )
                  : isApartment
                  ? IconButton(
                    icon: const Icon(Icons.apartment),
                    onPressed: () => _showApartmentsDialog(context),
                  )
                  : null,
        ),
        readOnly: isDate || isReadOnly || isProperty || isApartment,
        style: isReadOnly ? const TextStyle(fontWeight: FontWeight.bold) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'إضافة مستأجر جديد',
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
                // معلومات المستأجر
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('معلومات المستأجر'),
                        _buildTextField('اسم المستأجر', _tenantNameController),
                        _buildTextField('رقم الهوية', _idNumberController),
                        _buildTextField('رقم الجوال', _phoneController),
                      ],
                    ),
                  ),
                ),

                // معلومات العقار
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('معلومات العقار'),
                        _buildTextField(
                          'اسم العقار',
                          _propertyNameController,
                          isProperty: true,
                        ),
                        _buildTextField(
                          'رقم الشقة',
                          _apartmentNumberController,
                          isApartment: true,
                        ),
                      ],
                    ),
                  ),
                ),

                // معلومات العقد
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('معلومات العقد'),
                        _buildTextField(
                          'تاريخ ابرام العقد',
                          _contractDateController,
                          isDate: true,
                        ),
                        _buildTextField(
                          'بداية مدة الايجار',
                          _leaseStartController,
                          isDate: true,
                        ),
                        _buildTextField(
                          'نهاية مدة الايجار',
                          _leaseEndController,
                          isDate: true,
                        ),
                        _buildTextField(
                          'مكان ابرام العقد',
                          _contractPlaceController,
                        ),
                        _buildTextField('نوع العقد', _contractTypeController),
                        _buildTextField(
                          'طريقة الدفع',
                          _paymentMethodController,
                        ),
                        _buildTextField(
                          'مبلغ الضمان',
                          _depositAmountController,
                        ),
                      ],
                    ),
                  ),
                ),

                // المعلومات المالية
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('المعلومات المالية'),
                        _buildTextField(
                          'دفعة الايجار الدورية',
                          _periodicPaymentController,
                        ),
                        _buildTextField(
                          'القيمة السنوية للايجار',
                          _annualRentController,
                          isReadOnly: true,
                        ),
                        _buildTextField(
                          'مستحقات دورية ثابتة',
                          _fixedChargesController,
                        ),
                        _buildTextField(
                          'اجمالى المدفوع',
                          _totalPaidController,
                          isReadOnly: true,
                        ),
                        _buildTextField(
                          'اجمالى المتبقى',
                          _totalRemainingController,
                          isReadOnly: true,
                        ),
                        _buildTextField(
                          'تاريخ الاستحقاق',
                          _dueDateController,
                          isDate: true,
                        ),
                        _buildTextField(
                          'مبالغ ثابتة',
                          _fixedAmountsController,
                          isReadOnly: true,
                        ),
                        _buildTextField(
                          'مبالغ اضافية',
                          _additionalAmountsController,
                          isReadOnly: true,
                        ),
                        _buildTextField(
                          'رقم سجل العقد',
                          _contractNumberController,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveClientToFirebase,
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
                    _isSaving ? 'جاري الحفظ...' : 'حفظ المستأجر',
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
                    const SizedBox(height: 10),
                    const Text(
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
    _tenantNameController.dispose();
    _idNumberController.dispose();
    _phoneController.dispose();
    _propertyNameController.dispose();
    _apartmentNumberController.dispose();
    _contractDateController.dispose();
    _leaseStartController.dispose();
    _leaseEndController.dispose();
    _contractPlaceController.dispose();
    _contractTypeController.dispose();
    _paymentMethodController.dispose();
    _depositAmountController.dispose();
    _annualRentController.dispose();
    _periodicPaymentController.dispose();
    _fixedChargesController.dispose();
    _totalPaidController.dispose();
    _totalRemainingController.dispose();
    _dueDateController.dispose();
    _fixedAmountsController.dispose();
    _additionalAmountsController.dispose();
    _contractNumberController.dispose();
    super.dispose();
  }
}
