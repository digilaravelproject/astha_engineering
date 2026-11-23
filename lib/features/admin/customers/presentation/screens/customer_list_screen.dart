import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';

class CustomerListScreen extends StatelessWidget {
  final bool isEmbedded;

  const CustomerListScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded
          ? null
          : CustomAppBar(
              title: 'Customers',
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_add_outlined, color: AppColors.primary),
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddCustomer),
                ),
              ],
            ),
      floatingActionButton: isEmbedded
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddCustomer),
              child: const Icon(Icons.add, color: AppColors.onPrimary),
            )
          : null,
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final customers = state is AdminLoadedState ? state.customers : <CustomerEntity>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isEmbedded) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Customer Directory', style: TextStyles.headlineSm),
                        Text('${customers.length} Accounts', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search customer name, GST or city...',
                        hintStyle: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                        prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.outline),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: customers.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return _buildCustomerCard(context, customer);
                    },
                  ),
                ],
              ),
            );
          },
        ),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    customer.name,
                    style: TextStyles.titleLg.copyWith(color: AppColors.onSurface),
                  ),
                ),
                const Icon(Icons.chevron_right, size: 20, color: AppColors.outline),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${customer.totalSites} Sites • ${customer.totalEquipment} Equipment',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Text(
                'GSTIN: ${customer.gstNumber}',
                style: TextStyles.monoSm.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppColors.outline),
                const SizedBox(width: 6),
                Text(
                  '${customer.contactPerson} • ${customer.phone}',
                  style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
