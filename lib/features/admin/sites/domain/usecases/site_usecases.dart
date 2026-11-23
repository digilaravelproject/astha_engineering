import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/site_entity.dart';
import '../repositories/site_repository.dart';

class GetSitesUseCase {
  final SiteRepository repository;
  GetSitesUseCase(this.repository);

  Future<({List<SiteEntity> sites, Failure? failure})> call() async {
    return await repository.getSites();
  }
}

class AddSiteUseCase {
  final SiteRepository repository;
  AddSiteUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(SiteEntity site) async {
    return await repository.addSite(site);
  }
}
