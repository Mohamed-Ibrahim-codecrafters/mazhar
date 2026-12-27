// import 'package:flutter/material.dart';
// import 'package:su_hesapey25/homes/add_expense.dart';
// import 'package:su_hesapey25/homes/addclient.dart';
// import 'package:su_hesapey25/homes/dashbord.dart';
// import 'package:su_hesapey25/homes/expenses_list.dart';
// import 'package:su_hesapey25/homes/go_clients.dart';
// import 'package:su_hesapey25/homes/go_homes.dart';
// import 'package:su_hesapey25/homes/homeslist.dart';
// import 'package:su_hesapey25/homes/lands.dart';
// import 'package:su_hesapey25/homes/summary.dart';

// class MainScaffold extends StatefulWidget {
//   const MainScaffold({super.key});

//   @override
//   State<MainScaffold> createState() => _MainScaffoldState();
// }

// class _MainScaffoldState extends State<MainScaffold> {
//   int _selectedIndex = 0;

//   final List<Widget> _pages = [
//     const Dashbord(),
//     const AddClientPage(),
//     const Go_Clients(),
//     const Go_Homes(),
//     const HomesListPage(),
//     const AddExpense(),
//     const ExpensesPage(),
//     const LandsPage(),
//     const SummaryPage(),
//   ];

//   final List<String> _titles = [
//     'لوحة التحكم',
//     'إضافة مستأجر',
//     'إدارة المستأجرين',
//     'إدارة العقارات',
//     'قائمة العقارات',
//     'إضافة مصروف',
//     'قائمة المصروفات',
//     'الأراضى',
//     'ملخص العقارات',
//   ];

//   final List<IconData> _icons = [
//     Icons.home,
//     Icons.person_add,
//     Icons.people,
//     Icons.home_work,
//     Icons.list,
//     Icons.add,
//     Icons.receipt,
//     Icons.landscape,
//     Icons.summarize,
//   ];

//   void _navigate(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//     Navigator.pop(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5FA),
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(
//           _titles[_selectedIndex],
//           style: const TextStyle(
//             color: Colors.yellow,
//             fontSize: 25,
//             fontFamily: 'Amiri',
//           ),
//         ),
//         backgroundColor: const Color(0xFF1E3A8A),
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       drawer: Drawer(
//         child: Container(
//           color: const Color(0xFF1E3A8A),
//           child: ListView(
//             padding: EdgeInsets.zero,
//             children: [
//               const DrawerHeader(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       Color(0xFF1E3A8A),
//                       Color.fromARGB(255, 10, 23, 57),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     CircleAvatar(
//                       radius: 40,
//                       backgroundColor: Colors.white,
//                       child: Icon(Icons.home, size: 40, color: Colors.blue),
//                     ),
//                     SizedBox(height: 10),
//                     Text(
//                       'TIBR | تِبْر للعقارات',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 25,
//                         fontWeight: FontWeight.bold,
//                         fontFamily: 'Amiri',
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),
//               for (int i = 0; i < _titles.length; i++)
//                 ListTile(
//                   leading: Icon(_icons[i], color: Colors.white),
//                   title: Text(
//                     _titles[i],
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontFamily: 'Amiri',
//                     ),
//                   ),
//                   onTap: () => _navigate(i),
//                   tileColor: Colors.transparent,
//                   hoverColor: Colors.blue.shade900,
//                 ),
//             ],
//           ),
//         ),
//       ),
//       body: _pages[_selectedIndex],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:su_hesapey25/widgets/tebr_logo.dart';
import 'package:su_hesapey25/edit_login.dart';
import 'package:su_hesapey25/homes/ReportsDashboard.dart';
import 'package:su_hesapey25/homes/add_expense.dart';
import 'package:su_hesapey25/homes/addclient.dart';
import 'package:su_hesapey25/homes/dashbord.dart';
import 'package:su_hesapey25/homes/expenses_list.dart';
import 'package:su_hesapey25/homes/go_clients.dart';
import 'package:su_hesapey25/homes/go_homes.dart';
import 'package:su_hesapey25/homes/homeslist.dart';
import 'package:su_hesapey25/homes/lands.dart';
import 'package:su_hesapey25/homes/summary.dart';
import 'package:su_hesapey25/installments_splash.dart';
import 'package:su_hesapey25/login.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const Dashbord(),
    const AddClientPage(),
    const Go_Clients(),
    const Go_Homes(),
    const HomesListPage(),
    const AddExpense(),
    const ExpensesPage(),
    const LandsPage(),
    const SummaryPage(),
    const ReportsDashboard(),
  ];

  final List<String> _titles = [
    'لوحة التحكم',
    'إضافة مستأجر',
    'إدارة المستأجرين',
    'إدارة العقارات',
    'قائمة العقارات',
    'إضافة مصروف',
    'قائمة المصروفات',
    'الأراضى والعقارات',
    'ملخص العقارات',
    'تقارير برنامج العقارات',
  ];

  final List<IconData> _icons = [
    Icons.home,
    Icons.person_add,
    Icons.people,
    Icons.home_work,
    Icons.list,
    Icons.add,
    Icons.receipt,
    Icons.landscape,
    Icons.summarize,
    Icons.picture_as_pdf,
  ];

  void _navigate(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false, // يمسح كل ما قبله
    );
  }

  void rewrite_login() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const UpdatePasswordScreen()),
      (route) => false, // يمسح كل ما قبله
    );
  }

  void _in_splash() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const InstallmentsSplash()),
      (route) => false, // يمسح كل ما قبله
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5FA),
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: Colors.yellow,
            fontSize: 25,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF1E3A8A),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                padding: EdgeInsets.zero,
                margin: EdgeInsets.zero,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1E3A8A),
                      Color.fromARGB(255, 10, 23, 57),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const TebrLogo(mark: true, width: 156, height: 76),
                      const SizedBox(height: 8),
                      const Text(
                        'TIBR | تِبْر للعقارات',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // عناصر القائمة العادية
              for (int i = 0; i < _titles.length; i++)
                ListTile(
                  leading: Icon(_icons[i], color: Colors.white),
                  title: Text(
                    _titles[i],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Amiri',
                    ),
                  ),
                  onTap: () => _navigate(i),
                  tileColor: Colors.transparent,
                  hoverColor: Colors.blue.shade900,
                ),

              const SizedBox(height: 10), // مسافة قبل زر الخروج
              ListTile(
                leading: const Icon(
                  Icons.attach_money_outlined,
                  color: Colors.white,
                ),
                title: const Text(
                  'الإنتقال الى TIBR | تِبْر للاقساط',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Amiri',
                  ),
                ),
                onTap: _in_splash,
                tileColor: Colors.transparent,
                hoverColor: Colors.blue.shade900,
              ),

              // زر تسجيل الخروج
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.white),
                title: const Text(
                  'تسجيل الخروج من التطبيق',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Amiri',
                  ),
                ),
                onTap: _logout,
                tileColor: Colors.transparent,
                hoverColor: Colors.blue.shade900,
              ),
              ListTile(
                leading: const Icon(Icons.password, color: Colors.white),
                title: const Text(
                  'تغيير كلمة المرور',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Amiri',
                  ),
                ),
                onTap: rewrite_login,
                tileColor: Colors.transparent,
                hoverColor: Colors.blue.shade900,
              ),
            ],
          ),
        ),
      ),
      body: _pages[_selectedIndex],
    );
  }
}
