import 'package:dio/dio.dart';
import 'package:mama_story_flutter/core/config/dio_config.dart';
import 'package:mama_story_flutter/core/service/messenger_interceptor.dart';
import 'package:mama_story_flutter/models/services/custom_headers.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'authless_api_client_provider.g.dart';

@Riverpod(keepAlive: true)
Dio authlessApiClient(Ref ref) {
  final locale = ref.watch(localeProvider);

  final dio = Dio(
    baseOptions.copyWith(
      headers: CustomHeaders(acceptLanguage: locale.value?.languageCode).toJson(),
    ),
  );

  // LogInterceptor removed to reduce console noise
  dio.interceptors.add(MessengerInterceptor(ref));

  return dio;
}
