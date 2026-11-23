import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/site_entity.dart';
import '../../domain/repositories/site_repository.dart';
import '../datasources/site_remote_datasource.dart';
import '../models/site_model.dart';

class SiteRepositoryImpl implements SiteRepository {
  final SiteRemoteDataSource remoteDataSource;

  SiteRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<SiteEntity> sites, Failure? failure})> getSites() async {
    try {
      final res = await remoteDataSource.getSites();
      return (sites: <SiteEntity>[...res], failure: null);
    } catch (e) {
      return (sites: <SiteEntity>[], failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> addSite(SiteEntity site) async {
    try {
      final model = SiteModel(
        id: site.id,
        name: site.name,
        customerId: site.customerId,
        customerName: site.customerName,
        address: site.address,
        state: site.state,
        totalEquipment: site.totalEquipment,
        status: site.status,
        latitude: site.latitude,
        longitude: site.longitude,
      );
      final res = await remoteDataSource.addSite(model);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }
}
