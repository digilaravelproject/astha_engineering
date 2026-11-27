import 'dart:io';

import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/officer_entity.dart';

typedef OfficerListResult = ({
  List<OfficerEntity> officers,
  int currentPage,
  int lastPage,
  int total,
  Failure? failure,
});

abstract class OfficerRepository {
  Future<OfficerListResult> getOfficers({
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<OfficerListResult> searchOfficers({
    required String query,
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<({OfficerEntity? officer, Failure? failure})> getOfficerById(String id);

  Future<({OfficerEntity? officer, String? message, Failure? failure})> addOfficer(
    OfficerEntity officer, {
    File? profileImage,
  });

  Future<({OfficerEntity? officer, String? message, Failure? failure})> updateOfficer(
    OfficerEntity officer,
  );

  Future<({OfficerEntity? officer, String? message, Failure? failure})> updateOfficerImage({
    required String id,
    required File profileImage,
  });

  Future<({bool success, String? message, Failure? failure})> deleteOfficer(String id);
}
