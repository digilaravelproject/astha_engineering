import 'dart:io';

import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/officer_entity.dart';
import '../../domain/repositories/officer_repository.dart';
import '../datasources/officer_remote_datasource.dart';
import '../models/officer_model.dart';

class OfficerRepositoryImpl implements OfficerRepository {
  final OfficerRemoteDataSource remoteDataSource;

  OfficerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<OfficerListResult> getOfficers({
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.getOfficers(
        role: role,
        status: status,
        page: page,
        perPage: perPage,
      );
      return (
        officers: <OfficerEntity>[...res.officers],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        officers: <OfficerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        officers: <OfficerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<OfficerListResult> searchOfficers({
    required String query,
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.searchOfficers(
        query: query,
        role: role,
        status: status,
        page: page,
        perPage: perPage,
      );
      return (
        officers: <OfficerEntity>[...res.officers],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        officers: <OfficerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        officers: <OfficerEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({OfficerEntity? officer, Failure? failure})> getOfficerById(String id) async {
    try {
      final officer = await remoteDataSource.getOfficerById(id);
      return (officer: officer, failure: null);
    } on ServerException catch (e) {
      return (officer: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (officer: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({OfficerEntity? officer, String? message, Failure? failure})> addOfficer(
    OfficerEntity officer, {
    File? profileImage,
  }) async {
    try {
      final model = OfficerModel.fromEntity(officer);
      final res = await remoteDataSource.addOfficer(model, profileImage: profileImage);
      return (officer: res.officer, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (officer: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (officer: null, message: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({OfficerEntity? officer, String? message, Failure? failure})> updateOfficer(
    OfficerEntity officer,
  ) async {
    try {
      final model = OfficerModel.fromEntity(officer);
      final res = await remoteDataSource.updateOfficer(model);
      return (officer: res.officer, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (officer: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (officer: null, message: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({OfficerEntity? officer, String? message, Failure? failure})> updateOfficerImage({
    required String id,
    required File profileImage,
  }) async {
    try {
      final res = await remoteDataSource.updateOfficerImage(
        id: id,
        profileImage: profileImage,
      );
      return (officer: res.officer, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (officer: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (officer: null, message: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, String? message, Failure? failure})> deleteOfficer(String id) async {
    try {
      final message = await remoteDataSource.deleteOfficer(id);
      return (success: true, message: message, failure: null);
    } on ServerException catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.toString()));
    }
  }
}
