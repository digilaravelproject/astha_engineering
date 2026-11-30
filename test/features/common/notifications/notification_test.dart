import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/features/common/notifications/data/models/notification_model.dart';

Map<String, dynamic> _notificationJson({
  dynamic id = 46,
  String title = 'Customer Added',
  String message = 'Customer LTP was added.',
  String type = 'customer_created',
  String entityType = 'customer',
  dynamic entityId = 9,
  bool isRead = false,
  String? readAt,
}) {
  return {
    'id': id,
    'admin_id': 5,
    'staff_id': null,
    'customer_id': null,
    'type': type,
    'title': title,
    'message': message,
    'entity_type': entityType,
    'entity_id': entityId,
    'data': {'extra_key': 'extra_val'},
    'read_at': readAt,
    'created_at': '2026-11-27T14:05:28.000000Z',
    'updated_at': '2026-11-27T14:05:28.000000Z',
    'is_read': isRead,
  };
}

void main() {
  group('NotificationItemModel', () {
    test('parses live backend JSON and converts back to Map', () {
      final model = NotificationItemModel.fromJson(_notificationJson());

      expect(model.id, '46');
      expect(model.title, 'Customer Added');
      expect(model.description, 'Customer LTP was added.');
      expect(model.type, 'customer_created');
      expect(model.entityType, 'customer');
      expect(model.entityId, '9');
      expect(model.isRead, isFalse);
      expect(model.formattedType, 'Customer Created');
      expect(model.data?['extra_key'], 'extra_val');

      final json = model.toJson();
      expect(json['id'], '46');
      expect(json['title'], 'Customer Added');
      expect(json['is_read'], false);
    });

    test('marks read when read_at is non-null', () {
      final model = NotificationItemModel.fromJson(
        _notificationJson(
          isRead: false,
          readAt: '2026-11-27T15:09:24.000000Z',
        ),
      );
      expect(model.isRead, isTrue);
      expect(model.readAt, isNotNull);
    });
  });
}
