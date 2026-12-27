import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart' as pdfLib;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdfLib;
import 'package:pdf/widgets.dart' as pw;

class ReportsDashboard extends StatefulWidget {
  const ReportsDashboard({super.key});

  @override
  _ReportsDashboardState createState() => _ReportsDashboardState();
}

class _ReportsDashboardState extends State<ReportsDashboard> {
  final Map<String, bool> _selectedReports = {};
  bool _isGenerating = false;
  int _currentProgress = 0;
  int _totalReports = 0;
  String _currentReportName = '';
  List<ReportInfo> _availableReports = [];
  pdfLib.Font? _arabicFont;
  bool _fontLoaded = false;
  final NumberFormat _numberFormat = NumberFormat.decimalPattern('ar');

  @override
  void initState() {
    super.initState();
    _initializeReports();
    _loadArabicFont();
  }

  void _initializeReports() {
    _availableReports = [
      ReportInfo(
        id: 'active_clients',
        arabicName: 'المستأجرين الجاريين',
        color: pdfLib.PdfColors.blue,
      ),
      ReportInfo(
        id: 'expired_clients',
        arabicName: 'المستأجرين المنتهيين',
        color: pdfLib.PdfColors.green,
      ),
      ReportInfo(
        id: 'expenses',
        arabicName: 'المصروفات',
        color: pdfLib.PdfColors.red,
      ),
      ReportInfo(
        id: 'unsold_lands',
        arabicName: 'الأراضي والعقارات غير المباعة',
        color: pdfLib.PdfColors.orange,
      ),
      ReportInfo(
        id: 'sold_lands',
        arabicName: 'الأراضي والعقارات المباعة',
        color: pdfLib.PdfColors.purple,
      ),
      ReportInfo(
        id: 'properties_summary',
        arabicName: 'ملخص العقارات',
        color: pdfLib.PdfColors.teal,
      ),
    ];

    for (final report in _availableReports) {
      _selectedReports[report.id] = true;
    }
  }

  Future<void> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      final arabicFont = pdfLib.Font.ttf(fontData.buffer.asByteData());

      setState(() {
        _arabicFont = arabicFont;
        _fontLoaded = true;
      });
    } catch (e) {
      debugPrint('Failed to load font: $e');
      setState(() {
        _fontLoaded = false;
      });
    }
  }

  Future<void> _generateSelectedReports() async {
    if (!_fontLoaded || _arabicFont == null) {
      _showErrorDialog(
        'الخط العربي لم يتم تحميله بعد. يرجى الانتظار أو التحقق من ملف الخط.',
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _currentProgress = 0;
      _totalReports = _selectedReports.values.where((v) => v).length;
    });

    try {
      final selectedReports =
          _availableReports
              .where((report) => _selectedReports[report.id] ?? false)
              .toList();

      final Map<String, Uint8List?> results = {};

      for (int i = 0; i < selectedReports.length; i++) {
        final report = selectedReports[i];

        setState(() {
          _currentProgress = i + 1;
          _currentReportName = report.arabicName;
        });

        Uint8List? pdfData;
        try {
          switch (report.id) {
            case 'active_clients':
              pdfData = await _generateActiveClientsPdf();
              break;
            case 'expired_clients':
              pdfData = await _generateExpiredClientsPdf();
              break;
            case 'expenses':
              pdfData = await _generateExpensesPdf();
              break;
            case 'unsold_lands':
              pdfData = await _generateUnsoldLandsPdf();
              break;
            case 'sold_lands':
              pdfData = await _generateSoldLandsPdf();
              break;
            case 'properties_summary':
              pdfData = await _generatePropertiesSummaryPdf();
              break;
            default:
              pdfData = null;
          }
        } catch (e) {
          debugPrint('Error generating ${report.arabicName} PDF: $e');
          // استمر في إنشاء التقارير الأخرى
        }

        results[report.id] = pdfData;
      }

      await _saveAllReports(results);

      // حساب عدد التقارير المنشأة بنجاح
      final successfulReports =
          results.values.where((v) => v != null && v.isNotEmpty).length;
      _showSuccessDialog(successfulReports);
    } catch (e) {
      _showErrorDialog('حدث خطأ أثناء إنشاء التقارير:\n$e');
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  // ============ Active Clients PDF (نسخة طبق الأصل من ClientListPage) ============
  Future<Uint8List?> _generateActiveClientsPdf() async {
    try {
      final clientsSnapshot =
          await FirebaseFirestore.instance
              .collection('added_clients')
              .orderBy('timestamp', descending: false)
              .get();

      final allClients = clientsSnapshot.docs;

      if (allClients.isEmpty) {
        return null;
      }

      if (_arabicFont == null) {
        throw Exception('الخط العربي غير محمل');
      }

      final pdf = pw.Document();

      // الصفحة الأولى (بنفس طريقة ClientListPage)
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => [
                _buildFirstPageHeaderActiveClients(allClients.length),
                _buildClientsTableActiveClients(allClients),
              ],
        ),
      );

      // إنشاء صفحات لكل عميل (بنفس ترتيب الصفحة الأصلية)
      for (int i = 0; i < allClients.length; i++) {
        final client = allClients[i];
        final clientData = client.data() as Map<String, dynamic>;

        // صفحة بيانات العميل - نفس تصميم الصفحة الأصلية
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            theme: pw.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    children: [
                      _buildClientHeader(clientData),
                      _buildClientDetailsTableActiveClients(clientData),
                    ],
                  ),
                ),
          ),
        );

        // صفحات جدول السداد (إذا وجد) - نفس طريقة الأصلية
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('added_clients')
                .doc(client.id)
                .collection('payments')
                .orderBy('serial')
                .get();

        if (paymentsSnapshot.docs.isNotEmpty) {
          // تقسيم المدفوعات إلى مجموعات من 20 دفعة لكل صفحة (زي الأصل)
          final paymentChunks = _chunkListPayments(paymentsSnapshot.docs, 20);

          for (
            int chunkIndex = 0;
            chunkIndex < paymentChunks.length;
            chunkIndex++
          ) {
            final chunk = paymentChunks[chunkIndex];
            pdf.addPage(
              pw.Page(
                pageFormat: PdfPageFormat.a4,
                theme: pw.ThemeData.withFont(base: _arabicFont!),
                build:
                    (context) => pw.Directionality(
                      textDirection: pw.TextDirection.rtl,
                      child: pw.Column(
                        children: [
                          // عنوان الصفحة
                          pw.Text(
                            'جدول مدفوعات: ${clientData['tenantName'] ?? 'غير معروف'}',
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              font: _arabicFont,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          // إذا كان فيه أكتر من صفحة
                          if (paymentChunks.length > 1)
                            pw.Text(
                              'الصفحة ${chunkIndex + 1} من ${paymentChunks.length}',
                              style: pw.TextStyle(
                                fontSize: 12,
                                font: _arabicFont,
                              ),
                            ),
                          pw.SizedBox(height: 10),
                          _buildPaymentsTable(chunk, chunkIndex * 20),
                        ],
                      ),
                    ),
              ),
            );
          }
        }
      }

      return pdf.save();
    } catch (e) {
      debugPrint('Error generating active clients PDF: $e');
      return null;
    }
  }

  pw.Widget _buildFirstPageHeaderActiveClients(int clientsCount) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Text(
            'قائمة العملاء الجاريين',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _arabicFont,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            textAlign: pw.TextAlign.center,
            'عدد العملاء: $clientsCount',
            style: pw.TextStyle(fontSize: 18, font: _arabicFont),
          ),
          pw.SizedBox(height: 20),
        ],
      ),
    );
  }

  pw.Widget _buildClientsTableActiveClients(
    List<QueryDocumentSnapshot> clients,
  ) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Table(
        border: pw.TableBorder.all(),
        columnWidths: {
          0: pw.FlexColumnWidth(0.5),
          1: pw.FlexColumnWidth(1.5),
          2: pw.FlexColumnWidth(1.2),
          3: pw.FlexColumnWidth(1.2),
          4: pw.FlexColumnWidth(1.5),
          5: pw.FlexColumnWidth(1.2),
          6: pw.FlexColumnWidth(1.2),
          7: pw.FlexColumnWidth(1.2),
          8: pw.FlexColumnWidth(1.2),
          9: pw.FlexColumnWidth(2.0),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.blue700),
            children: [
              _buildPdfHeaderCell('م'),
              _buildPdfHeaderCell('اسم العميل'),
              _buildPdfHeaderCell('اسم العقار'),
              _buildPdfHeaderCell('قيمة الإيجار'),
              _buildPdfHeaderCell('نوع العقد'),
              _buildPdfHeaderCell('إجمالي المدفوع'),
              _buildPdfHeaderCell('إجمالي المتبقي'),
              _buildPdfHeaderCell('تاريخ انتهاء العقد'),
              _buildPdfHeaderCell('حذف'),
            ],
          ),
          ...clients.asMap().entries.map((entry) {
            final index = entry.key;
            final client = entry.value;
            final clientData = client.data() as Map<String, dynamic>;

            return pw.TableRow(
              children: [
                _buildPdfDataCell('${index + 1}'),
                _buildPdfDataCell(clientData['tenantName'] ?? 'غير معروف'),
                _buildPdfDataCell(clientData['propertyName'] ?? 'غير معروف'),
                _buildPdfDataCell('${clientData['periodicPayment'] ?? 0} ر.س'),
                _buildPdfDataCell(clientData['contractType'] ?? 'غير محدد'),
                _buildPdfDataCell('${clientData['totalPaid'] ?? 0} ر.س'),
                _buildPdfDataCell('${clientData['totalRemaining'] ?? 0} ر.س'),
                _buildPdfDataCell(clientData['leaseEnd'] ?? 'غير محدد'),
                _buildPdfDataCell(''),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pw.Widget _buildClientDetailsTableActiveClients(
    Map<String, dynamic> clientData,
  ) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Table(
        border: pw.TableBorder.all(),
        columnWidths: {
          0: pw.FlexColumnWidth(1.5),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(1.5),
          3: pw.FlexColumnWidth(2),
        },
        children: [
          // الصف الأول
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['tenantName'] ?? 'غير معروف'),
              _buildPdfHeaderCell('اسم المستأجر'),
              _buildPdfDataCell(clientData['idNumber'] ?? 'غير معروف'),
              _buildPdfHeaderCell('رقم الهوية'),
            ],
          ),

          // الصف الثاني
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['propertyName'] ?? 'غير معروف'),
              _buildPdfHeaderCell('اسم العقار'),
              _buildPdfDataCell(clientData['phone'] ?? 'غير معروف'),
              _buildPdfHeaderCell('رقم الجوال'),
            ],
          ),

          // الصف الثالث
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['contractDate'] ?? 'غير معروف'),
              _buildPdfHeaderCell('تاريخ العقد'),
              _buildPdfDataCell(clientData['apartmentNumber'] ?? 'غير معروف'),
              _buildPdfHeaderCell('رقم الشقة'),
            ],
          ),

          // الصف الرابع
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['leaseEnd'] ?? 'غير معروف'),
              _buildPdfHeaderCell('نهاية الإيجار'),
              _buildPdfDataCell(clientData['leaseStart'] ?? 'غير معروف'),
              _buildPdfHeaderCell('بداية الإيجار'),
            ],
          ),

          // الصف الخامس
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['contractType'] ?? 'غير معروف'),
              _buildPdfHeaderCell('نوع العقد'),
              _buildPdfDataCell(clientData['contractPlace'] ?? 'غير معروف'),
              _buildPdfHeaderCell('مكان العقد'),
            ],
          ),

          // الصف السادس
          pw.TableRow(
            children: [
              _buildPdfDataCell('${clientData['depositAmount'] ?? 0} ر.س'),
              _buildPdfHeaderCell('مبلغ الضمان'),
              _buildPdfDataCell(clientData['paymentMethod'] ?? 'غير معروف'),
              _buildPdfHeaderCell('طريقة الدفع'),
            ],
          ),

          // الصف السابع
          pw.TableRow(
            children: [
              _buildPdfDataCell('${clientData['periodicPayment'] ?? 0} ر.س'),
              _buildPdfHeaderCell('الدفعة الدورية'),
              _buildPdfDataCell('${clientData['annualRent'] ?? 0} ر.س'),
              _buildPdfHeaderCell('القيمة السنوية'),
            ],
          ),

          // الصف الثامن
          pw.TableRow(
            children: [
              _buildPdfDataCell('${clientData['totalPaid'] ?? 0} ر.س'),
              _buildPdfHeaderCell('إجمالي المدفوع'),
              _buildPdfDataCell('${clientData['fixedCharges'] ?? 0} ر.س'),
              _buildPdfHeaderCell('مستحقات ثابتة'),
            ],
          ),

          // الصف التاسع
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['dueDate'] ?? 'غير محدد'),
              _buildPdfHeaderCell('تاريخ الاستحقاق'),
              _buildPdfDataCell('${clientData['totalRemaining'] ?? 0} ر.س'),
              _buildPdfHeaderCell('إجمالي المتبقي'),
            ],
          ),

          // الصف العاشر
          pw.TableRow(
            children: [
              _buildPdfDataCell('${clientData['additionalAmounts'] ?? 0} ر.س'),
              _buildPdfHeaderCell('مبالغ إضافية'),
              _buildPdfDataCell('${clientData['fixedAmounts'] ?? 0} ر.س'),
              _buildPdfHeaderCell('مبالغ ثابتة'),
            ],
          ),

          // الصف الحادي عشر
          pw.TableRow(
            children: [
              _buildPdfDataCell(clientData['contractNumber'] ?? 'غير معروف'),
              _buildPdfHeaderCell('رقم سجل العقد'),
              pw.Container(),
              pw.Container(),
            ],
          ),
        ],
      ),
    );
  }

  // ============ Expired Clients PDF (نسخة طبق الأصل من ExClientslist) ============
  Future<Uint8List?> _generateExpiredClientsPdf() async {
    try {
      final clientsSnapshot =
          await FirebaseFirestore.instance
              .collection('ex-clients')
              .orderBy('timestamp', descending: false)
              .get();

      final allClients = clientsSnapshot.docs;

      if (allClients.isEmpty) {
        return null;
      }

      if (_arabicFont == null) {
        throw Exception('الخط العربي غير محمل');
      }

      final pdf = pw.Document();

      // الصفحة الأولى (بنفس طريقة ExClientslist)
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => [
                _buildFirstPageHeaderExpiredClients(allClients.length),
                _buildClientsTableExpiredClients(allClients),
              ],
        ),
      );

      // إنشاء صفحات لكل عميل (بنفس ترتيب الصفحة الأصلية)
      for (int i = 0; i < allClients.length; i++) {
        final client = allClients[i];
        final clientData = client.data() as Map<String, dynamic>;

        // صفحة بيانات العميل - نفس تصميم الصفحة الأصلية
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            theme: pw.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    children: [
                      _buildClientHeader(clientData),
                      _buildClientDetailsTableExpiredClients(clientData),
                    ],
                  ),
                ),
          ),
        );

        // صفحات جدول السداد (إذا وجد) - نفس طريقة الأصلية
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('ex-clients')
                .doc(client.id)
                .collection('payments')
                .orderBy('serial')
                .get();

        if (paymentsSnapshot.docs.isNotEmpty) {
          // تقسيم المدفوعات إلى مجموعات من 20 دفعة لكل صفحة (زي الأصل)
          final paymentChunks = _chunkListPayments(paymentsSnapshot.docs, 20);

          for (
            int chunkIndex = 0;
            chunkIndex < paymentChunks.length;
            chunkIndex++
          ) {
            final chunk = paymentChunks[chunkIndex];
            pdf.addPage(
              pw.Page(
                pageFormat: PdfPageFormat.a4,
                theme: pw.ThemeData.withFont(base: _arabicFont!),
                build:
                    (context) => pw.Directionality(
                      textDirection: pw.TextDirection.rtl,
                      child: pw.Column(
                        children: [
                          // عنوان الصفحة
                          pw.Text(
                            'جدول مدفوعات: ${clientData['tenantName'] ?? 'غير معروف'}',
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              font: _arabicFont,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          // إذا كان فيه أكتر من صفحة
                          if (paymentChunks.length > 1)
                            pw.Text(
                              'الصفحة ${chunkIndex + 1} من ${paymentChunks.length}',
                              style: pw.TextStyle(
                                fontSize: 12,
                                font: _arabicFont,
                              ),
                            ),
                          pw.SizedBox(height: 10),
                          _buildPaymentsTable(chunk, chunkIndex * 20),
                        ],
                      ),
                    ),
              ),
            );
          }
        }
      }

      return pdf.save();
    } catch (e) {
      debugPrint('Error generating expired clients PDF: $e');
      return null;
    }
  }

  pw.Widget _buildFirstPageHeaderExpiredClients(int clientsCount) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Text(
            'قائمة العملاء المنتهيين',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _arabicFont,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            textAlign: pw.TextAlign.center,
            'عدد العملاء: $clientsCount',
            style: pw.TextStyle(fontSize: 18, font: _arabicFont),
          ),
          pw.SizedBox(height: 20),
        ],
      ),
    );
  }

  pw.Widget _buildClientsTableExpiredClients(
    List<QueryDocumentSnapshot> clients,
  ) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Table(
        border: pw.TableBorder.all(),
        columnWidths: {
          0: pw.FlexColumnWidth(0.5),
          1: pw.FlexColumnWidth(1.5),
          2: pw.FlexColumnWidth(1.2),
          3: pw.FlexColumnWidth(1.2),
          4: pw.FlexColumnWidth(1.5),
          5: pw.FlexColumnWidth(1.2),
          6: pw.FlexColumnWidth(1.2),
          7: pw.FlexColumnWidth(1.2),
          8: pw.FlexColumnWidth(1.2),
          9: pw.FlexColumnWidth(2.0),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.blue700),
            children: [
              _buildPdfHeaderCell('م'),
              _buildPdfHeaderCell('اسم العميل'),
              _buildPdfHeaderCell('اسم العقار'),
              _buildPdfHeaderCell('قيمة الإيجار'),
              _buildPdfHeaderCell('نوع العقد'),
              _buildPdfHeaderCell('إجمالي المدفوع'),
              _buildPdfHeaderCell('إجمالي المتبقي'),
              _buildPdfHeaderCell('تاريخ انتهاء العقد'),
              _buildPdfHeaderCell('حذف'),
            ],
          ),
          ...clients.asMap().entries.map((entry) {
            final index = entry.key;
            final client = entry.value;
            final clientData = client.data() as Map<String, dynamic>;

            return pw.TableRow(
              children: [
                _buildPdfDataCell('${index + 1}'),
                _buildPdfDataCell(clientData['tenantName'] ?? 'غير معروف'),
                _buildPdfDataCell(clientData['propertyName'] ?? 'غير معروف'),
                _buildPdfDataCell('${clientData['periodicPayment'] ?? 0} ر.س'),
                _buildPdfDataCell(clientData['contractType'] ?? 'غير محدد'),
                _buildPdfDataCell('${clientData['totalPaid'] ?? 0} ر.س'),
                _buildPdfDataCell('${clientData['totalRemaining'] ?? 0} ر.س'),
                _buildPdfDataCell(clientData['leaseEnd'] ?? 'غير محدد'),
                _buildPdfDataCell(''),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pw.Widget _buildClientDetailsTableExpiredClients(
    Map<String, dynamic> clientData,
  ) {
    // نفس جدول العملاء الجاريين تماماً
    return _buildClientDetailsTableActiveClients(clientData);
  }

  // دالة لتقسيم المدفوعات (بنفس طريقة الصفحة الأصلية)
  List<List<QueryDocumentSnapshot>> _chunkListPayments(
    List<QueryDocumentSnapshot> list,
    int chunkSize,
  ) {
    List<List<QueryDocumentSnapshot>> chunks = [];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(
        list.sublist(
          i,
          i + chunkSize > list.length ? list.length : i + chunkSize,
        ),
      );
    }
    return chunks;
  }

  // دالة بناء جدول المدفوعات (بنفس طريقة الصفحة الأصلية)
  pw.Widget _buildPaymentsTable(
    List<QueryDocumentSnapshot> payments,
    int startIndex,
  ) {
    if (payments.isEmpty) {
      return pw.Text(
        'لا توجد دفعات مسجلة لهذا العميل',
        style: pw.TextStyle(font: _arabicFont, color: PdfColors.red),
      );
    }

    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: pw.FlexColumnWidth(0.5),
        1: pw.FlexColumnWidth(1.5),
        2: pw.FlexColumnWidth(1.2),
        3: pw.FlexColumnWidth(1.2),
        4: pw.FlexColumnWidth(1.5),
        5: pw.FlexColumnWidth(1.2),
        6: pw.FlexColumnWidth(1.2),
        7: pw.FlexColumnWidth(1.2),
        8: pw.FlexColumnWidth(1.2),
        9: pw.FlexColumnWidth(2.0),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blue700),
          children: [
            _buildPdfHeaderCell('م'),
            _buildPdfHeaderCell('تاريخ الاستحقاق'),
            _buildPdfHeaderCell('مبلغ الدفعة'),
            _buildPdfHeaderCell('السداد'),
            _buildPdfHeaderCell('تاريخ السداد'),
            _buildPdfHeaderCell('المدفوع'),
            _buildPdfHeaderCell('المتبقي'),
            _buildPdfHeaderCell('المبالغ الثابتة'),
            _buildPdfHeaderCell('المبالغ الإضافية'),
            _buildPdfHeaderCell('الملاحظات'),
          ],
        ),
        ...payments.asMap().entries.map((entry) {
          final index = entry.key;
          final payment = entry.value;
          final data = payment.data() as Map<String, dynamic>;
          final isPaid = data['isPaid'] ?? false;
          final paidAmount = data['paidAmount']?.toDouble() ?? 0.0;
          final paymentAmount = data['paymentAmount']?.toDouble() ?? 0.0;
          final remainingAmount = data['remainingAmount']?.toDouble() ?? 0.0;
          final fixedAmount = data['fixedAmount']?.toDouble() ?? 0.0;
          final additionalAmount = data['additionalAmount']?.toDouble() ?? 0.0;

          return pw.TableRow(
            children: [
              _buildPdfDataCell('${startIndex + index + 1}'), // العد المتتالي
              _buildPdfDataCell(_formatDate(data['dueDate'])),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(paymentAmount)} ',
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(paidAmount)}',
              ),
              _buildPdfDataCell(
                data['paymentDate'] != null
                    ? _formatDate(data['paymentDate'])
                    : '-',
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(paidAmount)}',
                color: isPaid ? PdfColors.green : PdfColors.black,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(remainingAmount)}',
                color: remainingAmount > 0 ? PdfColors.red : PdfColors.green,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(fixedAmount)} ',
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(additionalAmount)}',
              ),
              _buildPdfDataCell(data['notes'] ?? '-'),
            ],
          );
        }).toList(),
      ],
    );
  }

  // // ============ Active Clients PDF (نسخة طبق الأصل من ClientListPage) ============
  // Future<Uint8List?> _generateActiveClientsPdf() async {
  //   try {
  //     final clientsSnapshot =
  //         await FirebaseFirestore.instance
  //             .collection('added_clients')
  //             .orderBy('timestamp', descending: false)
  //             .get();

  //     final allClients = clientsSnapshot.docs;

  //     if (allClients.isEmpty) {
  //       return null;
  //     }

  //     if (_arabicFont == null) {
  //       throw Exception('الخط العربي غير محمل');
  //     }

  //     final pdf = pw.Document();

  //     // الصفحة الأولى (بنفس طريقة ClientListPage)
  //     pdf.addPage(
  //       pw.MultiPage(
  //         pageFormat: PdfPageFormat.a4,
  //         theme: pw.ThemeData.withFont(base: _arabicFont!),
  //         build:
  //             (context) => [
  //               _buildFirstPageHeaderActiveClients(allClients.length),
  //               _buildClientsTableActiveClients(allClients),
  //             ],
  //       ),
  //     );

  //     // إنشاء صفحات لكل عميل (بنفس ترتيب الصفحة الأصلية)
  //     for (int i = 0; i < allClients.length; i++) {
  //       final client = allClients[i];
  //       final clientData = client.data() as Map<String, dynamic>;

  //       // صفحة بيانات العميل - نفس تصميم الصفحة الأصلية
  //       pdf.addPage(
  //         pw.Page(
  //           pageFormat: PdfPageFormat.a4,
  //           theme: pw.ThemeData.withFont(base: _arabicFont!),
  //           build:
  //               (context) => pw.Directionality(
  //                 textDirection: pw.TextDirection.rtl,
  //                 child: pw.Column(
  //                   children: [
  //                     _buildClientHeader(clientData),
  //                     _buildClientDetailsTableActiveClients(clientData),
  //                   ],
  //                 ),
  //               ),
  //         ),
  //       );

  //       // صفحات جدول السداد (إذا وجد) - نفس طريقة الأصلية
  //       final paymentsSnapshot =
  //           await FirebaseFirestore.instance
  //               .collection('added_clients')
  //               .doc(client.id)
  //               .collection('payments')
  //               .orderBy('serial')
  //               .get();

  //       if (paymentsSnapshot.docs.isNotEmpty) {
  //         pdf.addPage(
  //           pw.Page(
  //             pageFormat: PdfPageFormat.a4,
  //             theme: pw.ThemeData.withFont(base: _arabicFont!),
  //             build:
  //                 (context) => pw.Directionality(
  //                   textDirection: pw.TextDirection.rtl,
  //                   child: _buildPaymentsTable(paymentsSnapshot.docs),
  //                 ),
  //           ),
  //         );
  //       }
  //     }

  //     return pdf.save();
  //   } catch (e) {
  //     debugPrint('Error generating active clients PDF: $e');
  //     return null;
  //   }
  // }

  // pw.Widget _buildFirstPageHeaderActiveClients(int clientsCount) {
  //   return pw.Directionality(
  //     textDirection: pw.TextDirection.rtl,
  //     child: pw.Column(
  //       children: [
  //         pw.Text(
  //           'قائمة العملاء الجاريين',
  //           style: pw.TextStyle(
  //             fontSize: 24,
  //             fontWeight: pw.FontWeight.bold,
  //             font: _arabicFont,
  //           ),
  //           textAlign: pw.TextAlign.center,
  //         ),
  //         pw.SizedBox(height: 10),
  //         pw.Text(
  //           textAlign: pw.TextAlign.center,
  //           'عدد العملاء: $clientsCount',
  //           style: pw.TextStyle(fontSize: 18, font: _arabicFont),
  //         ),
  //         pw.SizedBox(height: 20),
  //       ],
  //     ),
  //   );
  // }

  // pw.Widget _buildClientsTableActiveClients(
  //   List<QueryDocumentSnapshot> clients,
  // ) {
  //   return pw.Directionality(
  //     textDirection: pw.TextDirection.rtl,
  //     child: pw.Table(
  //       border: pw.TableBorder.all(),
  //       columnWidths: {
  //         0: pw.FlexColumnWidth(0.5),
  //         1: pw.FlexColumnWidth(1.5),
  //         2: pw.FlexColumnWidth(1.2),
  //         3: pw.FlexColumnWidth(1.2),
  //         4: pw.FlexColumnWidth(1.5),
  //         5: pw.FlexColumnWidth(1.2),
  //         6: pw.FlexColumnWidth(1.2),
  //         7: pw.FlexColumnWidth(1.2),
  //         8: pw.FlexColumnWidth(1.2),
  //         9: pw.FlexColumnWidth(2.0),
  //       },
  //       children: [
  //         pw.TableRow(
  //           decoration: pw.BoxDecoration(color: PdfColors.blue700),
  //           children: [
  //             _buildPdfHeaderCell('م'),
  //             _buildPdfHeaderCell('اسم العميل'),
  //             _buildPdfHeaderCell('اسم العقار'),
  //             _buildPdfHeaderCell('قيمة الإيجار'),
  //             _buildPdfHeaderCell('نوع العقد'),
  //             _buildPdfHeaderCell('إجمالي المدفوع'),
  //             _buildPdfHeaderCell('إجمالي المتبقي'),
  //             _buildPdfHeaderCell('تاريخ انتهاء العقد'),
  //             _buildPdfHeaderCell('حذف'),
  //           ],
  //         ),
  //         ...clients.asMap().entries.map((entry) {
  //           final index = entry.key;
  //           final client = entry.value;
  //           final clientData = client.data() as Map<String, dynamic>;

  //           return pw.TableRow(
  //             children: [
  //               _buildPdfDataCell('${index + 1}'),
  //               _buildPdfDataCell(clientData['tenantName'] ?? 'غير معروف'),
  //               _buildPdfDataCell(clientData['propertyName'] ?? 'غير معروف'),
  //               _buildPdfDataCell('${clientData['periodicPayment'] ?? 0} ر.س'),
  //               _buildPdfDataCell(clientData['contractType'] ?? 'غير محدد'),
  //               _buildPdfDataCell('${clientData['totalPaid'] ?? 0} ر.س'),
  //               _buildPdfDataCell('${clientData['totalRemaining'] ?? 0} ر.س'),
  //               _buildPdfDataCell(clientData['leaseEnd'] ?? 'غير محدد'),
  //               _buildPdfDataCell(''),
  //             ],
  //           );
  //         }).toList(),
  //       ],
  //     ),
  //   );
  // }

  // pw.Widget _buildClientDetailsTableActiveClients(
  //   Map<String, dynamic> clientData,
  // ) {
  //   return pw.Directionality(
  //     textDirection: pw.TextDirection.rtl,
  //     child: pw.Table(
  //       border: pw.TableBorder.all(),
  //       columnWidths: {
  //         0: pw.FlexColumnWidth(1.5),
  //         1: pw.FlexColumnWidth(2),
  //         2: pw.FlexColumnWidth(1.5),
  //         3: pw.FlexColumnWidth(2),
  //       },
  //       children: [
  //         // الصف الأول
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['tenantName'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('اسم المستأجر'),
  //             _buildPdfDataCell(clientData['idNumber'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('رقم الهوية'),
  //           ],
  //         ),

  //         // الصف الثاني
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['propertyName'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('اسم العقار'),
  //             _buildPdfDataCell(clientData['phone'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('رقم الجوال'),
  //           ],
  //         ),

  //         // الصف الثالث
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['contractDate'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('تاريخ العقد'),
  //             _buildPdfDataCell(clientData['apartmentNumber'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('رقم الشقة'),
  //           ],
  //         ),

  //         // الصف الرابع
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['leaseEnd'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('نهاية الإيجار'),
  //             _buildPdfDataCell(clientData['leaseStart'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('بداية الإيجار'),
  //           ],
  //         ),

  //         // الصف الخامس
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['contractType'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('نوع العقد'),
  //             _buildPdfDataCell(clientData['contractPlace'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('مكان العقد'),
  //           ],
  //         ),

  //         // الصف السادس
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell('${clientData['depositAmount'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('مبلغ الضمان'),
  //             _buildPdfDataCell(clientData['paymentMethod'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('طريقة الدفع'),
  //           ],
  //         ),

  //         // الصف السابع
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell('${clientData['periodicPayment'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('الدفعة الدورية'),
  //             _buildPdfDataCell('${clientData['annualRent'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('القيمة السنوية'),
  //           ],
  //         ),

  //         // الصف الثامن
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell('${clientData['totalPaid'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('إجمالي المدفوع'),
  //             _buildPdfDataCell('${clientData['fixedCharges'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('مستحقات ثابتة'),
  //           ],
  //         ),

  //         // الصف التاسع
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['dueDate'] ?? 'غير محدد'),
  //             _buildPdfHeaderCell('تاريخ الاستحقاق'),
  //             _buildPdfDataCell('${clientData['totalRemaining'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('إجمالي المتبقي'),
  //           ],
  //         ),

  //         // الصف العاشر
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell('${clientData['additionalAmounts'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('مبالغ إضافية'),
  //             _buildPdfDataCell('${clientData['fixedAmounts'] ?? 0} ر.س'),
  //             _buildPdfHeaderCell('مبالغ ثابتة'),
  //           ],
  //         ),

  //         // الصف الحادي عشر
  //         pw.TableRow(
  //           children: [
  //             _buildPdfDataCell(clientData['contractNumber'] ?? 'غير معروف'),
  //             _buildPdfHeaderCell('رقم سجل العقد'),
  //             pw.Container(),
  //             pw.Container(),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // // ============ Expired Clients PDF (نسخة طبق الأصل من ExClientslist) ============
  // // ============ Expired Clients PDF (نسخة طبق الأصل من ExClientslist) ============
  // Future<Uint8List?> _generateExpiredClientsPdf() async {
  //   try {
  //     final clientsSnapshot =
  //         await FirebaseFirestore.instance
  //             .collection('ex-clients')
  //             .orderBy('timestamp', descending: false)
  //             .get();

  //     final allClients = clientsSnapshot.docs;

  //     if (allClients.isEmpty) {
  //       return null;
  //     }

  //     if (_arabicFont == null) {
  //       throw Exception('الخط العربي غير محمل');
  //     }

  //     final pdf = pw.Document();

  //     // الصفحة الأولى (بنفس طريقة ExClientslist)
  //     pdf.addPage(
  //       pw.MultiPage(
  //         pageFormat: PdfPageFormat.a4,
  //         theme: pw.ThemeData.withFont(base: _arabicFont!),
  //         build:
  //             (context) => [
  //               _buildFirstPageHeaderExpiredClients(allClients.length),
  //               _buildClientsTableExpiredClients(allClients),
  //             ],
  //       ),
  //     );

  //     // إنشاء صفحات لكل عميل (بنفس ترتيب الصفحة الأصلية)
  //     for (int i = 0; i < allClients.length; i++) {
  //       final client = allClients[i];
  //       final clientData = client.data() as Map<String, dynamic>;

  //       // صفحة بيانات العميل - نفس تصميم الصفحة الأصلية
  //       pdf.addPage(
  //         pw.Page(
  //           pageFormat: PdfPageFormat.a4,
  //           theme: pw.ThemeData.withFont(base: _arabicFont!),
  //           build:
  //               (context) => pw.Directionality(
  //                 textDirection: pw.TextDirection.rtl,
  //                 child: pw.Column(
  //                   children: [
  //                     _buildClientHeader(clientData),
  //                     _buildClientDetailsTableExpiredClients(clientData),
  //                   ],
  //                 ),
  //               ),
  //         ),
  //       );

  //       // صفحات جدول السداد (إذا وجد) - نفس طريقة الأصلية
  //       final paymentsSnapshot =
  //           await FirebaseFirestore.instance
  //               .collection('ex-clients')
  //               .doc(client.id)
  //               .collection('payments')
  //               .orderBy('serial')
  //               .get();

  //       if (paymentsSnapshot.docs.isNotEmpty) {
  //         pdf.addPage(
  //           pw.Page(
  //             pageFormat: PdfPageFormat.a4,
  //             theme: pw.ThemeData.withFont(base: _arabicFont!),
  //             build:
  //                 (context) => pw.Directionality(
  //                   textDirection: pw.TextDirection.rtl,
  //                   child: _buildPaymentsTable(paymentsSnapshot.docs),
  //                 ),
  //           ),
  //         );
  //       }
  //     }

  //     return pdf.save();
  //   } catch (e) {
  //     debugPrint('Error generating expired clients PDF: $e');
  //     return null;
  //   }
  // }

  // pw.Widget _buildFirstPageHeaderExpiredClients(int clientsCount) {
  //   return pw.Directionality(
  //     textDirection: pw.TextDirection.rtl,
  //     child: pw.Column(
  //       children: [
  //         pw.Text(
  //           'قائمة العملاء المنتهيين',
  //           style: pw.TextStyle(
  //             fontSize: 24,
  //             fontWeight: pw.FontWeight.bold,
  //             font: _arabicFont,
  //           ),
  //           textAlign: pw.TextAlign.center,
  //         ),
  //         pw.SizedBox(height: 10),
  //         pw.Text(
  //           textAlign: pw.TextAlign.center,
  //           'عدد العملاء: $clientsCount',
  //           style: pw.TextStyle(fontSize: 18, font: _arabicFont),
  //         ),
  //         pw.SizedBox(height: 20),
  //       ],
  //     ),
  //   );
  // }

  // pw.Widget _buildClientsTableExpiredClients(
  //   List<QueryDocumentSnapshot> clients,
  // ) {
  //   return pw.Directionality(
  //     textDirection: pw.TextDirection.rtl,
  //     child: pw.Table(
  //       border: pw.TableBorder.all(),
  //       columnWidths: {
  //         0: pw.FlexColumnWidth(0.5),
  //         1: pw.FlexColumnWidth(1.5),
  //         2: pw.FlexColumnWidth(1.2),
  //         3: pw.FlexColumnWidth(1.2),
  //         4: pw.FlexColumnWidth(1.5),
  //         5: pw.FlexColumnWidth(1.2),
  //         6: pw.FlexColumnWidth(1.2),
  //         7: pw.FlexColumnWidth(1.2),
  //         8: pw.FlexColumnWidth(1.2),
  //         9: pw.FlexColumnWidth(2.0),
  //       },
  //       children: [
  //         pw.TableRow(
  //           decoration: pw.BoxDecoration(color: PdfColors.blue700),
  //           children: [
  //             _buildPdfHeaderCell('م'),
  //             _buildPdfHeaderCell('اسم العميل'),
  //             _buildPdfHeaderCell('اسم العقار'),
  //             _buildPdfHeaderCell('قيمة الإيجار'),
  //             _buildPdfHeaderCell('نوع العقد'),
  //             _buildPdfHeaderCell('إجمالي المدفوع'),
  //             _buildPdfHeaderCell('إجمالي المتبقي'),
  //             _buildPdfHeaderCell('تاريخ انتهاء العقد'),
  //             _buildPdfHeaderCell('حذف'),
  //           ],
  //         ),
  //         ...clients.asMap().entries.map((entry) {
  //           final index = entry.key;
  //           final client = entry.value;
  //           final clientData = client.data() as Map<String, dynamic>;

  //           return pw.TableRow(
  //             children: [
  //               _buildPdfDataCell('${index + 1}'),
  //               _buildPdfDataCell(clientData['tenantName'] ?? 'غير معروف'),
  //               _buildPdfDataCell(clientData['propertyName'] ?? 'غير معروف'),
  //               _buildPdfDataCell('${clientData['periodicPayment'] ?? 0} ر.س'),
  //               _buildPdfDataCell(clientData['contractType'] ?? 'غير محدد'),
  //               _buildPdfDataCell('${clientData['totalPaid'] ?? 0} ر.س'),
  //               _buildPdfDataCell('${clientData['totalRemaining'] ?? 0} ر.س'),
  //               _buildPdfDataCell(clientData['leaseEnd'] ?? 'غير محدد'),
  //               _buildPdfDataCell(''),
  //             ],
  //           );
  //         }).toList(),
  //       ],
  //     ),
  //   );
  // }

  // pw.Widget _buildClientDetailsTableExpiredClients(
  //   Map<String, dynamic> clientData,
  // ) {
  //   // نفس جدول العملاء الجاريين تماماً
  //   return _buildClientDetailsTableActiveClients(clientData);
  // }

  // ============ Expenses PDF (نسخة طبق الأصل من ExpensesPage) ============
  Future<Uint8List?> _generateExpensesPdf() async {
    try {
      if (_arabicFont == null) {
        throw Exception('الخط العربي غير محمل');
      }

      // جلب البيانات بنفس طريقة ExpensesPage
      final propertiesSnapshot =
          await FirebaseFirestore.instance.collection('added_homes').get();

      if (propertiesSnapshot.docs.isEmpty) {
        return null;
      }

      final List<Map<String, dynamic>> expensesList = [];

      for (final propertyDoc in propertiesSnapshot.docs) {
        try {
          final propertyName = propertyDoc['name'] as String;

          final expensesSnapshot =
              await FirebaseFirestore.instance
                  .collection('expenses')
                  .where('property', isEqualTo: propertyName)
                  .orderBy('timestamp', descending: true)
                  .get();

          if (expensesSnapshot.docs.isEmpty) continue;

          double totalExpenses = 0;
          for (final expenseDoc in expensesSnapshot.docs) {
            totalExpenses += (expenseDoc['amount'] as num).toDouble();
          }

          final latestExpense = expensesSnapshot.docs.first;
          final latestDate = (latestExpense['date'] as Timestamp).toDate();
          final formattedDate =
              '${latestDate.day}/${latestDate.month}/${latestDate.year}';

          expensesList.add({
            'name': propertyName,
            'totalExpenses': totalExpenses,
            'lastExpense': latestExpense['description'] as String,
            'lastDate': formattedDate,
          });
        } catch (e) {
          debugPrint('Error processing property expenses: $e');
        }
      }

      if (expensesList.isEmpty) {
        return null;
      }

      // حساب المجموع الكلي
      final totalSum = expensesList.fold<double>(
        0,
        (sum, item) => sum + (item['totalExpenses'] as double),
      );

      final pdf = pdfLib.Document();

      // الصفحة الأولى
      pdf.addPage(
        pdfLib.MultiPage(
          pageFormat: pdfLib.PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => [
                pdfLib.Center(
                  child: _buildFirstPageHeaderExpenses(
                    totalSum,
                    expensesList.length,
                  ),
                ),
                pdfLib.Center(
                  child: _buildPropertiesTableExpenses(expensesList),
                ),
              ],
        ),
      );

      // صفحات تفاصيل كل عقار
      for (final property in expensesList) {
        try {
          final expensesSnapshot =
              await FirebaseFirestore.instance
                  .collection('expenses')
                  .where('property', isEqualTo: property['name'])
                  .orderBy('timestamp', descending: false)
                  .get();

          if (expensesSnapshot.docs.isEmpty) continue;

          // تقسيم المصروفات إلى مجموعات من 20 لكل صفحة
          final chunks = _chunkListExpenses(expensesSnapshot.docs, 20);

          for (final chunk in chunks) {
            pdf.addPage(
              pdfLib.MultiPage(
                pageFormat: pdfLib.PdfPageFormat.a4,
                theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
                build:
                    (context) => [
                      // الـ Directionality لازم يكون داخل الـ Widget نفسه
                      pdfLib.Directionality(
                        textDirection: pdfLib.TextDirection.rtl,
                        child: pdfLib.Column(
                          children: [
                            _buildPropertyHeaderExpenses(
                              property['name'] as String,
                            ),
                            _buildExpensesTableExpenses(chunk),
                          ],
                        ),
                      ),
                    ],
              ),
            );
          }
        } catch (e) {
          debugPrint(
            'Error loading expenses for property ${property['name']}: $e',
          );
        }
      }

      return pdf.save();
    } catch (e) {
      debugPrint('Error generating expenses PDF: $e');
      return null;
    }
  }

  List<List<T>> _chunkListExpenses<T>(List<T> list, int chunkSize) {
    List<List<T>> chunks = [];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(
        list.sublist(
          i,
          i + chunkSize > list.length ? list.length : i + chunkSize,
        ),
      );
    }
    return chunks;
  }

  pdfLib.Widget _buildFirstPageHeaderExpenses(double totalSum, int count) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'تقرير المصروفات',
            style: pdfLib.TextStyle(
              fontSize: 24,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
            textAlign: pdfLib.TextAlign.center,
          ),
          pdfLib.SizedBox(height: 10),
          pdfLib.Text(
            'المجموع الكلي: ${_numberFormat.format(totalSum)}',
            style: pdfLib.TextStyle(
              fontSize: 18,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
            textAlign: pdfLib.TextAlign.center,
          ),
          pdfLib.SizedBox(height: 20),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPropertiesTableExpenses(
    List<Map<String, dynamic>> properties,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(0.5),
          1: pdfLib.FlexColumnWidth(2),
          2: pdfLib.FlexColumnWidth(1.5),
          3: pdfLib.FlexColumnWidth(1.5),
          4: pdfLib.FlexColumnWidth(1.5),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('م'),
              _buildPdfHeaderCell('اسم العقار'),
              _buildPdfHeaderCell('آخر مصروف'),
              _buildPdfHeaderCell('تاريخ آخر مصروف'),
              _buildPdfHeaderCell('إجمالي المصروفات'),
            ],
          ),
          ...properties.asMap().entries.map((entry) {
            final index = entry.key;
            final property = entry.value;

            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell('${index + 1}'),
                _buildPdfDataCell(property['name'] as String),
                _buildPdfDataCell(property['lastExpense'] as String),
                _buildPdfDataCell(property['lastDate'] as String),
                _buildPdfDataCell(
                  _numberFormat.format(property['totalExpenses'] as double),
                  color: pdfLib.PdfColors.red,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pdfLib.Widget _buildPropertyHeaderExpenses(String propertyName) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'تفاصيل مصروفات : $propertyName',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
        ],
      ),
    );
  }

  pdfLib.Widget _buildExpensesTableExpenses(
    List<QueryDocumentSnapshot> expenses,
  ) {
    return pdfLib.Table(
      border: pdfLib.TableBorder.all(),
      columnWidths: {
        0: pdfLib.FlexColumnWidth(0.5),
        1: pdfLib.FlexColumnWidth(1.5),
        2: pdfLib.FlexColumnWidth(2),
        3: pdfLib.FlexColumnWidth(1.5),
        4: pdfLib.FlexColumnWidth(2),
      },
      children: [
        pdfLib.TableRow(
          decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.grey300),
          children: [
            _buildPdfHeaderCell('م'),
            _buildPdfHeaderCell('المبلغ'),
            _buildPdfHeaderCell('البيان'),
            _buildPdfHeaderCell('التاريخ'),
            _buildPdfHeaderCell('الملاحظات'),
          ],
        ),
        ...expenses.map((expense) {
          final data = expense.data() as Map<String, dynamic>;
          final date = (data['date'] as Timestamp).toDate();
          final formattedDate = '${date.day}/${date.month}/${date.year}';

          return pdfLib.TableRow(
            children: [
              _buildPdfDataCell('${expenses.indexOf(expense) + 1}'),
              _buildPdfDataCell(
                _numberFormat.format((data['amount'] as num).toDouble()),
                color: pdfLib.PdfColors.red,
              ),
              _buildPdfDataCell(data['description'] as String),
              _buildPdfDataCell(formattedDate),
              _buildPdfDataCell(data['notes']?.toString() ?? '-'),
            ],
          );
        }).toList(),
      ],
    );
  }

  // ============ Unsold Lands PDF (نسخة طبق الأصل من UnsoldLandsPage) ============
  Future<Uint8List?> _generateUnsoldLandsPdf() async {
    try {
      if (_arabicFont == null) {
        throw Exception('الخط العربي غير محمل');
      }

      final snapshot =
          await FirebaseFirestore.instance
              .collection('lands')
              .where('salePrice', isEqualTo: 0)
              .orderBy('purchaseDate', descending: false)
              .get();

      if (snapshot.docs.isEmpty) return null;

      final List<Map<String, dynamic>> lands = [];

      for (var doc in snapshot.docs) {
        try {
          final purchasePrice = (doc['purchasePrice'] as num).toDouble();
          final expenses = (doc['expenses'] as num).toDouble();
          final total = purchasePrice + expenses;

          lands.add({
            'purchasePrice': purchasePrice,
            'location': doc['location'],
            'expenses': expenses,
            'purchaseDate': _formatDate(doc['purchaseDate']),
            'total': total,
          });
        } catch (e) {
          debugPrint('Error processing land data: $e');
        }
      }

      if (lands.isEmpty) return null;

      // حساب الإجماليات
      double totalPurchasePrice = lands.fold(
        0.0,
        (sum, land) => sum + land['purchasePrice'],
      );
      double totalExpenses = lands.fold(
        0.0,
        (sum, land) => sum + land['expenses'],
      );
      double totalNet = lands.fold(0.0, (sum, land) => sum + land['total']);

      final pdf = pdfLib.Document();

      // صفحة العنوان
      pdf.addPage(
        pdfLib.Page(
          pageFormat: pdfLib.PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => pdfLib.Directionality(
                textDirection: pdfLib.TextDirection.rtl,
                child: pdfLib.Center(
                  child: pdfLib.Column(
                    mainAxisAlignment: pdfLib.MainAxisAlignment.center,
                    crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
                    children: [
                      pdfLib.Text(
                        'تقرير و العقارات الغير مباعة',
                        style: pdfLib.TextStyle(
                          fontSize: 24,
                          fontWeight: pdfLib.FontWeight.bold,
                          font: _arabicFont,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      );

      // تقسيم الأراضي إلى مجموعات من 20 لكل صفحة
      final chunks = _chunkListLands(lands, 20);

      for (final chunk in chunks) {
        pdf.addPage(
          pdfLib.Page(
            pageFormat: pdfLib.PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Column(
                    children: [
                      // إجماليات في كل صفحة
                      _buildLandsSummaryTableUnsold(
                        totalPurchasePrice,
                        totalExpenses,
                        totalNet,
                      ),
                      pdfLib.SizedBox(height: 20),
                      _buildLandsTableUnsold(chunk),
                    ],
                  ),
                ),
          ),
        );
      }

      return pdf.save();
    } catch (e) {
      debugPrint('Error generating unsold lands PDF: $e');
      return null;
    }
  }

  List<List<Map<String, dynamic>>> _chunkListLands(
    List<Map<String, dynamic>> list,
    int chunkSize,
  ) {
    List<List<Map<String, dynamic>>> chunks = [];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(
        list.sublist(
          i,
          i + chunkSize > list.length ? list.length : i + chunkSize,
        ),
      );
    }
    return chunks;
  }

  pdfLib.Widget _buildLandsSummaryTableUnsold(
    double purchasePrice,
    double expenses,
    double net,
  ) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          _buildSummaryRowUnsold('إجمالي المدفوع', purchasePrice),
          pdfLib.SizedBox(height: 5),
          _buildSummaryRowUnsold('إجمالي المصروفات', expenses),
          pdfLib.SizedBox(height: 5),
          _buildSummaryRowUnsold('الصافي', net, isTotal: true),
        ],
      ),
    );
  }

  pdfLib.Widget _buildSummaryRowUnsold(
    String label,
    double value, {
    bool isTotal = false,
  }) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.symmetric(vertical: 5),
      child: pdfLib.Row(
        mainAxisAlignment: pdfLib.MainAxisAlignment.spaceBetween,
        children: [
          pdfLib.Text(
            label,
            style: pdfLib.TextStyle(
              fontSize: 14,
              fontWeight:
                  isTotal ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
              font: _arabicFont,
            ),
          ),
          pdfLib.Text(
            '${_numberFormat.format(value)} ر.س',
            style: pdfLib.TextStyle(
              fontSize: 14,
              fontWeight:
                  isTotal ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
              color: isTotal ? pdfLib.PdfColors.blue : pdfLib.PdfColors.black,
              font: _arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  pdfLib.Widget _buildLandsTableUnsold(List<Map<String, dynamic>> lands) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(2),
          2: pdfLib.FlexColumnWidth(1),
          3: pdfLib.FlexColumnWidth(1),
          4: pdfLib.FlexColumnWidth(1),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('السعر'),
              _buildPdfHeaderCell('موقع الأرض'),
              _buildPdfHeaderCell('المصروفات'),
              _buildPdfHeaderCell('الصافي'),
              _buildPdfHeaderCell('تاريخ الشراء'),
            ],
          ),
          ...lands.map((land) {
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  '${_numberFormat.format(land['purchasePrice'])} ر.س',
                ),
                _buildPdfDataCell(land['location']),
                _buildPdfDataCell(
                  '${_numberFormat.format(land['expenses'])} ر.س',
                ),
                _buildPdfDataCell('${_numberFormat.format(land['total'])} ر.س'),
                _buildPdfDataCell(land['purchaseDate']),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  // ============ Sold Lands PDF (نسخة طبق الأصل من SoldLandsPage) ============
  Future<Uint8List?> _generateSoldLandsPdf() async {
    try {
      if (_arabicFont == null) {
        throw Exception('الخط العربي غير محمل');
      }

      final snapshot =
          await FirebaseFirestore.instance
              .collection('s_lands')
              .orderBy('purchaseDate', descending: false)
              .get();

      if (snapshot.docs.isEmpty) return null;

      final List<Map<String, dynamic>> lands = [];
      double totalProfit = 0.0;

      for (var doc in snapshot.docs) {
        try {
          final purchasePrice = (doc['purchasePrice'] as num).toDouble();
          final expenses = (doc['expenses'] as num).toDouble();
          final salePrice = (doc['salePrice'] as num).toDouble();

          final total = purchasePrice + expenses;
          final netProfit = salePrice > 0 ? salePrice - total : 0;

          lands.add({
            'purchasePrice': purchasePrice,
            'location': doc['location'],
            'expenses': expenses,
            'purchaseDate': _formatDate(doc['purchaseDate']),
            'salePrice': salePrice,
            'saleDate': _formatDate(doc['saleDate']),
            'total': total,
            'netProfit': netProfit,
          });

          totalProfit += netProfit;
        } catch (e) {
          debugPrint('Error processing sold land data: $e');
        }
      }

      if (lands.isEmpty) return null;

      final pdf = pdfLib.Document();

      // الصفحة الأولى
      pdf.addPage(
        pdfLib.Page(
          pageFormat: pdfLib.PdfPageFormat.a4,
          theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => pdfLib.Directionality(
                textDirection: pdfLib.TextDirection.rtl,
                child: pdfLib.Center(
                  child: pdfLib.Column(
                    mainAxisAlignment: pdfLib.MainAxisAlignment.center,
                    crossAxisAlignment: pdfLib.CrossAxisAlignment.center,
                    children: [
                      pdfLib.Text(
                        'تقرير و العقارات المباعة',
                        style: pdfLib.TextStyle(
                          fontSize: 24,
                          fontWeight: pdfLib.FontWeight.bold,
                          font: _arabicFont,
                        ),
                      ),
                      pdfLib.SizedBox(height: 20),
                      pdfLib.Text(
                        'إجمالي الربح: ${_numberFormat.format(totalProfit)}',
                        style: pdfLib.TextStyle(
                          fontSize: 18,
                          font: _arabicFont,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      );

      // تقسيم الأراضي إلى مجموعات من 20 لكل صفحة
      final chunks = _chunkListLands(lands, 20);

      for (final chunk in chunks) {
        pdf.addPage(
          pdfLib.Page(
            pageFormat: pdfLib.PdfPageFormat.a4,
            theme: pdfLib.ThemeData.withFont(base: _arabicFont!),
            build:
                (context) => pdfLib.Directionality(
                  textDirection: pdfLib.TextDirection.rtl,
                  child: pdfLib.Column(children: [_buildSoldLandsTable(chunk)]),
                ),
          ),
        );
      }

      return pdf.save();
    } catch (e) {
      debugPrint('Error generating sold lands PDF: $e');
      return null;
    }
  }

  pdfLib.Widget _buildSoldLandsTable(List<Map<String, dynamic>> lands) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Table(
        border: pdfLib.TableBorder.all(),
        columnWidths: {
          0: pdfLib.FlexColumnWidth(1),
          1: pdfLib.FlexColumnWidth(2),
          2: pdfLib.FlexColumnWidth(1),
          3: pdfLib.FlexColumnWidth(1),
          4: pdfLib.FlexColumnWidth(1),
          5: pdfLib.FlexColumnWidth(1),
          6: pdfLib.FlexColumnWidth(1),
          7: pdfLib.FlexColumnWidth(1),
        },
        children: [
          pdfLib.TableRow(
            decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('السعر'),
              _buildPdfHeaderCell('موقع الأرض'),
              _buildPdfHeaderCell('المصروفات'),
              _buildPdfHeaderCell('الصافي'),
              _buildPdfHeaderCell('تاريخ الشراء'),
              _buildPdfHeaderCell('البيع'),
              _buildPdfHeaderCell('تاريخ البيع'),
              _buildPdfHeaderCell('صافى الربح'),
            ],
          ),
          ...lands.map((land) {
            return pdfLib.TableRow(
              children: [
                _buildPdfDataCell(
                  '${_numberFormat.format(land['purchasePrice'])} ر.س',
                ),
                _buildPdfDataCell(land['location']),
                _buildPdfDataCell(
                  '${_numberFormat.format(land['expenses'])} ر.س',
                ),
                _buildPdfDataCell('${_numberFormat.format(land['total'])} ر.س'),
                _buildPdfDataCell(land['purchaseDate']),
                _buildPdfDataCell(
                  land['salePrice'] > 0
                      ? '${_numberFormat.format(land['salePrice'])} ر.س'
                      : '-',
                ),
                _buildPdfDataCell(land['saleDate']),
                _buildPdfDataCell(
                  '${_numberFormat.format(land['netProfit'])} ر.س',
                  color:
                      land['netProfit'] > 0
                          ? pdfLib.PdfColors.green
                          : pdfLib.PdfColors.red,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  // ============ Properties Summary PDF (نسخة طبق الأصل من SummaryPage) ============
  // ============ Properties Summary PDF (نسخة طبق الأصل من SummaryPage) ============
  Future<Uint8List?> _generatePropertiesSummaryPdf() async {
    try {
      if (_arabicFont == null) {
        throw Exception('الخط العربي غير محمل');
      }

      final propertiesSnapshot =
          await FirebaseFirestore.instance
              .collection('added_homes')
              .orderBy('timestamp', descending: false)
              .get();

      if (propertiesSnapshot.docs.isEmpty) return null;

      final List<Map<String, dynamic>> properties = [];
      final Map<String, dynamic> totals = {
        'paid': 0.0,
        'remaining': 0.0,
        'fixed': 0.0,
        'additional': 0.0,
        'total': 0.0,
        'expenses': 0.0,
        'net': 0.0,
      };

      for (var propertyDoc in propertiesSnapshot.docs) {
        try {
          final propertyName = propertyDoc['name'] as String;

          final clientsQuery =
              await FirebaseFirestore.instance
                  .collection('added_clients')
                  .where('propertyName', isEqualTo: propertyName)
                  .get();

          final exClientsQuery =
              await FirebaseFirestore.instance
                  .collection('ex-clients')
                  .where('propertyName', isEqualTo: propertyName)
                  .get();

          double paid = 0.0;
          double remaining = 0.0;
          double fixed = 0.0;
          double additional = 0.0;

          for (var client in clientsQuery.docs) {
            paid += _parseNumber(client.data()['totalPaid']);
            remaining += _parseNumber(client.data()['totalRemaining']);
            fixed += _parseNumber(client.data()['totalFixed'] ?? 0.0);
            additional += _parseNumber(client.data()['totalAdditional'] ?? 0.0);
          }

          for (var exClient in exClientsQuery.docs) {
            paid += _parseNumber(exClient.data()['totalPaid']);
            remaining += _parseNumber(exClient.data()['totalRemaining']);
            fixed += _parseNumber(exClient.data()['totalFixed'] ?? 0.0);
            additional += _parseNumber(
              exClient.data()['totalAdditional'] ?? 0.0,
            );
          }

          double expenses = 0.0;
          final expensesQuery =
              await FirebaseFirestore.instance
                  .collection('expenses')
                  .where('property', isEqualTo: propertyName)
                  .get();

          for (var expense in expensesQuery.docs) {
            expenses += _parseNumber(expense.data()['amount']);
          }

          double total = paid + fixed + additional;
          double net = total - expenses;

          properties.add({
            'name': propertyName,
            'paid': paid,
            'remaining': remaining,
            'fixed': fixed,
            'additional': additional,
            'total': total,
            'expenses': expenses,
            'net': net,
          });

          totals['paid'] += paid;
          totals['remaining'] += remaining;
          totals['fixed'] += fixed;
          totals['additional'] += additional;
          totals['total'] += total;
          totals['expenses'] += expenses;
          totals['net'] += net;
        } catch (e) {
          debugPrint('Error processing property ${propertyDoc.id}: $e');
        }
      }

      if (properties.isEmpty) return null;

      final pdf = pw.Document();

      // صفحة العنوان (بنفس طريقة SummaryPage)
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'ملخص العقارات',
                      style: pw.TextStyle(
                        font: _arabicFont,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800,
                      ),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'تاريخ التقرير: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
                      style: pw.TextStyle(font: _arabicFont, fontSize: 14),
                    ),
                    pw.SizedBox(height: 30),
                    pw.Text(
                      'إجمالي العقارات: ${properties.length}',
                      style: pw.TextStyle(font: _arabicFont, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

      // صفحة تفاصيل العقارات (بنفس التصميم)
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: _arabicFont!),
          build:
              (context) => [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'تفاصيل العقارات',
                        style: pw.TextStyle(
                          font: _arabicFont,
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pw.SizedBox(height: 20),
                    ],
                  ),
                ),
                // جداول كل عقار على حدة (بنفس تصميم SummaryPage)
                ...properties
                    .map((property) => _buildPropertyTableSummary(property))
                    .toList(),
              ],
        ),
      );

      // صفحة الإجماليات (بنفس التصميم)
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                children: [
                  pw.Text(
                    'إجماليات العقارات',
                    style: pw.TextStyle(
                      font: _arabicFont,
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  _buildTotalsTableSummary(totals),
                  pw.SizedBox(height: 30),
                  pw.Text(
                    'ملاحظات:',
                    style: pw.TextStyle(
                      font: _arabicFont,
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'هذا التقرير تم إنشاؤه تلقائياً من نظام TIBR | تِبْر للعقارات',
                    style: pw.TextStyle(font: _arabicFont, fontSize: 12),
                  ),
                ],
              ),
            );
          },
        ),
      );

      return pdf.save();
    } catch (e) {
      debugPrint('Error generating properties summary PDF: $e');
      return null;
    }
  }

  pw.Widget _buildPropertyTableSummary(Map<String, dynamic> property) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 8.0),
            child: pw.Text(
              property['name'] ?? '',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                font: _arabicFont,
              ),
            ),
          ),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            columnWidths: const {
              0: pw.FlexColumnWidth(1.5),
              1: pw.FlexColumnWidth(1),
            },
            children: [
              _buildTableRowSummary('المبالغ المدفوعة', property['paid']),
              _buildTableRowSummary('المبالغ المتبقية', property['remaining']),
              _buildTableRowSummary('المبالغ الثابتة', property['fixed']),
              _buildTableRowSummary('المبالغ الإضافية', property['additional']),
              _buildTableRowSummary(
                'الإجمالي',
                property['total'],
                isTotal: true,
              ),
              _buildTableRowSummary('إجمالي المصروفات', property['expenses']),
              _buildTableRowSummary(
                'إجمالي الصافي',
                property['net'],
                isNet: true,
              ),
            ],
          ),
          pw.SizedBox(height: 20),
        ],
      ),
    );
  }

  pw.TableRow _buildTableRowSummary(
    String label,
    dynamic value, {
    bool isTotal = false,
    bool isNet = false,
  }) {
    final color =
        isNet
            ? (_parseNumber(value) >= 0 ? PdfColors.green : PdfColors.red)
            : PdfColors.black;

    return pw.TableRow(
      decoration: pw.BoxDecoration(
        color: isTotal || isNet ? PdfColors.blue : null,
      ),
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8.0),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 16, font: _arabicFont),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8.0),
          child: pw.Text(
            '${_numberFormat.format(value)} ر.س',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color,
              font: _arabicFont,
            ),
            textAlign: pw.TextAlign.center,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTotalsTableSummary(Map<String, dynamic> totals) {
    return pw.Container(
      color: PdfColors.blue,
      child: pw.Padding(
        padding: const pw.EdgeInsets.all(12.0),
        child: pw.Column(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 8.0),
              child: pw.Text(
                'مجموع العقارات',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  font: _arabicFont,
                ),
              ),
            ),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey),
              columnWidths: const {
                0: pw.FlexColumnWidth(1.5),
                1: pw.FlexColumnWidth(1),
              },
              children: [
                _buildTableRowSummary('المبالغ المدفوعة', totals['paid']),
                _buildTableRowSummary('المبالغ المتبقية', totals['remaining']),
                _buildTableRowSummary('المبالغ الثابتة', totals['fixed']),
                _buildTableRowSummary('المبالغ الإضافية', totals['additional']),
                _buildTableRowSummary(
                  'الإجمالي',
                  totals['total'],
                  isTotal: true,
                ),
                _buildTableRowSummary('إجمالي المصروفات', totals['expenses']),
                _buildTableRowSummary(
                  'إجمالي الصافي',
                  totals['net'],
                  isNet: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============ Helper Functions ============
  String _formatDate(dynamic date) {
    if (date == null) return '-';
    if (date is Timestamp) {
      return DateFormat('dd/MM/yyyy').format(date.toDate());
    } else if (date is DateTime) {
      return DateFormat('dd/MM/yyyy').format(date);
    }
    return date.toString();
  }

  double _parseNumber(dynamic value) {
    if (value == null) return 0.0;
    if (value == '') return 0.0;
    return value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0.0;
  }

  pdfLib.Widget _buildPdfHeaderCell(String text) {
    return pdfLib.Container(
      color: pdfLib.PdfColors.blue50,
      padding: const pdfLib.EdgeInsets.all(8),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          fontWeight: pdfLib.FontWeight.bold,
          font: _arabicFont,
          fontSize: 9,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildPdfDataCell(
    String text, {
    pdfLib.PdfColor? color,
    bool isBold = false,
  }) {
    return pdfLib.Container(
      padding: const pdfLib.EdgeInsets.all(4),
      child: pdfLib.Text(
        text,
        style: pdfLib.TextStyle(
          font: _arabicFont,
          color: color ?? pdfLib.PdfColors.black,
          fontSize: 8,
          fontWeight:
              isBold ? pdfLib.FontWeight.bold : pdfLib.FontWeight.normal,
        ),
        textAlign: pdfLib.TextAlign.center,
      ),
    );
  }

  pdfLib.Widget _buildClientHeader(Map<String, dynamic> clientData) {
    return pdfLib.Directionality(
      textDirection: pdfLib.TextDirection.rtl,
      child: pdfLib.Column(
        children: [
          pdfLib.Text(
            'بيانات العميل: ${clientData['tenantName'] ?? 'غير معروف'}',
            style: pdfLib.TextStyle(
              fontSize: 20,
              fontWeight: pdfLib.FontWeight.bold,
              font: _arabicFont,
            ),
          ),
          pdfLib.SizedBox(height: 10),
        ],
      ),
    );
  }

  // pdfLib.Widget _buildPaymentsTable(List<QueryDocumentSnapshot> payments) {
  //   return pdfLib.Table(
  //     border: pdfLib.TableBorder.all(),
  //     columnWidths: {
  //       0: pdfLib.FlexColumnWidth(0.5),
  //       1: pdfLib.FlexColumnWidth(1.5),
  //       2: pdfLib.FlexColumnWidth(1.2),
  //       3: pdfLib.FlexColumnWidth(1.2),
  //       4: pdfLib.FlexColumnWidth(1.5),
  //       5: pdfLib.FlexColumnWidth(1.2),
  //       6: pdfLib.FlexColumnWidth(1.2),
  //       7: pdfLib.FlexColumnWidth(1.2),
  //       8: pdfLib.FlexColumnWidth(1.2),
  //       9: pdfLib.FlexColumnWidth(2.0),
  //     },
  //     children: [
  //       pdfLib.TableRow(
  //         decoration: pdfLib.BoxDecoration(color: pdfLib.PdfColors.blue700),
  //         children: [
  //           _buildPdfHeaderCell('م'),
  //           _buildPdfHeaderCell('تاريخ الاستحقاق'),
  //           _buildPdfHeaderCell('مبلغ الدفعة'),
  //           _buildPdfHeaderCell('السداد'),
  //           _buildPdfHeaderCell('تاريخ السداد'),
  //           _buildPdfHeaderCell('المدفوع'),
  //           _buildPdfHeaderCell('المتبقي'),
  //           _buildPdfHeaderCell('المبالغ الثابتة'),
  //           _buildPdfHeaderCell('المبالغ الإضافية'),
  //           _buildPdfHeaderCell('الملاحظات'),
  //         ],
  //       ),
  //       ...payments.map((payment) {
  //         final data = payment.data() as Map<String, dynamic>;
  //         final isPaid = data['isPaid'] ?? false;
  //         final paidAmount = data['paidAmount']?.toDouble() ?? 0.0;
  //         final paymentAmount = data['paymentAmount']?.toDouble() ?? 0.0;
  //         final remainingAmount = data['remainingAmount']?.toDouble() ?? 0.0;
  //         final fixedAmount = data['fixedAmount']?.toDouble() ?? 0.0;
  //         final additionalAmount = data['additionalAmount']?.toDouble() ?? 0.0;

  //         return pdfLib.TableRow(
  //           children: [
  //             _buildPdfDataCell('${data['serial'] ?? ''}'),
  //             _buildPdfDataCell(_formatDate(data['dueDate'])),
  //             _buildPdfDataCell(
  //               '${NumberFormat('#,##0.00', 'ar').format(paymentAmount)} ',
  //             ),
  //             _buildPdfDataCell(
  //               '${NumberFormat('#,##0.00', 'ar').format(paidAmount)}',
  //             ),
  //             _buildPdfDataCell(
  //               data['paymentDate'] != null
  //                   ? _formatDate(data['paymentDate'])
  //                   : '-',
  //             ),
  //             _buildPdfDataCell(
  //               '${NumberFormat('#,##0.00', 'ar').format(paidAmount)}',
  //               color: isPaid ? pdfLib.PdfColors.green : pdfLib.PdfColors.black,
  //             ),
  //             _buildPdfDataCell(
  //               '${NumberFormat('#,##0.00', 'ar').format(remainingAmount)}',
  //               color:
  //                   remainingAmount > 0
  //                       ? pdfLib.PdfColors.red
  //                       : pdfLib.PdfColors.green,
  //             ),
  //             _buildPdfDataCell(
  //               '${NumberFormat('#,##0.00', 'ar').format(fixedAmount)} ',
  //             ),
  //             _buildPdfDataCell(
  //               '${NumberFormat('#,##0.00', 'ar').format(additionalAmount)}',
  //             ),
  //             _buildPdfDataCell(data['notes'] ?? '-'),
  //           ],
  //         );
  //       }).toList(),
  //     ],
  //   );
  // }

  // ============ حفظ التقارير ============
  Future<void> _saveAllReports(Map<String, Uint8List?> reportsData) async {
    try {
      final directory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'اختر مجلد لحفظ التقارير',
      );

      if (directory == null) {
        return;
      }

      final timestamp = DateFormat('yyyy_MM_dd_HHmm').format(DateTime.now());

      // استخدام مسار آمن
      final reportsFolderPath =
          '$directory/مجمع تقارير برنامج العقارات$timestamp';
      final reportsFolder = Directory(reportsFolderPath);

      // إنشاء المجلد إذا لم يكن موجوداً
      if (!await reportsFolder.exists()) {
        await reportsFolder.create(recursive: true);
      }

      int savedCount = 0;
      for (final entry in reportsData.entries) {
        if (entry.value != null && entry.value!.isNotEmpty) {
          try {
            final reportInfo = _availableReports.firstWhere(
              (r) => r.id == entry.key,
            );
            final fileName = '${reportInfo.arabicName}_$timestamp.pdf';
            final file = File('${reportsFolder.path}/$fileName');
            await file.writeAsBytes(entry.value!);
            savedCount++;
          } catch (e) {
            debugPrint('Error saving ${entry.key}: $e');
          }
        }
      }

      if (savedCount > 0) {
        _showSuccessDialog(savedCount);
      } else {
        _showErrorDialog('لم يتم حفظ أي تقرير');
      }
    } catch (e) {
      _showErrorDialog('حدث خطأ أثناء حفظ الملفات:\n$e');
    }
  }

  void _showSuccessDialog(int count) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('✅ تم الإنشاء بنجاح'),
            content: Text(
              'تم إنشاء $count تقرير بنجاح وحفظها في المجلد المختار',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حسناً'),
              ),
            ],
          ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('❌ حدث خطأ'),
            content: Text('حدث خطأ أثناء إنشاء التقارير:\n$error'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حسناً'),
              ),
            ],
          ),
    );
  }

  // ============ UI Widgets ============
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('📊 لوحة التقارير المتكاملة'),
      //   centerTitle: true,
      // ),
      body: _buildMainContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            _isGenerating || !_fontLoaded ? null : _generateSelectedReports,
        icon:
            _isGenerating
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : !_fontLoaded
                ? const Icon(Icons.warning, color: Colors.orange)
                : const Icon(Icons.picture_as_pdf),
        label:
            _isGenerating
                ? const Text('جاري الإنشاء...')
                : !_fontLoaded
                ? const Text('جاري تحميل الخط...')
                : Text(
                  'إنشاء التقارير (${_selectedReports.values.where((v) => v).length})',
                ),
        backgroundColor:
            _isGenerating || !_fontLoaded ? Colors.grey : Colors.red,
        tooltip: !_fontLoaded ? 'الخط العربي لم يتم تحميله بعد' : null,
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      children: [
        // Header Card
        _buildHeaderCard(),

        // Progress Indicator
        if (_isGenerating) _buildProgressIndicator(),

        // Reports List
        Expanded(child: _buildReportsList()),
      ],
    );
  }

  Widget _buildHeaderCard() {
    final selectedCount = _selectedReports.values.where((v) => v).length;

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'نظام التقارير المتكامل',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'التقارير المحددة: $selectedCount من ${_availableReports.length}',
              style: TextStyle(
                fontSize: 16,
                color: selectedCount > 0 ? Colors.green : Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'يمكنك إنشاء جميع التقارير مرة واحدة وحفظها في مجلد واحد',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.blueGrey),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _selectAllReports,
                  icon: const Icon(Icons.check_box, size: 18),
                  label: const Text('تحديد الكل'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _deselectAllReports,
                  icon: const Icon(Icons.check_box_outline_blank, size: 18),
                  label: const Text('إلغاء الكل'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue.shade50,
      child: Column(
        children: [
          LinearProgressIndicator(
            value: _currentProgress / _totalReports,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            minHeight: 10,
          ),
          const SizedBox(height: 10),
          Text(
            'جاري إنشاء: $_currentReportName ($_currentProgress من $_totalReports)',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildReportsList() {
    return ListView.builder(
      itemCount: _availableReports.length,
      itemBuilder: (context, index) {
        final report = _availableReports[index];
        return _buildReportItem(report);
      },
    );
  }

  Widget _buildReportItem(ReportInfo report) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: CheckboxListTile(
        title: Text(
          report.arabicName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        value: _selectedReports[report.id] ?? false,
        onChanged: (value) {
          setState(() {
            _selectedReports[report.id] = value ?? false;
          });
        },
        secondary: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getReportColor(report.color),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Center(
            child: Text(
              '${_availableReports.indexOf(report) + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: Colors.blue,
        checkColor: Colors.white,
      ),
    );
  }

  Color _getReportColor(dynamic pdfColor) {
    if (pdfColor.toString().contains('blue')) return Colors.blue;
    if (pdfColor.toString().contains('green')) return Colors.green;
    if (pdfColor.toString().contains('red')) return Colors.red;
    if (pdfColor.toString().contains('orange')) return Colors.orange;
    if (pdfColor.toString().contains('purple')) return Colors.purple;
    if (pdfColor.toString().contains('teal')) return Colors.teal;
    return Colors.grey;
  }

  void _selectAllReports() {
    setState(() {
      for (final report in _availableReports) {
        _selectedReports[report.id] = true;
      }
    });
  }

  void _deselectAllReports() {
    setState(() {
      for (final report in _availableReports) {
        _selectedReports[report.id] = false;
      }
    });
  }
}

class ReportInfo {
  final String id;
  final String arabicName;
  final pdfLib.PdfColor color;

  ReportInfo({
    required this.id,
    required this.arabicName,
    this.color = pdfLib.PdfColors.blue,
  });
}
