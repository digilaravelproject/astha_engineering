import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'features/common/auth/presentation/bloc/auth_bloc.dart';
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
          create: (_) => sl<AdminBloc>()..add(LoadAdminDashboardEvent()),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: RouteGenerator.generateRoute,
      ),
    );
  }
}
