import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/customers/data/datasources/customer_remote_datasource.dart';
import 'package:astha_engineering/features/admin/customers/data/repositories/customer_repository_impl.dart';
import 'package:astha_engineering/features/admin/customers/domain/usecases/customer_usecases.dart';
import 'package:astha_engineering/features/admin/sites/data/datasources/site_remote_datasource.dart';
import 'package:astha_engineering/features/admin/sites/data/models/site_model.dart';
import 'package:astha_engineering/features/admin/sites/data/repositories/site_repository_impl.dart';
import 'package:astha_engineering/features/admin/sites/domain/usecases/site_usecases.dart';
import 'package:astha_engineering/features/admin/sites/presentation/bloc/site_bloc.dart';

class _FakeApiClient extends ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQueryParams;
  dynamic lastPostData;
  dynamic lastPatchData;

  ResponseModel Function(String path, Map<String, dynamic>? query)? responder;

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
    if (responder != null) {
      return responder!(path, queryParameters);
    }
    return nextResponse;
  }

  @override
  Future<ResponseModel> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
  }) async {
    lastPath = path;
    lastPostData = data;
    return nextResponse;
  }

  @override
  Future<ResponseModel> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
  }) async {
    lastPath = path;
    lastPatchData = data;
    return nextResponse;
  }

  @override
  Future<ResponseModel> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
  }) async {
    lastPath = path;
    return nextResponse;
  }
}

Map<String, dynamic> _siteJson({
  int id = 3,
  String siteName = 'Jamshedpur Plant B',
  bool isActive = true,
}) {
  return {
    'id': id,
    'customer_id': 7,
    'state_id': 14,
    'site_name': siteName,
    'full_address': 'Industrial Area Phase 2',
    'latitude': '22.8046000',
    'longitude': '86.2029000',
    'email': 'plantb@tatasteel.com',
    'mobile_number': '+919820144121',
    'additional_contact_details': 'Gate 2',
    'is_active': isActive,
    'equipments_count': 4,
    'customer': {
      'id': 7,
      'company_name': 'Tata Steel Systems',
    },
    'state': {
      'id': 14,
      'name': 'Jharkhand',
      'lgd_code': '20',
      'type': 'S',
    },
    'equipments': [],
    'created_at': '2026-11-27T13:38:45.000000Z',
    'updated_at': '2026-11-27T13:38:45.000000Z',
  };
}

void main() {
  group('SiteModel', () {
    test('parses string latitude/longitude and nested customer/state accurately', () {
      final model = SiteModel.fromJson(_siteJson());

      expect(model.id, '3');
      expect(model.name, 'Jamshedpur Plant B');
      expect(model.customerId, '7');
      expect(model.customerName, 'Tata Steel Systems');
      expect(model.stateId, '14');
      expect(model.state, 'Jharkhand');
      expect(model.latitude, 22.8046);
      expect(model.longitude, 86.2029);
      expect(model.totalEquipment, 4);
      expect(model.isActive, isTrue);

      final apiPayload = model.toApiJson();
      expect(apiPayload['customer_id'], 7);
      expect(apiPayload['state_id'], 14);
      expect(apiPayload['site_name'], 'Jamshedpur Plant B');
      expect(apiPayload['status'], 'active');
    });
  });

  group('SiteRemoteDataSourceImpl & SiteRepositoryImpl', () {
    late _FakeApiClient apiClient;
    late SiteRemoteDataSourceImpl dataSource;
    late SiteRepositoryImpl repository;

    setUp(() {
      apiClient = _FakeApiClient();
      dataSource = SiteRemoteDataSourceImpl(apiClient: apiClient);
      repository = SiteRepositoryImpl(remoteDataSource: dataSource);
    });

    test('getStates returns list of Indian states from /states', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: [
          {'id': 14, 'name': 'Jharkhand', 'lgd_code': '20', 'type': 'S'},
          {'id': 27, 'name': 'Maharashtra', 'lgd_code': '27', 'type': 'S'},
        ],
      );

      final res = await repository.getStates();
      expect(apiClient.lastPath, ApiEndpoints.states);
      expect(res.failure, isNull);
      expect(res.states.length, 2);
      expect(res.states.first.name, 'Jharkhand');
    });

    test('getSites, searchSites, addSite, updateSite, and deleteSite work cleanly', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 16,
          'data': [_siteJson(id: 3)],
        },
      );
      final listRes = await repository.getSites(status: 'active');
      expect(apiClient.lastPath, ApiEndpoints.adminSiteList);
      expect(listRes.sites.length, 1);
      expect(listRes.lastPage, 2);

      final searchRes = await repository.searchSites(query: 'Jamshedpur');
      expect(apiClient.lastPath, ApiEndpoints.adminSiteSearch);
      expect(apiClient.lastQueryParams?['q'], 'Jamshedpur');
      expect(searchRes.sites.length, 1);

      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Created',
        statusCode: 201,
        body: _siteJson(id: 9),
      );
      final addRes = await repository.addSite(SiteModel.fromJson(_siteJson(id: 9)));
      expect(apiClient.lastPath, ApiEndpoints.adminSiteAdd);
      expect(apiClient.lastPostData['state_id'], 14);
      expect(addRes.site?.id, '9');

      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Updated',
        statusCode: 200,
        body: _siteJson(id: 9, isActive: false),
      );
      final updRes = await repository.updateSite(
        SiteModel.fromJson(_siteJson(id: 9, isActive: false)),
      );
      expect(apiClient.lastPath, ApiEndpoints.adminSiteUpdate('9'));
      expect(apiClient.lastPatchData['status'], 'inactive');
      expect(updRes.site?.isActive, isFalse);

      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'Deleted',
        statusCode: 200,
      );
      final delRes = await repository.deleteSite('9');
      expect(delRes.success, isTrue);
    });

    test('throws ServerException on failed response', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: false,
        message: 'Site not found',
        statusCode: 404,
      );
      expect(() => dataSource.getSiteById('999'), throwsA(isA<ServerException>()));
    });
  });

  group('SiteBloc', () {
    late _FakeApiClient apiClient;
    late SiteRepositoryImpl siteRepository;
    late CustomerRepositoryImpl customerRepository;
    late SiteBloc bloc;

    setUp(() {
      apiClient = _FakeApiClient();
      siteRepository = SiteRepositoryImpl(
        remoteDataSource: SiteRemoteDataSourceImpl(apiClient: apiClient),
      );
      customerRepository = CustomerRepositoryImpl(
        remoteDataSource: CustomerRemoteDataSourceImpl(apiClient: apiClient),
      );
      bloc = SiteBloc(
        getSitesUseCase: GetSitesUseCase(siteRepository),
        searchSitesUseCase: SearchSitesUseCase(siteRepository),
        getSiteByIdUseCase: GetSiteByIdUseCase(siteRepository),
        addSiteUseCase: AddSiteUseCase(siteRepository),
        updateSiteUseCase: UpdateSiteUseCase(siteRepository),
        deleteSiteUseCase: DeleteSiteUseCase(siteRepository),
        getStatesUseCase: GetStatesUseCase(siteRepository),
        getCustomersUseCase: GetCustomersUseCase(customerRepository),
      );
    });

    tearDown(() async {
      await bloc.close();
    });

    test('loads form options (states & customers) and supports completer refresh', () async {
      apiClient.responder = (path, query) {
        if (path == ApiEndpoints.states) {
          return const ResponseModel(
            isSuccess: true,
            message: 'OK',
            statusCode: 200,
            body: [
              {'id': 14, 'name': 'Jharkhand'},
            ],
          );
        }
        if (path == ApiEndpoints.adminCustomerList) {
          return const ResponseModel(
            isSuccess: true,
            message: 'OK',
            statusCode: 200,
            body: {
              'current_page': 1,
              'last_page': 1,
              'total': 1,
              'data': [
                {
                  'id': 7,
                  'company_name': 'Tata Steel',
                  'contact_person_name': 'Suresh',
                  'email': 's@t.com',
                  'mobile_number': '9999999999',
                  'billing_address': 'Kanpur',
                  'is_active': true,
                },
              ],
            },
          );
        }
        return ResponseModel(
          isSuccess: true,
          message: 'OK',
          statusCode: 200,
          body: {
            'current_page': 1,
            'last_page': 1,
            'total': 1,
            'data': [_siteJson(id: 3)],
          },
        );
      };

      bloc.add(const LoadSiteFormOptionsEvent(forceRefresh: true));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<SiteState>()
              .having((s) => s.states.length, 'states', 1)
              .having((s) => s.customerOptions.length, 'customers', 1),
        ),
      );

      final completer = Completer<void>();
      bloc.add(LoadSitesEvent(refresh: true, completer: completer));
      await completer.future.timeout(const Duration(seconds: 2));
      expect(completer.isCompleted, isTrue);
    });
  });
}
