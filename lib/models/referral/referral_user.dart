import 'package:freezed_annotation/freezed_annotation.dart';

part 'referral_user.freezed.dart';
part 'referral_user.g.dart';

@freezed
abstract class ReferralUser with _$ReferralUser {
  const factory ReferralUser({
    @JsonKey(name: 'id_users') int? id,
    @JsonKey(name: 'full_name') String? fullName,
    String? email,
    @JsonKey(name: 'phone_number') String? phoneNumber,
    @JsonKey(name: 'profile_photo_path') String? profilePhotoPath,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _ReferralUser;

  factory ReferralUser.fromJson(Map<String, dynamic> json) => _$ReferralUserFromJson(json);
}
