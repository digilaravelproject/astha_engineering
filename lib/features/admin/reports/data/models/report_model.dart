import '../../domain/entities/report_entity.dart';

class ReportModel extends ReportEntity {
  const ReportModel({
    required super.id,
    required super.reportCode,
    required super.inspectionId,
    required super.equipmentName,
    required super.siteName,
    required super.customerName,
    required super.officerName,
    required super.generatedDate,
    required super.status,
    required super.fileSize,
    required super.pdfUrl,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as String? ?? '',
      reportCode: json['report_code'] as String? ?? '',
      inspectionId: json['inspection_id'] as String? ?? '',
      equipmentName: json['equipment_name'] as String? ?? '',
      siteName: json['site_name'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      officerName: json['officer_name'] as String? ?? '',
      generatedDate: json['generated_date'] as String? ?? '',
      status: json['status'] as String? ?? 'Generated',
      fileSize: json['file_size'] as String? ?? '1.2 MB',
      pdfUrl: json['pdf_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_code': reportCode,
      'inspection_id': inspectionId,
      'equipment_name': equipmentName,
      'site_name': siteName,
      'customer_name': customerName,
      'officer_name': officerName,
      'generated_date': generatedDate,
      'status': status,
      'file_size': fileSize,
      'pdf_url': pdfUrl,
    };
  }
}
