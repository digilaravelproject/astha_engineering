import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/multipart.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/officers/data/datasources/officer_remote_datasource.dart';
import 'package:astha_engineering/features/admin/officers/data/models/officer_model.dart';
import 'package:astha_engineering/features/admin/officers/data/repositories/officer_repository_impl.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/domain/usecases/officer_usecases.dart';
import 'package:astha_engineering/features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

class _FakeApiClient extends ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQueryParams;
  dynamic lastPatchData;
  Map<String, String>? lastMultipartFields;
  List<MultipartBody>? lastMultipartFiles;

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
    lastMultipartFiles = multipartBody;
    return nextResponse;
  }
}

Map<String, dynamic> _staffJson({
  int id = 4,
  int adminId = 5,
  String fullName = 'Rajesh Nair',
  String employeeId = 'AE-OFF-018',
  bool isActive = true,
  String? profileImagePath,
  String? profileImageUrl,
}) {
  return {
    'id': id,
    'admin_id': adminId,
    'full_name': fullName,
    'email': 'rajesh.nair@asthaengineering.in',
    'mobile_number': '+919820144120',
    'employee_id': employeeId,
    'certification': 'ISO 9001 Field Inspector Level 2',
    'role': 'inspector',
    'profile_image_path': profileImagePath,
    'profile_image_url': profileImageUrl,
    'is_active': isActive,
    'created_at': '2026-11-27T12:56:35.000000Z',
    'updated_at': '2026-11-27T13:02:47.000000Z',
    'active_assignments_count': 3,
    'completed_audits_count': 142,
  };
}

void main() {
  group('OfficerModel & OfficerEntity', () {
    test('parses live Staff API payload accurately and builds form fields', () {
      final model = OfficerModel.fromJson(
        _staffJson(
          profileImagePath: 'staff-profile-images/avatar.jpg',
          profileImageUrl: 'https://example.com/storage/staff-profile-images/avatar.jpg',
          isActive: true,
        ),
      );

      expect(model.id, '4');
      expect(model.adminId, '5');
      expect(model.name, 'Rajesh Nair');
      expect(model.officerCode, 'AE-OFF-018');
      expect(model.phone, '+919820144120');
      expect(model.certification, 'ISO 9001 Field Inspector Level 2');
      expect(model.role, UserRole.inspectionOfficer);
      expect(model.profileImagePath, 'staff-profile-images/avatar.jpg');
      expect(model.avatarUrl, 'https://example.com/storage/staff-profile-images/avatar.jpg');
      expect(model.activeInspectionsCount, 3);
      expect(model.completedCount, 142);
      expect(model.isActive, isTrue);
      expect(model.createdAt, DateTime.parse('2026-11-27T12:56:35.000000Z'));
      expect(model.updatedAt, DateTime.parse('2026-11-27T13:02:47.000000Z'));
      expect(model.initials, 'RN');

      final fields = model.toFormFields();
      expect(fields['full_name'], 'Rajesh Nair');
      expect(fields['employee_id'], 'AE-OFF-018');
      expect(fields['role'], 'inspector');
      expect(fields['status'], 'active');
    });

    test('computes initials safely for single-word and empty names', () {
      const single = OfficerEntity(
        id: '1',
        name: 'A',
        officerCode: 'AE-1',
        email: 'a@b.com',
        phone: '9999999999',
      );
      const empty = OfficerEntity(
        id: '2',
        name: '',
        officerCode: 'AE-2',
        email: 'a@b.com',
        phone: '9999999999',
      );
      expect(single.initials, 'A');
      expect(empty.initials, 'OF');
    });
  });

  group('OfficerRemoteDataSourceImpl & OfficerRepositoryImpl', () {
    late _FakeApiClient apiClient;
    late OfficerRemoteDataSourceImpl dataSource;
    late OfficerRepositoryImpl repository;

    setUp(() {
      apiClient = _FakeApiClient();
      dataSource = OfficerRemoteDataSourceImpl(apiClient: apiClient);
      repository = OfficerRepositoryImpl(remoteDataSource: dataSource);
    });

    test('getOfficers fetches paginated staff list with role=inspector', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 16,
          'data': [_staffJson(id: 4), _staffJson(id: 5, fullName: 'Amit Verma')],
        },
      );

      final result = await repository.getOfficers(
        role: UserRole.inspectionOfficer.staffRoleCode,
        status: 'active',
        page: 1,
        perPage: 15,
      );

      expect(apiClient.lastPath, ApiEndpoints.adminStaffList);
      expect(apiClient.lastQueryParams?['role'], 'inspector');
      expect(apiClient.lastQueryParams?['status'], 'active');
      expect(result.failure, isNull);
      expect(result.officers.length, 2);
      expect(result.currentPage, 1);
      expect(result.lastPage, 2);
      expect(result.total, 16);
    });

    test('searchOfficers queries /admin/staff/search with q parameter', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Success',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 1,
          'total': 1,
          'data': [_staffJson(fullName: 'Priya Deshpande')],
        },
      );

      final result = await repository.searchOfficers(
        query: 'Priya',
        role: UserRole.inspectionOfficer.staffRoleCode,
      );

      expect(apiClient.lastPath, ApiEndpoints.adminStaffSearch);
      expect(apiClient.lastQueryParams?['q'], 'Priya');
      expect(result.officers.single.name, 'Priya Deshpande');
    });

    test('addOfficer sends multipart fields and returns created officer', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Staff created successfully.',
        statusCode: 201,
        body: _staffJson(id: 10),
      );

      final input = OfficerModel.fromJson(_staffJson(id: 10));
      final res = await repository.addOfficer(input);

      expect(apiClient.lastPath, ApiEndpoints.adminStaffAdd);
      expect(apiClient.lastMultipartFields?['role'], 'inspector');
      expect(res.failure, isNull);
      expect(res.officer?.id, '10');
    });

    test('updateOfficer sends PATCH payload and deleteOfficer calls DELETE', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Staff updated successfully.',
        statusCode: 200,
        body: _staffJson(id: 10, isActive: false),
      );

      final updated = OfficerModel.fromJson(_staffJson(id: 10, isActive: false));
      final updRes = await repository.updateOfficer(updated);
      expect(apiClient.lastPath, ApiEndpoints.adminStaffUpdate('10'));
      expect(apiClient.lastPatchData['status'], 'inactive');
      expect(updRes.officer?.isActive, isFalse);

      apiClient.nextResponse = const ResponseModel(
        isSuccess: true,
        message: 'Staff deleted successfully.',
        statusCode: 200,
      );
      final delRes = await repository.deleteOfficer('10');
      expect(apiClient.lastPath, ApiEndpoints.adminStaffDelete('10'));
      expect(delRes.success, isTrue);
    });

    test('updateOfficerImage posts multipart with _method=PATCH', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Photo updated.',
        statusCode: 200,
        body: _staffJson(id: 4, profileImageUrl: 'https://cdn/img.png'),
      );

      final res = await repository.updateOfficerImage(
        id: '4',
        profileImage: File('/tmp/fake.png'),
      );

      expect(apiClient.lastPath, ApiEndpoints.adminStaffUpdateImage('4'));
      expect(apiClient.lastMultipartFields?['_method'], 'PATCH');
      expect(apiClient.lastMultipartFiles?.first.key, 'profile_image');
      expect(res.officer?.avatarUrl, 'https://cdn/img.png');
    });

    test('returns ServerFailure when backend responds with validation error', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: false,
        message: 'The email has already been taken.',
        statusCode: 422,
        errors: [ErrorDetail(code: 'email', message: 'The email has already been taken.')],
      );

      final result = await repository.addOfficer(OfficerModel.fromJson(_staffJson()));
      expect(result.officer, isNull);
      expect(result.failure?.message, 'The email has already been taken.');
    });

    test('throws ServerException directly from data source on failure response', () async {
      apiClient.nextResponse = const ResponseModel(
        isSuccess: false,
        message: 'Not found',
        statusCode: 404,
      );

      expect(
        () => dataSource.getOfficerById('999'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('OfficerBloc', () {
    late _FakeApiClient apiClient;
    late OfficerRepositoryImpl repository;
    late OfficerBloc bloc;

    setUp(() {
      apiClient = _FakeApiClient();
      repository = OfficerRepositoryImpl(
        remoteDataSource: OfficerRemoteDataSourceImpl(apiClient: apiClient),
      );
      bloc = OfficerBloc(
        getOfficersUseCase: GetOfficersUseCase(repository),
        searchOfficersUseCase: SearchOfficersUseCase(repository),
        getOfficerByIdUseCase: GetOfficerByIdUseCase(repository),
        addOfficerUseCase: AddOfficerUseCase(repository),
        updateOfficerUseCase: UpdateOfficerUseCase(repository),
        updateOfficerImageUseCase: UpdateOfficerImageUseCase(repository),
        deleteOfficerUseCase: DeleteOfficerUseCase(repository),
      );
    });

    tearDown(() async {
      await bloc.close();
    });

    test('loads, paginates, searches, edits, and deletes officers cleanly', () async {
      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'OK',
        statusCode: 200,
        body: {
          'current_page': 1,
          'last_page': 2,
          'total': 2,
          'data': [_staffJson(id: 1, fullName: 'Rajesh Nair')],
        },
      );

      bloc.add(const LoadOfficersEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<OfficerState>()
              .having((s) => s.status, 'status', OfficerViewStatus.loaded)
              .having((s) => s.officers.length, 'count', 1)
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
          'data': [_staffJson(id: 2, fullName: 'Amit Verma')],
        },
      );

      bloc.add(const LoadMoreOfficersEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<OfficerState>()
              .having((s) => s.officers.length, 'count', 2)
              .having((s) => s.hasMore, 'hasMore', isFalse),
        ),
      );

      apiClient.nextResponse = ResponseModel(
        isSuccess: true,
        message: 'Deleted',
        statusCode: 200,
      );
      bloc.add(const DeleteOfficerSubmitEvent('1'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<OfficerState>()
              .having((s) => s.actionStatus, 'actionStatus', OfficerActionStatus.success)
              .having((s) => s.actionType, 'actionType', OfficerActionType.delete)
              .having((s) => s.officers.map((e) => e.id).toList(), 'remaining', ['2']),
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
          'data': [_staffJson(id: 1, fullName: 'Rajesh Nair')],
        },
      );

      final firstCompleter = Completer<void>();
      bloc.add(LoadOfficersEvent(refresh: true, completer: firstCompleter));
      await firstCompleter.future.timeout(const Duration(seconds: 2));

      final secondCompleter = Completer<void>();
      bloc.add(LoadOfficersEvent(refresh: true, completer: secondCompleter));
      await secondCompleter.future.timeout(const Duration(seconds: 2));
      expect(secondCompleter.isCompleted, isTrue);
    });
  });
}
