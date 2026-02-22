import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'pagination.freezed.dart';
part 'pagination.g.dart';

@freezed
abstract class Pagination with _$Pagination {
  const Pagination._();

  @JsonSerializable(explicitToJson: true)
  const factory Pagination({
    @DynamicToIntConverter() int? total,
    @JsonKey(name: 'per_page') @DynamicToIntConverter() int? perPage,
    @JsonKey(name: 'current_page') @DynamicToIntConverter() int? currentPage,
    @JsonKey(name: 'total_pages') @DynamicToIntConverter() int? lastPage,
    @JsonKey(name: 'has_next') bool? hasNext,
    @JsonKey(name: 'has_prev') bool? hasPrev,
  }) = _Pagination;

  factory Pagination.fromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    normalized['total_pages'] ??= json['last_page'] ?? json['total_page'];
    normalized['has_next'] ??= json['has_next_page'] ?? json['hasNext'];
    normalized['has_prev'] ??= json['has_prev_page'] ?? json['hasPrev'];
    return _$PaginationFromJson(normalized);
  }

  bool get hasMore {
    // Use hasNext if available, otherwise fall back to comparing currentPage and lastPage
    if (hasNext != null) return hasNext!;
    if (currentPage != null && lastPage != null) return currentPage! < lastPage!;
    if (currentPage != null && perPage != null && total != null && perPage! > 0) {
      return currentPage! * perPage! < total!;
    }
    return false;
  }
}

@Freezed(genericArgumentFactories: true)
abstract class InfiniteQueryState<T> with _$InfiniteQueryState<T> {
  const InfiniteQueryState._();

  const factory InfiniteQueryState({
    required List<T> list,
    required Pagination? previousPagination,
    @Default(false) bool isFetchingNextPage,
    String? nextPageError,
  }) = _InfiniteQueryState<T>;

  bool get hasMore => previousPagination != null && previousPagination!.hasMore;

  int get total => previousPagination?.total ?? list.length;
}
