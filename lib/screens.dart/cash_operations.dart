// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';

// // class CashOperations extends StatelessWidget {
// //   CashOperations({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'عمليات النقدى المسجلة',
// //           style: TextStyle(color: Colors.white),
// //         ),
// //         backgroundColor: Colors.blue.shade800,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         leading: BackButton(color: Colors.white),
// //       ),
// //       body: Row(
// //         children: [
// //           // الجدول الجانبي للإحصاءات
// //           Expanded(
// //             flex: 1,
// //             child: Container(
// //               padding: const EdgeInsets.all(16.0),
// //               color: Colors.grey[200],
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.center,
// //                 children: [
// //                   const Text(
// //                     'إحصاءات عامة',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   StreamBuilder<QuerySnapshot>(
// //                     stream:
// //                         FirebaseFirestore.instance
// //                             .collection('cash')
// //                             .orderBy(
// //                               'purchase_date',
// //                               descending: false,
// //                             ) // من الأقدم إلى الأحدث
// //                             .snapshots(),
// //                     builder: (context, snapshot) {
// //                       if (snapshot.connectionState == ConnectionState.waiting) {
// //                         return const Center(child: CircularProgressIndicator());
// //                       }

// //                       if (snapshot.hasError) {
// //                         return Center(
// //                           child: Text('حدث خطأ: ${snapshot.error}'),
// //                         );
// //                       }

// //                       if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// //                         return const Center(
// //                           child: Text('لا توجد بيانات مسجلة.'),
// //                         );
// //                       }

// //                       double totalCars = snapshot.data!.docs.length.toDouble();
// //                       double totalPurchaseValue = 0;
// //                       double totalPurchaseExpenses = 0;
// //                       double totalNetPurchase = 0;
// //                       double totalSaleValue = 0;
// //                       double totalSaleExpenses = 0;
// //                       double totalNetSale = 0;
// //                       double totalProfit = 0;
// //                       double totalQuantity = 0;

// //                       for (var doc in snapshot.data!.docs) {
// //                         var data = doc.data() as Map<String, dynamic>;
// //                         double quantity =
// //                             (data['quantity'] as num?)?.toDouble() ?? 0;

// //                         totalPurchaseValue +=
// //                             ((data['purchase_value'] as num?)?.toDouble() ??
// //                                 0) *
// //                             quantity;
// //                         totalPurchaseExpenses +=
// //                             (data['purchase_expenses'] as num?)?.toDouble() ??
// //                             0;
// //                         totalNetPurchase +=
// //                             (data['net_purchase'] as num?)?.toDouble() ?? 0;
// //                         totalSaleValue +=
// //                             ((data['sale_value'] as num?)?.toDouble() ?? 0) *
// //                             quantity;
// //                         totalSaleExpenses +=
// //                             (data['sale_expenses'] as num?)?.toDouble() ?? 0;
// //                         totalNetSale +=
// //                             (data['net_sale'] as num?)?.toDouble() ?? 0;
// //                         totalProfit +=
// //                             (data['total_profit'] as num?)?.toDouble() ?? 0;
// //                         totalQuantity += quantity;
// //                       }

// //                       return Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           _buildStatItem(
// //                             'إجمالي عدد العمليات',
// //                             totalCars.toStringAsFixed(0),
// //                           ),
// //                           _buildStatItem(
// //                             'إجمالي عدد السيارات',
// //                             totalQuantity.toStringAsFixed(0),
// //                           ),
// //                           _buildStatItem(
// //                             'إجمالي مبلغ الشراء',
// //                             totalPurchaseValue.toStringAsFixed(2),
// //                           ),
// //                           _buildStatItem(
// //                             'إجمالي مصروفات الشراء',
// //                             totalPurchaseExpenses.toStringAsFixed(2),
// //                           ),
// //                           _buildStatItem(
// //                             'صافي الشراء',
// //                             totalNetPurchase.toStringAsFixed(2),
// //                           ),
// //                           _buildStatItem(
// //                             'إجمالي مبلغ البيع',
// //                             totalSaleValue.toStringAsFixed(2),
// //                           ),
// //                           _buildStatItem(
// //                             'إجمالي مصروفات البيع',
// //                             totalSaleExpenses.toStringAsFixed(2),
// //                           ),
// //                           _buildStatItem(
// //                             'صافي البيع',
// //                             totalNetSale.toStringAsFixed(2),
// //                           ),
// //                           _buildStatItem(
// //                             'إجمالي الربح',
// //                             totalProfit.toStringAsFixed(2),
// //                           ),
// //                         ],
// //                       );
// //                     },
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),

// //           // الجداول الرئيسية للسيارات
// //           Expanded(
// //             flex: 3,
// //             child: StreamBuilder<QuerySnapshot>(
// //               stream:
// //                   FirebaseFirestore.instance
// //                       .collection('cash')
// //                       .orderBy(
// //                         'purchase_date',
// //                         descending: false,
// //                       ) // من الأقدم إلى الأحدث
// //                       .snapshots(),
// //               builder: (context, snapshot) {
// //                 if (snapshot.connectionState == ConnectionState.waiting) {
// //                   return const Center(child: CircularProgressIndicator());
// //                 }

// //                 if (snapshot.hasError) {
// //                   return Center(child: Text('حدث خطأ: ${snapshot.error}'));
// //                 }

// //                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// //                   return const Center(child: Text('لا توجد بيانات مسجلة.'));
// //                 }

// //                 return ListView.builder(
// //                   padding: const EdgeInsets.all(16.0),
// //                   itemCount: snapshot.data!.docs.length,
// //                   itemBuilder: (context, index) {
// //                     var data =
// //                         snapshot.data!.docs[index].data()
// //                             as Map<String, dynamic>;
// //                     return Card(
// //                       elevation: 3,
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(12.0),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.center,
// //                           children: [
// //                             Text(
// //                               'اسم السيارة: ${data['car_name']}',
// //                               style: const TextStyle(
// //                                 fontSize: 18,
// //                                 fontWeight: FontWeight.bold,
// //                               ),
// //                             ),
// //                             const SizedBox(height: 10),
// //                             // جدول الموديل والعدد والمواصفات
// //                             Table(
// //                               border: TableBorder.all(
// //                                 color: Colors.blue.shade800,
// //                                 width: 1.5,
// //                               ),
// //                               columnWidths: const {
// //                                 0: FlexColumnWidth(1),
// //                                 1: FlexColumnWidth(1),
// //                                 2: FlexColumnWidth(2),
// //                               },
// //                               children: [
// //                                 TableRow(
// //                                   decoration: BoxDecoration(
// //                                     color: Colors.blue.shade50,
// //                                   ),
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'الموديل',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'العدد',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'المواصفات',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                                 TableRow(
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['model'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['quantity'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['specifications'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                             const SizedBox(height: 10),
// //                             // جدول تفاصيل الشراء والبيع
// //                             Table(
// //                               border: TableBorder.all(
// //                                 color: Colors.blue.shade800,
// //                                 width: 1.5,
// //                               ),
// //                               columnWidths: const {
// //                                 0: FlexColumnWidth(1),
// //                                 1: FlexColumnWidth(1),
// //                                 2: FlexColumnWidth(1),
// //                                 3: FlexColumnWidth(1),
// //                                 4: FlexColumnWidth(1),
// //                                 5: FlexColumnWidth(1),
// //                               },
// //                               children: [
// //                                 TableRow(
// //                                   decoration: BoxDecoration(
// //                                     color: Colors.blue.shade50,
// //                                   ),
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'المالك',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'معرض الشراء',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'تاريخ الشراء',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'المشتري',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'معرض البيع',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'تاريخ البيع',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                                 TableRow(
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['owner'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['showroom_purchase'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['purchase_date'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['buyer'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['showroom_sale'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['sale_date'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                             const SizedBox(height: 10),
// //                             // جدول القيم والمصروفات
// //                             Table(
// //                               border: TableBorder.all(
// //                                 color: Colors.blue.shade800,
// //                                 width: 1.5,
// //                               ),
// //                               columnWidths: const {
// //                                 0: FlexColumnWidth(1),
// //                                 1: FlexColumnWidth(1),
// //                                 2: FlexColumnWidth(1),
// //                                 3: FlexColumnWidth(1),
// //                                 4: FlexColumnWidth(1),
// //                                 5: FlexColumnWidth(1),
// //                               },
// //                               children: [
// //                                 TableRow(
// //                                   decoration: BoxDecoration(
// //                                     color: Colors.blue.shade50,
// //                                   ),
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'قيمة الشراء',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'مصروفات الشراء',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'صافي الشراء',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'قيمة البيع',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'مصروفات البيع',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'صافي البيع',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                                 TableRow(
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['purchase_value'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['purchase_expenses'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['net_purchase'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['sale_value'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['sale_expenses'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['net_sale'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                             const SizedBox(height: 10),
// //                             // جدول الأرباح ومدة البقاء
// //                             Table(
// //                               border: TableBorder.all(
// //                                 color: Colors.blue.shade800,
// //                                 width: 1.5,
// //                               ),
// //                               columnWidths: const {
// //                                 0: FlexColumnWidth(1),
// //                                 1: FlexColumnWidth(1),
// //                                 2: FlexColumnWidth(1),
// //                                 3: FlexColumnWidth(1),
// //                                 4: FlexColumnWidth(1),
// //                                 5: FlexColumnWidth(1),
// //                               },
// //                               children: [
// //                                 TableRow(
// //                                   decoration: BoxDecoration(
// //                                     color: Colors.blue.shade50,
// //                                   ),
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'الربح الشهري',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'الربح السنوي',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'الربح الكلي',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'مدة البقاء باليوم',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'مدة البقاء بالشهر',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'مدة البقاء بالسنة',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                                 TableRow(
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['monthly_profit'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['annual_profit'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['total_profit'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['stay_duration_days'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['stay_duration_months'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['stay_duration_years'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                             const SizedBox(height: 10),
// //                             // جدول النسبة المئوية والملاحظات
// //                             Table(
// //                               border: TableBorder.all(
// //                                 color: Colors.blue.shade800,
// //                                 width: 1.5,
// //                               ),
// //                               columnWidths: const {
// //                                 0: FlexColumnWidth(1),
// //                                 1: FlexColumnWidth(2),
// //                               },
// //                               children: [
// //                                 TableRow(
// //                                   decoration: BoxDecoration(
// //                                     color: Colors.blue.shade50,
// //                                   ),
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'النسبة المئوية',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         'ملاحظات',
// //                                         textAlign: TextAlign.center,
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.bold,
// //                                           color: Colors.blue.shade800,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                                 TableRow(
// //                                   children: [
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['percentage'].toString(),
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                     Padding(
// //                                       padding: const EdgeInsets.all(8.0),
// //                                       child: Text(
// //                                         data['notes'] ?? '-',
// //                                         textAlign: TextAlign.center,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     );
// //                   },
// //                 );
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // دالة مساعدة لعرض عناصر الإحصاءات
// //   Widget _buildStatItem(String label, String value) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           Text(label, style: const TextStyle(fontSize: 16)),
// //           Text(
// //             value,
// //             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class CashOperations extends StatefulWidget {
//   CashOperations({super.key});

//   @override
//   State<CashOperations> createState() => _CashOperationsState();
// }

// class _CashOperationsState extends State<CashOperations> {
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadArabicFont();
//   }

//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       setState(() {
//         _arabicFont = pdfLib.Font.ttf(fontData);
//       });
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//     }
//   }

//   Future<void> generateCashOperationsPDF(
//     List<DocumentSnapshot> operations,
//   ) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() {
//       _isGeneratingPdf = true;
//     });

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//       );

//       // ترتيب العمليات من الأحدث إلى الأقدم
//       operations.sort((a, b) {
//         final aData = a.data() as Map<String, dynamic>;
//         final bData = b.data() as Map<String, dynamic>;
//         final aDate = aData['purchase_date'] ?? '';
//         final bDate = bData['purchase_date'] ?? '';
//         return bDate.compareTo(aDate);
//       });

//       // إضافة صفحة الإحصاءات العامة
//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//           build: (context) => [_buildPdfSummaryPage(operations)],
//         ),
//       );

//       // إضافة صفحات العمليات التفصيلية
//       for (var operation in operations) {
//         final operationData = operation.data() as Map<String, dynamic>;

//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//             build: (context) => [_buildPdfOperationDetails(operationData)],
//           ),
//         );
//       }

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name:
//             'كشف_حساب_العمليات_النقدية_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() {
//         _isGeneratingPdf = false;
//       });
//     }
//   }

//   pdfLib.Widget _buildPdfSummaryPage(List<DocumentSnapshot> operations) {
//     double totalCars = operations.length.toDouble();
//     double totalPurchaseValue = 0;
//     double totalPurchaseExpenses = 0;
//     double totalNetPurchase = 0;
//     double totalSaleValue = 0;
//     double totalSaleExpenses = 0;
//     double totalNetSale = 0;
//     double totalProfit = 0;
//     double totalQuantity = 0;

//     for (var doc in operations) {
//       var data = doc.data() as Map<String, dynamic>;
//       double quantity = (data['quantity'] as num?)?.toDouble() ?? 0;

//       totalPurchaseValue +=
//           ((data['purchase_value'] as num?)?.toDouble() ?? 0) * quantity;
//       totalPurchaseExpenses +=
//           (data['purchase_expenses'] as num?)?.toDouble() ?? 0;
//       totalNetPurchase += (data['net_purchase'] as num?)?.toDouble() ?? 0;
//       totalSaleValue +=
//           ((data['sale_value'] as num?)?.toDouble() ?? 0) * quantity;
//       totalSaleExpenses += (data['sale_expenses'] as num?)?.toDouble() ?? 0;
//       totalNetSale += (data['net_sale'] as num?)?.toDouble() ?? 0;
//       totalProfit += (data['total_profit'] as num?)?.toDouble() ?? 0;
//       totalQuantity += quantity;
//     }

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'إحصاءات عامة للعمليات النقدية',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(2),
//               1: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               _buildSummaryRow(
//                 'إجمالي عدد العمليات',
//                 totalCars.toStringAsFixed(0),
//               ),
//               _buildSummaryRow(
//                 'إجمالي عدد السيارات',
//                 totalQuantity.toStringAsFixed(0),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مبلغ الشراء',
//                 totalPurchaseValue.toStringAsFixed(2),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مصروفات الشراء',
//                 totalPurchaseExpenses.toStringAsFixed(2),
//               ),
//               _buildSummaryRow(
//                 'صافي الشراء',
//                 totalNetPurchase.toStringAsFixed(2),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مبلغ البيع',
//                 totalSaleValue.toStringAsFixed(2),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مصروفات البيع',
//                 totalSaleExpenses.toStringAsFixed(2),
//               ),
//               _buildSummaryRow('صافي البيع', totalNetSale.toStringAsFixed(2)),
//               _buildSummaryRow('إجمالي الربح', totalProfit.toStringAsFixed(2)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.TableRow _buildSummaryRow(String label, String value) {
//     return pdfLib.TableRow(
//       children: [
//         pdfLib.Padding(
//           padding: const pdfLib.EdgeInsets.all(8),
//           child: pdfLib.Text(
//             label,
//             style: pdfLib.TextStyle(
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//               fontSize: 14,
//             ),
//           ),
//         ),
//         pdfLib.Padding(
//           padding: const pdfLib.EdgeInsets.all(8),
//           child: pdfLib.Text(
//             value,
//             style: pdfLib.TextStyle(font: _arabicFont, fontSize: 14),
//           ),
//         ),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPdfOperationDetails(Map<String, dynamic> data) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'تفاصيل العملية النقدية',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             'اسم السيارة: ${data['car_name']}',
//             style: pdfLib.TextStyle(
//               fontSize: 18,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 20),

//           // جدول الموديل والعدد والمواصفات
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(2),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('الموديل'),
//                   _buildPdfHeaderCell('العدد'),
//                   _buildPdfHeaderCell('المواصفات'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['model'] ?? '-'),
//                   _buildPdfDataCell(data['quantity'].toString()),
//                   _buildPdfDataCell(data['specifications'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),

//           // جدول تفاصيل الشراء والبيع
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('المالك'),
//                   _buildPdfHeaderCell('معرض الشراء'),
//                   _buildPdfHeaderCell('تاريخ الشراء'),
//                   _buildPdfHeaderCell('المشتري'),
//                   _buildPdfHeaderCell('معرض البيع'),
//                   _buildPdfHeaderCell('تاريخ البيع'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['owner'] ?? '-'),
//                   _buildPdfDataCell(data['showroom_purchase'] ?? '-'),
//                   _buildPdfDataCell(data['purchase_date'] ?? '-'),
//                   _buildPdfDataCell(data['buyer'] ?? '-'),
//                   _buildPdfDataCell(data['showroom_sale'] ?? '-'),
//                   _buildPdfDataCell(data['sale_date'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),

//           // جدول القيم والمصروفات
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('قيمة الشراء'),
//                   _buildPdfHeaderCell('مصروفات الشراء'),
//                   _buildPdfHeaderCell('صافي الشراء'),
//                   _buildPdfHeaderCell('قيمة البيع'),
//                   _buildPdfHeaderCell('مصروفات البيع'),
//                   _buildPdfHeaderCell('صافي البيع'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['purchase_value'].toString()),
//                   _buildPdfDataCell(data['purchase_expenses'].toString()),
//                   _buildPdfDataCell(data['net_purchase'].toString()),
//                   _buildPdfDataCell(data['sale_value'].toString()),
//                   _buildPdfDataCell(data['sale_expenses'].toString()),
//                   _buildPdfDataCell(data['net_sale'].toString()),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),

//           // جدول الأرباح ومدة البقاء
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('الربح الشهري'),
//                   _buildPdfHeaderCell('الربح السنوي'),
//                   _buildPdfHeaderCell('الربح الكلي'),
//                   _buildPdfHeaderCell('مدة البقاء باليوم'),
//                   _buildPdfHeaderCell('مدة البقاء بالشهر'),
//                   _buildPdfHeaderCell('مدة البقاء بالسنة'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['monthly_profit'].toString()),
//                   _buildPdfDataCell(data['annual_profit'].toString()),
//                   _buildPdfDataCell(data['total_profit'].toString()),
//                   _buildPdfDataCell(data['stay_duration_days'].toString()),
//                   _buildPdfDataCell(data['stay_duration_months'].toString()),
//                   _buildPdfDataCell(data['stay_duration_years'].toString()),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),

//           // جدول النسبة المئوية والملاحظات
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(2),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('النسبة المئوية'),
//                   _buildPdfHeaderCell('ملاحظات'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['percentage'].toString()),
//                   _buildPdfDataCell(data['notes'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: _arabicFont,
//           fontSize: 12,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   // دالة مساعدة لعرض عناصر الإحصاءات
//   Widget _buildStatItem(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontSize: 16)),
//           Text(
//             value,
//             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'عمليات النقدى المسجلة',
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: BackButton(color: Colors.white),
//       ),
//       body: Stack(
//         children: [
//           Row(
//             children: [
//               // الجدول الجانبي للإحصاءات
//               Expanded(
//                 flex: 1,
//                 child: Container(
//                   padding: const EdgeInsets.all(16.0),
//                   color: Colors.grey[200],
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       const Text(
//                         'إحصاءات عامة',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       StreamBuilder<QuerySnapshot>(
//                         stream:
//                             FirebaseFirestore.instance
//                                 .collection('cash')
//                                 .orderBy('purchase_date', descending: false)
//                                 .snapshots(),
//                         builder: (context, snapshot) {
//                           if (snapshot.connectionState ==
//                               ConnectionState.waiting) {
//                             return const Center(
//                               child: CircularProgressIndicator(),
//                             );
//                           }

//                           if (snapshot.hasError) {
//                             return Center(
//                               child: Text('حدث خطأ: ${snapshot.error}'),
//                             );
//                           }

//                           if (!snapshot.hasData ||
//                               snapshot.data!.docs.isEmpty) {
//                             return const Center(
//                               child: Text('لا توجد بيانات مسجلة.'),
//                             );
//                           }

//                           double totalCars =
//                               snapshot.data!.docs.length.toDouble();
//                           double totalPurchaseValue = 0;
//                           double totalPurchaseExpenses = 0;
//                           double totalNetPurchase = 0;
//                           double totalSaleValue = 0;
//                           double totalSaleExpenses = 0;
//                           double totalNetSale = 0;
//                           double totalProfit = 0;
//                           double totalQuantity = 0;

//                           for (var doc in snapshot.data!.docs) {
//                             var data = doc.data() as Map<String, dynamic>;
//                             double quantity =
//                                 (data['quantity'] as num?)?.toDouble() ?? 0;

//                             totalPurchaseValue +=
//                                 ((data['purchase_value'] as num?)?.toDouble() ??
//                                     0) *
//                                 quantity;
//                             totalPurchaseExpenses +=
//                                 (data['purchase_expenses'] as num?)
//                                     ?.toDouble() ??
//                                 0;
//                             totalNetPurchase +=
//                                 (data['net_purchase'] as num?)?.toDouble() ?? 0;
//                             totalSaleValue +=
//                                 ((data['sale_value'] as num?)?.toDouble() ??
//                                     0) *
//                                 quantity;
//                             totalSaleExpenses +=
//                                 (data['sale_expenses'] as num?)?.toDouble() ??
//                                 0;
//                             totalNetSale +=
//                                 (data['net_sale'] as num?)?.toDouble() ?? 0;
//                             totalProfit +=
//                                 (data['total_profit'] as num?)?.toDouble() ?? 0;
//                             totalQuantity += quantity;
//                           }

//                           return Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildStatItem(
//                                 'إجمالي عدد العمليات',
//                                 totalCars.toStringAsFixed(0),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي عدد السيارات',
//                                 totalQuantity.toStringAsFixed(0),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مبلغ الشراء',
//                                 totalPurchaseValue.toStringAsFixed(2),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مصروفات الشراء',
//                                 totalPurchaseExpenses.toStringAsFixed(2),
//                               ),
//                               _buildStatItem(
//                                 'صافي الشراء',
//                                 totalNetPurchase.toStringAsFixed(2),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مبلغ البيع',
//                                 totalSaleValue.toStringAsFixed(2),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مصروفات البيع',
//                                 totalSaleExpenses.toStringAsFixed(2),
//                               ),
//                               _buildStatItem(
//                                 'صافي البيع',
//                                 totalNetSale.toStringAsFixed(2),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي الربح',
//                                 totalProfit.toStringAsFixed(2),
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               // الجداول الرئيسية للسيارات
//               Expanded(
//                 flex: 3,
//                 child: StreamBuilder<QuerySnapshot>(
//                   stream:
//                       FirebaseFirestore.instance
//                           .collection('cash')
//                           .orderBy('purchase_date', descending: false)
//                           .snapshots(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const Center(child: CircularProgressIndicator());
//                     }

//                     if (snapshot.hasError) {
//                       return Center(child: Text('حدث خطأ: ${snapshot.error}'));
//                     }

//                     if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                       return const Center(child: Text('لا توجد بيانات مسجلة.'));
//                     }

//                     return ListView.builder(
//                       padding: const EdgeInsets.all(16.0),
//                       itemCount: snapshot.data!.docs.length,
//                       itemBuilder: (context, index) {
//                         var data =
//                             snapshot.data!.docs[index].data()
//                                 as Map<String, dynamic>;
//                         return Card(
//                           elevation: 3,
//                           margin: const EdgeInsets.only(bottom: 16),
//                           child: Padding(
//                             padding: const EdgeInsets.all(12.0),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 Text(
//                                   'اسم السيارة: ${data['car_name']}',
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 // جدول الموديل والعدد والمواصفات
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(2),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الموديل',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'العدد',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'المواصفات',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['model'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['quantity'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['specifications'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 // جدول تفاصيل الشراء والبيع
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(1),
//                                     3: FlexColumnWidth(1),
//                                     4: FlexColumnWidth(1),
//                                     5: FlexColumnWidth(1),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'المالك',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'معرض الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'تاريخ الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'المشتري',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'معرض البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'تاريخ البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['owner'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['showroom_purchase'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['purchase_date'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['buyer'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['showroom_sale'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['sale_date'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 // جدول القيم والمصروفات
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(1),
//                                     3: FlexColumnWidth(1),
//                                     4: FlexColumnWidth(1),
//                                     5: FlexColumnWidth(1),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'قيمة الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مصروفات الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'صافي الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'قيمة البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مصروفات البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'صافي البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['purchase_value'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['purchase_expenses']
//                                                 .toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['net_purchase'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['sale_value'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['sale_expenses'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['net_sale'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 // جدول الأرباح ومدة البقاء
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(1),
//                                     3: FlexColumnWidth(1),
//                                     4: FlexColumnWidth(1),
//                                     5: FlexColumnWidth(1),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الربح الشهري',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الربح السنوي',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الربح الكلي',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مدة البقاء باليوم',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مدة البقاء بالشهر',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مدة البقاء بالسنة',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['monthly_profit'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['annual_profit'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['total_profit'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['stay_duration_days']
//                                                 .toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['stay_duration_months']
//                                                 .toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['stay_duration_years']
//                                                 .toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 // جدول النسبة المئوية والملاحظات
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(2),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'النسبة المئوية',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'ملاحظات',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['percentage'].toString(),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['notes'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//           // مؤشر التحميل
//           if (_isGeneratingPdf)
//             Container(
//               color: Colors.black.withOpacity(0.5),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                       strokeWidth: 5,
//                     ),
//                     const SizedBox(height: 20),
//                     const Text(
//                       'جارٍ إنشاء الملف... من فضلك انتظر',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed:
//             _isGeneratingPdf
//                 ? null
//                 : () async {
//                   final query =
//                       await FirebaseFirestore.instance.collection('cash').get();
//                   await generateCashOperationsPDF(query.docs);
//                 },
//         child: const Icon(Icons.picture_as_pdf),
//         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
//         tooltip: 'إنشاء PDF لجميع العمليات النقدية',
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat("#,##0.00", "en_US");

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         double? parsedValue = double.tryParse(value);
//         return parsedValue != null ? numberFormat.format(parsedValue) : "0.00";
//       }
//       return "0.00";
//     } catch (e) {
//       return "0.00";
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pdfLib;
// import 'package:printing/printing.dart';
// import 'package:flutter/services.dart';

// class CashOperations extends StatefulWidget {
//   CashOperations({super.key});

//   @override
//   State<CashOperations> createState() => _CashOperationsState();
// }

// class _CashOperationsState extends State<CashOperations> {
//   pdfLib.Font? _arabicFont;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadArabicFont();
//   }

//   Future<void> _loadArabicFont() async {
//     try {
//       final fontData = await rootBundle.load(
//         'assets/fonts/Amiri/Amiri-Regular.ttf',
//       );
//       setState(() {
//         _arabicFont = pdfLib.Font.ttf(fontData);
//       });
//     } catch (e) {
//       debugPrint('Failed to load font: $e');
//     }
//   }

//   Future<void> generateCashOperationsPDF(
//     List<DocumentSnapshot> operations,
//   ) async {
//     if (_arabicFont == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
//       return;
//     }

//     setState(() {
//       _isGeneratingPdf = true;
//     });

//     try {
//       final pdf = pdfLib.Document(
//         theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//       );

//       operations.sort((a, b) {
//         final aData = a.data() as Map<String, dynamic>;
//         final bData = b.data() as Map<String, dynamic>;
//         final aDate = aData['purchase_date'] ?? '';
//         final bDate = bData['purchase_date'] ?? '';
//         return bDate.compareTo(aDate);
//       });

//       pdf.addPage(
//         pdfLib.MultiPage(
//           pageFormat: PdfPageFormat.a4,
//           theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//           build: (context) => [_buildPdfSummaryPage(operations)],
//         ),
//       );

//       for (var operation in operations) {
//         final operationData = operation.data() as Map<String, dynamic>;

//         pdf.addPage(
//           pdfLib.MultiPage(
//             pageFormat: PdfPageFormat.a4,
//             theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
//             build: (context) => [_buildPdfOperationDetails(operationData)],
//           ),
//         );
//       }

//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//         name:
//             'كشف_حساب_العمليات_النقدية_${DateTime.now().millisecondsSinceEpoch}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
//     } finally {
//       setState(() {
//         _isGeneratingPdf = false;
//       });
//     }
//   }

//   pdfLib.Widget _buildPdfSummaryPage(List<DocumentSnapshot> operations) {
//     double totalCars = operations.length.toDouble();
//     double totalPurchaseValue = 0;
//     double totalPurchaseExpenses = 0;
//     double totalNetPurchase = 0;
//     double totalSaleValue = 0;
//     double totalSaleExpenses = 0;
//     double totalNetSale = 0;
//     double totalProfit = 0;
//     double totalQuantity = 0;

//     for (var doc in operations) {
//       var data = doc.data() as Map<String, dynamic>;
//       double quantity = (data['quantity'] as num?)?.toDouble() ?? 0;

//       totalPurchaseValue +=
//           ((data['purchase_value'] as num?)?.toDouble() ?? 0) * quantity;
//       totalPurchaseExpenses +=
//           (data['purchase_expenses'] as num?)?.toDouble() ?? 0;
//       totalNetPurchase += (data['net_purchase'] as num?)?.toDouble() ?? 0;
//       totalSaleValue +=
//           ((data['sale_value'] as num?)?.toDouble() ?? 0) * quantity;
//       totalSaleExpenses += (data['sale_expenses'] as num?)?.toDouble() ?? 0;
//       totalNetSale += (data['net_sale'] as num?)?.toDouble() ?? 0;
//       totalProfit += (data['total_profit'] as num?)?.toDouble() ?? 0;
//       totalQuantity += quantity;
//     }

//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'إحصاءات عامة للعمليات النقدية',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(2),
//               1: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               _buildSummaryRow('إجمالي عدد العمليات', formatNumber(totalCars)),
//               _buildSummaryRow(
//                 'إجمالي عدد السيارات',
//                 formatNumber(totalQuantity),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مبلغ الشراء',
//                 formatNumber(totalPurchaseValue),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مصروفات الشراء',
//                 formatNumber(totalPurchaseExpenses),
//               ),
//               _buildSummaryRow('صافي الشراء', formatNumber(totalNetPurchase)),
//               _buildSummaryRow(
//                 'إجمالي مبلغ البيع',
//                 formatNumber(totalSaleValue),
//               ),
//               _buildSummaryRow(
//                 'إجمالي مصروفات البيع',
//                 formatNumber(totalSaleExpenses),
//               ),
//               _buildSummaryRow('صافي البيع', formatNumber(totalNetSale)),
//               _buildSummaryRow('إجمالي الربح', formatNumber(totalProfit)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.TableRow _buildSummaryRow(String label, String value) {
//     return pdfLib.TableRow(
//       children: [
//         pdfLib.Padding(
//           padding: const pdfLib.EdgeInsets.all(8),
//           child: pdfLib.Text(
//             label,
//             style: pdfLib.TextStyle(
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//               fontSize: 14,
//             ),
//           ),
//         ),
//         pdfLib.Padding(
//           padding: const pdfLib.EdgeInsets.all(8),
//           child: pdfLib.Text(
//             value,
//             style: pdfLib.TextStyle(font: _arabicFont, fontSize: 14),
//           ),
//         ),
//       ],
//     );
//   }

//   pdfLib.Widget _buildPdfOperationDetails(Map<String, dynamic> data) {
//     return pdfLib.Directionality(
//       textDirection: pdfLib.TextDirection.rtl,
//       child: pdfLib.Column(
//         children: [
//           pdfLib.Text(
//             'تفاصيل العملية النقدية',
//             style: pdfLib.TextStyle(
//               fontSize: 24,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 10),
//           pdfLib.Text(
//             'اسم السيارة: ${data['car_name']}',
//             style: pdfLib.TextStyle(
//               fontSize: 18,
//               fontWeight: pdfLib.FontWeight.bold,
//               font: _arabicFont,
//             ),
//           ),
//           pdfLib.SizedBox(height: 20),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(2),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('الموديل'),
//                   _buildPdfHeaderCell('العدد'),
//                   _buildPdfHeaderCell('المواصفات'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['model'] ?? '-'),
//                   _buildPdfDataCell(formatNumber(data['quantity'])),
//                   _buildPdfDataCell(data['specifications'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('المالك'),
//                   _buildPdfHeaderCell('معرض الشراء'),
//                   _buildPdfHeaderCell('تاريخ الشراء'),
//                   _buildPdfHeaderCell('المشتري'),
//                   _buildPdfHeaderCell('معرض البيع'),
//                   _buildPdfHeaderCell('تاريخ البيع'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(data['owner'] ?? '-'),
//                   _buildPdfDataCell(data['showroom_purchase'] ?? '-'),
//                   _buildPdfDataCell(data['purchase_date'] ?? '-'),
//                   _buildPdfDataCell(data['buyer'] ?? '-'),
//                   _buildPdfDataCell(data['showroom_sale'] ?? '-'),
//                   _buildPdfDataCell(data['sale_date'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('قيمة الشراء'),
//                   _buildPdfHeaderCell('مصروفات الشراء'),
//                   _buildPdfHeaderCell('صافي الشراء'),
//                   _buildPdfHeaderCell('قيمة البيع'),
//                   _buildPdfHeaderCell('مصروفات البيع'),
//                   _buildPdfHeaderCell('صافي البيع'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(formatNumber(data['purchase_value'])),
//                   _buildPdfDataCell(formatNumber(data['purchase_expenses'])),
//                   _buildPdfDataCell(formatNumber(data['net_purchase'])),
//                   _buildPdfDataCell(formatNumber(data['sale_value'])),
//                   _buildPdfDataCell(formatNumber(data['sale_expenses'])),
//                   _buildPdfDataCell(formatNumber(data['net_sale'])),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(1),
//               2: pdfLib.FlexColumnWidth(1),
//               3: pdfLib.FlexColumnWidth(1),
//               4: pdfLib.FlexColumnWidth(1),
//               5: pdfLib.FlexColumnWidth(1),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('الربح الشهري'),
//                   _buildPdfHeaderCell('الربح السنوي'),
//                   _buildPdfHeaderCell('الربح الكلي'),
//                   _buildPdfHeaderCell('مدة البقاء باليوم'),
//                   _buildPdfHeaderCell('مدة البقاء بالشهر'),
//                   _buildPdfHeaderCell('مدة البقاء بالسنة'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(formatNumber(data['monthly_profit'])),
//                   _buildPdfDataCell(formatNumber(data['annual_profit'])),
//                   _buildPdfDataCell(formatNumber(data['total_profit'])),
//                   _buildPdfDataCell(formatNumber(data['stay_duration_days'])),
//                   _buildPdfDataCell(formatNumber(data['stay_duration_months'])),
//                   _buildPdfDataCell(formatNumber(data['stay_duration_years'])),
//                 ],
//               ),
//             ],
//           ),
//           pdfLib.SizedBox(height: 15),
//           pdfLib.Table(
//             border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
//             columnWidths: {
//               0: pdfLib.FlexColumnWidth(1),
//               1: pdfLib.FlexColumnWidth(2),
//             },
//             children: [
//               pdfLib.TableRow(
//                 decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
//                 children: [
//                   _buildPdfHeaderCell('النسبة المئوية'),
//                   _buildPdfHeaderCell('ملاحظات'),
//                 ],
//               ),
//               pdfLib.TableRow(
//                 children: [
//                   _buildPdfDataCell(formatNumber(data['percentage'])),
//                   _buildPdfDataCell(data['notes'] ?? '-'),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfHeaderCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(
//           fontWeight: pdfLib.FontWeight.bold,
//           font: _arabicFont,
//           fontSize: 12,
//         ),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   pdfLib.Widget _buildPdfDataCell(String text) {
//     return pdfLib.Padding(
//       padding: const pdfLib.EdgeInsets.all(8),
//       child: pdfLib.Text(
//         text,
//         style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
//         textAlign: pdfLib.TextAlign.center,
//       ),
//     );
//   }

//   Widget _buildStatItem(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontSize: 16)),
//           Text(
//             formatNumber(double.tryParse(value) ?? 0),
//             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'عمليات النقدى المسجلة',
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Colors.blue.shade800,
//         iconTheme: const IconThemeData(color: Colors.white),
//         leading: BackButton(color: Colors.white),
//       ),
//       body: Stack(
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 flex: 1,
//                 child: Container(
//                   padding: const EdgeInsets.all(16.0),
//                   color: Colors.grey[200],
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       const Text(
//                         'إحصاءات عامة',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       StreamBuilder<QuerySnapshot>(
//                         stream:
//                             FirebaseFirestore.instance
//                                 .collection('cash')
//                                 .orderBy('purchase_date', descending: false)
//                                 .snapshots(),
//                         builder: (context, snapshot) {
//                           if (snapshot.connectionState ==
//                               ConnectionState.waiting) {
//                             return const Center(
//                               child: CircularProgressIndicator(),
//                             );
//                           }

//                           if (snapshot.hasError) {
//                             return Center(
//                               child: Text('حدث خطأ: ${snapshot.error}'),
//                             );
//                           }

//                           if (!snapshot.hasData ||
//                               snapshot.data!.docs.isEmpty) {
//                             return const Center(
//                               child: Text('لا توجد بيانات مسجلة.'),
//                             );
//                           }

//                           double totalCars =
//                               snapshot.data!.docs.length.toDouble();
//                           double totalPurchaseValue = 0;
//                           double totalPurchaseExpenses = 0;
//                           double totalNetPurchase = 0;
//                           double totalSaleValue = 0;
//                           double totalSaleExpenses = 0;
//                           double totalNetSale = 0;
//                           double totalProfit = 0;
//                           double totalQuantity = 0;

//                           for (var doc in snapshot.data!.docs) {
//                             var data = doc.data() as Map<String, dynamic>;
//                             double quantity =
//                                 (data['quantity'] as num?)?.toDouble() ?? 0;

//                             totalPurchaseValue +=
//                                 ((data['purchase_value'] as num?)?.toDouble() ??
//                                     0) *
//                                 quantity;
//                             totalPurchaseExpenses +=
//                                 (data['purchase_expenses'] as num?)
//                                     ?.toDouble() ??
//                                 0;
//                             totalNetPurchase +=
//                                 (data['net_purchase'] as num?)?.toDouble() ?? 0;
//                             totalSaleValue +=
//                                 ((data['sale_value'] as num?)?.toDouble() ??
//                                     0) *
//                                 quantity;
//                             totalSaleExpenses +=
//                                 (data['sale_expenses'] as num?)?.toDouble() ??
//                                 0;
//                             totalNetSale +=
//                                 (data['net_sale'] as num?)?.toDouble() ?? 0;
//                             totalProfit +=
//                                 (data['total_profit'] as num?)?.toDouble() ?? 0;
//                             totalQuantity += quantity;
//                           }

//                           return Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildStatItem(
//                                 'إجمالي عدد العمليات',
//                                 totalCars.toString(),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي عدد السيارات',
//                                 totalQuantity.toString(),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مبلغ الشراء',
//                                 totalPurchaseValue.toString(),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مصروفات الشراء',
//                                 totalPurchaseExpenses.toString(),
//                               ),
//                               _buildStatItem(
//                                 'صافي الشراء',
//                                 totalNetPurchase.toString(),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مبلغ البيع',
//                                 totalSaleValue.toString(),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي مصروفات البيع',
//                                 totalSaleExpenses.toString(),
//                               ),
//                               _buildStatItem(
//                                 'صافي البيع',
//                                 totalNetSale.toString(),
//                               ),
//                               _buildStatItem(
//                                 'إجمالي الربح',
//                                 totalProfit.toString(),
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Expanded(
//                 flex: 3,
//                 child: StreamBuilder<QuerySnapshot>(
//                   stream:
//                       FirebaseFirestore.instance
//                           .collection('cash')
//                           .orderBy('purchase_date', descending: false)
//                           .snapshots(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const Center(child: CircularProgressIndicator());
//                     }

//                     if (snapshot.hasError) {
//                       return Center(child: Text('حدث خطأ: ${snapshot.error}'));
//                     }

//                     if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                       return const Center(child: Text('لا توجد بيانات مسجلة.'));
//                     }

//                     return ListView.builder(
//                       padding: const EdgeInsets.all(16.0),
//                       itemCount: snapshot.data!.docs.length,
//                       itemBuilder: (context, index) {
//                         var data =
//                             snapshot.data!.docs[index].data()
//                                 as Map<String, dynamic>;
//                         return Card(
//                           elevation: 3,
//                           margin: const EdgeInsets.only(bottom: 16),
//                           child: Padding(
//                             padding: const EdgeInsets.all(12.0),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 Text(
//                                   'اسم السيارة: ${data['car_name']}',
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(2),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الموديل',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'العدد',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'المواصفات',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['model'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['quantity']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['specifications'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(1),
//                                     3: FlexColumnWidth(1),
//                                     4: FlexColumnWidth(1),
//                                     5: FlexColumnWidth(1),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'المالك',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'معرض الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'تاريخ الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'المشتري',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'معرض البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'تاريخ البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['owner'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['showroom_purchase'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['purchase_date'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['buyer'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['showroom_sale'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['sale_date'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(1),
//                                     3: FlexColumnWidth(1),
//                                     4: FlexColumnWidth(1),
//                                     5: FlexColumnWidth(1),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'قيمة الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مصروفات الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'صافي الشراء',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'قيمة البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مصروفات البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'صافي البيع',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(
//                                               data['purchase_value'],
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(
//                                               data['purchase_expenses'],
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['net_purchase']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['sale_value']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['sale_expenses']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['net_sale']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(1),
//                                     2: FlexColumnWidth(1),
//                                     3: FlexColumnWidth(1),
//                                     4: FlexColumnWidth(1),
//                                     5: FlexColumnWidth(1),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الربح الشهري',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الربح السنوي',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'الربح الكلي',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مدة البقاء باليوم',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مدة البقاء بالشهر',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'مدة البقاء بالسنة',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(
//                                               data['monthly_profit'],
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['annual_profit']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['total_profit']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(
//                                               data['stay_duration_days'],
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(
//                                               data['stay_duration_months'],
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(
//                                               data['stay_duration_years'],
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Table(
//                                   border: TableBorder.all(
//                                     color: Colors.blue.shade800,
//                                     width: 1.5,
//                                   ),
//                                   columnWidths: const {
//                                     0: FlexColumnWidth(1),
//                                     1: FlexColumnWidth(2),
//                                   },
//                                   children: [
//                                     TableRow(
//                                       decoration: BoxDecoration(
//                                         color: Colors.blue.shade50,
//                                       ),
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'النسبة المئوية',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             'ملاحظات',
//                                             textAlign: TextAlign.center,
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     TableRow(
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             formatNumber(data['percentage']),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Text(
//                                             data['notes'] ?? '-',
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//           if (_isGeneratingPdf)
//             Container(
//               color: Colors.black.withOpacity(0.5),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                       strokeWidth: 5,
//                     ),
//                     const SizedBox(height: 20),
//                     const Text(
//                       'جارٍ إنشاء الملف... من فضلك انتظر',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed:
//             _isGeneratingPdf
//                 ? null
//                 : () async {
//                   final query =
//                       await FirebaseFirestore.instance.collection('cash').get();
//                   await generateCashOperationsPDF(query.docs);
//                 },
//         child: const Icon(Icons.picture_as_pdf),
//         backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
//         tooltip: 'إنشاء PDF لجميع العمليات النقدية',
//       ),
//     );
//   }

//   String formatNumber(dynamic value) {
//     final numberFormat = NumberFormat('#,##0.##', 'ar');

//     try {
//       if (value is num) {
//         return numberFormat.format(value);
//       } else if (value is String) {
//         String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
//         double? parsedValue = double.tryParse(cleanValue);
//         return parsedValue != null ? numberFormat.format(parsedValue) : '0';
//       }
//       return '0';
//     } catch (e) {
//       return '0';
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class CashOperations extends StatefulWidget {
  CashOperations({super.key});

  @override
  State<CashOperations> createState() => _CashOperationsState();
}

class _CashOperationsState extends State<CashOperations> {
  pdfLib.Font? _arabicFont;
  bool _isGeneratingPdf = false;
  String? _editingDocId;
  final Map<String, TextEditingController> _editControllers = {};

  @override
  void initState() {
    super.initState();
    _loadArabicFont();
  }

  @override
  void dispose() {
    _editControllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      setState(() {
        _arabicFont = pdfLib.Font.ttf(fontData);
      });
    } catch (e) {
      debugPrint('Failed to load font: $e');
    }
  }

  void _startEditing(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    setState(() {
      _editingDocId = doc.id;
      // Initialize controllers with current data
      _editControllers.clear();
      data.forEach((key, value) {
        _editControllers[key] = TextEditingController(
          text: value?.toString() ?? '',
        );
      });
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingDocId = null;
      _editControllers.clear();
    });
  }

  Future<void> _saveChanges(String docId) async {
    try {
      // تحويل القيم إلى الأرقام مع توفير قيم افتراضية
      final quantity =
          double.tryParse(_editControllers['quantity']?.text ?? '0') ?? 0;
      final purchaseValue =
          double.tryParse(_editControllers['purchase_value']?.text ?? '0') ?? 0;
      final purchaseExpenses =
          double.tryParse(_editControllers['purchase_expenses']?.text ?? '0') ??
          0;
      final saleValue =
          double.tryParse(_editControllers['sale_value']?.text ?? '0') ?? 0;
      final saleExpenses =
          double.tryParse(_editControllers['sale_expenses']?.text ?? '0') ?? 0;

      final updatedData = {
        'car_name': _editControllers['car_name']?.text ?? '',
        'model': _editControllers['model']?.text ?? '',
        'quantity': quantity,
        'specifications': _editControllers['specifications']?.text ?? '',
        'owner': _editControllers['owner']?.text ?? '',
        'showroom_purchase': _editControllers['showroom_purchase']?.text ?? '',
        'purchase_date': _editControllers['purchase_date']?.text ?? '',
        'purchase_value': purchaseValue,
        'purchase_expenses': purchaseExpenses,
        'buyer': _editControllers['buyer']?.text ?? '',
        'showroom_sale': _editControllers['showroom_sale']?.text ?? '',
        'sale_date': _editControllers['sale_date']?.text ?? '',
        'sale_value': saleValue,
        'sale_expenses': saleExpenses,
        'notes': _editControllers['notes']?.text ?? '',
      };

      // حساب القيم المشتقة
      final netPurchase = (purchaseValue * quantity) + purchaseExpenses;
      final netSale = (saleValue * quantity) + saleExpenses;
      final totalProfit = netSale - netPurchase;

      updatedData['net_purchase'] = netPurchase;
      updatedData['net_sale'] = netSale;
      updatedData['total_profit'] = totalProfit;

      // حساب مدة البقاء
      final purchaseDateStr = updatedData['purchase_date'] as String;
      final saleDateStr = updatedData['sale_date'] as String;

      if (purchaseDateStr.isNotEmpty && saleDateStr.isNotEmpty) {
        try {
          final purchaseDate = DateFormat('yyyy-MM-dd').parse(purchaseDateStr);
          final saleDate = DateFormat('yyyy-MM-dd').parse(saleDateStr);
          final difference = saleDate.difference(purchaseDate);

          final stayDays = difference.inDays.toDouble();
          final stayMonths = stayDays / 30;
          final stayYears = stayDays / 365;

          updatedData['stay_duration_days'] = stayDays;
          updatedData['stay_duration_months'] = stayMonths;
          updatedData['stay_duration_years'] = stayYears;

          // حساب الأرباح الشهرية والسنوية
          if (stayDays > 0) {
            updatedData['monthly_profit'] =
                stayMonths >= 1 ? totalProfit / stayMonths : 0;
            updatedData['annual_profit'] =
                stayYears >= 1 ? totalProfit / stayYears : 0;
            updatedData['percentage'] = (totalProfit / netPurchase) * 100;
          } else {
            updatedData['monthly_profit'] = 0;
            updatedData['annual_profit'] = 0;
            updatedData['percentage'] = 0;
          }
        } catch (e) {
          debugPrint('Error calculating dates: $e');
          // تعيين قيم افتراضية في حالة خطأ
          updatedData['stay_duration_days'] = 0;
          updatedData['stay_duration_months'] = 0;
          updatedData['stay_duration_years'] = 0;
          updatedData['monthly_profit'] = 0;
          updatedData['annual_profit'] = 0;
          updatedData['percentage'] = 0;
        }
      } else {
        updatedData['stay_duration_days'] = 0;
        updatedData['stay_duration_months'] = 0;
        updatedData['stay_duration_years'] = 0;
        updatedData['monthly_profit'] = 0;
        updatedData['annual_profit'] = 0;
        updatedData['percentage'] = 0;
      }

      await FirebaseFirestore.instance
          .collection('cash')
          .doc(docId)
          .update(updatedData);

      setState(() {
        _editingDocId = null;
        _editControllers.clear();
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم تحديث البيانات بنجاح')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء التحديث: $e')));
    }
  }

  Future<void> _deleteOperation(String docId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: const Text(
              'هل أنت متأكد من حذف هذه العملية؟ لا يمكن التراجع عن هذا الإجراء.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('حذف', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance.collection('cash').doc(docId).delete();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم حذف العملية بنجاح')));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
      }
    }
  }

  Future<void> generateCashOperationsPDF(
    List<DocumentSnapshot> operations,
  ) async {
    if (_arabicFont == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الخط العربي غير محمل')));
      return;
    }

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
      );

      operations.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;
        final aDate = aData['purchase_date'] ?? '';
        final bDate = bData['purchase_date'] ?? '';
        return bDate.compareTo(aDate);
      });

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build: (context) => [_buildPdfSummaryPage(operations)],
        ),
      );

      for (var operation in operations) {
        final operationData = operation.data() as Map<String, dynamic>;

        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build: (context) => [_buildPdfOperationDetails(operationData)],
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name:
            'كشف_حساب_العمليات_النقدية_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في إنشاء PDF: $e')));
    } finally {
      setState(() {
        _isGeneratingPdf = false;
      });
    }
  }

  pdfLib.Widget _buildPdfSummaryPage(List<DocumentSnapshot> operations) {
    double totalCars = operations.length.toDouble();
    double totalPurchaseValue = 0;
    double totalPurchaseExpenses = 0;
    double totalNetPurchase = 0;
    double totalSaleValue = 0;
    double totalSaleExpenses = 0;
    double totalNetSale = 0;
    double totalProfit = 0;
    double totalQuantity = 0;

    for (var doc in operations) {
      var data = doc.data() as Map<String, dynamic>;
      double quantity = (data['quantity'] as num?)?.toDouble() ?? 0;

      totalPurchaseValue +=
          ((data['purchase_value'] as num?)?.toDouble() ?? 0) * quantity;
      totalPurchaseExpenses +=
          (data['purchase_expenses'] as num?)?.toDouble() ?? 0;
      totalNetPurchase += (data['net_purchase'] as num?)?.toDouble() ?? 0;
      totalSaleValue +=
          ((data['sale_value'] as num?)?.toDouble() ?? 0) * quantity;
      totalSaleExpenses += (data['sale_expenses'] as num?)?.toDouble() ?? 0;
      totalNetSale += (data['net_sale'] as num?)?.toDouble() ?? 0;
      totalProfit += (data['total_profit'] as num?)?.toDouble() ?? 0;
      totalQuantity += quantity;
    }

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'إحصاءات عامة للعمليات النقدية',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 20),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(2),
              1: pdfLib.FlexColumnWidth(1),
            },
            children: [
              _buildSummaryRow('إجمالي عدد العمليات', formatNumber(totalCars)),
              _buildSummaryRow(
                'إجمالي عدد السيارات',
                formatNumber(totalQuantity),
              ),
              _buildSummaryRow(
                'إجمالي مبلغ الشراء',
                formatNumber(totalPurchaseValue),
              ),
              _buildSummaryRow(
                'إجمالي مصروفات الشراء',
                formatNumber(totalPurchaseExpenses),
              ),
              _buildSummaryRow('صافي الشراء', formatNumber(totalNetPurchase)),
              _buildSummaryRow(
                'إجمالي مبلغ البيع',
                formatNumber(totalSaleValue),
              ),
              _buildSummaryRow(
                'إجمالي مصروفات البيع',
                formatNumber(totalSaleExpenses),
              ),
              _buildSummaryRow('صافي البيع', formatNumber(totalNetSale)),
              _buildSummaryRow('إجمالي الربح', formatNumber(totalProfit)),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.TableRow _buildSummaryRow(String label, String value) {
    return pdfLib.TableRow(
      children: [
        pdfLib.Padding(
          padding: const pdfLib.EdgeInsets.all(8),
          child: pdfLib.Text(
            label,
            style: pdfLib.TextStyle(
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
              fontSize: 14,
            ),
          ),
        ),
        pdfLib.Padding(
          padding: const pdfLib.EdgeInsets.all(8),
          child: pdfLib.Text(
            value,
            style: pdfLib.TextStyle(font: _arabicFont, fontSize: 14),
          ),
        ),
      ],
    );
  }

  pdfLib.Widget _buildPdfOperationDetails(Map<String, dynamic> data) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'تفاصيل العملية النقدية',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            'اسم السيارة: ${data['car_name']}',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 20),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(2),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('الموديل'),
                  _buildPdfHeaderCell('العدد'),
                  _buildPdfHeaderCell('المواصفات'),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildPdfDataCell(data['model'] ?? '-'),
                  _buildPdfDataCell(formatNumber(data['quantity'])),
                  _buildPdfDataCell(data['specifications'] ?? '-'),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(1),
              3: pdfLib.FlexColumnWidth(1),
              4: pdfLib.FlexColumnWidth(1),
              5: pdfLib.FlexColumnWidth(1),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('المالك'),
                  _buildPdfHeaderCell('معرض الشراء'),
                  _buildPdfHeaderCell('تاريخ الشراء'),
                  _buildPdfHeaderCell('المشتري'),
                  _buildPdfHeaderCell('معرض البيع'),
                  _buildPdfHeaderCell('تاريخ البيع'),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildPdfDataCell(data['owner'] ?? '-'),
                  _buildPdfDataCell(data['showroom_purchase'] ?? '-'),
                  _buildPdfDataCell(data['purchase_date'] ?? '-'),
                  _buildPdfDataCell(data['buyer'] ?? '-'),
                  _buildPdfDataCell(data['showroom_sale'] ?? '-'),
                  _buildPdfDataCell(data['sale_date'] ?? '-'),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(1),
              3: pdfLib.FlexColumnWidth(1),
              4: pdfLib.FlexColumnWidth(1),
              5: pdfLib.FlexColumnWidth(1),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('قيمة الشراء'),
                  _buildPdfHeaderCell('مصروفات الشراء'),
                  _buildPdfHeaderCell('صافي الشراء'),
                  _buildPdfHeaderCell('قيمة البيع'),
                  _buildPdfHeaderCell('مصروفات البيع'),
                  _buildPdfHeaderCell('صافي البيع'),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildPdfDataCell(formatNumber(data['purchase_value'])),
                  _buildPdfDataCell(formatNumber(data['purchase_expenses'])),
                  _buildPdfDataCell(formatNumber(data['net_purchase'])),
                  _buildPdfDataCell(formatNumber(data['sale_value'])),
                  _buildPdfDataCell(formatNumber(data['sale_expenses'])),
                  _buildPdfDataCell(formatNumber(data['net_sale'])),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(1),
              3: pdfLib.FlexColumnWidth(1),
              4: pdfLib.FlexColumnWidth(1),
              5: pdfLib.FlexColumnWidth(1),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('الربح الشهري'),
                  _buildPdfHeaderCell('الربح السنوي'),
                  _buildPdfHeaderCell('الربح الكلي'),
                  _buildPdfHeaderCell('مدة البقاء باليوم'),
                  _buildPdfHeaderCell('مدة البقاء بالشهر'),
                  _buildPdfHeaderCell('مدة البقاء بالسنة'),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildPdfDataCell(formatNumber(data['monthly_profit'])),
                  _buildPdfDataCell(formatNumber(data['annual_profit'])),
                  _buildPdfDataCell(formatNumber(data['total_profit'])),
                  _buildPdfDataCell(formatNumber(data['stay_duration_days'])),
                  _buildPdfDataCell(formatNumber(data['stay_duration_months'])),
                  _buildPdfDataCell(formatNumber(data['stay_duration_years'])),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(color: PdfColors.blue, width: 1.5),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(2),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildPdfHeaderCell('النسبة المئوية'),
                  _buildPdfHeaderCell('ملاحظات'),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildPdfDataCell(formatNumber(data['percentage'])),
                  _buildPdfDataCell(data['notes'] ?? '-'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPdfHeaderCell(String text) {
    return pdfLib.Padding(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: _arabicFont,
          fontSize: 12,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(String text) {
    return pdfLib.Padding(
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(font: _arabicFont, fontSize: 12),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            formatNumber(double.tryParse(value) ?? 0),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField(
    String label,
    String fieldKey,
    String docId, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _editControllers[fieldKey],
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
              ),
              keyboardType:
                  isNumber ? TextInputType.number : TextInputType.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final isEditing = _editingDocId == doc.id;

    if (isEditing) {
      return Card(
        elevation: 3,
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تعديل العملية: ${data['car_name']}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.red),
                    onPressed: _cancelEditing,
                  ),
                ],
              ),
              Divider(),
              _buildEditableField('اسم السيارة', 'car_name', doc.id),
              _buildEditableField('الموديل', 'model', doc.id),
              _buildEditableField('العدد', 'quantity', doc.id, isNumber: true),
              _buildEditableField('المواصفات', 'specifications', doc.id),
              _buildEditableField('المالك', 'owner', doc.id),
              _buildEditableField('معرض الشراء', 'showroom_purchase', doc.id),
              _buildEditableField('تاريخ الشراء', 'purchase_date', doc.id),
              _buildEditableField(
                'قيمة الشراء',
                'purchase_value',
                doc.id,
                isNumber: true,
              ),
              _buildEditableField(
                'مصروفات الشراء',
                'purchase_expenses',
                doc.id,
                isNumber: true,
              ),
              _buildEditableField('المشتري', 'buyer', doc.id),
              _buildEditableField('معرض البيع', 'showroom_sale', doc.id),
              _buildEditableField('تاريخ البيع', 'sale_date', doc.id),
              _buildEditableField(
                'قيمة البيع',
                'sale_value',
                doc.id,
                isNumber: true,
              ),
              _buildEditableField(
                'مصروفات البيع',
                'sale_expenses',
                doc.id,
                isNumber: true,
              ),
              _buildEditableField('ملاحظات', 'notes', doc.id),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _saveChanges(doc.id),
                child: Text('حفظ التغييرات'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(flex: 1),
                Text(
                  'اسم السيارة: ${data['car_name']}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Spacer(flex: 1),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _startEditing(doc),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteOperation(doc.id),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Table(
              border: TableBorder.all(color: Colors.blue.shade800, width: 1.5),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.blue.shade50),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'الموديل',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'العدد',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'المواصفات',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['model'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['quantity']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['specifications'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Table(
              border: TableBorder.all(color: Colors.blue.shade800, width: 1.5),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.blue.shade50),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'المالك',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'معرض الشراء',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'تاريخ الشراء',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'المشتري',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'معرض البيع',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'تاريخ البيع',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['owner'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['showroom_purchase'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['purchase_date'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['buyer'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['showroom_sale'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['sale_date'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Table(
              border: TableBorder.all(color: Colors.blue.shade800, width: 1.5),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.blue.shade50),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'قيمة الشراء',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'مصروفات الشراء',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'صافي الشراء',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'قيمة البيع',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'مصروفات البيع',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'صافي البيع',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['purchase_value']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['purchase_expenses']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['net_purchase']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['sale_value']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['sale_expenses']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['net_sale']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Table(
              border: TableBorder.all(color: Colors.blue.shade800, width: 1.5),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.blue.shade50),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'الربح الشهري',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'الربح السنوي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'الربح الكلي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'مدة البقاء باليوم',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'مدة البقاء بالشهر',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'مدة البقاء بالسنة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['monthly_profit']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['annual_profit']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['total_profit']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['stay_duration_days']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['stay_duration_months']),
                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['stay_duration_years']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Table(
              border: TableBorder.all(color: Colors.blue.shade800, width: 1.5),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.blue.shade50),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'النسبة المئوية',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'ملاحظات',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formatNumber(data['percentage']),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        data['notes'] ?? '-',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'عمليات النقدى المسجلة',
          style: TextStyle(
            color: Colors.yellow,
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: BackButton(color: Colors.white),
      ),
      body: Stack(
        children: [
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  color: Colors.grey[200],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'إحصاءات عامة',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      StreamBuilder<QuerySnapshot>(
                        stream:
                            FirebaseFirestore.instance
                                .collection('cash')
                                .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (snapshot.hasError) {
                            return Center(
                              child: Text('حدث خطأ: ${snapshot.error}'),
                            );
                          }

                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Text('لا توجد بيانات مسجلة.'),
                            );
                          }

                          double totalCars =
                              snapshot.data!.docs.length.toDouble();
                          double totalPurchaseValue = 0;
                          double totalPurchaseExpenses = 0;
                          double totalNetPurchase = 0;
                          double totalSaleValue = 0;
                          double totalSaleExpenses = 0;
                          double totalNetSale = 0;
                          double totalProfit = 0;
                          double totalQuantity = 0;

                          for (var doc in snapshot.data!.docs) {
                            var data = doc.data() as Map<String, dynamic>;
                            double quantity =
                                (data['quantity'] as num?)?.toDouble() ?? 0;

                            totalPurchaseValue +=
                                ((data['purchase_value'] as num?)?.toDouble() ??
                                    0) *
                                quantity;
                            totalPurchaseExpenses +=
                                (data['purchase_expenses'] as num?)
                                    ?.toDouble() ??
                                0;
                            totalNetPurchase +=
                                (data['net_purchase'] as num?)?.toDouble() ?? 0;
                            totalSaleValue +=
                                ((data['sale_value'] as num?)?.toDouble() ??
                                    0) *
                                quantity;
                            totalSaleExpenses +=
                                (data['sale_expenses'] as num?)?.toDouble() ??
                                0;
                            totalNetSale +=
                                (data['net_sale'] as num?)?.toDouble() ?? 0;
                            totalProfit +=
                                (data['total_profit'] as num?)?.toDouble() ?? 0;
                            totalQuantity += quantity;
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildStatItem(
                                'إجمالي عدد العمليات',
                                totalCars.toString(),
                              ),
                              _buildStatItem(
                                'إجمالي عدد السيارات',
                                totalQuantity.toString(),
                              ),
                              _buildStatItem(
                                'إجمالي مبلغ الشراء',
                                totalPurchaseValue.toString(),
                              ),
                              _buildStatItem(
                                'إجمالي مصروفات الشراء',
                                totalPurchaseExpenses.toString(),
                              ),
                              _buildStatItem(
                                'صافي الشراء',
                                totalNetPurchase.toString(),
                              ),
                              _buildStatItem(
                                'إجمالي مبلغ البيع',
                                totalSaleValue.toString(),
                              ),
                              _buildStatItem(
                                'إجمالي مصروفات البيع',
                                totalSaleExpenses.toString(),
                              ),
                              _buildStatItem(
                                'صافي البيع',
                                totalNetSale.toString(),
                              ),
                              _buildStatItem(
                                'إجمالي الربح',
                                totalProfit.toString(),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance.collection('cash').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('حدث خطأ: ${snapshot.error}'));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('لا توجد بيانات مسجلة.'));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        return _buildOperationCard(snapshot.data!.docs[index]);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          if (_isGeneratingPdf)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 5,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'جارٍ إنشاء الملف... من فضلك انتظر',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            _isGeneratingPdf
                ? null
                : () async {
                  final query =
                      await FirebaseFirestore.instance.collection('cash').get();
                  await generateCashOperationsPDF(query.docs);
                },
        child: const Icon(Icons.picture_as_pdf),
        backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
        tooltip: 'إنشاء PDF لجميع العمليات النقدية',
      ),
    );
  }

  // String formatNumber(dynamic value) {
  //   final numberFormat = NumberFormat('#,##0.##', 'ar');

  //   try {
  //     if (value is num) {
  //       return numberFormat.format(value);
  //     } else if (value is String) {
  //       String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
  //       double? parsedValue = double.tryParse(cleanValue);
  //       return parsedValue != null ? numberFormat.format(parsedValue) : '0';
  //     }
  //     return '0';
  //   } catch (e) {
  //     return '0';
  //   }
  // }
  String formatNumber(dynamic value) {
    if (value == null) return '-';

    final numberFormat = NumberFormat('#,##0.##', 'ar');

    try {
      if (value is num) {
        return numberFormat.format(value);
      } else if (value is String) {
        String cleanValue = value.replaceAll(',', '').replaceAll('٬', '');
        double? parsedValue = double.tryParse(cleanValue);
        return parsedValue != null ? numberFormat.format(parsedValue) : '0';
      }
      return '0';
    } catch (e) {
      return '0';
    }
  }
}
