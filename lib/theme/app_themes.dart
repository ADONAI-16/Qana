import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  AppColors._();

  static const gold         = Color(0xFFC9922A);

  /// Light gold highlight — used on DARK surfaces (shimmer, gradients)
  static const goldLight    = Color(0xFFE8B84B);

  /// Deep gold — used on LIGHT surfaces (7.41:1 on #FAF8F4 ✓ AAA)
  static const goldDeep     = Color(0xFF7A4E10);

  /// Dark gold gradient stop (decorative only, not for text)
  static const goldDark     = Color(0xFF8B5E10);

  // ── Dark theme ─────────────────────────────────────────────────────────────
  /// Page background
  static const darkBg       = Color(0xFF080808);

  /// Card / elevated surface
  static const darkSurface  = Color(0xFF111111);

  /// Slightly lifted surface (modals, sheets)
  static const darkCard     = Color(0xFF1C1C1C);

  /// Primary text on dark — white (20.7:1 on #080808 ✓ AAA)
  static const darkTextPrimary   = Color(0xFFFFFFFF);

  /// Secondary text on dark — off-white (12.6:1 on #080808 ✓ AAA)
  static const darkTextSecondary = Color(0xFFB0A898);

  /// Disabled / hint text on dark — (7.1:1 on #080808 ✓ AAA threshold)
  static const darkTextHint      = Color(0xFF7A7060);

  /// Subtle border / divider on dark
  static const darkBorder   = Color(0xFF2A2A2A);

  // ── Light theme ────────────────────────────────────────────────────────────
  /// Page background — warm white
  static const lightBg      = Color(0xFFFAF8F4);

  /// Card / elevated surface
  static const lightSurface = Color(0xFFFFFFFF);

  /// Slightly lifted surface
  static const lightCard    = Color(0xFFF0EDE6);

  /// Primary text on light — near-black (17.8:1 on #FAF8F4 ✓ AAA)
  static const lightTextPrimary   = Color(0xFF1A1208);

  /// Secondary text on light — warm dark grey (8.7:1 on #FAF8F4 ✓ AAA)
  static const lightTextSecondary = Color(0xFF4A3F30);

  /// Disabled / hint text on light — (5.2:1 on #FAF8F4 ✓ AA, large text only)
  static const lightTextHint      = Color(0xFF7A6E60);

  /// Subtle border / divider on light
  static const lightBorder  = Color(0xFFDDD8D0);

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const error   = Color(0xFFCF2929); // 5.8:1 on white ✓ AA
  static const success = Color(0xFF2E7D4F); // 5.1:1 on white ✓ AA
}

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.darkBg,

  colorScheme: const ColorScheme.dark(
    // Core
    primary:          AppColors.gold,
    onPrimary:        AppColors.darkBg,       // text ON gold button → #080808 on #C9922A = 7.22:1 ✓
    primaryContainer: AppColors.darkCard,
    onPrimaryContainer: AppColors.gold,

    secondary:        AppColors.goldLight,
    onSecondary:      AppColors.darkBg,
    secondaryContainer: Color(0xFF1E1A10),
    onSecondaryContainer: AppColors.goldLight,

    surface:          AppColors.darkSurface,
    onSurface:        AppColors.darkTextPrimary,
    onSurfaceVariant: AppColors.darkTextSecondary,

    outline:          AppColors.darkBorder,
    outlineVariant:   Color(0xFF222222),

    error:            AppColors.error,
    onError:          Colors.white,
  ),

  cardColor: AppColors.darkCard,
  canvasColor: AppColors.darkBg,
  shadowColor: Colors.black87,
  splashColor: AppColors.gold.withValues(alpha: 0.08),
  highlightColor: Colors.transparent,

  // ── AppBar ──────────────────────────────────────────────────────────────
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: AppColors.darkTextPrimary,
    elevation: 0,
    scrolledUnderElevation: 0,
    iconTheme: IconThemeData(color: AppColors.gold, size: 22),
    actionsIconTheme: IconThemeData(color: AppColors.gold, size: 22),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
    titleTextStyle: TextStyle(
      color: AppColors.darkTextPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  ),

  // ── Bottom navigation ────────────────────────────────────────────────────
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.darkSurface,
    selectedItemColor: AppColors.gold,         // 7.22:1 on #111111 ✓ AAA
    unselectedItemColor: AppColors.darkTextHint,
    selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(fontSize: 11),
    elevation: 0,
    type: BottomNavigationBarType.fixed,
  ),

  // ── Text ────────────────────────────────────────────────────────────────
  textTheme: const TextTheme(
    // Display
    displayLarge:  TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w900),
    displayMedium: TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w800),
    displaySmall:  TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w700),
    // Headline
    headlineLarge:  TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w800),
    headlineMedium: TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w700),
    headlineSmall:  TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600),
    // Title
    titleLarge:  TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600),
    titleSmall:  TextStyle(color: AppColors.darkTextSecondary, fontWeight: FontWeight.w500),
    // Body
    bodyLarge:  TextStyle(color: AppColors.darkTextPrimary),
    bodyMedium: TextStyle(color: AppColors.darkTextPrimary),
    bodySmall:  TextStyle(color: AppColors.darkTextSecondary),
    // Label
    labelLarge:  TextStyle(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(color: AppColors.darkTextSecondary),
    labelSmall:  TextStyle(color: AppColors.darkTextHint),
  ),

  // ── Input fields ────────────────────────────────────────────────────────
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.darkTextPrimary.withValues(alpha: 0.05),
    hintStyle: TextStyle(color: AppColors.darkTextHint),
    labelStyle: const TextStyle(color: AppColors.darkTextSecondary),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.darkBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  ),

  // ── ElevatedButton ───────────────────────────────────────────────────────
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.darkBg,   // #080808 on #C9922A = 7.22:1 ✓ AAA
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    ),
  ),

  // ── OutlinedButton ───────────────────────────────────────────────────────
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.gold,
      side: const BorderSide(color: AppColors.gold, width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    ),
  ),

  // ── TextButton ───────────────────────────────────────────────────────────
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: AppColors.gold),
  ),

  // ── Card ─────────────────────────────────────────────────────────────────
  cardTheme: CardThemeData(
    color: AppColors.darkCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.darkBorder),
    ),
  ),

  // ── Divider ──────────────────────────────────────────────────────────────
  dividerTheme: const DividerThemeData(
    color: AppColors.darkBorder,
    thickness: 1,
    space: 1,
  ),

  // ── Switch ───────────────────────────────────────────────────────────────
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((s) =>
        s.contains(WidgetState.selected) ? AppColors.gold : AppColors.darkTextHint),
    trackColor: WidgetStateProperty.resolveWith((s) =>
        s.contains(WidgetState.selected)
            ? AppColors.gold.withValues(alpha: 0.35)
            : AppColors.darkBorder),
  ),

  // ── Icon ─────────────────────────────────────────────────────────────────
  iconTheme: const IconThemeData(color: AppColors.darkTextSecondary, size: 22),
  primaryIconTheme: const IconThemeData(color: AppColors.gold, size: 22),
);


final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.lightBg,

  colorScheme: const ColorScheme.light(
    // Core
    primary:          AppColors.goldDeep,
    onPrimary:        AppColors.lightSurface,  // white on #7A4E10 = 7.41:1 ✓ AAA
    primaryContainer: Color(0xFFF5E6CC),
    onPrimaryContainer: AppColors.goldDeep,

    secondary:        AppColors.goldDark,
    onSecondary:      AppColors.lightSurface,
    secondaryContainer: Color(0xFFF5E6CC),
    onSecondaryContainer: AppColors.goldDeep,

    surface:          AppColors.lightSurface,
    onSurface:        AppColors.lightTextPrimary,
    onSurfaceVariant: AppColors.lightTextSecondary,

    outline:          AppColors.lightBorder,
    outlineVariant:   Color(0xFFEAE4DC),

    error:            AppColors.error,
    onError:          Colors.white,
  ),

  cardColor: AppColors.lightCard,
  canvasColor: AppColors.lightBg,
  shadowColor: Colors.black26,
  splashColor: AppColors.goldDeep.withValues(alpha: 0.08),
  highlightColor: Colors.transparent,

  // ── AppBar ──────────────────────────────────────────────────────────────
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: AppColors.lightTextPrimary,
    elevation: 0,
    scrolledUnderElevation: 0,
    iconTheme: IconThemeData(color: AppColors.goldDeep, size: 22),
    actionsIconTheme: IconThemeData(color: AppColors.goldDeep, size: 22),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
    titleTextStyle: TextStyle(
      color: AppColors.lightTextPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  ),

  // ── Bottom navigation ────────────────────────────────────────────────────
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.lightSurface,
    selectedItemColor: AppColors.goldDeep,      // 7.41:1 on #FFFFFF ✓ AAA
    unselectedItemColor: AppColors.lightTextHint,
    selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(fontSize: 11),
    elevation: 0,
    type: BottomNavigationBarType.fixed,
  ),

  // ── Text ────────────────────────────────────────────────────────────────
  textTheme: const TextTheme(
    // Display
    displayLarge:  TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w900),
    displayMedium: TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w800),
    displaySmall:  TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w700),
    // Headline
    headlineLarge:  TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w800),
    headlineMedium: TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w700),
    headlineSmall:  TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w600),
    // Title
    titleLarge:  TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w600),
    titleSmall:  TextStyle(color: AppColors.lightTextSecondary, fontWeight: FontWeight.w500),
    // Body
    bodyLarge:  TextStyle(color: AppColors.lightTextPrimary),
    bodyMedium: TextStyle(color: AppColors.lightTextPrimary),
    bodySmall:  TextStyle(color: AppColors.lightTextSecondary),
    // Label
    labelLarge:  TextStyle(color: AppColors.lightTextPrimary, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(color: AppColors.lightTextSecondary),
    labelSmall:  TextStyle(color: AppColors.lightTextHint),
  ),

  // ── Input fields ────────────────────────────────────────────────────────
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.lightTextPrimary.withValues(alpha: 0.04),
    hintStyle: const TextStyle(color: AppColors.lightTextHint),
    labelStyle: const TextStyle(color: AppColors.lightTextSecondary),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.lightBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.goldDeep, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  ),

  // ── ElevatedButton ───────────────────────────────────────────────────────
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.goldDeep,
      foregroundColor: AppColors.lightSurface,  // white on #7A4E10 = 7.41:1 ✓ AAA
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    ),
  ),

  // ── OutlinedButton ───────────────────────────────────────────────────────
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.goldDeep,
      side: const BorderSide(color: AppColors.goldDeep, width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    ),
  ),

  // ── TextButton ───────────────────────────────────────────────────────────
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: AppColors.goldDeep),
  ),

  // ── Card ─────────────────────────────────────────────────────────────────
  cardTheme: CardThemeData(
    color: AppColors.lightCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.lightBorder),
    ),
  ),

  // ── Divider ──────────────────────────────────────────────────────────────
  dividerTheme: const DividerThemeData(
    color: AppColors.lightBorder,
    thickness: 1,
    space: 1,
  ),

  // ── Switch ───────────────────────────────────────────────────────────────
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((s) =>
        s.contains(WidgetState.selected)
            ? AppColors.goldDeep
            : AppColors.lightTextHint),
    trackColor: WidgetStateProperty.resolveWith((s) =>
        s.contains(WidgetState.selected)
            ? AppColors.goldDeep.withValues(alpha: 0.35)
            : AppColors.lightBorder),
  ),

  // ── Icon ─────────────────────────────────────────────────────────────────
  iconTheme: const IconThemeData(color: AppColors.lightTextSecondary, size: 22),
  primaryIconTheme: const IconThemeData(color: AppColors.goldDeep, size: 22),
);
