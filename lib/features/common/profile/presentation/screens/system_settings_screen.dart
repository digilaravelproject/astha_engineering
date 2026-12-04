import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';

/// Unified System Settings screen for Admin, Officer, and Customer roles.
class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  late bool _pushNotifications;
  late bool _biometricLock;
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _syncFromBloc();
  }

  void _syncFromBloc() {
    final authBloc = context.read<AuthBloc>();
    final authState = authBloc.state;
    final user = authState is AuthAuthenticatedState ? authState.user : authBloc.currentUser;
    _pushNotifications = user?.pushNotifications ?? true;
    _biometricLock = user?.biometricLock ?? false;
    _darkMode = user?.darkMode ?? false;
  }

  void _updatePreferences({
    bool? pushNotifications,
    bool? biometricLock,
    bool? darkMode,
  }) {
    setState(() {
      if (pushNotifications != null) _pushNotifications = pushNotifications;
      if (biometricLock != null) _biometricLock = biometricLock;
      if (darkMode != null) _darkMode = darkMode;
    });

    context.read<AuthBloc>().add(
          UpdatePreferencesSubmittedEvent(
            pushNotifications: _pushNotifications,
            biometricLock: _biometricLock,
            darkMode: _darkMode,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
        if (!isCurrent) return;

        if (state is AuthPreferencesUpdatedState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (state is AuthProfileActionErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: const CustomAppBar(title: 'Settings'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (false) ...[
                  Text(
                    'Preferences',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _pushNotifications,
                        onChanged: (val) => _updatePreferences(pushNotifications: val),
                        title: const Text('Push Notifications'),
                        subtitle: const Text('Receive real-time alerts and visit assignments'),
                        secondary: const Icon(Icons.notifications_outlined, color: AppColors.primary),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: _biometricLock,
                        onChanged: (val) => _updatePreferences(biometricLock: val),
                        title: const Text('Biometric Security'),
                        subtitle: const Text('Require fingerprint or Face ID to unlock app'),
                        secondary: const Icon(Icons.fingerprint_outlined, color: AppColors.primary),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: _darkMode,
                        onChanged: (val) => _updatePreferences(darkMode: val),
                        title: const Text('Dark Theme'),
                        subtitle: const Text('Toggle high-contrast dark theme appearance'),
                        secondary: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ],
                Text(
                  'App Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: const Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.info_outline, color: AppColors.primary),
                        title: Text('Version'),
                        trailing: Text('2.4.0 (Enterprise Build)', style: TextStyle(color: AppColors.outline)),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.verified_user_outlined, color: AppColors.primary),
                        title: Text('Compliance'),
                        trailing: Text('ISO 9001:2015', style: TextStyle(color: AppColors.outline)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Backward compatibility typedef
typedef AdminSettingsScreen = SystemSettingsScreen;
