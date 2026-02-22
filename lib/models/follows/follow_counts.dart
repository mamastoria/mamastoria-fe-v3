import 'package:freezed_annotation/freezed_annotation.dart';

part 'follow_counts.freezed.dart';
part 'follow_counts.g.dart';

@freezed
abstract class FollowCounts with _$FollowCounts {
  const factory FollowCounts({
    @JsonKey(name: 'followers_count') required int followersCount,
    @JsonKey(name: 'following_count') required int followingCount,
  }) = _FollowCounts;

  factory FollowCounts.fromJson(Map<String, dynamic> json) => _$FollowCountsFromJson(json);
}
