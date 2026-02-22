import 'package:flutter_form_builder/flutter_form_builder.dart';

extension FormBuilderFieldsExtension on FormBuilderFields {
  void validateErrorByResponseData(Map<String, dynamic> errors) {
    if (errors.isEmpty) return;

    final keys = errors.keys.toList(growable: false);
    final lastIndex = keys.length - 1;

    for (int i = 0; i <= lastIndex; i++) {
      final key = keys[i];
      final messages = errors[key];

      if (messages == null || messages.isEmpty) continue;

      this[key]?.invalidate(messages.first, shouldFocus: i == lastIndex);
    }
  }
}
