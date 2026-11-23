import 'package:equatable/equatable.dart';

class ReportEntity extends Equatable {
  final String id;
  final String reportCode;
  final String inspectionId;
  final String equipmentName;
  final String siteName;
  final String customerName;
  final String officerName;
  final String generatedDate;
  final String status; // Approved, Generated, Pending Review
  final String fileSize;
  final String pdfUrl;

  const ReportEntity({
    required this.id,
    required this.reportCode,
    required this.inspectionId,
    required this.equipmentName,
    required this.siteName,
    required this.customerName,
    required this.officerName,
    required this.generatedDate,
    required this.status,
    required this.fileSize,
    required this.pdfUrl,
  });

  @override
  List<Object?> get props => [
        id,
        reportCode,
        inspectionId,
        equipmentName,
        siteName,
        customerName,
        officerName,
        generatedDate,
        status,
        fileSize,
        pdfUrl,
      ];
}
