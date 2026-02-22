import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:retrofit/retrofit.dart';

part 'dio_option.freezed.dart';
part 'dio_option.g.dart';

@Freezed(copyWith: false)
@JsonSerializable()
class ExtraDioOption extends TypedExtras with _$ExtraDioOption {
  const ExtraDioOption({this.allowErrorSnack});

  @override
  final bool? allowErrorSnack;

  factory ExtraDioOption.fromJson(Map<String, dynamic> json) => _$ExtraDioOptionFromJson(json);

  Map<String, dynamic> toJson() => _$ExtraDioOptionToJson(this);
}
