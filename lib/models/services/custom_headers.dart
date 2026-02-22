import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'custom_headers.freezed.dart';
part 'custom_headers.g.dart';

@freezed
abstract class CustomHeaders with _$CustomHeaders {
  @JsonSerializable(includeIfNull: false, fieldRename: FieldRename.kebab, createJsonKeys: true)
  const factory CustomHeaders({
    @BearerTokenConverter() String? authorization,
    String? acceptLanguage,
    String? contentType,
    bool? ngrokSkipBrowserWarning,
  }) = _CustomHeaders;

  factory CustomHeaders.fromJson(Map<String, dynamic> json) => _$CustomHeadersFromJson(json);
}
