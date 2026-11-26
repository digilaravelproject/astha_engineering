import '../../domain/entities/inspection_entity.dart';

class InspectionModel extends InspectionEntity {
  const InspectionModel({
    required super.id,
    required super.inspectionCode,
    required super.equipmentId,
    required super.equipmentName,
    super.equipmentTypeId = 'TOWER_CRANE_LUFFING_CRANE',
    required super.siteId,
    required super.siteName,
    required super.customerId,
    required super.customerName,
    required super.officerId,
    required super.officerName,
    required super.scheduledDate,
    super.completedDate,
    required super.status,
    required super.condition,
    super.remarks,
    super.summary,
    super.isCritical,
    super.photos,
    super.measurements,
    super.customerRepName,
    super.customerRepPhone,
    super.signatureUrl,
    super.pdfReportUrl,
  });

  factory InspectionModel.fromJson(Map<String, dynamic> json) {
    return InspectionModel(
      id: json['id'] as String? ?? '',
      inspectionCode: json['inspection_code'] as String? ?? '',
      equipmentId: json['equipment_id'] as String? ?? '',
      equipmentName: json['equipment_name'] as String? ?? '',
      equipmentTypeId: json['equipment_type_id'] as String? ?? 'TOWER_CRANE_LUFFING_CRANE',
      siteId: json['site_id'] as String? ?? '',
      siteName: json['site_name'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      officerId: json['officer_id'] as String? ?? '',
      officerName: json['officer_name'] as String? ?? '',
      scheduledDate: json['scheduled_date'] as String? ?? '',
      completedDate: json['completed_date'] as String?,
      status: json['status'] as String? ?? 'Pending',
      condition: json['condition'] as String? ?? 'Operational',
      remarks: json['remarks'] as String?,
      summary: json['summary'] as String?,
      isCritical: json['is_critical'] as bool? ?? false,
      photos: (json['photos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      measurements: (json['measurements'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          {},
      customerRepName: json['customer_rep_name'] as String?,
      customerRepPhone: json['customer_rep_phone'] as String?,
      signatureUrl: json['signature_url'] as String?,
      pdfReportUrl: json['pdf_report_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inspection_code': inspectionCode,
      'equipment_id': equipmentId,
      'equipment_name': equipmentName,
      'equipment_type_id': equipmentTypeId,
      'site_id': siteId,
      'site_name': siteName,
      'customer_id': customerId,
      'customer_name': customerName,
      'officer_id': officerId,
      'officer_name': officerName,
      'scheduled_date': scheduledDate,
      'completed_date': completedDate,
      'status': status,
      'condition': condition,
      'remarks': remarks,
      'summary': summary,
      'is_critical': isCritical,
      'photos': photos,
      'measurements': measurements,
      'customer_rep_name': customerRepName,
      'customer_rep_phone': customerRepPhone,
      'signature_url': signatureUrl,
      'pdf_report_url': pdfReportUrl,
    };
  }
}
