import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/dashboard/data/datasources/admin_dashboard_remote_datasource.dart';
import 'package:astha_engineering/features/admin/dashboard/data/models/dashboard_counts_model.dart';
import 'package:astha_engineering/features/admin/dashboard/data/repositories/admin_dashboard_repository_impl.dart';

class _FakeApiClient extends ApiClient {
  String? lastPath;

  ResponseModel nextResponse = const ResponseModel(
    isSuccess: true,
    message: 'OK',
  );

  @override
  Future<ResponseModel> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
    void Function(ResponseModel)? onCacheData,
  }) async {
    lastPath = path;
    return nextResponse;
  }
}

void main() {
  group('Admin Dashboard Counts & Feed Tests', () {
    const rawCountsJson = {
      'total_customers': 2,
      'active_sites': 1,
      'total_sites': 1,
      'total_equipment': 0,
      'equipment_audited': 0,
      'total_certificates': 0,
      'field_engineers': 1,
      'renewals_pending': 0,
      'total_users': 1,
      'inspections': 0,
      'unread_notifications': 0,
    };

    const rawRecentFeedJson = [
      {
        'id': 46,
        'admin_id': 5,
        'staff_id': null,
        'customer_id': null,
        'type': 'customer_created',
        'title': 'Customer Added',
        'message': 'Customer LTP was added.',
        'entity_type': 'customer',
        'entity_id': 9,
        'data': null,
        'read_at': '2026-11-27T15:09:24.000000Z',
        'created_at': '2026-11-27T14:05:28.000000Z',
        'updated_at': '2026-11-27T15:09:24.000000Z',
        'is_read': true,
      },
      {
        'id': 45,
        'admin_id': 5,
        'staff_id': null,
        'customer_id': null,
        'type': 'site_updated',
        'title': 'Site Updated',
        'message': 'Site Kanpur Sauth was updated.',
        'entity_type': 'site',
        'entity_id': 5,
        'data': null,
        'read_at': '2026-11-27T15:50:25.000000Z',
        'created_at': '2026-11-27T14:02:38.000000Z',
        'updated_at': '2026-11-27T15:50:25.000000Z',
        'is_read': true,
      }
    ];

    test('DashboardCountsModel parses live API counts JSON accurately', () {
      final model = DashboardCountsModel.fromJson(rawCountsJson);

      expect(model.totalCustomers, 2);
      expect(model.activeSites, 1);
      expect(model.totalSites, 1);
      expect(model.totalEquipment, 0);
      expect(model.fieldEngineers, 1);
      expect(model.totalUsers, 1);
      expect(model.inspections, 0);
      expect(model.unreadNotifications, 0);
    });

    test('AdminDashboardRemoteDataSource calls endpoint and parses feed correctly',
        () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'counts': rawCountsJson,
          'recent_feed': rawRecentFeedJson,
        },
      );

      final dataSource =
          AdminDashboardRemoteDataSourceImpl(apiClient: fakeApi);
      final result = await dataSource.fetchDashboardCounts();

      expect(fakeApi.lastPath, ApiEndpoints.adminDashboardCounts);
      expect(result.counts.totalCustomers, 2);
      expect(result.counts.activeSites, 1);
      expect(result.recentFeed.length, 2);
      expect(result.recentFeed.first.title, 'Customer Added');
      expect(result.recentFeed.first.description, 'Customer LTP was added.');
      expect(result.recentFeed.first.type, 'customer_created');
      expect(result.recentFeed.first.isRead, true);
    });

    test('AdminDashboardRepositoryImpl returns counts and feed entities cleanly',
        () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'counts': rawCountsJson,
          'recent_feed': rawRecentFeedJson,
        },
      );

      final dataSource =
          AdminDashboardRemoteDataSourceImpl(apiClient: fakeApi);
      final repo = AdminDashboardRepositoryImpl(remoteDataSource: dataSource);

      final response = await repo.getDashboardCounts();

      expect(response.error, isNull);
      expect(response.counts, isNotNull);
      expect(response.counts!.totalCustomers, 2);
      expect(response.counts!.fieldEngineers, 1);
      expect(response.recentFeed.length, 2);
      expect(response.recentFeed.last.title, 'Site Updated');
      expect(response.recentFeed.last.description,
          'Site Kanpur Sauth was updated.');
    });

    test('AdminDashboardRepositoryImpl handles errors gracefully', () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: false,
        message: 'Internal server error',
        statusCode: 500,
      );

      final dataSource =
          AdminDashboardRemoteDataSourceImpl(apiClient: fakeApi);
      final repo = AdminDashboardRepositoryImpl(remoteDataSource: dataSource);

      final response = await repo.getDashboardCounts();

      expect(response.error, isNotNull);
      expect(response.counts, isNull);
      expect(response.recentFeed, isEmpty);
    });
  });
}
