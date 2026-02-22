import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class NotificationRepository {
  factory NotificationRepository(Dio dio) = _NotificationRepository;

  @GET('notifications')
  Future<BaseResponse<List<Notif>>> list({
    @Query('page') int? page,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('notifications/mark-as-read')
  Future<BaseResponse> read(@Query("notification_ids") List<String> notificationIds);

  @POST('notifications')
  Future<BaseResponse> create(@Body() Map<String, dynamic> body);

  @GET('notifications/unread-count')
  Future<BaseResponse> getUnreadCount();

  @POST('notifications/mark-all-as-read')
  Future<BaseResponse> readAll();

  @POST('notifications/{id}/mark-as-read')
  Future<BaseResponse> readOne(@Path() String id);

  @DELETE('notifications/{id}')
  Future<BaseResponse> delete(@Path() String id);

  @POST('notifications/send-email')
  Future<BaseResponse> sendEmail(@Body() Map<String, dynamic> body);
}

@Riverpod(keepAlive: true)
NotificationRepository notificationRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return NotificationRepository(dio);
}
