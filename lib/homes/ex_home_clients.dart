import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:su_hesapey25/homes/ex_client_payment.dart';

class ExHomeClients extends StatefulWidget {
  final String? propertyFilter;

  const ExHomeClients({super.key, this.propertyFilter});

  @override
  State<ExHomeClients> createState() => _HomeClientsState();
}

class _HomeClientsState extends State<ExHomeClients> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'عملاء العقار',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // حقل البحث
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'ابحث باسم العميل...',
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
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('ex-clients')
                      .orderBy('timestamp', descending: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا يوجد عملاء منتهيين بعد',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                var clients = snapshot.data!.docs;

                // تصفية حسب اسم العقار إذا كان هناك فلتر
                if (widget.propertyFilter != null) {
                  clients =
                      clients.where((client) {
                        final clientData =
                            client.data() as Map<String, dynamic>;
                        return clientData['propertyName'] ==
                            widget.propertyFilter;
                      }).toList();
                }

                // تطبيق البحث إذا كان هناك نص في حقل البحث
                if (_searchQuery.isNotEmpty) {
                  clients =
                      clients.where((client) {
                        final clientData =
                            client.data() as Map<String, dynamic>;
                        final tenantName =
                            clientData['tenantName']
                                ?.toString()
                                .toLowerCase() ??
                            '';
                        return tenantName.contains(_searchQuery);
                      }).toList();
                }

                return Column(
                  children: [
                    // Header
                    Table(
                      border: TableBorder.all(color: Colors.black, width: 1),
                      columnWidths: {
                        0: const FixedColumnWidth(50.0),
                        1: const FlexColumnWidth(2.0),
                        2: const FixedColumnWidth(120.0),
                        3: const FixedColumnWidth(120.0),
                        4: const FixedColumnWidth(100.0),
                        5: const FixedColumnWidth(120.0),
                        6: const FixedColumnWidth(120.0),
                        7: const FixedColumnWidth(120.0),
                        8: const FixedColumnWidth(80.0),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(
                            color: Colors.blueGrey[100],
                          ),
                          children: [
                            _buildHeaderCell("م"),
                            _buildHeaderCell("اسم المستأجر"),
                            _buildHeaderCell("اسم العقار"),
                            _buildHeaderCell("قيمة الإيجار"),
                            _buildHeaderCell("نوع العقد"),
                            _buildHeaderCell("إجمالي المدفوع"),
                            _buildHeaderCell("إجمالي المتبقي"),
                            _buildHeaderCell("تاريخ انتهاء العقد"),
                            _buildHeaderCell("حذف"),
                          ],
                        ),
                      ],
                    ),
                    // Data
                    Expanded(
                      child: SingleChildScrollView(
                        child: Table(
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1,
                          ),
                          columnWidths: {
                            0: const FixedColumnWidth(50.0),
                            1: const FlexColumnWidth(2.0),
                            2: const FixedColumnWidth(120.0),
                            3: const FixedColumnWidth(120.0),
                            4: const FixedColumnWidth(100.0),
                            5: const FixedColumnWidth(120.0),
                            6: const FixedColumnWidth(120.0),
                            7: const FixedColumnWidth(120.0),
                            8: const FixedColumnWidth(80.0),
                          },
                          children:
                              clients.asMap().entries.map((entry) {
                                final index = entry.key;
                                final client = entry.value;
                                final clientData =
                                    client.data() as Map<String, dynamic>;
                                final endDate =
                                    clientData['leaseEnd'] ?? 'غير محدد';

                                return TableRow(
                                  children: [
                                    _buildDataCell('${index + 1}'),
                                    _buildClickableCell(
                                      clientData['tenantName'] ?? 'غير معروف',
                                      onTap:
                                          () => _navigateToPaymentsPage(
                                            context,
                                            client,
                                          ),
                                    ),
                                    _buildDataCell(
                                      clientData['propertyName'] ?? 'غير معروف',
                                    ),
                                    _buildAmountCell(
                                      '${clientData['periodicPayment'] ?? 0} ر.س',
                                    ),
                                    _buildDataCell(
                                      clientData['contractType'] ?? 'غير محدد',
                                    ),
                                    _buildAmountCell(
                                      '${clientData['totalPaid'] ?? 0} ر.س',
                                    ),
                                    _buildRemainingCell(
                                      '${clientData['totalRemaining'] ?? 0} ر.س',
                                    ),
                                    _buildDataCell(endDate),
                                    _buildActionCell(
                                      icon: Icons.delete,
                                      color: Colors.red,
                                      onPressed:
                                          () => _confirmDeleteClient(
                                            context,
                                            client,
                                          ),
                                    ),
                                  ],
                                );
                              }).toList(),
                        ),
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
            style: const TextStyle(fontSize: 14, fontFamily: 'Amiri'),
          ),
        ),
      ),
    );
  }

  TableCell _buildClickableCell(String text, {required VoidCallback onTap}) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: GestureDetector(
            onTap: onTap,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
                fontFamily: 'Amiri',
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildAmountCell(String amount) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            amount,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.blue,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildRemainingCell(String amount) {
    // استخراج القيمة الرقمية من النص
    final numericValue =
        double.tryParse(amount.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              color: numericValue > 0 ? Colors.red : Colors.black,
              fontFamily: 'Amiri',
              fontWeight:
                  numericValue > 0 ? FontWeight.bold : FontWeight.normal,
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

  Future<void> _confirmDeleteClient(
    BuildContext context,
    DocumentSnapshot client,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text(
                'تأكيد الحذف',
                style: TextStyle(fontFamily: 'Amiri'),
              ),
              content: const Text(
                'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
                style: TextStyle(fontFamily: 'Amiri'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(fontFamily: 'Amiri'),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    'حذف',
                    style: TextStyle(color: Colors.red, fontFamily: 'Amiri'),
                  ),
                ),
              ],
            ),
          ),
    );

    if (confirmed == true) {
      await _deleteClient(client);
    }
  }

  Future<void> _deleteClient(DocumentSnapshot client) async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      final payments = await client.reference.collection('payments').get();
      for (var payment in payments.docs) {
        batch.delete(payment.reference);
      }

      batch.delete(client.reference);

      await batch.commit();
    } catch (e) {
      debugPrint('Error deleting client: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حدث خطأ أثناء حذف العميل: $e',
            style: const TextStyle(fontFamily: 'Amiri'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToPaymentsPage(BuildContext context, DocumentSnapshot client) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ExClientPayment(client: client)),
    );
  }
}
