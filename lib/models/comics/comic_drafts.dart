import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';

part 'comic_drafts.freezed.dart';
part 'comic_drafts.g.dart';

@freezed
abstract class ComicDraftCompact with _$ComicDraftCompact {
  const factory ComicDraftCompact({
    @JsonKey(name: 'id') int? comicId,
    String? title,
    String? coverUrl,
    @JsonKey(name: 'page_count') int? pageCount,
    JobStatus? status,
    @JsonKey(name: 'draft_job_status') JobStatus? draftJobStatus,
    String? createdAt,
    bool? statusPublish,
    @JsonKey(name: 'clipping_started_at') String? clippingStartedAt,
    @JsonKey(name: 'video_started_at') String? videoStartedAt,
  }) = _ComicDraftCompact;

  factory ComicDraftCompact.fromJson(Map<String, dynamic> json) =>
      _$ComicDraftCompactFromJson(json);
}

@freezed
abstract class ComicDraft with _$ComicDraft {
  @JsonSerializable(explicitToJson: true)
  const factory ComicDraft({
    @JsonKey(name: 'id') int? comicId,
    JobStatus? status,
    String? summary,
    int? pageCount,
    bool? isReadyToGenerate,
    bool? isDone,
    int? progress,
    String? draftJobId,
    Master? style,
    Master? character,
    List<Master>? genres,
    List<Master>? backgrounds,
    List<ComicPanel>? panels,
    String? title,
    Map<String, dynamic>? meta,
  }) = _ComicDraft;

  factory ComicDraft.fromJson(Map<String, dynamic> json) => _$ComicDraftFromJson(json);
}

