import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import 'package:astha_engineering/features/admin/officers/data/models/officer_model.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';

Map<String, dynamic> _officerJson({
  int id = 4,
  String name = 'Rajesh Nair',
  String employeeId = 'AE-OFF-018',
  String role = 'inspector',
  bool isActive = true,
}) {
  return {
    'id': id,
    'admin_id': 5,
    'full_name': name,
    'employee_id': employeeId,
    'mobile_number': '+919820144120',
    'certification': 'ISO 9001 Field Inspector Level 2',
    'role': role,
    'profile_image_path': 'staff-profile-images/avatar.jpg',
    'avatar_url': 'https://example.com/storage/staff-profile-images/avatar.jpg',
    'active_inspections_count': 3,
    'completed_count': 142,
    'is_active': isActive,
    'created_at': '2026-11-27T12:56:35.000000Z',
    'updated_at': '2026-11-27T13:02:47.000000Z',
  };
}

void main() {
  group('OfficerModel & OfficerEntity', () {
    test('parses live Staff API payload accurately and builds form fields', () {
      final model = OfficerModel.fromJson(_officerJson());

      expect(model.id, '4');
      expect(model.adminId, '5');
      expect(model.name, 'Rajesh Nair');
      expect(model.officerCode, 'AE-OFF-018');
      expect(model.phone, '+919820144120');
      expect(model.certification, 'ISO 9001 Field Inspector Level 2');
      expect(model.role, UserRole.inspectionOfficer);
      expect(model.profileImagePath, 'staff-profile-images/avatar.jpg');
      expect(model.avatarUrl, 'https://example.com/storage/staff-profile-images/avatar.jpg');
      expect(model.activeInspectionsCount, 3);
      expect(model.completedCount, 142);
      expect(model.isActive, isTrue);
      expect(model.createdAt, DateTime.parse('2026-11-27T12:56:35.000000Z'));
      expect(model.updatedAt, DateTime.parse('2026-11-27T13:02:47.000000Z'));
      expect(model.initials, 'RN');

      final fields = model.toFormFields();
      expect(fields['full_name'], 'Rajesh Nair');
      expect(fields['employee_id'], 'AE-OFF-018');
      expect(fields['role'], 'inspector');
      expect(fields['status'], 'active');
    });

    test('computes initials safely for single-word and empty names', () {
      const single = OfficerEntity(
        id: '1',
        name: 'A',
        officerCode: 'AE-1',
        email: 'a@b.com',
        phone: '9999999999',
      );
      const empty = OfficerEntity(
        id: '2',
        name: '',
        officerCode: 'AE-2',
        email: 'a@b.com',
        phone: '9999999999',
      );
      expect(single.initials, 'A');
      expect(empty.initials, 'OF');
    });
  });
}
