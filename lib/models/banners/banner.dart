import 'package:freezed_annotation/freezed_annotation.dart';

part 'banner.freezed.dart';
part 'banner.g.dart';

@freezed
abstract class Banner with _$Banner {
  const factory Banner({
    BannerType? type,
    int? comicId,
    String? title,
    String? coverUrl,
    String? synopsis,
    List<String>? genre,
    int? totalLikes,
    int? totalViews,
    bool? isPinned,
    int? id,
    String? slug,
    String? imageUrl,
    String? targetUrl,
    String? description,
  }) = _Banner;

  factory Banner.fromJson(Map<String, dynamic> json) => _$BannerFromJson(json);
}

@JsonEnum(alwaysCreate: true)
enum BannerType { comic, banner }
