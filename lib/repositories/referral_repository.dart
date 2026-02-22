import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/referral/referral.dart';
import 'package:mama_story_flutter/models/referral/referral_user.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:mama_story_flutter/providers/service/authless_api_client_provider.dart';

import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'referral_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class ReferralRepository {
  factory ReferralRepository(Dio dio) = _ReferralRepository;

  @GET('referrals')
  Future<BaseResponse<List<Referral>>> getReferrals({
    @Query('user_id') required int userId,
    @Query('page') int? page,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('referrals/check-code')
  Future<BaseResponse<ReferralUser?>> getParentReferral({
    @Query('user_id') int? userId,
    @Query('referral_code') String? referralCode,
    @CancelRequest() CancelToken? cancelToken,
  });
}

@riverpod
ReferralRepository referralRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return ReferralRepository(dio);
}

@riverpod
ReferralRepository authlessReferralRepository(Ref ref) {
  final dio = ref.watch(authlessApiClientProvider);
  return ReferralRepository(dio);
}
