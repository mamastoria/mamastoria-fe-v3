import 'package:freezed_annotation/freezed_annotation.dart';

part 'validation_error_response.freezed.dart';

@freezed
abstract class ValidationErrorResponse with _$ValidationErrorResponse {
  const factory ValidationErrorResponse({
    String? code,
    @Default("") String message,
    @Default({}) Map<String, dynamic> data,
  }) = _ValidationErrorResponse;

  factory ValidationErrorResponse.fromJson(Map<String, dynamic> json) {
    // Handle "detail" field from API errors
    if (json.containsKey('detail')) {
      String detail = (json['detail'] as String?) ?? "";
      // Handle null or unclear detail messages
      if (detail.isEmpty || detail == "null" || detail.toLowerCase().contains("detail auth null")) {
        detail = "Gagal login. Silakan periksa nomor telepon dan kata sandi Anda.";
      }
      return ValidationErrorResponse(
        message: detail,
        data: json['data'] as Map<String, dynamic>? ?? const {},
        code: json['code'] as String?,
      );
    }
    // Default parsing
    String message = json['message'] as String? ?? "";
    if (message.isEmpty || message == "null" || message.toLowerCase().contains("detail auth null")) {
      message = "Gagal login. Silakan periksa nomor telepon dan kata sandi Anda.";
    }
    return ValidationErrorResponse(
      code: json['code'] as String?,
      message: message,
      data: json['data'] as Map<String, dynamic>? ?? const {},
    );
  }
}
