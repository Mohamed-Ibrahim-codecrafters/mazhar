import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/screens.dart/ExLoansListScreen.dart';
import 'package:su_hesapey25/screens.dart/loans_customrs.dart';
import 'package:su_hesapey25/screens.dart/loans_screen.dart';

class Go_Loans extends StatefulWidget {
  const Go_Loans({super.key});

  @override
  State<Go_Loans> createState() => _Go_LoansState();
}

class _Go_LoansState extends State<Go_Loans> {
  late Future<Map<String, double>> _loanStatsFuture;
  bool _isLoading = true;
  Map<String, double> _loanStats = {
    'totalLoans': 0,
    'totalPaid': 0,
    'remaining': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadLoanStats();
  }

  Future<void> _loadLoanStats() async {
    setState(() => _isLoading = true);
    _loanStatsFuture = _getLoanStats();
    _loanStatsFuture
        .then((stats) {
          if (mounted) {
            setState(() {
              _loanStats = stats;
              _isLoading = false;
            });
          }
        })
        .catchError((error) {
          if (mounted) {
            setState(() => _isLoading = false);
          }
          debugPrint('Error loading loan stats: $error');
        });
  }

  Future<Map<String, double>> _getLoanStats() async {
    double totalLoans = 0;
    double totalPaid = 0;

    try {
      final loansSnapshot =
          await FirebaseFirestore.instance.collection('loans').get();

      // حساب إجمالي القروض
      for (var loanDoc in loansSnapshot.docs) {
        final loanAmount = (loanDoc['amount'] as num?)?.toDouble() ?? 0;
        totalLoans += loanAmount;

        // حساب إجمالي السداد لهذا القرض
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('loans')
                .doc(loanDoc.id)
                .collection('payments')
                .get();

        for (var paymentDoc in paymentsSnapshot.docs) {
          totalPaid += (paymentDoc['amount'] as num?)?.toDouble() ?? 0;
        }
      }

      return {
        'totalLoans': totalLoans,
        'totalPaid': totalPaid,
        'remaining': totalLoans - totalPaid,
      };
    } catch (e) {
      debugPrint('Error calculating loan stats: $e');
      throw e; // إعادة رمي الخطأ للتعامل معه في FutureBuilder
    }
  }

  Widget _buildStatCard(String title, double value, Color color) {
    return Expanded(
      child: Card(
        elevation: 4,
        color: color,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              _isLoading
                  ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : Text(
                    NumberFormat.decimalPattern('ar').format(value),
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة القروض',
          style: TextStyle(
            color: Colors.yellow,
            fontSize: 30,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        leading: const BackButton(color: Colors.white),
      ),
      body: Column(
        children: [
          // الجزء الرئيسي من الصفحة (بطاقات التنقل)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildCard(
                    context,
                    title: 'إضافة قرض جديد',
                    icon: Icons.person_add,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LoansScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildCard(
                    context,
                    title: 'قائمة القروض الحسنة الجارية',
                    icon: Icons.list_alt,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LoansListScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildCard(
                    context,
                    title: 'قائمة القروض الحسنة المنتهية',
                    icon: Icons.list_alt,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ExLoansListScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // البطاقات الإحصائية الثابتة في الأسفل
          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.grey.shade100,
            child: Row(
              children: [
                _buildStatCard(
                  'إجمالي القروض',
                  _loanStats['totalLoans']!,
                  Colors.blue.shade700,
                ),
                _buildStatCard(
                  'إجمالي المدفوع',
                  _loanStats['totalPaid']!,
                  Colors.green.shade700,
                ),
                _buildStatCard(
                  'المتبقي',
                  _loanStats['remaining']!,
                  Colors.orange.shade700,
                ),
              ],
            ),
          ),
        ],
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
