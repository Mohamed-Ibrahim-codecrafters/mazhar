import 'package:pdf/pdf.dart';

enum ReportType {
  availableCars,
  cashOperations,
  installmentCustomers,
  expiredInstallments,
  graceCustomers,
  expiredGrace,
  houseExpenses,
  salary,
  loans,
  showroomAccount,
  soldCars,
  soldHomes,
  soldIds,
  soldPhones,
  summary,
}

// 2. Class منفصل
class ReportInfo {
  final ReportType type;
  final String name;
  final String arabicName;
  final String collectionName;
  final String? subCollectionName;
  final String headerTitle;
  final PdfColor color;

  ReportInfo({
    required this.type,
    required this.name,
    required this.arabicName,
    required this.collectionName,
    this.subCollectionName,
    required this.headerTitle,
    this.color = PdfColors.blue,
  });
}
