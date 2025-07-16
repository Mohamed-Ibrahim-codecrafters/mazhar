import 'package:flutter/material.dart';
import 'package:su_hesapey25/homes/addhome.dart';
import 'package:su_hesapey25/homes/edithomes.dart';
import 'package:su_hesapey25/homes/income.dart';

class Go_Homes extends StatelessWidget {
  const Go_Homes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text(
      //     'إدارة العقارات',
      //     style: TextStyle(color: Colors.white, fontSize: 24),
      //   ),
      //   backgroundColor: Colors.blue.shade800,
      //   centerTitle: true,
      //   // leading: const BackButton(color: Colors.white),
      // ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCard(
              context,
              title: 'اضافة عقار',
              icon: Icons.add_home,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddHometyPage()),
                );
              },
            ),
            _buildCard(
              context,
              title: 'الوارد',
              icon: Icons.monetization_on_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Income()),
                );
              },
            ),
            _buildCard(
              context,
              title: 'حذف / تعديل',
              icon: Icons.report_gmailerrorred_rounded,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Edithomes()),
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
