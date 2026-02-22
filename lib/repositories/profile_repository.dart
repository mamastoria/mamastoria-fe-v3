import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class ProfileRepository {
  factory ProfileRepository(Dio dio) = _ProfileRepository;

  @GET('profile')
  Future<BaseResponse<ProfileData>> getProfile({@CancelRequest() CancelToken? cancelToken});

  @POST('profile/update-details')
  Future<BaseResponse<ProfileData>> updateProfile(
    @Body() ProfileData profile, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('profile/update-photo')
  @POST('profile/update-photo')
  Future<BaseResponse> updatePhoto(@Body() FormData data);

  @POST('profile/kredit/add')
  Future<BaseResponse<dynamic>> addCredit(
    @Body() Map<String, dynamic> body, {
    @Query('user_id') required int userId,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('profile/kredit/subtract')
  Future<BaseResponse<dynamic>> subtractCredit(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('profile/referral-code')
  Future<BaseResponse> getReferralCode();

  @GET('profile/rating')
  Future<BaseResponse> getRating();

  @GET('profile/update-quota')
  Future<BaseResponse> getUpdateQuota();

  @GET('profile/debug-kredit')
  Future<BaseResponse> debugCredit();

  @POST('profile/update-watermark')
  Future<BaseResponse> updateWatermark(@Body() Map<String, dynamic> body);

  @POST('users/profile/update-custom-watermark')
  Future<BaseResponse> updateCustomWatermark(
    @Body() FormData data, {
    @CancelRequest() CancelToken? cancelToken,
  });

  // Premium System
  @GET('premium-status')
  Future<BaseResponse> getPremiumStatus({@CancelRequest() CancelToken? cancelToken});

  @POST('premium/activate')
  Future<BaseResponse> activatePremium(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @PUT('comics/{comic_id}/remove-watermark')
  Future<BaseResponse> removeWatermarkFromComic(
    @Path('comic_id') int comicId, {
    @CancelRequest() CancelToken? cancelToken,
  });

  // Sponsor Watermark
  @GET('watermark/available-sponsors')
  Future<BaseResponse> getAvailableSponsorWatermarks({@CancelRequest() CancelToken? cancelToken});

  @PUT('watermark/select-sponsor/{sponsor_id}')
  Future<BaseResponse> selectSponsorWatermark(
    @Path('sponsor_id') int sponsorId, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @DELETE('watermark/remove-sponsor')
  Future<BaseResponse> removeSponsorWatermark({@CancelRequest() CancelToken? cancelToken});

  @GET('watermark/current')
  Future<BaseResponse> getCurrentWatermark({@CancelRequest() CancelToken? cancelToken});

  // Admin Sponsor Management
  @POST('admin/sponsor-watermarks/upload-logo')
  Future<BaseResponse> uploadSponsorLogo(
    @Body() FormData data, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('admin/sponsor-watermarks')
  Future<BaseResponse> getAdminSponsors({@CancelRequest() CancelToken? cancelToken});

  @POST('admin/sponsor-watermarks')
  Future<BaseResponse> createAdminSponsor(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @PUT('admin/sponsor-watermarks/{id}')
  Future<BaseResponse> updateAdminSponsor(
    @Path() int id,
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @DELETE('admin/sponsor-watermarks/{id}')
  Future<BaseResponse> deleteAdminSponsor(
    @Path() int id, {
    @CancelRequest() CancelToken? cancelToken,
  });

  // Password
  @POST('password/change-password')
  Future<BaseResponse> changePassword(@Body() Map<String, dynamic> body);

  @POST('password/send-reset-token')
  Future<BaseResponse> sendResetToken(@Body() Map<String, dynamic> body);

  @POST('password/verify-reset-token')
  Future<BaseResponse> verifyResetToken(@Body() Map<String, dynamic> body);

  @POST('password/reset-password')
  Future<BaseResponse> resetPassword(@Body() Map<String, dynamic> body);

  @DELETE('admin/users/{id}')
  Future<BaseResponse> deleteUser(@Path() int id);

  @DELETE('users/profile/delete')
  Future<BaseResponse> deleteAccount();
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return ProfileRepository(dio);
}
