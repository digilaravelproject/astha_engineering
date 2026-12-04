import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/pdf_launcher_helper.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/empty_state_widget.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/pagination_footer.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OfficerInspectionHistoryScreen extends StatefulWidget {
  final bool isEmbedded;
  final String? equipmentId;

  const OfficerInspectionHistoryScreen({
    super.key,
    this.isEmbedded = false,
    this.equipmentId,
  });

  @override
  State<OfficerInspectionHistoryScreen> createState() =>
      _OfficerInspectionHistoryScreenState();
}

class _OfficerInspectionHistoryScreenState
    extends State<OfficerInspectionHistoryScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context
        .read<AssignedInspectionsBloc>()
        .add(LoadOfficerHistoryEvent(equipmentId: widget.equipmentId));
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 200) {
      context
          .read<AssignedInspectionsBloc>()
          .add(const LoadMoreOfficerHistoryEvent());
    }
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<AssignedInspectionsBloc>().add(
          LoadOfficerHistoryEvent(
            refresh: true,
            equipmentId: widget.equipmentId,
            completer: completer,
          ),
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
          : const CustomAppBar(title: 'My Audit History'),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isEmbedded)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.pageMargin,
                  AppSizes.pageMargin,
                  AppSizes.pageMargin,
                  8,
                ),
                child: Text(
                  'Completed Field Inspections',
                  style: TextStyles.headlineSm,
                ),
              ),
            Expanded(
              child: BlocBuilder<AssignedInspectionsBloc,
                  AssignedInspectionsState>(
                builder: (context, state) {
                  if (state.historyStatus ==
                          AssignedInspectionsViewStatus.loading &&
                      state.historyItems.isEmpty) {
                    return const SkeletonListLoader();
                  }

                  if (state.historyStatus ==
                          AssignedInspectionsViewStatus.error &&
                      state.historyItems.isEmpty) {
                    return ErrorViewWidget(
                      message: state.historyError ??
                          'Failed to load inspection history',
                      onRetry: () => context
                          .read<AssignedInspectionsBloc>()
                          .add(LoadOfficerHistoryEvent(
                            equipmentId: widget.equipmentId,
                          )),
                    );
                  }

                  if (state.historyItems.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSizes.pageMargin),
                        child: EmptyStateWidget(
                          icon: Icons.history_outlined,
                          title: 'No Completed Inspections',
                          description:
                              'Completed field inspections will appear here.',
                          buttonText: 'Refresh',
                          onButtonPressed: _onRefresh,
                        ),
                      ),
                    );
                  }

                  final isLoadingMore = state.historyStatus ==
                      AssignedInspectionsViewStatus.loadingMore;

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSizes.pageMargin),
                      itemCount: state.historyItems.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= state.historyItems.length) {
                          return PaginationFooter(
                            isLoadingMore: isLoadingMore,
                            hasMore: state.hasMoreHistory,
                            loadedCount: state.historyItems.length,
                            totalCount: state.historyTotal,
                            currentPage: state.historyPage,
                            lastPage: state.historyLastPage,
                            onLoadMore: () => context
                                .read<AssignedInspectionsBloc>()
                                .add(const LoadMoreOfficerHistoryEvent()),
                          );
                        }
                        return _buildHistoryItem(
                          context,
                          state.historyItems[index],
                        );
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

  Widget _buildHistoryItem(BuildContext context, InspectionEntity item) {
    final reportUrl = item.remarks ?? '';
    final hasPdf = reportUrl.startsWith('http');

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.officerGeneratedReport,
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
                Text(item.inspectionCode, style: TextStyles.monoSm),
                StatusBadge(label: item.status, type: BadgeType.success),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.equipmentName, style: TextStyles.titleMd),
            const SizedBox(height: 2),
            Text(
              '${item.customerName} • ${item.siteName}',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Completed: ${item.scheduledDate}',
                  style: TextStyles.labelSm
                      .copyWith(color: AppColors.onSurfaceVariant),
                ),
                if (hasPdf)
                  IconButton(
                    icon: const Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Open PDF',
                    onPressed: () => PdfLauncherHelper.openPdf(
                      context,
                      reportUrl,
                      title: item.inspectionCode,
                      fileName: '${item.inspectionCode}.pdf',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
