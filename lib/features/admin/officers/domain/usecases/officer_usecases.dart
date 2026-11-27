import 'dart:io';

import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/officer_entity.dart';
import '../repositories/officer_repository.dart';

class GetOfficersUseCase {
  final OfficerRepository repository;
  GetOfficersUseCase(this.repository);

  Future<OfficerListResult> call({
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.getOfficers(
      role: role,
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

class SearchOfficersUseCase {
  final OfficerRepository repository;
  SearchOfficersUseCase(this.repository);

  Future<OfficerListResult> call({
    required String query,
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.searchOfficers(
      query: query,
      role: role,
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

class GetOfficerByIdUseCase {
  final OfficerRepository repository;
  GetOfficerByIdUseCase(this.repository);

  Future<({OfficerEntity? officer, Failure? failure})> call(String id) {
    return repository.getOfficerById(id);
  }
}

class AddOfficerUseCase {
  final OfficerRepository repository;
  AddOfficerUseCase(this.repository);

  Future<({OfficerEntity? officer, String? message, Failure? failure})> call(
    OfficerEntity officer, {
    File? profileImage,
  }) {
    return repository.addOfficer(officer, profileImage: profileImage);
  }
}

class UpdateOfficerUseCase {
  final OfficerRepository repository;
  UpdateOfficerUseCase(this.repository);

  Future<({OfficerEntity? officer, String? message, Failure? failure})> call(
    OfficerEntity officer,
  ) {
    return repository.updateOfficer(officer);
  }
}

class UpdateOfficerImageUseCase {
  final OfficerRepository repository;
  UpdateOfficerImageUseCase(this.repository);

  Future<({OfficerEntity? officer, String? message, Failure? failure})> call({
    required String id,
    required File profileImage,
  }) {
    return repository.updateOfficerImage(id: id, profileImage: profileImage);
  }
}

class DeleteOfficerUseCase {
  final OfficerRepository repository;
  DeleteOfficerUseCase(this.repository);

  Future<({bool success, String? message, Failure? failure})> call(String id) {
    return repository.deleteOfficer(id);
  }
}
