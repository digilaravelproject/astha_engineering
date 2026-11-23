import '../utils/logger.dart';

class FileUploadService {
  Future<String> uploadInspectionPhoto(String localPath) async {
    AppLogger.info('Uploading image from $localPath to secure S3 storage');
    await Future.delayed(const Duration(milliseconds: 600));
    return 'https://storage.asthaengineering.com/inspections/photos/${DateTime.now().millisecondsSinceEpoch}.jpg';
  }
}
