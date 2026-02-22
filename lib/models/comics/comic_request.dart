import 'package:freezed_annotation/freezed_annotation.dart';

part 'comic_request.freezed.dart';
part 'comic_request.g.dart';

@freezed
abstract class ComicRequest with _$ComicRequest {
  const factory ComicRequest({
    int? id,
    String? title,
    String? description,
    String? status,
    @JsonKey(name: 'recipient_name') String? recipientName,
    @JsonKey(name: 'phone_number') String? phoneNumber,
    @JsonKey(name: 'shipping_address') String? shippingAddress,
    String? notes,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
  }) = _ComicRequest;

  factory ComicRequest.fromJson(Map<String, dynamic> json) => _$ComicRequestFromJson(json);
}
