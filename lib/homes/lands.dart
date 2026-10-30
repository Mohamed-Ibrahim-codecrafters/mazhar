import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as pw;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:pdf/pdf.dart' show PdfColor, PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;

class LandsPage extends StatefulWidget {
  const LandsPage({super.key});

  @override
  State<LandsPage> createState() => _LandsPageState();
}

class _LandsPageState extends State<LandsPage> {
  int _currentIndex = 0;
  final List<Widget> _pages = [const UnsoldLandsPage(), const SoldLandsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.landscape),
            label: 'أراضي و عقارات غير مباعة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.landscape_outlined),
            label: 'أراضي و عقارات مباعة',
          ),
        ],
      ),
    );
  }
}

class UnsoldLandsPage extends StatefulWidget {
  const UnsoldLandsPage({super.key});

  @override
  State<UnsoldLandsPage> createState() => _UnsoldLandsPageState();
}

class _UnsoldLandsPageState extends State<UnsoldLandsPage> {
  List<Map<String, dynamic>> _lands = [];
  bool _isLoading = true;
  final NumberFormat _numberFormat = NumberFormat.decimalPattern('ar');
  int? _editingIndex;
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchLands();
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  Widget _buildTotalProfit() {
    double totalPurchasePrice = _lands.fold(
      0.0,
      (sum, land) => sum + (land['purchasePrice'] as double),
    );
    double totalExpenses = _lands.fold(
      0.0,
      (sum, land) => sum + (land['expenses'] as double),
    );
    double totalNet = _lands.fold(
      0.0,
      (sum, land) => sum + (land['total'] as double),
    );

    return Card(
      elevation: 3,
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي المدفوع:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalPurchasePrice),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي المصروفات:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalExpenses),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الصافي:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalNet),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _fetchLands() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance
              .collection('lands')
              .where('salePrice', isEqualTo: 0)
              .orderBy('purchaseDate', descending: false)
              .get();

      List<Map<String, dynamic>> lands = [];

      for (var doc in snapshot.docs) {
        final purchasePrice = (doc['purchasePrice'] as num).toDouble();
        final expenses = (doc['expenses'] as num).toDouble();
        final total = purchasePrice + expenses;

        lands.add({
          'id': doc.id,
          'purchasePrice': purchasePrice,
          'location': doc['location'],
          'expenses': expenses,
          'purchaseDate': _formatDate(doc['purchaseDate']),
          'total': total,
        });
      }

      setState(() {
        _lands = lands;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("حدث خطأ أثناء جلب البيانات: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    if (date is Timestamp) {
      return DateFormat('dd/MM/yyyy').format(date.toDate());
    }
    return date.toString();
  }

  Widget _buildLandTable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              border: TableBorder.all(color: Colors.black),
              columnWidths: {
                0: FixedColumnWidth(constraints.maxWidth * 0.15),
                1: FixedColumnWidth(constraints.maxWidth * 0.25),
                2: FixedColumnWidth(constraints.maxWidth * 0.15),
                3: FixedColumnWidth(constraints.maxWidth * 0.15),
                4: FixedColumnWidth(constraints.maxWidth * 0.15),
                5: FixedColumnWidth(constraints.maxWidth * 0.15),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[300]),
                  children: const [
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'السعر',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'موقع الأرض',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'المصروفات',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'الصافي',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'تاريخ الشراء',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'الإجراءات',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
                ..._lands.map((land) {
                  final index = _lands.indexOf(land);
                  final isEditing = _editingIndex == index;

                  return TableRow(
                    decoration: BoxDecoration(
                      color: index.isEven ? Colors.grey[100] : Colors.white,
                    ),
                    children: [
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child:
                              isEditing
                                  ? TextField(
                                    controller: _controllers['price'],
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    _numberFormat.format(land['purchasePrice']),
                                    style: const TextStyle(fontFamily: 'Amiri'),
                                    textAlign: TextAlign.center,
                                  ),
                        ),
                      ),
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child:
                              isEditing
                                  ? TextField(
                                    controller: _controllers['location'],
                                    textAlign: TextAlign.center,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    land['location'],
                                    style: const TextStyle(fontFamily: 'Amiri'),
                                    textAlign: TextAlign.center,
                                  ),
                        ),
                      ),
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child:
                              isEditing
                                  ? TextField(
                                    controller: _controllers['expenses'],
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    _numberFormat.format(land['expenses']),
                                    style: const TextStyle(fontFamily: 'Amiri'),
                                    textAlign: TextAlign.center,
                                  ),
                        ),
                      ),
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            _numberFormat.format(land['total']),
                            style: const TextStyle(fontFamily: 'Amiri'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child:
                              isEditing
                                  ? TextField(
                                    controller: _controllers['purchaseDate'],
                                    textAlign: TextAlign.center,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    land['purchaseDate'],
                                    style: const TextStyle(fontFamily: 'Amiri'),
                                    textAlign: TextAlign.center,
                                  ),
                        ),
                      ),
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isEditing)
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                  onPressed:
                                      () =>
                                          setState(() => _editingIndex = null),
                                ),
                              IconButton(
                                icon: Icon(
                                  isEditing ? Icons.check : Icons.edit,
                                  color: isEditing ? Colors.green : Colors.blue,
                                ),
                                onPressed:
                                    isEditing
                                        ? () => _saveLand(index)
                                        : () => _startEditing(index),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _deleteLand(index),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.move_down_rounded,
                                  color: Colors.orange,
                                ),
                                onPressed: () => _sellLand(index),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  void _startEditing(int index) {
    setState(() {
      _editingIndex = index;
      final land = _lands[index];
      _controllers['price'] = TextEditingController(
        text: land['purchasePrice'].toString(),
      );
      _controllers['location'] = TextEditingController(text: land['location']);
      _controllers['expenses'] = TextEditingController(
        text: land['expenses'].toString(),
      );
      _controllers['purchaseDate'] = TextEditingController(
        text: land['purchaseDate'],
      );
    });
  }

  Future<void> _saveLand(int index) async {
    setState(() => _isSaving = true);
    try {
      final landId = _lands[index]['id'];
      final purchasePrice = double.tryParse(_controllers['price']!.text) ?? 0;
      final expenses = double.tryParse(_controllers['expenses']!.text) ?? 0;
      final total = purchasePrice + expenses;

      if (landId != null) {
        await FirebaseFirestore.instance
            .collection('lands')
            .doc(landId)
            .update({
              'purchasePrice': purchasePrice,
              'location': _controllers['location']!.text,
              'expenses': expenses,
              'purchaseDate': _parseDate(_controllers['purchaseDate']!.text),
            });
      }

      setState(() {
        _editingIndex = null;
        _lands[index] = {
          ..._lands[index],
          'purchasePrice': purchasePrice,
          'location': _controllers['location']!.text,
          'expenses': expenses,
          'purchaseDate': _controllers['purchaseDate']!.text,
          'total': total,
        };
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم الحفظ بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("حدث خطأ أثناء الحفظ: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _sellLand(int index) async {
    final land = _lands[index];
    final priceController = TextEditingController();
    final dateController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'بيع الأرض',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'سعر البيع',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dateController,
                    decoration: const InputDecoration(
                      labelText: 'تاريخ البيع (dd/MM/yyyy)',
                      border: OutlineInputBorder(),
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
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: const Text(
                  'تأكيد البيع',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () {
                  if (priceController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('يجب إدخال سعر البيع'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  Navigator.pop(context, true);
                },
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    try {
      final salePrice = double.tryParse(priceController.text) ?? 0;
      final saleDate = _parseDate(dateController.text);

      await FirebaseFirestore.instance.collection('s_lands').add({
        'purchasePrice': land['purchasePrice'],
        'location': land['location'],
        'expenses': land['expenses'],
        'purchaseDate': _parseDate(land['purchaseDate']),
        'salePrice': salePrice,
        'saleDate': saleDate,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('lands')
          .doc(land['id'])
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم بيع الأرض بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      await _fetchLands();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء عملية البيع: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteLand(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'تأكيد الحذف',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
              ),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: const <Widget>[
                  Text(
                    'هل أنت متأكد من رغبتك في حذف هذه الأرض؟',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Amiri',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Text(
                    '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Amiri',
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
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: const Text(
                  'حذف',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    final landId = _lands[index]['id'];
    if (landId != null) {
      try {
        await FirebaseFirestore.instance
            .collection('lands')
            .doc(landId)
            .delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تم الحذف بنجاح',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.green,
          ),
        );
        await _fetchLands();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'حدث خطأ أثناء الحذف: $e',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddLandDialog() {
    final TextEditingController priceController = TextEditingController();
    final TextEditingController locationController = TextEditingController();
    final TextEditingController expensesController = TextEditingController();
    final TextEditingController purchaseDateController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
    );
    bool isSaving = false;

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text(
                  'إضافة أرض جديدة',
                  style: TextStyle(fontFamily: 'Amiri'),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: priceController,
                        decoration: const InputDecoration(
                          labelText: 'سعر الشراء',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'موقع الأرض',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: expensesController,
                        decoration: const InputDecoration(
                          labelText: 'المصروفات',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: purchaseDateController,
                        decoration: const InputDecoration(
                          labelText: 'تاريخ الشراء (dd/MM/yyyy)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving ? null : () => Navigator.pop(context),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                  ),
                  ElevatedButton(
                    onPressed:
                        isSaving
                            ? null
                            : () async {
                              setState(() => isSaving = true);
                              try {
                                final purchasePrice =
                                    double.tryParse(priceController.text) ?? 0;
                                final expenses =
                                    double.tryParse(expensesController.text) ??
                                    0;

                                await FirebaseFirestore.instance
                                    .collection('lands')
                                    .add({
                                      'purchasePrice': purchasePrice,
                                      'location': locationController.text,
                                      'expenses': expenses,
                                      'purchaseDate': _parseDate(
                                        purchaseDateController.text,
                                      ),
                                      'salePrice': 0,
                                      'saleDate': null,
                                      'timestamp': FieldValue.serverTimestamp(),
                                    });

                                Navigator.pop(context);
                                _fetchLands();
                              } catch (e) {
                                setState(() => isSaving = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("حدث خطأ أثناء الإضافة: $e"),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                    child:
                        isSaving
                            ? const CircularProgressIndicator()
                            : const Text(
                              'حفظ',
                              style: TextStyle(fontFamily: 'Amiri'),
                            ),
                  ),
                ],
              );
            },
          ),
    );
  }

  Timestamp? _parseDate(String dateStr) {
    try {
      if (dateStr.isEmpty || dateStr == '-') return null;
      final date = DateFormat('dd/MM/yyyy').parse(dateStr);
      return Timestamp.fromDate(date);
    } catch (e) {
      return null;
    }
  }

  Future<void> _generatensLandsPdf() async {
    try {
      if (_lands.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد بيانات لإنشاء ملف PDF')),
        );
        return;
      }

      final fontData = await rootBundle.load(
        'assets/fonts/Amiri/Amiri-Regular.ttf',
      );
      final arabicFont = pw.Font.ttf(fontData.buffer.asByteData());

      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: arabicFont),
          build:
              (context) => pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Center(
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        'تقرير و العقارات الغير مباعة',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          font: arabicFont,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      );

      final chunks = _chunkList(_lands, 20);

      for (final chunk in chunks) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            theme: pw.ThemeData.withFont(base: arabicFont),
            build:
                (context) => pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    children: [_buildPdfTable(chunk, arabicFont)],
                  ),
                ),
          ),
        );
      }

      await _savePdfToUserSelectedLocation(await pdf.save());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في إنشاء PDF: ${e.toString()}')),
      );
    }
  }

  List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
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

  pw.Widget _buildPdfTable(
    List<Map<String, dynamic>> lands,
    pw.Font arabicFont,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: pw.FlexColumnWidth(1),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(1),
        3: pw.FlexColumnWidth(1),
        4: pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildPdfHeaderCell('السعر', arabicFont),
            _buildPdfHeaderCell('موقع الأرض', arabicFont),
            _buildPdfHeaderCell('المصروفات', arabicFont),
            _buildPdfHeaderCell('الصافي', arabicFont),
            _buildPdfHeaderCell('تاريخ الشراء', arabicFont),
          ],
        ),
        ...lands.map((land) {
          return pw.TableRow(
            children: [
              _buildPdfDataCell(
                _numberFormat.format(land['purchasePrice']),
                arabicFont,
              ),
              _buildPdfDataCell(land['location'], arabicFont),
              _buildPdfDataCell(
                _numberFormat.format(land['expenses']),
                arabicFont,
              ),
              _buildPdfDataCell(
                _numberFormat.format(land['total']),
                arabicFont,
              ),
              _buildPdfDataCell(land['purchaseDate'], arabicFont),
            ],
          );
        }).toList(),
      ],
    );
  }

  pw.Widget _buildPdfHeaderCell(String text, pw.Font arabicFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          font: arabicFont,
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _buildPdfDataCell(
    String text,
    pw.Font arabicFont, {
    PdfColor? color,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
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

  Future<void> _savePdfToUserSelectedLocation(Uint8List pdfBytes) async {
    try {
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory == null) {
        return;
      }

      final filePath =
          '$selectedDirectory/${'تقرير الاراضى والعقارات الغير مباعة'}.pdf';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // centerTitle: true,
        // title: const Text(
        //   'سجل الأراضي',
        //   style: TextStyle(
        //     fontSize: 30,
        //     color: Colors.yellow,
        //     fontFamily: 'Amiri',
        //   ),
        // ),
        // backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // زر إضافة أرض
          IconButton(
            icon: const Icon(Icons.add),
            color: Colors.green,
            iconSize: 30,
            tooltip: 'إضافة أرض',
            onPressed: _showAddLandDialog,
          ),
          // زر إنشاء PDF
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            iconSize: 30,
            color: Colors.red,
            tooltip: 'إنشاء PDF للأراضي',
            onPressed: _generatensLandsPdf,
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildLandTable(),
                      SizedBox(height: 20),
                      _buildTotalProfit(),
                    ],
                  ),
                ),
              ),
      // floatingActionButton: Column(
      //   mainAxisAlignment: MainAxisAlignment.end,
      //   children: [
      //     FloatingActionButton(
      //       mini: true,
      //       onPressed: _showAddLandDialog,
      //       backgroundColor: Colors.green,
      //       child: const Icon(Icons.add),
      //     ),
      //     SizedBox(height: 8),
      //     FloatingActionButton(
      //       mini: true,
      //       onPressed: _generatensLandsPdf,
      //       backgroundColor: Colors.red,
      //       child: const Icon(Icons.picture_as_pdf),
      //     ),
      //   ],
      // ),
    );
  }
}

class SoldLandsPage extends StatefulWidget {
  const SoldLandsPage({super.key});

  @override
  State<SoldLandsPage> createState() => _SoldLandsPageState();
}

class _SoldLandsPageState extends State<SoldLandsPage> {
  List<Map<String, dynamic>> _lands = [];
  double _totalProfit = 0.0;
  bool _isLoading = true;
  final NumberFormat _numberFormat = NumberFormat.decimalPattern('ar');
  int? _editingIndex;
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchLands();
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _fetchLands() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance
              .collection('s_lands')
              .orderBy('purchaseDate', descending: false)
              .get();

      List<Map<String, dynamic>> lands = [];
      double totalProfit = 0.0;

      for (var doc in snapshot.docs) {
        final purchasePrice = (doc['purchasePrice'] as num).toDouble();
        final expenses = (doc['expenses'] as num).toDouble();
        final salePrice = (doc['salePrice'] as num).toDouble();

        final total = purchasePrice + expenses;
        final netProfit = salePrice > 0 ? salePrice - total : 0;

        lands.add({
          'id': doc.id,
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
      }

      setState(() {
        _lands = lands;
        _totalProfit = totalProfit;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("حدث خطأ أثناء جلب البيانات: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    if (date is Timestamp) {
      return DateFormat('dd/MM/yyyy').format(date.toDate());
    }
    return date.toString();
  }

  Widget _buildLandTable() {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            border: TableBorder.all(color: Colors.black),
            columnWidths: const {
              0: FixedColumnWidth(120), // السعر
              1: FixedColumnWidth(250), // موقع الأرض
              2: FixedColumnWidth(120), // المصروفات
              3: FixedColumnWidth(120), // الصافي
              4: FixedColumnWidth(120), // تاريخ الشراء
              5: FixedColumnWidth(120), // البيع
              6: FixedColumnWidth(120), // تاريخ البيع
              7: FixedColumnWidth(120), // مجموع الربح
              8: FixedColumnWidth(200), // الإجراءات
            },
            children: [
              // Header Row
              TableRow(
                decoration: BoxDecoration(color: Colors.grey[300]),
                children: const [
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'السعر',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'موقع الأرض',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'المصروفات',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'الصافي',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'تاريخ الشراء',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'البيع',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'تاريخ البيع',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'صافى الربح',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'الإجراءات',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              // Data Rows
              ..._lands.map((land) {
                final index = _lands.indexOf(land);
                final isEditing = _editingIndex == index;

                return TableRow(
                  decoration: BoxDecoration(
                    color: index.isEven ? Colors.grey[100] : Colors.white,
                  ),
                  children: [
                    // السعر
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            isEditing
                                ? TextField(
                                  controller: _controllers['price'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                )
                                : Text(
                                  _numberFormat.format(land['purchasePrice']),
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                    // موقع الأرض
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            isEditing
                                ? TextField(
                                  controller: _controllers['location'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                )
                                : Text(
                                  land['location'],
                                  style: const TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                    // المصروفات
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            isEditing
                                ? TextField(
                                  controller: _controllers['expenses'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                )
                                : Text(
                                  _numberFormat.format(land['expenses']),
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                    // الصافي (غير قابل للتعديل)
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _numberFormat.format(land['total']),
                          style: const TextStyle(fontFamily: 'Amiri'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    // تاريخ الشراء
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            isEditing
                                ? TextField(
                                  controller: _controllers['purchaseDate'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                )
                                : Text(
                                  land['purchaseDate'],
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                    // البيع
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            isEditing
                                ? TextField(
                                  controller: _controllers['salePrice'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                )
                                : Text(
                                  land['salePrice'] > 0
                                      ? _numberFormat.format(land['salePrice'])
                                      : '-',
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                    // تاريخ البيع
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            isEditing
                                ? TextField(
                                  controller: _controllers['saleDate'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                )
                                : Text(
                                  land['saleDate'],
                                  style: const TextStyle(fontFamily: 'Amiri'),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                    // مجموع الربح (غير قابل للتعديل)
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _numberFormat.format(land['netProfit']),
                          style: const TextStyle(fontFamily: 'Amiri'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isEditing)
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                ),
                                onPressed:
                                    () => setState(() => _editingIndex = null),
                              ),
                            IconButton(
                              icon: Icon(
                                isEditing ? Icons.check : Icons.edit,
                                color: isEditing ? Colors.green : Colors.blue,
                              ),
                              onPressed:
                                  isEditing
                                      ? () => _saveLand(index)
                                      : () => _startEditing(index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteLand(index),
                            ),
                            // زر استرجاع البيع
                            IconButton(
                              icon: const Icon(
                                Icons.undo,
                                color: Colors.orange,
                              ),
                              onPressed: () => _returnToUnsold(index),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _returnToUnsold(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'استرجاع الأرض',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
              ),
            ),
            content: const Text(
              'هل تريد استرجاع هذه الأرض إلى قائمة غير المباعة؟',
              style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.spaceAround,
            actions: [
              TextButton(
                child: const Text(
                  'إلغاء',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: const Text(
                  'تأكيد',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    final land = _lands[index];

    try {
      // نقل البيانات إلى مجموعة الأراضي غير المباعة مع حذف بيانات البيع
      await FirebaseFirestore.instance.collection('lands').add({
        'purchasePrice': land['purchasePrice'],
        'location': land['location'],
        'expenses': land['expenses'],
        'purchaseDate': _parseDate(land['purchaseDate']),
        'salePrice': 0, // إعادة تعيين سعر البيع إلى 0
        'saleDate': null, // إزالة تاريخ البيع
        'timestamp': FieldValue.serverTimestamp(),
      });

      // حذف الأرض من مجموعة الأراضي المباعة
      await FirebaseFirestore.instance
          .collection('s_lands')
          .doc(land['id'])
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم استرجاع الأرض بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      await _fetchLands(); // تحديث البيانات
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء عملية الاسترجاع: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _startEditing(int index) {
    setState(() {
      _editingIndex = index;
      // Initialize controllers for editing
      final land = _lands[index];
      _controllers['price'] = TextEditingController(
        text: land['purchasePrice'].toString(),
      );
      _controllers['location'] = TextEditingController(text: land['location']);
      _controllers['expenses'] = TextEditingController(
        text: land['expenses'].toString(),
      );
      _controllers['purchaseDate'] = TextEditingController(
        text: land['purchaseDate'],
      );
      _controllers['salePrice'] = TextEditingController(
        text: land['salePrice'] > 0 ? land['salePrice'].toString() : '',
      );
      _controllers['saleDate'] = TextEditingController(text: land['saleDate']);
    });
  }

  Future<void> _saveLand(int index) async {
    setState(() => _isSaving = true);
    try {
      final landId = _lands[index]['id'];
      final purchasePrice = double.tryParse(_controllers['price']!.text) ?? 0;
      final expenses = double.tryParse(_controllers['expenses']!.text) ?? 0;
      final salePrice = double.tryParse(_controllers['salePrice']!.text) ?? 0;
      final total = purchasePrice + expenses;
      final netProfit = salePrice > 0 ? salePrice - total : 0;

      if (landId != null) {
        await FirebaseFirestore.instance
            .collection('s_lands')
            .doc(landId)
            .update({
              'purchasePrice': purchasePrice,
              'location': _controllers['location']!.text,
              'expenses': expenses,
              'purchaseDate': _parseDate(_controllers['purchaseDate']!.text),
              'salePrice': salePrice,
              'saleDate': _parseDate(_controllers['saleDate']!.text),
            });
      }

      setState(() {
        _editingIndex = null;
        _lands[index] = {
          ..._lands[index],
          'purchasePrice': purchasePrice,
          'location': _controllers['location']!.text,
          'expenses': expenses,
          'purchaseDate': _controllers['purchaseDate']!.text,
          'salePrice': salePrice,
          'saleDate': _controllers['saleDate']!.text,
          'total': total,
          'netProfit': netProfit,
        };
        _totalProfit = _lands.fold(0.0, (sum, land) => sum + land['netProfit']);
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم الحفظ بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("حدث خطأ أثناء الحفظ: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteLand(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'تأكيد الحذف',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
              ),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: const <Widget>[
                  Text(
                    'هل أنت متأكد من رغبتك في حذف هذه الأرض؟',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Amiri',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Text(
                    '⚠️ هذا الإجراء لا يمكن التراجع عنه',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Amiri',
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
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: const Text(
                  'حذف',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    final landId = _lands[index]['id'];
    if (landId != null) {
      try {
        await FirebaseFirestore.instance
            .collection('s_lands')
            .doc(landId)
            .delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تم الحذف بنجاح',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.green,
          ),
        );
        await _fetchLands();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'حدث خطأ أثناء الحذف: $e',
              style: TextStyle(fontFamily: 'Amiri'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildTotalProfit() {
    // حساب المجاميع
    double totalPurchasePrice = _lands.fold(
      0.0,
      (sum, land) => sum + (land['purchasePrice'] as double),
    );
    double totalExpenses = _lands.fold(
      0.0,
      (sum, land) => sum + (land['expenses'] as double),
    );
    double totalSalePrice = _lands.fold(
      0.0,
      (sum, land) => sum + (land['salePrice'] as double),
    );
    double totalNet = _lands.fold(
      0.0,
      (sum, land) => sum + (land['total'] as double),
    );

    return Card(
      elevation: 3,
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي المدفوع:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalPurchasePrice),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي المصروفات:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalExpenses),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الصافي:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalNet),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي البيع:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _numberFormat.format(totalSalePrice),
                  style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
                ),
              ],
            ),
            SizedBox(height: 8),
            Divider(thickness: 1, color: Colors.blue),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي الربح:',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  _numberFormat.format(_totalProfit),
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddLandDialog() {
    final TextEditingController priceController = TextEditingController();
    final TextEditingController locationController = TextEditingController();
    final TextEditingController expensesController = TextEditingController();
    final TextEditingController purchaseDateController =
        TextEditingController();
    final TextEditingController salePriceController = TextEditingController();
    final TextEditingController saleDateController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text(
                  'إضافة أرض جديدة',
                  style: TextStyle(fontFamily: 'Amiri'),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: priceController,
                        decoration: const InputDecoration(
                          labelText: 'سعر الشراء',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'موقع الأرض',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: expensesController,
                        decoration: const InputDecoration(
                          labelText: 'المصروفات',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: purchaseDateController,
                        decoration: const InputDecoration(
                          labelText: 'تاريخ الشراء (dd/MM/yyyy)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: salePriceController,
                        decoration: const InputDecoration(
                          labelText:
                              'سعر البيع (اتركه فارغاً إذا لم يتم البيع)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: saleDateController,
                        decoration: const InputDecoration(
                          labelText: 'تاريخ البيع (dd/MM/yyyy)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving ? null : () => Navigator.pop(context),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                  ),
                  ElevatedButton(
                    onPressed:
                        isSaving
                            ? null
                            : () async {
                              setState(() => isSaving = true);
                              try {
                                final purchasePrice =
                                    double.tryParse(priceController.text) ?? 0;
                                final salePrice =
                                    double.tryParse(salePriceController.text) ??
                                    0;
                                final expenses =
                                    double.tryParse(expensesController.text) ??
                                    0;
                                final total = purchasePrice + expenses;
                                final netProfit =
                                    salePrice > 0 ? salePrice - total : 0;

                                await FirebaseFirestore.instance
                                    .collection('lands')
                                    .add({
                                      'purchasePrice': purchasePrice,
                                      'location': locationController.text,
                                      'expenses': expenses,
                                      'purchaseDate': _parseDate(
                                        purchaseDateController.text,
                                      ),
                                      'salePrice': salePrice,
                                      'saleDate': _parseDate(
                                        saleDateController.text,
                                      ),
                                      'timestamp': FieldValue.serverTimestamp(),
                                    });

                                Navigator.pop(context);
                                _fetchLands(); // Refresh data
                              } catch (e) {
                                setState(() => isSaving = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("حدث خطأ أثناء الإضافة: $e"),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                    child:
                        isSaving
                            ? const CircularProgressIndicator()
                            : const Text(
                              'حفظ',
                              style: TextStyle(fontFamily: 'Amiri'),
                            ),
                  ),
                ],
              );
            },
          ),
    );
  }

  Timestamp? _parseDate(String dateStr) {
    try {
      if (dateStr.isEmpty || dateStr == '-') return null;
      final date = DateFormat('dd/MM/yyyy').parse(dateStr);
      return Timestamp.fromDate(date);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // زر الحفظ (يظهر فقط عند التعديل)
          if (_editingIndex != null)
            IconButton(
              icon:
                  _isSaving
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : const Icon(Icons.save),
              color: Colors.green,
              tooltip: 'حفظ',
              iconSize: 30,
              onPressed: _isSaving ? null : () => _saveLand(_editingIndex!),
            ),
          // زر إنشاء PDF
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            color: Colors.red,
            iconSize: 30,
            tooltip: 'إنشاء PDF للأراضي',
            onPressed: _generateLandsPdf,
          ),
          // زر الإضافة (كان معطّلاً - يمكنك تفعيله إذا أردت)
          // IconButton(
          //   icon: const Icon(Icons.add),
          //   color: Colors.white,
          //   tooltip: 'إضافة أرض',
          //   onPressed: _showAddLandDialog,
          // ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            _buildLandTable(),
                            const SizedBox(height: 20),
                            _buildTotalProfit(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      // floatingActionButton: Column(
      //   mainAxisAlignment: MainAxisAlignment.end,
      //   crossAxisAlignment: CrossAxisAlignment.end,
      //   children: [
      //     FloatingActionButton(
      //       mini: true,
      //       heroTag: 'pdfButton',
      //       onPressed: _generateLandsPdf,
      //       backgroundColor: Colors.red,
      //       child: const Icon(Icons.picture_as_pdf),
      //     ),
      //     const SizedBox(height: 10),
      //     if (_editingIndex != null)
      //       Padding(
      //         padding: const EdgeInsets.only(bottom: 10),
      //         child: FloatingActionButton(
      //           heroTag: 'saveButton',
      //           onPressed: _isSaving ? null : () => _saveLand(_editingIndex!),
      //           backgroundColor: _isSaving ? Colors.grey : Colors.blue,
      //           child:
      //               _isSaving
      //                   ? const CircularProgressIndicator(color: Colors.white)
      //                   : const Icon(Icons.save),
      //         ),
      //       ),

      //   ],
      // ),
    );
  }

  Future<void> _generateLandsPdf() async {
    try {
      if (_lands.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد بيانات لإنشاء ملف PDF')),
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
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: arabicFont),
          build:
              (context) => pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Center(
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        'تقرير و العقارات المباعة',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          font: arabicFont,
                        ),
                      ),
                      pw.SizedBox(height: 20),
                      pw.Text(
                        'إجمالي الربح: ${_numberFormat.format(_totalProfit)}',
                        style: pw.TextStyle(fontSize: 18, font: arabicFont),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      );

      // تقسيم الأراضي إلى مجموعات من 20 لكل صفحة
      final chunks = _chunkList(_lands, 20);

      for (final chunk in chunks) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            theme: pw.ThemeData.withFont(base: arabicFont),
            build:
                (context) => pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Column(
                    children: [_buildPdfTable(chunk, arabicFont)],
                  ),
                ),
          ),
        );
      }

      await _savePdfToUserSelectedLocation(await pdf.save());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في إنشاء PDF: ${e.toString()}')),
      );
    }
  }

  List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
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

  pw.Widget _buildPdfTable(
    List<Map<String, dynamic>> lands,
    pw.Font arabicFont,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: pw.FlexColumnWidth(1), // السعر
        1: pw.FlexColumnWidth(2), // موقع الأرض
        2: pw.FlexColumnWidth(1), // المصروفات
        3: pw.FlexColumnWidth(1), // الصافي
        4: pw.FlexColumnWidth(1), // تاريخ الشراء
        5: pw.FlexColumnWidth(1), // البيع
        6: pw.FlexColumnWidth(1), // تاريخ البيع
        7: pw.FlexColumnWidth(1), // صافى الربح
      },
      children: [
        // Header Row
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildPdfHeaderCell('السعر', arabicFont),
            _buildPdfHeaderCell('موقع الأرض', arabicFont),
            _buildPdfHeaderCell('المصروفات', arabicFont),
            _buildPdfHeaderCell('الصافي', arabicFont),
            _buildPdfHeaderCell('تاريخ الشراء', arabicFont),
            _buildPdfHeaderCell('البيع', arabicFont),
            _buildPdfHeaderCell('تاريخ البيع', arabicFont),
            _buildPdfHeaderCell('صافى الربح', arabicFont),
          ],
        ),
        // Data Rows
        ...lands.map((land) {
          return pw.TableRow(
            children: [
              _buildPdfDataCell(
                _numberFormat.format(land['purchasePrice']),
                arabicFont,
              ),
              _buildPdfDataCell(land['location'], arabicFont),
              _buildPdfDataCell(
                _numberFormat.format(land['expenses']),
                arabicFont,
              ),
              _buildPdfDataCell(
                _numberFormat.format(land['total']),
                arabicFont,
              ),
              _buildPdfDataCell(land['purchaseDate'], arabicFont),
              _buildPdfDataCell(
                land['salePrice'] > 0
                    ? _numberFormat.format(land['salePrice'])
                    : '-',
                arabicFont,
              ),
              _buildPdfDataCell(land['saleDate'], arabicFont),
              _buildPdfDataCell(
                _numberFormat.format(land['netProfit']),
                arabicFont,
                color: land['netProfit'] > 0 ? PdfColors.green : PdfColors.red,
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  pw.Widget _buildPdfHeaderCell(String text, pw.Font arabicFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          font: arabicFont,
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _buildPdfDataCell(
    String text,
    pw.Font arabicFont, {
    PdfColor? color,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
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

  Future<void> _savePdfToUserSelectedLocation(Uint8List pdfBytes) async {
    try {
      // اختر المجلد
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory == null) {
        // المستخدم لغى
        return;
      }

      final filePath =
          '$selectedDirectory/${'تقرير الاراضى والعقارات المباعة'}.pdf';
      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم حفظ ملف PDF في: $filePath')));

      // افتح الملف بعد الحفظ
      // OpenFile.open(filePath);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحفظ: ${e.toString()}')),
      );
    }
  }
}
