import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerEquipmentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? equipment;

  const CustomerEquipmentDetailsScreen({super.key, this.equipment});

  @override
  State<CustomerEquipmentDetailsScreen> createState() =>
      _CustomerEquipmentDetailsScreenState();
}

class _CustomerEquipmentDetailsScreenState
    extends State<CustomerEquipmentDetailsScreen> {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _data = widget.equipment;
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final id = widget.equipment?['id']?.toString();
    if (id == null || id.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() {
      _isLoading = _data == null;
      _error = null;
    });

    try {
      final response = await sl<ApiClient>().get('/customer/equipment/$id');
      final body = response.body;
      if (response.isSuccess && body != null) {
        final parsed = (body is Map<String, dynamic> &&
                body.containsKey('success') &&
                body['data'] is Map<String, dynamic>)
            ? body['data'] as Map<String, dynamic>
            : (body is Map<String, dynamic> ? body : null);
        if (!mounted) return;
        setState(() {
          if (parsed != null) _data = parsed;
          _isLoading = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load equipment details');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_data == null) {
          _error = 'Unable to load equipment details. Please try again.';
        }
      });
    }
  }

  BadgeType _badgeTypeFor(String status) {
    final s = status.toLowerCase();
    if (s.contains('critical') || s.contains('non') || s.contains('out')) {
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

  String _formatInspectionSummary(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value is Map) {
      final rawDate = (value['completed_at'] ?? value['scheduled_at'] ?? '')
          .toString();
      final dt = DateTime.tryParse(rawDate)?.toLocal();
      final dateStr = dt != null
          ? '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}'
          : rawDate;
      final status = value['status']?.toString() ?? '';
      final statusStr = status.isNotEmpty ? _formatStatus(status) : '';
      if (dateStr.isNotEmpty && statusStr.isNotEmpty) {
        return '$dateStr ($statusStr)';
      }
      if (dateStr.isNotEmpty) return dateStr;
      final inspNo = value['inspection_number']?.toString() ?? '';
      return inspNo.isNotEmpty ? inspNo : fallback;
    }
    final str = value.toString();
    if (str.isEmpty) return fallback;
    final dt = DateTime.tryParse(str)?.toLocal();
    if (dt != null) {
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }
    return str;
  }

  @override
  Widget build(BuildContext context) {
    final item = _data ?? {};
    final name = item['name']?.toString() ?? 'Asset Specifications';
    final eqCode = item['equipment_code']?.toString() ?? '';
    final serial = item['serial_number']?.toString() ?? '';
    final subtitle = eqCode.isNotEmpty
        ? eqCode
        : (serial.isNotEmpty ? serial : null);
    final rawStatus = item['condition_status']?.toString() ?? 'operational';
    final manufacturer = item['manufacturer']?.toString() ?? 'Not specified';
    final model = item['model']?.toString() ?? 'Not specified';
    final ratedCapacity =
        item['rated_capacity']?.toString() ?? 'Not specified';
    final swlCapacity = item['swl_capacity']?.toString() ?? 'Not specified';
    final siteMap = item['site'] is Map<String, dynamic>
        ? item['site'] as Map<String, dynamic>
        : null;
    final siteName = siteMap?['site_name']?.toString() ?? 'Not specified';
    final lastInspection = _formatInspectionSummary(
      item['last_inspection'],
      'Not audited yet',
    );
    final nextInspection = _formatInspectionSummary(
      item['next_inspection_at'] ?? item['next_inspection'],
      'Not scheduled',
    );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Asset Specifications',
        subtitle: subtitle,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_error != null && _data == null)
              ? ErrorViewWidget(
                  message: _error!,
                  onRetry: _fetchDetails,
                )
              : RefreshIndicator(
                  onRefresh: _fetchDetails,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSizes.pageMargin),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusDefault),
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(name, style: TextStyles.titleLg),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    label: _formatStatus(rawStatus),
                                    type: _badgeTypeFor(rawStatus),
                                  ),
                                ],
                              ),
                              if (eqCode.isNotEmpty || serial.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  [
                                    if (eqCode.isNotEmpty) 'Code: $eqCode',
                                    if (serial.isNotEmpty) 'Serial: $serial',
                                  ].join(' • '),
                                  style: TextStyles.monoSm,
                                ),
                              ],
                              const SizedBox(height: 12),
                              const Divider(height: 1),
                              const SizedBox(height: 12),
                              _buildRow('Manufacturer', manufacturer),
                              _buildRow('Model', model),
                              _buildRow('Rated Capacity', ratedCapacity),
                              _buildRow('SWL Capacity', swlCapacity),
                              _buildRow('Site / Plant', siteName),
                              _buildRow('Last Audited', lastInspection),
                              _buildRow('Next Due Visit', nextInspection),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Audit Reports',
                                variant: ButtonVariant.secondary,
                                icon: Icons.picture_as_pdf,
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.customerReports,
                                  arguments: item['id']?.toString(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomButton(
                                text: 'Request Support',
                                icon: Icons.support_agent,
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.customerHelpSupport,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
