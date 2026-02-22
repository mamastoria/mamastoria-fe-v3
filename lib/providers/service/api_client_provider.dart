import 'package:dio/dio.dart';
import 'package:mama_story_flutter/core/config/dio_config.dart';
import 'package:mama_story_flutter/core/service/auth_interceptors.dart';
import 'package:mama_story_flutter/core/service/messenger_interceptor.dart';
import 'package:mama_story_flutter/models/services/custom_headers.dart';

import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client_provider.g.dart';

@Riverpod(keepAlive: true)
Dio apiClient(Ref ref) {
  final locale = ref.watch(localeProvider);
  // Remove direct auth watch to prevent circular dependency
  // Authentication token is handled dynamically by AuthInterceptor or TokenStorage reads

  final headers = CustomHeaders(
    // authorization: handled by interceptor
    acceptLanguage: locale.value?.languageCode,

    // TODO: Remove on prod
    ngrokSkipBrowserWarning: true,
  );

  final dio = Dio(baseOptions.copyWith(headers: headers.toJson()));

  // LogInterceptor removed to reduce console noise
  dio.interceptors.addAll([AuthInterceptor(ref), MessengerInterceptor(ref)]);

  return dio;
}
