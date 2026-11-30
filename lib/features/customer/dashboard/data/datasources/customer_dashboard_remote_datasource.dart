import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import '../models/customer_dashboard_model.dart';

abstract class CustomerDashboardRemoteDataSource {
  Future<CustomerDashboardDataModel> fetchCustomerDashboard();
}

class CustomerDashboardRemoteDataSourceImpl
    implements CustomerDashboardRemoteDataSource {
  final ApiClient apiClient;

  CustomerDashboardRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<CustomerDashboardDataModel> fetchCustomerDashboard() async {
    final response =
        await apiClient.get(ApiEndpoints.customerDashboardCounts);
    _ensureSuccess(response);

    final rawBody = response.body;
    final Map<String, dynamic> data;
    if (rawBody is Map<String, dynamic>) {
      data = (rawBody['data'] is Map<String, dynamic>)
          ? rawBody['data'] as Map<String, dynamic>
          : rawBody;
    } else if (rawBody is Map) {
      final map = Map<String, dynamic>.from(rawBody);
      data = (map['data'] is Map)
          ? Map<String, dynamic>.from(map['data'] as Map)
          : map;
    } else {
      data = {};
    }

    return CustomerDashboardDataModel.fromJson(data);
  }

  void _ensureSuccess(ResponseModel response) {
    if (!response.isSuccess) {
      final detailMsg = (response.errors != null && response.errors!.isNotEmpty)
          ? response.errors!.first.message
          : null;
      throw ServerException(
        message: (detailMsg != null && detailMsg.isNotEmpty)
            ? detailMsg
            : response.message,
        statusCode: response.statusCode,
      );
    }
  }
}
