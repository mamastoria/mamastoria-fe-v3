import 'package:freezed_annotation/freezed_annotation.dart';

part 'verification_code.freezed.dart';
part 'verification_code.g.dart';

@freezed
abstract class VerifyItem with _$VerifyItem {
  const factory VerifyItem({
    String? phoneNumber,
    String? email,
    required String verifyUrl,
    required String resendUrl,
    required String redirectUrl,
  }) = _VerifyItem;

  factory VerifyItem.fromJson(Map<String, dynamic> json) => _$VerifyItemFromJson(json);
}

@freezed
abstract class VerifyCodeBody with _$VerifyCodeBody {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory VerifyCodeBody({
    String? phoneNumber,
    String? email,
    required String verificationCode,
  }) = _VerifyCodeBody;

  factory VerifyCodeBody.fromJson(Map<String, dynamic> json) => _$VerifyCodeBodyFromJson(json);
}

@freezed
abstract class SendVerificationCodeBody with _$SendVerificationCodeBody {
  @JsonSerializable(fieldRename: FieldRename.snake, createJsonKeys: true)
  const factory SendVerificationCodeBody({String? phoneNumber, String? email}) =
      _SendVerificationCodeBody;

  factory SendVerificationCodeBody.fromJson(Map<String, dynamic> json) =>
      _$SendVerificationCodeBodyFromJson(json);
}

typedef SendVerificationCodeBodyJsonKeys = _$SendVerificationCodeBodyJsonKeys;
