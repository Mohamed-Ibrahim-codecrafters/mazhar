import 'package:flutter/material.dart';
import 'package:su_hesapey25/screens.dart/ExpiredInstallmentsCustomersScreen.dart';
import 'package:su_hesapey25/screens.dart/InstallmentCustomersScreen.dart';
import 'package:su_hesapey25/screens.dart/M_installments.dart';
import 'package:su_hesapey25/screens.dart/installment_import.dart';
import 'package:su_hesapey25/screens.dart/installment_unpaid_import.dart';
import 'package:su_hesapey25/screens.dart/installments_screen.dart';

class Go_installment extends StatelessWidget {
  const Go_installment({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة الأقساط',
          style: TextStyle(
            color: Colors.yellow,
            fontFamily: 'Amiri',
            fontSize: 30,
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
              title: 'إضافة عميل قسط جديد',
              icon: Icons.person_add,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InstallmentsScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عملاء الأقساط الجارية',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InstallmentCustomersScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عملاء الأقساط المنتهية',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Expiredinstallmentscustomersscreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عملاء الأقساط المتعثرة',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MInstallmentCustomersScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'الوارد من الاقساط',
              icon: Icons.money,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InstallmentImport()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'الأقساط غير المسددة',
              icon: Icons.money_off,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const InstallmentUnpaidImport(),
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
