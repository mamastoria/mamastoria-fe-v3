import 'package:dio/dio.dart' hide Headers;
import 'package:mama_story_flutter/models/authentication/auth.dart';
import 'package:mama_story_flutter/models/authentication/login.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/models/services/dio_option.dart';
import 'package:mama_story_flutter/providers/service/authless_api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository.g.dart';

@RestApi(baseUrl: '/api/v1/auth/')
abstract class AuthRepository {
  factory AuthRepository(Dio dio) = _AuthRepository;

  @ExtraDioOption(allowErrorSnack: false)
  @POST('login')
  Future<BaseResponse<Auth>> login(@Body() LoginBody body);

  @ExtraDioOption(allowErrorSnack: false)
  @POST('dev-login')
  Future<BaseResponse<Auth>> devLogin(@Body() Map<String, dynamic> body);

  @ExtraDioOption(allowErrorSnack: false)
  @POST('google/verify-token')
  Future<BaseResponse<Auth>> googleCallback(@Body() Map<String, dynamic> body);

  @ExtraDioOption(allowErrorSnack: false)
  @POST('google/dev-verify-token')
  Future<BaseResponse<Auth>> devGoogleCallback(@Body() Map<String, dynamic> body);

  @ExtraDioOption(allowErrorSnack: false)
  @POST('logout')
  Future<void> logout({@Body() required Auth body, @Header("Authorization") required String token});

  @POST('refresh')
  Future<BaseResponse<Auth>> refresh(@Body() Map<String, dynamic> body);

  @POST('user/update-fcm-token')
  Future<BaseResponse> updateFcmToken({
    @Field('fcm_token') required String fcmToken,
    @Header("Authorization") required String bearerToken,
  });

  @POST('user/update-kredit')
  Future<BaseResponse> updateCredit({
    @Body() required Map<String, dynamic> body,
    @Header("Authorization") required String bearerToken,
  });

  @POST('register')
  Future<BaseResponse<Auth>> register(@Body() Map<String, dynamic> body);

  @POST('verify')
  Future<BaseResponse> verifyOtp(@Body() Map<String, dynamic> body);

  @POST('resend-verification')
  Future<BaseResponse> resendVerification(@Body() Map<String, dynamic> body);

  @POST('check-email')
  Future<dynamic> checkEmail(@Body() Map<String, dynamic> body);
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final dio = ref.watch(authlessApiClientProvider);
  return AuthRepository(dio);
}
