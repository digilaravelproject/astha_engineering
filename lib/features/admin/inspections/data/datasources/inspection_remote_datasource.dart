import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import '../models/inspection_model.dart';

abstract class InspectionRemoteDataSource {
  Future<List<InspectionModel>> getInspections();
  Future<bool> assignInspection(InspectionModel inspection);
  Future<bool> rescheduleInspection(String inspectionId, String newDate);
}

class InspectionRemoteDataSourceImpl implements InspectionRemoteDataSource {
  final ApiClient apiClient;

  InspectionRemoteDataSourceImpl({required this.apiClient});

  final List<InspectionModel> _inspections = [
    const InspectionModel(
      id: 'INSP-892',
      inspectionCode: 'AE-INSP-892',
      equipmentId: 'EQ-1042',
      equipmentName: 'Rotary Screw Compressor',
      siteId: 'SITE-001',
      siteName: 'Jamshedpur Plant B',
      customerId: 'CUST-001',
      customerName: 'Tata Steel Systems',
      officerId: 'OFF-018',
      officerName: 'Rajesh Nair',
      scheduledDate: '25 Nov 2026',
      status: 'Pending',
      condition: 'Good',
      remarks: 'Quarterly scheduled check for vibration and pressure seals.',
      summary: '3 pressure vessels and air filter assembly queued for inspection.',
      isCritical: false,
    ),
    const InspectionModel(
      id: 'INSP-881',
      inspectionCode: 'AE-INSP-881',
      equipmentId: 'EQ-1043',
      equipmentName: 'High-Pressure Steam Boiler',
      siteId: 'SITE-003',
      siteName: 'Hazira Boiler Bay 4',
      customerId: 'CUST-003',
      customerName: 'Larsen & Toubro Heavy Engg.',
      officerId: 'OFF-004',
      officerName: 'Priya Deshpande',
      scheduledDate: '21 Nov 2026',
      completedDate: '21 Nov 2026',
      status: 'Completed',
      condition: 'Operational',
      remarks: 'Steam pressure calibrated at 24.2 kg/cm². Safety valves tested.',
      summary: 'All parameters conform to IBR 1950 standards.',
      isCritical: false,
      pdfReportUrl: 'https://reports.asthaengineering.com/pdf/RPT-2026-881.pdf',
    ),
    const InspectionModel(
      id: 'INSP-904',
      inspectionCode: 'AE-INSP-904',
      equipmentId: 'EQ-1045',
      equipmentName: 'Hydraulic Press 500T',
      siteId: 'SITE-004',
      siteName: 'Haridwar Turbine Shop',
      customerId: 'CUST-002',
      customerName: 'Bharat Heavy Electricals Ltd. (BHEL)',
      officerId: 'OFF-012',
      officerName: 'Amit Verma',
      scheduledDate: '24 Nov 2026',
      status: 'Pending',
      condition: 'Critical',
      remarks: 'Urgent hydraulic fluid pressure drop reported. Piston seal replacement needed.',
      summary: 'Critical alert dispatched to field officer.',
      isCritical: true,
    ),
  ];

  @override
  Future<List<InspectionModel>> getInspections() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _inspections;
  }

  @override
  Future<bool> assignInspection(InspectionModel inspection) async {
    final payload = <String, dynamic>{
      'audit_type': inspection.equipmentTypeId.toString(),
      'customer_id': int.tryParse(inspection.customerId) ?? inspection.customerId,
      'site_id': int.tryParse(inspection.siteId) ?? inspection.siteId,
      'equipment_id':
          int.tryParse(inspection.equipmentId) ?? inspection.equipmentId,
      'inspector_id': int.tryParse(inspection.officerId) ?? inspection.officerId,
      'scheduled_at': inspection.scheduledDate,
      if (inspection.remarks != null && inspection.remarks!.isNotEmpty)
        'notes': inspection.remarks,
    };

    final response = await apiClient.post(
      ApiEndpoints.adminInspectionAssign,
      data: payload,
    );
    return response.isSuccess;
  }

  @override
  Future<bool> rescheduleInspection(String inspectionId, String newDate) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _inspections.indexWhere((i) => i.id == inspectionId);
    if (index != -1) {
      final old = _inspections[index];
      _inspections[index] = InspectionModel(
        id: old.id,
        inspectionCode: old.inspectionCode,
        equipmentId: old.equipmentId,
        equipmentName: old.equipmentName,
        siteId: old.siteId,
        siteName: old.siteName,
        customerId: old.customerId,
        customerName: old.customerName,
        officerId: old.officerId,
        officerName: old.officerName,
        scheduledDate: newDate,
        status: 'Rescheduled',
        condition: old.condition,
        remarks: old.remarks,
        summary: old.summary,
      );
    }
    return true;
  }
}
