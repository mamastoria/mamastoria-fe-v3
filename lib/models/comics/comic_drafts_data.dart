import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';

part 'comic_drafts_data.freezed.dart';
part 'comic_drafts_data.g.dart';

@freezed
abstract class ComicDraftsData with _$ComicDraftsData {
  const ComicDraftsData._();

  @JsonSerializable(explicitToJson: true)
  const factory ComicDraftsData({
    @Default([]) List<ComicDraftCompact> drafts,
    @PaginationConverter() Pagination? pagination,
  }) = _ComicDraftsData;

  factory ComicDraftsData.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('data') && json['data'] is Map<String, dynamic>) {
      final dataMap = json['data'] as Map<String, dynamic>;
      return ComicDraftsData(
        drafts: (dataMap['drafts'] as List?)
                ?.map((e) => ComicDraftCompact.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        pagination: _extractPagination(json),
      );
    }
    return _$ComicDraftsDataFromJson(json);
  }

  static Pagination? _extractPagination(Map<String, dynamic> json) {
    Map<String, dynamic>? paginationJson;
    final meta = json['meta'];
    if (meta is Map<String, dynamic>) {
      paginationJson = meta;
      final nested = meta['pagination'];
      if (nested is Map<String, dynamic>) paginationJson = nested;
    }
    final topPagination = json['pagination'];
    if (topPagination is Map<String, dynamic>) paginationJson = topPagination;

    return paginationJson != null ? Pagination.fromJson(paginationJson) : null;
  }
}
