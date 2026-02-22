import 'dart:async';
import 'dart:html' as html;
import 'package:dio/dio.dart';

class FileDownload {
  FileDownload(Dio dio, {required String url, String? fileName})
    : _dio = dio,
      _url = url,
      _fileName = fileName;

  // ignore: unused_field
  final Dio _dio;
  final String _url;
  final String? _fileName;
  final CancelToken _token = CancelToken();

  Future<void> startDownload({
    void Function(double)? onProgress,
    void Function(String filePath)? onSuccess,
    void Function(String error)? onError,
  }) async {
    // Web-specific implementation using native HttpRequest
    // This provides the most reliable binary (Blob) handling and avoids Dio transformation issues.
    final completer = Completer<void>();

    try {
      // 1. Fetch the resource using HTML window.fetch
      final response = await html.window.fetch(_url);

      if (response.status != 200) {
        throw Exception("Server returned status: ${response.status}");
      }

      // 2. Get Blob
      final originalBlob = await response.blob();

      // 3. Validation: Check for XML Errors (small files)
      if (originalBlob.size < 3000) {
        final reader = html.FileReader();
        reader.readAsText(originalBlob);
        await reader.onLoad.first;
        final text = reader.result as String;

        if (text.contains("Error") || text.contains("xml") || text.contains("AccessDenied")) {
          throw Exception("Download failed (Remote Error): $text");
        }
      }

      // 4. Ensure Correct MIME Type for MP4
      String mimeType = originalBlob.type;
      final isMp4Url = _url.toLowerCase().contains('.mp4');
      if ((mimeType.isEmpty || mimeType == 'application/octet-stream') && isMp4Url) {
        mimeType = 'video/mp4';
      }

      // Re-create blob with correct type
      final finalBlob = originalBlob.slice(0, originalBlob.size, mimeType);
      final url = html.Url.createObjectUrlFromBlob(finalBlob);

      // 5. Save Strategy
      String filename = _fileName ?? 'download.mp4';
      if (_fileName == null || _fileName.isEmpty) {
        final uri = Uri.parse(_url);
        if (uri.pathSegments.isNotEmpty) {
          filename = uri.pathSegments.last;
        }
      }

      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..style.display = 'none';

      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();

      // Cleanup
      Timer(const Duration(seconds: 5), () {
        html.Url.revokeObjectUrl(url);
      });

      onSuccess?.call("Browser Download");
      completer.complete();
    } catch (e) {
      // Fallback Strategy:
      // If CORS or Fetch failed, try to use a direct Anchor click.
      try {
        String filename = _fileName ?? 'download.mp4';
        if (_fileName == null || _fileName.isEmpty) {
          final uri = Uri.parse(_url);
          if (uri.pathSegments.isNotEmpty) {
            filename = uri.pathSegments.last;
          }
        }

        final anchor = html.AnchorElement(href: _url)
          ..setAttribute("download", filename)
          ..target = "_blank"
          ..style.display = 'none';

        html.document.body?.append(anchor);
        anchor.click();
        anchor.remove();

        onSuccess?.call("Browser Download (Direct Link)");
        completer.complete();
      } catch (e2) {
        onError?.call(e2.toString());
        completer.complete();
      }
    }
  }

  void cancel() => _token.cancel();

  Future<String> getFilePath() async {
    return "Browser Download";
  }
}
