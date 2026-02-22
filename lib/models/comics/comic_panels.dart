import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

import 'package:mama_story_flutter/models/services/job_status.dart';

part 'comic_panels.freezed.dart';
part 'comic_panels.g.dart';

@freezed
abstract class ComicPanels with _$ComicPanels {
  const factory ComicPanels({
    @JsonKey(name: 'comic_id') @DynamicToIntConverter() int? comicId,
    String? title,
    @JsonKey(name: 'preview_video_url') String? previewVideoUrl,
    @JsonKey(name: 'pdf_url') String? pdfUrl,
    String? publisher,
    JobStatus? status,
    @JsonKey(name: 'status_publish') bool? statusPublish,
    @JsonKey(name: 'total_panels') @DynamicToIntConverter() int? totalPanels,
    @SafeListConverter<ComicPanel>() List<ComicPanel>? panels,
  }) = _ComicPanels;

  factory ComicPanels.fromJson(Map<String, dynamic> json) => _$ComicPanelsFromJson(json);
}

@freezed
abstract class ComicPanel with _$ComicPanel {
  const factory ComicPanel({
    @JsonKey(name: 'panel_id') @DynamicToIntConverter() int? panelId,
    @JsonKey(name: 'page_number') @DynamicToIntConverter() int? pageNumber,
    @JsonKey(name: 'panel_number') @DynamicToIntConverter() int? panelNumber,
    @JsonKey(name: 'image_url') String? imageUrl,
    String? description,
    String? narration,
    @SafeListConverter<dynamic>() List<dynamic>? dialogue,
  }) = _ComicPanel;

  factory ComicPanel.fromJson(Map<String, dynamic> json) => _$ComicPanelFromJson(json);
}
