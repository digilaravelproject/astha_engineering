import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';

class PaginatedAssignedInspectionsResponse {
  final List<InspectionEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const PaginatedAssignedInspectionsResponse({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });
}

abstract class AssignedInspectionsRemoteDataSource {
  Future<PaginatedAssignedInspectionsResponse> getAssignedInspections({
    int page = 1,
    int perPage = 15,
    String? status,
    bool today = false,
  });
  Future<InspectionEntity> getAssignedSiteDetails(String id);
  Future<bool> completeInspection(String id, Map<String, dynamic> payload);
  Future<PaginatedAssignedInspectionsResponse> getHistory({
    int page = 1,
    int perPage = 15,
    String? equipmentId,
  });
}

class AssignedInspectionsRemoteDataSourceImpl
    implements AssignedInspectionsRemoteDataSource {
  final ApiClient apiClient;

  AssignedInspectionsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedAssignedInspectionsResponse> getAssignedInspections({
    int page = 1,
    int perPage = 15,
    String? status,
    bool today = false,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (status != null && status.isNotEmpty) 'status': status,
      if (today) 'today': 1,
    };

    final response = await apiClient.get(
      ApiEndpoints.officerAssignedInspections,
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
        .map(_mapToEntity)
        .toList();

    return PaginatedAssignedInspectionsResponse(
      items: items,
      currentPage: (dataMap['current_page'] as num?)?.toInt() ?? page,
      lastPage: (dataMap['last_page'] as num?)?.toInt() ?? 1,
      total: (dataMap['total'] as num?)?.toInt() ?? items.length,
    );
  }

  @override
  Future<InspectionEntity> getAssignedSiteDetails(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.officerAssignedSiteDetails(id),
    );
    final raw = response.body;
    Map<String, dynamic> dataMap = <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      dataMap = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return _mapToEntity(dataMap);
  }

  @override
  Future<bool> completeInspection(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final response = await apiClient.post(
      ApiEndpoints.officerCompleteInspection(id),
      data: payload,
    );
    return response.isSuccess;
  }

  @override
  Future<PaginatedAssignedInspectionsResponse> getHistory({
    int page = 1,
    int perPage = 15,
    String? equipmentId,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.officerHistory,
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (equipmentId != null && equipmentId.isNotEmpty)
          'equipment_id': equipmentId,
      },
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
        .map(_mapToEntity)
        .toList();

    return PaginatedAssignedInspectionsResponse(
      items: items,
      currentPage: (dataMap['current_page'] as num?)?.toInt() ?? page,
      lastPage: (dataMap['last_page'] as num?)?.toInt() ?? 1,
      total: (dataMap['total'] as num?)?.toInt() ?? items.length,
    );
  }

  InspectionEntity _mapToEntity(Map<String, dynamic> json) {
    final siteMap = json['site'] is Map<String, dynamic>
        ? json['site'] as Map<String, dynamic>
        : null;
    final customerMap =
        siteMap != null && siteMap['customer'] is Map<String, dynamic>
            ? siteMap['customer'] as Map<String, dynamic>
            : null;
    final eqMap = json['equipment'] is Map<String, dynamic>
        ? json['equipment'] as Map<String, dynamic>
        : null;

    final rawStatus = (json['status'] ?? 'pending').toString().toLowerCase();
    final statusLabel = rawStatus.isNotEmpty
        ? rawStatus[0].toUpperCase() + rawStatus.substring(1)
        : 'Pending';

    final eqName = eqMap?['name']?.toString() ?? '';
    final eqModel = eqMap?['model']?.toString() ?? '';
    final displayEquipment = eqName.isNotEmpty
        ? (eqModel.isNotEmpty ? '$eqName ($eqModel)' : eqName)
        : (json['notes']?.toString().isNotEmpty == true
            ? json['notes'].toString()
            : 'Site Safety Inspection');

    final siteAddress = siteMap?['full_address']?.toString() ?? '';
    final stateName = (siteMap?['state'] is Map<String, dynamic>)
        ? (siteMap!['state'] as Map<String, dynamic>)['name']?.toString() ?? ''
        : '';
    final fullLocation = [siteAddress, stateName]
        .where((e) => e.trim().isNotEmpty)
        .join(', ');

    return InspectionEntity(
      id: json['id']?.toString() ?? '',
      inspectionCode: json['inspection_number']?.toString() ?? '',
      equipmentId: (json['equipment_id'] ?? eqMap?['id'])?.toString() ?? '',
      equipmentName: displayEquipment,
      equipmentTypeId: json['audit_type']?.toString() ?? '',
      siteId: (json['site_id'] ?? siteMap?['id'])?.toString() ?? '',
      siteName: siteMap?['site_name']?.toString() ?? '',
      customerId: (siteMap?['customer_id'] ?? customerMap?['id'])?.toString() ?? '',
      customerName: customerMap?['company_name']?.toString() ?? '',
      officerId: json['inspector_id']?.toString() ?? '',
      officerName: '',
      scheduledDate: _formatScheduledAt(
        (json['completed_at'] ?? json['scheduled_at'])?.toString() ?? '',
      ),
      status: statusLabel,
      condition: json['condition_status']?.toString() ?? 'Operational',
      remarks: json['report_url']?.toString() ?? json['notes']?.toString(),
      summary: fullLocation,
      customerRepName: customerMap?['contact_person_name']?.toString(),
      customerRepPhone: customerMap?['mobile_number']?.toString(),
    );
  }

  String _formatScheduledAt(String raw) {
    if (raw.isEmpty) return 'Not scheduled';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}, $hour:$min $ampm';
  }
}
