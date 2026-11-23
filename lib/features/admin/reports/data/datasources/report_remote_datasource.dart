import '../models/report_model.dart';

abstract class ReportRemoteDataSource {
  Future<List<ReportModel>> getReports();
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  final List<ReportModel> _reports = [
    const ReportModel(
      id: 'RPT-881',
      reportCode: 'AE-RPT-2026-881',
      inspectionId: 'INSP-881',
      equipmentName: 'High-Pressure Steam Boiler',
      siteName: 'Hazira Boiler Bay 4',
      customerName: 'Larsen & Toubro Heavy Engg.',
      officerName: 'Priya Deshpande',
      generatedDate: '21 Nov 2026',
      status: 'Approved',
      fileSize: '2.4 MB',
      pdfUrl: 'https://reports.asthaengineering.com/pdf/RPT-2026-881.pdf',
    ),
    const ReportModel(
      id: 'RPT-872',
      reportCode: 'AE-RPT-2026-872',
      inspectionId: 'INSP-872',
      equipmentName: 'Slurry Transfer Pump 45kW',
      siteName: 'Kalinganagar Cold Rolling Mill',
      customerName: 'Tata Steel Systems',
      officerName: 'Rajesh Nair',
      generatedDate: '10 Nov 2026',
      status: 'Approved',
      fileSize: '1.8 MB',
      pdfUrl: 'https://reports.asthaengineering.com/pdf/RPT-2026-872.pdf',
    ),
  ];

  @override
  Future<List<ReportModel>> getReports() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _reports;
  }
}
