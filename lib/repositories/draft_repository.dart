import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/comics/comic_export.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts_data.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/models/comics/comic_publish.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';

import 'package:mama_story_flutter/models/services/dio_option.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'draft_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class DraftRepository {
  factory DraftRepository(Dio dio) = _DraftRepository;

  @GET('comics/drafts')
  Future<ComicDraftsData> list({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @CancelRequest() required CancelToken cancelToken,
  });

  @GET('comics/{id}/draft/status')
  Future<BaseResponse<ComicDraft>> single(
    @Path() int id, {
    @CancelRequest() required CancelToken cancelToken,
  });

  @GET('comics/{id}/panels')
  Future<BaseResponse<ComicPanels>> panels(
    @Path() int id, {
    @CancelRequest() required CancelToken cancelToken,
  });

  @POST('comics/{id}/publish')
  Future<void> publish(@Path() int id, @Body() ComicPublishBody body);

  @ExtraDioOption(allowErrorSnack: true)
  @GET('comics/{id}/exported-media')
  Future<BaseResponse<ComicExportData>> media(
    @Path() int id, {
    @CancelRequest() required CancelToken cancelToken,
  });

  @PATCH('comics/{id}/status')
  Future<void> updateStatus(@Path() int id, @Body() Map<String, dynamic> body);

  @POST('comics/{id}/video')
  Future<void> createVideo(@Path() int id);
}

@riverpod
DraftRepository draftRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return DraftRepository(dio);
}
