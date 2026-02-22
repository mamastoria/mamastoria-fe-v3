import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';
import 'package:mama_story_flutter/models/subscription/payment_history.dart';

part 'payment_history_data.freezed.dart';
part 'payment_history_data.g.dart';

@freezed
abstract class PaymentHistoryData with _$PaymentHistoryData {
  @JsonSerializable(explicitToJson: true)
  const factory PaymentHistoryData({
    @Default([]) List<PaymentHistory> history,
    @PaginationConverter() Pagination? pagination,
  }) = _PaymentHistoryData;

  factory PaymentHistoryData.fromJson(Map<String, dynamic> json) =>
      _$PaymentHistoryDataFromJson(json);
}
