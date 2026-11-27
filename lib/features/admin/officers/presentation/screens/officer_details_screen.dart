import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'package:astha_engineering/features/admin/officers/presentation/widgets/officer_avatar.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OfficerDetailsScreen extends StatefulWidget {
  final OfficerEntity? officer;

  const OfficerDetailsScreen({super.key, this.officer});

  @override
  State<OfficerDetailsScreen> createState() => _OfficerDetailsScreenState();
}

class _OfficerDetailsScreenState extends State<OfficerDetailsScreen> {
  @override
  void initState() {
    super.initState();
    final id = widget.officer?.id;
    if (id != null && id.isNotEmpty) {
      context.read<OfficerBloc>().add(LoadOfficerDetailsEvent(id));
    }
  }

  OfficerEntity? _resolveOfficer(OfficerState state) {
    final targetId = widget.officer?.id;
    if (targetId == null || targetId.isEmpty) {
      return state.selectedOfficer ?? widget.officer;
    }
    if (state.selectedOfficer?.id == targetId) {
      return state.selectedOfficer;
    }
    for (final item in state.officers) {
      if (item.id == targetId) return item;
    }
    return widget.officer;
  }

  Future<void> _onRefresh() async {
    final id = widget.officer?.id;
    if (id == null || id.isEmpty) return;
    final completer = Completer<void>();
    context.read<OfficerBloc>().add(
          LoadOfficerDetailsEvent(id, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _handleChangePhoto(OfficerEntity off) async {
    final file = await pickOfficerImageSheet(context);
    if (file == null || !mounted) return;
    context.read<OfficerBloc>().add(
          UpdateOfficerImageSubmitEvent(id: off.id, profileImage: file),
        );
  }

  Future<void> _handleDelete(OfficerEntity off) async {
    final confirmed = await showDeleteOfficerConfirmDialog(context, off);
    if (!confirmed || !mounted) return;
    context.read<OfficerBloc>().add(DeleteOfficerSubmitEvent(off.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OfficerBloc, OfficerState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          (curr.actionType == OfficerActionType.delete ||
              curr.actionType == OfficerActionType.updateImage),
      listener: (context, state) {
        if (state.actionStatus == OfficerActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Updated successfully.'),
              backgroundColor: AppColors.success,
            ),
          );
          if (state.actionType == OfficerActionType.delete) {
            Navigator.pop(context);
          }
        } else if (state.actionStatus == OfficerActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Action failed.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final off = _resolveOfficer(state);
        final isUploadingPhoto = state.isSubmitting &&
            state.actionType == OfficerActionType.updateImage;
        final isDeleting =
            state.isSubmitting && state.actionType == OfficerActionType.delete;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Officer Profile',
            actions: off == null
                ? null
                : [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                      tooltip: 'Edit Officer',
                      onPressed: isDeleting
                          ? null
                          : () => Navigator.pushNamed(
                                context,
                                AppRoutes.adminEditOfficer,
                                arguments: off,
                              ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      tooltip: 'Delete Officer',
                      onPressed: isDeleting ? null : () => _handleDelete(off),
                    ),
                  ],
          ),
          body: _buildBody(context, state, off, isUploadingPhoto),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    OfficerState state,
    OfficerEntity? off,
    bool isUploadingPhoto,
  ) {
    if (off == null && state.isDetailLoading) {
      return const SkeletonDetailLoader();
    }

    if (off == null) {
      return ErrorViewWidget(
        message: state.errorMessage ?? 'Officer profile unavailable.',
        onRetry: widget.officer?.id != null
            ? () => context
                .read<OfficerBloc>()
                .add(LoadOfficerDetailsEvent(widget.officer!.id))
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            if (state.isDetailLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      OfficerAvatar(
                        officer: off,
                        radius: 40,
                        backgroundColor: AppColors.primaryContainer,
                      ),
                      if (isUploadingPhoto)
                        const Positioned.fill(
                          child: CircleAvatar(
                            backgroundColor: Colors.black38,
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      InkWell(
                        onTap: isUploadingPhoto
                            ? null
                            : () => _handleChangePhoto(off),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.surface, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            size: 14,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(off.name, style: TextStyles.headlineSm),
                  const SizedBox(height: 2),
                  Text(off.officerCode, style: TextStyles.monoSm),
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: off.isActive ? 'Field Active' : 'Inactive',
                    type: off.isActive ? BadgeType.success : BadgeType.neutral,
                  ),
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          'ACTIVE ASSIGNMENTS',
                          '${off.activeInspectionsCount}',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.outlineVariant,
                      ),
                      Expanded(
                        child: _buildMetricTile(
                          'COMPLETED AUDITS',
                          '${off.completedCount}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contact Info', style: TextStyles.titleMd),
                  const SizedBox(height: 12),
                  _buildDetailRow('Email ID', off.email),
                  _buildDetailRow('Mobile Phone', off.phone),
                  _buildDetailRow(
                    'Certification',
                    off.certification.isNotEmpty
                        ? off.certification
                        : 'Not specified',
                  ),
                  _buildDetailRow('Role', off.role.displayName),
                  _buildDetailRow('Status', off.statusLabel),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Assign New Task',
              icon: Icons.assignment_add,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.adminAssignInspection,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyles.labelSm.copyWith(color: AppColors.outline)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyles.headlineMd.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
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
            child: Text(value, style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface)),
          ),
        ],
      ),
    );
  }
}
