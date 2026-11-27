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
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/presentation/bloc/site_bloc.dart';
import 'package:astha_engineering/features/admin/sites/presentation/widgets/site_widgets.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class SiteListScreen extends StatefulWidget {
  final bool isEmbedded;

  const SiteListScreen({super.key, this.isEmbedded = false});

  @override
  State<SiteListScreen> createState() => _SiteListScreenState();
}

class _SiteListScreenState extends State<SiteListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<SiteBloc>().add(const LoadSitesEvent());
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
      context.read<SiteBloc>().add(const LoadMoreSitesEvent());
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<SiteBloc>().add(SearchSitesEvent(value));
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<SiteBloc>().add(const SearchSitesEvent(''));
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<SiteBloc>().add(
          LoadSitesEvent(refresh: true, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _handleDelete(SiteEntity site) async {
    final confirmed = await showDeleteSiteConfirmDialog(context, site);
    if (!confirmed || !mounted) return;
    context.read<SiteBloc>().add(DeleteSiteSubmitEvent(site.id));
  }

  Future<void> _handleToggleStatus(SiteEntity site) async {
    final confirmed = await showToggleSiteStatusConfirmDialog(context, site);
    if (!confirmed || !mounted) return;
    final nextActive = !site.isActive;
    context.read<SiteBloc>().add(
          UpdateSiteSubmitEvent(
            site.copyWith(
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
      appBar: widget.isEmbedded
          ? null
          : CustomAppBar(
              title: 'Sites',
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.add_location_alt_outlined,
                    color: AppColors.primary,
                  ),
                  tooltip: 'Add Site',
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.adminAddSite),
                ),
              ],
            ),
      floatingActionButton: widget.isEmbedded
          ? BlocBuilder<SiteBloc, SiteState>(
              buildWhen: (prev, curr) => prev.sites.isEmpty != curr.sites.isEmpty,
              builder: (context, state) {
                if (state.sites.isEmpty) {
                  return const SizedBox.shrink();
                }
                return FloatingActionButton(
                  backgroundColor: AppColors.primary,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.adminAddSite),
                  child: const Icon(Icons.add, color: AppColors.onPrimary),
                );
              },
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderAndSearch(),
            Expanded(
              child: BlocConsumer<SiteBloc, SiteState>(
                listenWhen: (prev, curr) =>
                    prev.actionStatus != curr.actionStatus &&
                    (curr.actionType == SiteActionType.delete ||
                        curr.actionType == SiteActionType.update ||
                        (curr.actionType == SiteActionType.none &&
                            curr.actionStatus == SiteActionStatus.failure)),
                listener: (context, state) {
                  if (ModalRoute.of(context)?.isCurrent != true) return;
                  if (state.actionStatus == SiteActionStatus.success) {
                    context.read<AdminBloc>().add(LoadAdminDashboardEvent());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.actionMessage ?? 'Updated successfully.',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } else if (state.actionStatus == SiteActionStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.actionMessage ?? 'Action failed.'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if ((state.status == SiteViewStatus.loading ||
                          state.status == SiteViewStatus.initial) &&
                      state.sites.isEmpty) {
                    return const SkeletonListLoader();
                  }

                  if (state.status == SiteViewStatus.error &&
                      state.sites.isEmpty) {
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
                              message:
                                  state.errorMessage ?? 'Failed to load sites.',
                              onRetry: () => context
                                  .read<SiteBloc>()
                                  .add(const LoadSitesEvent()),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (state.sites.isEmpty) {
                    final hasQuery =
                        state.searchQuery.isNotEmpty || state.statusFilter != null;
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
                              icon: Icons.location_city_outlined,
                              title: hasQuery
                                  ? 'No Matching Sites'
                                  : 'No Sites Yet',
                              description: hasQuery
                                  ? 'Try a different plant name, state, customer, or status.'
                                  : 'Add your first customer plant or site location.',
                              buttonText:
                                  hasQuery ? 'Reset Filters' : 'Add Site',
                              onButtonPressed: () {
                                if (hasQuery) {
                                  _searchDebounce?.cancel();
                                  _searchController.clear();
                                  setState(() {});
                                  context
                                      .read<SiteBloc>()
                                      .add(const FilterSitesByStatusEvent(null));
                                  context
                                      .read<SiteBloc>()
                                      .add(const SearchSitesEvent(''));
                                } else {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.adminAddSite,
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
                      state.status == SiteViewStatus.loadingMore;

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSizes.pageMargin),
                      itemCount: state.sites.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= state.sites.length) {
                          return PaginationFooter(
                            isLoadingMore: isLoadingMore,
                            hasMore: state.hasMore,
                            loadedCount: state.sites.length,
                            totalCount: state.total,
                            currentPage: state.currentPage,
                            lastPage: state.lastPage,
                            onLoadMore: () => context
                                .read<SiteBloc>()
                                .add(const LoadMoreSitesEvent()),
                          );
                        }
                        return _buildSiteCard(context, state.sites[index]);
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

  Widget _buildHeaderAndSearch() {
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
            BlocBuilder<SiteBloc, SiteState>(
              buildWhen: (prev, curr) => prev.total != curr.total,
              builder: (context, state) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Plant & Site Directory', style: TextStyles.headlineSm),
                    Text(
                      '${state.total} Sites',
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by site, customer, state, or address',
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
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          BlocBuilder<SiteBloc, SiteState>(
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
                          _SiteFilterChip(
                            label: 'All',
                            selected: state.statusFilter == null,
                            onTap: () => context
                                .read<SiteBloc>()
                                .add(const FilterSitesByStatusEvent(null)),
                          ),
                          const SizedBox(width: 8),
                          _SiteFilterChip(
                            label: 'Active',
                            selected: state.statusFilter == 'active',
                            onTap: () => context
                                .read<SiteBloc>()
                                .add(const FilterSitesByStatusEvent('active')),
                          ),
                          const SizedBox(width: 8),
                          _SiteFilterChip(
                            label: 'Inactive',
                            selected: state.statusFilter == 'inactive',
                            onTap: () => context
                                .read<SiteBloc>()
                                .add(const FilterSitesByStatusEvent('inactive')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!widget.isEmbedded && state.total > 0) ...[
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

  Widget _buildSiteCard(BuildContext context, SiteEntity site) {
    final locationText = [site.address, site.state]
        .where((part) => part.trim().isNotEmpty)
        .join(', ');

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminSiteDetails,
        arguments: site,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              site.name,
                              style: TextStyles.titleMd.copyWith(
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: site.statusLabel,
                            type: site.isActive
                                ? BadgeType.success
                                : BadgeType.neutral,
                          ),
                        ],
                      ),
                      if (site.customerName.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          site.customerName,
                          style: TextStyles.bodySm.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.outline,
                    size: 20,
                  ),
                  onSelected: (action) {
                    if (action == 'edit') {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.adminEditSite,
                        arguments: site,
                      );
                    } else if (action == 'toggle_status') {
                      _handleToggleStatus(site);
                    } else if (action == 'delete') {
                      _handleDelete(site);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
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
                            site.isActive
                                ? Icons.pause_circle_outline
                                : Icons.check_circle_outline,
                            size: 18,
                            color: site.isActive
                                ? AppColors.warning
                                : AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          Text(site.isActive ? 'Mark Inactive' : 'Mark Active'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.error,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Delete',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (locationText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: AppColors.outline,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      locationText,
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (site.email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.mail_outline,
                    size: 16,
                    color: AppColors.outline,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      site.email,
                      style: TextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '${site.totalEquipment} Equipment Units Installed',
              style: TextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SiteFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SiteFilterChip({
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
