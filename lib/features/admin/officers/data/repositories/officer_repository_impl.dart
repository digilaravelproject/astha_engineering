import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/officer_entity.dart';
import '../../domain/repositories/officer_repository.dart';
import '../datasources/officer_remote_datasource.dart';
import '../models/officer_model.dart';

class OfficerRepositoryImpl implements OfficerRepository {
  final OfficerRemoteDataSource remoteDataSource;

  OfficerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<OfficerEntity> officers, Failure? failure})> getOfficers() async {
    try {
      final res = await remoteDataSource.getOfficers();
      return (officers: <OfficerEntity>[...res], failure: null);
    } catch (e) {
      return (officers: <OfficerEntity>[], failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> addOfficer(OfficerEntity officer) async {
    try {
      final model = OfficerModel(
        id: officer.id,
        name: officer.name,
        officerCode: officer.officerCode,
        email: officer.email,
        phone: officer.phone,
        avatarUrl: officer.avatarUrl,
        activeInspectionsCount: officer.activeInspectionsCount,
        completedCount: officer.completedCount,
        status: officer.status,
      );
      final res = await remoteDataSource.addOfficer(model);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }
}
