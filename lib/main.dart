import 'dart:developer' as developer;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/theme_provider.dart';
import 'services/app_localizations.dart';
import 'repositories/places_repository.dart';
import 'repositories/bookings_repository.dart';
import 'services/favorites_manager.dart';
import 'screens/splash_screen.dart';
// LanguageProvider is in app_localizations.dart already imported

void main() async {
  if (kDebugMode) {
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && shouldPrintMessage(message)) {
        developer.log(message, name: 'Flutter');
      }
    };
  }

  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase Auth initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }

  runApp(const MyApp());
}

bool shouldPrintMessage(String message) {
  final unwantedPatterns = [
    'EGL_emulation',
    'app_time_stats',
    'D/EGL',
    'I/OpenGLRenderer',
    'I/Choreographer',
    'I/Gralloc4',
    'I/vndksupport',
    'W/Gralloc4',
  ];

  for (var pattern in unwantedPatterns) {
    if (message.contains(pattern)) return false;
  }
  return true;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ✅ AuthService أولاً وأهم
        ChangeNotifierProvider(create: (_) => AuthService()),

        // باقي Providers
        ChangeNotifierProvider(create: (_) => PlacesRepository()),
        ChangeNotifierProvider(create: (_) => BookingsRepository()),
        ChangeNotifierProvider(create: (_) => FavoritesManager()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, _) {
          return MaterialApp(
            title: 'iTravel Egypt',
            theme: themeProvider.isDarkMode
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            locale: languageProvider.currentLocale,
            supportedLocales: const [Locale('en', 'US'), Locale('ar', 'EG')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            debugShowCheckedModeBanner: false,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
