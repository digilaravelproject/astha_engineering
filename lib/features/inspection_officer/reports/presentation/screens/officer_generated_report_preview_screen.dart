import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/pdf_launcher_helper.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';

class OfficerGeneratedReportPreviewScreen extends StatefulWidget {
  final InspectionEntity? inspection;

  const OfficerGeneratedReportPreviewScreen({super.key, this.inspection});

  @override
  State<OfficerGeneratedReportPreviewScreen> createState() =>
      _OfficerGeneratedReportPreviewScreenState();
}

class _OfficerGeneratedReportPreviewScreenState
    extends State<OfficerGeneratedReportPreviewScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _rawDetail;
  EquipmentTemplateEntity? _template;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final id = widget.inspection?.id;
      Map<String, dynamic>? detailMap;
      if (id != null && id.isNotEmpty) {
        final res = await sl<ApiClient>().get(
          ApiEndpoints.officerAssignedSiteDetails(id),
        );
        final body = res.body;
        if (body is Map<String, dynamic>) {
          detailMap = body['data'] is Map<String, dynamic>
              ? body['data'] as Map<String, dynamic>
              : body;
        }
      }

      final templates = await sl<GetEquipmentTemplatesUseCase>()();
      final auditTypeId = detailMap?['audit_type']?.toString() ??
          widget.inspection?.equipmentTypeId ??
          '';
      EquipmentTemplateEntity? matched;
      if (auditTypeId.isNotEmpty) {
        for (final t in templates) {
          if (t.id == auditTypeId) {
            matched = t;
            break;
          }
        }
      }

      if (mounted) {
        setState(() {
          _rawDetail = detailMap;
          _template = matched;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.inspection;
    final code = _rawDetail?['inspection_number']?.toString() ??
        item?.inspectionCode ??
        'AE-INSP';
    final title = _template?.name ?? item?.equipmentName ?? 'Inspection Details';
    final customer = item?.customerName ?? '';
    final site = item?.siteName ?? '';
    final date = item?.scheduledDate ?? '';
    final status = item?.status ?? 'Completed';
    final condition = _rawDetail?['condition_status']?.toString() ??
        item?.condition ??
        'Operational';
    final reportNumber = _rawDetail?['report_number']?.toString() ?? '';
    final observations = _rawDetail?['observations']?.toString() ?? '';
    final compliance = _rawDetail?['compliance_status']?.toString() ?? '';
    final reportUrl =
        _rawDetail?['report_url']?.toString() ?? item?.remarks ?? '';
    final qrCodeLink = _rawDetail?['qr_code_link']?.toString() ?? '';
    final hasPdf = reportUrl.startsWith('http');

    final inspData = _rawDetail?['inspection_data'] is Map<String, dynamic>
        ? _rawDetail!['inspection_data'] as Map<String, dynamic>
        : <String, dynamic>{};
    final identFields = inspData['identification_fields'] is Map<String, dynamic>
        ? inspData['identification_fields'] as Map<String, dynamic>
        : <String, dynamic>{};
    final checkpoints = inspData['checkpoints'] is Map<String, dynamic>
        ? inspData['checkpoints'] as Map<String, dynamic>
        : <String, dynamic>{};
    final result = inspData['result']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Inspection Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2, color: AppColors.primary),
            tooltip: 'QR Code',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (ctx) => SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.pageMargin),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(
                          'Verification QR • $code',
                          style: TextStyles.titleMd,
                        ),
                        const SizedBox(height: 16),
                        if (qrCodeLink.startsWith('http'))
                          Image.network(
                            qrCodeLink,
                            width: 200,
                            height: 200,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.qr_code_2,
                              size: 160,
                              color: AppColors.primary,
                            ),
                          )
                        else
                          const Icon(
                            Icons.qr_code_2,
                            size: 160,
                            color: AppColors.primary,
                          ),
                        const SizedBox(height: 12),
                        Text(code, style: TextStyles.monoSm),
                        const SizedBox(height: 20),
                        CustomButton(
                          text: 'Share QR Code',
                          icon: Icons.share_outlined,
                          onPressed: () {
                            Navigator.pop(ctx);
                            PdfLauncherHelper.sharePdfWithDetails(
                              context,
                              url: qrCodeLink,
                              fileName: '${code}_qr.png',
                              detailsText:
                                  'Verification QR for $code ($title)',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.primary),
            tooltip: 'Share',
            onPressed: () {
              final details = [
                'Inspection: $code',
                'Audit Type: $title',
                if (customer.isNotEmpty) 'Customer: $customer',
                if (site.isNotEmpty) 'Site: $site',
                if (reportNumber.isNotEmpty) 'Report No: $reportNumber',
                'Status: $status',
                if (result.isNotEmpty) 'Result: $result',
                if (date.isNotEmpty) 'Completed: $date',
              ].join('\n');
              PdfLauncherHelper.sharePdfWithDetails(
                context,
                url: reportUrl,
                fileName: '$code.pdf',
                detailsText: details,
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusDefault),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(code, style: TextStyles.monoSm),
                            StatusBadge(label: status, type: BadgeType.success),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(title, style: TextStyles.headlineSm),
                        if (customer.isNotEmpty || site.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            [customer, site]
                                .where((e) => e.isNotEmpty)
                                .join(' • '),
                            style: TextStyles.bodySm
                                .copyWith(color: AppColors.outline),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        if (reportNumber.isNotEmpty)
                          _detailRow('Report No', reportNumber, isMono: true),
                        _detailRow('Condition', condition),
                        if (compliance.isNotEmpty)
                          _detailRow('Compliance', compliance),
                        if (result.isNotEmpty) _detailRow('Result', result),
                        if (date.isNotEmpty)
                          _detailRow('Completed Date', date),
                        if (observations.isNotEmpty)
                          _detailRow('Observations', observations),
                      ],
                    ),
                  ),
                  if (identFields.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      'Identification Details',
                      identFields.entries.map((e) {
                        final label = _findIdentLabel(e.key);
                        return _detailRow(label, e.value.toString());
                      }).toList(),
                    ),
                  ],
                  if (checkpoints.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      'Checklist Results (${checkpoints.length})',
                      checkpoints.entries.map((e) {
                        final label = _findCheckpointLabel(e.key);
                        return _detailRow(label, e.value.toString());
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('View PDF'),
                    onPressed: hasPdf
                        ? () => PdfLauncherHelper.openPdf(
                              context,
                              reportUrl,
                              title: code,
                              fileName: '$code.pdf',
                            )
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('PDF not available yet'),
                              ),
                            );
                          },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Download',
                  icon: Icons.download,
                  onPressed: hasPdf
                      ? () => PdfLauncherHelper.downloadPdf(
                            context,
                            url: reportUrl,
                            fileName: '$code.pdf',
                          )
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('PDF not available yet'),
                            ),
                          );
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _findIdentLabel(String code) {
    if (_template != null) {
      for (final f in _template!.identificationFields) {
        if (f.code == code) return f.label;
      }
    }
    return code;
  }

  String _findCheckpointLabel(String code) {
    if (_template != null) {
      for (final c in _template!.checkpoints) {
        if (c.code == code) return '${c.code} ${c.title}';
      }
    }
    return code;
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyles.titleMd),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: isMono
                  ? TextStyles.monoSm
                  : TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
