import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';

import '../models/notification_model.dart';

typedef PaginatedNotificationsResponse = ({
  List<NotificationItemModel> notifications,
  int currentPage,
  int lastPage,
  int total,
  int unreadCount,
});

abstract class NotificationRemoteDataSource {
  Future<PaginatedNotificationsResponse> getNotifications({
    bool unreadOnly = false,
    int page = 1,
    int perPage = 15,
  });

  Future<NotificationItemModel> getNotificationById(String id);

  Future<({NotificationItemModel? notification, String message})> markAsRead(
    String id,
  );

  Future<String> markAllAsRead();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final ApiClient apiClient;

  NotificationRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedNotificationsResponse> getNotifications({
    bool unreadOnly = false,
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.notifications,
      queryParameters: {
        'unread_only': unreadOnly ? 1 : 0,
        'per_page': perPage,
        'page': page,
      },
    );
    _ensureSuccess(response);
    return _parsePaginated(
      response.body,
      meta: response.meta,
      defaultPage: page,
      unreadOnly: unreadOnly,
    );
  }

  @override
  Future<NotificationItemModel> getNotificationById(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.notificationDetails(id),
    );
    _ensureSuccess(response);
    final model = _parseSingle(response.body);
    if (model == null) {
      throw const ServerException(
        message: 'Invalid notification response format.',
      );
    }
    return model;
  }

  @override
  Future<({NotificationItemModel? notification, String message})> markAsRead(
    String id,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoints.notificationMarkRead(id),
    );
    _ensureSuccess(response);
    return (
      notification: _parseSingle(response.body),
      message: response.message.isNotEmpty
          ? response.message
          : 'Notification marked as read.',
    );
  }

  @override
  Future<String> markAllAsRead() async {
    final response = await apiClient.patch(
      ApiEndpoints.notificationMarkAllRead,
    );
    _ensureSuccess(response);
    return response.message.isNotEmpty
        ? response.message
        : 'All notifications marked as read.';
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

  PaginatedNotificationsResponse _parsePaginated(
    dynamic body, {
    Map<String, dynamic>? meta,
    required int defaultPage,
    required bool unreadOnly,
  }) {
    if (body is List) {
      final items = body
          .whereType<Map>()
          .map((e) => NotificationItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final unreadCount = _toNullableInt(meta?['unread_count']) ??
          items.where((n) => !n.isRead).length;
      return (
        notifications: items,
        currentPage: defaultPage,
        lastPage: defaultPage,
        total: items.length,
        unreadCount: unreadCount,
      );
    }

    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      final paginatedMap = map['notifications'] is Map
          ? Map<String, dynamic>.from(map['notifications'] as Map)
          : map;

      final rawItems = paginatedMap['data'] ?? map['data'];
      final items = rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (e) =>
                    NotificationItemModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
          : <NotificationItemModel>[];

      final currentPage = _toInt(
        paginatedMap['current_page'],
        fallback: defaultPage,
      );
      final rawLastPage = _toInt(
        paginatedMap['last_page'],
        fallback: currentPage,
      );
      final hasNextUrl = paginatedMap['next_page_url'] != null &&
          paginatedMap['next_page_url'].toString().trim().isNotEmpty;
      final lastPage = hasNextUrl && rawLastPage <= currentPage
          ? currentPage + 1
          : (rawLastPage < currentPage ? currentPage : rawLastPage);
      final total = _toInt(paginatedMap['total'], fallback: items.length);

      final unreadCount = _toNullableInt(
            meta?['unread_count'] ??
                map['unread_count'] ??
                paginatedMap['unread_count'],
          ) ??
          (unreadOnly ? total : items.where((n) => !n.isRead).length);

      return (
        notifications: items,
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
        unreadCount: unreadCount,
      );
    }

    return (
      notifications: <NotificationItemModel>[],
      currentPage: defaultPage,
      lastPage: defaultPage,
      total: 0,
      unreadCount: _toNullableInt(meta?['unread_count']) ?? 0,
    );
  }

  NotificationItemModel? _parseSingle(dynamic body) {
    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      final inner = map['notification'] is Map
          ? Map<String, dynamic>.from(map['notification'] as Map)
          : map;
      if (inner.containsKey('id') || inner.containsKey('title')) {
        return NotificationItemModel.fromJson(inner);
      }
    }
    return null;
  }

  int _toInt(dynamic val, {required int fallback}) {
    return _toNullableInt(val) ?? fallback;
  }

  int? _toNullableInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }
}
