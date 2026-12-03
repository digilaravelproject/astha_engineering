import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/utils/pdf_launcher_helper.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';

class InAppPdfViewerScreen extends StatelessWidget {
  final String url;
  final String title;
  final String fileName;

  const InAppPdfViewerScreen({
    super.key,
    required this.url,
    this.title = 'PDF Preview',
    this.fileName = 'document.pdf',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: title,
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, color: AppColors.primary),
            tooltip: 'Download PDF',
            onPressed: () => PdfLauncherHelper.downloadPdf(
              context,
              url: url,
              fileName: fileName,
            ),
          ),
        ],
      ),
      body: SfPdfViewer.network(url),
    );
  }
}
