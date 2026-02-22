import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/models/comics/comic_stats.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class ComicRepository {
  factory ComicRepository(Dio dio) = _ComicRepository;

  @GET('{route}')
  Future<Comics> getComics({
    @Path('route') String route = 'comics',
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Queries() ComicsQuery? query,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('comics/story-idea')
  Future<BaseResponse<Comic>> submitStory(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('comics/{id}/draft/status')
  Future<BaseResponse<Comic>> getDraftStatus(
    @Path() int id, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('comics/{id}')
  Future<BaseResponse<ComicDetail>> getComic(
    @Path() int id, {
    @CancelRequest() required CancelToken cancelToken,
  });

  @GET('comics/{id}')
  Future<BaseResponse<ComicDetail>> getPublicComic(
    @Path() int id, {
    @CancelRequest() required CancelToken cancelToken,
  });

  @GET('comics/{id}/likes/status')
  Future<BaseResponse<LikeStatus>> likeStatus(
    @Path() int id, {
    @CancelRequest() required CancelToken cancelToken,
  });

  @GET('comics/{id}/preview-video')
  Future<BaseResponse<PreviewVideoData>> previewVideo(@Path() int id);

  @POST('comics/{id}/track-read')
  Future<void> read(@Path() int id);

  @POST('comics/{id}/likes')
  Future<void> like(@Path() int id);

  @DELETE('comics/{id}/likes')
  Future<void> dislike(@Path() int id);

  @GET('comics/{id}/comments')
  Future<BaseResponse<List<Comment>>> getComments(
    @Path() int id, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('comics/{id}/comments')
  Future<BaseResponse<Comment>> addComment(@Path() int id, @Body() ComicCommentsBody body);

  @DELETE('comics/drafts/{id}')
  Future<void> deleteDraft(@Path() int id);

  @GET('comics/{id}/panels')
  Future<BaseResponse<ComicPanels>> getPanels(
    @Path() int id, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET('comics/{id}/similar')
  Future<Comics> getSimilar(@Path() int id);

  @GET('comics/last-read')
  Future<Comics> getLastRead();

  @PUT('comics/{comic_id}/panels/{panel_id}')
  Future<BaseResponse<ComicPanel>> editPanel(
    @Path('comic_id') int comicId,
    @Path('panel_id') int panelId,
    @Body() Map<String, dynamic> body,
  );

  @POST('comics/{id}/regenerate-panel/{panel_id}')
  Future<BaseResponse> regeneratePanel(
    @Path('id') int comicId,
    @Path('panel_id') int panelId,
    @Body() Map<String, dynamic> body,
  );

  @POST('comics/{id}/share')
  Future<BaseResponse<int>> trackShare(@Path() int id);

  @GET('comics/{id}/share-count')
  Future<BaseResponse<ComicStats>> getShareStats(@Path() int id);

  @DELETE('comics/{id}')
  Future<void> deleteComic(@Path() int id);

  @PUT('comics/{comic_id}/toggle-private')
  Future<BaseResponse> togglePrivate(
    @Path('comic_id') int comicId,
    @Query('is_private') bool isPrivate,
  );
}

@riverpod
ComicRepository comicRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return ComicRepository(dio);
}
