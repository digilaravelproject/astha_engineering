import '../utils/logger.dart';

/// Standardized API response wrapper adapted from the Astrology network layer,
/// supporting both `res/status == 'success'` and boolean `success/status` payloads.
class ResponseModel {
  final bool isSuccess;
  final String message;
  final dynamic body;
  final int? statusCode;
  final List<ErrorDetail>? errors;
  final String? token;
  final Map<String, dynamic>? meta;

  const ResponseModel({
    required this.isSuccess,
    required this.message,
    this.body,
    this.statusCode,
    this.errors,
    this.token,
    this.meta,
  });

  factory ResponseModel.fromJson(Map<String, dynamic> json, {int? statusCode}) {
    final res = (json['res'] ?? json['status'])?.toString().toLowerCase();
    final isSuccessHttp = statusCode == null || (statusCode >= 200 && statusCode < 300);
    final success =
        res == 'success' ||
        json['success'] == true ||
        json['status'] == true ||
        (isSuccessHttp && !json.containsKey('errors') && json['status'] != false && json['success'] != false);

    List<ErrorDetail>? errors;
    if (json['errors'] is List) {
      errors = (json['errors'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ErrorDetail.fromJson)
          .toList();
    } else if (json['errors'] is Map<String, dynamic>) {
      errors = [];
      (json['errors'] as Map<String, dynamic>).forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          errors!.add(ErrorDetail(code: key, message: value.first.toString()));
        } else {
          errors!.add(ErrorDetail(code: key, message: value.toString()));
        }
      });
    }

    String message = success ? 'Success' : 'Something went wrong';
    if (json['msg'] is String && (json['msg'] as String).isNotEmpty) {
      message = json['msg'] as String;
    } else if (json['message'] is String && (json['message'] as String).isNotEmpty) {
      message = json['message'] as String;
    } else if (json['data'] is String && (json['data'] as String).isNotEmpty) {
      message = json['data'] as String;
    }

    dynamic body;
    if (json['data'] is Map || json['data'] is List) {
      body = json['data'];
    } else if (json['message'] is Map || json['message'] is List) {
      body = json['message'];
    } else if (json.containsKey('data')) {
      body = json['data'];
    } else {
      body = json;
    }

    final token = (json['token'] ?? json['access_token'] ?? (json['data'] is Map ? json['data']['token'] : null))
        ?.toString();
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : null;

    AppLogger.info(
      'ResponseModel parsed: message="$message", isSuccess=${success && isSuccessHttp}',
      'ApiClient',
    );

    return ResponseModel(
      isSuccess: success && isSuccessHttp,
      message: message,
      body: body,
      statusCode: statusCode,
      errors: errors,
      token: token,
      meta: meta,
    );
  }

  Map<String, dynamic> toJson() => {
        'isSuccess': isSuccess,
        'message': message,
        'data': body,
        'statusCode': statusCode,
        'errors': errors?.map((e) => e.toJson()).toList(),
        if (token != null) 'token': token,
        if (meta != null) 'meta': meta,
      };

  ResponseModel copyWith({
    bool? isSuccess,
    String? message,
    dynamic body,
    int? statusCode,
    List<ErrorDetail>? errors,
    String? token,
    Map<String, dynamic>? meta,
  }) {
    return ResponseModel(
      isSuccess: isSuccess ?? this.isSuccess,
      message: message ?? this.message,
      body: body ?? this.body,
      statusCode: statusCode ?? this.statusCode,
      errors: errors ?? this.errors,
      token: token ?? this.token,
      meta: meta ?? this.meta,
    );
  }

  @override
  String toString() {
    return 'ResponseModel(isSuccess: $isSuccess, message: $message, '
        'statusCode: $statusCode, errors: $errors, body: $body)';
  }
}

class ErrorDetail {
  final String? code;
  final String? message;

  const ErrorDetail({this.code, this.message});

  factory ErrorDetail.fromJson(Map<String, dynamic> json) {
    return ErrorDetail(
      code: json['code']?.toString(),
      message: json['message']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'code': code, 'message': message};

  @override
  String toString() => 'ErrorDetail(code: $code, message: $message)';
}
