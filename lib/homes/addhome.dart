import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/homes/mainscafold.dart';

class AddHometyPage extends StatefulWidget {
  const AddHometyPage({super.key});

  @override
  State<AddHometyPage> createState() => _AddHometyPageState();
}

class _AddHometyPageState extends State<AddHometyPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _unitsController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _otherTypeController = TextEditingController();

  bool _isSaving = false;
  bool _showSuccessMessage = false;
  String? _selectedHomeType;
  bool _showOtherTypeField = false;

  final List<String> _homeTypes = ['فيلا', 'بيت', 'عمارة سكنية', 'أرض', 'أخرى'];

  Future<void> _saveHomeToFirebase() async {
    if (_isSaving || !mounted) return;

    // التحقق من الحقول المطلوبة بدون عرض رسائل خطأ تحت الحقول
    if (_nameController.text.isEmpty ||
        _selectedHomeType == null ||
        _unitsController.text.isEmpty ||
        _locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('برجاء ملء جميع الخانات المطلوبة'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // إذا كان النوع "أخرى" يجب التأكد من كتابة النوع الجديد
    if (_selectedHomeType == 'أخرى' && _otherTypeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('برجاء تحديد نوع العقار الجديد'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // التحقق من أن عدد الوحدات رقم صحيح أكبر من الصفر
    final units = int.tryParse(_unitsController.text);
    if (units == null || units <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('عدد الوحدات يجب أن يكون رقماً صحيحاً أكبر من الصفر'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final String homeType =
          _selectedHomeType == 'أخرى'
              ? _otherTypeController.text
              : _selectedHomeType!;

      await FirebaseFirestore.instance.collection('added_homes').add({
        'name': _nameController.text,
        'type': homeType,
        'units': int.parse(_unitsController.text),
        'location': _locationController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _showSuccessMessage = true;
      });

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainScaffold()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("حدث خطأ أثناء الحفظ: ${e.toString()}"),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitsController.dispose();
    _locationController.dispose();
    _otherTypeController.dispose();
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
    IconData? icon,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        inputFormatters:
            isNumber ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          border: const OutlineInputBorder(),
          prefixIcon: icon != null ? Icon(icon) : null,
        ),
      ),
    );
  }

  Widget _buildHomeTypeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildSectionTitle('نوع العقار'),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children:
                  _homeTypes.map((type) {
                    return RadioListTile<String>(
                      title: Text(
                        type,
                        style: const TextStyle(fontFamily: 'Amiri'),
                      ),
                      value: type,
                      groupValue: _selectedHomeType,
                      onChanged: (String? value) {
                        setState(() {
                          _selectedHomeType = value;
                          _showOtherTypeField = value == 'أخرى';
                          if (value != 'أخرى') {
                            _otherTypeController.clear();
                          }
                        });
                      },
                    );
                  }).toList(),
            ),
          ),
        ),
        if (_showOtherTypeField)
          _buildTextField(
            'حدد نوع العقار',
            _otherTypeController,
            icon: Icons.edit,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'إضافة عقار جديد',
          style: TextStyle(
            fontSize: 25,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // معلومات العقار الأساسية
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
                          _nameController,
                          icon: Icons.home,
                        ),
                        const SizedBox(height: 16),
                        _buildHomeTypeSelection(),
                      ],
                    ),
                  ),
                ),

                // تفاصيل إضافية
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildSectionTitle('تفاصيل إضافية'),
                        _buildTextField(
                          'عدد الوحدات',
                          _unitsController,
                          isNumber: true,
                          icon: Icons.format_list_numbered,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          'الموقع',
                          _locationController,
                          icon: Icons.location_on,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveHomeToFirebase,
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
                    _isSaving ? 'جاري الحفظ...' : 'حفظ العقار',
                    style: const TextStyle(fontSize: 18, fontFamily: 'Amiri'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          if (_isSaving)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E3A8A)),
              ),
            ),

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
}
