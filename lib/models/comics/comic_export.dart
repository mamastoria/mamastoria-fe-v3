import 'package:freezed_annotation/freezed_annotation.dart';

part 'comic_export.freezed.dart';
part 'comic_export.g.dart';

@freezed
abstract class ComicExportData with _$ComicExportData {
  const factory ComicExportData({
    required int comicId,
    required String title,
    String? pdfUrl,
    String? videoUrl,
    String? publisher,
    String? coverUrl,
    int? pageCount,
    String? publishedAt,
  }) = _ComicExportData;

  factory ComicExportData.fromJson(Map<String, dynamic> json) => _$ComicExportDataFromJson(json);
}

abstract class ComicExportKeys {
  static const pdf = "pdf";
  static const mp4 = "mp4";
}
