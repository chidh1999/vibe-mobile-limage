import 'package:flutter/material.dart';

/// Visual theme: calm dark UI, soft blue-gray accents — fresh but not flashy.
class AppTheme {
  AppTheme._();

  /// Muted sky / slate — readable, not saturated.
  static const Color _seed = Color(0xFF7A9EB8);
  static const Color _surface = Color(0xFF1A1D24);
  static const Color _surfaceHigh = Color(0xFF232830);
  static const Color _surfaceHighest = Color(0xFF2C3139);

  static ThemeData vaultDark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: Brightness.dark,
        primary: const Color(0xFF9BBBD4),
        onPrimary: const Color(0xFF0E1218),
        secondary: const Color(0xFF8FA5B2),
        surface: _surface,
        surfaceContainerHigh: _surfaceHigh,
        surfaceContainerHighest: _surfaceHighest,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFF16181E),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: base.colorScheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: base.textTheme.titleLarge?.fontFamily,
          fontSize: 21,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: base.colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: _surfaceHigh.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: base.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        elevation: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceHighest.withValues(alpha: 0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: base.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: base.colorScheme.primary.withValues(alpha: 0.85),
            width: 1.8,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: base.colorScheme.primary,
          foregroundColor: base.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: base.colorScheme.primary.withValues(alpha: 0.95),
        ),
      ),
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: const Color(0xFFEEF1F5),
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          height: 1.5,
          color: const Color(0xFFC8D0DA),
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          color: const Color(0xFFB4BDCA),
        ),
      ),
    );
  }

  /// Soft vertical wash — slightly lighter at top (airy, not flat black).
  static BoxDecoration screenBackgroundGradient(ColorScheme scheme) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF1E232C),
          const Color(0xFF181A20),
          scheme.surface.withValues(alpha: 0.98),
        ],
        stops: const [0.0, 0.55, 1.0],
      ),
    );
  }

  static BoxDecoration appBarGradient(ColorScheme scheme) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF1E232C).withValues(alpha: 0.97),
          const Color(0xFF1A1D24).withValues(alpha: 0.55),
          Colors.transparent,
        ],
      ),
    );
  }

  /// Login / hero screens — subtle cool tint, no heavy purple.
  static BoxDecoration loginBackgroundDecoration(ColorScheme scheme) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF1C2129),
          const Color(0xFF1A1F28),
          scheme.primary.withValues(alpha: 0.08),
        ],
        stops: const [0.0, 0.55, 1.0],
      ),
    );
  }
}
