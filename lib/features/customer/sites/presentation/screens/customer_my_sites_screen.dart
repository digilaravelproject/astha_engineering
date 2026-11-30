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
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/customer/sites/presentation/bloc/customer_sites_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerMySitesScreen extends StatefulWidget {
  final bool isEmbedded;

  const CustomerMySitesScreen({super.key, this.isEmbedded = false});

  @override
  State<CustomerMySitesScreen> createState() => _CustomerMySitesScreenState();
}

class _CustomerMySitesScreenState extends State<CustomerMySitesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    context.read<CustomerSitesBloc>().add(const LoadMySitesEvent());
    _scrollController.addListener(_onScroll);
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
      context.read<CustomerSitesBloc>().add(const LoadMoreMySitesEvent());
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<CustomerSitesBloc>().add(SearchMySitesEvent(value));
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<CustomerSitesBloc>().add(const SearchMySitesEvent(''));
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<CustomerSitesBloc>().add(
          LoadMySitesEvent(refresh: true, completer: completer),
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
          : const CustomAppBar(title: 'My Sites & Plants'),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderAndSearch(),
            Expanded(
              child: BlocBuilder<CustomerSitesBloc, CustomerSitesState>(
                builder: (context, state) {
                  if (state is CustomerSitesLoadingState) {
                    return const SkeletonListLoader();
                  }

                  if (state is CustomerSitesErrorState) {
                    return ErrorViewWidget(
                      message: state.message,
                      onRetry: () => context
                          .read<CustomerSitesBloc>()
                          .add(const LoadMySitesEvent()),
                    );
                  }

                  final loaded = state is CustomerSitesLoadedState ? state : null;
                  final sites = loaded?.filteredSites ?? const <SiteEntity>[];
                  final hasQuery = (loaded?.searchQuery.isNotEmpty ?? false) ||
                      loaded?.statusFilter != null;

                  if (sites.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSizes.pageMargin),
                        child: EmptyStateWidget(
                          icon: Icons.location_city_outlined,
                          title: hasQuery ? 'No Matching Sites' : 'No Sites Yet',
                          description: hasQuery
                              ? 'Try a different plant name, state, or status.'
                              : 'No manufacturing plants or sites registered yet.',
                          buttonText: hasQuery ? 'Reset Filters' : 'Refresh',
                          onButtonPressed: () {
                            if (hasQuery) {
                              _searchDebounce?.cancel();
                              _searchController.clear();
                              setState(() {});
                              context
                                  .read<CustomerSitesBloc>()
                                  .add(const FilterMySitesByStatusEvent(null));
                              context
                                  .read<CustomerSitesBloc>()
                                  .add(const SearchMySitesEvent(''));
                            } else {
                              _onRefresh();
                            }
                          },
                        ),
                      ),
                    );
                  }

                  final isLoadingMore = loaded?.isLoadingMore ?? false;
                  final hasMore = loaded?.hasMore ?? false;

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSizes.pageMargin),
                      itemCount: sites.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= sites.length) {
                          return PaginationFooter(
                            isLoadingMore: isLoadingMore,
                            hasMore: hasMore,
                            loadedCount: sites.length,
                            totalCount: loaded?.total ?? sites.length,
                            currentPage: loaded?.currentPage ?? 1,
                            lastPage: loaded?.lastPage ?? 1,
                            onLoadMore: () => context
                                .read<CustomerSitesBloc>()
                                .add(const LoadMoreMySitesEvent()),
                          );
                        }
                        return _buildSiteCard(context, sites[index]);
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
            BlocBuilder<CustomerSitesBloc, CustomerSitesState>(
              buildWhen: (prev, curr) =>
                  (prev is CustomerSitesLoadedState ? prev.total : 0) !=
                  (curr is CustomerSitesLoadedState ? curr.total : 0),
              builder: (context, state) {
                final total =
                    state is CustomerSitesLoadedState ? state.total : 0;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Plant & Site Directory',
                        style: TextStyles.headlineSm),
                    Text(
                      '$total Sites',
                      style:
                          TextStyles.bodySm.copyWith(color: AppColors.outline),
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
              hintText: 'Search by site, state, or address',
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
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          BlocBuilder<CustomerSitesBloc, CustomerSitesState>(
            builder: (context, state) {
              final loaded =
                  state is CustomerSitesLoadedState ? state : null;
              final currentFilter = loaded?.statusFilter;

              return Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SiteFilterChip(
                            label: 'All',
                            selected: currentFilter == null,
                            onTap: () => context
                                .read<CustomerSitesBloc>()
                                .add(const FilterMySitesByStatusEvent(null)),
                          ),
                          const SizedBox(width: 8),
                          _SiteFilterChip(
                            label: 'Active',
                            selected: currentFilter == 'active',
                            onTap: () => context
                                .read<CustomerSitesBloc>()
                                .add(const FilterMySitesByStatusEvent('active')),
                          ),
                          const SizedBox(width: 8),
                          _SiteFilterChip(
                            label: 'Inactive',
                            selected: currentFilter == 'inactive',
                            onTap: () => context
                                .read<CustomerSitesBloc>()
                                .add(const FilterMySitesByStatusEvent('inactive')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (loaded != null && loaded.total > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${loaded.total} total',
                      style:
                          TextStyles.bodySm.copyWith(color: AppColors.outline),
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
        AppRoutes.customerSiteDetails,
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
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.outline,
                  size: 20,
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
                      style:
                          TextStyles.bodySm.copyWith(color: AppColors.outline),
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
            if (site.phone.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    size: 16,
                    color: AppColors.outline,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      site.phone,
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
              style: TextStyles.labelSm
                  .copyWith(color: AppColors.onSurfaceVariant),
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
