import 'dart:async';
import 'dart:io';
// import 'dart:typed_data';
// import 'package:firebase/firebase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:intl/intl.dart';
// import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart' as pdfLib;
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:file_picker/file_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:su_hesapey25/screens.dart/models/report_models.dart';

class PdfReportsService {
  // 3. قائمة بجميع التقارير
  static final List<ReportInfo> allReports = [
    ReportInfo(
      type: ReportType.availableCars,
      name: 'available_cars',
      arabicName: 'السيارات الموجودة',
      collectionName: 'available_cars',
      headerTitle: 'تقرير السيارات الموجودة',
      color: pdfLib.PdfColors.blue,
    ),
    ReportInfo(
      type: ReportType.cashOperations,
      name: 'cash_operations',
      arabicName: 'العمليات النقدية',
      collectionName: 'cash',
      headerTitle: 'كشف حساب العمليات النقدية',
      color: pdfLib.PdfColors.green,
    ),
    ReportInfo(
      type: ReportType.installmentCustomers,
      name: 'installment_customers',
      arabicName: 'العملاء بالأقساط الجارية',
      collectionName: 'installments',
      subCollectionName: 'payments',
      headerTitle: 'كشف حساب عميل الأقساط الجارية',
      color: pdfLib.PdfColors.blue,
    ),
    ReportInfo(
      type: ReportType.expiredInstallments,
      name: 'expired_installments',
      arabicName: 'العملاء بالأقساط المنتهية',
      collectionName: 'ex_installments',
      subCollectionName: 'payments',
      headerTitle: 'كشف حساب عميل الأقساط المنتهية',
      color: pdfLib.PdfColors.red,
    ),
    ReportInfo(
      type: ReportType.graceCustomers,
      name: 'grace_customers',
      arabicName: 'العملاء بالمهلة الجارية',
      collectionName: 'grace_periods',
      subCollectionName: 'payments',
      headerTitle: 'كشف حساب عميل المهلة الجارية',
      color: pdfLib.PdfColors.orange,
    ),
    ReportInfo(
      type: ReportType.expiredGrace,
      name: 'expired_grace',
      arabicName: 'العملاء بالمهلة المنتهية',
      collectionName: 'ex_grace',
      subCollectionName: 'payments',
      headerTitle: 'كشف حساب عميل المهلة المنتهية',
      color: pdfLib.PdfColors.purple,
    ),
    ReportInfo(
      type: ReportType.houseExpenses,
      name: 'house_expenses',
      arabicName: 'مصروفات المنزل',
      collectionName: 'house_expenses',
      headerTitle: 'تقرير المصروفات الشهرية',
      color: pdfLib.PdfColors.brown,
    ),
    ReportInfo(
      type: ReportType.salary,
      name: 'salary',
      arabicName: 'الراتب الشهري',
      collectionName: 'Salary_screen',
      headerTitle: 'ملخص الراتب الشهري',
      color: pdfLib.PdfColors.green,
    ),
    ReportInfo(
      type: ReportType.loans,
      name: 'loans',
      arabicName: 'القروض',
      collectionName: 'loans',
      subCollectionName: 'payments',
      headerTitle: 'كشف حساب قرض العميل',
      color: pdfLib.PdfColors.deepPurple,
    ),
    ReportInfo(
      type: ReportType.showroomAccount,
      name: 'showroom_account',
      arabicName: 'حساب المعرض',
      collectionName: 'showroom_transactions',
      headerTitle: 'كشف حساب المعرض',
      color: pdfLib.PdfColors.teal,
    ),
    ReportInfo(
      type: ReportType.soldCars,
      name: 'sold_cars',
      arabicName: 'السيارات المباعة',
      collectionName: 'sold_cars',
      headerTitle: 'كشف السيارات المباعة',
      color: pdfLib.PdfColors.blue,
    ),
    ReportInfo(
      type: ReportType.soldHomes,
      name: 'sold_homes',
      arabicName: 'العقارات المباعة',
      collectionName: 'sold_homes',
      headerTitle: 'كشف العقارات المباعة',
      color: pdfLib.PdfColors.green,
    ),
    ReportInfo(
      type: ReportType.soldIds,
      name: 'sold_ids',
      arabicName: 'البطاقات المباعة',
      collectionName: 'sold_ids',
      headerTitle: 'كشف البطاقات المباعة',
      color: pdfLib.PdfColors.orange,
    ),
    ReportInfo(
      type: ReportType.soldPhones,
      name: 'sold_phones',
      arabicName: 'الجوالات المباعة',
      collectionName: 'sold_phones',
      headerTitle: 'كشف الجوالات المباعة',
      color: pdfLib.PdfColors.purple,
    ),
    ReportInfo(
      type: ReportType.summary,
      name: 'summary',
      arabicName: 'ملخص الحسابات',
      collectionName: 'summary',
      headerTitle: 'ملخص الحسابات',
      color: pdfLib.PdfColors.pink,
    ),
  ];

  // 4. دالة جلب البيانات
  static Future<List<dynamic>> _fetchData(ReportInfo reportInfo) async {
    try {
      switch (reportInfo.type) {
        case ReportType.availableCars:
        case ReportType.houseExpenses:
        case ReportType.salary:
        case ReportType.showroomAccount:
        case ReportType.soldCars:
        case ReportType.soldHomes:
        case ReportType.soldIds:
        case ReportType.soldPhones:
          final snapshot =
              await FirebaseFirestore.instance
                  .collection(reportInfo.collectionName)
                  .get();
          // إرجاع البيانات مع الـ id والـ timestamp
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            data['timestamp'] =
                doc.data()['timestamp'] ??
                doc.data()['createdAt'] ??
                Timestamp.now();
            return data;
          }).toList();

        case ReportType.cashOperations:
        case ReportType.installmentCustomers:
        case ReportType.expiredInstallments:
        case ReportType.graceCustomers:
        case ReportType.expiredGrace:
        case ReportType.loans:
          final snapshot =
              await FirebaseFirestore.instance
                  .collection(reportInfo.collectionName)
                  .get();
          return snapshot.docs;

        case ReportType.summary:
          final results = await Future.wait([
            _fetchInstallmentDataForPdf(false),
            _fetchInstallmentDataForPdf(true),
            _fetchGracePeriodDataForPdf(false),
            _fetchGracePeriodDataForPdf(true),
            _fetchCashDataForPdf(),
            _fetchSalesDataForPdf(),
          ]);
          return results;

        default:
          return [];
      }
    } catch (e) {
      debugPrint('Error fetching data for ${reportInfo.arabicName}: $e');
      return [];
    }
  }

  // 4. دالة جلب البيانات
  // static Future<List<dynamic>> _fetchData(ReportInfo reportInfo) async {
  //   try {
  //     switch (reportInfo.type) {
  //       case ReportType.houseExpenses:
  //       case ReportType.salary:
  //         // لمصروفات المنزل والراتب: جلب البيانات مرتبة حسب السنة ثم الشهر
  //         final snapshot =
  //             await FirebaseFirestore.instance
  //                 .collection(reportInfo.collectionName)
  //                 .get();

  //         return snapshot.docs.map((doc) {
  //           final data = doc.data();
  //           data['id'] = doc.id;

  //           // إضافة timestamp بناءً على السنة والشهر إذا لم يكن موجوداً
  //           if (data['timestamp'] == null) {
  //             final year =
  //                 int.tryParse(data['السنة']?.toString() ?? '2000') ?? 2000;
  //             final month = int.tryParse(data['الشهر']?.toString() ?? '1') ?? 1;

  //             // إنشاء timestamp تقريبي بناءً على السنة والشهر
  //             final date = DateTime(year, month, 1);
  //             data['timestamp'] = Timestamp.fromDate(date);
  //           }

  //           return data;
  //         }).toList();

  //       case ReportType.soldIds:
  //         // للبطاقات المباعة: جلب البيانات
  //         final snapshot =
  //             await FirebaseFirestore.instance
  //                 .collection(reportInfo.collectionName)
  //                 .get();

  //         return snapshot.docs.map((doc) {
  //           final data = doc.data();
  //           data['id'] = doc.id;

  //           // إذا كان هناك مسلسل، نستخدمه لإنشاء timestamp تقريبي
  //           if (data['timestamp'] == null && data['المسلسل'] != null) {
  //             final serial = int.tryParse(data['المسلسل'].toString()) ?? 0;
  //             if (serial > 0) {
  //               // تقدير التاريخ بناءً على المسلسل (زيادة يوم لكل مسلسل)
  //               final date = DateTime.now().subtract(
  //                 Duration(days: serial * 30),
  //               );
  //               data['timestamp'] = Timestamp.fromDate(date);
  //             }
  //           }

  //           if (data['timestamp'] == null) {
  //             data['timestamp'] = Timestamp.now();
  //           }

  //           return data;
  //         }).toList();

  //       case ReportType.availableCars:
  //       case ReportType.showroomAccount:
  //       case ReportType.soldCars:
  //       case ReportType.soldHomes:
  //       case ReportType.soldPhones:
  //         final snapshot =
  //             await FirebaseFirestore.instance
  //                 .collection(reportInfo.collectionName)
  //                 .get();

  //         return snapshot.docs.map((doc) {
  //           final data = doc.data();
  //           data['id'] = doc.id;
  //           data['timestamp'] =
  //               doc.data()['timestamp'] ??
  //                       doc.data()['createdAt'] ??
  //                       doc.data()['التاريخ'] != null
  //                   ? _parseDateToTimestamp(doc.data()['التاريخ'])
  //                   : Timestamp.now();
  //           return data;
  //         }).toList();

  //       case ReportType.cashOperations:
  //       case ReportType.installmentCustomers:
  //       case ReportType.expiredInstallments:
  //       case ReportType.graceCustomers:
  //       case ReportType.expiredGrace:
  //       case ReportType.loans:
  //         final snapshot =
  //             await FirebaseFirestore.instance
  //                 .collection(reportInfo.collectionName)
  //                 .get();
  //         return snapshot.docs;

  //       case ReportType.summary:
  //         final results = await Future.wait([
  //           _fetchInstallmentDataForPdf(false),
  //           _fetchInstallmentDataForPdf(true),
  //           _fetchGracePeriodDataForPdf(false),
  //           _fetchGracePeriodDataForPdf(true),
  //           _fetchCashDataForPdf(),
  //           _fetchSalesDataForPdf(),
  //         ]);
  //         return results;

  //       default:
  //         return [];
  //     }
  //   } catch (e) {
  //     debugPrint('Error fetching data for ${reportInfo.arabicName}: $e');
  //     return [];
  //   }
  // }

  // دالة مساعدة لتحويل التاريخ النصي إلى Timestamp
  static Timestamp _parseDateToTimestamp(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return Timestamp.now();
    }

    try {
      // محاولة تحويل تنسيقات تاريخ مختلفة
      final parts = dateString.split('-');
      if (parts.length >= 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final month = int.tryParse(parts[1]) ?? 1;
        final year = int.tryParse(parts[2]) ?? DateTime.now().year;

        final date = DateTime(year, month, day);
        return Timestamp.fromDate(date);
      }
    } catch (e) {
      debugPrint('Error parsing date: $dateString, error: $e');
    }

    return Timestamp.now();
  }

  // 5. دالة إنشاء تقرير واحد
  static Future<Uint8List?> generateSingleReport(
    ReportInfo reportInfo,
    BuildContext context, {
    Function(int progress)? onProgress,
  }) async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());

      final data = await _fetchData(reportInfo);
      if (data.isEmpty) {
        throw Exception('لا توجد بيانات للعرض');
      }

      final pdf = pdfLib.Document(
        theme: pdfLib.ThemeData.withFont(base: arabicFont),
      );

      switch (reportInfo.type) {
        case ReportType.availableCars:
          _generateAvailableCarsPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.cashOperations:
          await _generateCashOperationsPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.installmentCustomers:
        case ReportType.expiredInstallments:
        case ReportType.graceCustomers:
        case ReportType.expiredGrace:
          await _generateCustomersPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.houseExpenses:
        case ReportType.salary:
          _generateExpensesPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.loans:
          await _generateLoansPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.showroomAccount:
          _generateShowroomPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.soldCars:
        case ReportType.soldHomes:
        case ReportType.soldIds:
        case ReportType.soldPhones:
          _generateSoldItemsPdf(pdf, data, arabicFont, reportInfo);
          break;
        case ReportType.summary:
          _generateSummaryPdf(pdf, data, arabicFont, reportInfo);
          break;
      }

      return pdf.save();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في إنشاء ${reportInfo.arabicName}: $e')),
        );
      }
      return null;
    }
  }

  // 6. دالة إنشاء جميع التقارير
  static Future<Map<ReportType, Uint8List?>> generateAllReports(
    List<ReportInfo> selectedReports,
    BuildContext context, {
    Function(int progress, int total, String reportName)? onProgress,
  }) async {
    final results = <ReportType, Uint8List?>{};
    final total = selectedReports.length;

    for (int i = 0; i < selectedReports.length; i++) {
      final report = selectedReports[i];

      if (onProgress != null) {
        onProgress(i + 1, total, report.arabicName);
      }

      final pdfData = await generateSingleReport(report, context);
      results[report.type] = pdfData;
    }

    return results;
  }

  // 7. دالة حفظ جميع التقارير
  static Future<void> saveAllReports(
    Map<ReportType, Uint8List?> reportsData,
  ) async {
    final directory = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'اختر مجلد لحفظ التقارير',
    );

    if (directory == null) return;

    final timestamp = DateFormat('yyyy_MM_dd').format(DateTime.now());
    final reportsFolder = Directory(
      path.join(directory, 'مجمع تقارير تطبيق الاقساط$timestamp'),
    );
    await reportsFolder.create(recursive: true);

    for (final entry in reportsData.entries) {
      if (entry.value != null) {
        final reportInfo = allReports.firstWhere((r) => r.type == entry.key);
        final fileName = '${reportInfo.arabicName}_$timestamp.pdf';
        final file = File(path.join(reportsFolder.path, fileName));
        await file.writeAsBytes(entry.value!);
      }
    }
  }

  // ============ وظائف إنشاء PDF حسب النوع ============

  static void _generateAvailableCarsPdf(
    pdfLib.Document pdf,
    List<dynamic> cars,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) {
    // ترتيب السيارات حسب timestamp من الأقدم إلى الأحدث
    cars.sort((a, b) {
      final aTimestamp = a['timestamp'] as Timestamp?;
      final bTimestamp = b['timestamp'] as Timestamp?;

      if (aTimestamp == null && bTimestamp == null) return 0;
      if (aTimestamp == null) return -1; // الملفات بدون timestamp تأتي أولاً
      if (bTimestamp == null) return 1;

      return aTimestamp.compareTo(bTimestamp); // ترتيب تصاعدي (أقدم أولاً)
    });

    // حساب الإجماليات
    int totalQuantity = 0;
    double totalPrice = 0;
    double totalExpenses = 0;
    double grandTotal = 0;

    for (var car in cars) {
      totalQuantity += int.tryParse(car['العدد']?.toString() ?? '0') ?? 0;
      totalPrice += double.tryParse(car['السعر']?.toString() ?? '0') ?? 0;
      totalExpenses +=
          double.tryParse(car['المصروفات']?.toString() ?? '0') ?? 0;
      grandTotal += double.tryParse(car['الإجمالي']?.toString() ?? '0') ?? 0;
    }

    // صفحة الملخص
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildPdfHeader(reportInfo.headerTitle, arabicFont),
              pdfLib.SizedBox(height: 20),
              _buildSummaryCard(
                'إجمالي العدد',
                totalQuantity.toString(),
                arabicFont,
              ),
              pdfLib.SizedBox(height: 10),
              _buildSummaryCard(
                'إجمالي المصروفات',
                _formatNumber(totalExpenses),
                arabicFont,
              ),
              pdfLib.SizedBox(height: 10),
              _buildSummaryCard(
                'المجموع الكلي',
                _formatNumber(grandTotal),
                arabicFont,
              ),
            ],
      ),
    );

    // صفحة الجدول
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              pdfLib.Directionality(
                textDirection: pdfLib.TextDirection.rtl,
                child: pdfLib.Text(
                  'تفاصيل السيارات الموجودة',
                  style: pdfLib.TextStyle(
                    fontSize: 20,
                    fontWeight: pdfLib.FontWeight.bold,
                    font: arabicFont,
                  ),
                ),
              ),
              pdfLib.SizedBox(height: 15),
              _buildAvailableCarsTable(cars, arabicFont),
            ],
      ),
    );
  }

  static Future<void> _generateCashOperationsPdf(
    pdfLib.Document pdf,
    List<dynamic> operations,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) async {
    // ترتيب العمليات من الأقدم إلى الأحدث
    operations.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;
      final aTimestamp = aData['timestamp'] as Timestamp?;
      final bTimestamp = bData['timestamp'] as Timestamp?;
      return (aTimestamp ?? Timestamp.now()).compareTo(
        bTimestamp ?? Timestamp.now(),
      );
    });

    // حساب الإجماليات
    double totalPurchaseValue = 0;
    double totalPurchaseExpenses = 0;
    double totalNetPurchase = 0;
    double totalSaleValue = 0;
    double totalSaleExpenses = 0;
    double totalNetSale = 0;
    double totalProfit = 0;

    for (var op in operations) {
      final data = op.data() as Map<String, dynamic>;
      totalPurchaseValue += (data['purchase_value'] ?? 0).toDouble();
      totalPurchaseExpenses += (data['purchase_expenses'] ?? 0).toDouble();
      totalNetPurchase += (data['net_purchase'] ?? 0).toDouble();
      totalSaleValue += (data['sale_value'] ?? 0).toDouble();
      totalSaleExpenses += (data['sale_expenses'] ?? 0).toDouble();
      totalNetSale += (data['net_sale'] ?? 0).toDouble();
      totalProfit += (data['total_profit'] ?? 0).toDouble();
    }

    // صفحة الملخص
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildPdfHeader(reportInfo.headerTitle, arabicFont),
              pdfLib.SizedBox(height: 20),
              _buildCashSummaryTable(
                totalPurchaseValue,
                totalPurchaseExpenses,
                totalNetPurchase,
                totalSaleValue,
                totalSaleExpenses,
                totalNetSale,
                totalProfit,
                arabicFont,
              ),
            ],
      ),
    );

    // صفحات التفاصيل
    for (var operation in operations) {
      final operationData = operation.data() as Map<String, dynamic>;
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                _buildCashOperationDetails(operationData, arabicFont),
              ],
        ),
      );
    }
  }

  static Future<void> _generateCustomersPdf(
    pdfLib.Document pdf,
    List<dynamic> customers,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) async {
    // ترتيب العملاء من الأقدم إلى الأحدث
    customers.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;
      final aTimestamp = aData['timestamp'] as Timestamp?;
      final bTimestamp = bData['timestamp'] as Timestamp?;
      return (aTimestamp ?? Timestamp.now()).compareTo(
        bTimestamp ?? Timestamp.now(),
      );
    });

    for (var customer in customers) {
      final customerData = customer.data() as Map<String, dynamic>;
      List<Map<String, dynamic>> payments = [];

      if (reportInfo.subCollectionName != null) {
        try {
          final paymentsSnapshot =
              await FirebaseFirestore.instance
                  .collection(reportInfo.collectionName)
                  .doc(customer.id)
                  .collection(reportInfo.subCollectionName!)
                  .orderBy('month_number')
                  .get();
          payments =
              paymentsSnapshot.docs
                  .map((d) => d.data() as Map<String, dynamic>)
                  .toList();
        } catch (e) {
          debugPrint('Error fetching payments: $e');
        }
      }

      // تقسيم جدول الدفعات إلى صفحات متعددة إذا كان كبيراً
      final List<List<Map<String, dynamic>>> paymentChunks = [];
      const int maxPaymentsPerPage = 16;

      if (payments.length > maxPaymentsPerPage) {
        for (int i = 0; i < payments.length; i += maxPaymentsPerPage) {
          int end = i + maxPaymentsPerPage;
          end = end > payments.length ? payments.length : end;
          paymentChunks.add(payments.sublist(i, end));
        }
      } else {
        paymentChunks.add(payments);
      }

      // صفحة بيانات العميل الأساسية
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                _buildCustomerHeader(
                  customerData,
                  reportInfo.headerTitle,
                  arabicFont,
                ),
                pdfLib.SizedBox(height: 20),
                _buildCustomerDataTable(customerData, arabicFont),
              ],
          theme: pdfLib.ThemeData.withFont(base: arabicFont),
        ),
      );

      // صفحات جدول الدفعات (صفحة لكل جزء)
      for (int i = 0; i < paymentChunks.length; i++) {
        pdf.addPage(
          pdfLib.MultiPage(
            pageFormat: pdfLib.PdfPageFormat.a4,
            build:
                (context) => [
                  _buildPaymentsTableForPdf(
                    paymentChunks[i],
                    arabicFont,
                    i + 1,
                    paymentChunks.length,
                    // إضافة startIndex لبدء العد من الرقم الصحيح
                    startIndex:
                        i * maxPaymentsPerPage, // هنا يتم حساب الرقم الأول
                  ),
                ],
            theme: pdfLib.ThemeData.withFont(base: arabicFont),
          ),
        );
      }
    }
  }

  static pdfLib.Widget _buildPaymentsTableForPdf(
    List<Map<String, dynamic>> payments,
    pdfLib.Font arabicFont,
    int pageNumber,
    int totalPages, {
    int startIndex = 0, // معامل جديد يحدد بداية العد
  }) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Directionality(
            textDirection: pdfLib.TextDirection.rtl,
            child: pdfLib.Text(
              'جدول الدفعات - الصفحة $pageNumber من $totalPages',
              style: pdfLib.TextStyle(
                fontSize: 16,
                fontWeight: pdfLib.FontWeight.bold,
                font: arabicFont,
              ),
              textAlign: pdfLib.TextAlign.center,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(
              color: pdfLib.PdfColors.grey,
              width: 1,
            ),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(0.5),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(1),
              3: pdfLib.FlexColumnWidth(1),
              4: pdfLib.FlexColumnWidth(1.2),
              5: pdfLib.FlexColumnWidth(1),
              6: pdfLib.FlexColumnWidth(1),
              7: pdfLib.FlexColumnWidth(1),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(
                  color: pdfLib.PdfColors.grey300,
                ),
                children: [
                  _buildTableCell('م', arabicFont, isHeader: true),
                  _buildTableCell('الشهر', arabicFont, isHeader: true),
                  _buildTableCell('مبلغ القسط', arabicFont, isHeader: true),
                  _buildTableCell('السداد', arabicFont, isHeader: true),
                  _buildTableCell('تاريخ السداد', arabicFont, isHeader: true),
                  _buildTableCell('المدفوع', arabicFont, isHeader: true),
                  _buildTableCell('المتبقي', arabicFont, isHeader: true),
                  _buildTableCell('المستحق', arabicFont, isHeader: true),
                ],
              ),
              ...payments.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> payment = entry.value;

                // حساب الرقم المسلسل بناء على startIndex
                int serialNumber = startIndex + index + 1;

                bool hasPayment = payment['payment_amount'] != null;
                String paymentText =
                    hasPayment
                        ? _formatNumber(payment['payment_amount'])
                        : 'غير مسدد';
                String paidText =
                    hasPayment
                        ? _formatNumber(payment['amount_paid'] ?? 0)
                        : '-';
                String remainingText =
                    hasPayment
                        ? _formatNumber(payment['remaining_amount'] ?? 0)
                        : '-';
                String dueText =
                    hasPayment
                        ? _formatNumber(payment['due_amount'] ?? 0)
                        : '-';

                return pdfLib.TableRow(
                  children: [
                    _buildTableCell(
                      serialNumber
                          .toString(), // استخدام serialNumber بدلاً من index
                      arabicFont,
                    ),
                    _buildTableCell(
                      payment['month_name']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      _formatNumber(payment['installment_amount'] ?? 0),
                      arabicFont,
                    ),
                    _buildTableCell(paymentText, arabicFont),
                    _buildTableCell(
                      payment['payment_date']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(paidText, arabicFont),
                    _buildTableCell(remainingText, arabicFont),
                    _buildPdfStatusCell(
                      dueText,
                      arabicFont,
                      hasPayment: hasPayment,
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ],
      ),
    );
  }

  static void _generateExpensesPdf(
    pdfLib.Document pdf,
    List<dynamic> expenses,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) {
    // حالة خاصة لمصروفات المنزل والراتب
    expenses.sort((a, b) {
      // 1. الترتيب حسب السنة أولاً (ترتيب تصاعدي)
      final aYear = int.tryParse(a['السنة']?.toString() ?? '0') ?? 0;
      final bYear = int.tryParse(b['السنة']?.toString() ?? '0') ?? 0;

      if (aYear != bYear) {
        return aYear.compareTo(bYear); // سنة أصغر أولاً
      }

      // 2. إذا كانت السنة نفسها، نرتب حسب الشهر (ترتيب تصاعدي)
      final aMonth = _parseMonthToNumber(a['الشهر']?.toString() ?? '');
      final bMonth = _parseMonthToNumber(b['الشهر']?.toString() ?? '');

      return aMonth.compareTo(bMonth); // شهر أصغر أولاً
    });

    // حساب الإجماليات السنوية
    Map<String, double> yearlyTotals = {};
    double totalExpenses = 0;

    for (var expense in expenses) {
      String year = (expense['السنة'] ?? '0').toString();
      double amount = (expense['المبلغ'] ?? 0).toDouble();
      yearlyTotals[year] = (yearlyTotals[year] ?? 0) + amount;
      totalExpenses += amount;
    }

    // صفحة الملخص
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildPdfHeader(reportInfo.headerTitle, arabicFont),
              pdfLib.SizedBox(height: 20),
              _buildExpensesSummaryCard(totalExpenses, arabicFont),
              pdfLib.SizedBox(height: 30),
              _buildYearlySummaryTable(yearlyTotals, arabicFont),
            ],
      ),
    );

    // تقسيم المصروفات الشهرية إلى صفحات متعددة
    const int maxExpensesPerPage = 18;
    final List<List<dynamic>> expenseChunks = [];

    if (expenses.length > maxExpensesPerPage) {
      for (int i = 0; i < expenses.length; i += maxExpensesPerPage) {
        int end = i + maxExpensesPerPage;
        end = end > expenses.length ? expenses.length : end;
        expenseChunks.add(expenses.sublist(i, end));
      }
    } else {
      expenseChunks.add(expenses);
    }

    // صفحات التفاصيل الشهرية
    for (int i = 0; i < expenseChunks.length; i++) {
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Text(
                    'التفاصيل الشهرية - الصفحة ${i + 1} من ${expenseChunks.length}',
                    style: pdfLib.TextStyle(
                      fontSize: 20,
                      fontWeight: pdfLib.FontWeight.bold,
                      font: arabicFont,
                    ),
                  ),
                ),
                pdfLib.SizedBox(height: 15),
                _buildMonthlyExpensesTable(expenseChunks[i], arabicFont),
              ],
        ),
      );
    }
  }

  // دالة مساعدة لتحويل اسم الشهر إلى رقم
  static int _parseMonthToNumber(String month) {
    const monthMap = {
      'يناير': 1,
      '1': 1,
      'فبراير': 2,
      '2': 2,
      'مارس': 3,
      '3': 3,
      'أبريل': 4,
      '4': 4,
      'مايو': 5,
      '5': 5,
      'يونيو': 6,
      '6': 6,
      'يوليو': 7,
      '7': 7,
      'أغسطس': 8,
      '8': 8,
      'سبتمبر': 9,
      '9': 9,
      'أكتوبر': 10,
      '10': 10,
      'نوفمبر': 11,
      '11': 11,
      'ديسمبر': 12,
      '12': 12,
    };

    // تنظيف النص
    final cleanMonth = month.trim().replaceAll(' ', '');

    return monthMap[cleanMonth] ??
        monthMap[month.trim()] ??
        int.tryParse(month) ??
        0;
  }

  static Future<void> _generateLoansPdf(
    pdfLib.Document pdf,
    List<dynamic> loans,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) async {
    // ترتيب القروض من الأقدم إلى الأحدث
    loans.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;
      final aTimestamp = aData['timestamp'] as Timestamp?;
      final bTimestamp = bData['timestamp'] as Timestamp?;
      return (aTimestamp ?? Timestamp.now()).compareTo(
        bTimestamp ?? Timestamp.now(),
      );
    });

    for (var loan in loans) {
      final loanData = loan.data() as Map<String, dynamic>;
      List<DocumentSnapshot> payments = [];

      try {
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection(reportInfo.collectionName)
                .doc(loan.id)
                .collection('payments')
                .get();
        payments = paymentsSnapshot.docs;
      } catch (e) {
        debugPrint('Error fetching loan payments: $e');
      }

      // حساب المدفوعات والمتبقي
      double totalPaid = 0;
      for (var payment in payments) {
        totalPaid += (payment['amount'] ?? 0).toDouble();
      }
      double loanAmount = (loanData['amount'] ?? 0).toDouble();
      double remainingAmount = loanAmount - totalPaid;

      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                _buildLoanHeader(loanData, arabicFont),
                pdfLib.SizedBox(height: 20),
                _buildLoanInfoTable(
                  loanData,
                  totalPaid,
                  remainingAmount,
                  arabicFont,
                ),
                pdfLib.SizedBox(height: 30),
                _buildLoanPaymentsTable(payments, arabicFont),
              ],
        ),
      );
    }
  }

  static void _generateShowroomPdf(
    pdfLib.Document pdf,
    List<dynamic> transactions,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) {
    // ترتيب المعاملات من الأقدم إلى الأحدث حسب timestamp
    transactions.sort((a, b) {
      final aTimestamp = a['timestamp'] as Timestamp?;
      final bTimestamp = b['timestamp'] as Timestamp?;

      if (aTimestamp == null && bTimestamp == null) return 0;
      if (aTimestamp == null) return -1;
      if (bTimestamp == null) return 1;

      return aTimestamp.compareTo(bTimestamp); // ترتيب تصاعدي (أقدم أولاً)
    });

    // فصل الإيرادات والمصروفات
    List<Map<String, dynamic>> incomeTransactions = [];
    List<Map<String, dynamic>> expenseTransactions = [];

    for (var transaction in transactions) {
      double income = (transaction['له'] ?? 0).toDouble();
      double expense = (transaction['عليه'] ?? 0).toDouble();

      if (income > 0) {
        incomeTransactions.add({
          ...transaction,
          'المبلغ': income,
          'النوع': 'إيراد',
        });
      } else if (expense > 0) {
        expenseTransactions.add({
          ...transaction,
          'المبلغ': expense,
          'النوع': 'مصروف',
        });
      }
    }

    // حساب الإجماليات
    double totalIncome = incomeTransactions.fold(
      0,
      (sum, item) => sum + item['المبلغ'],
    );
    double totalExpense = expenseTransactions.fold(
      0,
      (sum, item) => sum + item['المبلغ'],
    );
    double balance = totalIncome - totalExpense;

    // صفحة الملخص
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildPdfHeader(reportInfo.headerTitle, arabicFont),
              pdfLib.SizedBox(height: 20),
              _buildShowroomSummary(
                totalIncome,
                totalExpense,
                balance,
                arabicFont,
              ),
            ],
      ),
    );

    // صفحة الإيرادات
    if (incomeTransactions.isNotEmpty) {
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Text(
                    'جدول الإيرادات (له)',
                    style: pdfLib.TextStyle(
                      fontSize: 20,
                      fontWeight: pdfLib.FontWeight.bold,
                      font: arabicFont,
                    ),
                  ),
                ),
                pdfLib.SizedBox(height: 15),
                _buildShowroomTable(
                  incomeTransactions,
                  'إيرادات',
                  pdfLib.PdfColors.green,
                  arabicFont,
                ),
              ],
        ),
      );
    }

    // صفحة المصروفات
    if (expenseTransactions.isNotEmpty) {
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Text(
                    'جدول المصروفات (عليه)',
                    style: pdfLib.TextStyle(
                      fontSize: 20,
                      fontWeight: pdfLib.FontWeight.bold,
                      font: arabicFont,
                    ),
                  ),
                ),
                pdfLib.SizedBox(height: 15),
                _buildShowroomTable(
                  expenseTransactions,
                  'مصروفات',
                  pdfLib.PdfColors.red,
                  arabicFont,
                ),
              ],
        ),
      );
    }
  }

  static void _generateSoldItemsPdf(
    pdfLib.Document pdf,
    List<dynamic> items,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) {
    // تحديد طريقة الترتيب حسب نوع التقرير
    items.sort((a, b) {
      // حالة خاصة للبطاقات المباعة
      if (reportInfo.type == ReportType.soldIds) {
        // 1. المحاولة الأولى: الترتيب حسب المسلسل
        final aSerial = int.tryParse(a['المسلسل']?.toString() ?? '0') ?? 0;
        final bSerial = int.tryParse(b['المسلسل']?.toString() ?? '0') ?? 0;

        if (aSerial != 0 && bSerial != 0 && aSerial != bSerial) {
          return aSerial.compareTo(bSerial); // ترتيب تصاعدي حسب المسلسل
        }

        // 2. المحاولة الثانية: الترتيب حسب التاريخ
        final aDate = _parseDateString(a['التاريخ']?.toString() ?? '');
        final bDate = _parseDateString(b['التاريخ']?.toString() ?? '');

        if (aDate != null && bDate != null) {
          return aDate.compareTo(bDate); // ترتيب تصاعدي حسب التاريخ
        }
      }

      // للمنتجات الأخرى: ترتيب حسب timestamp أو التاريخ
      final aTimestamp = a['timestamp'] as Timestamp?;
      final bTimestamp = b['timestamp'] as Timestamp?;

      if (aTimestamp != null && bTimestamp != null) {
        return aTimestamp.compareTo(bTimestamp);
      }

      // إذا لم يكن هناك timestamp، نرتب حسب التاريخ
      final aDateStr = a['التاريخ']?.toString() ?? '';
      final bDateStr = b['التاريخ']?.toString() ?? '';

      final aDate = _parseDateString(aDateStr);
      final bDate = _parseDateString(bDateStr);

      if (aDate != null && bDate != null) {
        return aDate.compareTo(bDate);
      }

      // إذا لم يكن هناك تاريخ، نرتب حسب المسلسل
      final aSerial = int.tryParse(a['المسلسل']?.toString() ?? '0') ?? 0;
      final bSerial = int.tryParse(b['المسلسل']?.toString() ?? '0') ?? 0;

      return aSerial.compareTo(bSerial);
    });

    // حساب الإجماليات
    int totalQuantity = 0;
    double grandTotal = 0;

    for (var item in items) {
      totalQuantity += int.tryParse(item['العدد']?.toString() ?? '0') ?? 0;
      grandTotal += double.tryParse(item['الإجمالي']?.toString() ?? '0') ?? 0;
    }

    // صفحة الملخص
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildPdfHeader(reportInfo.headerTitle, arabicFont),
              pdfLib.SizedBox(height: 20),
              _buildSoldItemsSummary(totalQuantity, grandTotal, arabicFont),
            ],
      ),
    );

    // تقسيم العناصر إلى صفحات متعددة
    const int maxItemsPerPage = 18;
    final List<List<dynamic>> itemChunks = [];

    if (items.length > maxItemsPerPage) {
      for (int i = 0; i < items.length; i += maxItemsPerPage) {
        int end = i + maxItemsPerPage;
        end = end > items.length ? items.length : end;
        itemChunks.add(items.sublist(i, end));
      }
    } else {
      itemChunks.add(items);
    }

    // صفحات الجدول
    for (int i = 0; i < itemChunks.length; i++) {
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          build:
              (context) => [
                pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Text(
                    'تفاصيل ${reportInfo.arabicName} - الصفحة ${i + 1} من ${itemChunks.length}',
                    style: pdfLib.TextStyle(
                      fontSize: 20,
                      fontWeight: pdfLib.FontWeight.bold,
                      font: arabicFont,
                    ),
                  ),
                ),
                pdfLib.SizedBox(height: 15),
                _buildSoldItemsTable(
                  itemChunks[i],
                  reportInfo.arabicName,
                  arabicFont,
                ),
              ],
        ),
      );
    }
  }

  // دالة مساعدة لتحويل نص التاريخ إلى DateTime
  static DateTime? _parseDateString(String dateStr) {
    if (dateStr.isEmpty) return null;

    try {
      // محاولة تحويل تنسيق dd-mm-yyyy
      final parts = dateStr.split('-');
      if (parts.length >= 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final month = int.tryParse(parts[1]) ?? 1;
        final year = int.tryParse(parts[2]) ?? DateTime.now().year;

        return DateTime(year, month, day);
      }

      // محاولة تحويل تنسيق yyyy/mm/dd
      final parts2 = dateStr.split('/');
      if (parts2.length >= 3) {
        final year = int.tryParse(parts2[0]) ?? DateTime.now().year;
        final month = int.tryParse(parts2[1]) ?? 1;
        final day = int.tryParse(parts2[2]) ?? 1;

        return DateTime(year, month, day);
      }
    } catch (e) {
      debugPrint('Error parsing date string: $dateStr, error: $e');
    }

    return null;
  }

  static void _generateSummaryPdf(
    pdfLib.Document pdf,
    List<dynamic> summaryData,
    pdfLib.Font arabicFont,
    ReportInfo reportInfo,
  ) {
    final activeInstallments = summaryData[0] as Map<String, dynamic>;
    final endedInstallments = summaryData[1] as Map<String, dynamic>;
    final activeGracePeriods = summaryData[2] as Map<String, dynamic>;
    final endedGracePeriods = summaryData[3] as Map<String, dynamic>;
    final cashData = summaryData[4] as Map<String, dynamic>;
    final salesData = summaryData[5] as Map<String, dynamic>;

    // صفحة العنوان
    pdf.addPage(
      pdfLib.Page(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build: (context) {
          return pdfLib.Directionality(
            textDirection: pdfLib.TextDirection.rtl,
            child: pdfLib.Center(
              child: pdfLib.Column(
                mainAxisAlignment: pdfLib.MainAxisAlignment.center,
                children: [
                  pdfLib.Text(
                    'ملخص الحسابات الشامل',
                    style: pdfLib.TextStyle(
                      fontSize: 32,
                      fontWeight: pdfLib.FontWeight.bold,
                      color: pdfLib.PdfColors.blue900,
                      font: arabicFont,
                    ),
                  ),
                  pdfLib.SizedBox(height: 20),
                  pdfLib.Text(
                    'تاريخ الإصدار: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
                    style: pdfLib.TextStyle(fontSize: 18, font: arabicFont),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    // صفحة الأقساط
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildSummarySection(
                'الأقساط الجارية',
                activeInstallments,
                pdfLib.PdfColors.blue,
                arabicFont,
                true,
              ),
              pdfLib.SizedBox(height: 20),
              _buildSummarySection(
                'الأقساط المنتهية',
                endedInstallments,
                pdfLib.PdfColors.green,
                arabicFont,
                true,
              ),
              pdfLib.SizedBox(height: 20),
              _buildSummarySection(
                'إجمالي الأقساط',
                {
                  'installments':
                      activeInstallments['installments'] +
                      endedInstallments['installments'],
                  'paid':
                      activeInstallments['paid'] + endedInstallments['paid'],
                  'remaining':
                      activeInstallments['remaining'] +
                      endedInstallments['remaining'],
                  'due': activeInstallments['due'] + endedInstallments['due'],
                  'discount':
                      activeInstallments['discount'] +
                      endedInstallments['discount'],
                  'profit':
                      activeInstallments['profit'] +
                      endedInstallments['profit'],
                  'all': activeInstallments['all'] + endedInstallments['all'],
                },
                pdfLib.PdfColors.orange,
                arabicFont,
                true,
              ),
            ],
      ),
    );

    // صفحة المهلة
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildSummarySection(
                'المهلة الجارية',
                activeGracePeriods,
                pdfLib.PdfColors.purple,
                arabicFont,
                false,
              ),
              pdfLib.SizedBox(height: 20),
              _buildSummarySection(
                'المهلة المنتهية',
                endedGracePeriods,
                pdfLib.PdfColors.teal,
                arabicFont,
                false,
              ),
              pdfLib.SizedBox(height: 20),
              _buildSummarySection(
                'إجمالي المهلة',
                {
                  'paid':
                      activeGracePeriods['paid'] + endedGracePeriods['paid'],
                  'remaining':
                      activeGracePeriods['remaining'] +
                      endedGracePeriods['remaining'],
                  'due': activeGracePeriods['due'] + endedGracePeriods['due'],
                  'discount':
                      activeGracePeriods['discount'] +
                      endedGracePeriods['discount'],
                  'profit':
                      activeGracePeriods['profit'] +
                      endedGracePeriods['profit'],
                  'all': activeGracePeriods['all'] + endedGracePeriods['all'],
                },
                pdfLib.PdfColors.indigo,
                arabicFont,
                false,
              ),
            ],
      ),
    );

    // صفحة النقدي والمبيعات
    pdf.addPage(
      pdfLib.MultiPage(
        pageFormat: pdfLib.PdfPageFormat.a4,
        build:
            (context) => [
              _buildCashSummarySection(cashData, arabicFont),
              pdfLib.SizedBox(height: 20),
              _buildSalesSummarySection(salesData, arabicFont),
            ],
      ),
    );
  }

  // ============ وظائف بناء المكونات ============

  static pdfLib.Widget _buildPdfHeader(String title, pdfLib.Font arabicFont) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            title,
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
            textAlign: pdfLib.TextAlign.center,
          ),
          pdfLib.Text(
            'تاريخ الإصدار: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
            style: pdfLib.TextStyle(fontSize: 12, font: arabicFont),
            textAlign: pdfLib.TextAlign.center,
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildSummaryCard(
    String title,
    String value,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        decoration: pdfLib.BoxDecoration(
          color: pdfLib.PdfColors.blue50,
          border: pdfLib.Border.all(color: pdfLib.PdfColors.blue),
          borderRadius: pdfLib.BorderRadius.circular(8),
        ),
        padding: const pdfLib.EdgeInsets.all(8),
        child: pdfLib.Row(
          mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
          children: [
            pdfLib.Text(
              title,
              style: pdfLib.TextStyle(
                fontSize: 16,
                fontWeight: pdfLib.FontWeight.bold,
                font: arabicFont,
              ),
            ),
            pdfLib.Text(
              value,
              style: pdfLib.TextStyle(
                fontSize: 14,
                fontWeight: pdfLib.FontWeight.bold,
                color: pdfLib.PdfColors.blue,
                font: arabicFont,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pdfLib.Widget _buildAvailableCarsTable(
    List<dynamic> cars,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(
          color: pdfLib.PdfColors.blue,
          width: 1.5,
        ),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1.2),
          1: pdfLib.FlexColumnWidth(1.0),
          2: pdfLib.FlexColumnWidth(1.5),
          3: pdfLib.FlexColumnWidth(0.8),
          4: pdfLib.FlexColumnWidth(1.0),
          5: pdfLib.FlexColumnWidth(1.2),
          6: pdfLib.FlexColumnWidth(1.0),
          7: pdfLib.FlexColumnWidth(1.2),
          8: pdfLib.FlexColumnWidth(1.4),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.blue50),
            children: [
              _buildTableCell('النوع', arabicFont, isHeader: true),
              _buildTableCell('الموديل', arabicFont, isHeader: true),
              _buildTableCell('المواصفات', arabicFont, isHeader: true),
              _buildTableCell('العدد', arabicFont, isHeader: true),
              _buildTableCell('السعر', arabicFont, isHeader: true),
              _buildTableCell('المصروفات', arabicFont, isHeader: true),
              _buildTableCell('الإجمالي', arabicFont, isHeader: true),
              _buildTableCell('المالك', arabicFont, isHeader: true),
              _buildTableCell('التاريخ', arabicFont, isHeader: true),
            ],
          ),
          ...cars
              .map(
                (car) => pdfLib.TableRow(
                  children: [
                    _buildTableCell(
                      car['النوع']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['الموديل']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['المواصفات']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['العدد']?.toString() ?? '0',
                      arabicFont,
                    ),
                    _buildTableCell(
                      _formatNumber(car['السعر'] ?? 0),
                      arabicFont,
                    ),
                    _buildTableCell(
                      _formatNumber(car['المصروفات'] ?? 0),
                      arabicFont,
                    ),
                    _buildTableCell(
                      _formatNumber(car['الإجمالي'] ?? 0),
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['المالك']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['التاريخ']?.toString() ?? '-',
                      arabicFont,
                    ),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildTableCell(
    String text,
    pdfLib.Font arabicFont, {
    bool isHeader = false,
  }) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        padding: const pdfLib.EdgeInsets.all(4),
        child: pdfLib.Text(
          text,
          style: pdfLib.TextStyle(
            font: arabicFont,
            fontWeight:
                isHeader ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
            fontSize: 8,
          ),
          textAlign: pdfLib.TextAlign.center,
        ),
      ),
    );
  }

  static pdfLib.Widget _buildCashSummaryTable(
    double totalPurchaseValue,
    double totalPurchaseExpenses,
    double totalNetPurchase,
    double totalSaleValue,
    double totalSaleExpenses,
    double totalNetSale,
    double totalProfit,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(
          color: pdfLib.PdfColors.green,
          width: 1.5,
        ),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FlexColumnWidth(1),
        },
        children: [
          _buildSummaryRow(
            'إجمالي مبلغ الشراء',
            totalPurchaseValue,
            arabicFont,
          ),
          _buildSummaryRow(
            'إجمالي مصروفات الشراء',
            totalPurchaseExpenses,
            arabicFont,
          ),
          _buildSummaryRow('صافي الشراء', totalNetPurchase, arabicFont),
          _buildSummaryRow('إجمالي مبلغ البيع', totalSaleValue, arabicFont),
          _buildSummaryRow(
            'إجمالي مصروفات البيع',
            totalSaleExpenses,
            arabicFont,
          ),
          _buildSummaryRow('صافي البيع', totalNetSale, arabicFont),
          _buildSummaryRow('إجمالي الربح', totalProfit, arabicFont),
        ],
      ),
    );
  }

  static pdfLib.TableRow _buildSummaryRow(
    String label,
    double value,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.TableRow(
      children: [
        pdfLib.Directionality(
          textDirection: pdfLib.TextDirection.rtl,
          child: pdfLib.Container(
            padding: const pdfLib.EdgeInsets.all(12),
            child: pdfLib.Text(
              label,
              style: pdfLib.TextStyle(
                fontWeight: pdfLib.FontWeight.bold,
                fontSize: 14,
                font: arabicFont,
              ),
            ),
          ),
        ),
        pdfLib.Directionality(
          textDirection: pdfLib.TextDirection.rtl,
          child: pdfLib.Container(
            padding: const pdfLib.EdgeInsets.all(12),
            child: pdfLib.Text(
              _formatNumber(value),
              style: pdfLib.TextStyle(fontSize: 14, font: arabicFont),
            ),
          ),
        ),
      ],
    );
  }

  static pdfLib.Widget _buildCashOperationDetails(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            'تفاصيل العملية النقدية',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            'اسم السيارة: ${data['car_name'] ?? '-'}',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 20),

          // جدول المعلومات الأساسية
          pdfLib.Table(
            border: pdfLib.TableBorder.all(
              color: pdfLib.PdfColors.blue,
              width: 1.5,
            ),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(1),
              2: pdfLib.FlexColumnWidth(2),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(
                  color: pdfLib.PdfColors.blue50,
                ),
                children: [
                  _buildTableCell('الموديل', arabicFont, isHeader: true),
                  _buildTableCell('العدد', arabicFont, isHeader: true),
                  _buildTableCell('المواصفات', arabicFont, isHeader: true),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildTableCell(data['model']?.toString() ?? '-', arabicFont),
                  _buildTableCell(
                    _formatNumber(data['quantity'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    data['specifications']?.toString() ?? '-',
                    arabicFont,
                  ),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),

          // جدول معلومات الشراء
          pdfLib.Table(
            border: pdfLib.TableBorder.all(
              color: pdfLib.PdfColors.blue,
              width: 1.5,
            ),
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
                decoration: pdfLib.BoxDecoration(
                  color: pdfLib.PdfColors.blue50,
                ),
                children: [
                  _buildTableCell('المالك', arabicFont, isHeader: true),
                  _buildTableCell('معرض الشراء', arabicFont, isHeader: true),
                  _buildTableCell('تاريخ الشراء', arabicFont, isHeader: true),
                  _buildTableCell('قيمة الشراء', arabicFont, isHeader: true),
                  _buildTableCell('مصروفات الشراء', arabicFont, isHeader: true),
                  _buildTableCell('صافي الشراء', arabicFont, isHeader: true),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildTableCell(data['owner']?.toString() ?? '-', arabicFont),
                  _buildTableCell(
                    data['showroom_purchase']?.toString() ?? '-',
                    arabicFont,
                  ),
                  _buildTableCell(
                    data['purchase_date']?.toString() ?? '-',
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['purchase_value'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['purchase_expenses'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['net_purchase'] ?? 0),
                    arabicFont,
                  ),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),

          // جدول معلومات البيع
          pdfLib.Table(
            border: pdfLib.TableBorder.all(
              color: pdfLib.PdfColors.green,
              width: 1.5,
            ),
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
                decoration: pdfLib.BoxDecoration(
                  color: pdfLib.PdfColors.green50,
                ),
                children: [
                  _buildTableCell('المشتري', arabicFont, isHeader: true),
                  _buildTableCell('معرض البيع', arabicFont, isHeader: true),
                  _buildTableCell('تاريخ البيع', arabicFont, isHeader: true),
                  _buildTableCell('قيمة البيع', arabicFont, isHeader: true),
                  _buildTableCell('مصروفات البيع', arabicFont, isHeader: true),
                  _buildTableCell('صافي البيع', arabicFont, isHeader: true),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildTableCell(data['buyer']?.toString() ?? '-', arabicFont),
                  _buildTableCell(
                    data['showroom_sale']?.toString() ?? '-',
                    arabicFont,
                  ),
                  _buildTableCell(
                    data['sale_date']?.toString() ?? '-',
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['sale_value'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['sale_expenses'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['net_sale'] ?? 0),
                    arabicFont,
                  ),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),

          // جدول الأرباح
          pdfLib.Table(
            border: pdfLib.TableBorder.all(
              color: pdfLib.PdfColors.orange,
              width: 1.5,
            ),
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
                decoration: pdfLib.BoxDecoration(
                  color: pdfLib.PdfColors.orange50,
                ),
                children: [
                  _buildTableCell('الربح الشهري', arabicFont, isHeader: true),
                  _buildTableCell('الربح السنوي', arabicFont, isHeader: true),
                  _buildTableCell('الربح الكلي', arabicFont, isHeader: true),
                  _buildTableCell(
                    'مدة البقاء باليوم',
                    arabicFont,
                    isHeader: true,
                  ),
                  _buildTableCell(
                    'مدة البقاء بالشهر',
                    arabicFont,
                    isHeader: true,
                  ),
                  _buildTableCell(
                    'مدة البقاء بالسنة',
                    arabicFont,
                    isHeader: true,
                  ),
                ],
              ),
              pdfLib.TableRow(
                children: [
                  _buildTableCell(
                    _formatNumber(data['monthly_profit'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['annual_profit'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['total_profit'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['stay_duration_days'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['stay_duration_months'] ?? 0),
                    arabicFont,
                  ),
                  _buildTableCell(
                    _formatNumber(data['stay_duration_years'] ?? 0),
                    arabicFont,
                  ),
                ],
              ),
            ],
          ),
          pdfLib.SizedBox(height: 15),

          // الملاحظات
          pdfLib.Container(
            padding: const pdfLib.EdgeInsets.all(12),
            decoration: pdfLib.BoxDecoration(
              color: pdfLib.PdfColors.grey100,
              border: pdfLib.Border.all(color: pdfLib.PdfColors.grey),
              borderRadius: pdfLib.BorderRadius.circular(8),
            ),
            child: pdfLib.Column(
              crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
              children: [
                pdfLib.Text(
                  'ملاحظات:',
                  style: pdfLib.TextStyle(
                    fontWeight: pdfLib.FontWeight.bold,
                    fontSize: 14,
                    font: arabicFont,
                  ),
                ),
                pdfLib.SizedBox(height: 8),
                pdfLib.Text(
                  data['notes']?.toString() ?? 'لا توجد ملاحظات',
                  style: pdfLib.TextStyle(fontSize: 12, font: arabicFont),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildCustomerHeader(
    Map<String, dynamic> data,
    String title,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            title,
            style: pdfLib.TextStyle(
              fontSize: 28,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 22,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildCustomerDataTable(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'البيانات الأساسية',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 15),

          // جدول السيارات
          pdfLib.Text(
            'جدول السيارات',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          _buildCarsTable(data, arabicFont),
          pdfLib.SizedBox(height: 20),

          // جدول البيانات المالية
          pdfLib.Text(
            'البيانات المالية',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          _buildFinancialDataTable(data, arabicFont),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildCarsTable(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    List<Map<String, dynamic>> cars = [];

    if (data['cars'] != null && data['cars'] is List) {
      cars = List<Map<String, dynamic>>.from(data['cars']);
    } else {
      cars.add({
        'type': data['car_type'] ?? '-',
        'model': data['model'] ?? '-',
        'specifications': data['specifications'] ?? '-',
        'owner': data['owner'] ?? '-',
        'quantity': data['quantity'] ?? 0,
        'price': data['car_price'] ?? 0,
        'total': data['total_amount'] ?? 0,
      });
    }

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: pdfLib.PdfColors.blue, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(1),
          2: pdfLib.FlexColumnWidth(1.5),
          3: pdfLib.FlexColumnWidth(1),
          4: pdfLib.FlexColumnWidth(1),
          5: pdfLib.FlexColumnWidth(1),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.blue50),
            children: [
              _buildTableCell('نوع السيارة', arabicFont, isHeader: true),
              _buildTableCell('الموديل', arabicFont, isHeader: true),
              _buildTableCell('المواصفات', arabicFont, isHeader: true),
              _buildTableCell('المالك', arabicFont, isHeader: true),
              _buildTableCell('العدد', arabicFont, isHeader: true),
              _buildTableCell('السعر', arabicFont, isHeader: true),
            ],
          ),
          ...cars
              .map(
                (car) => pdfLib.TableRow(
                  children: [
                    _buildTableCell(car['type']?.toString() ?? '-', arabicFont),
                    _buildTableCell(
                      car['model']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['specifications']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['owner']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      car['quantity']?.toString() ?? '0',
                      arabicFont,
                    ),
                    _buildTableCell(
                      _formatNumber(car['price'] ?? 0),
                      arabicFont,
                    ),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildFinancialDataTable(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: pdfLib.PdfColors.green, width: 1),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1.5),
          1: pdfLib.FlexColumnWidth(1.5),
          2: pdfLib.FlexColumnWidth(1.5),
          3: pdfLib.FlexColumnWidth(1.5),
          4: pdfLib.FlexColumnWidth(1.5),
        },
        children: [
          // الصف الأول
          pdfLib.TableRow(
            children: [
              _buildDataTableCell(
                'إجمالي المبلغ',
                _formatNumber(data['total_amount'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'رقم الكمبيالة',
                data['promissory_note_number']?.toString() ?? '-',
                arabicFont,
              ),
              _buildDataTableCell(
                'تاريخ الكمبيالة',
                data['promissory_note_date']?.toString() ?? '-',
                arabicFont,
              ),
              _buildDataTableCell(
                'تاريخ الاستحقاق',
                data['due_date']?.toString() ?? '-',
                arabicFont,
              ),
              _buildDataTableCell(
                'مبلغ الكمبيالة',
                _formatNumber(data['promissory_note_amount'] ?? 0),
                arabicFont,
              ),
            ],
          ),
          // الصف الثاني
          pdfLib.TableRow(
            children: [
              _buildDataTableCell(
                'المقدم',
                _formatNumber(data['advance_payment'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'الخصم',
                _formatNumber(data['discount'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'صافي الكمبيالة',
                _formatNumber(data['net_promissory_note'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'القسط الشهري',
                _formatNumber(data['monthly_installment'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'المدة بالشهر',
                _formatNumber(data['duration_months'] ?? 0),
                arabicFont,
              ),
            ],
          ),
          // الصف الثالث
          pdfLib.TableRow(
            children: [
              _buildDataTableCell(
                'المدة بالسنوات',
                _formatNumber(data['duration_years'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'إجمالي المدفوع',
                _formatNumber(data['total_paid'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'إجمالي المتبقي',
                _formatNumber(data['total_remaining'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'إجمالي المستحق',
                _formatNumber(data['total_due'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'الربح الشهري',
                _formatNumber(data['monthly_profit'] ?? 0),
                arabicFont,
              ),
            ],
          ),
          // الصف الرابع
          pdfLib.TableRow(
            children: [
              _buildDataTableCell(
                'الربح السنوي',
                _formatNumber(data['annual_profit'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'النسبة المئوية',
                _formatNumber(data['percentage'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'إجمالي الربح',
                _formatNumber(data['total_profit'] ?? 0),
                arabicFont,
              ),
              _buildDataTableCell(
                'الملاحظات',
                data['notes']?.toString() ?? '-',
                arabicFont,
              ),
              _buildDataTableCell('', '', arabicFont),
            ],
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildDataTableCell(
    String label,
    String value,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        padding: const pdfLib.EdgeInsets.all(6),
        decoration: pdfLib.BoxDecoration(
          border: pdfLib.Border.all(color: pdfLib.PdfColors.grey, width: 0.5),
        ),
        child: pdfLib.Column(
          crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
          children: [
            pdfLib.Text(
              label,
              style: pdfLib.TextStyle(
                fontWeight: pdfLib.FontWeight.bold,
                fontSize: 10,
                font: arabicFont,
              ),
            ),
            pdfLib.SizedBox(height: 4),
            pdfLib.Text(
              value,
              style: pdfLib.TextStyle(fontSize: 8, font: arabicFont),
            ),
          ],
        ),
      ),
    );
  }

  static pdfLib.Widget _buildPdfStatusCell(
    String text,
    pdfLib.Font arabicFont, {
    bool hasPayment = false,
  }) {
    if (!hasPayment) {
      return _buildTableCell('-', arabicFont);
    }
    double value = double.tryParse(text) ?? 0;
    pdfLib.PdfColor color = pdfLib.PdfColors.black;
    if (value > 0) {
      color = pdfLib.PdfColors.red;
    } else if (value < 0) {
      color = pdfLib.PdfColors.green;
    }
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        padding: const pdfLib.EdgeInsets.all(6),
        child: pdfLib.Text(
          text,
          style: pdfLib.TextStyle(font: arabicFont, fontSize: 12, color: color),
          textAlign: pdfLib.TextAlign.center,
        ),
      ),
    );
  }

  static pdfLib.Widget _buildExpensesSummaryCard(
    double totalExpenses,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        decoration: pdfLib.BoxDecoration(
          color: pdfLib.PdfColors.brown50,
          border: pdfLib.Border.all(color: pdfLib.PdfColors.brown),
          borderRadius: pdfLib.BorderRadius.circular(8),
        ),
        padding: const pdfLib.EdgeInsets.all(16),
        child: pdfLib.Row(
          mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
          children: [
            pdfLib.Text(
              'إجمالي المصروفات الكلية',
              style: pdfLib.TextStyle(
                fontSize: 18,
                fontWeight: pdfLib.FontWeight.bold,
                font: arabicFont,
              ),
            ),
            pdfLib.Text(
              '${totalExpenses.toStringAsFixed(2)} ريال',
              style: pdfLib.TextStyle(
                fontSize: 20,
                fontWeight: pdfLib.FontWeight.bold,
                color: pdfLib.PdfColors.red,
                font: arabicFont,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pdfLib.Widget _buildYearlySummaryTable(
    Map<String, double> yearlyTotals,
    pdfLib.Font arabicFont,
  ) {
    var sortedEntries =
        yearlyTotals.entries.toList()
          ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: pdfLib.PdfColors.brown),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(2),
          1: pdfLib.FlexColumnWidth(3),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.brown100),
            children: [
              _buildTableCell('العام', arabicFont, isHeader: true),
              _buildTableCell('الإجمالي', arabicFont, isHeader: true),
            ],
          ),
          ...sortedEntries
              .map(
                (entry) => pdfLib.TableRow(
                  children: [
                    _buildTableCell(entry.key, arabicFont),
                    _buildTableCell(
                      '${entry.value.toStringAsFixed(2)} ريال',
                      arabicFont,
                    ),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildMonthlyExpensesTable(
    List<dynamic> expenses,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: pdfLib.PdfColors.brown),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1.2),
          1: pdfLib.FlexColumnWidth(1.2),
          2: pdfLib.FlexColumnWidth(1.5),
          3: pdfLib.FlexColumnWidth(2.0),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.brown100),
            children: [
              _buildTableCell('الشهر', arabicFont, isHeader: true),
              _buildTableCell('العام', arabicFont, isHeader: true),
              _buildTableCell('المبلغ', arabicFont, isHeader: true),
              _buildTableCell('ملاحظات', arabicFont, isHeader: true),
            ],
          ),
          ...expenses
              .map(
                (expense) => pdfLib.TableRow(
                  children: [
                    _buildTableCell(
                      expense['الشهر']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      expense['السنة']?.toString() ?? '-',
                      arabicFont,
                    ),
                    _buildTableCell(
                      '${(expense['المبلغ'] ?? 0).toStringAsFixed(2)} ريال',
                      arabicFont,
                    ),
                    _buildTableCell(
                      expense['ملاحظات']?.toString() ?? '-',
                      arabicFont,
                    ),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildLoanHeader(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
        children: [
          pdfLib.Text(
            'كشف حساب قرض العميل',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            data['customer_name'] ?? 'غير معروف',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildLoanInfoTable(
    Map<String, dynamic> data,
    double totalPaid,
    double remainingAmount,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(
          color: pdfLib.PdfColors.deepPurple,
          width: 1,
        ),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(2),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(
              color: pdfLib.PdfColors.deepPurple100,
            ),
            children: [
              _buildTableCell('معلومات القرض', arabicFont, isHeader: true),
              _buildTableCell('القيمة', arabicFont, isHeader: true),
            ],
          ),
          _buildLoanInfoRow(
            'مبلغ القرض',
            _formatNumber(data['amount'] ?? 0),
            arabicFont,
          ),
          _buildLoanInfoRow(
            'تاريخ القرض',
            data['loan_date']?.toString() ?? 'غير محدد',
            arabicFont,
          ),
          _buildLoanInfoRow(
            'تاريخ بداية السداد',
            data['payment_start_date']?.toString() ?? 'غير محدد',
            arabicFont,
          ),
          _buildLoanInfoRow(
            'الملاحظات',
            data['notes']?.toString() ?? 'لا يوجد',
            arabicFont,
          ),
          _buildLoanInfoRow(
            'إجمالي المدفوع',
            _formatNumber(totalPaid),
            arabicFont,
          ),
          _buildLoanInfoRow(
            'إجمالي المتبقي',
            _formatNumber(remainingAmount),
            arabicFont,
          ),
        ],
      ),
    );
  }

  static pdfLib.TableRow _buildLoanInfoRow(
    String label,
    String value,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.TableRow(
      children: [
        _buildTableCell(label, arabicFont, isHeader: true),
        _buildTableCell(value, arabicFont),
      ],
    );
  }

  static pdfLib.Widget _buildLoanPaymentsTable(
    List<DocumentSnapshot> payments,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'سجل السداد',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Table(
            border: pdfLib.TableBorder.all(
              color: pdfLib.PdfColors.deepPurple,
              width: 1,
            ),
            columnWidths: {
              0: pdfLib.FlexColumnWidth(1),
              1: pdfLib.FlexColumnWidth(2),
              2: pdfLib.FlexColumnWidth(2),
            },
            children: [
              pdfLib.TableRow(
                decoration: pdfLib.BoxDecoration(
                  color: pdfLib.PdfColors.deepPurple100,
                ),
                children: [
                  _buildTableCell('م', arabicFont, isHeader: true),
                  _buildTableCell('التاريخ', arabicFont, isHeader: true),
                  _buildTableCell('المبلغ', arabicFont, isHeader: true),
                ],
              ),
              ...payments
                  .map(
                    (payment) => pdfLib.TableRow(
                      children: [
                        _buildTableCell(
                          (payments.indexOf(payment) + 1).toString(),
                          arabicFont,
                        ),
                        _buildTableCell(
                          payment['payment_date']?.toString() ?? '-',
                          arabicFont,
                        ),
                        _buildTableCell(
                          _formatNumber(payment['amount'] ?? 0),
                          arabicFont,
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ],
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildShowroomSummary(
    double totalIncome,
    double totalExpense,
    double balance,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          _buildSummaryRow2(
            'إجمالي المستحق له',
            totalIncome,
            pdfLib.PdfColors.green,
            arabicFont,
          ),
          pdfLib.SizedBox(height: 10),
          _buildSummaryRow2(
            'إجمالي المستحق عليه',
            totalExpense,
            pdfLib.PdfColors.red,
            arabicFont,
          ),
          pdfLib.SizedBox(height: 10),
          _buildSummaryRow2(
            'صافي الحساب',
            balance,
            balance >= 0 ? pdfLib.PdfColors.green : pdfLib.PdfColors.red,
            arabicFont,
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildSummaryRow2(
    String title,
    double amount,
    pdfLib.PdfColor color,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        width: 300,
        margin: const pdfLib.EdgeInsets.symmetric(vertical: 4),
        child: pdfLib.Row(
          mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
          children: [
            pdfLib.Text(
              title,
              style: pdfLib.TextStyle(
                fontSize: 16,
                font: arabicFont,
                color: color,
              ),
            ),
            pdfLib.Text(
              amount.toStringAsFixed(2),
              style: pdfLib.TextStyle(
                fontSize: 16,
                fontWeight: pdfLib.FontWeight.bold,
                font: arabicFont,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pdfLib.Widget _buildShowroomTable(
    List<Map<String, dynamic>> transactions,
    String type,
    pdfLib.PdfColor color,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(color: color),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(2),
          2: pdfLib.FlexColumnWidth(1),
        },
        children: [
          pdfLib.TableRow(
            children: [
              _buildTableCell('المبلغ', arabicFont, isHeader: true),
              _buildTableCell('البيان', arabicFont, isHeader: true),
              _buildTableCell('التاريخ', arabicFont, isHeader: true),
            ],
          ),
          ...transactions
              .map(
                (transaction) => pdfLib.TableRow(
                  children: [
                    _buildTableCell(
                      (transaction['المبلغ'] ?? 0).toStringAsFixed(2),
                      arabicFont,
                    ),
                    _buildTableCell(
                      transaction['البيان']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      transaction['التاريخ']?.toString() ?? '',
                      arabicFont,
                    ),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildSoldItemsSummary(
    int totalQuantity,
    double grandTotal,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Row(
        mainAxisAlignment: pdfLib.MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard(
            'إجمالي العدد',
            totalQuantity.toString(),
            pdfLib.PdfColors.blue,
            arabicFont,
          ),
          _buildStatCard(
            'مجموع الكل',
            grandTotal.toStringAsFixed(2),
            pdfLib.PdfColors.green,
            arabicFont,
          ),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildStatCard(
    String title,
    String value,
    pdfLib.PdfColor color,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        width: 200,
        height: 100,
        decoration: pdfLib.BoxDecoration(
          color: color,
          borderRadius: pdfLib.BorderRadius.circular(10),
        ),
        padding: const pdfLib.EdgeInsets.all(15),
        child: pdfLib.Column(
          mainAxisAlignment: pdfLib.MainAxisAlignment.center,
          children: [
            pdfLib.Text(
              title,
              style: pdfLib.TextStyle(
                color: pdfLib.PdfColors.white,
                fontSize: 16,
                fontWeight: pdfLib.FontWeight.bold,
                font: arabicFont,
              ),
            ),
            pdfLib.SizedBox(height: 5),
            pdfLib.Text(
              value,
              style: pdfLib.TextStyle(
                color: pdfLib.PdfColors.white,
                fontSize: 18,
                fontWeight: pdfLib.FontWeight.bold,
                font: arabicFont,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pdfLib.Widget _buildSoldItemsTable(
    List<dynamic> items,
    String title,
    pdfLib.Font arabicFont,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(
          color: pdfLib.PdfColors.blue,
          width: 1.5,
        ),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(0.1),
          1: pdfLib.FlexColumnWidth(0.2),
          2: pdfLib.FlexColumnWidth(0.25),
          3: pdfLib.FlexColumnWidth(0.15),
          4: pdfLib.FlexColumnWidth(0.15),
          5: pdfLib.FlexColumnWidth(0.1),
          6: pdfLib.FlexColumnWidth(0.15),
          7: pdfLib.FlexColumnWidth(0.15),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.blue50),
            children: [
              _buildTableCell('م', arabicFont, isHeader: true),
              _buildTableCell('النوع', arabicFont, isHeader: true),
              _buildTableCell('المواصفات', arabicFont, isHeader: true),
              _buildTableCell('الموديل', arabicFont, isHeader: true),
              _buildTableCell('السعر', arabicFont, isHeader: true),
              _buildTableCell('العدد', arabicFont, isHeader: true),
              _buildTableCell('الإجمالي', arabicFont, isHeader: true),
              _buildTableCell('المالك', arabicFont, isHeader: true),
            ],
          ),
          ...items
              .map(
                (item) => pdfLib.TableRow(
                  children: [
                    _buildTableCell(
                      item['المسلسل']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['نوع السيارة']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['المواصفات']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['الموديل']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['السعر']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['العدد']?.toString() ?? '',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['الإجمالي']?.toString() ?? '0',
                      arabicFont,
                    ),
                    _buildTableCell(
                      item['المالك']?.toString() ?? '',
                      arabicFont,
                    ),
                  ],
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  static pdfLib.Widget _buildSummarySection(
    String title,
    Map<String, dynamic> data,
    pdfLib.PdfColor color,
    pdfLib.Font arabicFont,
    bool isInstallment,
  ) {
    final lightColor = _getLightColor(color);

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        margin: const pdfLib.EdgeInsets.only(bottom: 12),
        decoration: pdfLib.BoxDecoration(
          border: pdfLib.Border.all(color: pdfLib.PdfColors.black, width: 2.2),
          borderRadius: pdfLib.BorderRadius.circular(0),
        ),
        child: pdfLib.Column(
          children: [
            // Header
            pdfLib.Container(
              padding: const pdfLib.EdgeInsets.all(8),
              decoration: pdfLib.BoxDecoration(color: color),
              child: pdfLib.Text(
                title,
                style: pdfLib.TextStyle(
                  fontSize: 14,
                  fontWeight: pdfLib.FontWeight.bold,
                  color: pdfLib.PdfColors.white,
                  font: arabicFont,
                ),
                textAlign: pdfLib.TextAlign.center,
              ),
            ),
            // Table
            pdfLib.Table(
              border: pdfLib.TableBorder.all(
                color: pdfLib.PdfColors.black,
                width: 1.8,
              ),
              columnWidths:
                  isInstallment
                      ? {
                        0: const pdfLib.FixedColumnWidth(125),
                        1: const pdfLib.FixedColumnWidth(125),
                        2: const pdfLib.FixedColumnWidth(125),
                        3: const pdfLib.FixedColumnWidth(125),
                        4: const pdfLib.FixedColumnWidth(125),
                        5: const pdfLib.FixedColumnWidth(125),
                        6: const pdfLib.FixedColumnWidth(125),
                      }
                      : {
                        0: const pdfLib.FixedColumnWidth(140),
                        1: const pdfLib.FixedColumnWidth(140),
                        2: const pdfLib.FixedColumnWidth(140),
                        3: const pdfLib.FixedColumnWidth(140),
                        4: const pdfLib.FixedColumnWidth(140),
                        5: const pdfLib.FixedColumnWidth(140),
                      },
              children: [
                pdfLib.TableRow(
                  decoration: pdfLib.BoxDecoration(color: lightColor),
                  children:
                      isInstallment
                          ? [
                            _buildTableCell(
                              'اجمالي الأقساط',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'المدفوع اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الباقي اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'المستحق اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الخصم اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الربح اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الجميع',
                              arabicFont,
                              isHeader: true,
                            ),
                          ]
                          : [
                            _buildTableCell(
                              'المدفوع اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الباقي اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'المستحق اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الخصم اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الربح اجمالاً',
                              arabicFont,
                              isHeader: true,
                            ),
                            _buildTableCell(
                              'الجميع',
                              arabicFont,
                              isHeader: true,
                            ),
                          ],
                ),
                pdfLib.TableRow(
                  children:
                      isInstallment
                          ? [
                            _buildTableCell(
                              _formatNumber(data['installments']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['paid']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['remaining']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['due']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['discount']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['profit']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['all']),
                              arabicFont,
                            ),
                          ]
                          : [
                            _buildTableCell(
                              _formatNumber(data['paid']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['remaining']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['due']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['discount']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['profit']),
                              arabicFont,
                            ),
                            _buildTableCell(
                              _formatNumber(data['all']),
                              arabicFont,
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

  static pdfLib.Widget _buildCashSummarySection(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    final color = pdfLib.PdfColors.deepOrange;
    final lightColor = _getLightColor(color);

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        margin: const pdfLib.EdgeInsets.only(bottom: 12),
        decoration: pdfLib.BoxDecoration(
          border: pdfLib.Border.all(color: pdfLib.PdfColors.black, width: 2.2),
          borderRadius: pdfLib.BorderRadius.circular(0),
        ),
        child: pdfLib.Column(
          children: [
            // Header
            pdfLib.Container(
              padding: const pdfLib.EdgeInsets.all(12),
              decoration: pdfLib.BoxDecoration(color: color),
              child: pdfLib.Text(
                'البيع النقدي',
                style: pdfLib.TextStyle(
                  fontSize: 14,
                  fontWeight: pdfLib.FontWeight.bold,
                  color: pdfLib.PdfColors.white,
                  font: arabicFont,
                ),
                textAlign: pdfLib.TextAlign.center,
              ),
            ),
            // Table
            pdfLib.Table(
              border: pdfLib.TableBorder.all(
                color: pdfLib.PdfColors.black,
                width: 1.8,
              ),
              columnWidths: {
                0: const pdfLib.FixedColumnWidth(280),
                1: const pdfLib.FixedColumnWidth(280),
                2: const pdfLib.FixedColumnWidth(280),
              },
              children: [
                pdfLib.TableRow(
                  decoration: pdfLib.BoxDecoration(color: lightColor),
                  children: [
                    _buildTableCell('صافي الشراء', arabicFont, isHeader: true),
                    _buildTableCell('صافي البيع', arabicFont, isHeader: true),
                    _buildTableCell('الربح', arabicFont, isHeader: true),
                  ],
                ),
                pdfLib.TableRow(
                  children: [
                    _buildTableCell(
                      _formatNumber(data['netPurchase']),
                      arabicFont,
                    ),
                    _buildTableCell(_formatNumber(data['netSale']), arabicFont),
                    _buildTableCell(_formatNumber(data['profit']), arabicFont),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static pdfLib.Widget _buildSalesSummarySection(
    Map<String, dynamic> data,
    pdfLib.Font arabicFont,
  ) {
    final color = pdfLib.PdfColors.pink;
    final lightColor = _getLightColor(color);

    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Container(
        margin: const pdfLib.EdgeInsets.only(bottom: 12),
        decoration: pdfLib.BoxDecoration(
          border: pdfLib.Border.all(color: pdfLib.PdfColors.black, width: 2.2),
          borderRadius: pdfLib.BorderRadius.circular(0),
        ),
        child: pdfLib.Column(
          children: [
            // Header
            pdfLib.Container(
              padding: const pdfLib.EdgeInsets.all(8),
              decoration: pdfLib.BoxDecoration(color: color),
              child: pdfLib.Text(
                'المبيعات',
                style: pdfLib.TextStyle(
                  fontSize: 14,
                  fontWeight: pdfLib.FontWeight.bold,
                  color: pdfLib.PdfColors.white,
                  font: arabicFont,
                ),
                textAlign: pdfLib.TextAlign.center,
              ),
            ),
            // Table
            pdfLib.Table(
              border: pdfLib.TableBorder.all(
                color: pdfLib.PdfColors.black,
                width: 1.8,
              ),
              columnWidths: {
                0: const pdfLib.FixedColumnWidth(120),
                1: const pdfLib.FixedColumnWidth(120),
                2: const pdfLib.FixedColumnWidth(120),
                3: const pdfLib.FixedColumnWidth(120),
                4: const pdfLib.FixedColumnWidth(120),
                5: const pdfLib.FixedColumnWidth(120),
                6: const pdfLib.FixedColumnWidth(120),
                7: const pdfLib.FixedColumnWidth(120),
              },
              children: [
                // First row - merged headers
                pdfLib.TableRow(
                  decoration: pdfLib.BoxDecoration(color: lightColor),
                  children: [
                    _buildTableCell('السيارات', arabicFont, isHeader: true),
                    _buildTableCell('', arabicFont, isHeader: true),
                    _buildTableCell('العقارات', arabicFont, isHeader: true),
                    _buildTableCell('', arabicFont, isHeader: true),
                    _buildTableCell('الجوالات', arabicFont, isHeader: true),
                    _buildTableCell('', arabicFont, isHeader: true),
                    _buildTableCell('البطاقات', arabicFont, isHeader: true),
                    _buildTableCell('', arabicFont, isHeader: true),
                  ],
                ),
                // Second row - sub headers
                pdfLib.TableRow(
                  decoration: pdfLib.BoxDecoration(color: lightColor),
                  children: [
                    _buildTableCell('العدد', arabicFont, isHeader: true),
                    _buildTableCell('السعر', arabicFont, isHeader: true),
                    _buildTableCell('العدد', arabicFont, isHeader: true),
                    _buildTableCell('السعر', arabicFont, isHeader: true),
                    _buildTableCell('العدد', arabicFont, isHeader: true),
                    _buildTableCell('السعر', arabicFont, isHeader: true),
                    _buildTableCell('العدد', arabicFont, isHeader: true),
                    _buildTableCell('السعر', arabicFont, isHeader: true),
                  ],
                ),
                // Data row
                pdfLib.TableRow(
                  children: [
                    _buildTableCell(data['carsCount'].toString(), arabicFont),
                    _buildTableCell(
                      _formatNumber(data['carsTotal']),
                      arabicFont,
                    ),
                    _buildTableCell(data['homesCount'].toString(), arabicFont),
                    _buildTableCell(
                      _formatNumber(data['homesTotal']),
                      arabicFont,
                    ),
                    _buildTableCell(data['phonesCount'].toString(), arabicFont),
                    _buildTableCell(
                      _formatNumber(data['phonesTotal']),
                      arabicFont,
                    ),
                    _buildTableCell(data['idsCount'].toString(), arabicFont),
                    _buildTableCell(
                      _formatNumber(data['idsTotal']),
                      arabicFont,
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

  static pdfLib.PdfColor _getLightColor(pdfLib.PdfColor baseColor) {
    if (baseColor == pdfLib.PdfColors.blue) return pdfLib.PdfColors.lightBlue;
    if (baseColor == pdfLib.PdfColors.green) return pdfLib.PdfColors.lightGreen;
    if (baseColor == pdfLib.PdfColors.orange)
      return pdfLib.PdfColors.orangeAccent;
    if (baseColor == pdfLib.PdfColors.purple)
      return pdfLib.PdfColors.purpleAccent;
    if (baseColor == pdfLib.PdfColors.teal) return pdfLib.PdfColors.teal;
    if (baseColor == pdfLib.PdfColors.indigo)
      return pdfLib.PdfColors.indigoAccent;
    if (baseColor == pdfLib.PdfColors.deepOrange)
      return pdfLib.PdfColors.deepOrangeAccent;
    if (baseColor == pdfLib.PdfColors.deepPurple)
      return pdfLib.PdfColors.deepPurpleAccent;
    if (baseColor == pdfLib.PdfColors.pink) return pdfLib.PdfColors.pinkAccent;
    if (baseColor == pdfLib.PdfColors.red) return pdfLib.PdfColors.redAccent;
    if (baseColor == pdfLib.PdfColors.brown) return pdfLib.PdfColors.brown;
    if (baseColor == pdfLib.PdfColors.deepPurple)
      return pdfLib.PdfColors.deepPurple;
    return pdfLib.PdfColors.grey200;
  }

  static Future<Map<String, dynamic>> _fetchInstallmentDataForPdf(
    bool isEnded,
  ) async {
    String collectionName = isEnded ? 'ex_installments' : 'installments';
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection(collectionName).get();

    double installments = 0;
    double paid = 0;
    double remaining = 0;
    double due = 0;
    double discount = 0;
    double profit = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      installments += (data['monthly_installment'] ?? 0).toDouble();
      paid += (data['total_paid'] ?? 0).toDouble();
      remaining += (data['total_remaining'] ?? 0).toDouble();
      due += (data['total_due'] ?? 0).toDouble();
      discount += (data['discount'] ?? 0).toDouble();
      profit += (data['total_profit'] ?? 0).toDouble();
    }

    return {
      'installments': installments,
      'paid': paid,
      'remaining': remaining,
      'due': due,
      'discount': discount,
      'profit': profit,
      'all': paid + remaining,
    };
  }

  static Future<Map<String, dynamic>> _fetchGracePeriodDataForPdf(
    bool isEnded,
  ) async {
    String collectionName = isEnded ? 'ex_grace' : 'grace_periods';
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection(collectionName).get();

    double paid = 0;
    double remaining = 0;
    double due = 0;
    double discount = 0;
    double profit = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      paid += (data['total_paid'] ?? 0).toDouble();
      remaining += (data['total_remaining'] ?? 0).toDouble();
      due += (data['total_due'] ?? 0).toDouble();
      discount += (data['discount'] ?? 0).toDouble();
      profit += (data['total_profit'] ?? 0).toDouble();
    }

    return {
      'paid': paid,
      'remaining': remaining,
      'due': due,
      'discount': discount,
      'profit': profit,
      'all': paid + remaining,
    };
  }

  static Future<Map<String, dynamic>> _fetchCashDataForPdf() async {
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection('cash').get();

    double netPurchase = 0;
    double netSale = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      netPurchase += (data['net_purchase'] ?? 0).toDouble();
      netSale += (data['net_sale'] ?? 0).toDouble();
    }

    return {
      'netPurchase': netPurchase,
      'netSale': netSale,
      'profit': netSale - netPurchase,
    };
  }

  static Future<Map<String, dynamic>> _fetchSalesDataForPdf() async {
    final carsSnapshot =
        await FirebaseFirestore.instance.collection('sold_cars').get();
    final homesSnapshot =
        await FirebaseFirestore.instance.collection('sold_homes').get();
    final phonesSnapshot =
        await FirebaseFirestore.instance.collection('sold_phones').get();
    final idsSnapshot =
        await FirebaseFirestore.instance.collection('sold_ids').get();

    return {
      'carsCount': carsSnapshot.docs.fold(
        0,
        (sum, doc) =>
            sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
      ),
      'carsTotal': carsSnapshot.docs.fold(
        0.0,
        (sum, doc) =>
            sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
      ),
      'homesCount': homesSnapshot.docs.fold(
        0,
        (sum, doc) =>
            sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
      ),
      'homesTotal': homesSnapshot.docs.fold(
        0.0,
        (sum, doc) =>
            sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
      ),
      'phonesCount': phonesSnapshot.docs.fold(
        0,
        (sum, doc) =>
            sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
      ),
      'phonesTotal': phonesSnapshot.docs.fold(
        0.0,
        (sum, doc) =>
            sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
      ),
      'idsCount': idsSnapshot.docs.fold(
        0,
        (sum, doc) =>
            sum + (int.tryParse(doc['العدد']?.toString() ?? '0') ?? 0),
      ),
      'idsTotal': idsSnapshot.docs.fold(
        0.0,
        (sum, doc) =>
            sum + (double.tryParse(doc['الإجمالي']?.toString() ?? '0') ?? 0.0),
      ),
    };
  }

  static String _formatNumber(dynamic value) {
    try {
      final number =
          value is num ? value : double.tryParse(value.toString()) ?? 0;
      return NumberFormat.decimalPattern('ar').format(number);
    } catch (e) {
      return '0';
    }
  }
}
