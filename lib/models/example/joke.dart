import 'package:json_annotation/json_annotation.dart';

part 'joke.g.dart';

@JsonSerializable()
class Joke {
  Joke({required this.type, required this.setup, required this.punchline, required this.id});

  final String? type;
  final String? setup;
  final String? punchline;
  final int? id;

  factory Joke.fromJson(Map<String, dynamic> json) => _$JokeFromJson(json);

  Map<String, dynamic> toJson() => _$JokeToJson(this);
}
