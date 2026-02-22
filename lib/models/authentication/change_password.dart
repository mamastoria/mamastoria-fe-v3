import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_password.freezed.dart';
part 'change_password.g.dart';

@freezed
abstract class ChangePasswordBody with _$ChangePasswordBody {
  @JsonSerializable(fieldRename: FieldRename.snake, createJsonKeys: true)
  const factory ChangePasswordBody({
    String? phoneNumber,
    String? email,
    String? resetToken,
    required String newPassword,
    required String newPasswordConfirmation,
  }) = _ChangePasswordBody;

  factory ChangePasswordBody.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordBodyFromJson(json);
}

typedef ChangePasswordBodyJsonKeys = _$ChangePasswordBodyJsonKeys;
