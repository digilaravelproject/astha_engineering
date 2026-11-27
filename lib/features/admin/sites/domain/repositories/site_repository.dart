import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/site_entity.dart';
import '../entities/state_entity.dart';

typedef SiteListResult = ({
  List<SiteEntity> sites,
  int currentPage,
  int lastPage,
  int total,
  Failure? failure,
});

abstract class SiteRepository {
  Future<SiteListResult> getSites({
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<SiteListResult> searchSites({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<({SiteEntity? site, Failure? failure})> getSiteById(String id);

  Future<({SiteEntity? site, String? message, Failure? failure})> addSite(
    SiteEntity site,
  );

  Future<({SiteEntity? site, String? message, Failure? failure})> updateSite(
    SiteEntity site,
  );

  Future<({bool success, String? message, Failure? failure})> deleteSite(
    String id,
  );

  Future<({List<StateEntity> states, Failure? failure})> getStates();
}
