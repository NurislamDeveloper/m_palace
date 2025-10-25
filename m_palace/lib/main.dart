import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/theme_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/localization_service.dart';
import 'features/splash/presentation/pages/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize localization
  await LocalizationService().initialize();
  
  runApp(const MemoryPalaceApp());
}

class MemoryPalaceApp extends StatelessWidget {
  const MemoryPalaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeBloc()..add(ThemeLoadRequested()),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          AppThemeMode themeMode = AppThemeMode.light;
          if (themeState is ThemeLoaded) {
            themeMode = themeState.currentMode;
          }

          return MaterialApp(
            title: 'Memory Palace',
            theme: AppTheme.getLightTheme(),
            darkTheme: AppTheme.getDarkTheme(),
            themeMode: themeMode == AppThemeMode.light 
                ? ThemeMode.light 
                : ThemeMode.dark,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('ru', ''),
            ],
            locale: Locale(LocalizationService().currentLanguage),
            home: const SplashPage(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
