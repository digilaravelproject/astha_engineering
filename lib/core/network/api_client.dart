import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' hide FormData, MultipartFile;
import 'package:dio/dio.dart' as dio;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_endpoints.dart';
import '../services/token_manager.dart';
import '../utils/logger.dart';
import 'api_checker.dart';
import 'api_logger.dart';
import 'multipart.dart';
import 'network_info.dart';
import 'response_model.dart';

/// Production Dio API client modeled after the Astrology app's `ApiClient`:
/// supports Bearer token injection (`no_auth` bypass), connection & backoff retries,
/// silent cache callbacks, multipart uploads, and normalized `ResponseModel` parsing.
class ApiClient {
  final Dio _dio;

  ApiClient({Dio? dioClient}) : _dio = dioClient ?? Dio() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio.options = BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      contentType: 'application/json',
      headers: {
        'Accept': 'application/json',
      },
      validateStatus: (status) => status == null ? false : status < 500,
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          String token = '';
          final isNoAuth = options.headers['no_auth'] == true;
          if (isNoAuth) {
            options.extra['skip_auth_logout'] = true;
            options.headers.remove('no_auth');
          } else {
            token = await TokenManager.getToken();
            if (token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          if (ApiChecker.isLoggingOut) {
            return handler.reject(
              dio.DioException(
                requestOptions: options,
                error: 'Unauthorized/Logging Out',
                type: dio.DioExceptionType.cancel,
              ),
            );
          }

          if (options.data is! dio.FormData) {
            options.headers['Content-Type'] = 'application/json';
          }
          options.headers['Accept'] = 'application/json';
          options.extra['start_time_ms'] = DateTime.now().millisecondsSinceEpoch;

          ApiLogger.logRequest(options, isNoAuth: isNoAuth, token: token);

          return handler.next(options);
        },
        onResponse: (response, handler) {
          ApiLogger.logResponse(response);
          return handler.next(response);
        },
        onError: (error, handler) async {
          ApiLogger.logError(error);

          final opts = error.requestOptions;
          final currentRetry = (opts.extra['retry_count'] as int?) ?? 0;
          if ((error.type == DioExceptionType.connectionTimeout ||
                  error.type == DioExceptionType.sendTimeout ||
                  error.type == DioExceptionType.connectionError) &&
              currentRetry < 2) {
            opts.extra['retry_count'] = currentRetry + 1;
            AppLogger.info(
              '🔄 Retrying (${currentRetry + 1}/2): ${opts.path}',
              'ApiClient',
            );
            try {
              final response = await _dio.fetch(opts);
              return handler.resolve(response);
            } catch (retryError) {
              if (retryError is DioException) {
                return handler.next(retryError);
              }
            }
          }

          return handler.next(error);
        },
      ),
    );
  }

  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith('silent_cache_')) {
          await prefs.remove(key);
        }
      }
      AppLogger.info('🗑️ Cache cleared successfully', 'ApiClient');
    } catch (e) {
      AppLogger.error('Failed to clear cache', e, null, 'ApiClient');
    }
  }

  Future<ResponseModel> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    Function(ResponseModel)? onCacheData,
    bool handleError = true,
    bool showToaster = false,
    bool checkInternet = true,
  }) async {
    if (checkInternet && !(await NetworkInfoImpl.checkConnectivity())) {
      return const ResponseModel(
        isSuccess: false,
        message: 'No internet connection',
      );
    }

    String cacheKey = 'silent_cache_$path';
    if (queryParameters != null) {
      cacheKey += '_${jsonEncode(queryParameters)}';
    }

    if (onCacheData != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedString = prefs.getString(cacheKey);
        if (cachedString != null) {
          final jsonMap = jsonDecode(cachedString) as Map<String, dynamic>;
          onCacheData(ResponseModel.fromJson(jsonMap, statusCode: 200));
        }
      } catch (e) {
        AppLogger.error('Failed to read silent cache', e, null, 'ApiClient');
      }
    }

    const int maxRetries = 3;
    const List<int> backoffs = [1, 2, 4];

    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await _dio.get(
          path,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
          onReceiveProgress: onReceiveProgress,
        );

        final parsed = _parseResponse(
          response,
          handleError: handleError,
          showToaster: showToaster,
        );

        if (onCacheData != null && parsed.isSuccess && response.data is Map) {
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(cacheKey, jsonEncode(response.data));
          } catch (_) {}
        }

        return parsed;
      } catch (e) {
        if (_shouldStopRetrying(e, attempt, maxRetries)) {
          return ApiChecker.handleError(e, showToaster: showToaster);
        }
        await Future.delayed(Duration(seconds: backoffs[attempt]));
      }
    }

    return const ResponseModel(
      isSuccess: false,
      message: 'Failed after retries',
    );
  }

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
    if (checkInternet && !(await NetworkInfoImpl.checkConnectivity())) {
      return const ResponseModel(
        isSuccess: false,
        message: 'No internet connection',
      );
    }

    const int maxRetries = 3;
    const List<int> backoffs = [1, 2, 4];

    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await _dio.post(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
          onSendProgress: onSendProgress,
          onReceiveProgress: onReceiveProgress,
        );

        return _parseResponse(
          response,
          handleError: handleError,
          showToaster: showToaster,
        );
      } catch (e) {
        if (_shouldStopRetrying(e, attempt, maxRetries)) {
          return ApiChecker.handleError(e, showToaster: showToaster);
        }
        await Future.delayed(Duration(seconds: backoffs[attempt]));
      }
    }

    return const ResponseModel(
      isSuccess: false,
      message: 'Failed after retries',
    );
  }

  Future<ResponseModel> put(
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
    if (checkInternet && !(await NetworkInfoImpl.checkConnectivity())) {
      return const ResponseModel(
        isSuccess: false,
        message: 'No internet connection',
      );
    }

    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return _parseResponse(
        response,
        handleError: handleError,
        showToaster: showToaster,
      );
    } catch (e) {
      return ApiChecker.handleError(e, showToaster: showToaster);
    }
  }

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
    if (checkInternet && !(await NetworkInfoImpl.checkConnectivity())) {
      return const ResponseModel(
        isSuccess: false,
        message: 'No internet connection',
      );
    }

    try {
      final response = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return _parseResponse(
        response,
        handleError: handleError,
        showToaster: showToaster,
      );
    } catch (e) {
      return ApiChecker.handleError(e, showToaster: showToaster);
    }
  }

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
    if (checkInternet && !(await NetworkInfoImpl.checkConnectivity())) {
      return const ResponseModel(
        isSuccess: false,
        message: 'No internet connection',
      );
    }

    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return _parseResponse(
        response,
        handleError: handleError,
        showToaster: showToaster,
      );
    } catch (e) {
      return ApiChecker.handleError(e, showToaster: showToaster);
    }
  }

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
    if (checkInternet && !(await NetworkInfoImpl.checkConnectivity())) {
      return const ResponseModel(
        isSuccess: false,
        message: 'No internet connection',
      );
    }

    try {
      final formData = dio.FormData();
      body.forEach((key, value) {
        formData.fields.add(MapEntry(key, value));
      });

      for (final item in multipartBody) {
        final File? file = item.file;
        if (file != null) {
          final fileName = item.fileName ?? file.path.split(Platform.pathSeparator).last;
          formData.files.add(
            MapEntry(
              item.key,
              await dio.MultipartFile.fromFile(file.path, filename: fileName),
            ),
          );
        }
      }

      final response = await _dio.post(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      return _parseResponse(
        response,
        handleError: handleError,
        showToaster: showToaster,
      );
    } catch (e) {
      return ApiChecker.handleError(e, showToaster: showToaster);
    }
  }

  ResponseModel _parseResponse(
    Response<dynamic> response, {
    required bool handleError,
    required bool showToaster,
  }) {
    if (handleError) {
      final checked = ApiChecker.checkResponse(
        response,
        showToaster: showToaster,
      );
      if (checked.data is Map<String, dynamic>) {
        return ResponseModel.fromJson(
          checked.data as Map<String, dynamic>,
          statusCode: checked.statusCode,
        );
      }
      return ResponseModel(
        isSuccess: true,
        message: 'Success',
        body: checked.data,
        statusCode: checked.statusCode,
      );
    }
    return ApiChecker.checkApi(response, showToaster: showToaster);
  }

  bool _shouldStopRetrying(dynamic error, int attempt, int maxRetries) {
    final isLastAttempt = attempt >= maxRetries;
    bool isClientError = false;
    bool isCancel = false;
    if (error is dio.DioException) {
      final statusCode = error.response?.statusCode;
      isClientError = statusCode != null && statusCode >= 400 && statusCode < 500;
      isCancel = error.type == dio.DioExceptionType.cancel;
    }
    return isLastAttempt || isClientError || isCancel;
  }
}
