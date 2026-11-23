import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';

class CustomerDetailsScreen extends StatelessWidget {
  final CustomerEntity? customer;

  const CustomerDetailsScreen({super.key, this.customer});

  @override
  Widget build(BuildContext context) {
    final c = customer ??
        const CustomerEntity(
          id: 'CUST-001',
          name: 'Tata Steel Systems',
          contactPerson: 'Suresh Kulkarni',
          email: 'suresh.kulkarni@tatasteel.com',
          phone: '+91 98201 44120',
          gstNumber: '27AABCU9603R1ZM',
          address: 'Plot 4, Industrial Growth Center, Jamshedpur, Jharkhand',
          totalSites: 6,
          totalEquipment: 42,
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Customer Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminEditCustomer, arguments: c),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company Header Banner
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
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: const Icon(Icons.apartment, size: 28, color: AppColors.secondary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: TextStyles.titleLg),
                            Text('ID: ${c.id}', style: TextStyles.monoSm),
                          ],
                        ),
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
                      Container(width: 1, height: 40, color: AppColors.outlineVariant),
                      Expanded(
                        child: _buildMetricTile('EQUIPMENT', '${c.totalEquipment}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Legal & Contact Information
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
                  _buildDetailRow('GST Number', c.gstNumber, isMono: true),
                  _buildDetailRow('Registered Address', c.address),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'View Sites',
                    variant: ButtonVariant.secondary,
                    icon: Icons.location_city,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminSites),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Assign Visit',
                    icon: Icons.assignment_add,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAssignInspection),
                  ),
                ),
              ],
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
        Text(value, style: TextStyles.headlineMd.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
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
              style: isMono ? TextStyles.monoSm : TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
