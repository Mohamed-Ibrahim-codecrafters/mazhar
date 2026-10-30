import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/dashboard_screen.dart';
import 'package:su_hesapey25/go_program.dart';

import 'package:su_hesapey25/login.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // تغيير لون شريط الحالة (Status Bar)
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    // إنشاء Animation للتحكم في الظهور التدريجي
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    // الانتقال للـ Dashboard بعد 3.5 ثوانٍ
    Future.delayed(const Duration(seconds: 4), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder:
              // (context, animation, secondaryAnimation) => DashboardScreen(),
              (context, animation, secondaryAnimation) => LoginScreen(),
          // (context, animation, secondaryAnimation) => GoProgram(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Color.fromARGB(255, 17, 35, 83)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Spacer(),

            // صورة اللوجو مع Animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: Center(
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 75,
                    backgroundImage:
                    //  AssetImage('images/Hesapey.png'),
                    AssetImage('images/logo.jpg'),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),

            // اسم التطبيق مع Animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  Text(
                    'المزهر',
                    style: TextStyle(
                      fontSize: 45,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Amiri',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'الإدارة المالية بكل سهولة',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                      fontFamily: 'Amiri',
                    ),
                  ),
                ],
              ),
            ),

            Spacer(),

            // مؤشر تحميل أنيق
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),

            SizedBox(height: 20),

            // اسم الشركة + رقم الهاتف
            FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  // SizedBox(height: 8),
                  // Text(
                  //   ' تنفيذ ',
                  //   style: TextStyle(
                  //     fontSize: 28,
                  //     fontWeight: FontWeight.bold,
                  //     color: Colors.yellow,
                  //     fontFamily: 'Amiri',
                  //   ),
                  // ),
                  SizedBox(height: 8),
                  Text(
                    'CodeCrafters',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Amiri',
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '201557069620+',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.yellow,
                      fontFamily: 'Amiri',
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
