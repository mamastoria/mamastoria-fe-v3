import 'package:flutter/material.dart' show Locale; // Re-saved to trigger build
import 'package:flutter/widgets.dart';
import 'package:mama_story_flutter/core/storages/locale_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_provider.g.dart';

@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Future<Locale?> build() async {
    final locale = await LocaleStorage.getLocale();

    if (locale == null) return const Locale('id');

    return Locale(locale);
  }

  Future<void> changeLocale(String code) async {
    await LocaleStorage.setLocale(code);

    if (state.value?.languageCode == code) return;

    state = AsyncData(Locale(code));
  }
}

/// Provider to check if initial language selection is needed
/// Returns true if locale has not been set yet (first app launch)
@Riverpod(keepAlive: true)
Future<bool> needsInitialLanguageSelection(Ref ref) async {
  final locale = await LocaleStorage.getLocale();
  return locale == null;
}
