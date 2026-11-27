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
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/presentation/bloc/customer_bloc.dart';
import 'package:astha_engineering/features/admin/customers/presentation/widgets/customer_avatar.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerListScreen extends StatefulWidget {
  final bool isEmbedded;

  const CustomerListScreen({super.key, this.isEmbedded = false});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<CustomerBloc>().add(const LoadCustomersEvent());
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
      context.read<CustomerBloc>().add(const LoadMoreCustomersEvent());
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<CustomerBloc>().add(SearchCustomersEvent(value));
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<CustomerBloc>().add(const SearchCustomersEvent(''));
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<CustomerBloc>().add(
          LoadCustomersEvent(refresh: true, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _handleDelete(CustomerEntity customer) async {
    final confirmed = await showDeleteCustomerConfirmDialog(context, customer);
    if (!confirmed || !mounted) return;
    context.read<CustomerBloc>().add(DeleteCustomerSubmitEvent(customer.id));
  }

  Future<void> _handleToggleStatus(CustomerEntity customer) async {
    final confirmed = await showToggleCustomerStatusConfirmDialog(
      context,
      customer,
    );
    if (!confirmed || !mounted) return;
    final nextActive = !customer.isActive;
    context.read<CustomerBloc>().add(
          UpdateCustomerSubmitEvent(
            customer.copyWith(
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
              title: 'Customers',
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_add_outlined, color: AppColors.primary),
                  tooltip: 'Add Customer',
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.adminAddCustomer),
                ),
              ],
            ),
      floatingActionButton: widget.isEmbedded
          ? BlocBuilder<CustomerBloc, CustomerState>(
              buildWhen: (prev, curr) =>
                  prev.customers.isEmpty != curr.customers.isEmpty,
              builder: (context, state) {
                if (state.customers.isEmpty) {
                  return const SizedBox.shrink();
                }
                return FloatingActionButton(
                  backgroundColor: AppColors.primary,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.adminAddCustomer,
                  ),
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
              child: BlocConsumer<CustomerBloc, CustomerState>(
                listenWhen: (prev, curr) =>
                    prev.actionStatus != curr.actionStatus &&
                    (curr.actionType == CustomerActionType.delete ||
                        curr.actionType == CustomerActionType.update ||
                        (curr.actionType == CustomerActionType.none &&
                            curr.actionStatus == CustomerActionStatus.failure)),
                listener: (context, state) {
                  if (ModalRoute.of(context)?.isCurrent != true) return;
                  if (state.actionStatus == CustomerActionStatus.success) {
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
                      CustomerActionStatus.failure) {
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
                  if ((state.status == CustomerViewStatus.loading ||
                          state.status == CustomerViewStatus.initial) &&
                      state.customers.isEmpty) {
                    return const SkeletonListLoader();
                  }

                  if (state.status == CustomerViewStatus.error &&
                      state.customers.isEmpty) {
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
                                  'Failed to load customers.',
                              onRetry: () => context
                                  .read<CustomerBloc>()
                                  .add(const LoadCustomersEvent()),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (state.customers.isEmpty) {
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
                              icon: Icons.apartment_outlined,
                              title: hasQuery
                                  ? 'No Matching Customers'
                                  : 'No Customers Yet',
                              description: hasQuery
                                  ? 'Try a different company name, contact person, GSTIN, or status.'
                                  : 'Add your first customer account to manage sites and inspections.',
                              buttonText:
                                  hasQuery ? 'Reset Filters' : 'Add Customer',
                              onButtonPressed: () {
                                if (hasQuery) {
                                  _searchDebounce?.cancel();
                                  _searchController.clear();
                                  setState(() {});
                                  context.read<CustomerBloc>().add(
                                        const FilterCustomersByStatusEvent(
                                          null,
                                        ),
                                      );
                                  context
                                      .read<CustomerBloc>()
                                      .add(const SearchCustomersEvent(''));
                                } else {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.adminAddCustomer,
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
                      state.status == CustomerViewStatus.loadingMore;

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSizes.pageMargin),
                      itemCount: state.customers.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= state.customers.length) {
                          return PaginationFooter(
                            isLoadingMore: isLoadingMore,
                            hasMore: state.hasMore,
                            loadedCount: state.customers.length,
                            totalCount: state.total,
                            currentPage: state.currentPage,
                            lastPage: state.lastPage,
                            onLoadMore: () => context
                                .read<CustomerBloc>()
                                .add(const LoadMoreCustomersEvent()),
                          );
                        }
                        return _buildCustomerCard(context, state.customers[index]);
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
            BlocBuilder<CustomerBloc, CustomerState>(
              buildWhen: (prev, curr) => prev.total != curr.total,
              builder: (context, state) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Customer Directory', style: TextStyles.headlineSm),
                    Text(
                      '${state.total} Accounts',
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
              hintText: 'Search by company, contact, GST, or email',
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
          BlocBuilder<CustomerBloc, CustomerState>(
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
                          _CustomerFilterChip(
                            label: 'All',
                            selected: state.statusFilter == null,
                            onTap: () => context
                                .read<CustomerBloc>()
                                .add(const FilterCustomersByStatusEvent(null)),
                          ),
                          const SizedBox(width: 8),
                          _CustomerFilterChip(
                            label: 'Active',
                            selected: state.statusFilter == 'active',
                            onTap: () => context
                                .read<CustomerBloc>()
                                .add(const FilterCustomersByStatusEvent('active')),
                          ),
                          const SizedBox(width: 8),
                          _CustomerFilterChip(
                            label: 'Inactive',
                            selected: state.statusFilter == 'inactive',
                            onTap: () => context
                                .read<CustomerBloc>()
                                .add(const FilterCustomersByStatusEvent('inactive')),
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

  Widget _buildCustomerCard(BuildContext context, CustomerEntity customer) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminCustomerDetails,
        arguments: customer,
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
                CustomerAvatar(customer: customer, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              customer.name,
                              style: TextStyles.titleMd.copyWith(
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: customer.statusLabel,
                            type: customer.isActive
                                ? BadgeType.success
                                : BadgeType.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${customer.totalSites} Sites • ${customer.totalEquipment} Equipment',
                        style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                      ),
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
                        AppRoutes.adminEditCustomer,
                        arguments: customer,
                      );
                    } else if (action == 'toggle_status') {
                      _handleToggleStatus(customer);
                    } else if (action == 'delete') {
                      _handleDelete(customer);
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
                            customer.isActive
                                ? Icons.pause_circle_outline
                                : Icons.check_circle_outline,
                            size: 18,
                            color: customer.isActive
                                ? AppColors.warning
                                : AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            customer.isActive
                                ? 'Mark Inactive'
                                : 'Mark Active',
                          ),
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
            if (customer.gstNumber.isNotEmpty || customer.pincode.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (customer.gstNumber.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Text(
                        'GSTIN: ${customer.gstNumber}',
                        style: TextStyles.monoSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (customer.pincode.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Text(
                        'PIN: ${customer.pincode}',
                        style: TextStyles.monoSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 16,
                  color: AppColors.outline,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${customer.contactPerson} • ${customer.phone}',
                    style: TextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (customer.email.isNotEmpty) ...[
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
                      customer.email,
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
          ],
        ),
      ),
    );
  }
}

class _CustomerFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CustomerFilterChip({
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
