import 'package:flutter/widgets.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/providers/messages/notification_provider.dart';
import 'package:mama_story_flutter/providers/messages/paginated_notification_provider.dart';
import 'package:mama_story_flutter/providers/messages/unread_notification_provider.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:mama_story_flutter/core/storages/locale_storage.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_messaging_provider.g.dart';

@Riverpod(keepAlive: true)
class FirebaseMessagingNotifier extends _$FirebaseMessagingNotifier {
  @override
  Future<FirebaseMessaging> build() async {
    await FirebaseMessaging.instance.requestPermission(criticalAlert: true, provisional: true);

    final subMessage = FirebaseMessaging.onMessage.listen(_onMessageListener);
    final subOnMessageOpenedApp = FirebaseMessaging.onMessageOpenedApp.listen(
      _onMessageOpenedAppListener,
    );

    ref.onDispose(subMessage.cancel);
    ref.onDispose(subOnMessageOpenedApp.cancel);

    return FirebaseMessaging.instance;
  }

  void _onMessageOpenedAppListener(RemoteMessage message) async {
    if (message.data.isEmpty) return;

    final notifier = ref.read(notificationProvider.notifier);
    final notification = NotificationData.fromJson(message.data);

    await notifier.doNotificationDataAction(notification);
  }

  void _onMessageListener(RemoteMessage message) async {
    final notifier = ref.read(notificationProvider.notifier);

    NotificationData? payload;
    final notification = message.notification;

    // Force sync notification count and refresh list
    ref.read(unreadNotificationCountProvider.notifier).syncWithServer();
    ref.invalidate(paginatedNotificationProvider);

    if (notification == null) return;

    if (message.data.isNotEmpty) payload = NotificationData.fromJson(message.data);

    // DETERMINING LOCALE for translation - More robust detection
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

    // Default content from the FCM notification (usually Indonesian)
    String title = notification.title ?? (currentLocale == 'en' ? 'New Notification' : 'Notifikasi Baru');
    String body = notification.body ?? '';

    // TRY TO RE-LOCALIZE
    // The server sends Indonesian text, we try to get the English version if locale is 'en'
    final type = message.data['type'] ?? '';
    final localized = NotificationMessageService.getLocalizedContent(
      type,
      message.data, // Using data as payload for translation
      currentLocale,
      rawTitle: notification.title,
      rawBody: notification.body,
    );

    if (localized != null) {
      title = localized['title'] ?? title;
      body = localized['message'] ?? body;
    }

    await notifier.showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      body: body,
      title: title,
      payload: payload,
    );
  }
}
