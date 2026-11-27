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
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'package:astha_engineering/features/admin/officers/presentation/widgets/officer_avatar.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionOfficerListScreen extends StatefulWidget {
  const InspectionOfficerListScreen({super.key});

  @override
  State<InspectionOfficerListScreen> createState() =>
      _InspectionOfficerListScreenState();
}

class _InspectionOfficerListScreenState
    extends State<InspectionOfficerListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<OfficerBloc>().add(const LoadOfficersEvent());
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
    final position = _scrollController.position;
    if (position.maxScrollExtent > 0 &&
        position.pixels >= position.maxScrollExtent - 200) {
      context.read<OfficerBloc>().add(const LoadMoreOfficersEvent());
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<OfficerBloc>().add(SearchOfficersEvent(value));
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<OfficerBloc>().add(const SearchOfficersEvent(''));
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<OfficerBloc>().add(
          LoadOfficersEvent(refresh: true, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _handleDelete(OfficerEntity officer) async {
    final confirmed = await showDeleteOfficerConfirmDialog(context, officer);
    if (!confirmed || !mounted) return;
    context.read<OfficerBloc>().add(DeleteOfficerSubmitEvent(officer.id));
  }

  Future<void> _handleToggleStatus(OfficerEntity officer) async {
    final confirmed = await showToggleOfficerStatusConfirmDialog(
      context,
      officer,
    );
    if (!confirmed || !mounted) return;
    final nextActive = !officer.isActive;
    context.read<OfficerBloc>().add(
          UpdateOfficerSubmitEvent(
            officer: officer.copyWith(
              isActive: nextActive,
              status: nextActive ? 'active' : 'inactive',
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Inspection Officers',
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt, color: AppColors.primary),
            tooltip: 'Add Officer',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.adminAddOfficer),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchAndFilters(),
            Expanded(
              child: BlocConsumer<OfficerBloc, OfficerState>(
                listenWhen: (prev, curr) =>
                    prev.actionStatus != curr.actionStatus &&
                    (curr.actionType == OfficerActionType.delete ||
                        curr.actionType == OfficerActionType.update ||
                        (curr.actionType == OfficerActionType.none &&
                            curr.actionStatus == OfficerActionStatus.failure)),
                listener: (context, state) {
                  if (ModalRoute.of(context)?.isCurrent != true) return;
                  if (state.actionStatus == OfficerActionStatus.success) {
                    context.read<AdminBloc>().add(LoadAdminDashboardEvent());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.actionMessage ?? 'Updated successfully.',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } else if (state.actionStatus ==
                      OfficerActionStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.actionMessage ?? 'Action failed.',
                        ),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if ((state.status == OfficerViewStatus.loading ||
                          state.status == OfficerViewStatus.initial) &&
                      state.officers.isEmpty) {
                    return const SkeletonListLoader();
                  }

                  if (state.status == OfficerViewStatus.error &&
                      state.officers.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: ErrorViewWidget(
                              message: state.errorMessage ??
                                  'Failed to load inspection officers.',
                              onRetry: () => context
                                  .read<OfficerBloc>()
                                  .add(const LoadOfficersEvent()),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (state.officers.isEmpty) {
                    final hasQuery = state.searchQuery.isNotEmpty ||
                        state.statusFilter != null;
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: EmptyStateWidget(
                              icon: Icons.badge_outlined,
                              title: hasQuery
                                  ? 'No Matching Officers'
                                  : 'No Inspection Officers Yet',
                              description: hasQuery
                                  ? 'Try a different name, employee code, or status filter.'
                                  : 'Add your first inspection officer to manage field audits.',
                              buttonText:
                                  hasQuery ? 'Reset Filters' : 'Add Officer',
                              onButtonPressed: () {
                                if (hasQuery) {
                                  _searchDebounce?.cancel();
                                  _searchController.clear();
                                  setState(() {});
                                  context.read<OfficerBloc>().add(
                                        const FilterOfficersByStatusEvent(null),
                                      );
                                  context
                                      .read<OfficerBloc>()
                                      .add(const SearchOfficersEvent(''));
                                } else {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.adminAddOfficer,
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final isLoadingMore =
                      state.status == OfficerViewStatus.loadingMore;

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSizes.pageMargin),
                      itemCount: state.officers.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= state.officers.length) {
                          return PaginationFooter(
                            isLoadingMore: isLoadingMore,
                            hasMore: state.hasMore,
                            loadedCount: state.officers.length,
                            totalCount: state.total,
                            currentPage: state.currentPage,
                            lastPage: state.lastPage,
                            onLoadMore: () => context
                                .read<OfficerBloc>()
                                .add(const LoadMoreOfficersEvent()),
                          );
                        }
                        return _buildOfficerCard(context, state.officers[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pageMargin,
        12,
        AppSizes.pageMargin,
        12,
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by name, code, or email',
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
                borderSide: BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: BorderSide(color: AppColors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          BlocBuilder<OfficerBloc, OfficerState>(
            buildWhen: (prev, curr) =>
                prev.statusFilter != curr.statusFilter ||
                prev.total != curr.total,
            builder: (context, state) {
              return Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChipButton(
                            label: 'All',
                            selected: state.statusFilter == null,
                            onTap: () => context
                                .read<OfficerBloc>()
                                .add(const FilterOfficersByStatusEvent(null)),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipButton(
                            label: 'Active',
                            selected: state.statusFilter == 'active',
                            onTap: () => context
                                .read<OfficerBloc>()
                                .add(const FilterOfficersByStatusEvent('active')),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipButton(
                            label: 'Inactive',
                            selected: state.statusFilter == 'inactive',
                            onTap: () => context
                                .read<OfficerBloc>()
                                .add(const FilterOfficersByStatusEvent('inactive')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.total > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${state.total} total',
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfficerCard(BuildContext context, OfficerEntity officer) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminOfficerDetails,
        arguments: officer,
      ),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(
          children: [
            OfficerAvatar(officer: officer, radius: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          officer.name,
                          style: TextStyles.titleMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: officer.statusLabel,
                        type: officer.isActive
                            ? BadgeType.success
                            : BadgeType.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(officer.officerCode, style: TextStyles.monoSm),
                  if (officer.email.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      officer.email,
                      style: TextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${officer.activeInspectionsCount} Active Visits • ${officer.completedCount} Completed',
                    style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.outline, size: 20),
              onSelected: (action) {
                if (action == 'edit') {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.adminEditOfficer,
                    arguments: officer,
                  );
                } else if (action == 'toggle_status') {
                  _handleToggleStatus(officer);
                } else if (action == 'delete') {
                  _handleDelete(officer);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'toggle_status',
                  child: Row(
                    children: [
                      Icon(
                        officer.isActive
                            ? Icons.pause_circle_outline
                            : Icons.check_circle_outline,
                        size: 18,
                        color: officer.isActive
                            ? AppColors.warning
                            : AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        officer.isActive ? 'Mark Inactive' : 'Mark Active',
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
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
