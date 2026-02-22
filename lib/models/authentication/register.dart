import 'package:freezed_annotation/freezed_annotation.dart';

part 'register.freezed.dart';
part 'register.g.dart';

typedef RegisterBodyJsonKeys = _$RegisterBodyJsonKeys;

@freezed
abstract class RegisterBody with _$RegisterBody {
  @JsonSerializable(fieldRename: FieldRename.snake, createJsonKeys: true, explicitToJson: true)
  const factory RegisterBody({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String passwordConfirmation,
    String? referralCode,
    String? language,
  }) = _RegisterBody;

  factory RegisterBody.fromJson(Map<String, dynamic> json) => _$RegisterBodyFromJson(json);
}

@freezed
abstract class RegisterData with _$RegisterData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory RegisterData({int? userId, String? phoneNumber}) = _RegisterData;

  factory RegisterData.fromJson(Map<String, dynamic> json) => _$RegisterDataFromJson(json);
}
