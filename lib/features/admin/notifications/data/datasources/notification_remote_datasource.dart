import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationItemModel>> getNotifications();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final List<NotificationItemModel> _notifications = [
    const NotificationItemModel(
      id: 'NOTIF-01',
      title: 'Critical Alert: Hydraulic Pressure Drop',
      description: 'Hydraulic Press 500T at Haridwar Turbine Shop reported severe fluid leakage. Immediate shutdown recommended.',
      timeAgo: '10 mins ago',
      type: 'Critical',
      isRead: false,
    ),
    const NotificationItemModel(
      id: 'NOTIF-02',
      title: 'Inspection Completed',
      description: 'Officer Priya Deshpande uploaded report for High-Pressure Steam Boiler at Hazira Boiler Bay 4.',
      timeAgo: '2 hours ago',
      type: 'Info',
      isRead: false,
    ),
    const NotificationItemModel(
      id: 'NOTIF-03',
      title: 'New Assignment Dispatched',
      description: 'Inspection AE-INSP-892 assigned to Officer Rajesh Nair for Tata Steel Systems.',
      timeAgo: '5 hours ago',
      type: 'Info',
      isRead: true,
    ),
  ];

  @override
  Future<List<NotificationItemModel>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _notifications;
  }
}
