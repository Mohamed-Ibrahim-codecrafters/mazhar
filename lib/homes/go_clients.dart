import 'package:flutter/material.dart';
import 'package:su_hesapey25/homes/clientslist.dart';
import 'package:su_hesapey25/homes/ex_clientslist.dart';

class Go_Clients extends StatelessWidget {
  const Go_Clients({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text(
      //     'إدارة المستاجرين',
      //     style: TextStyle(color: Colors.white, fontSize: 24),
      //   ),
      //   backgroundColor: Color(0xFF1E3A8A),
      //   centerTitle: true,
      //   // leading: const BackButton(color: Colors.white),
      // ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCard(
              context,
              title: 'العملاء الجاريين',
              icon: Icons.person,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ClientListPage()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildCard(
              context,
              title: 'العملاء المنتهيين',
              icon: Icons.reduce_capacity_sharp,

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ExClientslist()),
                );
              },
            ),
            // _buildCard(
            //   context,
            //   title: 'بحث عن عميل',
            //   icon: Icons.list_alt,
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => ClientListPage()),
            //     );
            //   },
            // ),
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
                    fontSize: 20,
                    fontFamily: 'Amiri',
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
