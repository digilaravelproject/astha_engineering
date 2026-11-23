import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerReportListScreen extends StatelessWidget {
  final bool isEmbedded;

  const CustomerReportListScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded ? null : const CustomAppBar(title: 'Inspection Reports & Certificates'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isEmbedded) ...[
                Text('Audits & Certificates', style: TextStyles.headlineSm),
                const SizedBox(height: 12),
              ],
              _buildReportCard(
                context,
                code: 'RPT-2026-881',
                title: 'High-Pressure Steam Boiler Audit',
                date: '21 Nov 2026',
                size: '2.4 MB',
              ),
              const SizedBox(height: 12),
              _buildReportCard(
                context,
                code: 'RPT-2026-740',
                title: 'Rotary Compressor Safety Certificate',
                date: '24 Aug 2026',
                size: '1.9 MB',
              ),
              const SizedBox(height: 12),
              _buildReportCard(
                context,
                code: 'RPT-2026-620',
                title: 'Annual Plant B Mechanical Assessment',
                date: '15 May 2026',
                size: '3.8 MB',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context, {
    required String code,
    required String title,
    required String date,
    required String size,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.customerPdfPreview),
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
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: const Icon(Icons.picture_as_pdf, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(code, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(title, style: TextStyles.titleMd),
                  const SizedBox(height: 2),
                  Text('$date • $size', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                ],
              ),
            ),
            const Icon(Icons.download_outlined, color: AppColors.secondary, size: 22),
          ],
        ),
      ),
    );
  }
}
