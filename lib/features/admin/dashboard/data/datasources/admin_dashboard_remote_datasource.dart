import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/features/admin/dashboard/data/models/dashboard_counts_model.dart';
import 'package:astha_engineering/features/common/notifications/data/models/notification_model.dart';

abstract class AdminDashboardRemoteDataSource {
  Future<
      ({
        DashboardCountsModel counts,
        List<NotificationItemModel> recentFeed,
      })> fetchDashboardCounts();
}

class AdminDashboardRemoteDataSourceImpl
    implements AdminDashboardRemoteDataSource {
  final ApiClient apiClient;

  AdminDashboardRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<
      ({
        DashboardCountsModel counts,
        List<NotificationItemModel> recentFeed,
      })> fetchDashboardCounts() async {
    final response =
        await apiClient.get(ApiEndpoints.adminDashboardCounts);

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

    // Parse counts
    final countsJson = data['counts'] is Map
        ? Map<String, dynamic>.from(data['counts'] as Map)
        : <String, dynamic>{};
    final counts = DashboardCountsModel.fromJson(countsJson);

    // Parse recent_feed
    final feedJson = data['recent_feed'] as List<dynamic>? ?? [];
    final recentFeed = feedJson
        .whereType<Map>()
        .map((item) => NotificationItemModel.fromJson(
            Map<String, dynamic>.from(item)))
        .toList();

    return (counts: counts, recentFeed: recentFeed);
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
