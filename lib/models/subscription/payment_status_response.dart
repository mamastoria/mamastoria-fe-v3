import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_status_response.freezed.dart';
part 'payment_status_response.g.dart';

@freezed
abstract class PaymentStatusResponse with _$PaymentStatusResponse {
  const factory PaymentStatusResponse({required String status}) = _PaymentStatusResponse;

  factory PaymentStatusResponse.fromJson(Map<String, dynamic> json) =>
      _$PaymentStatusResponseFromJson(json);
}
