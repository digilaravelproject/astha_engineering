import 'package:astha_engineering/core/utils/id_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IdFormatter', () {
    test('formats numeric site IDs as 3-digit SITE codes', () {
      expect(IdFormatter.formatSiteId('1'), 'SITE-001');
      expect(IdFormatter.formatSiteId('5'), 'SITE-005');
      expect(IdFormatter.formatSiteId('12'), 'SITE-012');
      expect(IdFormatter.formatSiteId('123'), 'SITE-123');
      expect(IdFormatter.formatSiteId('1234'), 'SITE-1234');
      expect(IdFormatter.formatSiteId('SITE-5'), 'SITE-005');
      expect(IdFormatter.formatSiteId('site-005'), 'SITE-005');
      expect(IdFormatter.formatSiteId('  '), '');
    });

    test('formats numeric customer IDs as 3-digit CUS codes', () {
      expect(IdFormatter.formatCustomerId('1'), 'CUS-001');
      expect(IdFormatter.formatCustomerId('6'), 'CUS-006');
      expect(IdFormatter.formatCustomerId('19'), 'CUS-019');
      expect(IdFormatter.formatCustomerId('105'), 'CUS-105');
      expect(IdFormatter.formatCustomerId('CUS-6'), 'CUS-006');
      expect(IdFormatter.formatCustomerId('cus-006'), 'CUS-006');
      expect(IdFormatter.formatCustomerId(''), '');
    });
  });
}
