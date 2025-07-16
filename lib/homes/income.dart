import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:su_hesapey25/homes/income_details.dart';

class Income extends StatefulWidget {
  @override
  _IncomeState createState() => _IncomeState();
}

class _IncomeState extends State<Income> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> incomeData = [];
  bool isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _calculateBuildingIncome();
  }

  Future<void> _calculateBuildingIncome() async {
    setState(() => isLoading = true);
    incomeData.clear();

    try {
      final buildingsSnapshot =
          await _firestore.collection('added_homes').get();
      final buildings =
          buildingsSnapshot.docs.map((doc) {
            return {'id': doc.id, 'name': doc['name'].toString().trim()};
          }).toList();

      final activeClients = await _firestore.collection('added_clients').get();
      final exClients = await _firestore.collection('ex-clients').get();
      final allClients = [...activeClients.docs, ...exClients.docs];

      for (var building in buildings) {
        double totalIncome = 0;
        final buildingClients =
            allClients.where((client) {
              final clientProperty =
                  client['propertyName']?.toString().trim() ?? '';
              return clientProperty == building['name'];
            }).toList();

        for (var client in buildingClients) {
          final paid =
              double.tryParse(client['totalPaid']?.toString() ?? '0') ?? 0;
          final fixed =
              double.tryParse(client['fixedAmounts']?.toString() ?? '0') ?? 0;
          final additional =
              double.tryParse(client['additionalAmounts']?.toString() ?? '0') ??
              0;
          totalIncome += paid + fixed + additional;
        }

        incomeData.add({
          'building': building['name'],
          'income': totalIncome,
          'clientsCount': buildingClients.length,
        });
      }

      incomeData.sort((a, b) => a['building'].compareTo(b['building']));
      setState(() => isLoading = false);
    } catch (e) {
      print('Error calculating income: $e');
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حدث خطأ في حساب الوارد: $e',
            style: TextStyle(fontFamily: 'Amiri'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'وارد العقارات',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _calculateBuildingIncome,
            tooltip: 'تحديث البيانات',
          ),
        ],
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : incomeData.isEmpty
              ? const Center(
                child: Text(
                  'لا توجد بيانات متاحة',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                ),
              )
              : Column(
                children: [
                  // Search field
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'ابحث باسم العقار...',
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
                    child: Column(
                      children: [
                        // Header
                        Table(
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1,
                          ),
                          columnWidths: {
                            0: const FixedColumnWidth(50.0),
                            1: const FlexColumnWidth(2.0),
                            2: const FixedColumnWidth(120.0),
                            3: const FixedColumnWidth(150.0),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(
                                color: Colors.blueGrey[100],
                              ),
                              children: [
                                _buildHeaderCell("م"),
                                _buildHeaderCell("اسم العقار"),
                                _buildHeaderCell("عدد العملاء"),
                                _buildHeaderCell("إجمالي الوارد"),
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
                                3: const FixedColumnWidth(150.0),
                              },
                              children:
                                  incomeData
                                      .where((data) {
                                        if (_searchQuery.isEmpty) return true;
                                        return data['building']
                                            .toString()
                                            .toLowerCase()
                                            .contains(_searchQuery);
                                      })
                                      .toList()
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                        final index = entry.key;
                                        final data = entry.value;

                                        return TableRow(
                                          children: [
                                            _buildDataCell('${index + 1}'),
                                            _buildClickableCell(
                                              data['building'],
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder:
                                                        (
                                                          context,
                                                        ) => IncomeDetails(
                                                          buildingName:
                                                              data['building'],
                                                        ),
                                                  ),
                                                );
                                              },
                                            ),
                                            _buildDataCell(
                                              data['clientsCount'].toString(),
                                            ),
                                            _buildIncomeCell(data['income']),
                                          ],
                                        );
                                      })
                                      .toList(),
                            ),
                          ),
                        ),
                      ],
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
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Amiri',
            ),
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
                // decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildIncomeCell(double amount) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            '${amount.toStringAsFixed(2)} ر.س',
            style: TextStyle(
              fontSize: 14,
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontFamily: 'Amiri',
            ),
          ),
        ),
      ),
    );
  }
}
