enum UserRole {
  admin,
  inspectionOfficer,
  customer,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.inspectionOfficer:
        return 'Inspection Officer';
      case UserRole.customer:
        return 'Customer';
    }
  }

  String get code {
    switch (this) {
      case UserRole.admin:
        return 'admin';
      case UserRole.inspectionOfficer:
        return 'officer';
      case UserRole.customer:
        return 'customer';
    }
  }
}
