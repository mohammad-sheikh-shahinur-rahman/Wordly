import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

@immutable
class WordlyGlassTheme extends ThemeExtension<WordlyGlassTheme> {
  final LinearGradient surfaceGradient;
  final LinearGradient elevatedGradient;
  final Color borderColor;
  final Color highlightColor;
  final Color ambientShadowColor;
  final double blurSigma;
  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;

  const WordlyGlassTheme({
    required this.surfaceGradient,
    required this.elevatedGradient,
    required this.borderColor,
    required this.highlightColor,
    required this.ambientShadowColor,
    required this.blurSigma,
    this.radiusSmall = 14.0,
    this.radiusMedium = 22.0,
    this.radiusLarge = 28.0,
  });

  static const WordlyGlassTheme light = WordlyGlassTheme(
    surfaceGradient: LinearGradient(
      colors: [Color(0xD9FFFFFF), Color(0xB8EEF4FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    elevatedGradient: LinearGradient(
      colors: [Color(0xF0FFFFFF), Color(0xD9E4EEFF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderColor: Color(0x4D3867F5),
    highlightColor: Color(0xCCFFFFFF),
    ambientShadowColor: Color(0x14101B35),
    blurSigma: 14.0,
  );

  static const WordlyGlassTheme dark = WordlyGlassTheme(
    surfaceGradient: LinearGradient(
      colors: [Color(0xB3162447), Color(0x99101B35)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    elevatedGradient: LinearGradient(
      colors: [Color(0xCC1E315C), Color(0xB3132040)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderColor: Color(0x4D35C8E8),
    highlightColor: Color(0x33FFFFFF),
    ambientShadowColor: Color(0x66050914),
    blurSigma: 16.0,
  );

  @override
  WordlyGlassTheme copyWith({
    LinearGradient? surfaceGradient,
    LinearGradient? elevatedGradient,
    Color? borderColor,
    Color? highlightColor,
    Color? ambientShadowColor,
    double? blurSigma,
  }) {
    return WordlyGlassTheme(
      surfaceGradient: surfaceGradient ?? this.surfaceGradient,
      elevatedGradient: elevatedGradient ?? this.elevatedGradient,
      borderColor: borderColor ?? this.borderColor,
      highlightColor: highlightColor ?? this.highlightColor,
      ambientShadowColor: ambientShadowColor ?? this.ambientShadowColor,
      blurSigma: blurSigma ?? this.blurSigma,
    );
  }

  @override
  WordlyGlassTheme lerp(ThemeExtension<WordlyGlassTheme>? other, double t) {
    if (other is! WordlyGlassTheme) return this;
    return WordlyGlassTheme(
      surfaceGradient: LinearGradient.lerp(surfaceGradient, other.surfaceGradient, t)!,
      elevatedGradient: LinearGradient.lerp(elevatedGradient, other.elevatedGradient, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      highlightColor: Color.lerp(highlightColor, other.highlightColor, t)!,
      ambientShadowColor: Color.lerp(ambientShadowColor, other.ambientShadowColor, t)!,
      blurSigma: blurSigma + (other.blurSigma - blurSigma) * t,
    );
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.electricBlue,
      scaffoldBackgroundColor: AppColors.lightBackground,
      extensions: const <ThemeExtension<dynamic>>[
        WordlyGlassTheme.light,
      ],
      colorScheme: const ColorScheme.light(
        primary: AppColors.electricBlue,
        secondary: AppColors.skyCyan,
        tertiary: AppColors.softViolet,
        surface: AppColors.lightSurface,
        error: AppColors.errorRed,
        onPrimary: Colors.white,
        onSecondary: AppColors.midnightNavy,
        onSurface: AppColors.lightTextPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.light().textTheme,
      ).copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.lightTextPrimary,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.lightTextPrimary,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.lightTextPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.lightTextPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 13.5,
          color: AppColors.lightTextSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.midnightNavy),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.midnightNavy,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightGlassTint,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.lightGlassBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.electricBlue,
      scaffoldBackgroundColor: AppColors.darkBackground,
      extensions: const <ThemeExtension<dynamic>>[
        WordlyGlassTheme.dark,
      ],
      colorScheme: const ColorScheme.dark(
        primary: AppColors.electricBlue,
        secondary: AppColors.skyCyan,
        tertiary: AppColors.softViolet,
        surface: AppColors.darkSurface,
        error: AppColors.errorRed,
        onPrimary: Colors.white,
        onSecondary: AppColors.darkTextPrimary,
        onSurface: AppColors.darkTextPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ).copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.darkTextPrimary,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.darkTextPrimary,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkTextPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.darkTextPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 13.5,
          color: AppColors.darkTextSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.cloudWhite),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.cloudWhite,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkGlassTint,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.darkGlassBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
