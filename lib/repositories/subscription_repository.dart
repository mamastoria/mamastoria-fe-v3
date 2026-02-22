import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/services/data_list.dart';
import 'package:mama_story_flutter/models/subscription/subscription_plans.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mama_story_flutter/models/subscription/payment_response.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/models/subscription/payment_history.dart';
import 'package:mama_story_flutter/models/subscription/payment_status_response.dart';
import 'package:mama_story_flutter/models/subscription/referral_bonus_response.dart';

part 'subscription_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class SubscriptionRepository {
  factory SubscriptionRepository(Dio dio) = _SubscriptionRepository;

  @GET('subscriptions/packages')
  Future<DataList<SubscriptionPlan>> getPackages();

  @POST('subscriptions/purchase')
  Future<BaseResponse<PaymentResponse>> purchase(@Body() Map<String, dynamic> body);

  @GET('me/subscription')
  Future<BaseResponse> getSubscription();

  @GET('payment-methods')
  Future<BaseResponse> getPaymentMethods();

  @GET('analytics/history')
  Future<BaseResponse<List<PaymentHistory>>> getPaymentHistory({
    @Query('page') int? page,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('subscriptions/payment-status/{invoiceNumber}')
  Future<BaseResponse<PaymentStatusResponse>> checkPaymentStatus(@Path() String invoiceNumber);

  @GET('subscriptions/referral/check-bonus')
  Future<ReferralBonusResponse> checkReferralBonus({@Query('user_id') required int userId});
}

@Riverpod(keepAlive: true)
SubscriptionRepository subscriptionRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return SubscriptionRepository(dio);
}
