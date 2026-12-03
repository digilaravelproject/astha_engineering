import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import '../models/equipment_template_model.dart';

abstract class EquipmentTemplateRemoteDataSource {
  Future<List<EquipmentTemplateModel>> fetchTemplates();
}

class EquipmentTemplateRemoteDataSourceImpl
    implements EquipmentTemplateRemoteDataSource {
  final ApiClient apiClient;
  List<EquipmentTemplateModel>? _cachedTemplates;

  EquipmentTemplateRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<EquipmentTemplateModel>> fetchTemplates() async {
    if (_cachedTemplates != null && _cachedTemplates!.isNotEmpty) {
      return _cachedTemplates!;
    }

    final response = await apiClient.get(ApiEndpoints.equipmentAuditTypes);
    final raw = response.body;
    Map<String, dynamic> data = <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      data = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    final list = data['templates'] as List<dynamic>? ?? const [];

    _cachedTemplates = list
        .whereType<Map<String, dynamic>>()
        .map(EquipmentTemplateModel.fromJson)
        .toList();

    return _cachedTemplates!;
  }
}
