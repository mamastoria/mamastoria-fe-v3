import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

/// Overrides the default FormBuilderLocalizationsImplEn class for English localizations.
class OverrideFormBuilderLocalizationsId extends FormBuilderLocalizationsImplId {
  /// Constructor for the override class.
  OverrideFormBuilderLocalizationsId();

  /// The delegate for the override class.
  static const LocalizationsDelegate<FormBuilderLocalizationsImpl> delegate =
      _LocalizationsDelegate();

  /// The list of supported locales for the override class.
  static const List<Locale> supportedLocales = <Locale>[Locale('id')];

  @override
  String minLengthErrorText(int minLength) {
    return 'Minimal $minLength karakter.';
  }
}

class _LocalizationsDelegate extends LocalizationsDelegate<FormBuilderLocalizationsImpl> {
  const _LocalizationsDelegate();

  @override
  Future<FormBuilderLocalizationsImpl> load(Locale locale) {
    final OverrideFormBuilderLocalizationsId instance = OverrideFormBuilderLocalizationsId();
    // IMPORTANT!! must to invoke setCurrentInstance()
    FormBuilderLocalizations.setCurrentInstance(instance);
    return SynchronousFuture<FormBuilderLocalizationsImpl>(instance);
  }

  @override
  bool isSupported(Locale locale) =>
      OverrideFormBuilderLocalizationsId.supportedLocales.contains(locale);

  @override
  bool shouldReload(_LocalizationsDelegate old) => false;
}
