import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/notification_util.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:mama_story_flutter/core/storages/locale_storage.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';
import 'package:mama_story_flutter/providers/service/router_config_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:flutter/foundation.dart';
import 'package:mama_story_flutter/core/utils/js_notification_helper.dart';

part 'notification_provider.g.dart';

@Riverpod(keepAlive: true)
class NotificationNotifier extends _$NotificationNotifier {
  FlutterLocalNotificationsPlugin get _notification => state.requireValue;

  @override
  Future<FlutterLocalNotificationsPlugin> build() async {
    final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings androidInitSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
    );

    await plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _tapNotificationListener,
    );

    // Request Web notification permission if on Web
    if (kIsWeb) {
      JsNotificationHelper.requestPermission();
    }

    return plugin;
  }

  void _tapNotificationListener(NotificationResponse response) async {
    if (response.payload == null) return;
    final notification = NotificationData.fromPayload(response.payload);

    await doNotificationDataAction(notification);
  }

  Future<void> doNotificationDataAction(NotificationData notification) async {
    final router = ref.read(routerConfigProvider);
    final target = NotificationUtil(notification).getTarget();

    final action = target?.action;

    if (action != null) {
      await action();
      return;
    }

    if (target != null && target.location != null) {
      await router.pushReplacement(const HomeRoute().location);
      await router.push(target.location!);
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    NotificationData? payload,
  }) async {
    // 1. Handle Web Native Notifications
    if (kIsWeb) {
      JsNotificationHelper.showNotification(title, body);
      return;
    }

    // 2. Handle Mobile Native Notifications (Status Bar / Heads-up)
    try {
      if (state.isLoading || !state.hasValue) return;

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'mama_storia_channel_custom_sound',
        'Mama Storia Notifications',
        channelDescription: 'Notifications with custom sound',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('notif'),
      );

      const NotificationDetails notificationDetails = NotificationDetails(android: androidDetails);

      await _notification.show(
        id,
        title,
        body,
        notificationDetails,
        payload: payload == null ? null : jsonEncode(payload),
      );
    } catch (e) {
      debugPrint('System notification skipped/failed: $e');
    }
  }

  int? _lastShownId;

  /// Fetches the latest notification from the database and shows it as a popup.
  /// Translates the content based on the user's current locale setting.
  Future<void> showNewestNotification() async {
    try {
      final repo = ref.read(notificationRepositoryProvider);
      
      // Fetch latest notifications from database (page 1 is usually newest)
      final response = await repo.list(page: 1);
      final dataList = response.data;

      if (dataList != null && dataList.isNotEmpty) {
        // The first item in the list is the most recent one
        final newest = dataList.first;
        final newestId = newest.id.hashCode;

        // Prevent showing the same notification repeatedly in one session
        if (_lastShownId == newestId) return;

        // Only show if it's unread (readAt is null)
        if (newest.readAt == null) {
          _lastShownId = newestId;

          // DETERMINING LOCALE - More robust detection
          String currentLocale = 'id';
          
          // 1. Try active provider
          final localeState = ref.read(localeProvider);
          if (localeState.hasValue && localeState.value != null) {
            currentLocale = localeState.value!.languageCode;
          } else {
            // 2. Try storage directly
            final storedLocale = await LocaleStorage.getLocale();
            if (storedLocale != null) {
              currentLocale = storedLocale;
            } else {
              // 3. Fallback to system/browser locale
              try {
                // ignore: deprecated_member_use
                currentLocale = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
              } catch (_) {
                currentLocale = 'id';
              }
            }
          }
          
          // Initial content from server (fallback)
          String title = newest.title ?? (currentLocale == 'en' ? 'New Notification' : 'Notifikasi Baru');
          String body = newest.message ?? '';

          // TRANSLATION LOGIC
          // Use the NotificationMessageService to get localized strings based on type and payload data
          final localized = NotificationMessageService.getLocalizedContent(
            newest.type,
            newest.data,
            currentLocale,
            rawTitle: newest.title,
            rawBody: newest.message,
          );

          if (localized != null) {
            title = localized['title'] ?? title;
            body = localized['message'] ?? body;
          }

          // Show the actual notification (Mobile tray or Web popup)
          await showNotification(
            id: newestId,
            title: title,
            body: body,
            payload: newest.notificationData,
          );
        }
      }
    } catch (e) {
      debugPrint('Failed to show newest notification: $e');
    }
  }
}
