import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ExClientDetailsPage extends StatefulWidget {
  final DocumentSnapshot client;

  const ExClientDetailsPage({super.key, required this.client});

  @override
  _ClientDetailsPageState createState() => _ClientDetailsPageState();
}

class _ClientDetailsPageState extends State<ExClientDetailsPage> {
  late Map<String, dynamic> _clientData;
  bool _isEditing = false;
  bool _isSaving = false;
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _clientData = widget.client.data() as Map<String, dynamic>;
    _initializeControllers();
  }

  void _initializeControllers() {
    _controllers.clear();
    _controllers['tenantName'] = TextEditingController(
      text: _clientData['tenantName'] ?? '',
    );
    _controllers['idNumber'] = TextEditingController(
      text: _clientData['idNumber'] ?? '',
    );
    _controllers['phone'] = TextEditingController(
      text: _clientData['phone'] ?? '',
    );
    _controllers['propertyName'] = TextEditingController(
      text: _clientData['propertyName'] ?? '',
    );
    _controllers['apartmentNumber'] = TextEditingController(
      text: _clientData['apartmentNumber'] ?? '',
    );
    _controllers['contractDate'] = TextEditingController(
      text: _clientData['contractDate'] ?? '',
    );
    _controllers['leaseStart'] = TextEditingController(
      text: _clientData['leaseStart'] ?? '',
    );
    _controllers['leaseEnd'] = TextEditingController(
      text: _clientData['leaseEnd'] ?? '',
    );
    _controllers['contractPlace'] = TextEditingController(
      text: _clientData['contractPlace'] ?? '',
    );
    _controllers['contractType'] = TextEditingController(
      text: _clientData['contractType'] ?? '',
    );
    _controllers['paymentMethod'] = TextEditingController(
      text: _clientData['paymentMethod'] ?? '',
    );
    _controllers['depositAmount'] = TextEditingController(
      text: _formatNumber(_clientData['depositAmount'] ?? 0),
    );
    _controllers['annualRent'] = TextEditingController(
      text: _formatNumber(_clientData['annualRent'] ?? 0),
    );
    _controllers['periodicPayment'] = TextEditingController(
      text: _formatNumber(_clientData['periodicPayment'] ?? 0),
    );
    _controllers['fixedCharges'] = TextEditingController(
      text: _formatNumber(_clientData['fixedCharges'] ?? 0),
    );
    _controllers['totalPaid'] = TextEditingController(
      text: _formatNumber(_clientData['totalPaid'] ?? 0),
    );
    _controllers['totalRemaining'] = TextEditingController(
      text: _formatNumber(_clientData['totalRemaining'] ?? 0),
    );
    _controllers['dueDate'] = TextEditingController(
      text: _clientData['dueDate'] ?? '',
    );
    _controllers['fixedAmounts'] = TextEditingController(
      text: _formatNumber(_clientData['fixedAmounts'] ?? 0),
    );
    _controllers['additionalAmounts'] = TextEditingController(
      text: _formatNumber(_clientData['additionalAmounts'] ?? 0),
    );
    _controllers['contractNumber'] = TextEditingController(
      text: _clientData['contractNumber'] ?? '',
    );
  }

  String _formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  double _parseFormattedNumber(String formattedValue) {
    try {
      final cleanValue = formattedValue.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(cleanValue) ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);

    try {
      final updatedData = {
        'tenantName': _controllers['tenantName']!.text,
        'idNumber': _controllers['idNumber']!.text,
        'phone': _controllers['phone']!.text,
        'propertyName': _controllers['propertyName']!.text,
        'apartmentNumber': _controllers['apartmentNumber']!.text,
        'contractDate': _controllers['contractDate']!.text,
        'leaseStart': _controllers['leaseStart']!.text,
        'leaseEnd': _controllers['leaseEnd']!.text,
        'contractPlace': _controllers['contractPlace']!.text,
        'contractType': _controllers['contractType']!.text,
        'paymentMethod': _controllers['paymentMethod']!.text,
        'depositAmount': _parseFormattedNumber(
          _controllers['depositAmount']!.text,
        ),
        'annualRent': _parseFormattedNumber(_controllers['annualRent']!.text),
        'periodicPayment': _parseFormattedNumber(
          _controllers['periodicPayment']!.text,
        ),
        'fixedCharges': _parseFormattedNumber(
          _controllers['fixedCharges']!.text,
        ),
        'totalPaid': _parseFormattedNumber(_controllers['totalPaid']!.text),
        'totalRemaining': _parseFormattedNumber(
          _controllers['totalRemaining']!.text,
        ),
        'dueDate': _controllers['dueDate']!.text,
        'fixedAmounts': _parseFormattedNumber(
          _controllers['fixedAmounts']!.text,
        ),
        'additionalAmounts': _parseFormattedNumber(
          _controllers['additionalAmounts']!.text,
        ),
        'contractNumber': _controllers['contractNumber']!.text,
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('ex-clients')
          .doc(widget.client.id)
          .update(updatedData);

      setState(() {
        _isEditing = false;
        _isSaving = false;
        _clientData = updatedData;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ التغييرات بنجاح')));
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في حفظ البيانات: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'جدول البيانات الأساسية',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            fontFamily: 'Amiri',
            color: Colors.yellow,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveChanges();
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Table(
              border: TableBorder.all(),
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(2),
              },
              children: [
                _buildTableRow('اسم المستأجر', 'tenantName'),
                _buildTableRow('رقم الهوية', 'idNumber'),
                _buildTableRow('رقم الجوال', 'phone'),
                _buildTableRow('اسم العقار', 'propertyName'),
                _buildTableRow('رقم الشقة', 'apartmentNumber'),
                _buildTableRow('تاريخ ابرام العقد', 'contractDate'),
                _buildTableRow('بداية مدة الايجار', 'leaseStart'),
                _buildTableRow('نهاية مدة الايجار', 'leaseEnd'),
                _buildTableRow('مكان ابرام العقد', 'contractPlace'),
                _buildTableRow('نوع العقد', 'contractType'),
                _buildTableRow('طريقة الدفع', 'paymentMethod'),
                _buildTableRow('مبلغ الضمان', 'depositAmount', isNumeric: true),
                _buildTableRow(
                  'دفعة الايجار الدورية',
                  'periodicPayment',
                  isNumeric: true,
                ),
                _buildTableRow(
                  'القيمة السنوية للايجار',
                  'annualRent',
                  isNumeric: true,
                ),
                _buildTableRow(
                  'مستحقات دورية ثابتة',
                  'fixedCharges',
                  isNumeric: true,
                ),
                _buildTableRow('اجمالى المدفوع', 'totalPaid', isNumeric: true),
                _buildTableRow(
                  'اجمالى المتبقى',
                  'totalRemaining',
                  isNumeric: true,
                ),
                _buildTableRow('تاريخ الاستحقاق', 'dueDate'),
                _buildTableRow('مبالغ ثابتة', 'fixedAmounts', isNumeric: true),
                _buildTableRow(
                  'مبالغ اضافية',
                  'additionalAmounts',
                  isNumeric: true,
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              style: const TextStyle(color: Colors.black, fontFamily: 'Amiri'),
              controller: _controllers['contractNumber'],
              decoration: const InputDecoration(
                labelText: 'رقم سجل العقد',
                labelStyle: TextStyle(color: Colors.black, fontFamily: 'Amiri'),
                border: OutlineInputBorder(),
              ),
              enabled: _isEditing,
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildTableRow(
    String label,
    String fieldKey, {
    bool isNumeric = false,
  }) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child:
              _isEditing
                  ? TextFormField(
                    controller: _controllers[fieldKey],
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                    ),
                    keyboardType:
                        isNumeric ? TextInputType.number : TextInputType.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Amiri'),
                  )
                  : Center(
                    child: Text(
                      isNumeric
                          ? _formatNumber(_clientData[fieldKey] ?? 0)
                          : _clientData[fieldKey]?.toString() ?? '',
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
