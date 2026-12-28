import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_settings.dart';

class StrataPalette extends ThemeExtension<StrataPalette> {
  const StrataPalette({
    required this.mind,
    required this.mindSoft,
    required this.body,
    required this.bodySoft,
    required this.money,
    required this.moneySoft,
    required this.relationships,
    required this.relationshipsSoft,
    required this.coral,
    required this.cardAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.shadowColor,
  });

  final Color mind;
  final Color mindSoft;
  final Color body;
  final Color bodySoft;
  final Color money;
  final Color moneySoft;
  final Color relationships;
  final Color relationshipsSoft;
  final Color coral;
  final Color cardAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color shadowColor;

  Color colorForPillar(String pillarId) {
    return switch (pillarId) {
      'mind' => mind,
      'body' => body,
      'money' => money,
      'relationships' => relationships,
      _ => accent,
    };
  }

  Color softForPillar(String pillarId) {
    return switch (pillarId) {
      'mind' => mindSoft,
      'body' => bodySoft,
      'money' => moneySoft,
      'relationships' => relationshipsSoft,
      _ => cardAlt,
    };
  }

  @override
  StrataPalette copyWith({
    Color? mind,
    Color? mindSoft,
    Color? body,
    Color? bodySoft,
    Color? money,
    Color? moneySoft,
    Color? relationships,
    Color? relationshipsSoft,
    Color? coral,
    Color? cardAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? shadowColor,
  }) {
    return StrataPalette(
      mind: mind ?? this.mind,
      mindSoft: mindSoft ?? this.mindSoft,
      body: body ?? this.body,
      bodySoft: bodySoft ?? this.bodySoft,
      money: money ?? this.money,
      moneySoft: moneySoft ?? this.moneySoft,
      relationships: relationships ?? this.relationships,
      relationshipsSoft: relationshipsSoft ?? this.relationshipsSoft,
      coral: coral ?? this.coral,
      cardAlt: cardAlt ?? this.cardAlt,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  StrataPalette lerp(ThemeExtension<StrataPalette>? other, double t) {
    if (other is! StrataPalette) return this;
    return StrataPalette(
      mind: Color.lerp(mind, other.mind, t)!,
      mindSoft: Color.lerp(mindSoft, other.mindSoft, t)!,
      body: Color.lerp(body, other.body, t)!,
      bodySoft: Color.lerp(bodySoft, other.bodySoft, t)!,
      money: Color.lerp(money, other.money, t)!,
      moneySoft: Color.lerp(moneySoft, other.moneySoft, t)!,
      relationships: Color.lerp(relationships, other.relationships, t)!,
      relationshipsSoft:
          Color.lerp(relationshipsSoft, other.relationshipsSoft, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      cardAlt: Color.lerp(cardAlt, other.cardAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension StrataPaletteX on BuildContext {
  StrataPalette get strataPalette =>
      Theme.of(this).extension<StrataPalette>() ??
      strataThemes.first.toPalette();
}

class StrataThemePreset {
  const StrataThemePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.cardAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.mind,
    required this.body,
    required this.money,
    required this.relationships,
    required this.coral,
    required this.defaultAccent,
  });

  final String id;
  final String name;
  final String description;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color cardAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color mind;
  final Color body;
  final Color money;
  final Color relationships;
  final Color coral;
  final Color defaultAccent;

  bool get isDark => brightness == Brightness.dark;

  StrataPalette toPalette({Color? accentOverride}) {
    final softAlpha = isDark ? 0.16 : 0.11;
    final resolvedAccent = accentOverride ?? defaultAccent;
    return StrataPalette(
      mind: mind,
      mindSoft: mind.withValues(alpha: softAlpha),
      body: body,
      bodySoft: body.withValues(alpha: softAlpha),
      money: money,
      moneySoft: money.withValues(alpha: softAlpha),
      relationships: relationships,
      relationshipsSoft: relationships.withValues(alpha: softAlpha),
      coral: coral,
      cardAlt: cardAlt,
      border: border,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      accent: resolvedAccent,
      shadowColor: isDark
          ? Colors.black.withValues(alpha: 0.28)
          : const Color(0xFF111827).withValues(alpha: 0.055),
    );
  }

  ThemeData toThemeData({Color? accentOverride}) {
    final palette = toPalette(accentOverride: accentOverride);
    final accent = palette.accent;
    final onAccent = ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
        ? Colors.white
        : const Color(0xFF111318);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      primaryContainer: accent.withValues(alpha: isDark ? 0.2 : 0.12),
      onPrimaryContainer: textPrimary,
      secondary: body,
      onSecondary: Colors.white,
      secondaryContainer: cardAlt,
      onSecondaryContainer: textPrimary,
      error: coral,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border.withValues(alpha: 0.7),
    );

    const tabular = [FontFeature.tabularFigures()];

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: border,
      splashFactory: InkSparkle.splashFactory,
      extensions: [palette],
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
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: border),
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          foregroundColor: accent,
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return cardAlt;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return border;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: border,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardAlt,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: TextStyle(color: textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardAlt,
        selectedColor: accent.withValues(alpha: isDark ? 0.24 : 0.14),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          color: textPrimary,
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.9,
          height: 1.12,
          fontFeatures: tabular,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.18,
          fontFeatures: tabular,
        ),
        headlineSmall: TextStyle(
          color: textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          height: 1.24,
          fontFeatures: tabular,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
          fontFeatures: tabular,
        ),
        titleSmall: TextStyle(
          color: textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          fontFeatures: tabular,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 15,
          height: 1.42,
          fontFeatures: tabular,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 13.5,
          height: 1.42,
          fontFeatures: tabular,
        ),
        bodySmall: TextStyle(
          color: textSecondary,
          fontSize: 12,
          height: 1.32,
          fontFeatures: tabular,
        ),
        labelLarge: TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: TextStyle(
          color: textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.65,
        ),
      ),
    );
  }
}

const List<Color> kCustomAccentOptions = [
  Color(0xFF2E5BFF), // Cobalt
  Color(0xFF00B36B), // Emerald
  Color(0xFFD9820B), // Amber
  Color(0xFFE13662), // Rose
  Color(0xFFF25749), // Coral
  Color(0xFF0EA5E9), // Sky
  Color(0xFF0D9488), // Teal
  Color(0xFF5B5CE6), // Indigo
  Color(0xFF1C1917), // Ink
  Color(0xFF7C3AED), // Iris
];

const List<StrataThemePreset> strataThemes = [
  StrataThemePreset(
    id: 'daylight_crisp',
    name: 'Daylight Crisp',
    description: 'Clean porcelain with vivid pillar rings.',
    brightness: Brightness.light,
    background: Color(0xFFF3F4F8),
    surface: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFF6F7FA),
    border: Color(0xFFE6E8EF),
    textPrimary: Color(0xFF111318),
    textSecondary: Color(0xFF667085),
    mind: Color(0xFF2E5BFF),
    body: Color(0xFF00B36B),
    money: Color(0xFFD9820B),
    relationships: Color(0xFFE13662),
    coral: Color(0xFFF25749),
    defaultAccent: Color(0xFF2E5BFF),
  ),
  StrataThemePreset(
    id: 'graphite_vivid',
    name: 'Graphite Vivid',
    description: 'Matte dark slate with sharp bright accents.',
    brightness: Brightness.dark,
    background: Color(0xFF0E1015),
    surface: Color(0xFF181B22),
    cardAlt: Color(0xFF212530),
    border: Color(0xFF282D3B),
    textPrimary: Color(0xFFF5F7FB),
    textSecondary: Color(0xFF949EB2),
    mind: Color(0xFF5E86FF),
    body: Color(0xFF1FD189),
    money: Color(0xFFF5A623),
    relationships: Color(0xFFF45B84),
    coral: Color(0xFFFF7061),
    defaultAccent: Color(0xFF5E86FF),
  ),
  StrataThemePreset(
    id: 'warm_alabaster',
    name: 'Warm Alabaster',
    description: 'Editorial stone white with deep ink contrast.',
    brightness: Brightness.light,
    background: Color(0xFFF6F3EE),
    surface: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFF1EDE6),
    border: Color(0xFFE7E1D6),
    textPrimary: Color(0xFF1C1917),
    textSecondary: Color(0xFF6F665B),
    mind: Color(0xFF2852DE),
    body: Color(0xFF0D9F6E),
    money: Color(0xFFC97A0A),
    relationships: Color(0xFFD93B5E),
    coral: Color(0xFFE05A47),
    defaultAccent: Color(0xFF1C1917),
  ),
  StrataThemePreset(
    id: 'midnight_ink',
    name: 'Midnight Ink',
    description: 'Deep navy surfaces with crisp sky highlights.',
    brightness: Brightness.dark,
    background: Color(0xFF0C1220),
    surface: Color(0xFF151E31),
    cardAlt: Color(0xFF1D2940),
    border: Color(0xFF24324E),
    textPrimary: Color(0xFFF2F6FF),
    textSecondary: Color(0xFF8FA3C4),
    mind: Color(0xFF60A5FA),
    body: Color(0xFF34D399),
    money: Color(0xFFFBBF24),
    relationships: Color(0xFFF472B6),
    coral: Color(0xFFFB7185),
    defaultAccent: Color(0xFF60A5FA),
  ),
  StrataThemePreset(
    id: 'pure_oled',
    name: 'Pure OLED',
    description: 'True black canvas tuned for 120Hz OLED.',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF121419),
    cardAlt: Color(0xFF1C1F27),
    border: Color(0xFF242834),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF8E96A8),
    mind: Color(0xFF4C82FF),
    body: Color(0xFF1BD988),
    money: Color(0xFFFFB020),
    relationships: Color(0xFFFF5484),
    coral: Color(0xFFFF6B5E),
    defaultAccent: Color(0xFF4C82FF),
  ),
  StrataThemePreset(
    id: 'nordic_mist',
    name: 'Nordic Mist',
    description: 'Cool airy blue-gray with clean sea accents.',
    brightness: Brightness.light,
    background: Color(0xFFEEF2F7),
    surface: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFE6ECF4),
    border: Color(0xFFD9E1EC),
    textPrimary: Color(0xFF132030),
    textSecondary: Color(0xFF596B80),
    mind: Color(0xFF2563EB),
    body: Color(0xFF0D9488),
    money: Color(0xFFD97706),
    relationships: Color(0xFFDB2777),
    coral: Color(0xFFE85A4F),
    defaultAccent: Color(0xFF2563EB),
  ),
  StrataThemePreset(
    id: 'botanical_studio',
    name: 'Botanical Studio',
    description: 'Fresh pale sage with crisp emerald energy.',
    brightness: Brightness.light,
    background: Color(0xFFF2F6F3),
    surface: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFE9F0EB),
    border: Color(0xFFD7E2DA),
    textPrimary: Color(0xFF142119),
    textSecondary: Color(0xFF566B5E),
    mind: Color(0xFF2563EB),
    body: Color(0xFF10A35A),
    money: Color(0xFFCA8A04),
    relationships: Color(0xFFE14467),
    coral: Color(0xFFEC5B44),
    defaultAccent: Color(0xFF10A35A),
  ),
  StrataThemePreset(
    id: 'espresso_matte',
    name: 'Espresso Matte',
    description: 'Warm matte dark with honey & sage accents.',
    brightness: Brightness.dark,
    background: Color(0xFF151210),
    surface: Color(0xFF201B18),
    cardAlt: Color(0xFF2A2420),
    border: Color(0xFF362E29),
    textPrimary: Color(0xFFF7F2EC),
    textSecondary: Color(0xFFA89C92),
    mind: Color(0xFF6B98FF),
    body: Color(0xFF34D399),
    money: Color(0xFFF5B041),
    relationships: Color(0xFFF46D8A),
    coral: Color(0xFFF77861),
    defaultAccent: Color(0xFFF5B041),
  ),
];

StrataThemePreset resolveStrataTheme(String id) {
  for (final preset in strataThemes) {
    if (preset.id == id) return preset;
  }
  return strataThemes.first;
}

StrataThemePreset resolveActiveTheme(AppSettings settings, {DateTime? now}) {
  if (settings.autoDayNightTheme) {
    final hour = (now ?? DateTime.now()).hour;
    final isDaytime = hour >= 6 && hour < 19;
    return resolveStrataTheme(
      isDaytime ? settings.dayThemeId : settings.nightThemeId,
    );
  }
  return resolveStrataTheme(settings.themeId);
}
