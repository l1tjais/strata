import 'package:material_ui/material_ui.dart';

class StrataThemePreset {
  const StrataThemePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
  });

  final String id;
  final String name;
  final String description;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;

  bool get isDark => brightness == Brightness.dark;

  ThemeData toThemeData() {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primary.withValues(alpha: isDark ? 0.22 : 0.14),
      onPrimaryContainer: textPrimary,
      secondary: secondary,
      onSecondary: onPrimary,
      secondaryContainer: surfaceElevated,
      onSecondaryContainer: textPrimary,
      error: isDark ? const Color(0xFFE07A7A) : const Color(0xFFB33A3A),
      onError: isDark ? const Color(0xFF1F0C0C) : Colors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border.withValues(alpha: 0.6),
    );

    const baseFontFeatures = [FontFeature.tabularFigures()];

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: border,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: primary.withValues(alpha: isDark ? 0.22 : 0.15),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? textPrimary : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : textSecondary,
            size: 22,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: border),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return onPrimary;
          return textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return border;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: border,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.16),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        hintStyle: TextStyle(color: textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primary.withValues(alpha: isDark ? 0.24 : 0.14),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.9,
          height: 1.15,
          fontFeatures: baseFontFeatures,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.2,
          fontFeatures: baseFontFeatures,
        ),
        headlineSmall: TextStyle(
          color: textPrimary,
          fontSize: 21,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          height: 1.25,
          fontFeatures: baseFontFeatures,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
          fontFeatures: baseFontFeatures,
        ),
        titleSmall: TextStyle(
          color: textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFeatures: baseFontFeatures,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 15.5,
          height: 1.45,
          fontFeatures: baseFontFeatures,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 14,
          height: 1.45,
          fontFeatures: baseFontFeatures,
        ),
        bodySmall: TextStyle(
          color: textSecondary,
          fontSize: 12.5,
          height: 1.35,
          fontFeatures: baseFontFeatures,
        ),
        labelLarge: TextStyle(
          color: textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        labelSmall: TextStyle(
          color: textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

const List<StrataThemePreset> strataThemes = [
  StrataThemePreset(
    id: 'quiet_obsidian',
    name: 'Quiet Obsidian',
    description: 'Warm charcoal with soft sandstone.',
    brightness: Brightness.dark,
    background: Color(0xFF141312),
    surface: Color(0xFF1C1B19),
    surfaceElevated: Color(0xFF252320),
    border: Color(0xFF2F2C28),
    primary: Color(0xFFD8BA98),
    onPrimary: Color(0xFF1A1612),
    secondary: Color(0xFF9EA89D),
    textPrimary: Color(0xFFEDE8E1),
    textSecondary: Color(0xFFA0988E),
  ),
  StrataThemePreset(
    id: 'warm_paper',
    name: 'Warm Paper',
    description: 'Archival ivory with espresso & clay.',
    brightness: Brightness.light,
    background: Color(0xFFF6F1E9),
    surface: Color(0xFFFCF9F4),
    surfaceElevated: Color(0xFFEDE6DA),
    border: Color(0xFFDFD5C6),
    primary: Color(0xFF8C5A3C),
    onPrimary: Color(0xFFFFFCF7),
    secondary: Color(0xFF5D7062),
    textPrimary: Color(0xFF24201B),
    textSecondary: Color(0xFF6A6156),
  ),
  StrataThemePreset(
    id: 'pure_oled',
    name: 'Pure OLED',
    description: 'True black with cool silver-blue.',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF0E1013),
    surfaceElevated: Color(0xFF171A20),
    border: Color(0xFF232832),
    primary: Color(0xFF9FB8D6),
    onPrimary: Color(0xFF09111B),
    secondary: Color(0xFF7B8E9F),
    textPrimary: Color(0xFFF0F3F7),
    textSecondary: Color(0xFF8C96A4),
  ),
  StrataThemePreset(
    id: 'sage_sand',
    name: 'Sage & Sand',
    description: 'Botanical mist with calm eucalyptus.',
    brightness: Brightness.light,
    background: Color(0xFFF2F4EF),
    surface: Color(0xFFF9FAF7),
    surfaceElevated: Color(0xFFE5EAE0),
    border: Color(0xFFD2DACB),
    primary: Color(0xFF4F6D59),
    onPrimary: Color(0xFFF7FBF8),
    secondary: Color(0xFF9A7B56),
    textPrimary: Color(0xFF1F2721),
    textSecondary: Color(0xFF5B695F),
  ),
  StrataThemePreset(
    id: 'forest_moss',
    name: 'Forest Moss',
    description: 'Deep pine with muted lichen-gold.',
    brightness: Brightness.dark,
    background: Color(0xFF101713),
    surface: Color(0xFF17201B),
    surfaceElevated: Color(0xFF202B25),
    border: Color(0xFF2B3A32),
    primary: Color(0xFFA7B87C),
    onPrimary: Color(0xFF141B0E),
    secondary: Color(0xFF7E9D8A),
    textPrimary: Color(0xFFE7EDE8),
    textSecondary: Color(0xFF93A398),
  ),
  StrataThemePreset(
    id: 'midnight_indigo',
    name: 'Midnight Indigo',
    description: 'Twilight navy with soft periwinkle.',
    brightness: Brightness.dark,
    background: Color(0xFF10131E),
    surface: Color(0xFF171B29),
    surfaceElevated: Color(0xFF202638),
    border: Color(0xFF2C344A),
    primary: Color(0xFFA5B4E6),
    onPrimary: Color(0xFF121728),
    secondary: Color(0xFF7A94B5),
    textPrimary: Color(0xFFE8ECF7),
    textSecondary: Color(0xFF929BB5),
  ),
  StrataThemePreset(
    id: 'terracotta_clay',
    name: 'Terracotta Clay',
    description: 'Sunbaked sand with muted rust.',
    brightness: Brightness.light,
    background: Color(0xFFF7EFEA),
    surface: Color(0xFFFDF8F4),
    surfaceElevated: Color(0xFFEEE0D7),
    border: Color(0xFFE0CBC0),
    primary: Color(0xFFB55D43),
    onPrimary: Color(0xFFFFFBF8),
    secondary: Color(0xFF6B7B69),
    textPrimary: Color(0xFF2A1E1A),
    textSecondary: Color(0xFF735E56),
  ),
  StrataThemePreset(
    id: 'nordic_slate',
    name: 'Nordic Slate',
    description: 'Crisp pale mist with fjord blue-gray.',
    brightness: Brightness.light,
    background: Color(0xFFF1F4F6),
    surface: Color(0xFFF9FBFC),
    surfaceElevated: Color(0xFFE3E9EE),
    border: Color(0xFFD0D9E0),
    primary: Color(0xFF455D73),
    onPrimary: Color(0xFFF8FBFE),
    secondary: Color(0xFF6E8291),
    textPrimary: Color(0xFF1C242B),
    textSecondary: Color(0xFF5A6875),
  ),
  StrataThemePreset(
    id: 'deep_espresso',
    name: 'Deep Espresso',
    description: 'Roasted umber with warm amber.',
    brightness: Brightness.dark,
    background: Color(0xFF16110E),
    surface: Color(0xFF201814),
    surfaceElevated: Color(0xFF2A201B),
    border: Color(0xFF392B24),
    primary: Color(0xFFD99E66),
    onPrimary: Color(0xFF1E130B),
    secondary: Color(0xFFA78A79),
    textPrimary: Color(0xFFF2E9E1),
    textSecondary: Color(0xFFA89588),
  ),
  StrataThemePreset(
    id: 'soft_lavender',
    name: 'Soft Lavender',
    description: 'Quiet lilac pearl with muted plum.',
    brightness: Brightness.light,
    background: Color(0xFFF4F1F6),
    surface: Color(0xFFFAF8FC),
    surfaceElevated: Color(0xFFE9E3EE),
    border: Color(0xFFD8CFE0),
    primary: Color(0xFF6B5680),
    onPrimary: Color(0xFFFBF9FD),
    secondary: Color(0xFF8C7A96),
    textPrimary: Color(0xFF241E2B),
    textSecondary: Color(0xFF655A70),
  ),
  StrataThemePreset(
    id: 'eink_light',
    name: 'E-Ink Light',
    description: 'Paper-sharp grayscale, zero color noise.',
    brightness: Brightness.light,
    background: Color(0xFFF4F4F2),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFE8E8E6),
    border: Color(0xFFCCCCCC),
    primary: Color(0xFF1A1A1A),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF555555),
    textPrimary: Color(0xFF141414),
    textSecondary: Color(0xFF5C5C5C),
  ),
  StrataThemePreset(
    id: 'eink_dark',
    name: 'E-Ink Dark',
    description: 'Pure monochrome for quiet evenings.',
    brightness: Brightness.dark,
    background: Color(0xFF121212),
    surface: Color(0xFF1A1A1A),
    surfaceElevated: Color(0xFF242424),
    border: Color(0xFF333333),
    primary: Color(0xFFEAEAEA),
    onPrimary: Color(0xFF121212),
    secondary: Color(0xFFA0A0A0),
    textPrimary: Color(0xFFF2F2F2),
    textSecondary: Color(0xFF9A9A9A),
  ),
];

StrataThemePreset resolveStrataTheme(String id) {
  for (final preset in strataThemes) {
    if (preset.id == id) return preset;
  }
  return strataThemes.first;
}
