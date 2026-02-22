import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/widgets.dart' as pw;

// Run heavy image processing in a separate isolate
Uint8List _processHighQualityImage(Uint8List inputBytes) {
  try {
    final decoded = img.decodeImage(inputBytes);
    if (decoded != null) {
      // Upscale to high resolution (A4 width approx 2480px)
      var processed = decoded;
      if (processed.width < 2480) {
        processed = img.copyResize(
          processed,
          width: 2480,
          interpolation: img.Interpolation.linear,
        );
      }
      return Uint8List.fromList(img.encodeJpg(processed, quality: 75));
    }
  } catch (e) {
    // Return original if processing fails
  }
  return inputBytes;
}

class ComicProcessingService {
  Future<Uint8List> generatePdf({
    required List<String> imageUrls,
    required bool hasWatermark,
    required Uint8List logoBytes,
    required Function(double progress, String message) onProgress,
    bool highQuality = false,
    String Function(int current, int total)? onDownloadMessage,
    String Function(int current, int total)? onProcessMessage,
    String? compilingMessage,
  }) async {
    final doc = pw.Document();
    final logoImage = pw.MemoryImage(logoBytes);
    final total = imageUrls.length;

    for (var i = 0; i < total; i++) {
      final url = imageUrls[i];
      
      final downloadMsg = onDownloadMessage?.call(i + 1, total) ?? 'Mengunduh gambar ${i + 1} dari $total...';
      onProgress(i / total, downloadMsg);

      // Yield to let UI update
      await Future.delayed(const Duration(milliseconds: 10));

      // Use a clean Dio instance
      try {
        final imageDio = Dio();
        final response = await imageDio.get(
          url,
          options: Options(responseType: ResponseType.bytes),
        );
        if (response.statusCode == 200) {
          Uint8List imageBytes = Uint8List.fromList(response.data);

          if (highQuality) {
            final processMsg = onProcessMessage?.call(i + 1, total) ?? 'Meningkatkan kualitas gambar ${i + 1} dari $total...';
            onProgress((i + 0.5) / total, processMsg);
            
            // Offload CPU-intensive task to isolate
            imageBytes = await compute(_processHighQualityImage, imageBytes);
          }

          final image = pw.MemoryImage(imageBytes);

          doc.addPage(
            pw.Page(
              build: (pw.Context context) {
                return pw.Stack(
                  children: [
                    pw.Center(child: pw.Image(image)),
                    if (hasWatermark)
                      pw.Positioned(
                        bottom: 120,
                        right: 20,
                        child: pw.Opacity(opacity: 0.8, child: pw.Image(logoImage, width: 80)),
                      ),
                  ],
                );
              },
            ),
          );
        }
      } catch (e) {
        // Log error but continue with other pages or fail?
        // Original code swallowed error for individual page failure, we continue.
        debugPrint("Error creating PDF page for image $i: $e");
      }
    }

    final splitMsg = compilingMessage ?? 'Menyusun PDF...';
    onProgress(0.95, splitMsg);
    await Future.delayed(const Duration(milliseconds: 10));

    // Saving PDF can also be heavy but usually acceptable for standard sizes. 
    // If needed, this could also be offloaded but usually safe enough on IO.
    return await doc.save();
  }
}
