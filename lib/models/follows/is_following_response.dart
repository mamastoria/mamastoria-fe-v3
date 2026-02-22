import 'package:freezed_annotation/freezed_annotation.dart';

part 'is_following_response.freezed.dart';
part 'is_following_response.g.dart';

@freezed
abstract class IsFollowingResponse with _$IsFollowingResponse {
  const factory IsFollowingResponse({@JsonKey(name: 'is_following') required bool isFollowing}) =
      _IsFollowingResponse;

  factory IsFollowingResponse.fromJson(Map<String, dynamic> json) =>
      _$IsFollowingResponseFromJson(json);
}
