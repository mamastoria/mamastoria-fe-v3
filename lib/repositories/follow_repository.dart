import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/follows/follow_counts.dart';
import 'package:mama_story_flutter/models/follows/is_following_response.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'follow_repository.g.dart';

@RestApi(baseUrl: '/api/v1/users/')
abstract class FollowRepository {
  factory FollowRepository(Dio dio) = _FollowRepository;

  @POST('{userId}/follow')
  Future<BaseResponse> followUser(@Path('userId') int userId);

  @DELETE('{userId}/follow')
  Future<BaseResponse> unfollowUser(@Path('userId') int userId);

  @GET('{userId}/followers')
  Future<BaseResponse<List<ProfileData>>> getFollowers(@Path('userId') int userId);

  @GET('{userId}/following')
  Future<BaseResponse<List<ProfileData>>> getFollowing(@Path('userId') int userId);

  @GET('{userId}/is-following')
  Future<BaseResponse<IsFollowingResponse>> checkIsFollowing(@Path('userId') int userId);

  @GET('{userId}/follow-counts')
  Future<BaseResponse<FollowCounts>> getFollowCounts(@Path('userId') int userId);
}

@riverpod
FollowRepository followRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return FollowRepository(dio);
}
