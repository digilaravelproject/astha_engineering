import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import '../models/equipment_model.dart';

class PaginatedEquipmentResponse {
  final List<EquipmentModel> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const PaginatedEquipmentResponse({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });
}

abstract class EquipmentRemoteDataSource {
  Future<PaginatedEquipmentResponse> getEquipment({
    int page = 1,
    int perPage = 15,
    String? conditionStatus,
    String? siteId,
  });
  Future<EquipmentModel> getEquipmentById(String id);
  Future<EquipmentModel> addEquipment(EquipmentModel equipment);
  Future<EquipmentModel> updateEquipment(String id, Map<String, dynamic> body);
  Future<bool> deleteEquipment(String id);
}

class EquipmentRemoteDataSourceImpl implements EquipmentRemoteDataSource {
  final ApiClient apiClient;

  EquipmentRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedEquipmentResponse> getEquipment({
    int page = 1,
    int perPage = 15,
    String? conditionStatus,
    String? siteId,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (conditionStatus != null && conditionStatus.isNotEmpty)
        'condition_status': conditionStatus,
      if (siteId != null && siteId.isNotEmpty) 'site_id': siteId,
    };

    final response = await apiClient.get(
      ApiEndpoints.adminEquipmentList,
      queryParameters: query,
    );

    final raw = response.body;
    Map<String, dynamic> dataMap = <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      dataMap = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }

    final list = dataMap['data'] as List<dynamic>? ?? const [];
    final items = list
        .whereType<Map<String, dynamic>>()
        .map(EquipmentModel.fromJson)
        .toList();

    return PaginatedEquipmentResponse(
      items: items,
      currentPage: (dataMap['current_page'] as num?)?.toInt() ?? page,
      lastPage: (dataMap['last_page'] as num?)?.toInt() ?? 1,
      total: (dataMap['total'] as num?)?.toInt() ?? items.length,
    );
  }

  @override
  Future<EquipmentModel> getEquipmentById(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.adminEquipmentDetails(id),
    );
    final raw = response.body;
    Map<String, dynamic> dataMap = <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      dataMap = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return EquipmentModel.fromJson(dataMap);
  }

  @override
  Future<EquipmentModel> addEquipment(EquipmentModel equipment) async {
    final response = await apiClient.post(
      ApiEndpoints.adminEquipmentAdd,
      data: equipment.toCreateJson(),
    );
    final raw = response.body;
    Map<String, dynamic> dataMap = <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      dataMap = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return EquipmentModel.fromJson(dataMap);
  }

  @override
  Future<EquipmentModel> updateEquipment(
    String id,
    Map<String, dynamic> body,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminEquipmentUpdate(id),
      data: body,
    );
    final raw = response.body;
    Map<String, dynamic> dataMap = <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      dataMap = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return EquipmentModel.fromJson(dataMap);
  }

  @override
  Future<bool> deleteEquipment(String id) async {
    final response = await apiClient.delete(
      ApiEndpoints.adminEquipmentDelete(id),
    );
    return response.isSuccess;
  }
}
