import '../../domain/entities/notification_entity.dart';

class NotificationItemModel extends NotificationItemEntity {
  const NotificationItemModel({
    required super.id,
    required super.title,
    required super.description,
    required super.timeAgo,
    required super.type,
    super.isRead,
  });

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    return NotificationItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: (json['description'] ?? json['message']) as String? ?? '',
      timeAgo: (json['timeAgo'] ?? json['time']) as String? ?? '',
      type: json['type'] as String? ?? 'Info',
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'timeAgo': timeAgo,
      'type': type,
      'is_read': isRead,
    };
  }
}
