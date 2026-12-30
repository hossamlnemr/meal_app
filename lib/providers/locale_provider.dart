import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_provider.dart';
import '../l10n/translations.dart';

/// اللغة الافتراضية عربي (ar_EG) عند أول تشغيل، والإنجليزية
/// متاحة من القائمة الجانبية. الاختيار يُحفظ في SharedPreferences
/// ويُستعاد عند كل تشغيل؛ أي قيمة محفوظة غير صالحة ترجع للعربي.
class LocaleNotifier extends StateNotifier<String> {
  LocaleNotifier(this._prefs) : super('ar') {
    _loadLocale();
  }

  final SharedPreferences _prefs;

  void _loadLocale() {
    final saved = _prefs.getString('locale');
    state = (saved == 'ar' || saved == 'en') ? saved! : 'ar';
  }

  void setLocale(String locale) {
    if (locale != 'ar' && locale != 'en') return;
    state = locale;
    _prefs.setString('locale', state);
  }

  void toggleLocale() => setLocale(state == 'ar' ? 'en' : 'ar');

  bool get isArabic => state == 'ar';
}

final localeProvider = StateNotifierProvider<LocaleNotifier, String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocaleNotifier(prefs);
});

/// Helper function to get translated string (fallback: Arabic, then English)
String tr(String key, WidgetRef ref) {
  final locale = ref.watch(localeProvider);
  return translations[key]?[locale] ??
      translations[key]?['ar'] ??
      translations[key]?['en'] ??
      key;
}

/// Helper for use inside build methods without WidgetRef
String trWithLocale(String key, String locale) {
  return translations[key]?[locale] ??
      translations[key]?['ar'] ??
      translations[key]?['en'] ??
      key;
}

/// اسم فئة الواجهة (c1..c6) بلغة التطبيق الحالية.
String categoryTitle(String categoryId, String locale) {
  const keys = {
    'c1': 'breakfast',
    'c2': 'lunch',
    'c3': 'dinner',
    'c4': 'snack',
    'c5': 'desserts',
    'c6': 'drinks',
    'healthy': 'healthy',
    'bakery': 'bakery',
  };
  final key = keys[categoryId];
  return key == null ? categoryId : trWithLocale(key, locale);
}
