class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.asthaengineering.com/v1';

  // Auth
  static const String login = '/auth/login';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/refresh-token';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String customers = '/admin/customers';
  static const String sites = '/admin/sites';
  static const String equipment = '/admin/equipment';
  static const String officers = '/admin/officers';
  static const String inspections = '/admin/inspections';
  static const String assignments = '/admin/assignments';
  static const String reports = '/admin/reports';

  // Officer
  static const String officerDashboard = '/officer/dashboard';
  static const String officerInspections = '/officer/inspections';
  static const String submitInspection = '/officer/inspections/submit';
  static const String syncOffline = '/officer/inspections/sync';

  // Customer
  static const String customerDashboard = '/customer/dashboard';
  static const String customerSites = '/customer/sites';
  static const String customerEquipment = '/customer/equipment';
  static const String customerReports = '/customer/reports';
}
