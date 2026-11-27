import 'package:astha_engineering/core/utils/date_time_utils.dart';

import '../../domain/entities/notification_entity.dart';

class NotificationItemModel extends NotificationItemEntity {
  const NotificationItemModel({
    required super.id,
    super.adminId,
    super.staffId,
    super.customerId,
    required super.title,
    required super.description,
    required super.timeAgo,
    required super.type,
    super.entityType,
    super.entityId,
    super.data,
    super.isRead,
    super.readAt,
    super.createdAt,
    super.updatedAt,
  });

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    final nestedData = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;

    final readAt = _parseDate(json['read_at']);
    final createdAt = _parseDate(json['created_at']);
    final updatedAt = _parseDate(json['updated_at']);

    final isReadFlag = readAt != null ||
        (json['is_read'] is bool
            ? json['is_read'] as bool
            : (json['is_read']?.toString() == '1' ||
                json['is_read']?.toString().toLowerCase() == 'true'));

    final rawTimeAgo =
        (json['time_ago'] ?? json['timeAgo'] ?? json['time'])?.toString().trim();
    final resolvedTimeAgo = (rawTimeAgo != null && rawTimeAgo.isNotEmpty)
        ? rawTimeAgo
        : (createdAt != null ? DateTimeUtils.timeAgo(createdAt.toLocal()) : 'Just now');

    return NotificationItemModel(
      id: (json['id'] ?? '').toString(),
      adminId: _readNullableString(json['admin_id']),
      staffId: _readNullableString(json['staff_id']),
      customerId: _readNullableString(json['customer_id']),
      title: (json['title'] ?? nestedData?['title'] ?? 'Notification').toString(),
      description: (json['message'] ??
              json['description'] ??
              json['body'] ??
              nestedData?['message'] ??
              nestedData?['description'] ??
              nestedData?['body'] ??
              '')
          .toString(),
      timeAgo: resolvedTimeAgo,
      type: (json['type'] ?? nestedData?['type'] ?? 'info').toString(),
      entityType: _readNullableString(
        json['entity_type'] ?? nestedData?['entity_type'],
      ),
      entityId: _readNullableString(
        json['entity_id'] ?? nestedData?['entity_id'],
      ),
      data: nestedData,
      isRead: isReadFlag,
      readAt: readAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'staff_id': staffId,
      'customer_id': customerId,
      'title': title,
      'message': description,
      'timeAgo': timeAgo,
      'type': type,
      'entity_type': entityType,
      'entity_id': entityId,
      'data': data,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static String? _readNullableString(dynamic value) {
    if (value == null) return null;
    final trimmed = value.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
