import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';

part 'comic_detail.freezed.dart';
part 'comic_detail.g.dart';

@freezed
abstract class ComicDetail with _$ComicDetail {
  const factory ComicDetail({
    @JsonKey(name: 'id') @DynamicToIntConverter() int? comicId,
    @JsonKey(name: 'user_id') @DynamicToIntConverter() int? userId,
    String? title,
    @JsonKey(name: 'cover_url') String? coverUrl,
    @JsonKey(name: 'preview_video_url') String? previewVideoUrl,
    String? synopsis,
    String? tags,
    @SafeStringListConverter() List<String>? genre,
    String? publisher,
    @JsonKey(name: 'page_count') @DynamicToIntConverter() int? pageCount,
    @JsonKey(name: 'total_views') @DynamicToIntConverter() int? totalViews,
    @JsonKey(name: 'total_likes') @DynamicToIntConverter() int? totalLikes,
    @JsonKey(name: 'total_comments') @DynamicToIntConverter() int? totalComments,
    @JsonKey(name: 'total_shares') @DynamicToIntConverter() int? totalShares,
    @ComicPanelListConverter() List<ComicPanel>? panels,
    @CommentListConverter() List<Comment>? comments,
    ProfileData? user,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @Default(false) @JsonKey(name: 'is_liked') bool isLiked,
    @JsonKey(name: 'story_idea') String? storyIdea,
    String? summary,
    String? theme,
    @SafeStringListConverter() List<String>? keywords,
    String? style,
    String? mood,
    String? layout,

    @JsonKey(name: 'pdf_url') String? pdfUrl,
    @JsonKey(name: 'narration_audio_url') String? narrationAudioUrl,
    @JsonKey(name: 'selected_character_key') String? selectedCharacterKey,
    @JsonKey(name: 'selected_backgrounds')
    @SafeStringListConverter()
    List<String>? selectedBackgrounds,
    @JsonKey(name: 'draft_job_status') String? draftJobStatus,
    @JsonKey(name: 'subtitles') @SafeMapListConverter() List<Map<String, dynamic>>? subtitles,
    @Default(false) @JsonKey(name: 'is_private') bool isPrivate,
  }) = _ComicDetail;

  factory ComicDetail.fromJson(Map<String, dynamic> json) => _$ComicDetailFromJson(json);

  const ComicDetail._();

  String get genresString => "${genre?.join(', ')}";
}

@freezed
sealed class LikeStatus with _$LikeStatus {
  const factory LikeStatus({@Default(false) @JsonKey(name: 'is_liked') bool isLiked}) = _LikeStatus;

  factory LikeStatus.fromJson(Map<String, dynamic> json) => _$LikeStatusFromJson(json);
}

@freezed
abstract class PreviewVideoData with _$PreviewVideoData {
  const factory PreviewVideoData({
    @JsonKey(name: 'comic_id') required int comicId,
    required String title,
    @JsonKey(name: 'video_url') required String videoUrl,
    @JsonKey(name: 'subtitles') @SafeMapListConverter() List<Map<String, dynamic>>? subtitles,
    @JsonKey(name: 'panels') @ComicPanelListConverter() List<ComicPanel>? panels,
  }) = _PreviewVideoData;

  factory PreviewVideoData.fromJson(Map<String, dynamic> json) => _$PreviewVideoDataFromJson(json);
}

class ComicPanelListConverter implements JsonConverter<List<ComicPanel>?, dynamic> {
  const ComicPanelListConverter();

  @override
  List<ComicPanel>? fromJson(dynamic json) {
    if (json == null) return null;
    if (json is List) {
      return json.map((e) => ComicPanel.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (json is Map) {
      if (json.isEmpty) return [];
      return json.values.map((e) => ComicPanel.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  dynamic toJson(List<ComicPanel>? object) => object?.map((e) => e.toJson()).toList();
}

class CommentListConverter implements JsonConverter<List<Comment>?, dynamic> {
  const CommentListConverter();

  @override
  List<Comment>? fromJson(dynamic json) {
    if (json == null) return null;
    if (json is List) {
      return json.map((e) => Comment.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (json is Map) {
      if (json.isEmpty) return [];
      return json.values.map((e) => Comment.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  dynamic toJson(List<Comment>? object) => object?.map((e) => e.toJson()).toList();
}
