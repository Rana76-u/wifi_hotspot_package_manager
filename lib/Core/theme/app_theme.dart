import 'package:flutter/material.dart';

// Helper function to convert 8-digit hex (ARGB) or 6-digit hex (RGB) to Color.
Color colorFromHex(String hexColor) {
  // Remove the '#' prefix if it exists
  final hexCode = hexColor.replaceAll('#', '');
  // If the color is 6 digits (RGB), prepend 'FF' (opaque) to make it 8 digits (ARGB)
  final fullHex = hexCode.length == 6 ? 'FF$hexCode' : hexCode;
  return Color(int.parse(fullHex, radix: 16));
}

// --- Custom Color Extension for Easy Access ---
// We use a custom extension on ColorScheme to expose all the theme variables.
extension AppColors on ColorScheme {
  // Primary Core Colors
  Color get card =>
      brightness == Brightness.light ? _lightColors.card : _darkColors.card;
  Color get cardForeground => brightness == Brightness.light
      ? _lightColors.cardForeground
      : _darkColors.cardForeground;
  Color get popover => brightness == Brightness.light
      ? _lightColors.popover
      : _darkColors.popover;
  Color get popoverForeground => brightness == Brightness.light
      ? _lightColors.popoverForeground
      : _darkColors.popoverForeground;

  // Utility/State Colors
  Color get muted =>
      brightness == Brightness.light ? _lightColors.muted : _darkColors.muted;
  Color get mutedForeground => brightness == Brightness.light
      ? _lightColors.mutedForeground
      : _darkColors.mutedForeground;
  Color get accent =>
      brightness == Brightness.light ? _lightColors.accent : _darkColors.accent;
  Color get accentForeground => brightness == Brightness.light
      ? _lightColors.accentForeground
      : _darkColors.accentForeground;
  Color get ring =>
      brightness == Brightness.light ? _lightColors.ring : _darkColors.ring;
  Color get inputBackground => brightness == Brightness.light
      ? _lightColors.inputBackground
      : _darkColors.inputBackground;
  Color get switchBackground => brightness == Brightness.light
      ? _lightColors.switchBackground
      : _darkColors.switchBackground;

  // Sidebar Colors (Custom component-specific)
  Color get sidebar => brightness == Brightness.light
      ? _lightColors.sidebar
      : _darkColors.sidebar;
  Color get sidebarForeground => brightness == Brightness.light
      ? _lightColors.sidebarForeground
      : _darkColors.sidebarForeground;
  Color get sidebarPrimary => brightness == Brightness.light
      ? _lightColors.sidebarPrimary
      : _darkColors.sidebarPrimary;
  Color get sidebarPrimaryForeground => brightness == Brightness.light
      ? _lightColors.sidebarPrimaryForeground
      : _darkColors.sidebarPrimaryForeground;
  Color get sidebarAccent => brightness == Brightness.light
      ? _lightColors.sidebarAccent
      : _darkColors.sidebarAccent;
  Color get sidebarAccentForeground => brightness == Brightness.light
      ? _lightColors.sidebarAccentForeground
      : _darkColors.sidebarAccentForeground;
  Color get sidebarBorder => brightness == Brightness.light
      ? _lightColors.sidebarBorder
      : _darkColors.sidebarBorder;
  Color get sidebarRing => brightness == Brightness.light
      ? _lightColors.sidebarRing
      : _darkColors.sidebarRing;

  // Chart Colors
  Color get chart1 =>
      brightness == Brightness.light ? _lightColors.chart1 : _darkColors.chart1;
  Color get chart2 =>
      brightness == Brightness.light ? _lightColors.chart2 : _darkColors.chart2;
  Color get chart3 =>
      brightness == Brightness.light ? _lightColors.chart3 : _darkColors.chart3;
  Color get chart4 =>
      brightness == Brightness.light ? _lightColors.chart4 : _darkColors.chart4;
  Color get chart5 =>
      brightness == Brightness.light ? _lightColors.chart5 : _darkColors.chart5;
}

// --- Light Theme Colors (Approximated from CSS/Oklch) ---

// Oklch(0.145 0 0) -> Very Dark Gray, Oklch(1 0 0) -> White, Oklch(0.985 0 0) -> Near White
const _oklch145 = Color(0xFF252526);
const _oklch100 = Color(0xFFFFFFFF);
const _oklch985 = Color(0xFFFAFAFA);
const _oklch95 = Color(0xFFF2F2F5); // 0.95 0.0058 264.53
const _oklch708 = Color(0xFFB5B5B7);
const _oklch205 = Color(0xFF353538);
const _oklch269 = Color(0xFF454549);
const _oklch439 = Color(0xFF717182);

final _lightColors = AppColorPalette(
  // Core Mappings
  background: _oklch100, // --background: #ffffff
  foreground: _oklch145, // --foreground: oklch(0.145 0 0)
  primary: colorFromHex('#030213'), // --primary: #030213
  primaryForeground: _oklch100, // --primary-foreground: oklch(1 0 0)
  secondary: _oklch95, // --secondary: oklch(0.95 0.0058 264.53)
  secondaryForeground: colorFromHex(
    '#030213',
  ), // --secondary-foreground: #030213
  destructive: colorFromHex('#d4183d'), // --destructive: #d4183d
  destructiveForeground: colorFromHex(
    '#ffffff',
  ), // --destructive-foreground: #ffffff
  border: const Color.fromRGBO(0, 0, 0, 0.1), // --border: rgba(0, 0, 0, 0.1)
  // Custom Mappings
  card: colorFromHex('#ffffff'), // --card
  cardForeground: _oklch145, // --card-foreground
  popover: _oklch100, // --popover
  popoverForeground: _oklch145, // --popover-foreground
  muted: colorFromHex('#ececf0'), // --muted
  mutedForeground: colorFromHex('#717182'), // --muted-foreground
  accent: colorFromHex('#e9ebef'), // --accent
  accentForeground: colorFromHex('#030213'), // --accent-foreground
  ring: _oklch708, // --ring
  inputBackground: colorFromHex('#f3f3f5'), // --input-background
  switchBackground: colorFromHex('#cbced4'), // --switch-background
  // Sidebar
  sidebar: _oklch985, // --sidebar
  sidebarForeground: _oklch145, // --sidebar-foreground
  sidebarPrimary: colorFromHex('#030213'), // --sidebar-primary
  sidebarPrimaryForeground: _oklch985, // --sidebar-primary-foreground
  sidebarAccent: colorFromHex('#F7F7FA'), // --sidebar-accent (oklch(0.97 0 0))
  sidebarAccentForeground: _oklch205, // --sidebar-accent-foreground
  sidebarBorder: colorFromHex('#EBEBEB'), // --sidebar-border (oklch(0.922 0 0))
  sidebarRing: _oklch708, // --sidebar-ring
  // Charts
  chart1: const Color(0xFFA56D4A), // oklch(0.646 0.222 41.116)
  chart2: const Color(0xFF558296), // oklch(0.6 0.118 184.704)
  chart3: const Color(0xFF00755F), // oklch(0.398 0.07 227.392)
  chart4: const Color(0xFFDD9F3B), // oklch(0.828 0.189 84.429)
  chart5: const Color(0xFFD29F3B), // oklch(0.769 0.188 70.08)
);

// --- Dark Theme Colors (Approximated from CSS/Oklch) ---
final _darkColors = AppColorPalette(
  // Core Mappings
  background: _oklch145, // --background: oklch(0.145 0 0)
  foreground: _oklch985, // --foreground: oklch(0.985 0 0)
  primary: _oklch985, // --primary: oklch(0.985 0 0)
  primaryForeground: _oklch205, // --primary-foreground: oklch(0.205 0 0)
  secondary: _oklch269, // --secondary: oklch(0.269 0 0)
  secondaryForeground: _oklch985, // --secondary-foreground: oklch(0.985 0 0)
  destructive: const Color(
    0xFF704245,
  ), // --destructive: oklch(0.396 0.141 25.723)
  destructiveForeground: const Color(
    0xFFC48C90,
  ), // --destructive-foreground: oklch(0.637 0.237 25.331)
  border: _oklch269, // --border: oklch(0.269 0 0)
  // Custom Mappings
  card: _oklch145, // --card
  cardForeground: _oklch985, // --card-foreground
  popover: _oklch145, // --popover
  popoverForeground: _oklch985, // --popover-foreground
  muted: _oklch269, // --muted
  mutedForeground: _oklch708, // --muted-foreground
  accent: _oklch269, // --accent
  accentForeground: _oklch985, // --accent-foreground
  ring: _oklch439, // --ring
  inputBackground:
      _oklch269, // --input (input and input-background are the same in dark mode)
  switchBackground: _oklch269, // Using the dark secondary color for simplicity
  // Sidebar
  sidebar: _oklch205, // --sidebar
  sidebarForeground: _oklch985, // --sidebar-foreground
  sidebarPrimary: const Color(
    0xFF335788,
  ), // --sidebar-primary (oklch(0.488 0.243 264.376))
  sidebarPrimaryForeground: _oklch985, // --sidebar-primary-foreground
  sidebarAccent: _oklch269, // --sidebar-accent
  sidebarAccentForeground: _oklch985, // --sidebar-accent-foreground
  sidebarBorder: _oklch269, // --sidebar-border
  sidebarRing: _oklch439, // --sidebar-ring
  // Charts
  chart1: const Color(0xFF335788), // oklch(0.488 0.243 264.376)
  chart2: const Color(0xFF77A778), // oklch(0.696 0.17 162.48)
  chart3: const Color(0xFFD29F3B), // oklch(0.769 0.188 70.08)
  chart4: const Color(0xFF6B45A8), // oklch(0.627 0.265 303.9)
  chart5: const Color(0xFFA56D4A), // oklch(0.645 0.246 16.439)
);

// Private class to hold all defined color properties
@immutable
class AppColorPalette {
  const AppColorPalette({
    required this.background,
    required this.foreground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.border,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.ring,
    required this.inputBackground,
    required this.switchBackground,
    required this.sidebar,
    required this.sidebarForeground,
    required this.sidebarPrimary,
    required this.sidebarPrimaryForeground,
    required this.sidebarAccent,
    required this.sidebarAccentForeground,
    required this.sidebarBorder,
    required this.sidebarRing,
    required this.chart1,
    required this.chart2,
    required this.chart3,
    required this.chart4,
    required this.chart5,
  });

  final Color background;
  final Color foreground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color destructive;
  final Color destructiveForeground;
  final Color border;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color ring;
  final Color inputBackground;
  final Color switchBackground;
  final Color sidebar;
  final Color sidebarForeground;
  final Color sidebarPrimary;
  final Color sidebarPrimaryForeground;
  final Color sidebarAccent;
  final Color sidebarAccentForeground;
  final Color sidebarBorder;
  final Color sidebarRing;
  final Color chart1;
  final Color chart2;
  final Color chart3;
  final Color chart4;
  final Color chart5;
}

// --- Theme Data Definitions ---

// Light Theme
ThemeData get lightTheme {
  // Base ColorScheme mapping standard values
  final colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _lightColors.primary,
    onPrimary: _lightColors.primaryForeground,
    secondary: _lightColors.secondary,
    onSecondary: _lightColors.secondaryForeground,
    error: _lightColors.destructive,
    onError: _lightColors.destructiveForeground,
    background: _lightColors.background,
    onBackground: _lightColors.foreground,
    surface: _lightColors.card,
    onSurface: _lightColors.cardForeground,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    // Typography and other theme settings
    textTheme: const TextTheme(
      // Mapping the CSS font size/weight definitions
      titleLarge: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
      ), // h1 approximation
      titleMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
      ), // h2 approximation
      titleSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ), // h3 approximation
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ), // p/body approximation
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ), // button/label approximation
    ),
    // Shape/Radius mapping
    cardTheme: CardThemeData(
      // This is the correct type: CardTheme
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0), // --radius: 0.625rem (10px)
        side: BorderSide(color: _lightColors.border),
      ),
      color: _lightColors.card,
      surfaceTintColor: _lightColors.card,
      margin: EdgeInsets.zero,
    ),
    // Button styling
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: _lightColors.primaryForeground,
        backgroundColor: _lightColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            10.0,
          ), // --radius: 0.625rem (10px)
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
    // Input/Form styling
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightColors.inputBackground,
      hintStyle: TextStyle(color: _lightColors.mutedForeground),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: _lightColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: _lightColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: _lightColors.ring, width: 2),
      ),
    ),
  );
}

// Dark Theme
ThemeData get darkTheme {
  // Base ColorScheme mapping standard values
  final colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: _darkColors.primary,
    onPrimary: _darkColors.primaryForeground,
    secondary: _darkColors.secondary,
    onSecondary: _darkColors.secondaryForeground,
    error: _darkColors.destructive,
    onError: _darkColors.destructiveForeground,
    background: _darkColors.background,
    onBackground: _darkColors.foreground,
    surface: _darkColors.card,
    onSurface: _darkColors.cardForeground,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    // Typography and other theme settings
    textTheme:
        const TextTheme(
          titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
          labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ).apply(
          // Apply the dark foreground color to the text theme
          bodyColor: _darkColors.foreground,
          displayColor: _darkColors.foreground,
        ),
    // Shape/Radius mapping
    cardTheme: CardThemeData(
      // This is the correct type: CardTheme
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: BorderSide(color: _darkColors.border),
      ),
      color: _darkColors.card,
      surfaceTintColor: _darkColors.card,
      margin: EdgeInsets.zero,
    ),
    // Button styling
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: _darkColors.primaryForeground,
        backgroundColor: _darkColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
    // Input/Form styling
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkColors.inputBackground,
      hintStyle: TextStyle(color: _darkColors.mutedForeground),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: _darkColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: _darkColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: _darkColors.ring, width: 2),
      ),
    ),
    scaffoldBackgroundColor: _darkColors.background,
  );
}
