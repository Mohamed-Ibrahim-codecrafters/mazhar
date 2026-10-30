// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';

// class EditInstallmentScreen extends StatefulWidget {
//   final String documentId;
//   final Map<String, dynamic> installmentData;
//   final String collectionName; // إضافة هذه المعلمة

//   const EditInstallmentScreen({
//     super.key,
//     required this.documentId,
//     required this.installmentData,
//     required this.collectionName, // إضافة هذه المعلمة
//   });

//   @override
//   _EditInstallmentScreenState createState() => _EditInstallmentScreenState();
// }

// class _EditInstallmentScreenState extends State<EditInstallmentScreen> {
//   late List<TextEditingController> controllers;
//   bool isSaving = false;
//   bool isLoading = true;
//   bool documentExists = true;
//   String? errorMessage;

//   final List<String> editableFields = [
//     'customer_name',
//     'car_type',
//     'model',
//     'specifications',
//     'quantity',
//     'car_price',
//     'owner',
//     'promissory_note_number',
//     'promissory_note_amount',
//     'notes',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadDocumentData();
//   }

//   Future<void> _loadDocumentData() async {
//     try {
//       final doc =
//           await FirebaseFirestore.instance
//               .collection(widget.collectionName)
//               .doc(widget.documentId)
//               .get();

//       setState(() {
//         documentExists = doc.exists;
//         if (doc.exists) {
//           controllers =
//               editableFields.map((field) {
//                 return TextEditingController(
//                   text: _formatValue(
//                     doc.data()?[field] ?? widget.installmentData[field],
//                   ),
//                 );
//               }).toList();
//         } else {
//           controllers =
//               editableFields.map((field) {
//                 return TextEditingController(
//                   text: _formatValue(widget.installmentData[field]),
//                 );
//               }).toList();
//           errorMessage = 'تحذير: المستند غير موجود في قاعدة البيانات';
//         }
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         errorMessage = 'حدث خطأ في جلب البيانات: ${e.toString()}';
//         controllers =
//             editableFields.map((field) {
//               return TextEditingController(
//                 text: _formatValue(widget.installmentData[field]),
//               );
//             }).toList();
//         isLoading = false;
//       });
//     }
//   }

//   String _formatValue(dynamic value) {
//     if (value == null) return '';
//     if (value is num) {
//       return value % 1 == 0 ? value.toString() : value.toStringAsFixed(2);
//     }
//     return value.toString();
//   }

//   @override
//   void dispose() {
//     for (var controller in controllers) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   Future<void> _saveChanges() async {
//     if (isSaving || !documentExists) return;

//     setState(() {
//       isSaving = true;
//       errorMessage = null;
//     });

//     try {
//       final updateData = <String, dynamic>{};

//       for (int i = 0; i < editableFields.length; i++) {
//         final fieldName = editableFields[i];
//         final value = controllers[i].text;

//         if (fieldName == 'quantity' ||
//             fieldName == 'car_price' ||
//             fieldName == 'promissory_note_amount') {
//           updateData[fieldName] = double.tryParse(value) ?? 0.0;
//         } else {
//           updateData[fieldName] = value;
//         }
//       }

//       await FirebaseFirestore.instance
//           .collection('installments')
//           .doc(widget.documentId)
//           .update(updateData);

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('تم تحديث البيانات بنجاح')));

//       Navigator.pop(context, true);
//     } on FirebaseException catch (e) {
//       setState(() {
//         errorMessage = 'خطأ في قاعدة البيانات: ${e.message}';
//       });
//     } catch (e) {
//       setState(() {
//         errorMessage = 'حدث خطأ غير متوقع: ${e.toString()}';
//       });
//     } finally {
//       if (mounted) {
//         setState(() => isSaving = false);
//       }
//     }
//   }

//   Widget _buildEditableField(String label, int index) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextField(
//         controller: controllers[index],
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//           contentPadding: const EdgeInsets.symmetric(
//             vertical: 12,
//             horizontal: 16,
//           ),
//         ),
//         keyboardType: _getKeyboardType(index),
//         enabled: documentExists && !isSaving,
//       ),
//     );
//   }

//   TextInputType _getKeyboardType(int index) {
//     final fieldName = editableFields[index];
//     if (fieldName == 'quantity' ||
//         fieldName == 'car_price' ||
//         fieldName == 'promissory_note_amount') {
//       return const TextInputType.numberWithOptions(decimal: true);
//     }
//     return TextInputType.text;
//   }

//   Widget _buildReadOnlyField(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         initialValue: _formatValue(value),
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//           contentPadding: const EdgeInsets.symmetric(
//             vertical: 12,
//             horizontal: 16,
//           ),
//           filled: true,
//           fillColor: Colors.grey[200],
//         ),
//         readOnly: true,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('تعديل بيانات القسط'),
//         actions: [
//           if (documentExists)
//             IconButton(
//               icon: const Icon(Icons.save),
//               onPressed: isSaving || isLoading ? null : _saveChanges,
//             ),
//         ],
//       ),
//       body:
//           isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : SingleChildScrollView(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     if (errorMessage != null)
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         margin: const EdgeInsets.only(bottom: 20),
//                         color: Colors.orange[100],
//                         child: Row(
//                           children: [
//                             const Icon(Icons.warning, color: Colors.orange),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Text(
//                                 errorMessage!,
//                                 style: const TextStyle(color: Colors.black),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                     if (!documentExists)
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         margin: const EdgeInsets.only(bottom: 20),
//                         color: Colors.red[100],
//                         child: const Row(
//                           children: [
//                             Icon(Icons.error, color: Colors.red),
//                             SizedBox(width: 10),
//                             Text(
//                               'لا يمكن حفظ التعديلات لأن المستند غير موجود',
//                               style: TextStyle(color: Colors.black),
//                             ),
//                           ],
//                         ),
//                       ),

//                     // الحقول القابلة للتعديل
//                     _buildEditableField('اسم العميل', 0),
//                     _buildEditableField('نوع السيارة', 1),
//                     _buildEditableField('الموديل', 2),
//                     _buildEditableField('المواصفات', 3),
//                     _buildEditableField('العدد', 4),
//                     _buildEditableField('سعر السيارة', 5),
//                     _buildEditableField('المالك', 6),
//                     _buildEditableField('رقم الكمبيالة', 7),
//                     _buildEditableField('مبلغ الكمبيالة', 8),
//                     _buildEditableField('الملاحظات', 9),

//                     const SizedBox(height: 20),

//                     // الحقول للعرض فقط
//                     const Text(
//                       'الحقول المحسوبة (للعرض فقط)',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),

//                     _buildReadOnlyField(
//                       'إجمالي المبلغ',
//                       widget.installmentData['total_amount'],
//                     ),
//                     _buildReadOnlyField(
//                       'صافي الكمبيالة',
//                       widget.installmentData['net_promissory_note'],
//                     ),
//                     _buildReadOnlyField(
//                       'القسط الشهري',
//                       widget.installmentData['monthly_installment'],
//                     ),
//                     _buildReadOnlyField(
//                       'المدة بالأشهر',
//                       widget.installmentData['duration_months'],
//                     ),
//                     _buildReadOnlyField(
//                       'إجمالي المدفوع',
//                       widget.installmentData['total_paid'],
//                     ),
//                     _buildReadOnlyField(
//                       'إجمالي المتبقي',
//                       widget.installmentData['total_remaining'],
//                     ),
//                     _buildReadOnlyField(
//                       'إجمالي الربح',
//                       widget.installmentData['total_profit'],
//                     ),

//                     if (documentExists) ...[
//                       const SizedBox(height: 20),
//                       ElevatedButton(
//                         onPressed: isSaving ? null : _saveChanges,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue,
//                           foregroundColor: Colors.white,
//                           minimumSize: const Size(double.infinity, 50),
//                         ),
//                         child:
//                             isSaving
//                                 ? const CircularProgressIndicator(
//                                   color: Colors.white,
//                                 )
//                                 : const Text('حفظ التعديلات'),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat("#,##0.00", "en_US");

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         double? parsedValue = double.tryParse(value);
//         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
//       }
//       return "0.00";
//     } catch (e) {
//       return "0.00";
//     }
//   }
// }
