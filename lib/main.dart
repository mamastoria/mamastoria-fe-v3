import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:mama_story_flutter/core/config/theme.dart';
import 'package:mama_story_flutter/firebase_options.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/l10n/override_form_builder_localizations_id.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:mama_story_flutter/providers/messages/scaffold_messenger_provider.dart';
import 'package:mama_story_flutter/providers/messages/notification_provider.dart';
import 'package:mama_story_flutter/providers/googles/firebase_messaging_provider.dart';
import 'package:mama_story_flutter/providers/messages/unread_notification_provider.dart';
import 'package:mama_story_flutter/providers/service/router_config_provider.dart';
import 'package:mama_story_flutter/core/storages/locale_storage.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';

import 'package:flutter/foundation.dart'; // Add kIsWeb
import 'package:flutter_downloader/flutter_downloader.dart'; // Add this import

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // If the message contains a notification payload, Android handles it automatically.
  final notification = message.notification;
  if (notification != null) {
      return; 
  }
  
  // If message IS data-only, try to construct a notification from data
  final data = message.data;
  if (data.isNotEmpty && (data.containsKey('title') || data.containsKey('message') || data.containsKey('type'))) {
     final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
     
     const AndroidInitializationSettings androidInitSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
     );
     const InitializationSettings initSettings = InitializationSettings(
       android: androidInitSettings,
     );
     await flutterLocalNotificationsPlugin.initialize(initSettings);

     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'mama_storia_channel_custom_sound',
        'Mama Storia Notifications',
        channelDescription: 'Notifications with custom sound',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('notif'), 
      );
      
      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidDetails,
      );

      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      // LOCALIZATION LOGIC for background
      final storedLocale = await LocaleStorage.getLocale() ?? 'id';
      
      String title = data['title'] ?? 'Notifikasi Baru';
      String body = data['message'] ?? data['body'] ?? '';

      // Try to get localized content
      final localized = NotificationMessageService.getLocalizedContent(
        data['type'] ?? '',
        data,
        storedLocale,
        rawTitle: title,
        rawBody: body,
      );

      if (localized != null) {
        title = localized['title'] ?? title;
        body = localized['message'] ?? body;
      }

      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        platformChannelSpecifics,
      );
  }
}

Future main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Flutter Downloader
  if (!kIsWeb) {
    await FlutterDownloader.initialize(
      debug: false,
      ignoreSsl: true,
    );
  }

  // Initialize Firebase Messaging
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {}

  runApp(const ProviderScope(child: MamaStoryApp()));
}

class MamaStoryApp extends ConsumerStatefulWidget {
  const MamaStoryApp({super.key});

  @override
  ConsumerState<MamaStoryApp> createState() => _MamaStoryAppState();
}

class _MamaStoryAppState extends ConsumerState<MamaStoryApp> {
  static const _materialTheme = MaterialTheme();
  static const _localizationsDelegates = [
    ...AppLocalizations.localizationsDelegates,
    OverrideFormBuilderLocalizationsId.delegate,
    FormBuilderLocalizations.delegate,
  ];

  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _isReady = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final routerConfig = ref.watch(routerConfigProvider);
    final locale = ref.watch(localeProvider);
    final scaffoldMessagerKey = ref.watch(scaffoldMessengerProvider);

    // Initialize notification listeners
    ref.watch(notificationProvider);
    ref.watch(firebaseMessagingProvider);

    // Watch for new notifications to trigger popups
    ref.listen(unreadNotificationCountProvider, (previous, next) {
      if (previous?.hasValue != true) return;
      if (!_isReady) return;

      final prevCount = previous?.value ?? 0;
      final nextCount = next.value ?? 0;

      if (nextCount > prevCount) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(notificationProvider.notifier).showNewestNotification();
        });
      }
    });

    return MaterialApp.router(
      localizationsDelegates: _localizationsDelegates,
      locale: locale.value,
      supportedLocales: AppLocalizations.supportedLocales,
      title: 'Mama Storia',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessagerKey,
      theme: _materialTheme.light,
      routerConfig: routerConfig,
    );
  }
}
