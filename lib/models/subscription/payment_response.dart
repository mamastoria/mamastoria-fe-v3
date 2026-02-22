import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_response.freezed.dart';
part 'payment_response.g.dart';

@freezed
abstract class PaymentResponse with _$PaymentResponse {
  const factory PaymentResponse({
    // Required fields for payment flow
    @JsonKey(name: 'payment_url') String? paymentUrl,
    @JsonKey(name: 'invoice_number') String? invoiceNumber,

    // Additional fields from backend (optional)
    int? id,
    @JsonKey(name: 'user_id') int? userId,
    @JsonKey(name: 'subscription_id') int? subscriptionId,
    @JsonKey(name: 'amount') dynamic amount,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    String? status,
    @JsonKey(name: 'doku_order_id') String? dokuOrderId,
    @JsonKey(name: 'doku_response') Map<String, dynamic>? dokuResponse,
    @JsonKey(name: 'type_transaction') String? typeTransaction,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _PaymentResponse;

  factory PaymentResponse.fromJson(Map<String, dynamic> json) => _$PaymentResponseFromJson(json);
}
