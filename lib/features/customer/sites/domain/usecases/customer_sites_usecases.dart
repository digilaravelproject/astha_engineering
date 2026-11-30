import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import '../repositories/customer_sites_repository.dart';

class GetMySitesUseCase {
  final CustomerSitesRepository repository;

  GetMySitesUseCase(this.repository);

  Future<PaginatedMySitesResult> call({int page = 1, int perPage = 15}) {
    return repository.getMySites(page: page, perPage: perPage);
  }
}

class GetMySiteByIdUseCase {
  final CustomerSitesRepository repository;

  GetMySiteByIdUseCase(this.repository);

  Future<SiteEntity> call(String id) {
    return repository.getMySiteById(id);
  }
}
