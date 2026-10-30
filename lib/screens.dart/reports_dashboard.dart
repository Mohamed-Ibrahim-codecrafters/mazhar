import 'package:flutter/material.dart';
import 'package:su_hesapey25/screens.dart/models/report_models.dart';
import 'package:su_hesapey25/screens.dart/pdf_reports_service.dart';

class IReportsDashboard extends StatefulWidget {
  const IReportsDashboard({super.key});

  @override
  _IReportsDashboardState createState() => _IReportsDashboardState();
}

class _IReportsDashboardState extends State<IReportsDashboard> {
  final Map<ReportType, bool> _selectedReports = {};
  bool _isGenerating = false;
  int _currentProgress = 0;
  int _totalReports = 0;
  String _currentReportName = '';
  List<ReportInfo> _availableReports = [];

  @override
  void initState() {
    super.initState();
    _initializeReports();
  }

  void _initializeReports() {
    _availableReports = PdfReportsService.allReports;
    for (final report in _availableReports) {
      _selectedReports[report.type] = true;
    }
  }

  Future<void> _generateSelectedReports() async {
    setState(() {
      _isGenerating = true;
      _currentProgress = 0;
      _totalReports = _selectedReports.values.where((v) => v).length;
    });

    try {
      final selectedReports =
          _availableReports
              .where((report) => _selectedReports[report.type] ?? false)
              .toList();

      final results = await PdfReportsService.generateAllReports(
        selectedReports,
        context,
        onProgress: (progress, total, reportName) {
          setState(() {
            _currentProgress = progress;
            _currentReportName = reportName;
          });
        },
      );

      await PdfReportsService.saveAllReports(results);
      _showSuccessDialog(selectedReports.length);
    } catch (e) {
      _showErrorDialog(e.toString());
    } finally {
      setState(() => _isGenerating = false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '📊 لوحة التقارير',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        centerTitle: true,
        leading: BackButton(color: Colors.deepPurple),
      ),
      body: _buildMainContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isGenerating ? null : _generateSelectedReports,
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
                : const Icon(Icons.play_arrow),
        label:
            _isGenerating
                ? const Text('جاري الإنشاء...')
                : Text(
                  'إنشاء التقارير (${_selectedReports.values.where((v) => v).length})',
                ),
        backgroundColor: _isGenerating ? Colors.grey : Colors.blue,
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
        subtitle: Text(
          report.collectionName,
          style: const TextStyle(fontSize: 12),
        ),
        value: _selectedReports[report.type] ?? false,
        onChanged: (value) {
          setState(() {
            _selectedReports[report.type] = value ?? false;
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
              '${report.type.index + 1}',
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
    // تحويل PdfColor إلى Color
    if (pdfColor.toString().contains('blue')) return Colors.blue;
    if (pdfColor.toString().contains('green')) return Colors.green;
    if (pdfColor.toString().contains('red')) return Colors.red;
    if (pdfColor.toString().contains('orange')) return Colors.orange;
    if (pdfColor.toString().contains('purple')) return Colors.purple;
    if (pdfColor.toString().contains('brown')) return Colors.brown;
    if (pdfColor.toString().contains('teal')) return Colors.teal;
    if (pdfColor.toString().contains('pink')) return Colors.pink;
    if (pdfColor.toString().contains('deepPurple')) return Colors.deepPurple;
    if (pdfColor.toString().contains('deepOrange')) return Colors.deepOrange;
    if (pdfColor.toString().contains('indigo')) return Colors.indigo;
    return Colors.grey;
  }

  void _selectAllReports() {
    setState(() {
      for (final report in _availableReports) {
        _selectedReports[report.type] = true;
      }
    });
  }

  void _deselectAllReports() {
    setState(() {
      for (final report in _availableReports) {
        _selectedReports[report.type] = false;
      }
    });
  }
}
