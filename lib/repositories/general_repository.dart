import 'package:dio/dio.dart';

import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'general_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class GeneralRepository {
  factory GeneralRepository(Dio dio) = _GeneralRepository;

  @GET('download/video')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> downloadVideo({
    @Query('url') required String url,
    @CancelRequest() CancelToken? cancelToken,
    @DioOptions() Options? options,
    ProgressCallback? onReceiveProgress,
  });

  @GET('download/file')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> downloadFile({@Query('url') required String url});
}

@riverpod
GeneralRepository generalRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return GeneralRepository(dio);
}
