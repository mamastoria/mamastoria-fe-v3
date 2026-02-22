import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/http_method.dart';
import 'package:mama_story_flutter/core/utils/json_helpers.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/models/services/dio_option.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:mama_story_flutter/providers/messages/scaffold_messenger_provider.dart';

class MessengerInterceptor extends Interceptor {
  const MessengerInterceptor(this.ref);

  final Ref ref;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // 1. Handle cancellation silently
    if (err.type == DioExceptionType.cancel) {
      debugPrint("Dio request cancelled silently: ${err.message}");
      // We don't call handler.next(err) here to prevent "Uncaught (in promise)" on web platforms
      // when a request is cancelled during provider disposal.
      return;
    }

    ExtraDioOption? extra;
    String? message;

    try {
      if (err.requestOptions.extra.isNotEmpty) {
        extra = ExtraDioOption.fromJson(err.requestOptions.extra);
      }

      // Skip global error handling for login-related endpoints as they have custom UI handling
      final path = err.requestOptions.path;
      if (path.contains('/login') ||
          path.contains('/google/verify-token') ||
          path.contains('/dev-login')) {
        return handler.next(err);
      }

      final isAllowMessage = extra?.allowErrorSnack ?? err.requestOptions.method != HttpMethod.get;

      if (!isAllowMessage) return handler.next(err);

      if (err.response?.data is! Map<String, dynamic>) return handler.next(err);

      final errorData = BaseResponse.fromJson(err.response!.data, noopFromJson);
      final msg = errorData.message;

      if (msg == null || msg.isEmpty || errorData.data != null) return handler.next(err);

      message = msg;
    } catch (e) {
      final locale = ref.read(localeProvider);
      debugPrint("MessengerInterceptor onError error : ${e.toString()}");

      final t = lookupAppLocalizations(locale.value ?? const Locale("en"));
      message = t.errorGeneral;
    }

    final scaffold = ref.read(scaffoldMessengerProvider.notifier);

    scaffold.remove();
    scaffold.show(message);

    return handler.next(err);
  }
}
