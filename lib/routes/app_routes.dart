class AppRoutes {
  AppRoutes._();

  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String emailLogin = '/email-login';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';

  // Common Routes (Shared across Admin, Officer, Customer)
  static const String notifications = '/notifications';
  static const String notificationDetails = '/notification-details';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String changePassword = '/change-password';

  // Admin Routes
  static const String adminSignup = '/admin/signup';
  static const String adminHome = '/admin/home';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminCustomers = '/admin/customers';
  static const String adminAddCustomer = '/admin/add-customer';
  static const String adminCustomerDetails = '/admin/customer-details';
  static const String adminEditCustomer = '/admin/edit-customer';
  static const String adminSites = '/admin/sites';
  static const String adminAddSite = '/admin/add-site';
  static const String adminSiteDetails = '/admin/site-details';
  static const String adminEditSite = '/admin/edit-site';
  static const String adminEquipment = '/admin/equipment';
  static const String adminAddEquipment = '/admin/add-equipment';
  static const String adminEquipmentDetails = '/admin/equipment-details';
  static const String adminEditEquipment = '/admin/edit-equipment';
  static const String adminEquipmentHistory = '/admin/equipment-history';
  static const String adminOfficers = '/admin/officers';
  static const String adminAddOfficer = '/admin/add-officer';
  static const String adminOfficerDetails = '/admin/officer-details';
  static const String adminEditOfficer = '/admin/edit-officer';
  static const String adminAssignInspection = '/admin/assign-inspection';
  static const String adminAssignmentDetails = '/admin/assignment-details';
  static const String adminInspections = '/admin/inspections';
  static const String adminInspectionDetails = '/admin/inspection-details';
  static const String adminPendingInspections = '/admin/pending-inspections';
  static const String adminCompletedInspections = '/admin/completed-inspections';
  static const String adminRescheduleInspection = '/admin/reschedule-inspection';
  static const String adminReports = '/admin/reports';
  static const String adminReportDetails = '/admin/report-details';
  static const String adminNotifications = '/admin/notifications';
  static const String adminNotificationDetails = '/admin/notification-details';
  static const String adminProfile = '/admin/profile';
  static const String adminEditProfile = '/admin/edit-profile';
  static const String adminSettings = '/admin/settings';
  static const String adminChangePassword = '/admin/change-password';

  // Officer Routes
  static const String officerHome = '/officer/home';
  static const String officerDashboard = '/officer/dashboard';
  static const String officerAssignedInspections = '/officer/assigned-inspections';
  static const String officerTodaysInspections = '/officer/todays-inspections';
  static const String officerUpcomingInspections = '/officer/upcoming-inspections';
  static const String officerPendingInspections = '/officer/pending-inspections';
  static const String officerCompletedInspections = '/officer/completed-inspections';
  static const String officerInspectionDetails = '/officer/inspection-details';
  static const String officerCustomerDetails = '/officer/customer-details';
  static const String officerSiteDetails = '/officer/site-details';
  static const String officerSiteMap = '/officer/site-map';
  static const String officerEquipmentList = '/officer/equipment-list';
  static const String officerEquipmentDetails = '/officer/equipment-details';
  static const String officerStartInspection = '/officer/start-inspection';
  static const String officerChecklist = '/officer/checklist';
  static const String officerParameterInspection = '/officer/parameter-inspection';
  static const String officerAddObservation = '/officer/add-observation';
  static const String officerCapturePhotos = '/officer/capture-photos';
  static const String officerBeforeAfterPhotos = '/officer/before-after-photos';
  static const String officerAddMeasurements = '/officer/add-measurements';
  static const String officerDefectDetails = '/officer/defect-details';
  static const String officerRepairDetails = '/officer/repair-details';
  static const String officerPartsReplaced = '/officer/parts-replaced';
  static const String officerOverallCondition = '/officer/overall-condition';
  static const String officerRecommendations = '/officer/recommendations';
  static const String officerNextSchedule = '/officer/next-schedule';
  static const String officerCustomerRep = '/officer/customer-rep';
  static const String officerDigitalSignature = '/officer/digital-signature';
  static const String officerInspectionSummary = '/officer/inspection-summary';
  static const String officerSubmitConfirmation = '/officer/submit-confirmation';
  static const String officerSubmissionSuccess = '/officer/submission-success';
  static const String officerGeneratedReport = '/officer/generated-report';
  static const String officerHistory = '/officer/history';
  static const String officerNotifications = '/officer/notifications';
  static const String officerProfile = '/officer/profile';
  static const String officerEditProfile = '/officer/edit-profile';
  static const String officerSettings = '/officer/settings';
  static const String officerChangePassword = '/officer/change-password';

  // Customer Routes
  static const String customerHome = '/customer/home';
  static const String customerDashboard = '/customer/dashboard';
  static const String customerSites = '/customer/sites';
  static const String customerSiteDetails = '/customer/site-details';
  static const String customerSiteEquipment = '/customer/site-equipment';
  static const String customerEquipment = '/customer/equipment';
  static const String customerEquipmentDetails = '/customer/equipment-details';
  static const String customerEquipmentSpecs = '/customer/equipment-specs';
  static const String customerEquipmentCondition = '/customer/equipment-condition';
  static const String customerEquipmentHistory = '/customer/equipment-history';
  static const String customerInspectionDetails = '/customer/inspection-details';
  static const String customerChecklistResults = '/customer/checklist-results';
  static const String customerDefectsObservations = '/customer/defects-observations';
  static const String customerRepairHistory = '/customer/repair-history';
  static const String customerReports = '/customer/reports';
  static const String customerReportDetails = '/customer/report-details';
  static const String customerPdfPreview = '/customer/pdf-preview';
  static const String customerDownloadReport = '/customer/download-report';
  static const String customerShareReport = '/customer/share-report';
  static const String customerUpcomingInspections = '/customer/upcoming-inspections';
  static const String customerMaintenanceRequired = '/customer/maintenance-required';
  static const String customerCriticalEquipment = '/customer/critical-equipment';
  static const String customerNotifications = '/customer/notifications';
  static const String customerProfile = '/customer/profile';
  static const String customerEditProfile = '/customer/edit-profile';
  static const String customerSettings = '/customer/settings';
  static const String customerChangePassword = '/customer/change-password';
  static const String customerHelpSupport = '/customer/help-support';
  static const String customerContact = '/customer/contact';
}
