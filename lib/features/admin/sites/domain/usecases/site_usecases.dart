import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/site_entity.dart';
import '../entities/state_entity.dart';
import '../repositories/site_repository.dart';

class GetSitesUseCase {
  final SiteRepository repository;
  GetSitesUseCase(this.repository);

  Future<SiteListResult> call({
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.getSites(
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

class SearchSitesUseCase {
  final SiteRepository repository;
  SearchSitesUseCase(this.repository);

  Future<SiteListResult> call({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return repository.searchSites(
      query: query,
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

class GetSiteByIdUseCase {
  final SiteRepository repository;
  GetSiteByIdUseCase(this.repository);

  Future<({SiteEntity? site, Failure? failure})> call(String id) {
    return repository.getSiteById(id);
  }
}

class AddSiteUseCase {
  final SiteRepository repository;
  AddSiteUseCase(this.repository);

  Future<({SiteEntity? site, String? message, Failure? failure})> call(
    SiteEntity site,
  ) {
    return repository.addSite(site);
  }
}

class UpdateSiteUseCase {
  final SiteRepository repository;
  UpdateSiteUseCase(this.repository);

  Future<({SiteEntity? site, String? message, Failure? failure})> call(
    SiteEntity site,
  ) {
    return repository.updateSite(site);
  }
}

class DeleteSiteUseCase {
  final SiteRepository repository;
  DeleteSiteUseCase(this.repository);

  Future<({bool success, String? message, Failure? failure})> call(String id) {
    return repository.deleteSite(id);
  }
}

class GetStatesUseCase {
  final SiteRepository repository;
  GetStatesUseCase(this.repository);

  Future<({List<StateEntity> states, Failure? failure})> call() {
    return repository.getStates();
  }
}
