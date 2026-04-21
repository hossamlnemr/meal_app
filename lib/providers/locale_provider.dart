import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_provider.dart';
import '../l10n/translations.dart';

class LocaleNotifier extends StateNotifier<String> {
  LocaleNotifier(this._prefs) : super('en') {
    _loadLocale();
  }

  final SharedPreferences _prefs;

  void _loadLocale() {
    state = _prefs.getString('locale') ?? 'en';
  }

  void toggleLocale() {
    state = state == 'en' ? 'ar' : 'en';
    _prefs.setString('locale', state);
  }

  bool get isArabic => state == 'ar';
}

final localeProvider = StateNotifierProvider<LocaleNotifier, String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocaleNotifier(prefs);
});

/// Helper function to get translated string
String tr(String key, WidgetRef ref) {
  final locale = ref.watch(localeProvider);
  return translations[key]?[locale] ?? translations[key]?['en'] ?? key;
}

/// Helper for use inside build methods without WidgetRef
String trWithLocale(String key, String locale) {
  return translations[key]?[locale] ?? translations[key]?['en'] ?? key;
}
