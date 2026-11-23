import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';

class EquipmentInspectionHistoryScreen extends StatelessWidget {
  final EquipmentEntity? equipment;

  const EquipmentInspectionHistoryScreen({super.key, this.equipment});

  @override
  Widget build(BuildContext context) {
    final eqName = equipment?.name ?? 'Rotary Screw Compressor (AE-EQ-1042)';

    return Scaffold(
      appBar: CustomAppBar(title: 'Inspection History', subtitle: eqName),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Historical Inspection Audits', style: TextStyles.titleLg),
            const SizedBox(height: 12),
            _buildHistoryCard(
              context,
              code: 'AE-INSP-881',
              date: '21 Nov 2026',
              officer: 'Priya Deshpande',
              status: 'Completed',
              remarks: 'Calibrated safety relief valves and changed oil filters.',
            ),
            const SizedBox(height: 12),
            _buildHistoryCard(
              context,
              code: 'AE-INSP-740',
              date: '24 Aug 2026',
              officer: 'Rajesh Nair',
              status: 'Completed',
              remarks: 'Quarterly routine audit passed with zero defects.',
            ),
            const SizedBox(height: 12),
            _buildHistoryCard(
              context,
              code: 'AE-INSP-622',
              date: '15 May 2026',
              officer: 'Amit Verma',
              status: 'Completed',
              remarks: 'Motor bearing lubrication replaced. Noise level optimal.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context, {
    required String code,
    required String date,
    required String officer,
    required String status,
    required String remarks,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.adminInspectionDetails),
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
                Text(code, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                const StatusBadge(label: 'Completed', type: BadgeType.success),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Date: $date • Officer: $officer',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 6),
            Text(remarks, style: TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
