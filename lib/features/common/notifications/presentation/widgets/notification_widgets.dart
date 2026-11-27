import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/utils/id_formatter.dart';

import '../../domain/entities/notification_entity.dart';

class NotificationVisualStyle {
  final IconData icon;
  final Color iconColor;
  final Color containerColor;

  const NotificationVisualStyle({
    required this.icon,
    required this.iconColor,
    required this.containerColor,
  });

  factory NotificationVisualStyle.fromNotification(NotificationItemEntity item) {
    final normalizedType = item.type.trim().toLowerCase();
    final normalizedEntity = (item.entityType ?? '').trim().toLowerCase();

    if (normalizedType.contains('delete') ||
        normalizedType.contains('critical') ||
        normalizedType.contains('alert') ||
        normalizedType.contains('overdue')) {
      return NotificationVisualStyle(
        icon: normalizedType.contains('delete')
            ? Icons.delete_outline
            : Icons.warning_amber_rounded,
        iconColor: AppColors.error,
        containerColor: AppColors.errorContainer,
      );
    }

    if (normalizedType.contains('warning') ||
        normalizedType.contains('pending')) {
      return const NotificationVisualStyle(
        icon: Icons.error_outline,
        iconColor: AppColors.warning,
        containerColor: AppColors.warningContainer,
      );
    }

    if (normalizedType.contains('created') ||
        normalizedType.contains('added') ||
        normalizedType.contains('complet')) {
      return NotificationVisualStyle(
        icon: _entityIcon(normalizedEntity) ?? Icons.check_circle_outline,
        iconColor: AppColors.success,
        containerColor: AppColors.successContainer,
      );
    }

    if (normalizedType.contains('updated') ||
        normalizedType.contains('assign') ||
        normalizedType.contains('reschedul')) {
      return NotificationVisualStyle(
        icon: _entityIcon(normalizedEntity) ?? Icons.update,
        iconColor: AppColors.primary,
        containerColor: AppColors.primaryContainer,
      );
    }

    return NotificationVisualStyle(
      icon: _entityIcon(normalizedEntity) ?? Icons.notifications_active_outlined,
      iconColor: AppColors.secondary,
      containerColor: AppColors.secondaryContainer,
    );
  }

  static IconData? _entityIcon(String entityType) {
    switch (entityType) {
      case 'customer':
        return Icons.apartment_outlined;
      case 'site':
        return Icons.location_city_outlined;
      case 'staff':
      case 'officer':
        return Icons.badge_outlined;
      case 'equipment':
        return Icons.precision_manufacturing_outlined;
      case 'inspection':
        return Icons.assignment_turned_in_outlined;
      case 'report':
        return Icons.description_outlined;
      default:
        return null;
    }
  }
}

String formatNotificationEntityRef(NotificationItemEntity item) {
  final id = (item.entityId ?? '').trim();
  if (id.isEmpty) return 'Not specified';
  final type = (item.entityType ?? '').trim().toLowerCase();
  if (type == 'site') return IdFormatter.formatSiteId(id);
  if (type == 'customer') return IdFormatter.formatCustomerId(id);
  return '#$id';
}

String capitalizeWord(String? value) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return 'Not specified';
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}
