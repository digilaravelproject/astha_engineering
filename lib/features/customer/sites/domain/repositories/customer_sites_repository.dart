import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';

typedef PaginatedMySitesResult = ({
  List<SiteEntity> sites,
  int currentPage,
  int lastPage,
  int total,
});

abstract class CustomerSitesRepository {
  Future<PaginatedMySitesResult> getMySites({int page = 1, int perPage = 15});

  Future<SiteEntity> getMySiteById(String id);
}
