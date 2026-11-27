import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/text_styles.dart';

class CustomDropdownField<T> extends StatelessWidget {
  final String label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final IconData? prefixIcon;
  final bool enabled;
  final bool isRequired;
  final String? helperText;
  final double menuMaxHeight;

  const CustomDropdownField({
    super.key,
    required this.label,
    this.hint,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.enabled = true,
    this.isRequired = false,
    this.helperText,
    this.menuMaxHeight = 280,
  });

  @override
  Widget build(BuildContext context) {
    final showRequired = isRequired || validator != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          RichText(
            text: TextSpan(
              text: label,
              style: TextStyles.labelMd.copyWith(color: AppColors.onSurface),
              children: [
                if (showRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          menuMaxHeight: menuMaxHeight,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 22,
            color: AppColors.outline,
          ),
          style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          isExpanded: true,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyles.bodyMd.copyWith(color: AppColors.outlineVariant),
            helperText: helperText,
            helperStyle: TextStyles.bodySm.copyWith(color: AppColors.outline),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: AppColors.outline)
                : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }
}
