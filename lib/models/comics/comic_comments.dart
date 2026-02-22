import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';

part 'comic_comments.freezed.dart';
part 'comic_comments.g.dart';

@freezed
abstract class ComicCommentsData with _$ComicCommentsData {
  const factory ComicCommentsData({
    @JsonKey(name: 'total_comments') @Default(0) int totalComments,
    @SafeListConverter<Comment>() @Default([]) List<Comment> comments,
  }) = _ComicCommentsData;

  factory ComicCommentsData.fromJson(Map<String, dynamic> json) =>
      _$ComicCommentsDataFromJson(json);
}

@freezed
abstract class ComicCommentsBody with _$ComicCommentsBody {
  const factory ComicCommentsBody({
    @JsonKey(name: 'content') String? comment,
    int? rating,
    @JsonKey(name: 'parent_id') int? parentId,
  }) = _ComicCommentsBody;

  factory ComicCommentsBody.fromJson(Map<String, dynamic> json) =>
      _$ComicCommentsBodyFromJson(json);
}

@freezed
abstract class Comment with _$Comment {
  const factory Comment({
    int? id,
    @JsonKey(name: 'comic_id') int? comicId,
    @JsonKey(name: 'user_id') int? userId,
    @JsonKey(name: 'content') String? comment,
    int? rating,
    @JsonKey(name: 'parent_id') int? parentId,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    User? user,
    @SafeListConverter<Comment>() @Default([]) List<Comment> replies,
  }) = _Comment;

  factory Comment.fromJson(Map<String, dynamic> json) => _$CommentFromJson(json);
}

@freezed
abstract class User with _$User {
  const factory User({
    @JsonKey(name: 'id_users') int? idUsers,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'profile_photo_path') String? profilePhotoPath,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
