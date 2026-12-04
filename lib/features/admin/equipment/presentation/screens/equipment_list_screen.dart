import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/empty_state_widget.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/pagination_footer.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/equipment/presentation/bloc/equipment_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class EquipmentListScreen extends StatefulWidget {
  final String? initialConditionFilter;
  final String? siteId;

  const EquipmentListScreen({
    super.key,
    this.initialConditionFilter,
    this.siteId,
  });

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<EquipmentBloc>().add(
          LoadEquipmentEvent(
            conditionStatus: widget.initialConditionFilter,
            siteId: widget.siteId,
          ),
        );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 200) {
      context.read<EquipmentBloc>().add(const LoadMoreEquipmentEvent());
    }
  }

  Future<void> _onRefresh(String? filter) async {
    final completer = Completer<void>();
    context.read<EquipmentBloc>().add(
          LoadEquipmentEvent(
            conditionStatus: filter,
            siteId: widget.siteId,
            refresh: true,
            completer: completer,
          ),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _confirmDelete(EquipmentEntity item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Equipment'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<EquipmentBloc>().add(DeleteEquipmentSubmitEvent(item.id));
    }
  }

  Future<void> _confirmToggleStatus(EquipmentEntity item) async {
    final isCurrentlyActive = item.status.toLowerCase() != 'inactive';
    final nextStatus = isCurrentlyActive ? 'inactive' : 'active';
    final actionLabel = isCurrentlyActive ? 'Inactive' : 'Active';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Mark $actionLabel'),
        content: Text(
          'Are you sure you want to mark "${item.name}" as $actionLabel?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<EquipmentBloc>().add(
            UpdateEquipmentSubmitEvent(item.id, {'status': nextStatus}),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EquipmentBloc, EquipmentState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          (curr.actionType == EquipmentActionType.delete ||
              curr.actionType == EquipmentActionType.update),
      listener: (context, state) {
        if (state.actionStatus == EquipmentActionStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Equipment deleted'),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state.actionStatus == EquipmentActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to delete equipment'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceContainerLow,
        appBar: const CustomAppBar(
          title: 'Equipment Inventory',
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primary,
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.adminAddEquipment),
          child: const Icon(Icons.add, color: AppColors.onPrimary),
        ),
        body: SafeArea(
          child: BlocBuilder<EquipmentBloc, EquipmentState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: AppColors.surface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.pageMargin,
                      vertical: 10,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            label: 'All',
                            selected: state.conditionFilter == null,
                            onTap: () => context.read<EquipmentBloc>().add(
                                  LoadEquipmentEvent(siteId: widget.siteId),
                                ),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Operational',
                            selected: state.conditionFilter == 'operational',
                            onTap: () => context.read<EquipmentBloc>().add(
                                  LoadEquipmentEvent(
                                    conditionStatus: 'operational',
                                    siteId: widget.siteId,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Maintenance',
                            selected: state.conditionFilter == 'maintenance',
                            onTap: () => context.read<EquipmentBloc>().add(
                                  LoadEquipmentEvent(
                                    conditionStatus: 'maintenance',
                                    siteId: widget.siteId,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Critical',
                            selected: state.conditionFilter == 'critical',
                            onTap: () => context.read<EquipmentBloc>().add(
                                  LoadEquipmentEvent(
                                    conditionStatus: 'critical',
                                    siteId: widget.siteId,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: _buildBody(context, state),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, EquipmentState state) {
    if (state.status == EquipmentViewStatus.loading &&
        state.equipment.isEmpty) {
      return const SkeletonListLoader();
    }

    if (state.status == EquipmentViewStatus.error && state.equipment.isEmpty) {
      return ErrorViewWidget(
        message: state.errorMessage ?? 'Failed to load equipment',
        onRetry: () => context.read<EquipmentBloc>().add(
              LoadEquipmentEvent(conditionStatus: state.conditionFilter),
            ),
      );
    }

    if (state.equipment.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _onRefresh(state.conditionFilter),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: EmptyStateWidget(
            icon: Icons.precision_manufacturing_outlined,
            title: 'No Equipment Found',
            description: 'Add your first equipment asset to get started.',
            buttonText: 'Add Equipment',
            onButtonPressed: () =>
                Navigator.pushNamed(context, AppRoutes.adminAddEquipment),
          ),
        ),
      );
    }

    final isLoadingMore = state.status == EquipmentViewStatus.loadingMore;

    return RefreshIndicator(
      onRefresh: () => _onRefresh(state.conditionFilter),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        itemCount: state.equipment.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= state.equipment.length) {
            return PaginationFooter(
              isLoadingMore: isLoadingMore,
              hasMore: state.hasMore,
              loadedCount: state.equipment.length,
              totalCount: state.total,
              currentPage: state.currentPage,
              lastPage: state.lastPage,
              onLoadMore: () => context
                  .read<EquipmentBloc>()
                  .add(const LoadMoreEquipmentEvent()),
            );
          }

          final item = state.equipment[index];
          return InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.adminEquipmentDetails,
              arguments: item,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08124A91),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyles.titleMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: item.status,
                        type: item.status.toLowerCase() == 'inactive'
                            ? BadgeType.neutral
                            : BadgeType.success,
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          size: 20,
                          color: AppColors.outline,
                        ),
                        onSelected: (val) {
                          if (val == 'edit') {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.adminEditEquipment,
                              arguments: item,
                            );
                          } else if (val == 'toggle_status') {
                            _confirmToggleStatus(item);
                          } else if (val == 'delete') {
                            _confirmDelete(item);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(
                            value: 'toggle_status',
                            child: Text(
                              item.status.toLowerCase() != 'inactive'
                                  ? 'Mark Inactive'
                                  : 'Mark Active',
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              'Delete',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (item.customerName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.customerName,
                      style: TextStyles.bodySm.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${item.equipmentCode} • S/N: ${item.serialNumber}',
                    style: TextStyles.monoSm.copyWith(color: AppColors.outline),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${item.siteName} (${item.manufacturer})',
                    style: TextStyles.bodySm
                        .copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Condition: ${item.condition}',
                    style: TextStyles.labelSm.copyWith(
                      color: item.condition.toLowerCase() == 'critical'
                          ? AppColors.error
                          : (item.condition.toLowerCase() == 'maintenance'
                              ? AppColors.warning
                              : AppColors.success),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyles.labelSm.copyWith(
            color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
