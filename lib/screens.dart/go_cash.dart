import 'package:flutter/material.dart';
import 'package:su_hesapey25/screens.dart/cash_operations.dart';
import 'package:su_hesapey25/screens.dart/cash_screen.dart';

class Go_Cash extends StatelessWidget {
  const Go_Cash({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة النقدى ',
          style: TextStyle(
            fontFamily: 'Amiri',
            color: Colors.yellow,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCard(
              context,
              title: 'اضافة عملية نقدى جديدة ',
              icon: Icons.car_rental,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CashScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'قائمة عمليات النقدى المسجلة  ',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CashOperations()),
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
