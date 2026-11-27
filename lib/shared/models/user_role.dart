import 'package:astha_engineering/routes/app_routes.dart';

enum UserRole {
  admin(
    code: 'admin',
    accountType: 'admin',
    staffRoleCode: 'admin',
    displayName: 'Administrator',
    tabLabel: 'Admin',
    homeRoute: AppRoutes.adminHome,
  ),
  inspectionOfficer(
    code: 'officer',
    accountType: 'officer',
    staffRoleCode: 'inspector',
    displayName: 'Inspection Officer',
    tabLabel: 'Officer',
    homeRoute: AppRoutes.officerHome,
  ),
  customer(
    code: 'customer',
    accountType: 'customer',
    staffRoleCode: 'customer',
    displayName: 'Customer',
    tabLabel: 'Customer',
    homeRoute: AppRoutes.customerHome,
  );

  final String code;
  final String accountType;
  final String staffRoleCode;
  final String displayName;
  final String tabLabel;
  final String homeRoute;

  const UserRole({
    required this.code,
    required this.accountType,
    required this.staffRoleCode,
    required this.displayName,
    required this.tabLabel,
    required this.homeRoute,
  });

  static UserRole fromCode(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    if (normalized == 'inspector') return UserRole.inspectionOfficer;
    for (final role in UserRole.values) {
      if (role.code == normalized || role.accountType == normalized) {
        return role;
      }
    }
    return UserRole.admin;
  }
}
