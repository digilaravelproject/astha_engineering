import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_assets.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_strings.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrapAuth();
  }

  Future<void> _bootstrapAuth() async {
    final authBloc = context.read<AuthBloc>();
    authBloc.add(CheckAuthStatusEvent());
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    AuthState state = authBloc.state;
    if (state is AuthInitialState || state is AuthLoadingState) {
      state = await authBloc.stream.firstWhere(
        (s) => s is AuthAuthenticatedState || s is AuthUnauthenticatedState,
      );
      if (!mounted) return;
    }

    if (state is AuthAuthenticatedState) {
      Navigator.pushReplacementNamed(context, state.user.role.homeRoute);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.secondary,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  AppAssets.logoTransparent,
                  width: 140,
                  height: 140,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 20),
                Text(
                  AppStrings.appName,
                  style: TextStyles.displayLgMobile.copyWith(
                    color: AppColors.onPrimary,
                    letterSpacing: -0.25,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
