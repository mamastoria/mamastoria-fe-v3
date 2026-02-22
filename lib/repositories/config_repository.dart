import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/configs/config.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'config_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class ConfigRepository {
  factory ConfigRepository(Dio dio) = _ConfigRepository;

  @GET('config/{key}')
  Future<BaseResponse<Config>> getConfig(
    @Path('key') String key, {
    @CancelRequest() CancelToken? cancelToken,
  });
}

@riverpod
ConfigRepository configRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return ConfigRepository(dio);
}

@riverpod
Future<Config> config(Ref ref, String key) async {
  final repo = ref.watch(configRepositoryProvider);
  final response = await repo.getConfig(key);
  if (response.data == null) {
    throw Exception('Config not found for key: $key');
  }
  return response.data!;
}
