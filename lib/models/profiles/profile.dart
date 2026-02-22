import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
abstract class ProfileData with _$ProfileData {
  @JsonSerializable(createJsonKeys: true, includeIfNull: false, fieldRename: FieldRename.snake)
  const factory ProfileData({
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
    DateTime? createdAt,
    DateTime? updatedAt,
    int? publishQuota,
    @DynamicToDoubleConverter() double? kredit,
    @DynamicToDoubleConverter() double? balance,
    String? profilePhotoPath,
    dynamic previousRating,
    String? previousRatingName,
    dynamic referralCode,
    @Default(true) bool watermark,
    // Premium system fields
    @Default(false) bool isPremium,
    @Default(0) int premiumUsesRemaining,
    DateTime? premiumActivatedAt,
    // Sponsor watermark field
    int? sponsorWatermarkId,
  }) = _ProfileData;

  factory ProfileData.fromJson(Map<String, dynamic> json) => _$ProfileDataFromJson(json);

  Map<String, dynamic> toJson();
}

typedef ProfileDataJsonKeys = _$ProfileDataJsonKeys;
