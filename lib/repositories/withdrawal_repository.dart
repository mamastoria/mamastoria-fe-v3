import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/withdrawal/withdrawal.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'withdrawal_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class WithdrawalRepository {
  factory WithdrawalRepository(Dio dio) = _WithdrawalRepository;

  @GET('withdrawals')
  Future<BaseResponse<List<Withdrawal>>> getWithdrawals({
    @Query('id_user') required int userId,
    @Query('page') int? page,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('withdrawals')
  Future<BaseResponse<Withdrawal>> requestWithdrawal(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });
}

@riverpod
WithdrawalRepository withdrawalRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return WithdrawalRepository(dio);
}
