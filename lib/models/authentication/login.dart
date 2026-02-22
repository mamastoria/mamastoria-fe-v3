import 'package:freezed_annotation/freezed_annotation.dart';

part 'login.freezed.dart';
part 'login.g.dart';

typedef LoginBodyJsonKeys = _$LoginBodyJsonKeys;

@freezed
abstract class LoginBody with _$LoginBody {
  @JsonSerializable(createJsonKeys: true, fieldRename: FieldRename.snake)
  const factory LoginBody({String? phoneNumber, String? password}) = _LoginBody;

  factory LoginBody.fromJson(Map<String, dynamic> json) => _$LoginBodyFromJson(json);
}
