import 'package:equatable/equatable.dart';

class InspectionEntity extends Equatable {
  final String id;
  final String inspectionCode;
  final String equipmentId;
  final String equipmentName;
  final String equipmentTypeId; // TOWER_CRANE_LUFFING_CRANE, PASSENGER_MATERIAL_HOIST, ROPE_SUSPENDED_PLATFORM_CRADLES
  final String siteId;
  final String siteName;
  final String customerId;
  final String customerName;
  final String officerId;
  final String officerName;
  final String scheduledDate;
  final String? completedDate;
  final String status; // Pending, In Progress, Completed, Overdue, Rescheduled
  final String condition; // Operational, Needs Repair, Critical
  final String? remarks;
  final String? summary;
  final bool isCritical;
  final List<String> photos;
  final Map<String, String> measurements;
  final String? customerRepName;
  final String? customerRepPhone;
  final String? signatureUrl;
  final String? pdfReportUrl;

  const InspectionEntity({
    required this.id,
    required this.inspectionCode,
    required this.equipmentId,
    required this.equipmentName,
    this.equipmentTypeId = 'TOWER_CRANE_LUFFING_CRANE',
    required this.siteId,
    required this.siteName,
    required this.customerId,
    required this.customerName,
    required this.officerId,
    required this.officerName,
    required this.scheduledDate,
    this.completedDate,
    required this.status,
    required this.condition,
    this.remarks,
    this.summary,
    this.isCritical = false,
    this.photos = const [],
    this.measurements = const {},
    this.customerRepName,
    this.customerRepPhone,
    this.signatureUrl,
    this.pdfReportUrl,
  });

  @override
  List<Object?> get props => [
        id,
        inspectionCode,
        equipmentId,
        equipmentName,
        equipmentTypeId,
        siteId,
        siteName,
        customerId,
        customerName,
        officerId,
        officerName,
        scheduledDate,
        completedDate,
        status,
        condition,
        remarks,
        summary,
        isCritical,
        photos,
        measurements,
        customerRepName,
        customerRepPhone,
        signatureUrl,
        pdfReportUrl,
      ];
}
