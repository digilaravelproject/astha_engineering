import 'package:equatable/equatable.dart';

class NotificationItemEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final String type; // Critical, Info, Warning, completion, assignment, alert
  final bool isRead;

  const NotificationItemEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
  });

  String get message => description;
  String get time => timeAgo;

  @override
  List<Object?> get props => [id, title, description, timeAgo, type, isRead];
}
