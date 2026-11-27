import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/site_entity.dart';
import '../../domain/entities/state_entity.dart';
import '../../domain/repositories/site_repository.dart';
import '../datasources/site_remote_datasource.dart';
import '../models/site_model.dart';

class SiteRepositoryImpl implements SiteRepository {
  final SiteRemoteDataSource remoteDataSource;

  SiteRepositoryImpl({required this.remoteDataSource});

  @override
  Future<SiteListResult> getSites({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.getSites(
        status: status,
        page: page,
        perPage: perPage,
      );
      return (
        sites: <SiteEntity>[...res.sites],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        sites: <SiteEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        sites: <SiteEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<SiteListResult> searchSites({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.searchSites(
        query: query,
        status: status,
        page: page,
        perPage: perPage,
      );
      return (
        sites: <SiteEntity>[...res.sites],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        sites: <SiteEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        sites: <SiteEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({SiteEntity? site, Failure? failure})> getSiteById(String id) async {
    try {
      final site = await remoteDataSource.getSiteById(id);
      return (site: site, failure: null);
    } on ServerException catch (e) {
      return (site: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (site: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({SiteEntity? site, String? message, Failure? failure})> addSite(
    SiteEntity site,
  ) async {
    try {
      final model = SiteModel.fromEntity(site);
      final res = await remoteDataSource.addSite(model);
      return (site: res.site, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (site: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (site: null, message: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({SiteEntity? site, String? message, Failure? failure})> updateSite(
    SiteEntity site,
  ) async {
    try {
      final model = SiteModel.fromEntity(site);
      final res = await remoteDataSource.updateSite(model);
      return (site: res.site, message: res.message, failure: null);
    } on ServerException catch (e) {
      return (site: null, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (site: null, message: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, String? message, Failure? failure})> deleteSite(
    String id,
  ) async {
    try {
      final message = await remoteDataSource.deleteSite(id);
      return (success: true, message: message, failure: null);
    } on ServerException catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({List<StateEntity> states, Failure? failure})> getStates() async {
    try {
      final res = await remoteDataSource.getStates();
      return (states: <StateEntity>[...res], failure: null);
    } on ServerException catch (e) {
      return (states: <StateEntity>[], failure: ServerFailure(e.message));
    } catch (e) {
      return (states: <StateEntity>[], failure: ServerFailure(e.toString()));
    }
  }
}
