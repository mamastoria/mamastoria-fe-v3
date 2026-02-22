import 'package:freezed_annotation/freezed_annotation.dart';

part 'comic_story_summary.freezed.dart';
part 'comic_story_summary.g.dart';

@freezed
abstract class ComicStorySummaryData with _$ComicStorySummaryData {
  const factory ComicStorySummaryData({
    @JsonKey(name: 'id') int? id,
    int? userId,
    String? storyIdea,
    String? summary,
    String? theme,
    List<String>? keywords,
    String? style,
    String? mood,
    int? pageCount,
    String? title,
    String? publisher,
    List<String>? genre,
    String? synopsis,
    String? tags,
    String? coverUrl,
    dynamic previewVideoUrl,
    int? totalViews,
    int? totalLikes,
    int? totalComments,
    String? selectedCharacterKey,
    List<String>? selectedBackgrounds,
    DateTime? createdAt,
    DateTime? updatedAt,
    dynamic draftJobId,
    String? draftJobStatus,
  }) = _ComicStorySummaryData;

  factory ComicStorySummaryData.fromJson(Map<String, dynamic> json) =>
      _$ComicStorySummaryDataFromJson(json);
}

@freezed
abstract class ComicStorySummaryBody with _$ComicStorySummaryBody {
  const factory ComicStorySummaryBody({
    String? storyIdea,
    @JsonKey(name: 'style_id') int? styleId,
    @JsonKey(name: 'genre_ids') List<int>? genreIds,
    int? pageCount,
  }) = _ComicStorySummaryBody;

  factory ComicStorySummaryBody.fromJson(Map<String, dynamic> json) =>
      _$ComicStorySummaryBodyFromJson(json);
}

@freezed
abstract class TranscribeStoryIdeaData with _$TranscribeStoryIdeaData {
  const factory TranscribeStoryIdeaData({required String storyIdeaText}) = _TranscribeStoryIdeaData;

  factory TranscribeStoryIdeaData.fromJson(Map<String, dynamic> json) =>
      _$TranscribeStoryIdeaDataFromJson(json);
}
