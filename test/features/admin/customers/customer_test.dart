import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/multipart.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/customers/data/datasources/customer_remote_datasource.dart';
import 'package:astha_engineering/features/admin/customers/data/models/customer_model.dart';
import 'package:astha_engineering/features/admin/customers/data/repositories/customer_repository_impl.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/domain/usecases/customer_usecases.dart';
import 'package:astha_engineering/features/admin/customers/presentation/bloc/customer_bloc.dart';

class _FakeApiClient extends ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQueryParams;
  dynamic lastPatchData;
  Map<String, String>? lastMultipartFields;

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

  @override
  Future<ResponseModel> postMultipartData(
    String path,
    Map<String, String> body,
    List<MultipartBody> multipartBody, {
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
    lastMultipartFields = body;
    return nextResponse;
  }
}

Map<String, dynamic> _customerJson({
  int id = 4,
  String companyName = 'Tata Steel Systems',
  String gstNumber = '27AABCU9603R1ZM',
  String pincode = '831001',
  bool isActive = true,
  int sitesCount = 2,
}) {
  return {
    'id': id,
    'admin_id': 5,
    'company_name': companyName,
    'contact_person_name': 'Suresh Kulkarni',
    'email': 'suresh.kulkarni@tatasteel.com',
    'mobile_number': '+919820144120',
    'gst_number': gstNumber,
    'billing_address': 'Plot 4, Industrial Growth Center, Jamshedpur',
    'pincode': pincode,
    'logo_path': null,
    'logo_url': null,
    'is_active': isActive,
    'sites_count': sitesCount,
    'sites': [],
    'created_at': '2026-11-27T13:11:12.000000Z',
    'updated_at': '2026-11-27T13:11:12.000000Z',
  };
}

void main() {
  group('CustomerModel & CustomerEntity', () {
    test('parses live Customer API payload accurately and builds form fields', () {
      final model = CustomerModel.fromJson(_customerJson());

      expect(model.id, '4');
      expect(model.adminId, '5');
      expect(model.name, 'Tata Steel Systems');
      expect(model.contactPerson, 'Suresh Kulkarni');
      expect(model.phone, '+919820144120');
      expect(model.gstNumber, '27AABCU9603R1ZM');
      expect(model.pincode, '831001');
      expect(model.totalSites, 2);
      expect(model.isActive, isTrue);
      expect(model.initials, 'TS');

      final fields = model.toFormFields();
      expect(fields['company_name'], 'Tata Steel Systems');
      expect(fields['contact_person_name'], 'Suresh Kulkarni');
      expect(fields['billing_address'], 'Plot 4, Industrial Growth Center, Jamshedpur');
      expect(fields['pincode'], '831001');
      expect(fields['status'], 'active');
    });

    test('computes initials safely for empty name', () {
      const empty = CustomerEntity(
        id: '1',
        name: '',
        contactPerson: 'A',
        email: 'a@b.com',
        phone: '9999999999',
        address: 'Addr',
      );
      expect(empty.initials, 'CU');
    });
  });

  group('CustomerRemoteDataSourceImpl & CustomerRepositoryImpl', () {
    late _FakeApiClient apiClient;
    late CustomerRemoteDataSourceImpl dataSource;
    late CustomerRepositoryImpl repository;

    setUp(() {
      apiClient = _FakeApiClient();
      dataSource = CustomerRemoteDataSourceImpl(apiClient: apiClient);
      repository = CustomerRepositoryImpl(remoteDataSource: dataSource);
    });

    test('getCustomers fetches paginated customer list', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 18,
          'data': [
            _customerJson(id: 4),
            _customerJson(id: 5, companyName: 'BHEL'),
          ],
        },
      );

      final res = await repository.getCustomers(status: 'active', page: 1);

      expect(apiClient.lastPath, ApiEndpoints.adminCustomerList);
      expect(apiClient.lastQueryParams?['status'], 'active');
      expect(res.failure, isNull);
      expect(res.customers.length, 2);
      expect(res.lastPage, 2);
      expect(res.total, 18);
    });

    test('searchCustomers queries /admin/customers/search with q parameter', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 1,
          'total': 1,
          'data': [_customerJson(companyName: 'Tata Steel Systems')],
        },
      );

      final res = await repository.searchCustomers(query: 'Tata');

      expect(apiClient.lastPath, ApiEndpoints.adminCustomerSearch);
      expect(apiClient.lastQueryParams?['q'], 'Tata');
      expect(res.customers.single.name, 'Tata Steel Systems');
    });

    test('addCustomer, updateCustomer, and deleteCustomer call expected endpoints', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Customer created successfully.',
        statusCode: 201,
        body: _customerJson(id: 9),
      );
      final created = await repository.addCustomer(
        CustomerModel.fromJson(_customerJson(id: 9)),
      );
      expect(apiClient.lastPath, ApiEndpoints.adminCustomerAdd);
      expect(apiClient.lastMultipartFields?['company_name'], 'Tata Steel Systems');
      expect(created.customer?.id, '9');

      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Updated',
        statusCode: 200,
        body: _customerJson(id: 9, isActive: false),
      );
      final updated = await repository.updateCustomer(
        CustomerModel.fromJson(_customerJson(id: 9, isActive: false)),
      );
      expect(apiClient.lastPath, ApiEndpoints.adminCustomerUpdate('9'));
      expect(apiClient.lastPatchData['status'], 'inactive');
      expect(updated.customer?.isActive, isFalse);

      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'Customer deleted successfully.',
        statusCode: 200,
      );
      final deleted = await repository.deleteCustomer('9');
      expect(apiClient.lastPath, ApiEndpoints.adminCustomerDelete('9'));
      expect(deleted.success, isTrue);
    });

    test('throws ServerException directly from data source on failure', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: false,
        message: 'Not found',
        statusCode: 404,
      );

      expect(
        () => dataSource.getCustomerById('999'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('CustomerBloc', () {
    late _FakeApiClient apiClient;
    late CustomerRepositoryImpl repository;
    late CustomerBloc bloc;

    setUp(() {
      apiClient = _FakeApiClient();
      repository = CustomerRepositoryImpl(
        remoteDataSource: CustomerRemoteDataSourceImpl(apiClient: apiClient),
      );
      bloc = CustomerBloc(
        getCustomersUseCase: GetCustomersUseCase(repository),
        searchCustomersUseCase: SearchCustomersUseCase(repository),
        getCustomerByIdUseCase: GetCustomerByIdUseCase(repository),
        getCustomerSitesUseCase: GetCustomerSitesUseCase(repository),
        addCustomerUseCase: AddCustomerUseCase(repository),
        updateCustomerUseCase: UpdateCustomerUseCase(repository),
        deleteCustomerUseCase: DeleteCustomerUseCase(repository),
      );
    });

    tearDown(() async {
      await bloc.close();
    });

    test('loads, paginates, updates, and deletes customers cleanly', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 2,
          'data': [_customerJson(id: 1, companyName: 'Tata Steel')],
        },
      );

      bloc.add(const LoadCustomersEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<CustomerState>()
              .having((s) => s.status, 'status', CustomerViewStatus.loaded)
              .having((s) => s.customers.length, 'count', 1)
              .having((s) => s.hasMore, 'hasMore', isTrue),
        ),
      );

      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: {
          'current_page': 2,
          'last_page': 2,
          'total': 2,
          'data': [_customerJson(id: 2, companyName: 'BHEL')],
        },
      );
      bloc.add(const LoadMoreCustomersEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<CustomerState>()
              .having((s) => s.customers.length, 'count', 2)
              .having((s) => s.hasMore, 'hasMore', isFalse),
        ),
      );

      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'Deleted',
        statusCode: 200,
      );
      bloc.add(const DeleteCustomerSubmitEvent('1'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<CustomerState>()
              .having((s) => s.actionStatus, 'actionStatus', CustomerActionStatus.success)
              .having((s) => s.actionType, 'actionType', CustomerActionType.delete)
              .having((s) => s.customers.map((e) => e.id).toList(), 'remaining', ['2']),
        ),
      );
    });

    test('refresh completer finishes cleanly even when response data is identical', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 1,
          'total': 1,
          'data': [_customerJson(id: 1, companyName: 'Tata Steel')],
        },
      );

      final firstCompleter = Completer<void>();
      bloc.add(LoadCustomersEvent(refresh: true, completer: firstCompleter));
      await firstCompleter.future.timeout(const Duration(seconds: 2));

      final secondCompleter = Completer<void>();
      bloc.add(LoadCustomersEvent(refresh: true, completer: secondCompleter));
      await secondCompleter.future.timeout(const Duration(seconds: 2));
      expect(secondCompleter.isCompleted, isTrue);
    });

    test('loads paginated customer sites via adminCustomerSites endpoint', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 2,
          'data': [
            {
              'id': 5,
              'customer_id': 6,
              'state_id': 34,
              'site_name': 'Kanpur South Plant',
              'full_address': 'Industrial Estate Kanpur',
              'is_active': true,
              'equipments_count': 3,
              'state': {'id': 34, 'name': 'Uttar Pradesh'},
            },
          ],
        },
      );

      bloc.add(const LoadCustomerSitesEvent('6'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<CustomerState>()
              .having((s) => s.customerSites.length, 'sites', 1)
              .having((s) => s.hasMoreCustomerSites, 'hasMore', isTrue),
        ),
      );
      expect(apiClient.lastPath, ApiEndpoints.adminCustomerSites('6'));
    });
  });
}
