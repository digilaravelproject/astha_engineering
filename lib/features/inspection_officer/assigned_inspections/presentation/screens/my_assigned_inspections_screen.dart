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
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class MyAssignedInspectionsScreen extends StatefulWidget {
  final bool isEmbedded;
  final bool initialToday;
  final String? initialStatus;
  final String? title;
  final bool openEquipmentDetails;

  const MyAssignedInspectionsScreen({
    super.key,
    this.isEmbedded = false,
    this.initialToday = false,
    this.initialStatus,
    this.title,
    this.openEquipmentDetails = false,
  });

  @override
  State<MyAssignedInspectionsScreen> createState() =>
      _MyAssignedInspectionsScreenState();
}

class _MyAssignedInspectionsScreenState
    extends State<MyAssignedInspectionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  bool _todayOnly = false;

  @override
  void initState() {
    super.initState();
    _todayOnly = widget.initialToday;
    _scrollController.addListener(_onScroll);
    context.read<AssignedInspectionsBloc>().add(
          LoadAssignedInspectionsEvent(
            statusFilter: widget.initialStatus,
            today: _todayOnly,
          ),
        );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 200) {
      context
          .read<AssignedInspectionsBloc>()
          .add(const LoadMoreAssignedInspectionsEvent());
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context
          .read<AssignedInspectionsBloc>()
          .add(SearchAssignedInspectionsEvent(value));
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    context
        .read<AssignedInspectionsBloc>()
        .add(const SearchAssignedInspectionsEvent(''));
  }

  Future<void> _onRefresh(String? statusFilter) async {
    final completer = Completer<void>();
    context.read<AssignedInspectionsBloc>().add(
          LoadAssignedInspectionsEvent(
            statusFilter: statusFilter,
            refresh: true,
            completer: completer,
          ),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: widget.isEmbedded
          ? null
          : CustomAppBar(
              title: widget.title ??
                  (widget.initialToday
                      ? "Today's Visits"
                      : 'My Assigned Visits'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                    child: _FilterChipItem(
                      label: 'Today',
                      selected: _todayOnly,
                      onTap: () {
                        setState(() => _todayOnly = !_todayOnly);
                        final currentStatus = context
                            .read<AssignedInspectionsBloc>()
                            .state
                            .statusFilter;
                        context.read<AssignedInspectionsBloc>().add(
                              LoadAssignedInspectionsEvent(
                                statusFilter: currentStatus,
                                today: _todayOnly,
                              ),
                            );
                      },
                    ),
                  ),
                ),
              ],
            ),
      body: SafeArea(
        child: BlocBuilder<AssignedInspectionsBloc, AssignedInspectionsState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderAndFilters(state),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderAndFilters(AssignedInspectionsState state) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pageMargin,
        12,
        AppSizes.pageMargin,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isEmbedded) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Assigned Inspection Schedule',
                    style: TextStyles.headlineSm,
                  ),
                ),
                _FilterChipItem(
                  label: 'Today',
                  selected: _todayOnly,
                  onTap: () {
                    setState(() => _todayOnly = !_todayOnly);
                    context.read<AssignedInspectionsBloc>().add(
                          LoadAssignedInspectionsEvent(
                            statusFilter: state.statusFilter,
                            today: _todayOnly,
                          ),
                        );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by inspection ID, site, or customer',
              hintStyle: TextStyles.bodyMd.copyWith(color: AppColors.outline),
              prefixIcon: const Icon(Icons.search, color: AppColors.outline),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: AppColors.outline),
                      onPressed: _clearSearch,
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
            ),
          ),
          if (widget.initialStatus == null) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipItem(
                    label: 'All',
                    selected: state.statusFilter == null,
                    onTap: () => context
                        .read<AssignedInspectionsBloc>()
                        .add(LoadAssignedInspectionsEvent(today: _todayOnly)),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipItem(
                    label: 'Pending',
                    selected: state.statusFilter == 'pending',
                    onTap: () => context.read<AssignedInspectionsBloc>().add(
                          LoadAssignedInspectionsEvent(
                            statusFilter: 'pending',
                            today: _todayOnly,
                          ),
                        ),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipItem(
                    label: 'In Progress',
                    selected: state.statusFilter == 'in_progress',
                    onTap: () => context.read<AssignedInspectionsBloc>().add(
                          LoadAssignedInspectionsEvent(
                            statusFilter: 'in_progress',
                            today: _todayOnly,
                          ),
                        ),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipItem(
                    label: 'Completed',
                    selected: state.statusFilter == 'completed',
                    onTap: () => context.read<AssignedInspectionsBloc>().add(
                          LoadAssignedInspectionsEvent(
                            statusFilter: 'completed',
                            today: _todayOnly,
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, AssignedInspectionsState state) {
    if (state.status == AssignedInspectionsViewStatus.loading &&
        state.inspections.isEmpty) {
      return const SkeletonListLoader();
    }

    if (state.status == AssignedInspectionsViewStatus.error &&
        state.inspections.isEmpty) {
      return ErrorViewWidget(
        message: state.errorMessage ?? 'Failed to load assigned inspections',
        onRetry: () => context.read<AssignedInspectionsBloc>().add(
              LoadAssignedInspectionsEvent(statusFilter: state.statusFilter),
            ),
      );
    }

    final items = state.filteredInspections;
    final hasQuery =
        state.searchQuery.isNotEmpty || state.statusFilter != null;

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _onRefresh(state.statusFilter),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: EmptyStateWidget(
            icon: Icons.assignment_outlined,
            title: hasQuery ? 'No Matching Visits' : 'No Assigned Visits',
            description: hasQuery
                ? 'Try a different search or status filter.'
                : 'You have no assigned inspections right now.',
            buttonText: hasQuery ? 'Reset Filters' : 'Refresh',
            onButtonPressed: () {
              if (hasQuery) {
                _clearSearch();
                context
                    .read<AssignedInspectionsBloc>()
                    .add(const LoadAssignedInspectionsEvent());
              } else {
                _onRefresh(state.statusFilter);
              }
            },
          ),
        ),
      );
    }

    final isLoadingMore =
        state.status == AssignedInspectionsViewStatus.loadingMore;

    return RefreshIndicator(
      onRefresh: () => _onRefresh(state.statusFilter),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return PaginationFooter(
              isLoadingMore: isLoadingMore,
              hasMore: state.hasMore,
              loadedCount: items.length,
              totalCount: state.total,
              currentPage: state.currentPage,
              lastPage: state.lastPage,
              onLoadMore: () => context
                  .read<AssignedInspectionsBloc>()
                  .add(const LoadMoreAssignedInspectionsEvent()),
            );
          }

          final item = items[index];
          return _buildVisitCard(context, item);
        },
      ),
    );
  }

  Widget _buildVisitCard(BuildContext context, InspectionEntity item) {
    final badgeType = item.status.toLowerCase() == 'completed'
        ? BadgeType.success
        : (item.status.toLowerCase() == 'pending'
            ? BadgeType.warning
            : BadgeType.info);

    return InkWell(
      onTap: () {
        if (widget.openEquipmentDetails && item.equipmentId.isNotEmpty) {
          Navigator.pushNamed(
            context,
            AppRoutes.adminEquipmentDetails,
            arguments: EquipmentEntity(
              id: item.equipmentId,
              name: item.equipmentName,
              equipmentCode: '',
              category: '',
              manufacturer: '',
              serialNumber: '',
              installationDate: '',
              siteId: item.siteId,
              siteName: item.siteName,
              customerId: item.customerId,
              customerName: item.customerName,
              status: item.status,
              condition: item.condition,
            ),
          );
          return;
        }
        Navigator.pushNamed(
          context,
          AppRoutes.officerStartInspection,
          arguments: item,
        );
      },
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(
            color: item.isCritical ? AppColors.error : AppColors.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.inspectionCode, style: TextStyles.monoSm),
                StatusBadge(
                  label: item.status
                      .replaceAll('_', ' ')
                      .split(' ')
                      .map((w) => w.isEmpty
                          ? w
                          : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
                      .join(' '),
                  type: badgeType,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.equipmentName, style: TextStyles.titleMd),
            const SizedBox(height: 2),
            Text(
              '${item.customerName} • ${item.siteName}',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.scheduledDate,
                      style:
                          TextStyles.labelSm.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
                if (item.status.toLowerCase() != 'completed')
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.officerStartInspection,
                      arguments: item,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                    ),
                    child: const Text('Start', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
