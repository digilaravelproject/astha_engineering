import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/sites/data/models/site_model.dart';

typedef PaginatedMySitesResponse = ({
  List<SiteModel> sites,
  int currentPage,
  int lastPage,
  int total,
});

abstract class CustomerSitesRemoteDataSource {
  Future<PaginatedMySitesResponse> getMySites({int page = 1, int perPage = 15});

  Future<SiteModel> getMySiteById(String id);
}

class CustomerSitesRemoteDataSourceImpl
    implements CustomerSitesRemoteDataSource {
  final ApiClient apiClient;

  CustomerSitesRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedMySitesResponse> getMySites({
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.customerMySites,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<SiteModel> getMySiteById(String id) async {
    final response =
        await apiClient.get(ApiEndpoints.customerMySiteDetails(id));
    _ensureSuccess(response);
    return _parseSingleSite(response.body);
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

  PaginatedMySitesResponse _parsePaginated(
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
      final targetMap = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'] as Map)
          : map;
      final rawItems = targetMap['data'] ?? targetMap['items'] ?? map['data'];
      final items = rawItems is List
          ? rawItems
              .whereType<Map>()
              .map((e) => SiteModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <SiteModel>[];

      final currentPage =
          _toInt(targetMap['current_page'], fallback: defaultPage);
      final rawLastPage = _toInt(targetMap['last_page'], fallback: currentPage);
      final hasNextUrl = targetMap['next_page_url'] != null &&
          targetMap['next_page_url'].toString().trim().isNotEmpty;
      final lastPage = hasNextUrl && rawLastPage <= currentPage
          ? currentPage + 1
          : (rawLastPage < currentPage ? currentPage : rawLastPage);
      final total = _toInt(targetMap['total'], fallback: items.length);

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
          : (map['data'] is Map
              ? Map<String, dynamic>.from(map['data'] as Map)
              : map);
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
