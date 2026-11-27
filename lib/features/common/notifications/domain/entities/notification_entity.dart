import 'package:equatable/equatable.dart';

class NotificationItemEntity extends Equatable {
  final String id;
  final String? adminId;
  final String? staffId;
  final String? customerId;
  final String title;
  final String description;
  final String timeAgo;
  final String type;
  final String? entityType;
  final String? entityId;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const NotificationItemEntity({
    required this.id,
    this.adminId,
    this.staffId,
    this.customerId,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.type,
    this.entityType,
    this.entityId,
    this.data,
    this.isRead = false,
    this.readAt,
    this.createdAt,
    this.updatedAt,
  });

  String get message => description;
  String get time => timeAgo;

  String get formattedType {
    final trimmed = type.trim();
    if (trimmed.isEmpty) return 'Notification';
    return trimmed
        .split(RegExp(r'[_\s-]+'))
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  NotificationItemEntity copyWith({
    String? id,
    String? adminId,
    String? staffId,
    String? customerId,
    String? title,
    String? description,
    String? timeAgo,
    String? type,
    String? entityType,
    String? entityId,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationItemEntity(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      staffId: staffId ?? this.staffId,
      customerId: customerId ?? this.customerId,
      title: title ?? this.title,
      description: description ?? this.description,
      timeAgo: timeAgo ?? this.timeAgo,
      type: type ?? this.type,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        adminId,
        staffId,
        customerId,
        title,
        description,
        timeAgo,
        type,
        entityType,
        entityId,
        data,
        isRead,
        readAt,
        createdAt,
        updatedAt,
      ];
}
