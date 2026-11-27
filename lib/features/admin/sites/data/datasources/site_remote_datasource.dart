import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';

import '../models/site_model.dart';
import '../models/state_model.dart';

typedef PaginatedSitesResponse = ({
  List<SiteModel> sites,
  int currentPage,
  int lastPage,
  int total,
});

abstract class SiteRemoteDataSource {
  Future<PaginatedSitesResponse> getSites({
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<PaginatedSitesResponse> searchSites({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<SiteModel> getSiteById(String id);

  Future<({SiteModel site, String message})> addSite(SiteModel site);

  Future<({SiteModel site, String message})> updateSite(SiteModel site);

  Future<String> deleteSite(String id);

  Future<List<StateModel>> getStates();
}

class SiteRemoteDataSourceImpl implements SiteRemoteDataSource {
  final ApiClient apiClient;

  SiteRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedSitesResponse> getSites({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    final queryParameters = <String, dynamic>{
      if (status != null && status.isNotEmpty) 'status': status,
      'per_page': perPage,
      'page': page,
    };

    final response = await apiClient.get(
      ApiEndpoints.adminSiteList,
      queryParameters: queryParameters,
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<PaginatedSitesResponse> searchSites({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    final queryParameters = <String, dynamic>{
      'q': query.trim(),
      if (status != null && status.isNotEmpty) 'status': status,
      'per_page': perPage,
      'page': page,
    };

    final response = await apiClient.get(
      ApiEndpoints.adminSiteSearch,
      queryParameters: queryParameters,
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<SiteModel> getSiteById(String id) async {
    final response = await apiClient.get(ApiEndpoints.adminSiteDetails(id));
    _ensureSuccess(response);
    return _parseSingleSite(response.body);
  }

  @override
  Future<({SiteModel site, String message})> addSite(SiteModel site) async {
    final response = await apiClient.post(
      ApiEndpoints.adminSiteAdd,
      data: site.toApiJson(includeCustomerId: true),
    );
    _ensureSuccess(response);
    return (
      site: _parseSingleSite(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Site created successfully.',
    );
  }

  @override
  Future<({SiteModel site, String message})> updateSite(SiteModel site) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminSiteUpdate(site.id),
      data: site.toApiJson(includeCustomerId: true),
    );
    _ensureSuccess(response);
    return (
      site: _parseSingleSite(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Site updated successfully.',
    );
  }

  @override
  Future<String> deleteSite(String id) async {
    final response = await apiClient.delete(ApiEndpoints.adminSiteDelete(id));
    _ensureSuccess(response);
    return response.message.isNotEmpty
        ? response.message
        : 'Site deleted successfully.';
  }

  @override
  Future<List<StateModel>> getStates() async {
    final response = await apiClient.get(ApiEndpoints.states);
    _ensureSuccess(response);

    final body = response.body;
    if (body is List) {
      return body
          .whereType<Map>()
          .map((e) => StateModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (body is Map && body['data'] is List) {
      return (body['data'] as List)
          .whereType<Map>()
          .map((e) => StateModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return <StateModel>[];
  }

  void _ensureSuccess(ResponseModel response) {
    if (!response.isSuccess) {
      final detailMsg = (response.errors != null && response.errors!.isNotEmpty)
          ? response.errors!.first.message
          : null;
      throw ServerException(
        message: (detailMsg != null && detailMsg.isNotEmpty)
            ? detailMsg
            : response.message,
        statusCode: response.statusCode,
      );
    }
  }

  PaginatedSitesResponse _parsePaginated(
    dynamic body, {
    required int defaultPage,
  }) {
    if (body is List) {
      final list = body
          .whereType<Map>()
          .map((e) => SiteModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return (
        sites: list,
        currentPage: defaultPage,
        lastPage: defaultPage,
        total: list.length,
      );
    }

    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      final rawItems = map['data'];
      final items = rawItems is List
          ? rawItems
              .whereType<Map>()
              .map((e) => SiteModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <SiteModel>[];

      final currentPage = _toInt(map['current_page'], fallback: defaultPage);
      final rawLastPage = _toInt(map['last_page'], fallback: currentPage);
      final hasNextUrl = map['next_page_url'] != null &&
          map['next_page_url'].toString().trim().isNotEmpty;
      final lastPage = hasNextUrl && rawLastPage <= currentPage
          ? currentPage + 1
          : (rawLastPage < currentPage ? currentPage : rawLastPage);
      final total = _toInt(map['total'], fallback: items.length);

      return (
        sites: items,
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
      );
    }

    return (
      sites: <SiteModel>[],
      currentPage: defaultPage,
      lastPage: defaultPage,
      total: 0,
    );
  }

  SiteModel _parseSingleSite(dynamic body) {
    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      final inner = map['site'] is Map
          ? Map<String, dynamic>.from(map['site'] as Map)
          : map;
      return SiteModel.fromJson(inner);
    }
    throw const ServerException(message: 'Invalid site response format.');
  }

  int _toInt(dynamic val, {required int fallback}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }
}
