import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import '../bloc/auth_bloc.dart';

/// Shared logout action button across Admin, Officer, and Customer panels.
/// Calls the logout API, clears local token/profile data, and navigates to LoginScreen.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticatedState) {
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
        }
      },
      builder: (context, state) {
        return CustomButton(
          text: 'Sign Out',
          variant: ButtonVariant.destructive,
          icon: Icons.logout,
          isLoading: state is AuthLoadingState,
          onPressed: () {
            context.read<AuthBloc>().add(LogoutEvent());
          },
        );
      },
    );
  }
}
