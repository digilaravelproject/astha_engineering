import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/customer/dashboard/data/datasources/customer_dashboard_remote_datasource.dart';
import 'package:astha_engineering/features/customer/dashboard/data/models/customer_dashboard_model.dart';
import 'package:astha_engineering/features/customer/dashboard/data/repositories/customer_dashboard_repository_impl.dart';
import 'package:astha_engineering/features/customer/sites/data/datasources/customer_sites_remote_datasource.dart';
import 'package:astha_engineering/features/customer/sites/data/repositories/customer_sites_repository_impl.dart';

class _FakeApiClient extends ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQueryParams;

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
    lastQueryParams = queryParameters;
    return nextResponse;
  }
}

void main() {
  group('Customer Dashboard Counts Tests', () {
    const rawCustomerCountsResponse = {
      'role': 'customer',
      'counts': {
        'active_sites': 1,
        'total_sites': 1,
        'total_equipment': 0,
        'operational_equipment': 0,
        'maintenance_equipment': 0,
        'critical_equipment_alerts': 0,
        'upcoming_inspections': 0,
        'total_certificates': 0,
        'upcoming_renewals': 0,
        'unread_notifications': 0,
      },
      'upcoming_inspections': <dynamic>[],
      'recent_reports': <dynamic>[],
    };

    test('CustomerDashboardDataModel parses live API response accurately', () {
      final model = CustomerDashboardDataModel.fromJson(rawCustomerCountsResponse);

      expect(model.role, 'customer');
      expect(model.counts.activeSites, 1);
      expect(model.counts.totalSites, 1);
      expect(model.counts.totalEquipment, 0);
      expect(model.counts.operationalEquipment, 0);
      expect(model.counts.maintenanceEquipment, 0);
      expect(model.counts.criticalEquipmentAlerts, 0);
      expect(model.upcomingInspections, isEmpty);
      expect(model.recentReports, isEmpty);
    });

    test('CustomerDashboardRemoteDataSource calls customerDashboardCounts endpoint',
        () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'data': rawCustomerCountsResponse,
        },
      );

      final dataSource =
          CustomerDashboardRemoteDataSourceImpl(apiClient: fakeApi);
      final result = await dataSource.fetchCustomerDashboard();

      expect(fakeApi.lastPath, ApiEndpoints.customerDashboardCounts);
      expect(result.counts.activeSites, 1);
      expect(result.counts.totalSites, 1);
    });

    test('CustomerDashboardRepositoryImpl returns clean data entity', () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'data': rawCustomerCountsResponse,
        },
      );

      final dataSource =
          CustomerDashboardRemoteDataSourceImpl(apiClient: fakeApi);
      final repo =
          CustomerDashboardRepositoryImpl(remoteDataSource: dataSource);

      final response = await repo.getCustomerDashboard();

      expect(response.error, isNull);
      expect(response.data, isNotNull);
      expect(response.data!.counts.totalSites, 1);
      expect(response.data!.counts.activeSites, 1);
    });
  });

  group('Customer My Sites Tests', () {
    const rawMySitesResponse = {
      'current_page': 1,
      'data': [
        {
          'id': 5,
          'customer_id': 6,
          'state_id': 34,
          'site_name': 'Kanpur Sauth',
          'full_address': 'Kanpur sauth',
          'latitude': null,
          'longitude': null,
          'is_active': true,
          'equipments_count': 0,
          'pending_inspections_count': 0,
          'location': 'Kanpur sauth',
          'contact_name': 'Amit',
          'contact_phone': '7458086474',
          'customer': {
            'id': 6,
            'company_name': 'TCPCOP',
            'contact_person_name': 'Amit',
            'email': 'firoz.digi3@gmail.com',
            'mobile_number': '7458086474',
          },
          'state': {
            'id': 34,
            'name': 'Uttar Pradesh',
          }
        }
      ],
      'total': 1,
      'last_page': 1,
      'per_page': 15,
    };

    test('CustomerSitesRemoteDataSource calls my-sites and parses list', () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'data': rawMySitesResponse,
        },
      );

      final dataSource = CustomerSitesRemoteDataSourceImpl(apiClient: fakeApi);
      final result = await dataSource.getMySites();

      expect(fakeApi.lastPath, ApiEndpoints.customerMySites);
      expect(result.sites.length, 1);
      expect(result.sites.first.id, '5');
      expect(result.sites.first.name, 'Kanpur Sauth');
      expect(result.sites.first.state, 'Uttar Pradesh');
      expect(result.sites.first.customerName, 'TCPCOP');
    });

    test('CustomerSitesRepositoryImpl returns paginated site entities', () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'data': rawMySitesResponse,
        },
      );

      final dataSource = CustomerSitesRemoteDataSourceImpl(apiClient: fakeApi);
      final repo = CustomerSitesRepositoryImpl(remoteDataSource: dataSource);

      final result = await repo.getMySites();

      expect(result.total, 1);
      expect(result.sites.first.name, 'Kanpur Sauth');
    });

    test('CustomerSitesRemoteDataSource and Repository fetch single site details by id', () async {
      final fakeApi = _FakeApiClient();
      fakeApi.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        body: {
          'data': {
            'id': 5,
            'customer_id': 6,
            'state_id': 34,
            'site_name': 'Kanpur Sauth',
            'full_address': 'Kanpur sauth',
            'is_active': true,
            'equipments_count': 3,
            'contact_name': 'Amit',
            'contact_phone': '7458086474',
            'customer': {
              'id': 6,
              'company_name': 'TCPCOP',
              'contact_person_name': 'Amit',
              'email': 'firoz.digi3@gmail.com',
              'mobile_number': '7458086474',
              'billing_address': 'Kanpur',
            },
            'state': {
              'id': 34,
              'name': 'Uttar Pradesh',
            },
          },
        },
      );

      final dataSource = CustomerSitesRemoteDataSourceImpl(apiClient: fakeApi);
      final repo = CustomerSitesRepositoryImpl(remoteDataSource: dataSource);

      final site = await repo.getMySiteById('5');

      expect(fakeApi.lastPath, ApiEndpoints.customerMySiteDetails('5'));
      expect(site.id, '5');
      expect(site.name, 'Kanpur Sauth');
      expect(site.state, 'Uttar Pradesh');
      expect(site.customerName, 'TCPCOP');
      expect(site.customer?.contactPerson, 'Amit');
      expect(site.customer?.email, 'firoz.digi3@gmail.com');
      expect(site.totalEquipment, 3);
    });
  });
}
