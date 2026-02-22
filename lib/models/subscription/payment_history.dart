import 'package:mama_story_flutter/core/utils/json_converters.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_history.freezed.dart';
part 'payment_history.g.dart';

@freezed
abstract class PaymentHistory with _$PaymentHistory {
  const factory PaymentHistory({
    required int id,
    @JsonKey(name: 'user_id') int? userId,
    @JsonKey(name: 'subscription_id') int? subscriptionId,
    @JsonKey(name: 'invoice_number') String? invoiceNumber,
    @DynamicToDoubleConverter() double? amount,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    String? status,
    @JsonKey(name: 'payment_url') String? paymentUrl,
    @JsonKey(name: 'doku_order_id') String? dokuOrderId,
    @JsonKey(name: 'doku_response') Map<String, dynamic>? dokuResponse,
    @JsonKey(name: 'type_transaction') String? typeTransaction,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    // Additional fields from join/relation
    @JsonKey(name: 'package_name') String? packageName,
    @JsonKey(name: 'package_quota') int? packageQuota,
    @JsonKey(name: 'external_id') String? externalId,
  }) = _PaymentHistory;

  factory PaymentHistory.fromJson(Map<String, dynamic> json) => _$PaymentHistoryFromJson(json);
}
