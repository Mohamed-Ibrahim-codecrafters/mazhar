import 'brand_clock.dart';
import 'package:flutter/material.dart';
import 'package:mazhar_client/brand.dart';
import 'package:mazhar_client/search grace.dart';
import 'package:mazhar_client/search installments.dart';
import 'package:mazhar_client/search_loans.dart';

class GoProgram extends StatelessWidget {
  const GoProgram({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: BrandGradients.appBar),
        ),
        centerTitle: true,
        title: const Text(
          'استعلام العملاء',
          style: TextStyle(color: BrandColors.gold, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Container(
              width: 78,
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BrandColors.gold, width: 1.2),
              ),
              child: Image.asset(
                'assets/images/tibr-mark.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final categories = [
            _Category(
              title: 'الأقساط',
              subtitle: 'متابعة حسابات وجدول السداد',
              icon: Icons.payments_outlined,
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Search_Installments()),
                  ),
            ),
            _Category(
              title: 'المهلة',
              subtitle: 'عرض حسابات العملاء وفترات المهلة',
              icon: Icons.hourglass_bottom_rounded,
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchGrace()),
                  ),
            ),
            _Category(
              title: 'القروض الحسنة',
              subtitle: 'متابعة القروض والمدفوعات',
              icon: Icons.account_balance_wallet_outlined,
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchLoans()),
                  ),
            ),
          ];

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48 : 20,
              vertical: isWide ? 34 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(isWide ? 28 : 18),
                      decoration: BoxDecoration(
                        color: BrandColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: BrandColors.outline),
                        boxShadow: [
                          BoxShadow(
                            color: BrandColors.deepTeal.withOpacity(.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child:
                          isWide
                              ? Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Image.asset(
                                      'assets/images/tibr-logo.jpeg',
                                      width: 280,
                                      height: 105,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 28),
                                  const Expanded(child: _WelcomeText()),
                                ],
                              )
                              : Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.asset(
                                      'assets/images/tibr-logo.jpeg',
                                      width: double.infinity,
                                      height: 100,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const _WelcomeText(centered: true),
                                ],
                              ),
                    ),
                    const SizedBox(height: 14),
                    const BrandClock(),
                    const SizedBox(height: 30),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'اختر نوع الحساب',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color.fromARGB(255, 137, 172, 182),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isWide)
                      Row(
                        children: [
                          for (var i = 0; i < categories.length; i++) ...[
                            if (i > 0) const SizedBox(width: 16),
                            Expanded(
                              child: _CategoryCard(category: categories[i]),
                            ),
                          ],
                        ],
                      )
                    else
                      Column(
                        children: [
                          for (final category in categories) ...[
                            _CategoryCard(category: category),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      'TIBR  •  لكل حق موعد، ولكل عهد وفاء',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: BrandColors.muted, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WelcomeText extends StatelessWidget {
  final bool centered;
  const _WelcomeText({this.centered = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment:
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
    children: [
      const Text(
        'أهلًا بك في TIBR',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: BrandColors.teal,
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'استعلام العملاء ومتابعة الحسابات في مكان واحد',
        textAlign: centered ? TextAlign.center : TextAlign.start,
        style: const TextStyle(color: BrandColors.muted, fontSize: 17),
      ),
    ],
  );
}

class _Category {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _Category({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class _CategoryCard extends StatelessWidget {
  final _Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: category.onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 164),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: BrandGradients.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: BrandColors.gold.withOpacity(.55)),
          boxShadow: [
            BoxShadow(
              color: BrandColors.deepTeal.withOpacity(.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: BrandColors.gold.withOpacity(.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(category.icon, color: BrandColors.gold, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              category.title,
              style: const TextStyle(
                color: BrandColors.gold,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              category.subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    ),
  );
}
