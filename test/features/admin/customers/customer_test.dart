import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/features/admin/customers/data/models/customer_model.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';

Map<String, dynamic> _customerJson({
  int id = 4,
  String companyName = 'Tata Steel Systems',
  String gstNumber = '27AABCU9603R1ZM',
  String pincode = '831001',
  bool isActive = true,
  int sitesCount = 2,
}) {
  return {
    'id': id,
    'admin_id': 5,
    'company_name': companyName,
    'contact_person_name': 'Suresh Kulkarni',
    'email': 'suresh.kulkarni@tatasteel.com',
    'mobile_number': '+919820144120',
    'gst_number': gstNumber,
    'billing_address': 'Plot 4, Industrial Growth Center, Jamshedpur',
    'pincode': pincode,
    'logo_path': null,
    'logo_url': null,
    'is_active': isActive,
    'sites_count': sitesCount,
    'sites': [],
    'created_at': '2026-11-27T13:11:12.000000Z',
    'updated_at': '2026-11-27T13:11:12.000000Z',
  };
}

void main() {
  group('CustomerModel & CustomerEntity', () {
    test('parses live Customer API payload accurately and builds form fields', () {
      final model = CustomerModel.fromJson(_customerJson());

      expect(model.id, '4');
      expect(model.adminId, '5');
      expect(model.name, 'Tata Steel Systems');
      expect(model.contactPerson, 'Suresh Kulkarni');
      expect(model.phone, '+919820144120');
      expect(model.gstNumber, '27AABCU9603R1ZM');
      expect(model.pincode, '831001');
      expect(model.totalSites, 2);
      expect(model.isActive, isTrue);
      expect(model.initials, 'TS');

      final fields = model.toFormFields();
      expect(fields['company_name'], 'Tata Steel Systems');
      expect(fields['contact_person_name'], 'Suresh Kulkarni');
      expect(fields['billing_address'], 'Plot 4, Industrial Growth Center, Jamshedpur');
      expect(fields['pincode'], '831001');
      expect(fields['status'], 'active');
    });

    test('computes initials safely for empty name', () {
      const empty = CustomerEntity(
        id: '1',
        name: '',
        contactPerson: 'A',
        email: 'a@b.com',
        phone: '9999999999',
        address: 'Addr',
      );
      expect(empty.initials, 'CU');
    });
  });
}
