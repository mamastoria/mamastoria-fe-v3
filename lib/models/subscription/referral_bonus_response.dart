import 'package:freezed_annotation/freezed_annotation.dart';

part 'referral_bonus_response.freezed.dart';
part 'referral_bonus_response.g.dart';

@freezed
abstract class ReferralBonusResponse with _$ReferralBonusResponse {
  const factory ReferralBonusResponse({
    required bool data,
    String? message,
    @JsonKey(name: 'referrer_id') int? referrerId,
  }) = _ReferralBonusResponse;

  factory ReferralBonusResponse.fromJson(Map<String, dynamic> json) =>
      _$ReferralBonusResponseFromJson(json);
}
