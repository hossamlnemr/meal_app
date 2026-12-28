import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:meal_app/providers/storage_provider.dart';
import 'package:meal_app/providers/theme_provider.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/screens/onboarding_screen.dart';
import 'screens/tabs_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);

    final isArabic = locale == 'ar';
    // خط عربي (Cairo) عند العربية، وLato عند الإنجليزية.
    final lightText = isArabic
        ? GoogleFonts.cairoTextTheme()
        : GoogleFonts.latoTextTheme();
    final darkText = isArabic
        ? GoogleFonts.cairoTextTheme(
            ThemeData(brightness: Brightness.dark).textTheme)
        : GoogleFonts.latoTextTheme(
            ThemeData(brightness: Brightness.dark).textTheme,
          );

    return MaterialApp(
      // الافتراضي عربي مصري؛ الإنجليزية متاحة من القائمة الجانبية.
      onGenerateTitle: (context) => trWithLocale('app_title', locale),
      themeMode: themeMode,
      locale: isArabic ? const Locale('ar', 'EG') : const Locale('en', 'US'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.light,
          seedColor: const Color.fromARGB(255, 202, 9, 183),
        ),
        useMaterial3: true,
        textTheme: lightText,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color.fromARGB(255, 202, 9, 183),
        ),
        useMaterial3: true,
        textTheme: darkText,
      ),
      debugShowCheckedModeBanner: false,
      routes: {
        '/home': (context) => const TapsScreen(),
      },
      home: _buildHome(ref),
    );
  }

  Widget _buildHome(WidgetRef ref) {
    final prefs = ref.read(sharedPreferencesProvider);
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;

    if (onboardingComplete) {
      return const TapsScreen();
    } else {
      return const OnboardingScreen();
    }
  }
}
