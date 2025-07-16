import 'package:flutter/material.dart';
import 'package:su_hesapey25/screens.dart/sold_IDs.dart';
import 'package:su_hesapey25/screens.dart/sold_cars_screen.dart';
import 'package:su_hesapey25/screens.dart/sold_homes.dart';
import 'package:su_hesapey25/screens.dart/sold_phones.dart';

class Go_Sold extends StatelessWidget {
  const Go_Sold({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة المبيعات',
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
        child: Column(
          children: [
            _buildCard(
              context,
              title: 'السيارات المباعة ',
              icon: Icons.car_rental,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SoldCarsScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'العقارات المباعة',
              icon: Icons.home,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SoldHomes()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'الجوالات المباعة',
              icon: Icons.phone_android,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SoldPhones()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'البطاقات المباعة',
              icon: Icons.list,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SoldIds()),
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
              Icon(icon, size: 40, color: Colors.blue.shade800),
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
