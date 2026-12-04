import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';

import 'app_routes.dart';
import '../features/common/equipment_templates/domain/entities/equipment_template_entity.dart';

// Common / Auth Screens
import '../features/common/splash/presentation/screens/splash_screen.dart';
import '../features/common/auth/presentation/screens/login_screen.dart';
import '../features/common/auth/presentation/screens/email_login_screen.dart';
import '../features/common/auth/presentation/screens/admin_signup_screen.dart';
import '../features/common/auth/presentation/screens/forgot_password_screen.dart';
import '../features/common/auth/presentation/screens/otp_verification_screen.dart';
import '../features/common/auth/presentation/screens/reset_password_screen.dart';

// Admin Entities
import '../features/admin/customers/domain/entities/customer_entity.dart';
import '../features/admin/sites/domain/entities/site_entity.dart';
import '../features/admin/equipment/domain/entities/equipment_entity.dart';
import '../features/admin/officers/domain/entities/officer_entity.dart';
import '../features/admin/inspections/domain/entities/inspection_entity.dart';
import '../features/common/notifications/domain/entities/notification_entity.dart';
import '../features/admin/reports/domain/entities/report_entity.dart';

// Admin Screens
import '../features/admin/main_navigation/presentation/screens/admin_main_screen.dart';
import '../features/admin/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../features/admin/customers/presentation/screens/customer_list_screen.dart';
import '../features/admin/customers/presentation/screens/add_customer_screen.dart';
import '../features/admin/customers/presentation/screens/customer_details_screen.dart';
import '../features/admin/customers/presentation/screens/edit_customer_screen.dart';
import '../features/admin/sites/presentation/screens/site_list_screen.dart';
import '../features/admin/sites/presentation/screens/add_site_screen.dart';
import '../features/admin/sites/presentation/screens/site_details_screen.dart';
import '../features/admin/sites/presentation/screens/edit_site_screen.dart';
import '../features/admin/equipment/presentation/screens/equipment_list_screen.dart';
import '../features/admin/equipment/presentation/screens/add_equipment_screen.dart';
import '../features/admin/equipment/presentation/screens/equipment_details_screen.dart';
import '../features/admin/equipment/presentation/screens/edit_equipment_screen.dart';
import '../features/admin/equipment/presentation/screens/equipment_inspection_history_screen.dart';
import '../features/admin/officers/presentation/screens/inspection_officer_list_screen.dart';
import '../features/admin/officers/presentation/screens/add_inspection_officer_screen.dart';
import '../features/admin/officers/presentation/screens/officer_details_screen.dart';
import '../features/admin/officers/presentation/screens/edit_officer_screen.dart';
import '../features/admin/inspections/presentation/screens/assign_inspection_screen.dart';
import '../features/admin/inspections/presentation/screens/inspection_assignment_details_screen.dart';
import '../features/admin/inspections/presentation/screens/inspection_details_screen.dart';
import '../features/admin/inspections/presentation/screens/pending_inspections_screen.dart';
import '../features/admin/inspections/presentation/screens/reschedule_inspection_screen.dart';
import '../features/admin/reports/presentation/screens/report_details_preview_screen.dart';
import '../features/common/notifications/presentation/screens/notifications_screen.dart';
import '../features/common/notifications/presentation/screens/notification_details_screen.dart';
import '../features/common/profile/presentation/screens/profile_screen.dart';
import '../features/common/profile/presentation/screens/edit_profile_screen.dart';
import '../features/common/profile/presentation/screens/system_settings_screen.dart';
import '../features/common/profile/presentation/screens/change_password_screen.dart';

// Inspection Officer Screens
import '../features/inspection_officer/main_navigation/presentation/screens/officer_main_screen.dart';
import '../features/inspection_officer/dashboard/presentation/screens/officer_dashboard_screen.dart';
import '../features/inspection_officer/assigned_inspections/presentation/screens/my_assigned_inspections_screen.dart';
import '../features/inspection_officer/assigned_inspections/presentation/screens/site_location_map_screen.dart';
import '../features/inspection_officer/assigned_inspections/presentation/screens/start_inspection_confirmation_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/inspection_checklist_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/parameter_inspection_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/before_after_photos_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/parts_replaced_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/overall_condition_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/digital_signature_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/inspection_summary_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/submit_inspection_confirmation_screen.dart';
import '../features/inspection_officer/audit_execution/presentation/screens/inspection_submitted_success_screen.dart';
import '../features/inspection_officer/reports/presentation/screens/officer_generated_report_preview_screen.dart';
import '../features/inspection_officer/history/presentation/screens/officer_inspection_history_screen.dart';

// Customer Screens
import '../features/customer/main_navigation/presentation/screens/customer_main_screen.dart';
import '../features/customer/dashboard/presentation/screens/customer_dashboard_screen.dart';
import '../features/customer/sites/presentation/screens/customer_my_sites_screen.dart';
import '../features/customer/sites/presentation/screens/customer_site_details_screen.dart';
import '../features/customer/equipment/presentation/screens/customer_equipment_list_screen.dart';
import '../features/customer/equipment/presentation/screens/customer_equipment_details_screen.dart';
import '../features/customer/equipment/presentation/screens/critical_equipment_screen.dart';
import '../features/customer/reports/presentation/screens/customer_report_list_screen.dart';
import '../features/customer/reports/presentation/screens/customer_pdf_preview_screen.dart';
import '../features/customer/support/presentation/screens/help_support_screen.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ---------------- Auth ----------------
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.emailLogin:
        return MaterialPageRoute(builder: (_) => const EmailLoginScreen());
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case AppRoutes.otpVerification:
        String email = '';
        bool isRegistration = false;
        bool isEmailLogin = false;
        int resendAfterSeconds = 60;
        String? debugOtp;
        if (settings.arguments is String) {
          email = settings.arguments as String;
        } else if (settings.arguments is Map) {
          final map = settings.arguments as Map;
          email = map['email'] as String? ?? email;
          isRegistration = map['isRegistration'] as bool? ?? false;
          isEmailLogin = map['isEmailLogin'] as bool? ?? false;
          resendAfterSeconds = map['resendAfterSeconds'] as int? ?? 60;
          debugOtp = map['debugOtp'] as String?;
        }
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            email: email,
            isRegistration: isRegistration,
            isEmailLogin: isEmailLogin,
            initialResendSeconds: resendAfterSeconds,
            initialDebugOtp: debugOtp,
          ),
        );
      case AppRoutes.resetPassword:
        String email = '';
        String resetToken = '';
        if (settings.arguments is String) {
          email = settings.arguments as String;
        } else if (settings.arguments is Map) {
          final map = settings.arguments as Map;
          email = map['email'] as String? ?? '';
          resetToken = map['resetToken'] as String? ?? '';
        }
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(
            email: email,
            resetToken: resetToken,
          ),
        );

      // ---------------- Admin ----------------
      case AppRoutes.adminSignup:
        return MaterialPageRoute(builder: (_) => const AdminSignupScreen());
      case AppRoutes.adminHome:
        return MaterialPageRoute(builder: (_) => const AdminMainScreen());
      case AppRoutes.adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      case AppRoutes.adminCustomers:
        return MaterialPageRoute(builder: (_) => const CustomerListScreen());
      case AppRoutes.adminAddCustomer:
        return MaterialPageRoute(builder: (_) => const AddCustomerScreen());
      case AppRoutes.adminCustomerDetails:
        final customer = settings.arguments as CustomerEntity?;
        return MaterialPageRoute(builder: (_) => CustomerDetailsScreen(customer: customer));
      case AppRoutes.adminEditCustomer:
        final customer = settings.arguments as CustomerEntity?;
        return MaterialPageRoute(builder: (_) => EditCustomerScreen(customer: customer));

      case AppRoutes.adminSites:
        return MaterialPageRoute(builder: (_) => const SiteListScreen());
      case AppRoutes.adminAddSite:
        final initialCustomer = settings.arguments is CustomerEntity
            ? settings.arguments as CustomerEntity
            : null;
        return MaterialPageRoute(
          builder: (_) => AddSiteScreen(initialCustomer: initialCustomer),
        );
      case AppRoutes.adminSiteDetails:
        final site = settings.arguments as SiteEntity?;
        return MaterialPageRoute(builder: (_) => SiteDetailsScreen(site: site));
      case AppRoutes.adminEditSite:
        final site = settings.arguments as SiteEntity?;
        return MaterialPageRoute(builder: (_) => EditSiteScreen(site: site));

      case AppRoutes.adminEquipment:
        String? initialFilter;
        String? siteId;
        if (settings.arguments is String) {
          initialFilter = settings.arguments as String;
        } else if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;
          initialFilter = args['conditionFilter'] as String?;
          siteId = args['siteId'] as String?;
        }
        return MaterialPageRoute(
          builder: (_) => EquipmentListScreen(
            initialConditionFilter: initialFilter,
            siteId: siteId,
          ),
        );
      case AppRoutes.adminAddEquipment:
        return MaterialPageRoute(builder: (_) => const AddEquipmentScreen());
      case AppRoutes.adminEquipmentDetails:
        final equipment = settings.arguments as EquipmentEntity?;
        return MaterialPageRoute(builder: (_) => EquipmentDetailsScreen(equipment: equipment));
      case AppRoutes.adminEditEquipment:
        final equipment = settings.arguments as EquipmentEntity?;
        return MaterialPageRoute(builder: (_) => EditEquipmentScreen(equipment: equipment));
      case AppRoutes.adminEquipmentHistory:
        return MaterialPageRoute(builder: (_) => const EquipmentInspectionHistoryScreen());

      case AppRoutes.adminOfficers:
        return MaterialPageRoute(builder: (_) => const InspectionOfficerListScreen());
      case AppRoutes.adminAddOfficer:
        return MaterialPageRoute(builder: (_) => const AddInspectionOfficerScreen());
      case AppRoutes.adminOfficerDetails:
        final officer = settings.arguments as OfficerEntity?;
        return MaterialPageRoute(builder: (_) => OfficerDetailsScreen(officer: officer));
      case AppRoutes.adminEditOfficer:
        final officer = settings.arguments as OfficerEntity?;
        return MaterialPageRoute(builder: (_) => EditOfficerScreen(officer: officer));

      case AppRoutes.adminAssignInspection:
        return MaterialPageRoute(builder: (_) => const AssignInspectionScreen());
      case AppRoutes.adminAssignmentDetails:
        final inspection = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(builder: (_) => InspectionAssignmentDetailsScreen(inspection: inspection));
      case AppRoutes.adminInspections:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<AssignedInspectionsBloc>(),
            child: const MyAssignedInspectionsScreen(
              title: 'All Inspections',
              openEquipmentDetails: true,
            ),
          ),
        );
      case AppRoutes.adminInspectionDetails:
        final inspection = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(builder: (_) => InspectionDetailsScreen(inspection: inspection));
      case AppRoutes.adminPendingInspections:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<AssignedInspectionsBloc>(),
            child: const MyAssignedInspectionsScreen(
              initialStatus: 'pending',
              title: 'Pending Inspections',
              openEquipmentDetails: true,
            ),
          ),
        );
      case AppRoutes.adminCompletedInspections:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<AssignedInspectionsBloc>(),
            child: const MyAssignedInspectionsScreen(
              initialStatus: 'completed',
              title: 'Completed Inspections',
              openEquipmentDetails: true,
            ),
          ),
        );
      case AppRoutes.adminRescheduleInspection:
        final inspection = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(builder: (_) => RescheduleInspectionScreen(inspection: inspection));

      case AppRoutes.adminReports:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<AssignedInspectionsBloc>(),
            child: const OfficerInspectionHistoryScreen(isEmbedded: false),
          ),
        );
      case AppRoutes.adminReportDetails:
        final report = settings.arguments as ReportEntity?;
        return MaterialPageRoute(builder: (_) => ReportDetailsPreviewScreen(report: report));

      case AppRoutes.notifications:
      case AppRoutes.adminNotifications:
        return MaterialPageRoute(builder: (_) => const AdminNotificationsScreen());
      case AppRoutes.notificationDetails:
      case AppRoutes.adminNotificationDetails:
        final notification = settings.arguments as NotificationItemEntity?;
        return MaterialPageRoute(
          builder: (_) => NotificationDetailsScreen(notification: notification),
        );

      case AppRoutes.profile:
      case AppRoutes.adminProfile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRoutes.editProfile:
      case AppRoutes.adminEditProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      case AppRoutes.settings:
      case AppRoutes.adminSettings:
        return MaterialPageRoute(builder: (_) => const SystemSettingsScreen());
      case AppRoutes.changePassword:
      case AppRoutes.adminChangePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());

      // ---------------- Inspection Officer ----------------
      case AppRoutes.officerHome:
        return MaterialPageRoute(builder: (_) => const OfficerMainScreen());
      case AppRoutes.officerDashboard:
        return MaterialPageRoute(builder: (_) => const OfficerDashboardScreen());
      case AppRoutes.officerAssignedInspections:
      case AppRoutes.officerTodaysInspections:
        return MaterialPageRoute(
          builder: (_) => const MyAssignedInspectionsScreen(initialToday: true),
        );
      case AppRoutes.officerUpcomingInspections:
        return MaterialPageRoute(builder: (_) => const MyAssignedInspectionsScreen());
      case AppRoutes.officerPendingInspections:
        final statusArg = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => MyAssignedInspectionsScreen(
            initialStatus: statusArg,
            title: statusArg == 'in_progress'
                ? 'In Progress Inspections'
                : (statusArg == 'pending' ? 'Pending Inspections' : null),
          ),
        );
      case AppRoutes.officerInspectionDetails:
        final inspection = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(builder: (_) => InspectionDetailsScreen(inspection: inspection));
      case AppRoutes.officerCustomerDetails:
        final customer = settings.arguments as CustomerEntity?;
        return MaterialPageRoute(builder: (_) => CustomerDetailsScreen(customer: customer));
      case AppRoutes.officerSiteDetails:
        final site = settings.arguments as SiteEntity?;
        return MaterialPageRoute(builder: (_) => SiteDetailsScreen(site: site));
      case AppRoutes.officerSiteMap:
        return MaterialPageRoute(builder: (_) => const SiteLocationMapScreen());
      case AppRoutes.officerEquipmentList:
        return MaterialPageRoute(builder: (_) => const EquipmentListScreen());
      case AppRoutes.officerEquipmentDetails:
        final equipment = settings.arguments as EquipmentEntity?;
        return MaterialPageRoute(builder: (_) => EquipmentDetailsScreen(equipment: equipment));
      case AppRoutes.officerStartInspection:
        final inspection = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(builder: (_) => StartInspectionConfirmationScreen(inspection: inspection));
      case AppRoutes.officerChecklist:
        String? templateId;
        String? inspectionId;
        if (settings.arguments is String) {
          templateId = settings.arguments as String;
        } else if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;
          templateId = args['templateId'] as String?;
          inspectionId = args['inspectionId'] as String?;
        }
        return MaterialPageRoute(
          builder: (_) => InspectionChecklistScreen(
            initialTemplateId: templateId,
            inspectionId: inspectionId,
          ),
        );
      case AppRoutes.officerParameterInspection:
      case AppRoutes.officerAddMeasurements:
        return MaterialPageRoute(builder: (_) => const ParameterInspectionScreen());
      case AppRoutes.officerAddObservation:
      case AppRoutes.officerDefectDetails:
      case AppRoutes.officerCapturePhotos:
      case AppRoutes.officerOverallCondition:
        EquipmentTemplateEntity? template;
        String? inspectionId;
        Map<String, dynamic>? step1Data;
        if (settings.arguments is EquipmentTemplateEntity) {
          template = settings.arguments as EquipmentTemplateEntity;
        } else if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;
          template = args['template'] as EquipmentTemplateEntity?;
          inspectionId = args['inspectionId'] as String?;
          step1Data = args['step1Data'] as Map<String, dynamic>?;
        }
        return MaterialPageRoute(
          builder: (_) => OverallConditionScreen(
            template: template,
            inspectionId: inspectionId,
            step1Data: step1Data,
          ),
        );
      case AppRoutes.officerBeforeAfterPhotos:
        return MaterialPageRoute(builder: (_) => const BeforeAfterPhotosScreen());
      case AppRoutes.officerPartsReplaced:
      case AppRoutes.officerRepairDetails:
        return MaterialPageRoute(builder: (_) => const PartsReplacedScreen());
      case AppRoutes.officerCustomerRep:
      case AppRoutes.officerDigitalSignature:
        final args = settings.arguments;
        EquipmentTemplateEntity? template;
        String? inspectionId;
        Map<String, dynamic>? step1Data;
        String? selectedResult;
        if (args is EquipmentTemplateEntity) {
          template = args;
        } else if (args is Map<String, dynamic>) {
          template = args['template'] as EquipmentTemplateEntity?;
          inspectionId = args['inspectionId'] as String?;
          step1Data = args['step1Data'] as Map<String, dynamic>?;
          selectedResult = args['result'] as String?;
        }
        return MaterialPageRoute(
          builder: (_) => DigitalSignatureScreen(
            template: template,
            inspectionId: inspectionId,
            step1Data: step1Data,
            selectedResult: selectedResult,
          ),
        );
      case AppRoutes.officerRecommendations:
      case AppRoutes.officerInspectionSummary:
        final args = settings.arguments;
        EquipmentTemplateEntity? summaryTemplate;
        if (args is EquipmentTemplateEntity) {
          summaryTemplate = args;
        } else if (args is Map<String, dynamic>) {
          summaryTemplate = args['template'] as EquipmentTemplateEntity?;
        }
        return MaterialPageRoute(
          builder: (_) => InspectionSummaryScreen(template: summaryTemplate),
        );
      case AppRoutes.officerSubmitConfirmation:
        return MaterialPageRoute(builder: (_) => const SubmitInspectionConfirmationScreen());
      case AppRoutes.officerSubmissionSuccess:
        return MaterialPageRoute(builder: (_) => const InspectionSubmittedSuccessScreen());
      case AppRoutes.officerGeneratedReport:
        final insp = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(
          builder: (_) =>
              OfficerGeneratedReportPreviewScreen(inspection: insp),
        );
      case AppRoutes.officerHistory:
      case AppRoutes.officerCompletedInspections:
        return MaterialPageRoute(builder: (_) => const OfficerInspectionHistoryScreen());
      case AppRoutes.officerNotifications:
        return MaterialPageRoute(builder: (_) => const AdminNotificationsScreen());
      case AppRoutes.officerProfile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRoutes.officerEditProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      case AppRoutes.officerSettings:
        return MaterialPageRoute(builder: (_) => const SystemSettingsScreen());
      case AppRoutes.officerChangePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());

      // ---------------- Customer ----------------
      case AppRoutes.customerHome:
        return MaterialPageRoute(builder: (_) => const CustomerMainScreen());
      case AppRoutes.customerDashboard:
        return MaterialPageRoute(builder: (_) => const CustomerDashboardScreen());
      case AppRoutes.customerSites:
        return MaterialPageRoute(builder: (_) => const CustomerMySitesScreen());
      case AppRoutes.customerSiteDetails:
        final site = settings.arguments as SiteEntity?;
        return MaterialPageRoute(
          builder: (_) => CustomerSiteDetailsScreen(site: site),
          settings: settings,
        );
      case AppRoutes.customerSiteEquipment:
        return MaterialPageRoute(builder: (_) => const CustomerEquipmentListScreen());
      case AppRoutes.customerEquipment:
        final arg = settings.arguments;
        int? siteId;
        String? condition;
        String? title;
        if (arg is SiteEntity) {
          siteId = int.tryParse(arg.id);
        } else if (arg is int) {
          siteId = arg;
        } else if (arg is Map<String, dynamic>) {
          siteId = arg['siteId'] as int?;
          condition = arg['condition'] as String?;
          title = arg['title'] as String?;
        }
        return MaterialPageRoute(
          builder: (_) => CustomerEquipmentListScreen(
            initialSiteId: siteId,
            initialCondition: condition,
            title: title,
          ),
        );
      case AppRoutes.customerEquipmentDetails:
      case AppRoutes.customerEquipmentSpecs:
      case AppRoutes.customerEquipmentCondition:
        final equipmentArg = settings.arguments is Map<String, dynamic>
            ? settings.arguments as Map<String, dynamic>
            : null;
        return MaterialPageRoute(
          builder: (_) => CustomerEquipmentDetailsScreen(
            equipment: equipmentArg,
          ),
        );
      case AppRoutes.customerEquipmentHistory:
        return MaterialPageRoute(builder: (_) => const EquipmentInspectionHistoryScreen());
      case AppRoutes.customerInspectionDetails:
        final inspection = settings.arguments as InspectionEntity?;
        return MaterialPageRoute(builder: (_) => InspectionDetailsScreen(inspection: inspection));
      case AppRoutes.customerChecklistResults:
      case AppRoutes.customerDefectsObservations:
      case AppRoutes.customerRepairHistory:
        return MaterialPageRoute(builder: (_) => const CustomerPdfPreviewScreen());
      case AppRoutes.customerReports:
        final equipmentId = settings.arguments?.toString();
        return MaterialPageRoute(
          builder: (_) => CustomerReportListScreen(equipmentId: equipmentId),
        );
      case AppRoutes.customerReportDetails:
        final report = settings.arguments as ReportEntity?;
        return MaterialPageRoute(builder: (_) => ReportDetailsPreviewScreen(report: report));
      case AppRoutes.customerPdfPreview:
      case AppRoutes.customerDownloadReport:
      case AppRoutes.customerShareReport:
        return MaterialPageRoute(builder: (_) => const CustomerPdfPreviewScreen());
      case AppRoutes.customerUpcomingInspections:
        return MaterialPageRoute(builder: (_) => const PendingInspectionsScreen());
      case AppRoutes.customerMaintenanceRequired:
      case AppRoutes.customerCriticalEquipment:
        return MaterialPageRoute(builder: (_) => const CriticalEquipmentScreen());
      case AppRoutes.customerNotifications:
        return MaterialPageRoute(builder: (_) => const AdminNotificationsScreen());
      case AppRoutes.customerProfile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRoutes.customerEditProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      case AppRoutes.customerSettings:
        return MaterialPageRoute(builder: (_) => const SystemSettingsScreen());
      case AppRoutes.customerChangePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      case AppRoutes.customerContact:
      case AppRoutes.customerHelpSupport:
        return MaterialPageRoute(builder: (_) => const HelpSupportScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
