import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Edithomes extends StatefulWidget {
  const Edithomes({super.key});

  @override
  State<Edithomes> createState() => _EdithomesState();
}

class _EdithomesState extends State<Edithomes> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'قائمة العقارات',
          style: TextStyle(
            fontSize: 30,
            color: Colors.yellow,
            fontFamily: 'Amiri',
          ),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'ابحث باسم العقار...',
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
          ),
          Expanded(
            child: Column(
              children: [
                // Header
                Table(
                  border: TableBorder.all(color: Colors.black, width: 1),
                  columnWidths: {
                    0: const FixedColumnWidth(50.0),
                    1: const FlexColumnWidth(2.0),
                    2: const FixedColumnWidth(120.0),
                    3: const FixedColumnWidth(120.0),
                    4: const FixedColumnWidth(120.0),
                    5: const FixedColumnWidth(100.0),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.blueGrey[100]),
                      children: [
                        _buildHeaderCell("م"),
                        _buildHeaderCell("اسم العقار"),
                        _buildHeaderCell("النوع"),
                        _buildHeaderCell("عدد الوحدات"),
                        _buildHeaderCell("الموقع"),
                        _buildHeaderCell("الإجراءات"),
                      ],
                    ),
                  ],
                ),
                // Data
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream:
                        FirebaseFirestore.instance
                            .collection('added_homes')
                            .orderBy('timestamp', descending: false)
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text(
                            'لا توجد عقارات مسجلة بعد',
                            style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                          ),
                        );
                      }

                      var homes = snapshot.data!.docs;

                      if (_searchQuery.isNotEmpty) {
                        homes =
                            homes.where((home) {
                              final homeData =
                                  home.data() as Map<String, dynamic>;
                              final homeName =
                                  homeData['name']?.toString().toLowerCase() ??
                                  '';
                              return homeName.contains(_searchQuery);
                            }).toList();
                      }

                      return SingleChildScrollView(
                        child: Table(
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1,
                          ),
                          columnWidths: {
                            0: const FixedColumnWidth(50.0),
                            1: const FlexColumnWidth(2.0),
                            2: const FixedColumnWidth(120.0),
                            3: const FixedColumnWidth(120.0),
                            4: const FixedColumnWidth(120.0),
                            5: const FixedColumnWidth(100.0),
                          },
                          children:
                              homes.asMap().entries.map((entry) {
                                final index = entry.key;
                                final home = entry.value;
                                final homeData =
                                    home.data() as Map<String, dynamic>;

                                return TableRow(
                                  children: [
                                    _buildDataCell('${index + 1}'),
                                    _buildDataCell(
                                      homeData['name'] ?? 'غير معروف',
                                    ),
                                    _buildDataCell(
                                      homeData['type'] ?? 'غير معروف',
                                    ),
                                    _buildDataCell(
                                      homeData['units']?.toString() ?? '0',
                                    ),
                                    _buildDataCell(
                                      homeData['location'] ?? 'غير معروف',
                                    ),
                                    _buildActionsCell(home, context),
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
    );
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
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Amiri',
            ),
          ),
        ),
      ),
    );
  }

  TableCell _buildActionsCell(DocumentSnapshot home, BuildContext context) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 18),
                onPressed: () => _showEditDialog(context, home),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                onPressed: () => _confirmDeleteHome(context, home),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final nameController = TextEditingController(text: data['name']);
    final typeController = TextEditingController(text: data['type']);
    final unitsController = TextEditingController(
      text: data['units'].toString(),
    );
    final locationController = TextEditingController(text: data['location']);

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text(
              'تعديل بيانات العقار',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم العقار',
                      labelStyle: TextStyle(fontFamily: 'Amiri'),
                    ),
                    textAlign: TextAlign.right,
                  ),
                  TextField(
                    controller: typeController,
                    decoration: const InputDecoration(
                      labelText: 'نوع العقار',
                      labelStyle: TextStyle(fontFamily: 'Amiri'),
                    ),
                    textAlign: TextAlign.right,
                  ),
                  TextField(
                    controller: unitsController,
                    decoration: const InputDecoration(
                      labelText: 'عدد الوحدات',
                      labelStyle: TextStyle(fontFamily: 'Amiri'),
                    ),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                  ),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'الموقع',
                      labelStyle: TextStyle(fontFamily: 'Amiri'),
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceAround,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'إلغاء',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 18,
                    color: Colors.blue,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  await doc.reference.update({
                    'name': nameController.text,
                    'type': typeController.text,
                    'units': int.tryParse(unitsController.text) ?? 0,
                    'location': locationController.text,
                  });
                  Navigator.pop(context);
                },
                child: const Text(
                  'حفظ التعديلات',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteHome(
    BuildContext context,
    DocumentSnapshot home,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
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
                      'هل أنت متأكد من رغبتك في حذف هذا العقار؟',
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
                      textAlign: TextAlign.center,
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
          ),
    );

    if (confirmed == true) {
      await _deleteHome(home);
    }
  }

  Future<void> _deleteHome(DocumentSnapshot home) async {
    try {
      await home.reference.delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم حذف العقار بنجاح',
            style: TextStyle(fontFamily: 'Amiri'),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'خطأ في حذف العقار: $e',
            style: const TextStyle(fontFamily: 'Amiri'),
          ),
        ),
      );
    }
  }
}
