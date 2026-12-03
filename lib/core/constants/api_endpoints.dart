class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl =
      'https://terrific-lemonchiffon-dragonfly-40.hostingersite.com/api';

  // ==================== Common ====================
  // Shared Authentication & Profile Endpoints (Admin / Officer / Customer)
  static const String login = '/auth/login';
  static const String me = '/me';
  static const String forgotPassword = '/admin/auth/forgot-password';
  static const String passwordVerifyOtp = '/admin/auth/password/verify-otp';
  static const String passwordResendOtp = '/admin/auth/password/resend-otp';
  static const String passwordReset = '/admin/auth/password/reset';
  static const String emailLogin = '/admin/auth/email-login';
  static const String emailLoginVerifyOtp = '/admin/auth/email-login/verify-otp';
  static const String emailLoginResendOtp = '/admin/auth/email-login/resend-otp';
  static const String logout = '/admin/auth/logout';
  static const String states = '/states';

  // Profile (Common for Admin, Officer, Customer)
  static const String profile = '/admin/profile';
  static const String password = '/admin/password';
  static const String preferences = '/admin/preferences';

  // Notifications (Common for Admin, Officer, Customer)
  static const String notifications = '/notifications';
  static String notificationDetails(String id) => '/notifications/$id';
  static String notificationMarkRead(String id) => '/notifications/$id/read';
  static const String notificationMarkAllRead = '/notifications/read-all';

  // ==================== Admin ====================
  // Dashboard
  static const String adminDashboardCounts = '/admin/dashboard/counts';

  // Auth & Profile
  static const String adminSignup = '/admin/auth/signup';
  static const String adminProfile = profile;
  static const String adminPassword = password;
  static const String adminPreferences = preferences;

  // Staff (Inspection Officers)
  static const String adminStaffList = '/admin/staff';
  static const String adminStaffAdd = '/admin/staff';
  static const String adminStaffSearch = '/admin/staff/search';
  static String adminStaffDetails(String id) => '/admin/staff/$id';
  static String adminStaffUpdate(String id) => '/admin/staff/$id';
  static String adminStaffUpdateImage(String id) => '/admin/staff/$id';
  static String adminStaffDelete(String id) => '/admin/staff/$id';

  // Customers
  static const String adminCustomerList = '/admin/customers';
  static const String adminCustomerAdd = '/admin/customers';
  static const String adminCustomerSearch = '/admin/customers/search';
  static String adminCustomerDetails(String id) => '/admin/customers/$id';
  static String adminCustomerUpdate(String id) => '/admin/customers/$id';
  static String adminCustomerDelete(String id) => '/admin/customers/$id';
  // Temporary target until '/admin/customers/$id/sites' is deployed on server.
  static String adminCustomerSites(String id) => '/admin/sites';

  // Sites
  static const String adminSiteList = '/admin/sites';
  static const String adminSiteAdd = '/admin/sites';
  static const String adminSiteSearch = '/admin/sites/search';
  static String adminSiteDetails(String id) => '/admin/sites/$id';
  static String adminSiteUpdate(String id) => '/admin/sites/$id';
  static String adminSiteDelete(String id) => '/admin/sites/$id';

  // Equipment
  static const String adminEquipmentList = '/admin/equipment';
  static const String adminEquipmentAdd = '/admin/equipment';
  static String adminEquipmentDetails(String id) => '/admin/equipment/$id';
  static String adminEquipmentUpdate(String id) => '/admin/equipment/$id';
  static String adminEquipmentDelete(String id) => '/admin/equipment/$id';

  // Inspections
  static const String adminInspectionAssign = '/admin/inspections/assign';

  // Notifications (Aliases pointing to Common Notifications)
  static const String adminNotificationList = notifications;
  static String adminNotificationDetails(String id) => notificationDetails(id);
  static String adminNotificationMarkRead(String id) => notificationMarkRead(id);
  static const String adminNotificationMarkAllRead = notificationMarkAllRead;

  // ==================== Customer ====================
  // Customer uses Common `/auth/login` with account_type: "customer"
  static const String customerDashboardCounts = '/admin/dashboard/counts';
  static const String customerMySites = '/my-sites';
  static String customerMySiteDetails(String id) => '/my-sites/$id';

  // ==================== Officer ====================
  // Officer uses Common `/auth/login` with account_type: "officer"
  static const String officerDashboardCounts = '/admin/dashboard/counts';
  static const String officerAssignedInspections = '/inspections/assigned';
  static String officerAssignedSiteDetails(String id) => '/assigned-sites/$id';
  static String officerCompleteInspection(String id) =>
      '/inspections/$id/complete';
  static const String officerHistory = '/history';

  // ==================== Equipment Audit Types ====================
  static const String equipmentAuditTypes = '/equipment-audit-types';
}
