// // import 'package:flutter/material.dart';
// // import 'package:firebase_auth/firebase_auth.dart';

// // class RegisterScreen extends StatefulWidget {
// //   const RegisterScreen({Key? key}) : super(key: key);

// //   @override
// //   _RegisterScreenState createState() => _RegisterScreenState();
// // }

// // class _RegisterScreenState extends State<RegisterScreen> {
// //   final TextEditingController _emailController = TextEditingController();
// //   final TextEditingController _passwordController = TextEditingController();
// //   final FirebaseAuth _auth = FirebaseAuth.instance;

// //   void _register() async {
// //     String email = _emailController.text;
// //     String password = _passwordController.text;

// //     if (email.isEmpty || password.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text("الرجاء إدخال جميع الحقول"),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //       return;
// //     }

// //     try {
// //       UserCredential userCredential = await _auth
// //           .createUserWithEmailAndPassword(email: email, password: password);

// //       if (userCredential.user != null) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text("تم التسجيل بنجاح!"),
// //             backgroundColor: Colors.green,
// //           ),
// //         );
// //         Navigator.pop(context);
// //       }
// //     } on FirebaseAuthException catch (e) {
// //       String errorMessage;
// //       if (e.code == 'weak-password') {
// //         errorMessage = 'كلمة المرور ضعيفة جداً';
// //       } else if (e.code == 'email-already-in-use') {
// //         errorMessage = 'هذا البريد الإلكتروني مستخدم بالفعل';
// //       } else {
// //         errorMessage = 'فشل في التسجيل';
// //       }

// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
// //       );
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.white,
// //       appBar: AppBar(
// //         title: const Text(
// //           "إنشاء حساب جديد",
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
// //                     "إنشاء حساب جديد",
// //                     style: TextStyle(
// //                       fontSize: 28,
// //                       fontWeight: FontWeight.bold,
// //                       color: Color(0xFF1B5E20),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),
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
// //                       onPressed: _register,
// //                       child: const Text(
// //                         "تسجيل",
// //                         style: TextStyle(fontSize: 18, color: Colors.white),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   TextButton(
// //                     onPressed: () => Navigator.pop(context),
// //                     child: const Text(
// //                       "لديك حساب بالفعل؟ سجل الدخول",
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

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({Key? key}) : super(key: key);

//   @override
//   _RegisterScreenState createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();

//   Future<void> _register() async {
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();

//     if (email.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("الرجاء إدخال جميع الحقول"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     final apiKey =
//         'AIzaSyDzSE0-SXJsM5CwPT78VhxICPTfdpv-kKU'; // استبدل بـ API Key الخاص بك
//     final url = Uri.parse(
//       'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey',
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
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("تم التسجيل بنجاح!"),
//           backgroundColor: Colors.green,
//         ),
//       );
//       Navigator.pop(context);
//     } else {
//       final errorData = json.decode(response.body);
//       final errorMessage = errorData['error']['message'] ?? 'فشل في التسجيل';
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text(
//           "إنشاء حساب جديد",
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
//                     "إنشاء حساب جديد",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1B5E20),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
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
//                       onPressed: _register,
//                       child: const Text(
//                         "تسجيل",
//                         style: TextStyle(fontSize: 18, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text(
//                       "لديك حساب بالفعل؟ سجل الدخول",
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _register() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("الرجاء إدخال جميع الحقول"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final apiKey = 'AIzaSyDzSE0-SXJsM5CwPT78VhxICPTfdpv-kKU';
    final url = Uri.parse(
      'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey',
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("تم التسجيل بنجاح!"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      final errorData = json.decode(response.body);
      final errorMessage = errorData['error']['message'] ?? 'فشل في التسجيل';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "إنشاء حساب ",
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
                    "إنشاء حساب جديد",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // تغيير لون النص إلى الأبيض
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _emailController,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                    ), // لون النص الأبيض
                    decoration: InputDecoration(
                      labelText: "البريد الإلكتروني",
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
                      onPressed: _register,
                      child: const Text(
                        "انشاء",
                        style: TextStyle(fontSize: 22, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "لديك حساب بالفعل؟ سجل الدخول",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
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
