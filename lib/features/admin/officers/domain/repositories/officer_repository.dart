import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/officer_entity.dart';

abstract class OfficerRepository {
  Future<({List<OfficerEntity> officers, Failure? failure})> getOfficers();
  Future<({bool success, Failure? failure})> addOfficer(OfficerEntity officer);
}
