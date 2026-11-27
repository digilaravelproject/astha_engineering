import 'dart:io';

/// Represents a file attachment for multipart form-data uploads.
class MultipartBody {
  final String key;
  final File? file;
  final String? fileName;

  const MultipartBody({
    required this.key,
    this.file,
    this.fileName,
  });
}
