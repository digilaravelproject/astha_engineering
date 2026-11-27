import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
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
          setState(() {
            _pushNotifications = state.user.pushNotifications;
            _biometricLock = state.user.biometricLock;
            _darkMode = state.user.darkMode;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 1),
            ),
          );
        } else if (state is AuthProfileActionErrorState) {
          setState(_syncFromBloc);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isUpdating = state is AuthProfileUpdatingState;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Settings & Security'),
          body: Column(
            children: [
              if (isUpdating) const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.pageMargin),
                  child: Column(
                    children: [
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
                              onChanged: isUpdating
                                  ? null
                                  : (val) => _updatePreferences(pushNotifications: val),
                              title: const Text('Push Notifications for High Critical Alerts'),
                              activeThumbColor: AppColors.primary,
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              value: _biometricLock,
                              onChanged: isUpdating
                                  ? null
                                  : (val) => _updatePreferences(biometricLock: val),
                              title: const Text('Biometric Fingerprint / Face ID Unlock'),
                              activeThumbColor: AppColors.primary,
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              value: _darkMode,
                              onChanged: isUpdating
                                  ? null
                                  : (val) => _updatePreferences(darkMode: val),
                              title: const Text('Dark Mode (Testing preview)'),
                              activeThumbColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
