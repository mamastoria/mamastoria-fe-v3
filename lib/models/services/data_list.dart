import 'package:freezed_annotation/freezed_annotation.dart';

part 'data_list.freezed.dart';
part 'data_list.g.dart';

@Freezed(genericArgumentFactories: true)
abstract class DataList<T> with _$DataList<T> {
  const factory DataList({@JsonKey(name: "data") required List<T> list}) = _DataList<T>;

  factory DataList.fromJson(Map<String, dynamic> json, T Function(Object?) fromJsonT) =>
      _$DataListFromJson(json, fromJsonT);
}
