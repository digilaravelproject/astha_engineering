import 'dart:io';

import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/multipart.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

import '../models/officer_model.dart';

typedef PaginatedOfficersResponse = ({
  List<OfficerModel> officers,
  int currentPage,
  int lastPage,
  int total,
});

abstract class OfficerRemoteDataSource {
  Future<PaginatedOfficersResponse> getOfficers({
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<PaginatedOfficersResponse> searchOfficers({
    required String query,
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  });

  Future<OfficerModel> getOfficerById(String id);

  Future<({OfficerModel officer, String message})> addOfficer(
    OfficerModel officer, {
    File? profileImage,
  });

  Future<({OfficerModel officer, String message})> updateOfficer(
    OfficerModel officer,
  );

  Future<({OfficerModel officer, String message})> updateOfficerImage({
    required String id,
    required File profileImage,
  });

  Future<String> deleteOfficer(String id);
}

class OfficerRemoteDataSourceImpl implements OfficerRemoteDataSource {
  final ApiClient apiClient;

  OfficerRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedOfficersResponse> getOfficers({
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    final queryParameters = <String, dynamic>{
      'role': role ?? UserRole.inspectionOfficer.staffRoleCode,
      if (status != null && status.isNotEmpty) 'status': status,
      'per_page': perPage,
      'page': page,
    };

    final response = await apiClient.get(
      ApiEndpoints.adminStaffList,
      queryParameters: queryParameters,
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<PaginatedOfficersResponse> searchOfficers({
    required String query,
    String? role,
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    final queryParameters = <String, dynamic>{
      'q': query.trim(),
      if (role != null && role.isNotEmpty) 'role': role,
      if (status != null && status.isNotEmpty) 'status': status,
      'per_page': perPage,
      'page': page,
    };

    final response = await apiClient.get(
      ApiEndpoints.adminStaffSearch,
      queryParameters: queryParameters,
    );
    _ensureSuccess(response);
    return _parsePaginated(response.body, defaultPage: page);
  }

  @override
  Future<OfficerModel> getOfficerById(String id) async {
    final response = await apiClient.get(ApiEndpoints.adminStaffDetails(id));
    _ensureSuccess(response);
    return _parseSingleOfficer(response.body);
  }

  @override
  Future<({OfficerModel officer, String message})> addOfficer(
    OfficerModel officer, {
    File? profileImage,
  }) async {
    final files = <MultipartBody>[
      if (profileImage != null)
        MultipartBody(key: 'profile_image', file: profileImage),
    ];

    final response = await apiClient.postMultipartData(
      ApiEndpoints.adminStaffAdd,
      officer.toFormFields(),
      files,
    );
    _ensureSuccess(response);
    return (
      officer: _parseSingleOfficer(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Inspection officer added successfully.',
    );
  }

  @override
  Future<({OfficerModel officer, String message})> updateOfficer(
    OfficerModel officer,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminStaffUpdate(officer.id),
      data: officer.toApiJson(),
    );
    _ensureSuccess(response);
    return (
      officer: _parseSingleOfficer(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Officer profile updated successfully.',
    );
  }

  @override
  Future<({OfficerModel officer, String message})> updateOfficerImage({
    required String id,
    required File profileImage,
  }) async {
    final response = await apiClient.postMultipartData(
      ApiEndpoints.adminStaffUpdateImage(id),
      {'_method': 'PATCH'},
      [MultipartBody(key: 'profile_image', file: profileImage)],
    );
    _ensureSuccess(response);
    return (
      officer: _parseSingleOfficer(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Profile photo updated successfully.',
    );
  }

  @override
  Future<String> deleteOfficer(String id) async {
    final response = await apiClient.delete(ApiEndpoints.adminStaffDelete(id));
    _ensureSuccess(response);
    return response.message.isNotEmpty
        ? response.message
        : 'Officer removed successfully.';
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

  PaginatedOfficersResponse _parsePaginated(
    dynamic body, {
    required int defaultPage,
  }) {
    if (body is List) {
      final list = body
          .whereType<Map>()
          .map((e) => OfficerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return (
        officers: list,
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
              .map((e) => OfficerModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <OfficerModel>[];

      final currentPage = _toInt(map['current_page'], fallback: defaultPage);
      final rawLastPage = _toInt(map['last_page'], fallback: currentPage);
      final hasNextUrl = map['next_page_url'] != null &&
          map['next_page_url'].toString().trim().isNotEmpty;
      final lastPage = hasNextUrl && rawLastPage <= currentPage
          ? currentPage + 1
          : (rawLastPage < currentPage ? currentPage : rawLastPage);
      final total = _toInt(map['total'], fallback: items.length);

      return (
        officers: items,
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
      );
    }

    return (
      officers: <OfficerModel>[],
      currentPage: defaultPage,
      lastPage: defaultPage,
      total: 0,
    );
  }

  OfficerModel _parseSingleOfficer(dynamic body) {
    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      final inner = map['staff'] is Map
          ? Map<String, dynamic>.from(map['staff'] as Map)
          : map;
      return OfficerModel.fromJson(inner);
    }
    throw const ServerException(message: 'Invalid officer response format.');
  }

  int _toInt(dynamic val, {required int fallback}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }
}
