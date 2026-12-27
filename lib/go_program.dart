import 'package:flutter/material.dart';
import 'package:su_hesapey25/homes/homes_splash.dart';
import 'package:su_hesapey25/installments_splash.dart';

class GoProgram extends StatelessWidget {
  const GoProgram({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          ' TIBR | تِبْر ',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent, // شفافية الخلفية الأصلية
        elevation: 0, // لإزالة الظل إن أردت
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color.fromARGB(255, 64, 63, 58),
                Colors.black,
                Color.fromARGB(255, 8, 31, 95),
                Color.fromARGB(255, 38, 79, 136),
                Color.fromARGB(255, 66, 60, 17), // لون إضافي للتدرج
              ],
            ),
          ),
        ),
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromARGB(255, 64, 63, 58),
              Colors.black,
              Color.fromARGB(255, 8, 31, 95),
              Color.fromARGB(255, 38, 79, 136),
              Color.fromARGB(255, 238, 234, 203),
            ],
          ),
        ),
        child: Center(
          child: GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            padding: const EdgeInsets.all(24),
            children: [
              _customCard(
                context,
                title: 'إدارة الأقساط',
                icon: Icons.payments_outlined,
                gradientColors: [Colors.black, Color.fromARGB(255, 17, 35, 83)],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InstallmentsSplash(),
                    ),
                  );
                },
              ),
              _customCard(
                context,
                title: 'إدارة العقارات',
                icon: Icons.house_sharp,
                gradientColors: [
                  Colors.black,
                  const Color.fromARGB(255, 57, 20, 63),
                ],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => HomesSplash()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
