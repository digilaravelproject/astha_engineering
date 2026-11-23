import 'package:dio/dio.dart';

class TokenInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Attach authorization token if present
    options.headers['Authorization'] = 'Bearer dummy_token_astha';
    super.onRequest(options, handler);
  }
}
