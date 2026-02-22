import 'dart:typed_data';
import 'dart:html' as html;

/// Web-specific implementation for saving video and PDF files
Future<String?> saveVideoFile(
  Uint8List? bytes,
  String fileName, {
  String? filePath,
  String? notificationTitle,
  String? notificationBody,
}) async {
  if (bytes == null) return null; // Web doesn't support filePath fallback easily

  // Detect MIME type based on file extension
  String mimeType = 'application/octet-stream';

  if (fileName.toLowerCase().endsWith('.pdf')) {
    mimeType = 'application/pdf';
  } else if (fileName.toLowerCase().endsWith('.mp4')) {
    mimeType = 'video/mp4';
  } else if (fileName.toLowerCase().endsWith('.png')) {
    mimeType = 'image/png';
  } else if (fileName.toLowerCase().endsWith('.jpg') || fileName.toLowerCase().endsWith('.jpeg')) {
    mimeType = 'image/jpeg';
  }

  // Create blob and trigger browser download
  final blob = html.Blob([bytes], mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  // ignore: unused_local_variable
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);

  return null; // Browser handles location
}

/// Save PDF files directly (alias for saveVideoFile for compatibility)
Future<String?> savePdfFile(
  Uint8List? bytes,
  String fileName, {
  String? filePath,
  String? notificationTitle,
  String? notificationBody,
}) async {
  return await saveVideoFile(
    bytes,
    fileName,
    filePath: filePath,
    notificationTitle: notificationTitle,
    notificationBody: notificationBody,
  );
}
