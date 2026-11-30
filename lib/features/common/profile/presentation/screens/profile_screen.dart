import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/profile_content_body.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

/// Unified Profile Screen used by Admin, Officer, and Customer panels.
class ProfileScreen extends StatelessWidget {
  final bool isEmbedded;

  const ProfileScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticatedState
            ? state.user
            : context.read<AuthBloc>().currentUser;
        final role = user?.role ?? UserRole.admin;
        final title = isEmbedded ? 'My Profile' : '${role.tabLabel} Profile';

        return Scaffold(
          appBar: CustomAppBar(
            title: title,
            showBackButton: !isEmbedded,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                tooltip: 'Edit Profile',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.editProfile),
              ),
            ],
          ),
          body: ProfileContentBody(
            extraMenuCard: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: AppColors.primary),
                    title: const Text('System Settings'),
                    subtitle: const Text('Notifications, security & theme'),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_outline, color: AppColors.primary),
                    title: const Text('Change Password'),
                    subtitle: const Text('Update login credentials'),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.changePassword),
                  ),
                  if (role == UserRole.customer) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.help_outline, color: AppColors.primary),
                      title: const Text('Help & Support'),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.customerHelpSupport),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Backward compatibility typedefs
typedef AdminProfileScreen = ProfileScreen;
typedef OfficerProfileScreen = ProfileScreen;
typedef CustomerProfileScreen = ProfileScreen;
