import 'dart:async';

import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/empty_state_widget.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/pagination_footer.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerEquipmentListScreen extends StatefulWidget {
  final bool isEmbedded;
  final int? initialSiteId;
  final String? initialCondition;
  final String? title;

  const CustomerEquipmentListScreen({
    super.key,
    this.isEmbedded = false,
    this.initialSiteId,
    this.initialCondition,
    this.title,
  });

  @override
  State<CustomerEquipmentListScreen> createState() =>
      _CustomerEquipmentListScreenState();
}

class _CustomerEquipmentListScreenState
    extends State<CustomerEquipmentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  final List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  int _currentPage = 1;
  int _lastPage = 1;
  int _totalCount = 0;
  static const int _perPage = 15;

  String _selectedCondition = '';
  int? _selectedSiteId;

  static const List<Map<String, String>> _conditionFilters = [
    {'label': 'All', 'value': ''},
    {'label': 'Operational', 'value': 'operational'},
    {'label': 'Maintenance', 'value': 'maintenance'},
    {'label': 'Critical', 'value': 'critical'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedSiteId = widget.initialSiteId;
    _selectedCondition = widget.initialCondition ?? '';
    _scrollController.addListener(_onScroll);
    _fetchEquipment(reset: true);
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
    if (pos.maxScrollExtent > 0 &&
        pos.pixels >= pos.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        !_isLoading &&
        _currentPage < _lastPage) {
      _fetchEquipment(reset: false);
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _fetchEquipment(reset: true);
    });
  }

  Future<void> _fetchEquipment({required bool reset}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _error = null;
        _currentPage = 1;
      });
    } else {
      if (_isLoadingMore || _currentPage >= _lastPage) return;
      setState(() => _isLoadingMore = true);
    }

    final nextPage = reset ? 1 : _currentPage + 1;

    try {
      final queryParams = <String, dynamic>{
        'per_page': _perPage,
        'page': nextPage,
      };
      final q = _searchController.text.trim();
      if (q.isNotEmpty) queryParams['q'] = q;
      if (_selectedCondition.isNotEmpty) {
        queryParams['condition_status'] = _selectedCondition;
      }
      if (_selectedSiteId != null) {
        queryParams['site_id'] = _selectedSiteId;
      }

      final response = await sl<ApiClient>().get(
        '/customer/equipment',
        queryParameters: queryParams,
      );

      final body = response.body;
      if (response.isSuccess && body != null) {
        final dataObj = (body is Map<String, dynamic> &&
                body.containsKey('success') &&
                body['data'] != null)
            ? body['data']
            : body;
        List<dynamic> rawList = [];
        int currentPage = nextPage;
        int lastPage = nextPage;
        int totalCount = _totalCount;

        if (dataObj is Map<String, dynamic>) {
          rawList = (dataObj['data'] as List?) ?? [];
          currentPage = (dataObj['current_page'] as num?)?.toInt() ?? nextPage;
          lastPage = (dataObj['last_page'] as num?)?.toInt() ?? nextPage;
          totalCount = (dataObj['total'] as num?)?.toInt() ?? rawList.length;
        } else if (dataObj is List) {
          rawList = dataObj;
          totalCount = rawList.length;
        }

        final parsed = rawList.whereType<Map<String, dynamic>>().toList();

        if (!mounted) return;
        setState(() {
          if (reset) {
            _items
              ..clear()
              ..addAll(parsed);
          } else {
            _items.addAll(parsed);
          }
          _currentPage = currentPage;
          _lastPage = lastPage;
          _totalCount = totalCount;
          _isLoading = false;
          _isLoadingMore = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load equipment');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (reset) {
          _error = 'Unable to load equipment. Please try again.';
        }
      });
    }
  }

  BadgeType _badgeTypeFor(String status) {
    final s = status.toLowerCase();
    if (s.contains('non') || s.contains('critical') || s.contains('out')) {
      return BadgeType.error;
    }
    if (s.contains('maint') || s.contains('warn')) {
      return BadgeType.warning;
    }
    return BadgeType.success;
  }

  String _formatStatus(String raw) {
    if (raw.isEmpty) return 'Operational';
    return raw
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: widget.isEmbedded
          ? null
          : CustomAppBar(title: widget.title ?? 'My Equipment Inventory'),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pageMargin,
                AppSizes.pageMargin,
                AppSizes.pageMargin,
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.isEmbedded) ...[
                    Text(
                      'Registered Industrial Assets',
                      style: TextStyles.headlineSm,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search equipment, code, serial...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _fetchEquipment(reset: true);
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        borderSide:
                            const BorderSide(color: AppColors.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        borderSide:
                            const BorderSide(color: AppColors.outlineVariant),
                      ),
                    ),
                  ),
                  if (widget.initialCondition == null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _conditionFilters.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final filter = _conditionFilters[index];
                          final isSelected =
                              _selectedCondition == filter['value'];
                          return ChoiceChip(
                            label: Text(filter['label']!),
                            selected: isSelected,
                            onSelected: (_) {
                              if (_selectedCondition != filter['value']) {
                                setState(() {
                                  _selectedCondition = filter['value']!;
                                });
                                _fetchEquipment(reset: true);
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _items.isEmpty) {
      return ErrorViewWidget(
        message: _error!,
        onRetry: () => _fetchEquipment(reset: true),
      );
    }

    if (_items.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.precision_manufacturing_outlined,
        title: 'No Equipment Found',
        description: _searchController.text.trim().isNotEmpty ||
                _selectedCondition.isNotEmpty
            ? 'Try adjusting your search or filter.'
            : 'No registered industrial assets available.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchEquipment(reset: true),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        itemCount: _items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == _items.length) {
            return PaginationFooter(
              currentPage: _currentPage,
              lastPage: _lastPage,
              loadedCount: _items.length,
              totalCount: _totalCount,
              isLoadingMore: _isLoadingMore,
              hasMore: _currentPage < _lastPage,
              onLoadMore: () => _fetchEquipment(reset: false),
            );
          }

          final item = _items[index];
          final name = item['name']?.toString() ?? 'Equipment';
          final code = item['serial_number']?.toString() ??
              item['equipment_code']?.toString() ??
              '';
          final siteMap = item['site'] is Map<String, dynamic>
              ? item['site'] as Map<String, dynamic>
              : null;
          final siteName = siteMap?['site_name']?.toString() ?? '';
          final rawStatus =
              item['condition_status']?.toString() ?? 'operational';

          return _buildEquipmentItem(
            context,
            item: item,
            name: name,
            code: code,
            site: siteName,
            status: _formatStatus(rawStatus),
            badgeType: _badgeTypeFor(rawStatus),
          );
        },
      ),
    );
  }

  Widget _buildEquipmentItem(
    BuildContext context, {
    required Map<String, dynamic> item,
    required String name,
    required String code,
    required String site,
    required String status,
    required BadgeType badgeType,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.customerEquipmentDetails,
        arguments: item,
      ),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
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
                Expanded(child: Text(name, style: TextStyles.titleMd)),
                const SizedBox(width: 8),
                StatusBadge(label: status, type: badgeType),
              ],
            ),
            if (code.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(code, style: TextStyles.monoSm),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    site,
                    style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.outline),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
