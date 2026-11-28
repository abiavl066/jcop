import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EmporaTheme {
  // ─── JCOP 360 HR BRAND COLOR PALETTE ──────────────────────────────────────
  // Requested brand tokens:
  // Primary Blue (main): #004CC6 | Executive Gold (buttons, active badges): #B79832
  // Deep navy foundation: #081D42 | Small accents: #F1D58A | Background: #F4F6FA
  static const Color navyDeep = Color(0xFF081D42);
  static const Color navyMidnight = Color(0xFF004CC6); // Main Brand Blue
  static const Color navyRoyal = Color(0xFF003EAA);
  static const Color navySapphire = Color(0xFF004CC6);

  static const Color goldLight = Color(0xFFF1D58A);
  static const Color goldPrimary = Color(
    0xFFB79832,
  ); // Requested Button / Active Gold
  static const Color goldRich = Color(0xFFB79832);
  static const Color goldDark = Color(0xFF9E8125);

  // Re-mapped to unified luxury Blue & Gold palette
  static const Color magentaViolet = Color(0xFF004CC6); // Primary Blue
  static const Color electricPurple = Color(0xFF081D42); // Deep Navy
  static const Color royalBlue = Color(0xFF004CC6); // Primary Blue
  static const Color luminousCyan = Color(0xFF004CC6); // Primary Blue

  // Clean luxury surfaces & requested brand background
  static const Color bgWhite = Color(0xFFFFFFFF);
  static const Color bgDeep = Color(0xFF081D42);
  static const Color bgSurface = Color(0xFFF4F6FA);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color bgInput = Color(0xFFF4F6FA);
  static const Color borderSubtle = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF081D42);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textMuted = Color(0xFF64748B);

  static const Color successGreen = Color(0xFF004CC6);
  static const Color warningAmber = Color(0xFFB79832);
  static const Color errorRose = Color(0xFF991B1B);

  // ─── STUNNING LIQUID GRADIENTS ─────────────────────────────────────────────
  // 1. Executive Brand Liquid Gradient (Blue to Deep Navy)
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF004CC6), Color(0xFF003EAA), Color(0xFF081D42)],
  );

  // 2. Gleaming Liquid Gold Gradient
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFF1D58A),
      Color(0xFFB79832),
      Color(0xFFB79832),
      Color(0xFF9E8125),
    ],
    stops: [0.0, 0.40, 0.75, 1.0],
  );

  // 3. Signature Button Gradient (#004CC6 to #B79832 pattern or solid Gold/Blue)
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF082446),
      Color(0xFF102A4D),
      Color(0xFF091F3C),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // Gold Button Gradient for CTA buttons (like "View Shift Details")
  static const LinearGradient goldButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC7A843), Color(0xFFB79832), Color(0xFFA58728)],
  );

  // 4. Executive Hero Card Liquid Gradient
  static const LinearGradient liquidHeroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF082446),
      Color(0xFF102A4D),
      Color(0xFF091F3C),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // 5. Signature Liquid Gold Accent Border
  static Border get goldBorder => Border.all(
    color: const Color(0xFFB79832).withValues(alpha: 0.65),
    width: 1.2,
  );

  static ThemeData get lightTheme => themeFor(isArabic: false);

  static ThemeData themeFor({bool isArabic = false}) {
    // Ultra-clean modern typography system:
    // Outfit for Headings / Display / Numbers, Plus Jakarta Sans for Body / Titles, Cairo for Arabic
    final baseTextTheme = ThemeData.light().textTheme;
    final TextTheme textTheme;
    if (isArabic) {
      textTheme = GoogleFonts.cairoTextTheme(baseTextTheme);
    } else {
      textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme).copyWith(
        displayLarge: GoogleFonts.outfit(textStyle: baseTextTheme.displayLarge),
        displayMedium: GoogleFonts.outfit(
          textStyle: baseTextTheme.displayMedium,
        ),
        displaySmall: GoogleFonts.outfit(textStyle: baseTextTheme.displaySmall),
        headlineLarge: GoogleFonts.outfit(
          textStyle: baseTextTheme.headlineLarge,
        ),
        headlineMedium: GoogleFonts.outfit(
          textStyle: baseTextTheme.headlineMedium,
        ),
        headlineSmall: GoogleFonts.outfit(
          textStyle: baseTextTheme.headlineSmall,
        ),
        titleLarge: GoogleFonts.outfit(textStyle: baseTextTheme.titleLarge),
        titleMedium: GoogleFonts.outfit(textStyle: baseTextTheme.titleMedium),
      );
    }

    final primaryFamily = isArabic
        ? GoogleFonts.cairo().fontFamily
        : GoogleFonts.outfit().fontFamily;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bgSurface,
      primaryColor: navyMidnight,
      fontFamily: primaryFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: navyMidnight,
        secondary: goldPrimary,
        tertiary: goldLight,
        surface: bgSurface,
        error: errorRose,
      ),

      // ─── GLOBAL APP BAR ──────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: bgWhite,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: primaryFamily,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: textPrimary,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: textPrimary, size: 22),
      ),

      // ─── ELEVATED BUTTON ─────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: goldPrimary,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: goldPrimary.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: primaryFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),

      // ─── FILLED BUTTON ────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: goldPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: primaryFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),

      // ─── OUTLINED BUTTON ──────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: borderSubtle, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: primaryFamily,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),

      // ─── TEXT BUTTON ──────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: navyMidnight,
          textStyle: TextStyle(
            fontFamily: primaryFamily,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),

      // ─── INPUT DECORATION ─────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgInput,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: navyMidnight, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRose, width: 1.4),
        ),
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
      ),

      // ─── CARD ─────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        elevation: 0,
        color: bgCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ─── BOTTOM NAV BAR ───────────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: bgWhite,
        selectedItemColor: navyMidnight,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),

      // ─── FLOATING ACTION BUTTON ───────────────────────────────────────
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: goldPrimary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),

      // ─── CHIPS ────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: bgSurface,
        selectedColor: navyMidnight.withValues(alpha: 0.12),
        labelStyle: TextStyle(
          fontFamily: primaryFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textSecondary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderSubtle),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),

      // ─── DIALOG ───────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        elevation: 8,
        backgroundColor: bgWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),

      // ─── BOTTOM SHEET ─────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: bgWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        showDragHandle: true,
        dragHandleColor: borderSubtle,
      ),

      // ─── SNACKBAR ─────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),

      // ─── DIVIDER ──────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: borderSubtle,
        thickness: 1,
        space: 1,
      ),

      // ─── TAB BAR ──────────────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        indicatorColor: navyMidnight,
        labelColor: navyMidnight,
        unselectedLabelColor: textMuted,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: TextStyle(
          fontFamily: primaryFamily,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: primaryFamily,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Direct font style resolver matching modern attractive app standards:
  /// - Arabic: Cairo
  /// - English Headings / Numbers: Outfit
  /// - English Body / Subtitles: Plus Jakarta Sans
  static TextStyle font({
    bool isArabic = false,
    bool isHeading = false,
    bool isNumber = false,
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
  }) {
    if (isArabic) {
      return GoogleFonts.cairo(
        textStyle: textStyle,
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
    if (isHeading || isNumber) {
      return GoogleFonts.outfit(
        textStyle: textStyle,
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
    return GoogleFonts.plusJakartaSans(
      textStyle: textStyle,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}
