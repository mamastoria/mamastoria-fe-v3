typedef FromJson<T> = T Function(Map<String, dynamic> json);

T Function(Object?) withFromJson<T>(FromJson<T> fromJson) => (Object? json) {
  if (json is! Map<String, dynamic>) {
    throw ArgumentError('Expected Map<String, dynamic> but got ${json.runtimeType}');
  }

  return fromJson(json);
};

T? noopFromJson<T>(Object? _) => null;

Object? noopToJson<T>(T? _) => null;
