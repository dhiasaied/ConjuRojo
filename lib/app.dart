import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/verbs_screen.dart';
import 'screens/adjectives_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/games_screen.dart';
import 'screens/help_screen.dart';
import 'screens/pdf_viewer_screen.dart';

class ConjuRojoApp extends StatelessWidget {
  const ConjuRojoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData baseTheme = ThemeData(
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: const Color(0xFFE53935),
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFFFCDD2),
        onPrimaryContainer: const Color(0xFF5C0A0A),
        secondary: const Color(0xFF37474F),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFDEE4E7),
        onSecondaryContainer: const Color(0xFF102027),
        tertiary: const Color(0xFF546E7A),
        onTertiary: Colors.white,
        tertiaryContainer: const Color(0xFFE2EBEF),
        onTertiaryContainer: const Color(0xFF1B2A30),
        error: const Color(0xFFB00020),
        onError: Colors.white,
        errorContainer: const Color(0xFFFCD8DF),
        onErrorContainer: const Color(0xFF370617),
        surface: const Color(0xFFF9FAFB),
        onSurface: const Color(0xFF111827),
        surfaceContainerHighest: const Color(0xFFFFFFFF),
        surfaceContainerHigh: const Color(0xFFFAFAFA),
        surfaceContainer: const Color(0xFFF5F5F5),
        surfaceContainerLow: const Color(0xFFF0F0F0),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceVariant: const Color(0xFFE5E7EB),
        onSurfaceVariant: const Color(0xFF4B5563),
        outline: const Color(0xFFE5E7EB),
        outlineVariant: const Color(0xFFEAEAEA),
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: const Color(0xFF111827),
        onInverseSurface: const Color(0xFFF9FAFB),
        inversePrimary: const Color(0xFFB71C1C),
      ),
      useMaterial3: true,
      fontFamily: 'Roboto',
    );

    return MaterialApp(
      title: 'ConjuRojo',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: baseTheme.colorScheme.surface,
        textTheme: baseTheme.textTheme.copyWith(
          displayLarge: baseTheme.textTheme.displayLarge?.copyWith(letterSpacing: -0.5, height: 1.1),
          displayMedium: baseTheme.textTheme.displayMedium?.copyWith(letterSpacing: -0.25, height: 1.1),
          headlineLarge: baseTheme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
          headlineMedium: baseTheme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          titleLarge: baseTheme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          titleMedium: baseTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          bodyLarge: baseTheme.textTheme.bodyLarge?.copyWith(color: baseTheme.colorScheme.onSurface),
          bodyMedium: baseTheme.textTheme.bodyMedium?.copyWith(color: baseTheme.colorScheme.onSurface),
          labelLarge: baseTheme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ).apply(
          bodyColor: baseTheme.colorScheme.onSurface,
          displayColor: baseTheme.colorScheme.onSurface,
        ),
        appBarTheme: baseTheme.appBarTheme.copyWith(
          elevation: 0,
          centerTitle: true,
          backgroundColor: baseTheme.colorScheme.surface,
          foregroundColor: baseTheme.colorScheme.primary,
          scrolledUnderElevation: 0,
          titleTextStyle: baseTheme.textTheme.titleLarge?.copyWith(
            color: baseTheme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: IconThemeData(color: baseTheme.colorScheme.primary),
        ),
        cardTheme: baseTheme.cardTheme.copyWith(
          elevation: 0,
          color: baseTheme.colorScheme.surfaceContainerHighest,
          shadowColor: Colors.black.withOpacity(0.06),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),
        dividerTheme: baseTheme.dividerTheme.copyWith(
          color: baseTheme.colorScheme.outlineVariant,
          thickness: 1,
          space: 24,
        ),
        listTileTheme: baseTheme.listTileTheme.copyWith(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: baseTheme.colorScheme.surfaceContainerHighest,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            foregroundColor: baseTheme.colorScheme.onPrimary,
            backgroundColor: baseTheme.colorScheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: baseTheme.textTheme.labelLarge,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            elevation: 0,
            foregroundColor: baseTheme.colorScheme.primary,
            side: BorderSide(color: baseTheme.colorScheme.outline),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: baseTheme.textTheme.labelLarge,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: baseTheme.colorScheme.primary,
            textStyle: baseTheme.textTheme.labelLarge,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
          filled: true,
          fillColor: baseTheme.colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: baseTheme.colorScheme.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: baseTheme.colorScheme.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: baseTheme.colorScheme.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        chipTheme: baseTheme.chipTheme.copyWith(
          side: BorderSide(color: baseTheme.colorScheme.outlineVariant),
          backgroundColor: baseTheme.colorScheme.surfaceContainerHighest,
          selectedColor: baseTheme.colorScheme.primaryContainer,
          labelStyle: baseTheme.textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
        snackBarTheme: baseTheme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          backgroundColor: baseTheme.colorScheme.onSurface,
          contentTextStyle: baseTheme.textTheme.bodyMedium?.copyWith(color: baseTheme.colorScheme.surface),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        bottomNavigationBarTheme: baseTheme.bottomNavigationBarTheme.copyWith(
          backgroundColor: baseTheme.colorScheme.surface,
          selectedItemColor: baseTheme.colorScheme.primary,
          unselectedItemColor: baseTheme.colorScheme.onSurface.withOpacity(0.6),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
      ),
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        VerbsScreen.routeName: (_) => const VerbsScreen(),
        AdjectivesScreen.routeName: (_) => const AdjectivesScreen(),
        QuizScreen.routeName: (_) => const QuizScreen(),
        ProgressScreen.routeName: (_) => const ProgressScreen(),
        GamesScreen.routeName: (_) => const GamesScreen(),
        HelpScreen.routeName: (_) => const HelpScreen(),
        '/pdf': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, Object?>?;
          final assetPath = (args?['assetPath'] as String?) ?? 'asset/pdf/verbos_conjugados.pdf';
          final title = (args?['title'] as String?) ?? 'Documento';
          return PdfViewerScreen(assetPath: assetPath, title: title);
        },
      },
    );
  }
}


