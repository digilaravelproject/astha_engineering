import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/common/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:astha_engineering/features/common/notifications/data/models/notification_model.dart';
import 'package:astha_engineering/features/common/notifications/data/repositories/notification_repository_impl.dart';
import 'package:astha_engineering/features/common/notifications/domain/usecases/notification_usecases.dart';
import 'package:astha_engineering/features/common/notifications/presentation/bloc/notification_bloc.dart';

class _FakeApiClient extends ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQueryParams;
  dynamic lastPatchData;

  ResponseModel nextResponse = const ResponseModel(
    isSuccess: true,
    message: 'Success',
  );

  @override
  Future<ResponseModel> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic options,
    dynamic cancelToken,
    dynamic onReceiveProgress,
    dynamic onCacheData,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
  }) async {
    lastPath = path;
    lastQueryParams = queryParameters;
    return nextResponse;
  }

  @override
  Future<ResponseModel> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dynamic options,
    dynamic cancelToken,
    dynamic onSendProgress,
    dynamic onReceiveProgress,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
  }) async {
    lastPath = path;
    lastPatchData = data;
    lastQueryParams = queryParameters;
    return nextResponse;
  }
}

Map<String, dynamic> _notificationJson({
  dynamic id = 46,
  String title = 'Customer Added',
  String message = 'Customer LTP was added.',
  String type = 'customer_created',
  String entityType = 'customer',
  dynamic entityId = 9,
  bool isRead = false,
  String? readAt,
}) {
  return {
    'id': id,
    'admin_id': 5,
    'staff_id': null,
    'customer_id': null,
    'type': type,
    'title': title,
    'message': message,
    'entity_type': entityType,
    'entity_id': entityId,
    'data': {'extra_key': 'extra_val'},
    'read_at': readAt,
    'created_at': '2026-11-27T14:05:28.000000Z',
    'updated_at': '2026-11-27T14:05:28.000000Z',
    'is_read': isRead,
  };
}

void main() {
  group('NotificationItemModel', () {
    test('parses live backend JSON and converts back to Map', () {
      final model = NotificationItemModel.fromJson(_notificationJson());

      expect(model.id, '46');
      expect(model.title, 'Customer Added');
      expect(model.description, 'Customer LTP was added.');
      expect(model.type, 'customer_created');
      expect(model.entityType, 'customer');
      expect(model.entityId, '9');
      expect(model.isRead, isFalse);
      expect(model.formattedType, 'Customer Created');
      expect(model.data?['extra_key'], 'extra_val');

      final json = model.toJson();
      expect(json['id'], '46');
      expect(json['title'], 'Customer Added');
      expect(json['is_read'], false);
    });

    test('marks read when read_at is non-null', () {
      final model = NotificationItemModel.fromJson(
        _notificationJson(
          isRead: false,
          readAt: '2026-11-27T15:09:24.000000Z',
        ),
      );
      expect(model.isRead, isTrue);
      expect(model.readAt, isNotNull);
    });
  });

  group('NotificationRemoteDataSource', () {
    late _FakeApiClient apiClient;
    late NotificationRemoteDataSourceImpl dataSource;

    setUp(() {
      apiClient = _FakeApiClient();
      dataSource = NotificationRemoteDataSourceImpl(apiClient: apiClient);
    });

    test('getNotifications calls common /notifications endpoint with query parameters', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 25,
          'data': [_notificationJson(id: 10)],
        },
        meta: {'unread_count': 12},
      );

      final res = await dataSource.getNotifications(
        unreadOnly: true,
        page: 1,
        perPage: 15,
      );

      expect(apiClient.lastPath, ApiEndpoints.notifications);
      expect(apiClient.lastQueryParams?['unread_only'], 1);
      expect(apiClient.lastQueryParams?['page'], 1);
      expect(apiClient.lastQueryParams?['per_page'], 15);
      expect(res.notifications.length, 1);
      expect(res.total, 25);
      expect(res.unreadCount, 12);
    });

    test('getNotificationById calls /notifications/:id', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: _notificationJson(id: 46),
      );

      final item = await dataSource.getNotificationById('46');

      expect(apiClient.lastPath, ApiEndpoints.notificationDetails('46'));
      expect(item.id, '46');
    });

    test('markAsRead and markAllAsRead call PATCH endpoints', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Notification marked as read.',
        statusCode: 200,
        body: _notificationJson(id: 46, isRead: true),
      );

      final markOne = await dataSource.markAsRead('46');
      expect(apiClient.lastPath, ApiEndpoints.notificationMarkRead('46'));
      expect(markOne.notification?.isRead, isTrue);

      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'All notifications marked as read.',
        statusCode: 200,
      );

      final markAll = await dataSource.markAllAsRead();
      expect(apiClient.lastPath, ApiEndpoints.notificationMarkAllRead);
      expect(markAll, 'All notifications marked as read.');
    });

    test('throws ServerException on failed response', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: false,
        message: 'Not found',
        statusCode: 404,
      );

      expect(
        () => dataSource.getNotificationById('999'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('NotificationBloc', () {
    late _FakeApiClient apiClient;
    late NotificationRepositoryImpl repository;
    late NotificationBloc bloc;

    setUp(() {
      apiClient = _FakeApiClient();
      repository = NotificationRepositoryImpl(
        remoteDataSource: NotificationRemoteDataSourceImpl(apiClient: apiClient),
      );
      bloc = NotificationBloc(
        getNotificationsUseCase: GetNotificationsUseCase(repository),
        getNotificationByIdUseCase: GetNotificationByIdUseCase(repository),
        markNotificationReadUseCase: MarkNotificationReadUseCase(repository),
        markAllNotificationsReadUseCase:
            MarkAllNotificationsReadUseCase(repository),
      );
    });

    tearDown(() async {
      await bloc.close();
    });

    test('loads, paginates, marks single read, and marks all read cleanly', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 2,
          'data': [
            _notificationJson(id: 1, isRead: false),
          ],
        },
        meta: {'unread_count': 2},
      );

      bloc.add(const LoadNotificationsEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<NotificationState>()
              .having((s) => s.status, 'status', NotificationViewStatus.loaded)
              .having((s) => s.notifications.length, 'count', 1)
              .having((s) => s.unreadCount, 'unread', 2)
              .having((s) => s.hasMore, 'hasMore', isTrue),
        ),
      );

      // Load more
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 2,
          'last_page': 2,
          'total': 2,
          'data': [
            _notificationJson(id: 2, isRead: false),
          ],
        },
        meta: {'unread_count': 2},
      );

      bloc.add(const LoadMoreNotificationsEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<NotificationState>()
              .having((s) => s.status, 'status', NotificationViewStatus.loaded)
              .having((s) => s.notifications.length, 'count', 2)
              .having((s) => s.hasMore, 'hasMore', isFalse),
        ),
      );

      // Mark single notification as read
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Notification marked as read.',
        statusCode: 200,
        body: _notificationJson(id: 1, isRead: true),
      );

      bloc.add(const MarkNotificationReadEvent('1'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<NotificationState>()
              .having(
                (s) => s.actionStatus,
                'actionStatus',
                NotificationActionStatus.success,
              )
              .having(
                (s) => s.notifications.firstWhere((e) => e.id == '1').isRead,
                'isRead',
                isTrue,
              )
              .having((s) => s.unreadCount, 'unreadCount', 1),
        ),
      );

      // Mark all notifications read
      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'All notifications marked as read.',
        statusCode: 200,
      );

      bloc.add(const MarkAllNotificationsReadEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<NotificationState>()
              .having(
                (s) => s.actionStatus,
                'actionStatus',
                NotificationActionStatus.success,
              )
              .having((s) => s.unreadCount, 'unreadCount', 0)
              .having(
                (s) => s.notifications.every((e) => e.isRead),
                'allRead',
                isTrue,
              ),
        ),
      );
    });

    test('completer finishes cleanly on refresh and load details', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: _notificationJson(id: 46),
      );

      final completer = Completer<void>();
      bloc.add(LoadNotificationDetailsEvent('46', completer: completer));
      await completer.future.timeout(const Duration(seconds: 2));
      expect(completer.isCompleted, isTrue);
    });
  });
}
