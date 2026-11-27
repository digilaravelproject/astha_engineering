import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';

Future<bool> showDeleteSiteConfirmDialog(
  BuildContext context,
  SiteEntity site,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Remove Site?'),
      content: Text(
        'Are you sure you want to delete ${site.name}? This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<bool> showToggleSiteStatusConfirmDialog(
  BuildContext context,
  SiteEntity site,
) async {
  final targetStatus = site.isActive ? 'Inactive' : 'Active';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Mark Site $targetStatus?'),
      content: Text(
        'Are you sure you want to change ${site.name}\'s status to $targetStatus?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor:
                site.isActive ? AppColors.warning : AppColors.success,
          ),
          child: Text('Mark $targetStatus'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
