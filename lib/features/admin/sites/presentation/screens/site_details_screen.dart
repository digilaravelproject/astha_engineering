import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/id_formatter.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/presentation/bloc/site_bloc.dart';
import 'package:astha_engineering/features/admin/sites/presentation/widgets/site_widgets.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class SiteDetailsScreen extends StatefulWidget {
  final SiteEntity? site;

  const SiteDetailsScreen({super.key, this.site});

  @override
  State<SiteDetailsScreen> createState() => _SiteDetailsScreenState();
}

class _SiteDetailsScreenState extends State<SiteDetailsScreen> {
  @override
  void initState() {
    super.initState();
    final id = widget.site?.id;
    if (id != null && id.isNotEmpty) {
      context.read<SiteBloc>().add(LoadSiteDetailsEvent(id));
    }
  }

  SiteEntity? _resolveSite(SiteState state) {
    final targetId = widget.site?.id;
    if (targetId == null || targetId.isEmpty) {
      return state.selectedSite ?? widget.site;
    }
    if (state.selectedSite?.id == targetId) {
      return state.selectedSite;
    }
    for (final item in state.sites) {
      if (item.id == targetId) return item;
    }
    return widget.site;
  }

  Future<void> _onRefresh() async {
    final id = widget.site?.id;
    if (id == null || id.isEmpty) return;
    final completer = Completer<void>();
    context.read<SiteBloc>().add(
          LoadSiteDetailsEvent(id, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _handleDelete(SiteEntity s) async {
    final confirmed = await showDeleteSiteConfirmDialog(context, s);
    if (!confirmed || !mounted) return;
    context.read<SiteBloc>().add(DeleteSiteSubmitEvent(s.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SiteBloc, SiteState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == SiteActionType.delete,
      listener: (context, state) {
        if (state.actionStatus == SiteActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Site deleted successfully.',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == SiteActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to delete site.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final s = _resolveSite(state);
        final isDeleting =
            state.isSubmitting && state.actionType == SiteActionType.delete;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Site Details',
            actions: s == null
                ? null
                : [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.primary,
                      ),
                      tooltip: 'Edit Site',
                      onPressed: isDeleting
                          ? null
                          : () => Navigator.pushNamed(
                                context,
                                AppRoutes.adminEditSite,
                                arguments: s,
                              ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      tooltip: 'Delete Site',
                      onPressed: isDeleting ? null : () => _handleDelete(s),
                    ),
                  ],
          ),
          body: _buildBody(context, state, s),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, SiteState state, SiteEntity? s) {
    if (s == null && state.isDetailLoading) {
      return const SkeletonDetailLoader();
    }

    if (s == null) {
      return ErrorViewWidget(
        message: state.errorMessage ?? 'Site details unavailable.',
        onRetry: widget.site?.id != null
            ? () => context
                .read<SiteBloc>()
                .add(LoadSiteDetailsEvent(widget.site!.id))
            : null,
      );
    }

    final fullLoc = [s.address, s.state]
        .where((e) => e.trim().isNotEmpty)
        .join(', ');

    final coordsText = (s.latitude != null && s.longitude != null)
        ? '${s.latitude!.toStringAsFixed(4)}° N, ${s.longitude!.toStringAsFixed(4)}° E'
        : 'Not specified';

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.isDetailLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 2),
              ),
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
                  Row(
                    children: [
                      Expanded(child: Text(s.name, style: TextStyles.headlineSm)),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: s.statusLabel,
                        type: s.isActive ? BadgeType.success : BadgeType.neutral,
                      ),
                    ],
                  ),
                  if (fullLoc.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: AppColors.outline,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            fullLoc,
                            style: TextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
                  Text('Plant & Contact Details', style: TextStyles.titleMd),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Site ID',
                    IdFormatter.formatSiteId(s.id).isNotEmpty
                        ? IdFormatter.formatSiteId(s.id)
                        : 'Not specified',
                    isMono: IdFormatter.formatSiteId(s.id).isNotEmpty,
                  ),
                  _buildDetailRow(
                    'State / Region',
                    s.state.isNotEmpty ? s.state : 'Not specified',
                  ),
                  _buildDetailRow(
                    'Email',
                    s.email.isNotEmpty ? s.email : 'Not specified',
                  ),
                  _buildDetailRow(
                    'Mobile Number',
                    s.phone.isNotEmpty ? s.phone : 'Not specified',
                  ),
                  _buildDetailRow(
                    'Additional Notes',
                    s.additionalContactDetails.isNotEmpty
                        ? s.additionalContactDetails
                        : 'Not specified',
                  ),
                  _buildDetailRow(
                    'GPS Coordinates',
                    coordsText,
                    isMono: s.latitude != null && s.longitude != null,
                  ),
                  _buildDetailRow(
                    'Installed Assets',
                    '${s.totalEquipment} Units',
                  ),
                  _buildDetailRow('Status', s.statusLabel),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildCustomerDetailsCard(s),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'View Equipment',
                    variant: ButtonVariant.secondary,
                    icon: Icons.precision_manufacturing,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.adminEquipment,
                      arguments: {'siteId': s.id},
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Assign Inspection',
                    icon: Icons.add_task,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.adminAssignInspection,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerDetailsCard(SiteEntity s) {
    final c = s.customer;
    final formattedCustomerId = IdFormatter.formatCustomerId(s.customerId);
    final contactPerson =
        (c?.contactPerson.isNotEmpty ?? false) ? c!.contactPerson : 'Not specified';
    final email = (c?.email.isNotEmpty ?? false) ? c!.email : 'Not specified';
    final phone = (c?.phone.isNotEmpty ?? false) ? c!.phone : 'Not specified';
    final address = (c?.address.isNotEmpty ?? false) ? c!.address : 'Not specified';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Customer Details', style: TextStyles.titleMd),
          const SizedBox(height: 12),
          _buildDetailRow(
            'Customer ID',
            formattedCustomerId.isNotEmpty
                ? formattedCustomerId
                : 'Not specified',
            isMono: formattedCustomerId.isNotEmpty,
          ),
          _buildDetailRow(
            'Company Name',
            s.customerName.isNotEmpty ? s.customerName : 'Not specified',
          ),
          _buildDetailRow('Contact Person', contactPerson),
          _buildDetailRow('Email', email),
          _buildDetailRow('Phone', phone),
          _buildDetailRow('Billing Address', address),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(
              value,
              style: isMono
                  ? TextStyles.monoSm
                  : TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
