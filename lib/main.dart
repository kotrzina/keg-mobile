import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: PubDashboardApp(),
    ),
  );
}

class PubDashboardApp extends StatelessWidget {
  const PubDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pub Dashboard',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('cs'),
        Locale('en'),
      ],
      locale: const Locale('cs'),
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFF59E0B),
          onPrimary: Colors.white,
          secondary: Color(0xFF10B981),
          onSecondary: Colors.white,
          tertiary: Color(0xFF0EA5E9),
          onTertiary: Colors.white,
          error: Color(0xFFEF4444),
          onError: Colors.white,
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF1C1917),
          onSurfaceVariant: Color(0xFF57534E),
          surfaceContainerHighest: Color(0xFFF5F5F4),
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: const Color(0xFF1C1917).withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF1C1917),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAFAF9),
      ),
      darkTheme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFBBF24),
          onPrimary: Color(0xFF1C1917),
          secondary: Color(0xFF34D399),
          onSecondary: Color(0xFF1C1917),
          tertiary: Color(0xFF38BDF8),
          onTertiary: Color(0xFF1C1917),
          error: Color(0xFFF87171),
          onError: Color(0xFF1C1917),
          surface: Color(0xFF1C1917),
          onSurface: Color(0xFFFAFAF9),
          onSurfaceVariant: Color(0xFFD6D3D1),
          surfaceContainerHighest: Color(0xFF292524),
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: const Color(0xFFFAFAF9).withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          color: const Color(0xFF1C1917),
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFFFAFAF9),
        ),
        scaffoldBackgroundColor: const Color(0xFF0C0A09),
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
