import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../features/splash/splash_screen.dart';
import '../shared/state/xp_state.dart';

class MindMateApp extends StatelessWidget {
  final Widget initialScreen;

  const MindMateApp({
    super.key,
    required this.initialScreen,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => XpState(),
      child: MaterialApp(
        title: 'MindMate',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        home: SplashScreen(initialScreen: initialScreen),
      ),
    );
  }

  /// A modern, cohesive dark theme with lavender accents.
  ThemeData _buildTheme() {
    // --- 1. DEFINE THE COLOR PALETTE ---
    // Base colors for the dark theme
    const background = Color(0xFF0C0E21); // Deep, dark navy blue
    const surface = Color(0xFF161A38); // A slightly lighter navy for cards
    const primary = Color(0xFF909AFF); // A vibrant lavender for main actions
    const secondary = Color(0xFFC4B5FD); // A paler, complementary lavender

    // Text and content colors
    const onPrimary = Color(0xFF0C0E21); // Dark text on primary buttons
    const textPrimary = Color(0xFFE8E7F0); // High-emphasis, off-white text
    const textSecondary = Color(0xFF9FA2B8); // Medium-emphasis gray/lavender text

    // Utility and state colors
    const outline = Color(0xFF383C5F); // For borders and dividers
    const success = Color(0xFF72D572); // Bright green for success states
    const warning = Color(0xFFFFD159); // Bright yellow for warnings
    const danger = Color(0xFFF87171); // Bright red for errors

    // --- 2. CREATE THE COLOR SCHEME ---
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: background, // Dark text on secondary elements
      surface: surface,
      onSurface: textPrimary,
      error: danger,
      onError: onPrimary,
      outline: outline,
    );

    // --- 3. BUILD THE THEME DATA ---
    final base = ThemeData(colorScheme: colorScheme, useMaterial3: true);
    final interTextTheme = GoogleFonts.interTextTheme(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent, // Transparent to show scaffold bg
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: interTextTheme.titleLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      cardColor: surface,
      textTheme: interTextTheme.copyWith(
        displaySmall: interTextTheme.displaySmall?.copyWith(color: textPrimary),
        headlineMedium:
            interTextTheme.headlineMedium?.copyWith(color: textPrimary),
        // Default text styles
        bodyLarge: interTextTheme.bodyLarge
            ?.copyWith(color: textPrimary, height: 1.5),
        bodyMedium: interTextTheme.bodyMedium
            ?.copyWith(color: textSecondary, height: 1.5),
        labelLarge: interTextTheme.labelLarge?.copyWith(color: textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface, // Use the card/surface color for inputs
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none, // No border by default
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: outline), // Subtle border
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.8),
        ),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.8)),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: primary,
        inactiveTrackColor: outline,
        thumbColor: primary,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: primary.withOpacity(0.20),
        side: BorderSide(color: outline),
        labelStyle: TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface,
        contentTextStyle: TextStyle(color: textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
      ),
      floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        backgroundColor: primary,
        foregroundColor: onPrimary,
      ),
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      extensions: <ThemeExtension<dynamic>>[
        const AppColors(success: success, warning: warning, danger: danger),
      ],
    );
  }
}

class AppColors extends ThemeExtension<AppColors> {
  final Color success;
  final Color warning;
  final Color danger;

  const AppColors({
    required this.success,
    required this.warning,
    required this.danger,
  });

  @override
  AppColors copyWith({Color? success, Color? warning, Color? danger}) {
    return AppColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}