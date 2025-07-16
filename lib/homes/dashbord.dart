import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Dashbord extends StatelessWidget {
  const Dashbord({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double childAspectRatio = screenWidth < 400
        ? 1.1
        : screenWidth < 600
        ? 1.3
        : 1.5;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5FA),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<Map<String, dynamic>>(
                stream: _fetchDashboardData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final data =
                      snapshot.data ??
                      {
                        'homesCount': '0',
                        'totalExpenses': '0',
                        'activeClients': '0',
                        'exClients': '0',
                      };

                  return GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: childAspectRatio,
                    children: [
                      // عدد العقارات
                      _buildDashboardCard(
                        'عدد العقارات',
                        Icons.home,
                        Colors.black,
                        const Color(0xFF1E3A8A),
                        value: data['homesCount'].toString(),
                      ),

                      // إجمالي المصروفات
                      _buildDashboardCard(
                        'إجمالي المصروفات',
                        Icons.money,
                        Colors.black,
                        const Color.fromARGB(255, 53, 108, 56),
                        value: '${data['totalExpenses']} ر.س',
                      ),

                      // المستأجرين الجاريين
                      _buildDashboardCard(
                        'المستأجرين الجاريين',
                        Icons.people,
                        Colors.black,
                        const Color.fromARGB(255, 166, 103, 9),
                        value: data['activeClients'].toString(),
                      ),

                      // المستأجرين المنتهيين
                      _buildDashboardCard(
                        'المستأجرين المنتهيين',
                        Icons.people_outline,
                        Colors.black,
                        const Color.fromARGB(255, 115, 44, 128),
                        value: data['exClients'].toString(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Stream<Map<String, dynamic>> _fetchDashboardData() async* {
    final homesStream = FirebaseFirestore.instance
        .collection('added_homes')
        .snapshots();
    final expensesStream = FirebaseFirestore.instance
        .collection('expenses')
        .snapshots();
    final activeClientsStream = FirebaseFirestore.instance
        .collection('added_clients')
        .snapshots();
    final exClientsStream = FirebaseFirestore.instance
        .collection('ex-clients')
        .snapshots();

    await for (final _ in homesStream) {
      final homesSnapshot = await FirebaseFirestore.instance
          .collection('added_homes')
          .get();
      final expensesSnapshot = await FirebaseFirestore.instance
          .collection('expenses')
          .get();
      final activeClientsSnapshot = await FirebaseFirestore.instance
          .collection('added_clients')
          .get();
      final exClientsSnapshot = await FirebaseFirestore.instance
          .collection('ex-clients')
          .get();

      // حساب إجمالي المصروفات
      double totalExpenses = 0;
      for (final doc in expensesSnapshot.docs) {
        final amount = double.tryParse(doc['amount'].toString()) ?? 0;
        totalExpenses += amount;
      }

      yield {
        'homesCount': homesSnapshot.size,
        'totalExpenses': formatNumber(totalExpenses),
        'activeClients': activeClientsSnapshot.size,
        'exClients': exClientsSnapshot.size,
      };
    }
  }

  Widget _buildDashboardCard(
    String title,
    IconData icon,
    Color startColor,
    Color endColor, {
    required String value,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: startColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 30, color: Colors.white),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontFamily: 'Amiri',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String formatNumber(dynamic value) {
    try {
      final number = value is num
          ? value
          : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }
}
