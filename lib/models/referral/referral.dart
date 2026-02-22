import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/models/referral/referral_user.dart';

part 'referral.freezed.dart';
part 'referral.g.dart';

@freezed
abstract class Referral with _$Referral {
  const factory Referral({
    int? id,
    @JsonKey(name: 'referrer_id') int? referrerId,
    @JsonKey(name: 'referred_user_id') int? referredUserId,
    @JsonKey(name: 'referral_code') String? referralCode,
    @JsonKey(name: 'referred_user') ReferralUser? referredUser,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Referral;

  factory Referral.fromJson(Map<String, dynamic> json) => _$ReferralFromJson(json);
}
