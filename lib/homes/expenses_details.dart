import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExpensesDetails extends StatefulWidget {
  final String propertyName;

  const ExpensesDetails({super.key, required this.propertyName});

  @override
  State<ExpensesDetails> createState() => _ExpensesDetailsState();
}

class _ExpensesDetailsState extends State<ExpensesDetails> {
  bool _shouldReload = false;
  String _searchQuery = '';
  final NumberFormat _numberFormatter = NumberFormat.decimalPattern('ar');

  String formatNumber(dynamic value, {bool withCurrency = true}) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      final formatted = _numberFormatter.format(number);
      return withCurrency ? '$formatted' : formatted;
    } catch (e) {
      return withCurrency ? '0 ' : '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'مصروفات ${widget.propertyName}',
          style: const TextStyle(
            fontSize: 24,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث في المصروفات...',
                hintStyle: const TextStyle(fontFamily: 'Amiri'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<QuerySnapshot>(
              key: ValueKey(_shouldReload),
              future:
                  FirebaseFirestore.instance
                      .collection('expenses')
                      .where('property', isEqualTo: widget.propertyName)
                      .orderBy('timestamp', descending: false)
                      .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'حدث خطأ: ${snapshot.error}',
                      style: const TextStyle(fontFamily: 'Amiri'),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد مصروفات مسجلة لهذا العقار',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                var expenses = snapshot.data!.docs;

                if (_searchQuery.isNotEmpty) {
                  expenses =
                      expenses.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return data['description']
                            .toString()
                            .toLowerCase()
                            .contains(_searchQuery);
                      }).toList();
                }

                final totalSum = expenses.fold<double>(0, (sum, doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return sum + (data['amount'] as num).toDouble();
                });

                return Column(
                  children: [
                    Table(
                      border: TableBorder.all(color: Colors.black, width: 1),
                      columnWidths: {
                        0: const FixedColumnWidth(50.0),
                        1: const FixedColumnWidth(120.0),
                        2: const FlexColumnWidth(2.0),
                        3: const FixedColumnWidth(120.0),
                        4: const FlexColumnWidth(2.0),
                        5: const FixedColumnWidth(80.0),
                        6: const FixedColumnWidth(80.0),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(
                            color: Colors.blueGrey[100],
                          ),
                          children: [
                            _buildHeaderCell("م"),
                            _buildHeaderCell("المبلغ"),
                            _buildHeaderCell("البيان"),
                            _buildHeaderCell("التاريخ"),
                            _buildHeaderCell("الملاحظات"),
                            _buildHeaderCell("تعديل"),
                            _buildHeaderCell("حذف"),
                          ],
                        ),
                      ],
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Table(
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1,
                          ),
                          columnWidths: {
                            0: const FixedColumnWidth(50.0),
                            1: const FixedColumnWidth(120.0),
                            2: const FlexColumnWidth(2.0),
                            3: const FixedColumnWidth(120.0),
                            4: const FlexColumnWidth(2.0),
                            5: const FixedColumnWidth(80.0),
                            6: const FixedColumnWidth(80.0),
                          },
                          children:
                              expenses.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                final date =
                                    (data['date'] as Timestamp).toDate();
                                final formattedDate =
                                    '${date.day}/${date.month}/${date.year}';

                                return TableRow(
                                  children: [
                                    _buildDataCell(
                                      '${expenses.indexOf(doc) + 1}',
                                    ),
                                    _buildAmountCell(
                                      (data['amount'] as num).toDouble(),
                                    ),
                                    _buildDataCell(
                                      data['description'] as String,
                                    ),
                                    _buildDataCell(formattedDate),
                                    _buildDataCell(
                                      data['notes']?.toString() ?? '',
                                    ),
                                    _buildActionCell(
                                      icon: Icons.edit,
                                      color: Colors.blue,
                                      onPressed:
                                          () => _showEditExpenseDialog(
                                            context,
                                            doc,
                                          ),
                                    ),
                                    _buildActionCell(
                                      icon: Icons.delete,
                                      color: Colors.red,
                                      onPressed:
                                          () => _confirmDeleteExpense(
                                            context,
                                            doc,
                                          ),
                                    ),
                                  ],
                                );
                              }).toList(),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade400),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'المجموع الكلي: ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                              fontFamily: 'Amiri',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.red),
                            ),
                            child: Text(
                              formatNumber(totalSum),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                                fontSize: 16,
                                fontFamily: 'Amiri',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteExpense(BuildContext context, DocumentSnapshot expense) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'تأكيد الحذف',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            content: const Text(
              'هل أنت متأكد من حذف هذا المصروف؟',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'إلغاء',
                  style: TextStyle(fontFamily: 'Amiri'),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteExpense(expense);
                  setState(() {
                    _shouldReload = !_shouldReload;
                  });
                },
                child: const Text(
                  'حذف',
                  style: TextStyle(color: Colors.red, fontFamily: 'Amiri'),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteExpense(DocumentSnapshot expense) async {
    try {
      await FirebaseFirestore.instance
          .collection('expenses')
          .doc(expense.id)
          .delete();
    } catch (e) {
      debugPrint('Error deleting expense: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'حدث خطأ أثناء حذف المصروف',
            style: TextStyle(fontFamily: 'Amiri'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showEditExpenseDialog(BuildContext context, DocumentSnapshot expense) {
    final data = expense.data() as Map<String, dynamic>;
    final amountController = TextEditingController(
      text: data['amount'].toString(),
    );
    final descriptionController = TextEditingController(
      text: data['description'],
    );
    final notesController = TextEditingController(
      text: data['notes']?.toString() ?? '',
    );
    DateTime selectedDate = (data['date'] as Timestamp).toDate();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return AlertDialog(
              title: const Text(
                'تعديل المصروف',
                style: TextStyle(fontFamily: 'Amiri'),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: amountController,
                      decoration: const InputDecoration(
                        labelText: 'المبلغ',
                        labelStyle: TextStyle(fontFamily: 'Amiri'),
                      ),
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.right,
                      onChanged: (value) {
                        // لا تقم بأي معالجة هنا، فقط اسمح بالإدخال
                      },
                      onSubmitted: (value) {
                        // تنسيق الرقم عند الإنتهاء من الإدخال
                        if (value.isNotEmpty) {
                          final num =
                              double.tryParse(value.replaceAll(',', '')) ?? 0;
                          amountController.text = formatNumber(
                            num,
                            withCurrency: false,
                          );
                          amountController
                              .selection = TextSelection.fromPosition(
                            TextPosition(offset: amountController.text.length),
                          );
                        }
                      },
                    ),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'البيان',
                        labelStyle: TextStyle(fontFamily: 'Amiri'),
                      ),
                      textAlign: TextAlign.right,
                    ),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'ملاحظات',
                        labelStyle: TextStyle(fontFamily: 'Amiri'),
                      ),
                      maxLines: 3,
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (pickedDate != null) {
                          dialogSetState(() {
                            selectedDate = pickedDate;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'التاريخ',
                          labelStyle: TextStyle(fontFamily: 'Amiri'),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                              style: const TextStyle(fontFamily: 'Amiri'),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(fontFamily: 'Amiri'),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await _updateExpense(
                      expense,
                      double.tryParse(
                            amountController.text.replaceAll(',', ''),
                          ) ??
                          0,
                      descriptionController.text,
                      notesController.text,
                      selectedDate,
                    );
                    if (mounted) {
                      setState(() {
                        _shouldReload = !_shouldReload;
                      });
                    }
                  },
                  child: const Text(
                    'حفظ التغييرات',
                    style: TextStyle(fontFamily: 'Amiri'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _updateExpense(
    DocumentSnapshot expense,
    double amount,
    String description,
    String notes,
    DateTime date,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('expenses')
          .doc(expense.id)
          .update({
            'amount': amount,
            'description': description,
            'notes': notes,
            'date': Timestamp.fromDate(date),
          });
    } catch (e) {
      debugPrint('Error updating expense: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'حدث خطأ أثناء تحديث المصروف',
            style: TextStyle(fontFamily: 'Amiri'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontFamily: 'Amiri'),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  TableCell _buildAmountCell(double amount) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Text(
              formatNumber(amount),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
                fontSize: 14,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildActionCell({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: IconButton(
            icon: Icon(icon, color: color),
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}
