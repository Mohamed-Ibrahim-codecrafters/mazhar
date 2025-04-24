// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:flutter/material.dart';
// // import 'package:su_hesapey25/dashboard_screen.dart';
// // import 'register.dart';

// // class LoginScreen extends StatefulWidget {
// //   const LoginScreen({Key? key}) : super(key: key);

// //   @override
// //   _LoginScreenState createState() => _LoginScreenState();
// // }

// // class _LoginScreenState extends State<LoginScreen> {
// //   final TextEditingController _emailController = TextEditingController();
// //   final TextEditingController _passwordController = TextEditingController();
// //   final FirebaseAuth _auth = FirebaseAuth.instance;
// //   String? _errorMessage; // سيتم تخزين رسالة الخطأ هنا

// //   void _login() async {
// //     String email = _emailController.text;
// //     String password = _passwordController.text;

// //     // إعادة تعيين رسالة الخطأ عند كل محاولة
// //     setState(() {
// //       _errorMessage = null;
// //     });

// //     if (email.isEmpty || password.isEmpty) {
// //       setState(() {
// //         _errorMessage = "الرجاء إدخال جميع الحقول";
// //       });
// //       return;
// //     }

// //     try {
// //       UserCredential userCredential = await _auth.signInWithEmailAndPassword(
// //         email: email,
// //         password: password,
// //       );

// //       if (userCredential.user != null) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text("تم تسجيل الدخول بنجاح!"),
// //             backgroundColor: Colors.green,
// //           ),
// //         );
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(builder: (context) => const DashboardScreen()),
// //         );
// //       }
// //     } on FirebaseAuthException catch (e) {
// //       String errorMessage;
// //       if (e.code == 'user-not-found') {
// //         errorMessage = 'المستخدم غير موجود';
// //       } else if (e.code == 'wrong-password') {
// //         errorMessage = 'كلمة المرور خاطئة';
// //       } else {
// //         errorMessage = 'فشل تسجيل الدخول';
// //       }

// //       setState(() {
// //         _errorMessage = errorMessage;
// //       });
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.white,
// //       appBar: AppBar(
// //         title: const Text(
// //           "تسجيل الدخول",
// //           style: TextStyle(
// //             fontSize: 20,
// //             fontWeight: FontWeight.bold,
// //             color: Colors.white,
// //           ),
// //         ),
// //         backgroundColor: const Color(0xFF2E7D32),
// //       ),
// //       body: Container(
// //         width: double.infinity,
// //         height: double.infinity,
// //         decoration: const BoxDecoration(
// //           gradient: LinearGradient(
// //             colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
// //             begin: Alignment.topLeft,
// //             end: Alignment.bottomRight,
// //           ),
// //         ),
// //         child: Center(
// //           child: SingleChildScrollView(
// //             padding: const EdgeInsets.symmetric(horizontal: 24.0),
// //             child: ConstrainedBox(
// //               constraints: const BoxConstraints(maxWidth: 400),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   const SizedBox(height: 30),
// //                   CircleAvatar(
// //                     radius: 80,
// //                     backgroundColor: Colors.white,
// //                     child: ClipOval(
// //                       child: Image.asset(
// //                         'images/logo.jpg',
// //                         fit: BoxFit.cover,
// //                         width: 160,
// //                         height: 160,
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),
// //                   const Text(
// //                     "مرحباً بعودتك",
// //                     style: TextStyle(
// //                       fontSize: 28,
// //                       fontWeight: FontWeight.bold,
// //                       color: Color(0xFF1B5E20),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),

// //                   // عرض رسالة الخطأ إذا كانت موجودة
// //                   if (_errorMessage != null)
// //                     Padding(
// //                       padding: const EdgeInsets.only(bottom: 15),
// //                       child: Text(
// //                         _errorMessage!,
// //                         style: const TextStyle(color: Colors.red, fontSize: 16),
// //                       ),
// //                     ),

// //                   TextField(
// //                     controller: _emailController,
// //                     decoration: const InputDecoration(
// //                       labelText: "البريد الإلكتروني",
// //                       border: OutlineInputBorder(),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 15),
// //                   TextField(
// //                     controller: _passwordController,
// //                     obscureText: true,
// //                     decoration: const InputDecoration(
// //                       labelText: "كلمة المرور",
// //                       border: OutlineInputBorder(),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),
// //                   SizedBox(
// //                     width: double.infinity,
// //                     child: ElevatedButton(
// //                       style: ElevatedButton.styleFrom(
// //                         backgroundColor: const Color(0xFF1B5E20),
// //                         padding: const EdgeInsets.symmetric(vertical: 14),
// //                       ),
// //                       onPressed: _login,
// //                       child: const Text(
// //                         "تسجيل الدخول",
// //                         style: TextStyle(fontSize: 18, color: Colors.white),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   TextButton(
// //                     onPressed:
// //                         () => Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (context) => const RegisterScreen(),
// //                           ),
// //                         ),
// //                     child: const Text(
// //                       "ليس لديك حساب؟ سجل الآن",
// //                       style: TextStyle(color: Color(0xFF388E3C)),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dashboard_screen.dart';
// import 'register.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({Key? key}) : super(key: key);

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   String? _errorMessage;

//   Future<void> _login() async {
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();

//     setState(() {
//       _errorMessage = null;
//     });

//     if (email.isEmpty || password.isEmpty) {
//       setState(() {
//         _errorMessage = "الرجاء إدخال جميع الحقول";
//       });
//       return;
//     }

//     final apiKey =
//         'AIzaSyDzSE0-SXJsM5CwPT78VhxICPTfdpv-kKU'; // استبدل بـ API Key الخاص بك
//     final url = Uri.parse(
//       'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey',
//     );

//     final response = await http.post(
//       url,
//       headers: {'Content-Type': 'application/json'},
//       body: json.encode({
//         'email': email,
//         'password': password,
//         'returnSecureToken': true,
//       }),
//     );

//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       final idToken = data['idToken'];
//       // يمكنك تخزين idToken للاستخدام في الطلبات المستقبلية
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("تم تسجيل الدخول بنجاح!"),
//           backgroundColor: Colors.green,
//         ),
//       );
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const DashboardScreen()),
//       );
//     } else {
//       final errorData = json.decode(response.body);
//       final errorMessage = errorData['error']['message'] ?? 'فشل تسجيل الدخول';
//       setState(() {
//         _errorMessage = errorMessage;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text(
//           "تسجيل الدخول",
//           style: TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: const Color(0xFF2E7D32),
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 400),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const SizedBox(height: 30),
//                   CircleAvatar(
//                     radius: 80,
//                     backgroundColor: Colors.white,
//                     child: ClipOval(
//                       child: Image.asset(
//                         'images/logo.jpg',
//                         fit: BoxFit.cover,
//                         width: 160,
//                         height: 160,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   const Text(
//                     "مرحباً بعودتك",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1B5E20),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // عرض رسالة الخطأ إذا كانت موجودة
//                   if (_errorMessage != null)
//                     Padding(
//                       padding: const EdgeInsets.only(bottom: 15),
//                       child: Text(
//                         _errorMessage!,
//                         style: const TextStyle(color: Colors.red, fontSize: 16),
//                       ),
//                     ),

//                   TextField(
//                     controller: _emailController,
//                     decoration: const InputDecoration(
//                       labelText: "البريد الإلكتروني",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                   const SizedBox(height: 15),
//                   TextField(
//                     controller: _passwordController,
//                     obscureText: true,
//                     decoration: const InputDecoration(
//                       labelText: "كلمة المرور",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF1B5E20),
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                       ),
//                       onPressed: _login,
//                       child: const Text(
//                         "تسجيل الدخول",
//                         style: TextStyle(fontSize: 18, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   TextButton(
//                     onPressed:
//                         () => Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const RegisterScreen(),
//                           ),
//                         ),
//                     child: const Text(
//                       "ليس لديك حساب؟ انشئ حساب الآن",
//                       style: TextStyle(color: Color(0xFF388E3C)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dashboard_screen.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _errorMessage = null;
    });

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = "الرجاء إدخال جميع الحقول";
      });
      return;
    }

    final apiKey = 'AIzaSyDzSE0-SXJsM5CwPT78VhxICPTfdpv-kKU';
    final url = Uri.parse(
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final idToken = data['idToken'];
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("تم تسجيل الدخول بنجاح!"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      final errorData = json.decode(response.body);
      final errorMessage = errorData['error']['message'] ?? 'فشل تسجيل الدخول';
      setState(() {
        _errorMessage = errorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "تسجيل الدخول",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(
          0xFF1E3A8A,
        ), // تغيير لون AppBar إلى الأزرق الداكن
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF4F73B6),
            ], // نفس التدرج اللوني لصفحة Splash
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 30),
                  CircleAvatar(
                    radius: 80,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.asset(
                        'images/logo.jpg',
                        fit: BoxFit.cover,
                        width: 160,
                        height: 160,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "مرحباً بعودتك",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // تغيير لون النص إلى الأبيض
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 16,
                        ), // تغيير لون رسالة الخطأ إلى البرتقالي
                      ),
                    ),
                  TextField(
                    controller: _emailController,
                    style: TextStyle(color: Colors.white, fontSize: 22),
                    decoration: InputDecoration(
                      labelText: "البريد الإلكتروني",
                      labelStyle: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                    ), // لون النص الأبيض
                    decoration: InputDecoration(
                      labelText: "كلمة المرور",
                      labelStyle: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.orange, // تغيير لون الزر إلى البرتقالي
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _login,
                      child: Center(
                        child: const Text(
                          "تسجيل الدخول",
                          style: TextStyle(fontSize: 22, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        ),
                    child: const Text(
                      "ليس لديك حساب؟ انشئ حساب الآن",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ), // تغيير لون النص إلى الأبيض
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
