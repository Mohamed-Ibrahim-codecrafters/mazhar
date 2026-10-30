import 'package:flutter/material.dart';
import 'package:su_hesapey25/screens.dart/Expired_grce_customer.dart';
import 'package:su_hesapey25/screens.dart/MGraceCustomer.dart';
import 'package:su_hesapey25/screens.dart/grace_customer.dart';
import 'package:su_hesapey25/screens.dart/grace_import.dart';
import 'package:su_hesapey25/screens.dart/grace_unpaid_import.dart';
import 'package:su_hesapey25/screens.dart/grace_period_screen.dart';

class Go_grace extends StatelessWidget {
  const Go_grace({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة المهلة الجارية',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildCard(
              context,
              title: 'إضافة عميل مهلة جديد',
              icon: Icons.person_add,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GracePeriodScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عملاء المهلة الجارية',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GraceCustomer()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عملاء المهلة المنتهية',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ExpiredGrceCustomer(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عملاء المهلة المتعثرة',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MGraceCustomer()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'الوارد من المهلة',
              icon: Icons.money,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GraceImport()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'المهلة غير المسددة',
              icon: Icons.money_off,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GraceUnpaidImport(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: Row(
            children: [
              Icon(icon, size: 50, color: Colors.blue.shade800),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
