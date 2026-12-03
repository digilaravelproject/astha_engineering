import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/inspection_entity.dart';
import '../../domain/repositories/inspection_repository.dart';
import '../datasources/inspection_remote_datasource.dart';
import '../models/inspection_model.dart';

class InspectionRepositoryImpl implements InspectionRepository {
  final InspectionRemoteDataSource remoteDataSource;

  InspectionRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<InspectionEntity> inspections, Failure? failure})> getInspections() async {
    try {
      final res = await remoteDataSource.getInspections();
      return (inspections: <InspectionEntity>[...res], failure: null);
    } catch (e) {
      return (inspections: <InspectionEntity>[], failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> assignInspection(InspectionEntity inspection) async {
    try {
      final model = InspectionModel(
        id: inspection.id,
        inspectionCode: inspection.inspectionCode,
        equipmentId: inspection.equipmentId,
        equipmentName: inspection.equipmentName,
        equipmentTypeId: inspection.equipmentTypeId,
        siteId: inspection.siteId,
        siteName: inspection.siteName,
        customerId: inspection.customerId,
        customerName: inspection.customerName,
        officerId: inspection.officerId,
        officerName: inspection.officerName,
        scheduledDate: inspection.scheduledDate,
        completedDate: inspection.completedDate,
        status: inspection.status,
        condition: inspection.condition,
        remarks: inspection.remarks,
        summary: inspection.summary,
        isCritical: inspection.isCritical,
        photos: inspection.photos,
        measurements: inspection.measurements,
        customerRepName: inspection.customerRepName,
        customerRepPhone: inspection.customerRepPhone,
        signatureUrl: inspection.signatureUrl,
        pdfReportUrl: inspection.pdfReportUrl,
      );
      final res = await remoteDataSource.assignInspection(model);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> rescheduleInspection(String inspectionId, String newDate) async {
    try {
      final res = await remoteDataSource.rescheduleInspection(inspectionId, newDate);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }
}
