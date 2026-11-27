import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';

class OfficerAvatar extends StatelessWidget {
  final OfficerEntity? officer;
  final File? localImage;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const OfficerAvatar({
    super.key,
    this.officer,
    this.localImage,
    this.radius = 24,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.secondaryContainer;
    final fg = foregroundColor ?? AppColors.primary;
    final initials = officer?.initials ?? 'OF';
    final imageUrl = officer?.avatarUrl;

    if (localImage != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        backgroundImage: FileImage(localImage!),
      );
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        child: ClipOval(
          child: Image.network(
            imageUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _InitialsText(
              initials: initials,
              radius: radius,
              color: fg,
            ),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: _InitialsText(
        initials: initials,
        radius: radius,
        color: fg,
      ),
    );
  }
}

class _InitialsText extends StatelessWidget {
  final String initials;
  final double radius;
  final Color color;

  const _InitialsText({
    required this.initials,
    required this.radius,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      initials,
      style: TextStyle(
        fontSize: radius * 0.62,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }
}

Future<File?> pickOfficerImageSheet(
  BuildContext context, {
  bool canRemove = false,
  VoidCallback? onRemove,
}) async {
  final picker = ImagePicker();
  final source = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLg)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Text('Profile Photo', style: TextStyles.titleMd),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
            title: const Text('Choose from Gallery'),
            onTap: () => Navigator.pop(ctx, 'gallery'),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
            title: const Text('Take a Photo'),
            onTap: () => Navigator.pop(ctx, 'camera'),
          ),
          if (canRemove && onRemove != null)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text('Remove Selected Photo', style: TextStyle(color: AppColors.error)),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  if (source == null) return null;
  if (source == 'remove') {
    onRemove?.call();
    return null;
  }

  try {
    final picked = await picker.pickImage(
      source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (picked == null) return null;
    return File(picked.path);
  } on MissingPluginException {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please stop and rebuild the app to enable image picker.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
    return null;
  } on PlatformException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Unable to access gallery or camera.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    return null;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to select photo: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    return null;
  }
}

Future<bool> showDeleteOfficerConfirmDialog(
  BuildContext context,
  OfficerEntity officer,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Remove Officer?'),
      content: Text(
        'Are you sure you want to delete ${officer.name} (${officer.officerCode})? This action cannot be undone.',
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

Future<bool> showToggleOfficerStatusConfirmDialog(
  BuildContext context,
  OfficerEntity officer,
) async {
  final targetStatus = officer.isActive ? 'Inactive' : 'Active';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Mark Officer $targetStatus?'),
      content: Text(
        'Are you sure you want to change ${officer.name}\'s status to $targetStatus?',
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
                officer.isActive ? AppColors.warning : AppColors.success,
          ),
          child: Text('Mark $targetStatus'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
