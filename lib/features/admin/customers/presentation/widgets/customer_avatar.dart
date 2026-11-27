import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';

class CustomerAvatar extends StatelessWidget {
  final CustomerEntity? customer;
  final double size;

  const CustomerAvatar({
    super.key,
    this.customer,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final url = customer?.logoUrl;
    if (url != null && url.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.secondaryContainer,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackBox(),
        ),
      );
    }

    return _fallbackBox();
  }

  Widget _fallbackBox() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.apartment,
        size: size * 0.56,
        color: AppColors.secondary,
      ),
    );
  }
}

Future<bool> showDeleteCustomerConfirmDialog(
  BuildContext context,
  CustomerEntity customer,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Remove Customer?'),
      content: Text(
        'Are you sure you want to delete ${customer.name}? This action cannot be undone.',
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

Future<bool> showToggleCustomerStatusConfirmDialog(
  BuildContext context,
  CustomerEntity customer,
) async {
  final targetStatus = customer.isActive ? 'Inactive' : 'Active';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Mark Customer $targetStatus?'),
      content: Text(
        'Are you sure you want to change ${customer.name}\'s status to $targetStatus?',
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
                customer.isActive ? AppColors.warning : AppColors.success,
          ),
          child: Text('Mark $targetStatus'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
