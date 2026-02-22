import 'package:freezed_annotation/freezed_annotation.dart';

part 'withdrawal.freezed.dart';
part 'withdrawal.g.dart';

@freezed
abstract class Withdrawal with _$Withdrawal {
  const factory Withdrawal({
    int? id,
    @JsonKey(name: 'id_user') int? userId,
    int? amount,
    String? status,
    @JsonKey(name: 'bank_name') String? bankName,
    @JsonKey(name: 'account_number') String? accountNumber,
    @JsonKey(name: 'account_name') String? accountName,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Withdrawal;

  factory Withdrawal.fromJson(Map<String, dynamic> json) => _$WithdrawalFromJson(json);
}
