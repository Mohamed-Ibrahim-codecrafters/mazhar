import 'package:flutter/material.dart';
import 'package:su_hesapey25/dashboard_screen.dart';
import 'package:su_hesapey25/edit_login.dart';
import 'package:su_hesapey25/homes/homes_splash.dart';
import 'package:su_hesapey25/login.dart';
import 'package:su_hesapey25/screens.dart/ExpiredInstallmentsCustomersScreen.dart';
import 'package:su_hesapey25/screens.dart/Expired_grce_customer.dart';
import 'package:su_hesapey25/screens.dart/available_cars_screen.dart';
import 'package:su_hesapey25/screens.dart/go_cash.dart';
import 'package:su_hesapey25/screens.dart/go_grace.dart';
import 'package:su_hesapey25/screens.dart/go_installment.dart';
import 'package:su_hesapey25/screens.dart/go_loans.dart';
import 'package:su_hesapey25/screens.dart/go_sold.dart';
import 'package:su_hesapey25/screens.dart/house_expenses_screen.dart';
import 'package:su_hesapey25/screens.dart/reports_dashboard.dart';
import 'package:su_hesapey25/screens.dart/salary_screen.dart';
import 'package:su_hesapey25/screens.dart/showroom_account_screen.dart';
import 'package:su_hesapey25/screens.dart/summary_screen.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Material(
        color: const Color(0xFF1E3A8A), // لون أزرق احترافي للخلفية
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1E3A8A),
                    Color.fromARGB(255, 10, 23, 57),
                  ], // تدرج أنيق
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // SizedBox(height: 5),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage: AssetImage('images/logo.jpg'),
                    onBackgroundImageError:
                        (e, stackTrace) =>
                            Icon(Icons.error), // fallback إذا فشل تحميل الصورة
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white, // إطار أزرق حول الصورة
                        ),
                      ),
                    ),
                  ),
                  // SizedBox(height: 10),
                  Text(
                    'المزهر',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Amiri', // خط مخصص
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            _buildDrawerItem(
              context,
              'شاشة التحكم',
              DashboardScreen(),
              Icons.home,
            ),
            _buildDrawerItem(
              context,
              'الأقساط',
              Go_installment(),
              Icons.payments,
            ),
            _buildDrawerItem(context, 'المهلة', Go_grace(), Icons.timer),
            _buildDrawerItem(
              context,
              'القروض',
              Go_Loans(),
              Icons.account_balance,
            ),
            _buildDrawerItem(context, 'النقدى', Go_Cash(), Icons.money),
            // _buildDrawerItem(
            //   context,
            //   'المهلة المنتهية',
            //   ExpiredGrceCustomer(),
            //   Icons.access_time,
            // ),
            // _buildDrawerItem(
            //   context,
            //   'الأقساط المنتهية',
            //   Expiredinstallmentscustomersscreen(),
            //   Icons.done_all,
            // ),
            _buildDrawerItem(
              context,
              'السيارات الموجودة',
              AvailableCarsScreen(),
              Icons.directions_car,
            ),
            _buildDrawerItem(
              context,
              'المبيعات',
              Go_Sold(),
              Icons.monetization_on_outlined,
            ),
            _buildDrawerItem(
              context,
              'الراتب',
              SalaryScreen(),
              Icons.attach_money,
            ),
            _buildDrawerItem(
              context,
              'مصروفات البيت',
              HouseExpensesScreen(),
              Icons.home,
            ),
            _buildDrawerItem(
              context,
              'حساب المعرض',
              ShowroomAccountScreen(),
              Icons.store,
            ),
            _buildDrawerItem(
              context,
              'الملخص',
              SummaryScreen(),
              Icons.insert_chart,
            ),

            SizedBox(height: 5),
            _buildDrawerItem(
              context,
              'تقارير برنامج الاقساط',
              IReportsDashboard(),
              Icons.picture_as_pdf,
            ),
            SizedBox(height: 20),
            _buildDrawerItem(
              context,
              'الإنتقال الى المزهر للعقارات',
              HomesSplash(),
              Icons.home_outlined,
            ),
            SizedBox(height: 20),
            _buildDrawerItem(
              context,
              'تسجيل الخروج من التطبيق',
              LoginScreen(),
              Icons.logout,
            ),
            _buildDrawerItem(
              context,
              'تغيير كلمة المرور',
              UpdatePasswordScreen(),
              Icons.password,
            ),
          ],
        ),
      ),
    );
  }

  ListTile _buildDrawerItem(
    BuildContext context,
    String title,
    Widget page,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.white), // أيقونة بيضاء لكل عنصر
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontFamily: 'Amiri',
        ),
      ),
      onTap: () {
        if (title == 'تسجيل الخروج من التطبيق') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => page),
            (route) => false, // يمسح كل ما قبله
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        }
      },
      tileColor: Colors.transparent, // بدون خلفية للعناصر
      hoverColor: Colors.blue.shade900, // تأثير عند المرور
    );
  }
}
