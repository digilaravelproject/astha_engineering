import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/features/admin/sites/data/models/site_model.dart';

Map<String, dynamic> _siteJson({
  int id = 3,
  String siteName = 'Jamshedpur Plant B',
  bool isActive = true,
}) {
  return {
    'id': id,
    'customer_id': 7,
    'state_id': 14,
    'site_name': siteName,
    'full_address': 'Sector 3 Industrial Estate, Jamshedpur',
    'latitude': '22.8046',
    'longitude': '86.2029',
    'is_active': isActive,
    'equipments_count': 4,
    'customer': {
      'id': 7,
      'company_name': 'Tata Steel Systems',
    },
    'state': {
      'id': 14,
      'name': 'Jharkhand',
      'lgd_code': '20',
      'type': 'S',
    },
    'equipments': [],
    'created_at': '2026-11-27T13:38:45.000000Z',
    'updated_at': '2026-11-27T13:38:45.000000Z',
  };
}

void main() {
  group('SiteModel', () {
    test('parses string latitude/longitude and nested customer/state accurately', () {
      final model = SiteModel.fromJson(_siteJson());

      expect(model.id, '3');
      expect(model.name, 'Jamshedpur Plant B');
      expect(model.customerId, '7');
      expect(model.customerName, 'Tata Steel Systems');
      expect(model.stateId, '14');
      expect(model.state, 'Jharkhand');
      expect(model.latitude, 22.8046);
      expect(model.longitude, 86.2029);
      expect(model.totalEquipment, 4);
      expect(model.isActive, isTrue);

      final apiPayload = model.toApiJson();
      expect(apiPayload['customer_id'], 7);
      expect(apiPayload['state_id'], 14);
      expect(apiPayload['site_name'], 'Jamshedpur Plant B');
      expect(apiPayload['status'], 'active');
    });
  });
}
