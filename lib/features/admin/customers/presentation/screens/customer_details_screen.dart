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
import 'package:astha_engineering/core/widgets/pagination_footer.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/presentation/bloc/customer_bloc.dart';
import 'package:astha_engineering/features/admin/customers/presentation/widgets/customer_avatar.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerDetailsScreen extends StatefulWidget {
  final CustomerEntity? customer;

  const CustomerDetailsScreen({super.key, this.customer});

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  @override
  void initState() {
    super.initState();
    final id = widget.customer?.id;
    if (id != null && id.isNotEmpty) {
      context.read<CustomerBloc>()
        ..add(LoadCustomerDetailsEvent(id))
        ..add(LoadCustomerSitesEvent(id));
    }
  }

  CustomerEntity? _resolveCustomer(CustomerState state) {
    final targetId = widget.customer?.id;
    if (targetId == null || targetId.isEmpty) {
      return state.selectedCustomer ?? widget.customer;
    }
    if (state.selectedCustomer?.id == targetId) {
      return state.selectedCustomer;
    }
    for (final item in state.customers) {
      if (item.id == targetId) return item;
    }
    return widget.customer;
  }

  Future<void> _onRefresh() async {
    final id = widget.customer?.id;
    if (id == null || id.isEmpty) return;
    final detailCompleter = Completer<void>();
    final sitesCompleter = Completer<void>();
    context.read<CustomerBloc>()
      ..add(LoadCustomerDetailsEvent(id, completer: detailCompleter))
      ..add(LoadCustomerSitesEvent(id, refresh: true, completer: sitesCompleter));
    await Future.wait([
      detailCompleter.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {},
      ),
      sitesCompleter.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {},
      ),
    ]);
  }

  Future<void> _handleDelete(CustomerEntity c) async {
    final confirmed = await showDeleteCustomerConfirmDialog(context, c);
    if (!confirmed || !mounted) return;
    context.read<CustomerBloc>().add(DeleteCustomerSubmitEvent(c.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerBloc, CustomerState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == CustomerActionType.delete,
      listener: (context, state) {
        if (state.actionStatus == CustomerActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Customer deleted successfully.',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == CustomerActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to delete customer.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final c = _resolveCustomer(state);
        final isDeleting =
            state.isSubmitting && state.actionType == CustomerActionType.delete;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Customer Details',
            actions: c == null
                ? null
                : [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.primary,
                      ),
                      tooltip: 'Edit Customer',
                      onPressed: isDeleting
                          ? null
                          : () => Navigator.pushNamed(
                                context,
                                AppRoutes.adminEditCustomer,
                                arguments: c,
                              ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      tooltip: 'Delete Customer',
                      onPressed: isDeleting ? null : () => _handleDelete(c),
                    ),
                  ],
          ),
          body: _buildBody(context, state, c),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CustomerState state,
    CustomerEntity? c,
  ) {
    if (c == null && state.isDetailLoading) {
      return const SkeletonDetailLoader();
    }

    if (c == null) {
      return ErrorViewWidget(
        message: state.errorMessage ?? 'Customer details unavailable.',
        onRetry: widget.customer?.id != null
            ? () => context
                .read<CustomerBloc>()
                .add(LoadCustomerDetailsEvent(widget.customer!.id))
            : null,
      );
    }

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
                      CustomerAvatar(customer: c, size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: TextStyles.titleLg),
                            if (c.id.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'ID: ${IdFormatter.formatCustomerId(c.id)}',
                                style: TextStyles.monoSm,
                              ),
                            ],
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: c.statusLabel,
                        type: c.isActive ? BadgeType.success : BadgeType.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile('ACTIVE SITES', '${c.totalSites}'),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.outlineVariant,
                      ),
                      Expanded(
                        child: _buildMetricTile('EQUIPMENT', '${c.totalEquipment}'),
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
                  Text('Contact & Legal Details', style: TextStyles.titleMd),
                  const SizedBox(height: 14),
                  _buildDetailRow('Contact Person', c.contactPerson),
                  _buildDetailRow('Email', c.email),
                  _buildDetailRow('Phone', c.phone),
                  _buildDetailRow(
                    'GST Number',
                    c.gstNumber.isNotEmpty ? c.gstNumber : 'Not specified',
                    isMono: c.gstNumber.isNotEmpty,
                  ),
                  _buildDetailRow('Billing Address', c.address),
                  _buildDetailRow(
                    'Pincode',
                    c.pincode.isNotEmpty ? c.pincode : 'Not specified',
                    isMono: c.pincode.isNotEmpty,
                  ),
                  _buildDetailRow('Status', c.statusLabel),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSitesListSection(context, state, c),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Assign Visit',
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

  Widget _buildSitesListSection(
    BuildContext context,
    CustomerState state,
    CustomerEntity c,
  ) {
    final sites = state.customerSites;
    final countLabel = state.customerSitesTotal > 0
        ? state.customerSitesTotal
        : sites.length;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sites ($countLabel)', style: TextStyles.titleMd),
              TextButton.icon(
                onPressed: () async {
                  final added = await Navigator.pushNamed(
                    context,
                    AppRoutes.adminAddSite,
                    arguments: c,
                  );
                  if (added == true && context.mounted && c.id.isNotEmpty) {
                    context.read<CustomerBloc>()
                      ..add(LoadCustomerDetailsEvent(c.id))
                      ..add(LoadCustomerSitesEvent(c.id, refresh: true));
                  }
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Site'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.isCustomerSitesLoading && sites.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  SkeletonBox(width: double.infinity, height: 68),
                  SizedBox(height: 10),
                  SkeletonBox(width: double.infinity, height: 68),
                ],
              ),
            )
          else if (state.customerSitesError != null && sites.isEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.customerSitesError!,
                  style: TextStyles.bodySm.copyWith(color: AppColors.error),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => context
                      .read<CustomerBloc>()
                      .add(LoadCustomerSitesEvent(c.id)),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            )
          else if (sites.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No sites found for this customer yet.',
                style: TextStyles.bodySm.copyWith(color: AppColors.outline),
              ),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _buildSiteCard(context, sites[index]),
            ),
            PaginationFooter(
              isLoadingMore: state.isCustomerSitesLoadingMore,
              hasMore: state.hasMoreCustomerSites,
              loadedCount: sites.length,
              totalCount: state.customerSitesTotal,
              currentPage: state.customerSitesPage,
              lastPage: state.customerSitesLastPage,
              onLoadMore: () => context
                  .read<CustomerBloc>()
                  .add(LoadMoreCustomerSitesEvent(c.id)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSiteCard(BuildContext context, SiteEntity site) {
    final location = [site.address, site.state]
        .where((e) => e.trim().isNotEmpty)
        .join(', ');

    return InkWell(
      onTap: () async {
        await Navigator.pushNamed(
          context,
          AppRoutes.adminSiteDetails,
          arguments: site,
        );
        if (context.mounted && (widget.customer?.id.isNotEmpty ?? false)) {
          final cid = widget.customer!.id;
          context.read<CustomerBloc>()
            ..add(LoadCustomerDetailsEvent(cid))
            ..add(LoadCustomerSitesEvent(cid, refresh: true));
        }
      },
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    site.name,
                    style: TextStyles.titleMd.copyWith(color: AppColors.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  label: site.statusLabel,
                  type: site.isActive ? BadgeType.success : BadgeType.neutral,
                ),
              ],
            ),
            if (site.customerName.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                site.customerName,
                style: TextStyles.bodySm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (location.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 15,
                    color: AppColors.outline,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      location,
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Text(
              '${site.totalEquipment} Equipment Units',
              style: TextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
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

  Widget _buildDetailRow(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
