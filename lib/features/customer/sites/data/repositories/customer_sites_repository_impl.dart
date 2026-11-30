import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import '../../domain/repositories/customer_sites_repository.dart';
import '../datasources/customer_sites_remote_datasource.dart';

class CustomerSitesRepositoryImpl implements CustomerSitesRepository {
  final CustomerSitesRemoteDataSource remoteDataSource;

  CustomerSitesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PaginatedMySitesResult> getMySites({
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await remoteDataSource.getMySites(
      page: page,
      perPage: perPage,
    );
    return (
      sites: response.sites,
      currentPage: response.currentPage,
      lastPage: response.lastPage,
      total: response.total,
    );
  }

  @override
  Future<SiteEntity> getMySiteById(String id) {
    return remoteDataSource.getMySiteById(id);
  }
}
