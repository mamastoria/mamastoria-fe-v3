import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/commission/commission.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'commission_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class CommissionRepository {
  factory CommissionRepository(Dio dio) = _CommissionRepository;

  @GET('commissions')
  Future<CommissionResponse> getCommissions({
    @Query('id_user') required int userId,
    @Query('page') int? page,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('commissions')
  Future<BaseResponse> create(@Body() Map<String, dynamic> body);
}

@Riverpod(keepAlive: true)
CommissionRepository commissionRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return CommissionRepository(dio);
}
