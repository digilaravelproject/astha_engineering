import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/common/auth/domain/repositories/auth_repository.dart';
import '../../features/common/auth/presentation/bloc/auth_bloc.dart';
import '../../routes/app_routes.dart';
import '../constants/app_colors.dart';
import '../di/injection_container.dart';
import '../services/local_storage_service.dart';
import '../services/token_manager.dart';
import '../utils/app_navigation.dart';
import '../utils/logger.dart';
import 'api_client.dart';
import 'response_model.dart';

/// Centralized API response and error handler adapted from the Astrology network layer.
class ApiChecker {
  ApiChecker._();

  static bool isLoggingOut = false;

  static void handleResponse(
    ResponseModel response, {
    bool showSuccess = false,
    bool showError = true,
  }) {
    if (response.isSuccess) {
      if (showSuccess) {
        _showSnackBar(response.message, isError: false);
      }
    } else if (showError) {
      final errorMsg = (response.errors != null && response.errors!.isNotEmpty)
          ? (response.errors!.first.message ?? response.message)
          : response.message;
      _showSnackBar(errorMsg, isError: true);
    }
  }

  static Response<dynamic> checkResponse(
    Response<dynamic> response, {
    bool showToaster = false,
  }) {
    switch (response.statusCode) {
      case 200:
      case 201:
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final res = (data['res'] ?? data['status'])?.toString().toLowerCase();
          final explicitlyFailed =
              data['success'] == false || data['status'] == false || res == 'error' || res == 'fail';
          if (!explicitlyFailed) {
            return response;
          }
          final errorMessage = data['msg']?.toString() ??
              data['message']?.toString() ??
              'Something went wrong';
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            error: errorMessage,
          );
        }
        return response;

      case 401:
        if (response.requestOptions.extra['skip_auth_logout'] != true) {
          _logout();
        }
        final errorMessage = response.data is Map
            ? (response.data['msg'] ?? response.data['message'] ?? 'Unauthorized')
                .toString()
            : 'Unauthorized';
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: errorMessage,
        );

      case 403:
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Forbidden',
        );

      case 404:
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Not Found',
        );

      case 422:
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Validation Error',
        );

      case 500:
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Server Error',
        );

      default:
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Something went wrong',
        );
    }
  }

  static ResponseModel handleError(
    dynamic error, {
    bool showToaster = false,
  }) {
    final responseModel = _processError(error);
    if (showToaster) {
      handleResponse(responseModel, showSuccess: false, showError: true);
    }
    return responseModel;
  }

  static ResponseModel _processError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return const ResponseModel(
            isSuccess: false,
            message: 'Connection timeout',
            statusCode: 408,
          );
        case DioExceptionType.sendTimeout:
          return const ResponseModel(
            isSuccess: false,
            message: 'Send timeout',
            statusCode: 408,
          );
        case DioExceptionType.receiveTimeout:
          return const ResponseModel(
            isSuccess: false,
            message: 'Receive timeout',
            statusCode: 408,
          );
        case DioExceptionType.badCertificate:
          return const ResponseModel(
            isSuccess: false,
            message: 'Bad certificate',
            statusCode: 495,
          );
        case DioExceptionType.badResponse:
          if (error.response?.statusCode == 401) {
            if (error.requestOptions.extra['skip_auth_logout'] != true) {
              _logout();
            }
            final errorMessage = error.response?.data is Map
                ? (error.response?.data['msg'] ??
                        error.response?.data['message'] ??
                        'Unauthorized')
                    .toString()
                : 'Unauthorized';
            return ResponseModel(
              isSuccess: false,
              message: errorMessage,
              statusCode: 401,
            );
          }
          if (error.response?.data is Map<String, dynamic>) {
            try {
              final parsed = ResponseModel.fromJson(
                error.response!.data as Map<String, dynamic>,
                statusCode: error.response?.statusCode,
              );
              return parsed.copyWith(isSuccess: false);
            } catch (_) {}
          }
          return ResponseModel(
            isSuccess: false,
            message: error.error?.toString() ?? 'Something went wrong',
            statusCode: error.response?.statusCode,
          );
        case DioExceptionType.cancel:
          return const ResponseModel(
            isSuccess: false,
            message: 'Request cancelled',
            statusCode: 499,
          );
        case DioExceptionType.connectionError:
          return const ResponseModel(
            isSuccess: false,
            message: 'No internet connection',
          );
        default:
          return const ResponseModel(
            isSuccess: false,
            message: 'Something went wrong',
            statusCode: 500,
          );
      }
    }

    AppLogger.error('Unexpected API error', error, null, 'ApiChecker');
    return const ResponseModel(
      isSuccess: false,
      message: 'Something went wrong',
      statusCode: 500,
    );
  }

  static ResponseModel checkApi(
    Response<dynamic> response, {
    bool showToaster = false,
  }) {
    final statusCode = response.statusCode ?? 500;

    if (statusCode == 401) {
      final errorMessage = response.data is Map
          ? (response.data['msg'] ??
                  response.data['message'] ??
                  'Session expired. Please login again.')
              .toString()
          : 'Session expired. Please login again.';
      if (showToaster && !isLoggingOut) {
        _showSnackBar(errorMessage, isError: true);
      }
      if (response.requestOptions.extra['skip_auth_logout'] != true) {
        _logout();
      }
      return ResponseModel(
        isSuccess: false,
        message: errorMessage,
        statusCode: 401,
      );
    }

    if (statusCode < 200 || statusCode >= 300) {
      if (response.data is Map<String, dynamic>) {
        final responseModel = ResponseModel.fromJson(
          response.data as Map<String, dynamic>,
          statusCode: statusCode,
        );
        if (showToaster && !isLoggingOut) {
          handleResponse(responseModel, showSuccess: false, showError: true);
        }
        return responseModel;
      }
      return ResponseModel(
        isSuccess: false,
        message: 'Something went wrong',
        statusCode: statusCode,
      );
    }

    final result = response.data is Map<String, dynamic>
        ? ResponseModel.fromJson(
            response.data as Map<String, dynamic>,
            statusCode: statusCode,
          )
        : ResponseModel(
            isSuccess: true,
            message: 'Success',
            body: response.data,
            statusCode: statusCode,
          );

    if (showToaster) {
      handleResponse(result, showSuccess: true, showError: true);
    }
    return result;
  }

  static void _showSnackBar(String message, {required bool isError}) {
    final messenger = AppNavigation.scaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  static Future<void> _logout() async {
    if (isLoggingOut) return;
    isLoggingOut = true;

    try {
      if (sl.isRegistered<AuthRepository>()) {
        await sl<AuthRepository>().clearLocalSession();
      } else {
        await TokenManager.clearToken();
        if (sl.isRegistered<LocalStorageService>()) {
          await sl<LocalStorageService>().clearAll();
        }
        if (sl.isRegistered<ApiClient>()) {
          await sl<ApiClient>().clearCache();
        }
      }

      final nav = AppNavigation.navigatorKey.currentState;
      final ctx = AppNavigation.navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        try {
          ctx.read<AuthBloc>().add(SessionExpiredEvent());
        } catch (_) {}
      }
      nav?.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    } catch (_) {
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        isLoggingOut = false;
      });
    }
  }
}
