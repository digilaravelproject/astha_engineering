import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/widgets/in_app_pdf_viewer_screen.dart';

class PdfLauncherHelper {
  PdfLauncherHelper._();

  static Future<void> openPdf(
    BuildContext context,
    String url, {
    String title = 'PDF Preview',
    String fileName = 'document.pdf',
  }) async {
    if (url.isEmpty) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InAppPdfViewerScreen(
          url: url,
          title: title,
          fileName: fileName,
        ),
      ),
    );
  }

  static Future<void> downloadPdf(
    BuildContext context, {
    required String url,
    required String fileName,
  }) async {
    if (url.isEmpty) return;
    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloading $fileName...')),
        );
      }
      final dirPath = Platform.isAndroid
          ? '/storage/emulated/0/Download'
          : Directory.systemTemp.path;
      final cleanName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
      final savePath = '$dirPath/$cleanName';
      await Dio().download(url, savePath);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded to $savePath'),
            backgroundColor: AppColors.success,
            action: SnackBarAction(
              label: 'Open',
              textColor: AppColors.onPrimary,
              onPressed: () => OpenFilex.open(savePath),
            ),
          ),
        );
      }
      await OpenFilex.open(savePath);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  static Future<void> sharePdfWithDetails(
    BuildContext context, {
    required String url,
    required String fileName,
    required String detailsText,
  }) async {
    try {
      if (url.isNotEmpty && url.startsWith('http')) {
        final cleanName = fileName.contains('.') ? fileName : '$fileName.pdf';
        final tempPath = '${Directory.systemTemp.path}/$cleanName';
        await Dio().download(url, tempPath);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(tempPath)],
            text: detailsText,
          ),
        );
      } else {
        await SharePlus.instance.share(ShareParams(text: detailsText));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Share failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
