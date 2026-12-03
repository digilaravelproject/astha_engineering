import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OverallConditionScreen extends StatefulWidget {
  final EquipmentTemplateEntity? template;
  final String? inspectionId;
  final Map<String, dynamic>? step1Data;

  const OverallConditionScreen({
    super.key,
    this.template,
    this.inspectionId,
    this.step1Data,
  });

  @override
  State<OverallConditionScreen> createState() => _OverallConditionScreenState();
}

class _OverallConditionScreenState extends State<OverallConditionScreen> {
  final GetEquipmentTemplatesUseCase _getTemplatesUseCase = sl<GetEquipmentTemplatesUseCase>();
  List<ResultOptionEntity> _resultOptions = EquipmentTemplateEntity.defaultResults;
  String _selectedResult = 'Fit for use';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    if (widget.template != null && widget.template!.resultOptions.isNotEmpty) {
      if (mounted) {
        setState(() {
          _resultOptions = widget.template!.resultOptions;
          _selectedResult = _resultOptions.first.label;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final templates = await _getTemplatesUseCase();
      if (templates.isNotEmpty && templates.first.resultOptions.isNotEmpty) {
        if (mounted) {
          setState(() {
            _resultOptions = templates.first.resultOptions;
            _selectedResult = _resultOptions.first.label;
            _isLoading = false;
          });
        }
        return;
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _resultOptions = EquipmentTemplateEntity.defaultResults;
        _selectedResult = _resultOptions.first.label;
        _isLoading = false;
      });
    }
  }

  Color _resolveOptionColor(String id) {
    switch (id.toUpperCase()) {
      case 'NEED_REPAIRS':
        return AppColors.warning;
      case 'UNFIT_FOR_USE':
        return AppColors.error;
      case 'FIT_FOR_USE':
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final docCode = widget.template?.documentCode ?? 'ASLE-STATUTORY';

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Overall Condition Rating',
        subtitle: '$docCode • Step 2 of 3',
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.gutterLg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.fact_check_outlined, size: 22, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'RESULT (From Audit Sheet)',
                            style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                          ),
                          child: Text(
                            'Statutory Check',
                            style: TextStyles.labelSm.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select the final statutory result as printed on the official inspection sheet:',
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: _resultOptions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final opt = _resultOptions[index];
                      final color = _resolveOptionColor(opt.id);
                      final isSelected = _selectedResult == opt.label;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedResult = opt.label),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                          decoration: BoxDecoration(
                            color: isSelected ? color.withValues(alpha: 0.08) : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                            border: Border.all(
                              color: isSelected ? color : AppColors.outlineVariant,
                              width: isSelected ? 2.0 : 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: isSelected ? 0.05 : 0.02),
                                blurRadius: isSelected ? 8 : 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                color: isSelected ? color : AppColors.outline,
                                size: 22,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  opt.label,
                                  style: TextStyles.titleMd.copyWith(
                                    color: isSelected ? color : AppColors.onSurface,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_circle, size: 20, color: color),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Proceed to Digital Signatures (Step 3 of 3)',
                icon: Icons.draw_outlined,
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.officerDigitalSignature,
                    arguments: {
                      'template': widget.template,
                      'inspectionId': widget.inspectionId ?? '',
                      'step1Data': widget.step1Data ?? <String, dynamic>{},
                      'result': _selectedResult,
                    },
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
