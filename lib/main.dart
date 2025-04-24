import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:su_hesapey25/firebase_options.dart';
import 'package:su_hesapey25/splash.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:window_manager/window_manager.dart' as wm; // استخدام alias

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة window_manager إذا كنت على Windows
  if (!kIsWeb && Platform.isWindows) {
    await wm.windowManager.ensureInitialized();
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb && Platform.isWindows) {
    await _setLargeWindow();
  }

  runApp(const Hesapey());
}

Future<void> _setLargeWindow() async {
  try {
    await wm.windowManager.setFullScreen(false); // إيقاف ملء الشاشة
    // await wm.windowManager.setSize(const Size(1200, 800)); // تعيين حجم النافذة
    // await wm.windowManager.setAlignment(wm.Alignment.center); // ✅ التوسيط باستخدام Alignment الصحيح
    await wm.windowManager.setResizable(true); // السماح بتغيير الحجم
    await wm.windowManager.maximize(); // تكبير النافذة
  } catch (e) {
    print('تعذر ضبط وضع الشاشة الكبيرة: $e');
  }
}

class Hesapey extends StatelessWidget {
  const Hesapey({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('ar', 'AE'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'AE')],
      debugShowCheckedModeBanner: false,
      title: 'حسابى',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Tajawal',
        textTheme: const TextTheme().apply(
          bodyColor: Colors.black,
          displayColor: Colors.black,
          fontFamily: 'Tajawal',
        ),
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: Splash(),
      ),
    );
  }
}
