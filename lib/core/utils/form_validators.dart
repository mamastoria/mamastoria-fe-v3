abstract class FormValidators {
  const FormValidators._();

  static String? matchWithField(
    String? val, {
    required Map<String, dynamic>? fields,
    required String field,
    required String errorText,
  }) {
    final password = fields?[field]?.value;

    if (val != password) return errorText;

    return null;
  }
}
