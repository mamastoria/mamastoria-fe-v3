import 'package:freezed_annotation/freezed_annotation.dart';

part 'comic_attribute.freezed.dart';
part 'comic_attribute.g.dart';

@freezed
abstract class ComicAttributeBody with _$ComicAttributeBody {
  @JsonSerializable(includeIfNull: false)
  const factory ComicAttributeBody({
    String? style,
    List<String>? genre,
    int? pageCount,
    List<String>? backgroundKeys,
    String? characterKey,
  }) = _ComicAttributeBody;

  factory ComicAttributeBody.fromJson(Map<String, dynamic> json) =>
      _$ComicAttributeBodyFromJson(json);
}

@freezed
abstract class EditDraftTextBody with _$EditDraftTextBody {
  const factory EditDraftTextBody({required String summary}) = _EditDraftTextBody;

  factory EditDraftTextBody.fromJson(Map<String, dynamic> json) =>
      _$EditDraftTextBodyFromJson(json);

  Map<String, dynamic> toJson();
}

@freezed
abstract class EditCharacterBody with _$EditCharacterBody {
  const factory EditCharacterBody({required String characterKey}) = _EditCharacterBody;

  factory EditCharacterBody.fromJson(Map<String, dynamic> json) =>
      _$EditCharacterBodyFromJson(json);

  Map<String, dynamic> toJson();
}

@freezed
abstract class EditBackgroundsBody with _$EditBackgroundsBody {
  const factory EditBackgroundsBody({required List<String> backgroundKeys}) = _EditBackgroundsBody;

  factory EditBackgroundsBody.fromJson(Map<String, dynamic> json) =>
      _$EditBackgroundsBodyFromJson(json);

  Map<String, dynamic> toJson();
}
