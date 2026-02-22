import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';

part 'comics.freezed.dart';
part 'comics.g.dart';

@freezed
abstract class Comics with _$Comics {
  const Comics._();

  @JsonSerializable(createJsonKeys: true, explicitToJson: true)
  const factory Comics({
    required List<Comic> comics,
    @PaginationConverter() Pagination? pagination,
  }) = _Comics;

  factory Comics.fromJson(Map<String, dynamic> json) {
    // Handle the API response structure where data is an array and meta contains pagination
    if (json.containsKey('data') && json['data'] is List) {
      Map<String, dynamic>? paginationJson;

      final meta = json['meta'];
      if (meta is Map<String, dynamic>) {
        // Some APIs put paging fields directly in `meta`
        paginationJson = meta;
        // Others nest it as `meta.pagination`
        final nested = meta['pagination'];
        if (nested is Map<String, dynamic>) {
          paginationJson = nested;
        }
      } else if (meta is Map) {
        final casted = Map<String, dynamic>.from(meta);
        paginationJson = casted;
        final nested = casted['pagination'];
        if (nested is Map) {
          paginationJson = Map<String, dynamic>.from(nested);
        } else if (nested is Map<String, dynamic>) {
          paginationJson = nested;
        }
      }

      // Alternative payload shape: { data: [...], pagination: {...} }
      final topLevelPagination = json['pagination'];
      if (topLevelPagination is Map<String, dynamic>) {
        paginationJson = topLevelPagination;
      } else if (topLevelPagination is Map) {
        paginationJson = Map<String, dynamic>.from(topLevelPagination);
      }

      return Comics(
        comics: (json['data'] as List)
            .map((e) => Comic.fromJson(e as Map<String, dynamic>))
            .toList(),
        pagination: paginationJson != null ? Pagination.fromJson(paginationJson) : null,
      );
    }
    // Fallback to generated fromJson
    return _$ComicsFromJson(json);
  }
}

typedef ComicsJsonKeys = _$ComicsJsonKeys;

@freezed
abstract class Comic with _$Comic {
  const Comic._();

  const factory Comic({
    @DynamicToIntConverter() int? id,
    @JsonKey(name: 'user_id') @DynamicToIntConverter() int? userId,
    String? title,
    @JsonKey(name: 'cover_url') String? coverUrl,
    String? synopsis,
    String? tags,
    @SafeListConverter<String>() List<String>? genre,
    String? publisher,
    bool? status,
    @JsonKey(name: 'is_private') bool? isPrivate,
    String? summary,
    @JsonKey(name: 'total_likes') @DynamicToIntConverter() int? totalLikes,
    @JsonKey(name: 'total_comments') @DynamicToIntConverter() int? totalComments,
    @JsonKey(name: 'total_views') @DynamicToIntConverter() int? totalViews,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    dynamic user, // User object from API
  }) = _Comic;

  int? get comicId => id;

  factory Comic.fromJson(Map<String, dynamic> json) => _$ComicFromJson(json);
}

@freezed
abstract class ComicsQuery with _$ComicsQuery {
  @JsonSerializable(includeIfNull: false)
  const factory ComicsQuery({
    String? q,
    int? pageCount,
    ComicSortBy? sortBy,
    @CommaSeparatedStringConverter() List<String>? genre,
    @JsonKey(name: 'user_id') int? userId,
    String? creator,
  }) = _ComicsQuery;

  factory ComicsQuery.fromJson(Map<String, dynamic> json) => _$ComicsQueryFromJson(json);
}

@JsonEnum()
enum ComicSortBy { pageCount, newest, oldest, reviews, popularity }
