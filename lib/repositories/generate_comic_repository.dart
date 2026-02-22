import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/comics/comic_attribute.dart';
import 'package:mama_story_flutter/models/comics/comic_story_summary.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generate_comic_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class GenerateComicRepository {
  factory GenerateComicRepository(Dio dio) = _GenerateComicRepository;
  // Trigger rebuild

  @POST('comics/story-idea')
  Future<BaseResponse<ComicStorySummaryData>> createIdea({
    @Body() required ComicStorySummaryBody body,
  });

  // @MultiPart()
  // @POST('comics/story-idea/transcribe')
  // Future<BaseResponse<TranscribeStoryIdeaData>> transcribeIdea({
  //   @Part(name: 'audio') required MultipartFile audio,
  // });

  @POST('comics/{id}/generate')
  Future<void> generateComic(@Path() int id);

  @POST('comics/{id}/publish')
  Future<void> publishComic(@Path() int id);

  @PUT('comics/{id}/summary')
  Future<void> editDraftText(@Path() int id, {@Body() required EditDraftTextBody body});

  @PUT('comics/{id}/characters')
  Future<void> editCharacter(@Path() int id, {@Body() required EditCharacterBody body});

  @PUT('comics/{id}/backgrounds')
  Future<void> editBackgrounds(@Path() int id, {@Body() required EditBackgroundsBody body});

  @POST('comics/{id}/generate-video')
  Future<void> generateVideo(@Path() int id);

  @POST('jobs/recover-failed/{id}')
  Future<void> recoverFailedJob(@Path() int id);
}

@riverpod
GenerateComicRepository generateComicRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return GenerateComicRepository(dio);
}
