import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/reports/domain/entities/report_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class InspectionReportsListScreen extends StatelessWidget {
  const InspectionReportsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: const CustomAppBar(title: 'Inspection Reports'),
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final reports = state is AdminLoadedState ? state.reports : <ReportEntity>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: reports.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = reports[index];
                      return InkWell(
                        onTap: () => Navigator.pushNamed(context, AppRoutes.adminReportDetails, arguments: item),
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
                                    Text(item.reportCode, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 2),
                                    Text(item.equipmentName, style: TextStyles.titleMd),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.generatedDate} • ${item.fileSize}',
                                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.download_outlined, color: AppColors.secondary, size: 22),
                            ],
                          ),
                        ),
                      );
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
}
