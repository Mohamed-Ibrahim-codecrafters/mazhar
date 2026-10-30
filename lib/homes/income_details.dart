import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class IncomeDetails extends StatefulWidget {
  final String buildingName;

  const IncomeDetails({Key? key, required this.buildingName}) : super(key: key);

  @override
  _BuildingIncomeDetailsState createState() => _BuildingIncomeDetailsState();
}

class _BuildingIncomeDetailsState extends State<IncomeDetails> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Map<int, Map<int, double>> yearlyMonthlyPayments = {};
  Map<int, double> yearlyTotals = {};
  bool isLoading = true;
  double totalOverall = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchPaymentData();
  }

  Future<void> _fetchPaymentData() async {
    try {
      final Map<int, Map<int, double>> tempYearlyMonthlyPayments = {};
      final Map<int, double> tempYearlyTotals = {};
      double tempOverallTotal = 0.0;

      final collections = ['added_clients', 'ex-clients'];

      for (final collection in collections) {
        final customersSnapshot =
            await _firestore
                .collection(collection)
                .where('propertyName', isEqualTo: widget.buildingName)
                .get();

        for (final customerDoc in customersSnapshot.docs) {
          final paymentsSnapshot =
              await _firestore
                  .collection(collection)
                  .doc(customerDoc.id)
                  .collection('payments')
                  .get();

          for (final paymentDoc in paymentsSnapshot.docs) {
            final paymentData = paymentDoc.data();
            final paymentAmount =
                (paymentData['paidAmount'] as num?)?.toDouble() ?? 0;

            // استخدام تاريخ السداد إذا كان موجوداً، وإلا استخدام تاريخ الإنشاء
            DateTime? paymentDate;

            // المحاولة الأولى: استخدام paymentDate إذا كان موجوداً
            if (paymentData['paymentDate'] is Timestamp) {
              paymentDate = (paymentData['paymentDate'] as Timestamp).toDate();
            } else if (paymentData['paymentDate'] is String) {
              try {
                paymentDate = DateTime.parse(
                  paymentData['paymentDate'] as String,
                );
              } catch (e) {
                print(
                  'Error parsing payment date: ${paymentData['paymentDate']}',
                );
              }
            }

            // المحاولة الثانية: إذا لم يكن paymentDate موجوداً، نستخدم createdAt
            if (paymentDate == null && paymentData['createdAt'] is Timestamp) {
              paymentDate = (paymentData['createdAt'] as Timestamp).toDate();
            }

            // المحاولة الثالثة: إذا لم يكن أي منهما موجوداً، نستخدم التاريخ الحالي
            paymentDate ??= DateTime.now();

            if (paymentAmount > 0) {
              final year = paymentDate.year;
              final month = paymentDate.month;

              if (!tempYearlyMonthlyPayments.containsKey(year)) {
                tempYearlyMonthlyPayments[year] = {};
                for (int m = 1; m <= 12; m++) {
                  tempYearlyMonthlyPayments[year]![m] = 0.0;
                }
                tempYearlyTotals[year] = 0.0;
              }

              tempYearlyMonthlyPayments[year]![month] =
                  (tempYearlyMonthlyPayments[year]![month] ?? 0.0) +
                  paymentAmount;
              tempYearlyTotals[year] =
                  (tempYearlyTotals[year] ?? 0.0) + paymentAmount;
              tempOverallTotal += paymentAmount;
            }
          }
        }
      }

      // ترتيب السنوات
      final sortedYears = tempYearlyMonthlyPayments.keys.toList()..sort();

      // إنشاء خرائط مرتبة
      final Map<int, Map<int, double>> sortedYearlyMonthlyPayments = {};
      final Map<int, double> sortedYearlyTotals = {};

      for (final year in sortedYears) {
        sortedYearlyMonthlyPayments[year] = tempYearlyMonthlyPayments[year]!;
        sortedYearlyTotals[year] = tempYearlyTotals[year]!;
      }

      setState(() {
        yearlyMonthlyPayments = sortedYearlyMonthlyPayments;
        yearlyTotals = sortedYearlyTotals;
        totalOverall = tempOverallTotal;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')));
    }
  }

  DateTime? _getPaymentDate(Map<String, dynamic> paymentData) {
    if (paymentData['paymentDate'] is Timestamp) {
      return (paymentData['paymentDate'] as Timestamp).toDate();
    } else if (paymentData['paymentDate'] is String) {
      try {
        return DateTime.parse(paymentData['paymentDate'] as String);
      } catch (e) {
        print('Error parsing payment date: ${paymentData['paymentDate']}');
        return null;
      }
    }
    return null;
  }

  void _addPaymentToReport(
    Map<int, Map<int, double>> yearlyPayments,
    Map<int, double> yearlyTotals,
    double amount,
    DateTime paymentDate,
    String paymentType,
  ) {
    final year = paymentDate.year;
    final month = paymentDate.month;

    if (!yearlyPayments.containsKey(year)) {
      yearlyPayments[year] = {};
      for (int m = 1; m <= 12; m++) {
        yearlyPayments[year]![m] = 0.0;
      }
      yearlyTotals[year] = 0.0;
    }

    yearlyPayments[year]![month] =
        (yearlyPayments[year]![month] ?? 0.0) + amount;
    yearlyTotals[year] = (yearlyTotals[year] ?? 0.0) + amount;

    print('تم إضافة $paymentType بقيمة $amount لشهر $month سنة $year');
  }

  void _addFixedOrAdditionalAmount(
    Map<int, Map<int, double>> yearlyMonthlyPayments,
    Map<int, double> yearlyTotals,
    double amount,
    String? dateStr,
    String type,
  ) {
    if (dateStr == null || dateStr.isEmpty) return;

    try {
      final date = DateTime.parse(dateStr);
      final year = date.year;
      final month = date.month;

      if (!yearlyMonthlyPayments.containsKey(year)) {
        yearlyMonthlyPayments[year] = {};
        for (int m = 1; m <= 12; m++) {
          yearlyMonthlyPayments[year]![m] = 0.0;
        }
        yearlyTotals[year] = 0.0;
      }

      yearlyMonthlyPayments[year]![month] =
          (yearlyMonthlyPayments[year]![month] ?? 0.0) + amount;
      yearlyTotals[year] = (yearlyTotals[year] ?? 0.0) + amount;

      print('تم إضافة $type بقيمة $amount لشهر $month سنة $year');
    } catch (e) {
      print('خطأ في معالجة $type: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'وارد ${widget.buildingName}',
          style: TextStyle(
            fontSize: 25,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        centerTitle: true,
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  children: [
                    // بطاقة الإجمالي الكلي
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.blue.shade800,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الإجمالي الكلي',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            NumberFormat('#,###').format(totalOverall),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // منطقة المحتوى الرئيسية
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // جدول إجمالي السنوات (الجانب الأيسر)
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: SingleChildScrollView(
                                child: DataTable(
                                  columnSpacing: 20,
                                  horizontalMargin: 10,
                                  headingRowHeight: 60,
                                  dataRowHeight: 50,
                                  headingTextStyle: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                  dataTextStyle: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  columns: const [
                                    DataColumn(label: Text('العام')),
                                    DataColumn(
                                      label: Text('الإجمالي'),
                                      numeric: true,
                                    ),
                                  ],
                                  rows:
                                      yearlyTotals.entries.map((entry) {
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              Text(entry.key.toString()),
                                            ),
                                            DataCell(
                                              Text(
                                                NumberFormat(
                                                  '#,###',
                                                ).format(entry.value),
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // منطقة الجداول القابلة للتمرير (الجانب الأيمن)
                          Expanded(
                            flex: 7,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    // جداول السنوات
                                    ...yearlyMonthlyPayments.entries.map((
                                      yearEntry,
                                    ) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 16.0,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey.shade300,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              // عنوان السنة
                                              Container(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                        topLeft:
                                                            Radius.circular(8),
                                                        topRight:
                                                            Radius.circular(8),
                                                      ),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'سنة ${yearEntry.key}',
                                                      style: const TextStyle(
                                                        fontSize: 20,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      'الإجمالي: ${NumberFormat('#,###').format(yearlyTotals[yearEntry.key] ?? 0)}',
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // جدول بيانات الأشهر
                                              SingleChildScrollView(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                child: DataTable(
                                                  columnSpacing: 100,
                                                  horizontalMargin: 10,
                                                  headingRowHeight: 100,
                                                  dataRowHeight: 40,
                                                  headingTextStyle:
                                                      const TextStyle(
                                                        fontSize: 25,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                  dataTextStyle:
                                                      const TextStyle(
                                                        fontSize: 30,
                                                        color: Colors.green,
                                                      ),
                                                  columns: const [
                                                    DataColumn(
                                                      label: Text(
                                                        'الشهر',
                                                        style: TextStyle(
                                                          fontSize: 30,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ),
                                                    DataColumn(
                                                      label: Text(
                                                        'المبلغ',
                                                        style: TextStyle(
                                                          fontSize: 30,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.green,
                                                        ),
                                                      ),
                                                      numeric: true,
                                                    ),
                                                  ],
                                                  rows:
                                                      yearEntry.value.entries.map((
                                                        monthEntry,
                                                      ) {
                                                        return DataRow(
                                                          cells: [
                                                            DataCell(
                                                              Text(
                                                                monthEntry.key
                                                                    .toString(),
                                                                style: TextStyle(
                                                                  fontSize: 25,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color:
                                                                      Colors
                                                                          .purple
                                                                          .shade900,
                                                                ),
                                                              ),
                                                            ),
                                                            DataCell(
                                                              Text(
                                                                NumberFormat(
                                                                  '#,###',
                                                                ).format(
                                                                  monthEntry
                                                                      .value,
                                                                ),
                                                                style: TextStyle(
                                                                  fontSize: 25,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color:
                                                                      Colors
                                                                          .green
                                                                          .shade900,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        );
                                                      }).toList(),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchPaymentData,
        child: const Icon(Icons.refresh, size: 30),
        backgroundColor: Colors.blue.shade800,
      ),
    );
  }
}
