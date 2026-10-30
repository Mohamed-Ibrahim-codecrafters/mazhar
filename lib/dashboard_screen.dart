import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/drawer_menu.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double childAspectRatio =
        screenWidth < 400
            ? 1.1
            : screenWidth < 600
            ? 1.3
            : 1.5;

    return Scaffold(
      backgroundColor: Color(0xFFF2F5FA),
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'الصفحة الرئيسية',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Color(0xFF1E3A8A),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      drawer: DrawerMenu(),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'لوحة التحكم',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
                children: [
                  // الأقساط الجارية
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection("installments")
                            .get(),
                    builder:
                        (context, snapshot) => _buildInstallmentCard(
                          context,
                          snapshot,
                          'الأقساط الجارية',
                          Icons.attach_money,
                          Colors.black,
                          Color(0xFF1E3A8A),
                        ),
                  ),

                  // الأقساط المنتهية
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection("ex_installments")
                            .get(),
                    builder:
                        (context, snapshot) => _buildInstallmentCard(
                          context,
                          snapshot,
                          'الأقساط المنتهية',
                          Icons.check_circle,
                          Colors.black,
                          const Color.fromARGB(255, 53, 108, 56),
                        ),
                  ),

                  // المهلة الجارية
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection("grace_periods")
                            .get(),
                    builder:
                        (context, snapshot) => _buildGracePeriodCard(
                          context,
                          snapshot,
                          'المهلة الجارية',
                          Icons.timer,
                          Colors.black,
                          const Color.fromARGB(255, 166, 103, 9),
                        ),
                  ),

                  // المهلة المنتهية
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance.collection("ex_grace").get(),
                    builder:
                        (context, snapshot) => _buildGracePeriodCard(
                          context,
                          snapshot,
                          'المهلة المنتهية',
                          Icons.timer_off,
                          Colors.black,
                          const Color.fromARGB(255, 115, 44, 128),
                        ),
                  ),
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection("m_installments")
                            .get(),
                    builder:
                        (context, snapshot) => _buildInstallmentCard(
                          context,
                          snapshot,
                          'الأقساط المتعثرة',
                          Icons.attach_money,
                          Colors.black,
                          Color.fromARGB(255, 22, 102, 143),
                        ),
                  ),
                  // المهلة المنتهية
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection("m_grace_periods")
                            .get(),
                    builder:
                        (context, snapshot) => _buildGracePeriodCard(
                          context,
                          snapshot,
                          'المهلة المتعثرة',
                          Icons.timer_off,
                          Colors.black,
                          const Color.fromARGB(255, 201, 186, 50),
                        ),
                  ),

                  // المبيعات
                  FutureBuilder(
                    future: _fetchSalesData(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildLoadingCard(
                          Colors.black,
                          const Color.fromARGB(255, 138, 32, 24),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildErrorCard(
                          'المبيعات',
                          Icons.directions_car,
                          Colors.black,
                          const Color.fromARGB(255, 153, 36, 28),
                        );
                      }

                      Map<String, dynamic> salesData =
                          snapshot.data as Map<String, dynamic>;
                      double totalSales =
                          salesData['carsTotal'] +
                          salesData['homesTotal'] +
                          salesData['phonesTotal'] +
                          salesData['idsTotal'];

                      return _buildDashboardCard(
                        'المبيعات',
                        Icons.directions_car,
                        Colors.black,
                        const Color.fromARGB(255, 148, 38, 30),
                        numberOfInstallments: null,
                        totalInstallments: totalSales,
                        totalPaid: null,
                        showRemaining: false,
                      );
                    },
                  ),

                  // السيارات الموجودة
                  FutureBuilder<QuerySnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection("available_cars")
                            .get(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildLoadingCard(
                          Colors.black,
                          const Color.fromARGB(255, 20, 101, 93),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildErrorCard(
                          'السيارات الموجودة',
                          Icons.car_rental,
                          Colors.black,
                          const Color.fromARGB(255, 21, 97, 89),
                        );
                      }

                      int totalQuantity = 0;
                      double totalExpenses = 0.0;
                      double grandTotal = 0.0;

                      if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                        totalQuantity = snapshot.data!.docs.fold<int>(
                          0,
                          (int sum, doc) => sum + ((doc['العدد'] as int?) ?? 0),
                        );

                        totalExpenses = snapshot.data!.docs.fold<double>(
                          0.0,
                          (double sum, doc) =>
                              sum +
                              ((doc['المصروفات'] as num?)?.toDouble() ?? 0.0),
                        );

                        grandTotal = snapshot.data!.docs.fold<double>(
                          0.0,
                          (double sum, doc) =>
                              sum +
                              ((doc['الإجمالي'] as num?)?.toDouble() ?? 0.0),
                        );
                      }

                      return _buildavilbleCard(
                        'السيارات الموجودة',
                        Icons.car_rental,
                        Colors.black,
                        const Color.fromARGB(255, 20, 114, 105),
                        numberOfInstallments: totalQuantity,
                        totalInstallments: grandTotal,
                        totalPaid: totalExpenses,
                        showRemaining: false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _fetchSalesData() async {
    // جلب بيانات السيارات المباعة
    var carsSnapshot =
        await FirebaseFirestore.instance.collection('sold_cars').get();
    double carsTotal = carsSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    // جلب بيانات العقارات المباعة
    var homesSnapshot =
        await FirebaseFirestore.instance.collection('sold_homes').get();
    double homesTotal = homesSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    // جلب بيانات الجوالات المباعة
    var phonesSnapshot =
        await FirebaseFirestore.instance.collection('sold_phones').get();
    double phonesTotal = phonesSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    // جلب بيانات البطاقات المباعة
    var idsSnapshot =
        await FirebaseFirestore.instance.collection('sold_ids').get();
    double idsTotal = idsSnapshot.docs.fold(
      0.0,
      (sum, doc) =>
          sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
    );

    return {
      'carsTotal': carsTotal,
      'homesTotal': homesTotal,
      'phonesTotal': phonesTotal,
      'idsTotal': idsTotal,
    };
  }

  Widget _buildGracePeriodCard(
    BuildContext context,
    AsyncSnapshot<QuerySnapshot> snapshot,
    String title,
    IconData icon,
    Color startColor,
    Color endColor,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _buildLoadingCard(startColor, endColor);
    }

    if (snapshot.hasError) {
      return _buildErrorCard(title, icon, startColor, endColor);
    }

    int numberOfGracePeriods = 0;
    double totalAmount = 0;
    double totalPaid = 0;
    double totalRemaining = 0;

    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
      numberOfGracePeriods = snapshot.data!.docs.length;
      totalAmount = snapshot.data!.docs.fold(
        0,
        (sum, doc) => sum + (doc['net_promissory_note'] ?? 0),
      );
      totalPaid = snapshot.data!.docs.fold(
        0,
        (sum, doc) => sum + (doc['total_paid'] ?? 0),
      );
      totalRemaining = snapshot.data!.docs.fold(
        0,
        (sum, doc) => sum + (doc['total_remaining'] ?? 0),
      );
    }

    return _buildDashboardCard(
      title,
      icon,
      startColor,
      endColor,
      numberOfInstallments: numberOfGracePeriods,
      totalInstallments: totalAmount,
      totalPaid: totalPaid,
      totalRemaining: totalRemaining,
    );
  }

  Widget _buildInstallmentCard(
    BuildContext context,
    AsyncSnapshot<QuerySnapshot> snapshot,
    String title,
    IconData icon,
    Color startColor,
    Color endColor,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _buildLoadingCard(startColor, endColor);
    }

    if (snapshot.hasError) {
      return _buildErrorCard(title, icon, startColor, endColor);
    }

    int numberOfInstallments = 0;
    double totalInstallments = 0;
    double totalPaid = 0;
    double totalRemaining = 0;

    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
      numberOfInstallments = snapshot.data!.docs.length;
      totalInstallments = snapshot.data!.docs.fold(
        0,
        (sum, doc) => sum + (doc['net_promissory_note'] ?? 0),
      );
      totalPaid = snapshot.data!.docs.fold(
        0,
        (sum, doc) => sum + (doc['total_paid'] ?? 0),
      );
      totalRemaining = snapshot.data!.docs.fold(
        0,
        (sum, doc) => sum + (doc['total_remaining'] ?? 0),
      );
    }

    return _buildDashboardCard(
      title,
      icon,
      startColor,
      endColor,
      numberOfInstallments: numberOfInstallments,
      totalInstallments: totalInstallments,
      totalPaid: totalPaid,
      totalRemaining: totalRemaining,
    );
  }

  Widget _buildLoadingCard(Color startColor, Color endColor) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      ),
    );
  }

  Widget _buildErrorCard(
    String title,
    IconData icon,
    Color startColor,
    Color endColor,
  ) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'خطأ في جلب البيانات',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    String title,
    IconData icon,
    Color startColor,
    Color endColor, {
    int? numberOfInstallments,
    double? totalInstallments,
    double? totalPaid,
    double? totalRemaining,
    bool showRemaining = true,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: startColor.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: Colors.white),
              SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),

              if (numberOfInstallments != null &&
                  totalInstallments != null &&
                  totalPaid != null)
                Column(
                  children: [
                    Text(
                      'عدد العملاء: $numberOfInstallments',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'المدفوع: ${formatNumber(totalPaid)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (showRemaining && totalRemaining != null)
                      Text(
                        'المتبقي: ${formatNumber(totalRemaining)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Amiri',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    Text(
                      'الإجمالي: ${formatNumber(totalInstallments)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              if (numberOfInstallments == null && totalInstallments != null)
                Column(
                  children: [
                    Text(
                      'إجمالي المبيعات',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${formatNumber(totalInstallments)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildavilbleCard(
    String title,
    IconData icon,
    Color startColor,
    Color endColor, {
    int? numberOfInstallments,
    double? totalInstallments,
    double? totalPaid,
    double? totalRemaining,
    bool showRemaining = true,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: startColor.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 25, color: Colors.white),
              SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),

              if (numberOfInstallments != null &&
                  totalInstallments != null &&
                  totalPaid != null)
                Column(
                  children: [
                    Text(
                      'عدد السيارات: $numberOfInstallments',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'المصروفات: ${formatNumber(totalPaid)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (showRemaining && totalRemaining != null)
                      Text(
                        'المتبقي: ${formatNumber(totalRemaining)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Amiri',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    Text(
                      'الاجمالى: ${formatNumber(totalInstallments)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              if (numberOfInstallments == null && totalInstallments != null)
                Column(
                  children: [
                    Text(
                      'إجمالي المبيعات',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${formatNumber(totalInstallments)}',
                      style: TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }
}
