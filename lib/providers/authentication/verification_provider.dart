import 'package:dio/dio.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/core/utils/json_helpers.dart';
import 'package:mama_story_flutter/models/authentication/verification_code.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/authless_api_client_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'verification_provider.g.dart';

@riverpod
class VerificationNotifier extends _$VerificationNotifier {
  static final sendVerificationCodeMutation = Mutation();
  static final verifyCodeMutation = Mutation();

  @override
  Object build() => throw UnimplementedError("Notifier Only");

  Future sendCode(SendVerificationCodeBody body, {String url = 'auth/resend-verification'}) async {
    final dio = ref.read(authlessApiClientProvider);

    final response = await dio.post(url, data: body.toJson());
    return BaseResponse.fromJson(response.data, noopFromJson);
  }

  Future verifyCode(
    VerifyCodeBody body, {
    String url = 'auth/verify',
    Map<String, dynamic>? extra,
  }) async {
    final dio = ref.read(authlessApiClientProvider);

    final data = body.toJson();
    if (url.contains('password/verify-reset-token')) {
      data['reset_token'] = data['verification_code'];
      data.remove('verification_code');
    }

    final response = await dio.post(
      url,
      data: data,
      options: extra != null ? Options(extra: extra) : null,
    );
    return BaseResponse.fromJson(response.data, noopFromJson);
  }
}
