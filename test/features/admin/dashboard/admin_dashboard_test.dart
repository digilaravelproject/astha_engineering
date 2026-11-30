import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/features/admin/dashboard/data/models/dashboard_counts_model.dart';

void main() {
  group('Admin Dashboard Counts Tests', () {
    const rawCountsJson = {
      'total_customers': 2,
      'active_sites': 1,
      'total_sites': 1,
      'total_equipment': 0,
      'equipment_audited': 0,
      'total_certificates': 0,
      'field_engineers': 1,
      'renewals_pending': 0,
      'total_users': 1,
      'inspections': 0,
      'unread_notifications': 0,
    };

    test('DashboardCountsModel parses live API counts JSON accurately', () {
      final model = DashboardCountsModel.fromJson(rawCountsJson);

      expect(model.totalCustomers, 2);
      expect(model.activeSites, 1);
      expect(model.totalSites, 1);
      expect(model.totalEquipment, 0);
      expect(model.fieldEngineers, 1);
      expect(model.inspections, 0);
      expect(model.unreadNotifications, 0);
    });
  });
}
