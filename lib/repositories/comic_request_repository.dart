import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/models/services/data_list.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:mama_story_flutter/models/comics/comic_request.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_request_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class ComicRequestRepository {
  factory ComicRequestRepository(Dio dio) = _ComicRequestRepository;

  @POST('comic-requests')
  Future<BaseResponse> createComicRequest(@Body() Map<String, dynamic> body);

  @GET('comic-requests')
  Future<BaseResponse<DataList<ComicRequest>>> getRequests({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });
}

@riverpod
ComicRequestRepository comicRequestRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return ComicRequestRepository(dio);
}
