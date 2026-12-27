import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:su_hesapey25/homes/ex_client_payment.dart';

class ExClientslist extends StatefulWidget {
  const ExClientslist({super.key});

  @override
  State<ExClientslist> createState() => _ClientListPageState();
}

class _ClientListPageState extends State<ExClientslist> {
  String _searchQuery = '';
  bool _isGeneratingPdf = false;
  double _generationProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text(
      //     'قائمة العملاء المنتهيين',
      //     style: TextStyle(
      //       fontSize: 30,
      //       color: Colors.yellow,
      //       fontFamily: 'Amiri',
      //     ),
      //   ),
      //   backgroundColor: Color(0xFF1E3A8A),
      //   iconTheme: const IconThemeData(color: Colors.white),
      // ),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'قائمة العملاء المنتهيين',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // زر إنشاء PDF
          IconButton(
            icon:
                _isGeneratingPdf
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Icon(Icons.picture_as_pdf),
            color: Colors.white,
            tooltip: 'إنشاء PDF لجميع العملاء',
            onPressed: _isGeneratingPdf ? null : () => _generatePdf(),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم العميل...',
                    hintStyle: const TextStyle(fontFamily: 'Amiri'),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Table(
                      border: TableBorder.all(color: Colors.black, width: 1),
                      columnWidths: {
                        0: FixedColumnWidth(50.0),
                        1: FlexColumnWidth(2.0),
                        2: FixedColumnWidth(120.0),
                        3: FixedColumnWidth(120.0),
                        4: FixedColumnWidth(100.0),
                        5: FixedColumnWidth(120.0),
                        6: FixedColumnWidth(120.0),
                        7: FixedColumnWidth(120.0),
                        8: FixedColumnWidth(50.0),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(
                            color: Colors.blueGrey[100],
                          ),
                          children: [
                            _buildHeaderCell("م"),
                            _buildHeaderCell("اسم المستأجر"),
                            _buildHeaderCell("اسم العقار"),
                            _buildHeaderCell("قيمة الإيجار"),
                            _buildHeaderCell("نوع العقد"),
                            _buildHeaderCell("إجمالي المدفوع"),
                            _buildHeaderCell("إجمالي المتبقي"),
                            _buildHeaderCell("تاريخ انتهاء العقد"),
                            _buildHeaderCell("حذف"),
                          ],
                        ),
                      ],
                    ),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        // stream:
                        //     FirebaseFirestore.instance
                        //         .collection('ex-clients')
                        //         .orderBy('timestamp', descending: false)
                        //         .snapshots(),
                        stream:
                            FirebaseFirestore.instance
                                .collection('ex-clients')
                                .orderBy('transferred_at', descending: false)
                                .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Text(
                                'لا يوجد عملاء مسجلين بعد',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 18,
                                ),
                              ),
                            );
                          }

                          var clients = snapshot.data!.docs;

                          if (_searchQuery.isNotEmpty) {
                            clients =
                                clients.where((client) {
                                  final clientData =
                                      client.data() as Map<String, dynamic>;
                                  final tenantName =
                                      clientData['tenantName']
                                          ?.toString()
                                          .toLowerCase() ??
                                      '';
                                  return tenantName.contains(_searchQuery);
                                }).toList();
                          }

                          return SingleChildScrollView(
                            child: Table(
                              border: TableBorder.all(
                                color: Colors.black,
                                width: 1,
                              ),
                              columnWidths: {
                                0: FixedColumnWidth(50.0),
                                1: FlexColumnWidth(2.0),
                                2: FixedColumnWidth(120.0),
                                3: FixedColumnWidth(120.0),
                                4: FixedColumnWidth(100.0),
                                5: FixedColumnWidth(120.0),
                                6: FixedColumnWidth(120.0),
                                7: FixedColumnWidth(120.0),
                                8: FixedColumnWidth(50.0),
                              },
                              children:
                                  clients.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final client = entry.value;
                                    final clientData =
                                        client.data() as Map<String, dynamic>;
                                    final endDate =
                                        clientData['leaseEnd'] ?? 'غير محدد';

                                    return TableRow(
                                      children: [
                                        _buildDataCell('${index + 1}'),
                                        _buildClickableNameCell(
                                          '( ${index + 1} ) - ${clientData['tenantName'] ?? 'غير معروف'}',
                                          onTap:
                                              () => _navigateToPaymentsPage(
                                                context,
                                                client,
                                              ),
                                        ),
                                        _buildDataCell(
                                          clientData['propertyName'] ??
                                              'غير معروف',
                                        ),
                                        _buildDataCell(
                                          '${clientData['periodicPayment'] ?? 0} ر.س',
                                        ),
                                        _buildDataCell(
                                          clientData['contractType'] ??
                                              'غير محدد',
                                        ),
                                        _buildDataCell(
                                          '${clientData['totalPaid'] ?? 0} ر.س',
                                        ),
                                        _buildRemainingCell(
                                          '${clientData['totalRemaining'] ?? 0} ر.س',
                                        ),
                                        _buildDataCell(endDate),
                                        _buildDeleteCell(client, context),
                                      ],
                                    );
                                  }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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
                    CircularProgressIndicator(
                      value: _generationProgress,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 5,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'جارٍ إنشاء الملف... ${(_generationProgress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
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
      // floatingActionButton: Padding(
      //   padding: const EdgeInsets.all(8.0),
      //   child: FloatingActionButton(
      //     mini: true,
      //     onPressed: _isGeneratingPdf ? null : () => _generatePdf(),
      //     child: const Icon(Icons.picture_as_pdf),
      //     backgroundColor: _isGeneratingPdf ? Colors.grey : Colors.red,
      //     tooltip: 'إنشاء PDF لجميع العملاء',
      //   ),
      // ),
    );
  }

  String _getSafeString(dynamic value) {
    if (value == null) return 'غير معروف';
    return value.toString().isEmpty ? 'غير معروف' : value.toString();
  }

  String _formatCurrency(dynamic value) {
    final numValue =
        value is num ? value : double.tryParse(value.toString()) ?? 0;
    return '${NumberFormat('#,##0.00').format(numValue)} ر.س';
  }

  Future<void> _generatePdf() async {
    setState(() {
      _isGeneratingPdf = true;
      _generationProgress = 0.0;
    });

    try {
      // final clientsSnapshot =
      //     await FirebaseFirestore.instance
      //         .collection('ex-clients')
      //         .orderBy('timestamp', descending: false)
      //         .get();

      final clientsSnapshot =
          await FirebaseFirestore.instance
              .collection('ex-clients')
              .orderBy('transferred_at', descending: false)
              .get();
      final allClients = clientsSnapshot.docs;

      if (allClients.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يوجد عملاء لإنشاء ملف PDF')),
        );
        return;
      }

      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      final arabicFont = pw.Font.ttf(fontData.buffer.asByteData());

      final pdf = pw.Document();

      // الصفحة الأولى
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: arabicFont),
          build:
              (context) => [
                _buildFirstPageHeader(allClients.length, arabicFont),
                _buildClientsTable(allClients, arabicFont),
              ],
        ),
      );

      // إنشاء صفحات لكل عميل
      // إنشاء صفحات لكل عميل
      for (int i = 0; i < allClients.length; i++) {
        final client = allClients[i];
        final clientData = client.data() as Map<String, dynamic>;

        // صفحة بيانات العميل
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            theme: pw.ThemeData.withFont(base: arabicFont),
            build:
                (context) => pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    children: [
                      _buildClientHeader(clientData, arabicFont),
                      _buildClientDetailsTable(clientData, arabicFont),
                    ],
                  ),
                ),
          ),
        );

        // صفحات جدول السداد (إذا وجد)
        final paymentsSnapshot =
            await FirebaseFirestore.instance
                .collection('ex-clients')
                .doc(client.id)
                .collection('payments')
                .orderBy('serial')
                .get();

        if (paymentsSnapshot.docs.isNotEmpty) {
          pdf.addPage(
            pw.Page(
              pageFormat: PdfPageFormat.a4,
              theme: pw.ThemeData.withFont(base: arabicFont),
              build:
                  (context) => pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: _buildPaymentsTable(
                      paymentsSnapshot.docs,
                      arabicFont,
                    ),
                  ),
            ),
          );
        }
      }

      await _savePdfToUserSelectedLocation(await pdf.save());

      // final result = await OpenFile.open(file.path);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في إنشاء PDF: ${e.toString()}')),
      );
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  pw.Widget _buildFirstPageHeader(int clientsCount, pw.Font arabicFont) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Text(
            'قائمة العملاء المنتهيين',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: arabicFont,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            textAlign: pw.TextAlign.center,
            'عدد العملاء: $clientsCount',
            style: pw.TextStyle(fontSize: 18, font: arabicFont),
          ),
          pw.SizedBox(height: 20),
        ],
      ),
    );
  }

  pw.Widget _buildClientsTable(
    List<DocumentSnapshot> clients,
    pw.Font arabicFont,
  ) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Table(
        border: pw.TableBorder.all(),
        columnWidths: {
          0: pw.FlexColumnWidth(1),
          1: pw.FlexColumnWidth(3),
          2: pw.FlexColumnWidth(2),
          3: pw.FlexColumnWidth(2),
          4: pw.FlexColumnWidth(2),
          5: pw.FlexColumnWidth(2),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.grey300),
            children: [
              _buildPdfHeaderCell('م', arabicFont),
              _buildPdfHeaderCell('اسم العميل', arabicFont),
              _buildPdfHeaderCell('اسم العقار', arabicFont),
              _buildPdfHeaderCell('قيمة الإيجار', arabicFont),
              _buildPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildPdfHeaderCell('إجمالي المتبقي', arabicFont),
            ],
          ),
          ...clients.asMap().entries.map((entry) {
            final index = entry.key;
            final client = entry.value;
            final clientData = client.data() as Map<String, dynamic>;

            return pw.TableRow(
              children: [
                _buildPdfDataCell('${index + 1}', arabicFont),
                _buildPdfDataCell(
                  clientData['tenantName'] ?? 'غير معروف',
                  arabicFont,
                ),
                _buildPdfDataCell(
                  clientData['propertyName'] ?? 'غير معروف',
                  arabicFont,
                ),
                _buildPdfDataCell(
                  '${clientData['periodicPayment'] ?? 0} ر.س',
                  arabicFont,
                ),
                _buildPdfDataCell(
                  '${clientData['totalPaid'] ?? 0} ر.س',
                  arabicFont,
                ),
                _buildPdfDataCell(
                  '${clientData['totalRemaining'] ?? 0} ر.س',
                  arabicFont,
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  pw.Widget _buildClientHeader(
    Map<String, dynamic> clientData,
    pw.Font arabicFont,
  ) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Column(
        children: [
          pw.Text(
            'بيانات العميل: ${clientData['tenantName'] ?? 'غير معروف'}',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              font: arabicFont,
            ),
          ),
          pw.SizedBox(height: 10),
        ],
      ),
    );
  }

  pw.Widget _buildClientDetailsTable(
    Map<String, dynamic> clientData,
    pw.Font arabicFont,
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
              _buildPdfDataCell(
                clientData['idNumber'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('رقم الهوية', arabicFont),
              _buildPdfDataCell(
                clientData['tenantName'] ?? 'غير معروف',
                arabicFont,
              ),

              _buildPdfHeaderCell('اسم المستأجر', arabicFont),
            ],
          ),

          // الصف الثاني
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                clientData['propertyName'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('اسم العقار', arabicFont),
              _buildPdfDataCell(clientData['phone'] ?? 'غير معروف', arabicFont),
              _buildPdfHeaderCell('رقم الجوال', arabicFont),
            ],
          ),

          // الصف الثالث
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                clientData['contractDate'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('تاريخ العقد', arabicFont),
              _buildPdfDataCell(
                clientData['apartmentNumber'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('رقم الشقة', arabicFont),
            ],
          ),

          // الصف الرابع
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                clientData['leaseEnd'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('نهاية الإيجار', arabicFont),
              _buildPdfDataCell(
                clientData['leaseStart'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('بداية الإيجار', arabicFont),
            ],
          ),

          // الصف الخامس
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                clientData['contractType'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('نوع العقد', arabicFont),
              _buildPdfDataCell(
                clientData['contractPlace'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('مكان العقد', arabicFont),
            ],
          ),

          // الصف السادس
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                '${clientData['depositAmount'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('مبلغ الضمان', arabicFont),
              _buildPdfDataCell(
                clientData['paymentMethod'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('طريقة الدفع', arabicFont),
            ],
          ),

          // الصف السابع
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                '${clientData['periodicPayment'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('الدفعة الدورية', arabicFont),
              _buildPdfDataCell(
                '${clientData['annualRent'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('القيمة السنوية', arabicFont),
            ],
          ),

          // الصف الثامن
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                '${clientData['totalPaid'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('إجمالي المدفوع', arabicFont),
              _buildPdfDataCell(
                '${clientData['fixedCharges'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('مستحقات ثابتة', arabicFont),
            ],
          ),

          // الصف التاسع
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                clientData['dueDate'] ?? 'غير محدد',
                arabicFont,
              ),
              _buildPdfHeaderCell('تاريخ الاستحقاق', arabicFont),
              _buildPdfDataCell(
                '${clientData['totalRemaining'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('إجمالي المتبقي', arabicFont),
            ],
          ),

          // الصف العاشر
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                '${clientData['additionalAmounts'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('مبالغ إضافية', arabicFont),
              _buildPdfDataCell(
                '${clientData['fixedAmounts'] ?? 0} ر.س',
                arabicFont,
              ),
              _buildPdfHeaderCell('مبالغ ثابتة', arabicFont),
            ],
          ),

          // الصف الحادي عشر
          pw.TableRow(
            children: [
              _buildPdfDataCell(
                clientData['contractNumber'] ?? 'غير معروف',
                arabicFont,
              ),
              _buildPdfHeaderCell('رقم سجل العقد', arabicFont),

              // pw.Container(), // خلية فارغة
              // pw.Container(), // خلية فارغة
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPaymentsTable(
    List<DocumentSnapshot> payments,
    pw.Font arabicFont,
  ) {
    if (payments.isEmpty) {
      return pw.Text(
        'لا توجد دفعات مسجلة لهذا العميل',
        style: pw.TextStyle(font: arabicFont, color: PdfColors.red),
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
            _buildPdfHeaderCell('م', arabicFont),
            _buildPdfHeaderCell('تاريخ الاستحقاق', arabicFont),
            _buildPdfHeaderCell('مبلغ الدفعة', arabicFont),
            _buildPdfHeaderCell('السداد', arabicFont),
            _buildPdfHeaderCell('تاريخ السداد', arabicFont),
            _buildPdfHeaderCell('المدفوع', arabicFont),
            _buildPdfHeaderCell('المتبقي', arabicFont),
            _buildPdfHeaderCell('المبالغ الثابتة', arabicFont),
            _buildPdfHeaderCell('المبالغ الإضافية', arabicFont),
            _buildPdfHeaderCell('الملاحظات', arabicFont),
          ],
        ),
        ...payments.map((payment) {
          final data = payment.data() as Map<String, dynamic>;
          final isPaid = data['isPaid'] ?? false;
          final paidAmount = data['paidAmount']?.toDouble() ?? 0.0;
          final paymentAmount = data['paymentAmount']?.toDouble() ?? 0.0;
          final remainingAmount = data['remainingAmount']?.toDouble() ?? 0.0;
          final fixedAmount = data['fixedAmount']?.toDouble() ?? 0.0;
          final additionalAmount = data['additionalAmount']?.toDouble() ?? 0.0;

          return pw.TableRow(
            children: [
              _buildPdfDataCell('${data['serial'] ?? ''}', arabicFont),
              _buildPdfDataCell(_formatDate(data['dueDate']), arabicFont),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(paymentAmount)} ',
                arabicFont,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(paidAmount)}',
                arabicFont,
              ),
              _buildPdfDataCell(
                data['paymentDate'] != null
                    ? _formatDate(data['paymentDate'])
                    : '-',
                arabicFont,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(paidAmount)}',
                arabicFont,
                color: isPaid ? PdfColors.green : PdfColors.black,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(remainingAmount)}',
                arabicFont,
                color: remainingAmount > 0 ? PdfColors.red : PdfColors.green,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(fixedAmount)} ',
                arabicFont,
              ),
              _buildPdfDataCell(
                '${NumberFormat('#,##0.00', 'ar').format(additionalAmount)}',
                arabicFont,
              ),
              _buildPdfDataCell(data['notes'] ?? '-', arabicFont),
            ],
          );
        }).toList(),
      ],
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    if (date is Timestamp) {
      return DateFormat('yyyy-MM-dd').format(date.toDate());
    } else if (date is DateTime) {
      return DateFormat('yyyy-MM-dd').format(date);
    }
    return date.toString();
  }

  pw.Widget _buildPdfDataCell(
    String text,
    pw.Font arabicFont, {
    PdfColor? color,
  }) {
    return pw.Container(
      // padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: arabicFont,
          color: color ?? PdfColors.black,
          fontSize: 8,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.TableRow _buildPdfTableRow(
    String label,
    String value,
    pw.Font arabicFont,
  ) {
    return pw.TableRow(
      children: [
        _buildPdfHeaderCell(label, arabicFont),
        _buildPdfDataCell(value, arabicFont),
      ],
    );
  }

  pw.Widget _buildPdfHeaderCell(String text, pw.Font arabicFont) {
    return pw.Container(
      color: PdfColors.blue50,
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          font: arabicFont,
          fontSize: 8,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  Future<void> _savePdfToUserSelectedLocation(Uint8List pdfBytes) async {
    try {
      // اختر المجلد
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory == null) {
        // المستخدم لغى
        return;
      }

      final filePath =
          '$selectedDirectory/clients_${'كشف المستاجريين المنتهيين'}.pdf';

      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم حفظ ملف PDF في: $filePath')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحفظ: ${e.toString()}')),
      );
    }
  }

  TableCell _buildHeaderCell(String text) {
    return TableCell(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontFamily: 'Amiri',
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDataCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(color: Colors.black, fontSize: 14),
          ),
        ),
      ),
    );
  }

  TableCell _buildClickableNameCell(
    String text, {
    required VoidCallback onTap,
  }) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildRemainingCell(String text) {
    final numericValue =
        double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: numericValue > 0 ? Colors.red : Colors.black,
              fontWeight:
                  numericValue > 0 ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildDeleteCell(DocumentSnapshot client, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 14),
            onPressed: () => _confirmDeleteClient(context, client),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteClient(
    BuildContext context,
    DocumentSnapshot client,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'تأكيد الحذف',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: const <Widget>[
                  Text(
                    'هل أنت متأكد من رغبتك في حذف هذا العميل؟',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Text(
                    '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceAround,
            actions: <Widget>[
              TextButton(
                child: const Text(
                  'إلغاء',
                  style: TextStyle(color: Colors.blue, fontSize: 18),
                ),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: const Text(
                  'حذف',
                  style: TextStyle(color: Colors.red, fontSize: 18),
                ),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      await _deleteClient(client);
    }
  }

  Future<void> _deleteClient(DocumentSnapshot client) async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      final payments = await client.reference.collection('payments').get();
      for (var payment in payments.docs) {
        batch.delete(payment.reference);
      }

      batch.delete(client.reference);

      await batch.commit();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف العميل بنجاح')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في حذف العميل: $e')));
    }
  }

  void _navigateToPaymentsPage(BuildContext context, DocumentSnapshot client) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ExClientPayment(client: client)),
    ).then((_) { if (mounted) setState(() {}); });
  }
}
