import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/multipart.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/sites/data/datasources/site_remote_datasource.dart';
import 'package:astha_engineering/features/admin/sites/data/models/site_model.dart';

import '../models/customer_model.dart';

typedef PaginatedCustomersResponse = ({
  List<CustomerModel> customers,
  int currentPage,
  int lastPage,
  int total,
});

abstract class CustomerRemoteDataSource {
  Future<PaginatedCustomersResponse> getCustomers({
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<PaginatedCustomersResponse> searchCustomers({
    required String query,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<CustomerModel> getCustomerById(String id);

  Future<PaginatedSitesResponse> getCustomerSites({
    required String customerId,
    int page = 1,
    int perPage = 15,
  });

  Future<({CustomerModel customer, String message})> addCustomer(
    CustomerModel customer,
  );

  Future<({CustomerModel customer, String message})> updateCustomer(
    CustomerModel customer,
  );

  Future<String> deleteCustomer(String id);
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  final ApiClient apiClient;

  CustomerRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedCustomersResponse> getCustomers({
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
      ApiEndpoints.adminCustomerList,
      queryParameters: queryParameters,
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<PaginatedCustomersResponse> searchCustomers({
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
      ApiEndpoints.adminCustomerSearch,
      queryParameters: queryParameters,
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<CustomerModel> getCustomerById(String id) async {
    final response = await apiClient.get(ApiEndpoints.adminCustomerDetails(id));
    _ensureSuccess(response);
    return _parseSingleCustomer(response.body);
  }

  @override
  Future<PaginatedSitesResponse> getCustomerSites({
    required String customerId,
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.adminSiteList,
      queryParameters: {
        'customer_id': customerId,
        'per_page': perPage,
        'page': page,
      },
    );
    _ensureSuccess(response);
    return _parsePaginatedSites(response.body, defaultPage: page);
  }

  @override
  Future<({CustomerModel customer, String message})> addCustomer(
    CustomerModel customer,
  ) async {
    final response = await apiClient.postMultipartData(
      ApiEndpoints.adminCustomerAdd,
      customer.toFormFields(),
      const <MultipartBody>[],
    );
    _ensureSuccess(response);
    return (
      customer: _parseSingleCustomer(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Customer created successfully.',
    );
  }

  @override
  Future<({CustomerModel customer, String message})> updateCustomer(
    CustomerModel customer,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminCustomerUpdate(customer.id),
      data: customer.toApiJson(),
    );
    _ensureSuccess(response);
    return (
      customer: _parseSingleCustomer(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Customer updated successfully.',
    );
  }

  @override
  Future<String> deleteCustomer(String id) async {
    final response = await apiClient.delete(ApiEndpoints.adminCustomerDelete(id));
    _ensureSuccess(response);
    return response.message.isNotEmpty
        ? response.message
        : 'Customer deleted successfully.';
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

  PaginatedCustomersResponse _parsePaginated(
    dynamic body, {
    required int defaultPage,
  }) {
    if (body is List) {
      final list = body
          .whereType<Map>()
          .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return (
        customers: list,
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
              .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <CustomerModel>[];

      final currentPage = _toInt(map['current_page'], fallback: defaultPage);
      final rawLastPage = _toInt(map['last_page'], fallback: currentPage);
      final hasNextUrl = map['next_page_url'] != null &&
          map['next_page_url'].toString().trim().isNotEmpty;
      final lastPage = hasNextUrl && rawLastPage <= currentPage
          ? currentPage + 1
          : (rawLastPage < currentPage ? currentPage : rawLastPage);
      final total = _toInt(map['total'], fallback: items.length);

      return (
        customers: items,
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
      );
    }

    return (
      customers: <CustomerModel>[],
      currentPage: defaultPage,
      lastPage: defaultPage,
      total: 0,
    );
  }

  PaginatedSitesResponse _parsePaginatedSites(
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

  CustomerModel _parseSingleCustomer(dynamic body) {
    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      final inner = map['customer'] is Map
          ? Map<String, dynamic>.from(map['customer'] as Map)
          : map;
      return CustomerModel.fromJson(inner);
    }
    throw const ServerException(message: 'Invalid customer response format.');
  }

  int _toInt(dynamic val, {required int fallback}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }
}
