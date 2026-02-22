import 'package:freezed_annotation/freezed_annotation.dart';

part 'pair.freezed.dart';
part 'pair.g.dart';

@Freezed(genericArgumentFactories: true)
abstract class Pair<T> with _$Pair<T> {
  const factory Pair({required String label, required T value}) = _Pair<T>;

  factory Pair.fromJson(Map<String, dynamic> json, T Function(Object?) fromJsonT) =>
      _$PairFromJson(json, fromJsonT);
}
