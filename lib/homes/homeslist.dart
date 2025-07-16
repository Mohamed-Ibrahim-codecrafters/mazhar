import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:su_hesapey25/homes/go_home_clients.dart';

class HomesListPage extends StatefulWidget {
  const HomesListPage({super.key});

  @override
  State<HomesListPage> createState() => _HomesListPageState();
}

class _HomesListPageState extends State<HomesListPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'قائمة العقارات',
      //     style: TextStyle(
      //       fontSize: 30,
      //       color: Colors.yellow,
      //       fontFamily: 'Amiri',
      //     ),
      //   ),
      //   backgroundColor: const Color(0xFF1E3A8A),
      //   iconTheme: const IconThemeData(color: Colors.white),
      // ),
      body: Column(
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
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('added_homes')
                      .orderBy('timestamp', descending: false)
                      .snapshots(),
              builder: (context, homesSnapshot) {
                if (homesSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!homesSnapshot.hasData ||
                    homesSnapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد عقارات مسجلة بعد',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                return StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('added_clients')
                          .snapshots(),
                  builder: (context, activeClientsSnapshot) {
                    if (activeClientsSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return StreamBuilder<QuerySnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('ex-clients')
                              .snapshots(),
                      builder: (context, exClientsSnapshot) {
                        if (exClientsSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final activeClients =
                            activeClientsSnapshot.data?.docs ?? [];
                        final exClients = exClientsSnapshot.data?.docs ?? [];

                        return FutureBuilder<List<Map<String, dynamic>>>(
                          future: _fetchExpensesData(),
                          builder: (context, expensesSnapshot) {
                            if (expensesSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            return FutureBuilder<List<Map<String, dynamic>>>(
                              future: _fetchIncomeData(
                                activeClients,
                                exClients,
                              ),
                              builder: (context, incomeSnapshot) {
                                if (incomeSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                final expensesData =
                                    expensesSnapshot.data ?? [];
                                final incomeData = incomeSnapshot.data ?? [];

                                // حساب الإجماليات
                                double totalExpenses = expensesData
                                    .fold<double>(
                                      0,
                                      (sum, item) =>
                                          sum +
                                          (item['totalExpenses'] as double),
                                    );
                                double totalIncome = incomeData.fold<double>(
                                  0,
                                  (sum, item) =>
                                      sum + (item['income'] as double),
                                );
                                double netValue = totalIncome - totalExpenses;

                                return Column(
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
                                        2: const FixedColumnWidth(150.0),
                                        3: const FixedColumnWidth(150.0),
                                        4: const FixedColumnWidth(150.0),
                                        5: const FixedColumnWidth(150.0),
                                        6: const FixedColumnWidth(150.0),
                                        7: const FixedColumnWidth(150.0),
                                      },
                                      children: [
                                        TableRow(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey[100],
                                          ),
                                          children: [
                                            _buildHeaderCell("م"),
                                            _buildHeaderCell("اسم العقار"),
                                            _buildHeaderCell(
                                              "المستأجرين الجاريين",
                                            ),
                                            _buildHeaderCell(
                                              "المستأجرين المنتهيين",
                                            ),
                                            _buildHeaderCell("الوحدات الفارغة"),
                                            _buildHeaderCell("المصروفات"),
                                            _buildHeaderCell("الوارد"),
                                            _buildHeaderCell("الصافي"),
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
                                            2: const FixedColumnWidth(150.0),
                                            3: const FixedColumnWidth(150.0),
                                            4: const FixedColumnWidth(150.0),
                                            5: const FixedColumnWidth(150.0),
                                            6: const FixedColumnWidth(150.0),
                                            7: const FixedColumnWidth(150.0),
                                          },
                                          children:
                                              homesSnapshot.data!.docs
                                                  .where((homeDoc) {
                                                    if (_searchQuery.isEmpty) {
                                                      return true;
                                                    }
                                                    final homeData =
                                                        homeDoc.data()
                                                            as Map<
                                                              String,
                                                              dynamic
                                                            >;
                                                    return homeData['name']
                                                        .toString()
                                                        .toLowerCase()
                                                        .contains(_searchQuery);
                                                  })
                                                  .toList()
                                                  .asMap()
                                                  .entries
                                                  .map((entry) {
                                                    final index = entry.key;
                                                    final homeDoc = entry.value;
                                                    final homeData =
                                                        homeDoc.data()
                                                            as Map<
                                                              String,
                                                              dynamic
                                                            >;
                                                    final homeName =
                                                        homeData['name']
                                                            as String;
                                                    final totalUnits =
                                                        homeData['units']
                                                            as int;

                                                    final activeTenantCount =
                                                        activeClients.where((
                                                          clientDoc,
                                                        ) {
                                                          final clientData =
                                                              clientDoc.data()
                                                                  as Map<
                                                                    String,
                                                                    dynamic
                                                                  >;
                                                          return clientData['propertyName'] ==
                                                              homeName;
                                                        }).length;

                                                    final exTenantCount =
                                                        exClients.where((
                                                          clientDoc,
                                                        ) {
                                                          final clientData =
                                                              clientDoc.data()
                                                                  as Map<
                                                                    String,
                                                                    dynamic
                                                                  >;
                                                          return clientData['propertyName'] ==
                                                              homeName;
                                                        }).length;

                                                    final vacantUnits =
                                                        totalUnits -
                                                        activeTenantCount;

                                                    final propertyExpenses =
                                                        expensesData.firstWhere(
                                                          (expense) =>
                                                              expense['name'] ==
                                                              homeName,
                                                          orElse:
                                                              () => {
                                                                'totalExpenses':
                                                                    0.0,
                                                              },
                                                        );

                                                    final propertyIncome =
                                                        incomeData.firstWhere(
                                                          (income) =>
                                                              income['building'] ==
                                                              homeName,
                                                          orElse:
                                                              () => {
                                                                'income': 0.0,
                                                              },
                                                        );

                                                    final netPropertyValue =
                                                        (propertyIncome['income']
                                                            as double) -
                                                        (propertyExpenses['totalExpenses']
                                                            as double);

                                                    return TableRow(
                                                      children: [
                                                        _buildDataCell(
                                                          '${index + 1}',
                                                        ),
                                                        _buildClickableCell(
                                                          homeName,
                                                          onTap: () {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (
                                                                      context,
                                                                    ) => GoHomeClients(
                                                                      propertyName:
                                                                          homeName,
                                                                    ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                        _buildDataCell(
                                                          activeTenantCount
                                                              .toString(),
                                                        ),
                                                        _buildDataCell(
                                                          exTenantCount
                                                              .toString(),
                                                        ),
                                                        _buildDataCell(
                                                          vacantUnits
                                                              .toString(),
                                                          isVacant: true,
                                                        ),
                                                        _buildAmountCell(
                                                          (propertyExpenses['totalExpenses']
                                                                  as double)
                                                              .toStringAsFixed(
                                                                2,
                                                              ),
                                                          isExpense: true,
                                                        ),
                                                        _buildAmountCell(
                                                          (propertyIncome['income']
                                                                  as double)
                                                              .toStringAsFixed(
                                                                2,
                                                              ),
                                                          isIncome: true,
                                                        ),
                                                        _buildNetValueCell(
                                                          netPropertyValue,
                                                        ),
                                                      ],
                                                    );
                                                  })
                                                  .toList(),
                                        ),
                                      ),
                                    ),
                                    // Totals row
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        border: Border(
                                          top: BorderSide(
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _buildTotalItem(
                                            'إجمالي المصروفات',
                                            totalExpenses.toStringAsFixed(2),
                                            Colors.red,
                                          ),
                                          _buildTotalItem(
                                            'إجمالي الوارد',
                                            totalIncome.toStringAsFixed(2),
                                            Colors.green,
                                          ),
                                          _buildTotalItem(
                                            'الصافي',
                                            netValue.toStringAsFixed(2),
                                            netValue >= 0
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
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

  TableCell _buildDataCell(String text, {bool isVacant = false}) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isVacant && text != '0' ? Colors.red : Colors.black,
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

  TableCell _buildAmountCell(
    String amount, {
    bool isExpense = false,
    bool isIncome = false,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Container(
            // padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            // decoration: BoxDecoration(
            //   color: isExpense
            //       ? Colors.red.withOpacity(0.1)
            //       : isIncome
            //       ? Colors.green.withOpacity(0.1)
            //       : null,
            //   borderRadius: BorderRadius.circular(20),
            //   border: Border.all(
            //     color: isExpense
            //         ? Colors.red
            //         : isIncome
            //         ? Colors.green
            //         : Colors.grey,
            //   ),
            // ),
            child: Text(
              '$amount ر.س',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color:
                    isExpense
                        ? Colors.red
                        : isIncome
                        ? Colors.green
                        : Colors.black,
                fontSize: 14,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildNetValueCell(double value) {
    final isPositive = value >= 0;
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            // decoration: BoxDecoration(
            //   color: isPositive
            //       ? Colors.green.withOpacity(0.1)
            //       : Colors.red.withOpacity(0.1),
            //   borderRadius: BorderRadius.circular(20),
            //   border: Border.all(color: isPositive ? Colors.green : Colors.red),
            // ),
            child: Text(
              '${value.toStringAsFixed(2)} ر.س',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isPositive ? Colors.green : Colors.red,
                fontSize: 14,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTotalItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
            fontFamily: 'Amiri',
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color),
          ),
          child: Text(
            '$value ر.س',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
              fontFamily: 'Amiri',
            ),
          ),
        ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _fetchExpensesData() async {
    final propertiesSnapshot =
        await FirebaseFirestore.instance.collection('added_homes').get();

    if (propertiesSnapshot.docs.isEmpty) return [];

    final List<Map<String, dynamic>> result = [];

    for (final propertyDoc in propertiesSnapshot.docs) {
      final propertyName = propertyDoc['name'] as String;

      final expensesSnapshot =
          await FirebaseFirestore.instance
              .collection('expenses')
              .where('property', isEqualTo: propertyName)
              .get();

      double totalExpenses = 0;
      for (final expenseDoc in expensesSnapshot.docs) {
        totalExpenses += (expenseDoc['amount'] as num).toDouble();
      }

      result.add({'name': propertyName, 'totalExpenses': totalExpenses});
    }

    return result;
  }

  Future<List<Map<String, dynamic>>> _fetchIncomeData(
    List<QueryDocumentSnapshot> activeClients,
    List<QueryDocumentSnapshot> exClients,
  ) async {
    final buildingsSnapshot =
        await FirebaseFirestore.instance.collection('added_homes').get();
    final buildings =
        buildingsSnapshot.docs.map((doc) {
          return {'id': doc.id, 'name': doc['name'].toString().trim()};
        }).toList();

    final List<Map<String, dynamic>> result = [];

    for (var building in buildings) {
      double totalIncome = 0;
      final allClients = [...activeClients, ...exClients];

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

      result.add({'building': building['name'], 'income': totalIncome});
    }

    return result;
  }
}
