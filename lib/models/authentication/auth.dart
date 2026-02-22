import 'package:firebase_messaging/firebase_messaging.dart' show RemoteMessage;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'auth.freezed.dart';
part 'auth.g.dart';

@freezed
abstract class Authenticated with _$Authenticated {
  const factory Authenticated({@Default(false) bool isAuthenticated, RemoteMessage? message}) =
      _Authenticated;
}

// Helper functions to extractor tokens from either root or nested 'tokens' object
Object? _readAccessToken(Map json, String key) {
  if (json.containsKey('access_token')) return json['access_token'];
  if (json['tokens'] is Map) return json['tokens']['access_token'];
  return null;
}

Object? _readRefreshToken(Map json, String key) {
  if (json.containsKey('refresh_token')) return json['refresh_token'];
  if (json['tokens'] is Map) return json['tokens']['refresh_token'];
  return null;
}

@freezed
abstract class Auth with _$Auth {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Auth({
    @JsonKey(readValue: _readAccessToken) String? accessToken,
    @JsonKey(readValue: _readRefreshToken) String? refreshToken,
    DateTime? expiresAt,
    User? user,
  }) = _Auth;

  factory Auth.fromJson(Map<String, dynamic> json) => _$AuthFromJson(json);
}

@freezed
abstract class User with _$User {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory User({
    int? idUsers,
    String? fullName,
    String? username,
    dynamic email,
    String? phoneNumber,
    String? referralCodeId,
    dynamic referralsFor,
    bool? isVerified,
    DateTime? lastVerificationSentAt,
    String? region,
    String? city,
    String? timezone,
    String? role,
    String? loginMethod,
    dynamic externalId,
    @DynamicToDoubleConverter() double? kredit,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default(true) bool watermark,
    // Premium system fields
    @Default(false) bool isPremium,
    @Default(0) int premiumUsesRemaining,
    DateTime? premiumActivatedAt,
    // Sponsor watermark field
    int? sponsorWatermarkId,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
