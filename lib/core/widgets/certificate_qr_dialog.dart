import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/text_styles.dart';
import 'custom_button.dart';
import 'status_badge.dart';

/// Displays an inspection certificate's scannable QR verification code dialog.
class CertificateQrDialog extends StatelessWidget {
  final String reportCode;
  final String inspectionId;
  final String equipmentName;
  final String clientName;
  final String siteName;
  final String officerName;
  final String generatedDate;
  final String status;

  const CertificateQrDialog({
    super.key,
    required this.reportCode,
    required this.inspectionId,
    required this.equipmentName,
    required this.clientName,
    required this.siteName,
    required this.officerName,
    required this.generatedDate,
    this.status = 'COMPLIANT & APPROVED',
  });

  /// Opens the certificate QR dialog.
  static Future<void> show(
    BuildContext context, {
    required String reportCode,
    required String inspectionId,
    required String equipmentName,
    required String clientName,
    required String siteName,
    required String officerName,
    required String generatedDate,
    String status = 'COMPLIANT & APPROVED',
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => CertificateQrDialog(
        reportCode: reportCode,
        inspectionId: inspectionId,
        equipmentName: equipmentName,
        clientName: clientName,
        siteName: siteName,
        officerName: officerName,
        generatedDate: generatedDate,
        status: status,
      ),
    );
  }

  String _buildQrPayload() {
    return jsonEncode({
      'issuer': 'Astha Engineering',
      'certificateNo': reportCode,
      'inspectionId': inspectionId,
      'equipment': equipmentName,
      'client': clientName,
      'site': siteName,
      'auditor': officerName,
      'auditDate': generatedDate,
      'status': status,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.qr_code_2,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Certificate QR Code',
                        style: TextStyles.titleMd.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant, width: 1.5),
                ),
                child: QrImageView(
                  data: _buildQrPayload(),
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.primary,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const StatusBadge(label: 'VERIFIED CERTIFICATE', type: BadgeType.success),
              const SizedBox(height: 10),
              Text(
                reportCode,
                style: TextStyles.monoSm.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                equipmentName,
                textAlign: TextAlign.center,
                style: TextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                '$clientName • $siteName',
                textAlign: TextAlign.center,
                style: TextStyles.bodySm.copyWith(color: AppColors.outline),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Save QR',
                      icon: Icons.download,
                      onPressed: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('QR Code saved for $reportCode'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
                      text: 'Share QR',
                      variant: ButtonVariant.secondary,
                      icon: Icons.share,
                      onPressed: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Sharing QR Code for $reportCode...'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
