import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_navigation.dart';
import 'features/admin/customers/presentation/bloc/customer_bloc.dart';
import 'features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'features/common/notifications/presentation/bloc/notification_bloc.dart';
import 'features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'features/admin/sites/presentation/bloc/site_bloc.dart';
import 'features/admin/equipment/presentation/bloc/equipment_bloc.dart';
import 'features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';
import 'features/common/auth/presentation/bloc/auth_bloc.dart';
import 'features/customer/dashboard/presentation/bloc/customer_dashboard_bloc.dart';
import 'features/customer/sites/presentation/bloc/customer_sites_bloc.dart';
import 'features/inspection_officer/dashboard/presentation/bloc/officer_dashboard_bloc.dart';
import 'routes/app_routes.dart';
import 'routes/route_generator.dart';

class AsthaEngineeringApp extends StatelessWidget {
  const AsthaEngineeringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>(),
        ),
        BlocProvider<AdminBloc>(
          create: (_) => sl<AdminBloc>(),
        ),
        BlocProvider<OfficerBloc>(
          create: (_) => sl<OfficerBloc>(),
        ),
        BlocProvider<CustomerBloc>(
          create: (_) => sl<CustomerBloc>(),
        ),
        BlocProvider<SiteBloc>(
          create: (_) => sl<SiteBloc>(),
        ),
        BlocProvider<NotificationBloc>(
          create: (_) => sl<NotificationBloc>(),
        ),
        BlocProvider<CustomerDashboardBloc>(
          create: (_) => sl<CustomerDashboardBloc>(),
        ),
        BlocProvider<CustomerSitesBloc>(
          create: (_) => sl<CustomerSitesBloc>(),
        ),
        BlocProvider<OfficerDashboardBloc>(
          create: (_) => sl<OfficerDashboardBloc>(),
        ),
        BlocProvider<EquipmentBloc>(
          create: (_) => sl<EquipmentBloc>(),
        ),
        BlocProvider<AssignedInspectionsBloc>(
          create: (_) => sl<AssignedInspectionsBloc>(),
        ),
      ],
      child: MaterialApp(
        navigatorKey: AppNavigation.navigatorKey,
        scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: RouteGenerator.generateRoute,
      ),
    );
  }
}
