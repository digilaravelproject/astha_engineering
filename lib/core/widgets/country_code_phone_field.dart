import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_sizes.dart';
import '../theme/text_styles.dart';

/// Reusable phone input paired with a searchable all-countries code picker
/// powered by `country_code_picker` (defaults to India +91).
class CountryCodePhoneField extends StatefulWidget {
  final String label;
  final String? hint;
  final String? initialValue;
  final TextEditingController? controller;
  final String initialCountryCode;
  final ValueChanged<String>? onCountryChanged;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;
  final bool? isRequired;
  final IconData? prefixIcon;
  final bool? showCountryCode;

  const CountryCodePhoneField({
    super.key,
    required this.label,
    this.hint,
    this.initialValue,
    this.controller,
    this.initialCountryCode = '+91',
    this.onCountryChanged,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.isRequired,
    this.prefixIcon,
    this.showCountryCode,
  });

  /// Formats a phone number with its selected dial code when [AppConstants.showCountryCode]
  /// is `true` (`+917458086472`, no spaces), or returns the plain phone number when `false`.
  static String formatWithCode(
    String dialCode,
    String rawPhone, {
    bool? useCountryCode,
  }) {
    final enabled = useCountryCode ?? AppConstants.showCountryCode;
    final cleanPhone = rawPhone.replaceAll(RegExp(r'\s+'), '');
    if (cleanPhone.isEmpty) return '';
    if (!enabled) return cleanPhone;

    final cleanCode = dialCode.replaceAll(RegExp(r'\s+'), '');
    if (cleanPhone.startsWith('+')) return cleanPhone;
    return '$cleanCode$cleanPhone';
  }

  @override
  State<CountryCodePhoneField> createState() => _CountryCodePhoneFieldState();
}

class _CountryCodePhoneFieldState extends State<CountryCodePhoneField> {
  late String _selectedDialCode;
  String? _initialLocalNumber;

  @override
  void initState() {
    super.initState();
    _selectedDialCode = widget.initialCountryCode;
    _extractDialCodeIfPresent();
  }

  bool get _showPicker => widget.showCountryCode ?? AppConstants.showCountryCode;

  void _extractDialCodeIfPresent() {
    if (!_showPicker) {
      _initialLocalNumber = widget.initialValue;
      return;
    }
    final rawText = widget.controller != null
        ? widget.controller!.text
        : (widget.initialValue ?? '');
    final trimmed = rawText.trim();
    if (!trimmed.startsWith('+')) {
      _initialLocalNumber = widget.initialValue;
      return;
    }

    // Match longest dial code from the package's global country list so +971 matches before +1 etc.
    final sorted = [...codes]..sort(
        (a, b) => (b['dial_code'] ?? '').length.compareTo(
              (a['dial_code'] ?? '').length,
            ),
      );

    for (final country in sorted) {
      final dialCode = country['dial_code'] ?? '';
      if (dialCode.isNotEmpty && trimmed.startsWith(dialCode)) {
        _selectedDialCode = dialCode;
        final stripped = trimmed.substring(dialCode.length).trimLeft();
        if (widget.controller != null) {
          widget.controller!.text = stripped;
        } else {
          _initialLocalNumber = stripped;
        }
        return;
      }
    }
    _initialLocalNumber = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    final showRequired = widget.isRequired ?? (widget.validator != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          RichText(
            text: TextSpan(
              text: widget.label,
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
        if (_showPicker)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: widget.enabled
                      ? AppColors.surface
                      : AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(color: AppColors.outlineVariant, width: 1.0),
                ),
                child: CountryCodePicker(
                  enabled: widget.enabled,
                  initialSelection: _selectedDialCode,
                  favorite: const ['+91', 'IN'],
                  showCountryOnly: false,
                  showOnlyCountryWhenClosed: false,
                  showDropDownButton: true,
                  alignLeft: false,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  flagWidth: 22,
                  textStyle: TextStyles.bodyMd.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  dialogTextStyle: TextStyles.bodyMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                  searchDecoration: const InputDecoration(
                    hintText: 'Search country or code...',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                  onChanged: (country) {
                    final dialCode = country.dialCode ?? '+91';
                    setState(() => _selectedDialCode = dialCode);
                    widget.onCountryChanged?.call(dialCode);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _buildPhoneInput()),
            ],
          )
        else
          _buildPhoneInput(),
      ],
    );
  }

  Widget _buildPhoneInput() {
    final resolvedIcon = widget.prefixIcon ?? (!_showPicker ? Icons.phone_outlined : null);
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.controller == null ? _initialLocalNumber : null,
      keyboardType: TextInputType.phone,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
      validator: widget.validator,
      onChanged: widget.onChanged,
      enabled: widget.enabled,
      style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
      decoration: InputDecoration(
        hintText: widget.hint ?? 'Enter mobile number',
        prefixIcon: resolvedIcon != null
            ? Icon(
                resolvedIcon,
                size: 20,
                color: AppColors.outline,
              )
            : null,
      ),
    );
  }
}
