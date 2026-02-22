import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

// Platform channel untuk komunikasi dengan native Android
const platform = MethodChannel('com.mamastoria.app/file_saver');

/// Mobile-specific implementation for saving video and PDF files directly to Downloads
Future<String?> saveVideoFile(
  List<int>? bytes,
  String fileName, {
  String? filePath,
  String? notificationTitle,
  String? notificationBody,
}) async {
  return await _saveToDownloads(
    bytes,
    fileName,
    filePath: filePath,
    notificationTitle: notificationTitle,
    notificationBody: notificationBody,
  );
}

/// Save PDF files directly to Downloads folder
Future<String?> savePdfFile(
  List<int>? bytes,
  String fileName, {
  String? filePath,
  String? notificationTitle,
  String? notificationBody,
}) async {
  return await _saveToDownloads(
    bytes,
    fileName,
    filePath: filePath,
    notificationTitle: notificationTitle,
    notificationBody: notificationBody,
  );
}

/// Internal method to save any file type to Downloads folder
Future<String?> _saveToDownloads(
  List<int>? bytes,
  String fileName, {
  String? filePath,
  String? notificationTitle,
  String? notificationBody,
}) async {
  if (Platform.isAndroid) {
    // Use native Android MediaStore API via platform channel
    try {
      // Determine MIME type based on file extension
      String mimeType = 'application/octet-stream';
      if (fileName.toLowerCase().endsWith('.pdf')) {
        mimeType = 'application/pdf';
      } else if (fileName.toLowerCase().endsWith('.mp4')) {
        mimeType = 'video/mp4';
      } else if (fileName.toLowerCase().endsWith('.png')) {
        mimeType = 'image/png';
      } else if (fileName.toLowerCase().endsWith('.jpg') ||
          fileName.toLowerCase().endsWith('.jpeg')) {
        mimeType = 'image/jpeg';
      }

      // Sanitize fileName to remove illegal characters
      // Also remove single quotes which can cause issues with some file managers or indexing
      final sanitizedFileName = fileName.replaceAll(RegExp(r'[<>:"/\\|?*\x27]'), '_');

      // Request notification permission for Android 13+ in the background so it doesn't block
      if (Platform.isAndroid) {
        Permission.notification.request().then((status) {
          debugPrint('Notification permission status: $status');
        });
      }

      // If bytes are provided and large (> 1MB), save to temp file first to avoid MethodChannel limits
      String? finalFilePath = filePath;
      Uint8List? finalBytes;

      if (finalFilePath == null && bytes != null && bytes.isNotEmpty) {
        if (bytes.length > 0.5 * 1024 * 1024) { // Lowered to 0.5MB to be safer
          final tempDir = await getTemporaryDirectory();
          final tempFile = File('${tempDir.path}/temp_save_${DateTime.now().millisecondsSinceEpoch}');
          await tempFile.writeAsBytes(bytes);
          finalFilePath = tempFile.path;
        } else {
          finalBytes = Uint8List.fromList(bytes);
        }
      }

      if (finalBytes == null && finalFilePath == null) {
        throw Exception("No data or file path provided to save");
      }

      // Call native Android code to save file using MediaStore
      final String? path = await platform.invokeMethod<String>('saveFile', {
        'bytes': finalBytes,
        'filePath': finalFilePath,
        'fileName': sanitizedFileName,
        'mimeType': mimeType,
        'title': notificationTitle,
        'body': notificationBody,
      });

      if (path == null) throw Exception("Native save returned null path");

      // Cleanup temp file if we created one
      if (filePath == null && finalFilePath != null) {
        try {
          await File(finalFilePath).delete();
        } catch (_) {}
      }

      // Success! File saved to Downloads
      debugPrint('File saved successfully to: $path');
      return path;
    } catch (e) {
      // Re-throw so the UI can show the actual error message
      debugPrint('Native save failed: $e');
      rethrow;
    }
  } else if (Platform.isIOS) {
    // For iOS, save to app documents directory (iOS doesn't have a public Downloads folder)
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    if (filePath != null) {
      await File(filePath).copy(file.path);
    } else if (bytes != null) {
      await file.writeAsBytes(bytes);
    }
    return file.path;
  } else {
    // Fallback for other platforms
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    if (filePath != null) {
      await File(filePath).copy(file.path);
    } else if (bytes != null) {
      await file.writeAsBytes(bytes);
    }
    return file.path;
  }
}
