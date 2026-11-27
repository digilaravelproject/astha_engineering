import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only compact single-line HTTP logger displaying Base URL, Endpoint, Full URL,
/// Auth Token, Headers, Query Params, Request Body, and JSON Response without multi-line indentation.
class ApiLogger {
  ApiLogger._();

  static void logRequest(RequestOptions options, {required bool isNoAuth, required String token}) {
    if (!kDebugMode) return;

    final fullUrl = '${options.baseUrl}${options.path}';
    final buffer = StringBuffer()
      ..writeln('╔══════════════════════ API REQUEST ══════════════════════')
      ..writeln('║ Method       : ${options.method}')
      ..writeln('║ Base URL     : ${options.baseUrl}')
      ..writeln('║ Endpoint     : ${options.path}')
      ..writeln('║ Full URL     : $fullUrl')
      ..writeln('║ Auth Mode    : ${isNoAuth ? "Public (no_auth)" : "Bearer Authenticated"}')
      ..writeln('║ Token        : ${token.isNotEmpty ? token : "none"}')
      ..writeln('║ Headers      : ${_formatSingleLine(options.headers)}')
      ..writeln('║ Query Params : ${_formatSingleLine(options.queryParameters)}')
      ..writeln('║ Request Body : ${_formatRequestData(options.data)}')
      ..writeln('╚═════════════════════════════════════════════════════════');

    _printLines(buffer.toString());
  }

  static void logResponse(Response<dynamic> response) {
    if (!kDebugMode) return;

    final options = response.requestOptions;
    final fullUrl = '${options.baseUrl}${options.path}';
    final startMs = options.extra['start_time_ms'] as int?;
    final elapsedMs = startMs != null ? DateTime.now().millisecondsSinceEpoch - startMs : null;
    final durationLabel = elapsedMs != null ? ' (${elapsedMs}ms)' : '';

    final buffer = StringBuffer()
      ..writeln('╔═════════════════════ API RESPONSE ══════════════════════')
      ..writeln('║ Method       : ${options.method}')
      ..writeln('║ Status Code  : ${response.statusCode}$durationLabel')
      ..writeln('║ Base URL     : ${options.baseUrl}')
      ..writeln('║ Endpoint     : ${options.path}')
      ..writeln('║ Full URL     : $fullUrl')
      ..writeln('║ Resp Headers : ${_formatSingleLine(response.headers.map)}')
      ..writeln('║ Response Body: ${_formatSingleLine(response.data)}')
      ..writeln('╚═════════════════════════════════════════════════════════');

    _printLines(buffer.toString());
  }

  static void logError(DioException error) {
    if (!kDebugMode) return;

    final options = error.requestOptions;
    final fullUrl = '${options.baseUrl}${options.path}';
    final buffer = StringBuffer()
      ..writeln('╔═══════════════════════ API ERROR ═══════════════════════')
      ..writeln('║ Method       : ${options.method}')
      ..writeln('║ Status Code  : ${error.response?.statusCode ?? "N/A"}')
      ..writeln('║ Error Type   : ${error.type}')
      ..writeln('║ Base URL     : ${options.baseUrl}')
      ..writeln('║ Endpoint     : ${options.path}')
      ..writeln('║ Full URL     : $fullUrl')
      ..writeln('║ Req Headers  : ${_formatSingleLine(options.headers)}')
      ..writeln('║ Request Body : ${_formatRequestData(options.data)}')
      ..writeln('║ Error Body   : ${_formatSingleLine(error.response?.data ?? error.message ?? error.error?.toString())}')
      ..writeln('╚═════════════════════════════════════════════════════════');

    _printLines(buffer.toString());
  }

  static String _formatRequestData(dynamic data) {
    if (data == null) return 'null';
    if (data is FormData) {
      final map = <String, dynamic>{
        'fields': {for (final f in data.fields) f.key: f.value},
        'files': [
          for (final f in data.files) {'key': f.key, 'filename': f.value.filename}
        ],
      };
      return jsonEncode(map);
    }
    return _formatSingleLine(data);
  }

  static String _formatSingleLine(dynamic value) {
    if (value == null) return 'null';
    if (value is Map || value is List) {
      try {
        return jsonEncode(value);
      } catch (_) {
        return value.toString().replaceAll(RegExp(r'\s+'), ' ');
      }
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          return jsonEncode(jsonDecode(trimmed));
        } catch (_) {}
      }
      return trimmed.replaceAll('\n', ' ');
    }
    return value.toString().replaceAll('\n', ' ');
  }

  static void _printLines(String block) {
    for (final line in block.split('\n')) {
      if (line.isNotEmpty) {
        debugPrint(line);
      }
    }
  }
}
