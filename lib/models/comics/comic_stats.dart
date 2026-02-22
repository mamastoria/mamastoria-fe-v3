import 'package:freezed_annotation/freezed_annotation.dart';

part 'comic_stats.freezed.dart';
part 'comic_stats.g.dart';

@freezed
abstract class ComicStats with _$ComicStats {
  const factory ComicStats({
    @JsonKey(name: 'total_shares') @Default(0) int totalShares,
    @JsonKey(name: 'total_views') @Default(0) int totalViews,
    @JsonKey(name: 'total_likes') @Default(0) int totalLikes,
  }) = _ComicStats;

  factory ComicStats.fromJson(Map<String, dynamic> json) => _$ComicStatsFromJson(json);
}
