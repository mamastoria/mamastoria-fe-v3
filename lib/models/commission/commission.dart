import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'commission.freezed.dart';
part 'commission.g.dart';

@freezed
abstract class Commission with _$Commission {
  const factory Commission({
    int? id,
    @JsonKey(name: 'kredit') @DynamicToDoubleConverter() double? amount,
    @JsonKey(name: 'keterangan') String? title,
    String? status, // Not present in API response sample, keep optional
    @JsonKey(name: 'id_user') int? idUser,
    String? type,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Commission;

  factory Commission.fromJson(Map<String, dynamic> json) => _$CommissionFromJson(json);
}

@freezed
abstract class CommissionResponse with _$CommissionResponse {
  const factory CommissionResponse({
    @Default(true) bool ok,
    @Default([]) List<Commission> data,
    @JsonKey(name: 'total_commission') @DynamicToDoubleConverter() double? totalCommission,
  }) = _CommissionResponse;

  factory CommissionResponse.fromJson(Map<String, dynamic> json) =>
      _$CommissionResponseFromJson(json);
}
