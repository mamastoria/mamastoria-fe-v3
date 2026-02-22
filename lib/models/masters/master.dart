import 'package:freezed_annotation/freezed_annotation.dart';

part 'master.freezed.dart';
part 'master.g.dart';

@freezed
abstract class Master with _$Master {
  const Master._();

  const factory Master({
    int? id,
    String? key,
    String? name,
    String? imageUrl,
    String? description,
  }) = _Master;

  String get validKey => key ?? id?.toString() ?? "";

  factory Master.fromJson(Map<String, dynamic> json) => _$MasterFromJson(json);
}
