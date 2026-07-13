import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- COLORS (Dựa trên DESIGN.md) ---
  static const Color primaryColor = Color(0xFF000080); // Navy Blue
  static const Color backgroundColor = Color(0xFFF9F9F9); // Nền app
  static const Color surfaceColor = Color(0xFFFFFFFF); // Nền Card/Section
  static const Color surfaceVariant = Color(0xFFF5F5F5); // Nền phụ / Viền
  static const Color textPrimary = Color(0xFF2F3E46); // Slate
  static const Color textSecondary = Color(0xFF516169); // Xám nhạt hơn
  static const Color errorColor = Color(0xFFBA1A1A);

  // --- TYPOGRAPHY (Work Sans) ---
  static TextTheme _buildTextTheme(TextTheme base) {
    return GoogleFonts.workSansTextTheme(base).copyWith(
      displayLarge: GoogleFonts.workSans(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.68, // -0.02em
      ),
      headlineMedium: GoogleFonts.workSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: -0.24, // -0.01em
      ),
      headlineSmall: GoogleFonts.workSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      bodyLarge: GoogleFonts.workSans(
        // Tương đương body-reading
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.66, // 30px line-height / 18px font-size
        color: textPrimary,
      ),
      bodyMedium: GoogleFonts.workSans(
        // Tương đương body-ui
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: textPrimary,
      ),
      labelSmall: GoogleFonts.workSans(
        // Tương đương label-sm
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: textSecondary,
        letterSpacing: 0.26, // 0.02em
      ),
    );
  }

  // --- LIGHT THEME ---
  static ThemeData get lightTheme {
    final base = ThemeData.light();
    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        onPrimary: Colors.white,
        secondary: primaryColor, // Có thể chỉnh sau
        surface: surfaceColor,
        onSurface: textPrimary,
        error: errorColor,
      ),
      scaffoldBackgroundColor: backgroundColor,
      textTheme: _buildTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: primaryColor),
        titleTextStyle: GoogleFonts.workSans(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: primaryColor,
        ),
      ),
      cardTheme: const CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)), // DEFAULT: 0.5rem
          side: BorderSide(color: surfaceVariant, width: 1), // Viền 1px
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: GoogleFonts.workSans(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: surfaceVariant, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: surfaceVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 1),
        ),
        labelStyle: GoogleFonts.workSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
      ),
    );
  }

  // --- DARK THEME ---
  static ThemeData get darkTheme {
    final base = ThemeData.dark();
    
    // Premium Dark Mode Colors
    const darkBackgroundColor = Color(0xFF121212); // Nền app rất tối nhưng không đen kịt
    const darkSurfaceColor = Color(0xFF1E1E1E); // Nền Card/Section nổi bật hơn nền app
    const darkSurfaceVariant = Color(0xFF2C2C2C); // Viền và đường kẻ
    const darkPrimaryColor = Color(0xFFBFC2FF); // Màu chủ đạo (Xanh dương nhạt dễ nhìn)
    const darkTextPrimary = Color(0xFFE1E2E4); // Trắng dịu
    const darkTextSecondary = Color(0xFF8E9196); // Xám
    
    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: darkPrimaryColor,
        onPrimary: Color(0xFF00006E),
        surface: darkSurfaceColor,
        onSurface: darkTextPrimary,
        surfaceContainerHighest: darkSurfaceVariant,
        error: Color(0xFFFFB4AB),
      ),
      scaffoldBackgroundColor: darkBackgroundColor,
      textTheme: _buildTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.workSans(color: darkTextPrimary),
        headlineMedium: GoogleFonts.workSans(color: darkTextPrimary),
        headlineSmall: GoogleFonts.workSans(color: darkTextPrimary),
        bodyLarge: GoogleFonts.workSans(color: darkTextPrimary),
        bodyMedium: GoogleFonts.workSans(color: darkTextPrimary),
        labelSmall: GoogleFonts.workSans(color: darkTextSecondary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkPrimaryColor),
        titleTextStyle: GoogleFonts.workSans(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkPrimaryColor,
        ),
      ),
      cardTheme: const CardThemeData(
        color: darkSurfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: darkSurfaceVariant, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimaryColor,
          foregroundColor: const Color(0xFF00006E),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: GoogleFonts.workSans(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkSurfaceVariant, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkSurfaceVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkPrimaryColor, width: 1),
        ),
        labelStyle: GoogleFonts.workSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: darkTextSecondary,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: darkSurfaceVariant,
        thickness: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkBackgroundColor,
        selectedItemColor: darkPrimaryColor,
        unselectedItemColor: darkTextSecondary,
      ),
    );
  }
}
