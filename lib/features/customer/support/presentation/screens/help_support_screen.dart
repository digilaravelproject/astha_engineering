import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchSupport();
  }

  Future<void> _fetchSupport() async {
    setState(() {
      _isLoading = _data == null;
      _error = null;
    });

    try {
      final response = await sl<ApiClient>().get('/support');
      final body = response.body;
      if (response.isSuccess && body != null) {
        final parsed = (body is Map<String, dynamic> &&
                body.containsKey('success') &&
                body['data'] is Map<String, dynamic>)
            ? body['data'] as Map<String, dynamic>
            : (body is Map<String, dynamic> ? body : null);
        if (!mounted) return;
        setState(() {
          _data = parsed;
          _isLoading = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load support details');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_data == null) {
          _error = 'Unable to load support details. Please try again.';
        }
      });
    }
  }

  Future<void> _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _data ?? {};
    final title = item['title']?.toString() ?? 'Aastha Safe Link Engineering Support';
    final description = item['description']?.toString() ??
        'Contact our support team for inspection, equipment, report, or account assistance.';
    final phone = item['phone_number']?.toString() ?? '';
    final whatsapp = item['whatsapp_number']?.toString() ?? '';
    final email = item['email']?.toString() ?? '';
    final address = item['address']?.toString() ?? '';
    final workingHours = item['working_hours']?.toString() ?? '';

    final rows = <Widget>[];
    if (phone.isNotEmpty) {
      rows.add(_buildRow(
        Icons.phone,
        phone,
        'Support Phone Line',
        onTap: () => _launch('tel:$phone'),
      ));
    }
    if (whatsapp.isNotEmpty) {
      final digits = whatsapp.replaceAll(RegExp(r'\D'), '');
      final waNumber = digits.length == 10 ? '91$digits' : digits;
      rows.add(_buildRow(
        Icons.chat_outlined,
        whatsapp,
        'WhatsApp Support',
        onTap: () => _launch('https://wa.me/$waNumber'),
      ));
    }
    if (email.isNotEmpty) {
      rows.add(_buildRow(
        Icons.email,
        email,
        'Email Support',
        onTap: () => _launch('mailto:$email'),
      ));
    }
    if (address.isNotEmpty) {
      rows.add(_buildRow(
        Icons.location_on,
        address,
        'Corporate Office',
        onTap: () => _launch(
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
        ),
      ));
    }
    if (workingHours.isNotEmpty) {
      rows.add(_buildRow(Icons.access_time, workingHours, 'Working Hours'));
    }

    return Scaffold(
      appBar: const CustomAppBar(title: 'Help & Support'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_error != null && _data == null)
              ? ErrorViewWidget(
                  message: _error!,
                  onRetry: _fetchSupport,
                )
              : RefreshIndicator(
                  onRefresh: _fetchSupport,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSizes.pageMargin),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyles.headlineSm),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: TextStyles.bodySm
                              .copyWith(color: AppColors.outline),
                        ),
                        const SizedBox(height: 20),
                        if (rows.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusDefault),
                              border:
                                  Border.all(color: AppColors.outlineVariant),
                            ),
                            child: Column(
                              children: [
                                for (int i = 0; i < rows.length; i++) ...[
                                  if (i > 0) const Divider(height: 24),
                                  rows[i],
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildRow(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyles.titleMd),
                  Text(
                    subtitle,
                    style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.open_in_new, size: 16, color: AppColors.outline),
          ],
        ),
      ),
    );
  }
}
