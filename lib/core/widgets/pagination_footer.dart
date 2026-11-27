import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/text_styles.dart';

/// Standardized pagination footer supporting auto-scroll spinners, manual load-more
/// (important on large tablets where one page fits cleanly without scrolling),
/// and an end-of-list indicator.
class PaginationFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasMore;
  final int loadedCount;
  final int totalCount;
  final int currentPage;
  final int lastPage;
  final VoidCallback onLoadMore;

  const PaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.loadedCount,
    required this.totalCount,
    required this.currentPage,
    required this.lastPage,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(
              'Loading more...',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ],
        ),
      );
    }

    if (hasMore) {
      final countInfo = totalCount > 0 ? ' ($loadedCount/$totalCount)' : '';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: OutlinedButton.icon(
            onPressed: onLoadMore,
            icon: const Icon(Icons.expand_more, size: 18),
            label: Text('Load More$countInfo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
          ),
        ),
      );
    }

    if (loadedCount == 0) {
      return const SizedBox.shrink();
    }

    final displayTotal = totalCount > 0 ? totalCount : loadedCount;
    final pageText = lastPage > 1 ? ' • Page $currentPage/$lastPage' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          'Showing $loadedCount of $displayTotal$pageText',
          style: TextStyles.bodySm.copyWith(color: AppColors.outline),
        ),
      ),
    );
  }
}
