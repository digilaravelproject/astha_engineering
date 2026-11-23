import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/site_entity.dart';

abstract class SiteRepository {
  Future<({List<SiteEntity> sites, Failure? failure})> getSites();
  Future<({bool success, Failure? failure})> addSite(SiteEntity site);
}
