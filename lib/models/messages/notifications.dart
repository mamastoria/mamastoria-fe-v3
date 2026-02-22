import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show NotificationResponse, FlutterLocalNotificationsPlugin;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'notifications.freezed.dart';
part 'notifications.g.dart';

class NotificationService {
  const NotificationService({required this.controller, required this.plugin});

  final StreamController<NotificationResponse> controller;
  final FlutterLocalNotificationsPlugin plugin;
}

class NotificationTarget {
  const NotificationTarget({this.location, this.action});

  final String? location;
  final Future<void> Function()? action;
}

@freezed
abstract class Notifications with _$Notifications {
  const factory Notifications({
    required int currentPage,
    required List<Notification> data,
    required String firstPageUrl,
    required int from,
    required int lastPage,
    required String lastPageUrl,
    required dynamic nextPageUrl,
    required String path,
    required int perPage,
    required dynamic prevPageUrl,
    required int to,
    required int total,
  }) = _Notifications;

  factory Notifications.fromJson(Map<String, dynamic> json) => _$NotificationsFromJson(json);
}

@freezed
abstract class Notification with _$Notification {
  const factory Notification({
    required dynamic id, // ID comes as int in JSON, string in model. Use dynamic or parse.
    required String type,
    String? title,
    String? message,
    String? notifiableType,
    int? notifiableId,
    dynamic data, // Data can be empty string or object
    required dynamic readAt,
    required DateTime createdAt,
    DateTime? updatedAt,
    String? humanTimestamp,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) => _$NotificationFromJson(json);

  const Notification._();

  NotificationData get notificationData {
    if (data is Map<String, dynamic>) {
      return NotificationData.fromJson(data);
    }
    return const NotificationData(status: NotificationStatus.info);
  }
}

@freezed
abstract class NotificationData with _$NotificationData {
  @JsonSerializable()
  const factory NotificationData({
    @DynamicToIntConverter() int? comicId,

    String? title,
    String? message,
    String? comicTitle,
    String? coverUrl,
    String? imgUrl,

    required NotificationStatus status,

    // Download Payload
    NotificationDownload? download,
  }) = _NotificationData;

  factory NotificationData.fromJson(Map<String, dynamic> json) => _$NotificationDataFromJson(json);

  factory NotificationData.fromPayload(String? payload) {
    if (payload == null) return const NotificationData(status: NotificationStatus.info);

    final decodedPayload = jsonDecode(payload);
    final notificationPayload = NotificationData.fromJson(decodedPayload);
    return notificationPayload;
  }
}

@freezed
abstract class NotificationDownload with _$NotificationDownload {
  const factory NotificationDownload({required String filePath}) = _NotificationDownload;

  factory NotificationDownload.fromJson(Map<String, dynamic> json) =>
      _$NotificationDownloadFromJson(json);
}

@JsonEnum(alwaysCreate: true, fieldRename: FieldRename.snake)
enum NotificationStatus {
  recommendation,
  engagement,
  success,
  error,
  earning,
  milestoneLikes,
  analyticsSummary,
  newComment,
  info,
  welcome,
  download,
  quotaWarning,
}

typedef Notif = Notification;
