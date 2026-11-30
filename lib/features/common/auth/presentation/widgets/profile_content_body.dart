import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../bloc/auth_bloc.dart';
import 'logout_button.dart';
import 'user_avatar_badge.dart';

/// Shared profile view backed by `GET /api/me` across Admin, Officer, and Customer panels.
class ProfileContentBody extends StatefulWidget {
  final Widget? extraMenuCard;

  const ProfileContentBody({super.key, this.extraMenuCard});

  @override
  State<ProfileContentBody> createState() => _ProfileContentBodyState();
}

class _ProfileContentBodyState extends State<ProfileContentBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthBloc>().add(const FetchProfileEvent());
      }
    });
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<AuthBloc>().add(FetchProfileEvent(completer: completer));
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      builder: (context, state) {
        if (state is AuthProfileLoadingState) {
          return const SkeletonDetailLoader();
        }

        if (state is AuthProfileErrorState) {
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.65,
                child: ErrorViewWidget(
                  message: state.message,
                  onRetry: () => context
                      .read<AuthBloc>()
                      .add(const FetchProfileEvent(showSkeleton: true)),
                ),
              ),
            ),
          );
        }

        final user = state is AuthAuthenticatedState
            ? state.user
            : context.read<AuthBloc>().currentUser;
        if (user == null) {
          return const SkeletonDetailLoader();
        }

        final displayName = user.name.isNotEmpty ? user.name : user.role.displayName;
        final subCode = user.employeeCode?.isNotEmpty == true
            ? user.employeeCode!
            : (user.companyName ?? user.role.tabLabel);

        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      const UserAvatarBadge(
                        radius: 36,
                        backgroundColor: AppColors.primary,
                        textColor: AppColors.onPrimary,
                        fontSize: 22,
                      ),
                      const SizedBox(height: 12),
                      Text(displayName, style: TextStyles.headlineSm),
                      const SizedBox(height: 2),
                      Text(
                        '${user.role.displayName} • $subCode',
                        style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 14),
                      _buildRow('Email', user.email),
                      _buildRow('Phone', user.phone?.isNotEmpty == true ? user.phone! : '-'),
                      if (user.companyName?.isNotEmpty == true)
                        _buildRow('Enterprise', user.companyName!),
                      _buildRow(
                        user.role == UserRole.inspectionOfficer ? 'Employee ID' : 'License Code',
                        user.employeeCode?.isNotEmpty == true ? user.employeeCode! : '-',
                      ),
                      _buildRow('Language', user.language ?? 'en-US'),
                    ],
                  ),
                ),
                if (widget.extraMenuCard != null) ...[
                  const SizedBox(height: 16),
                  widget.extraMenuCard!,
                ],
                const SizedBox(height: 28),
                const LogoutButton(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.bodyMd.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
