import 'package:freezed_annotation/freezed_annotation.dart';

part 'comic_publish.freezed.dart';
part 'comic_publish.g.dart';

@freezed
abstract class ComicPublishBody with _$ComicPublishBody {
  @JsonSerializable(createJsonKeys: true)
  const factory ComicPublishBody({required String title, required String description}) =
      _ComicPublishBody;

  factory ComicPublishBody.fromJson(Map<String, dynamic> json) => _$ComicPublishBodyFromJson(json);
}

typedef ComicPublishBodyJsonKeys = _$ComicPublishBodyJsonKeys;
