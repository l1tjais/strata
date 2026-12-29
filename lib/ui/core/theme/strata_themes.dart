import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../domain/models/app_settings.dart';

/// Semantic chart & pillar accent tokens layered alongside `ShadColorScheme`.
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
      relationshipsSoft:
          relationshipsSoft ?? this.relationshipsSoft,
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

/// Official `ui.shadcn.com` theme preset backed by [ShadColorScheme].
class StrataThemePreset {
  const StrataThemePreset({
    required this.id,
    required this.schemeName,
    required this.name,
    required this.description,
    required this.brightness,
    this.presetPrimary,
    this.presetBackground,
  });

  final String id;
  final String schemeName;
  final String name;
  final String description;
  final Brightness brightness;
  final Color? presetPrimary;
  final Color? presetBackground;

  bool get isDark => brightness == Brightness.dark;

  ShadColorScheme baseColorScheme({Color? accentOverride}) {
    final base = ShadColorScheme.fromName(schemeName, brightness: brightness);
    final effectivePrimary = accentOverride ?? presetPrimary;
    final effectiveBackground = presetBackground ?? base.background;
    if (effectivePrimary == null) {
      return presetBackground == null
          ? base
          : base.copyWith(background: effectiveBackground);
    }
    final onPrimary =
        ThemeData.estimateBrightnessForColor(effectivePrimary) == Brightness.dark
            ? Colors.white
            : const Color(0xFF09090B);
    return base.copyWith(
      background: effectiveBackground,
      primary: effectivePrimary,
      primaryForeground: onPrimary,
      ring: effectivePrimary,
    );
  }

  // Convenience getters matching the shadcn scheme for swatch previews.
  Color get background => baseColorScheme().background;
  Color get surface => baseColorScheme().card;
  Color get border => baseColorScheme().border;
  Color get textPrimary => baseColorScheme().foreground;
  Color get textSecondary => baseColorScheme().mutedForeground;
  Color get defaultAccent => baseColorScheme().primary;

  // Classic shadcn/ui chart series hues (high clarity on both light & dark).
  Color get mind => isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
  Color get body => isDark ? const Color(0xFF34D399) : const Color(0xFF16A34A);
  Color get money => isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
  Color get relationships =>
      isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);
  Color get coral => isDark ? const Color(0xFFFB923C) : const Color(0xFFEA580C);

  StrataPalette toPalette({Color? accentOverride}) {
    final cs = baseColorScheme(accentOverride: accentOverride);
    final softAlpha = isDark ? 0.16 : 0.10;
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
      cardAlt: cs.muted,
      border: cs.border,
      textPrimary: cs.foreground,
      textSecondary: cs.mutedForeground,
      accent: cs.primary,
      shadowColor: isDark
          ? Colors.black.withValues(alpha: 0.25)
          : Colors.black.withValues(alpha: 0.04),
    );
  }

  ShadThemeData toShadTheme({Color? accentOverride}) {
    return ShadThemeData(
      brightness: brightness,
      colorScheme: baseColorScheme(accentOverride: accentOverride),
      radius: BorderRadius.circular(10),
    );
  }

  ThemeData toThemeData({Color? accentOverride}) {
    final cs = baseColorScheme(accentOverride: accentOverride);
    final palette = toPalette(accentOverride: accentOverride);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: cs.primary,
      onPrimary: cs.primaryForeground,
      primaryContainer: cs.muted,
      onPrimaryContainer: cs.foreground,
      secondary: cs.secondary,
      onSecondary: cs.secondaryForeground,
      secondaryContainer: cs.muted,
      onSecondaryContainer: cs.foreground,
      error: cs.destructive,
      onError: cs.destructiveForeground,
      surface: cs.card,
      onSurface: cs.foreground,
      onSurfaceVariant: cs.mutedForeground,
      outline: cs.border,
      outlineVariant: cs.border,
    );

    const tabular = [FontFeature.tabularFigures()];

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: cs.background,
      canvasColor: cs.background,
      dividerColor: cs.border,
      splashFactory: InkSparkle.splashFactory,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: cs.background,
        foregroundColor: cs.foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: cs.foreground,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: cs.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: cs.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.primaryForeground,
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.foreground,
          side: BorderSide(color: cs.border),
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.foreground,
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return isDark ? cs.background : Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cs.primary;
          return cs.input;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: cs.primary,
        inactiveTrackColor: cs.muted,
        thumbColor: cs.primary,
        overlayColor: cs.primary.withValues(alpha: 0.12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.input),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.input),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.ring, width: 1.5),
        ),
        hintStyle: TextStyle(color: cs.mutedForeground),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          side: BorderSide(color: cs.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: cs.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cs.card,
        selectedColor: cs.secondary,
        side: BorderSide(color: cs.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: TextStyle(
          color: cs.foreground,
          fontWeight: FontWeight.w500,
          fontSize: 12.5,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: cs.muted,
          selectedBackgroundColor: cs.card,
          selectedForegroundColor: cs.foreground,
          foregroundColor: cs.mutedForeground,
          side: BorderSide(color: cs.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? cs.foreground : cs.foreground,
        contentTextStyle: TextStyle(
          color: cs.background,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          color: cs.foreground,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.9,
          height: 1.15,
          fontFeatures: tabular,
        ),
        headlineMedium: TextStyle(
          color: cs.foreground,
          fontSize: 23,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.2,
          fontFeatures: tabular,
        ),
        headlineSmall: TextStyle(
          color: cs.foreground,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          height: 1.25,
          fontFeatures: tabular,
        ),
        titleMedium: TextStyle(
          color: cs.foreground,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          fontFeatures: tabular,
        ),
        titleSmall: TextStyle(
          color: cs.foreground,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          fontFeatures: tabular,
        ),
        bodyLarge: TextStyle(
          color: cs.foreground,
          fontSize: 14.5,
          height: 1.45,
          fontFeatures: tabular,
        ),
        bodyMedium: TextStyle(
          color: cs.mutedForeground,
          fontSize: 13.5,
          height: 1.45,
          fontFeatures: tabular,
        ),
        bodySmall: TextStyle(
          color: cs.mutedForeground,
          fontSize: 12,
          height: 1.35,
          fontFeatures: tabular,
        ),
        labelLarge: TextStyle(
          color: cs.foreground,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        labelSmall: TextStyle(
          color: cs.mutedForeground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

const List<Color> kCustomAccentOptions = [
  Color(0xFF18181B), // Zinc
  Color(0xFF65E83A), // Flexdots Lime
  Color(0xFF2563EB), // Blue
  Color(0xFF16A34A), // Green
  Color(0xFFD97706), // Amber
  Color(0xFFE11D48), // Rose
  Color(0xFFEA580C), // Orange
  Color(0xFF0D9488), // Teal
  Color(0xFF7C3AED), // Violet
  Color(0xFF0EA5E9), // Sky
  Color(0xFF475569), // Slate
];

const List<StrataThemePreset> strataThemes = [
  StrataThemePreset(
    id: 'zinc_light',
    schemeName: 'zinc',
    name: 'Zinc Light',
    description: 'Signature shadcn crisp monochrome.',
    brightness: Brightness.light,
  ),
  StrataThemePreset(
    id: 'zinc_dark',
    schemeName: 'zinc',
    name: 'Zinc Dark',
    description: 'Signature shadcn dark studio.',
    brightness: Brightness.dark,
  ),
  StrataThemePreset(
    id: 'slate_light',
    schemeName: 'slate',
    name: 'Slate Light',
    description: 'Cool refined blue-gray neutral.',
    brightness: Brightness.light,
  ),
  StrataThemePreset(
    id: 'slate_dark',
    schemeName: 'slate',
    name: 'Slate Dark',
    description: 'Deep slate surfaces with crisp contrast.',
    brightness: Brightness.dark,
  ),
  StrataThemePreset(
    id: 'stone_light',
    schemeName: 'stone',
    name: 'Stone Light',
    description: 'Warm neutral paper aesthetic.',
    brightness: Brightness.light,
  ),
  StrataThemePreset(
    id: 'stone_dark',
    schemeName: 'stone',
    name: 'Stone Dark',
    description: 'Warm charcoal with soft edges.',
    brightness: Brightness.dark,
  ),
  StrataThemePreset(
    id: 'blue_light',
    schemeName: 'blue',
    name: 'Blue Light',
    description: 'Clean white with sharp cobalt actions.',
    brightness: Brightness.light,
  ),
  StrataThemePreset(
    id: 'blue_dark',
    schemeName: 'blue',
    name: 'Blue Dark',
    description: 'Midnight neutral with vivid blue.',
    brightness: Brightness.dark,
  ),
  StrataThemePreset(
    id: 'green_light',
    schemeName: 'green',
    name: 'Green Light',
    description: 'Crisp canvas with emerald primary.',
    brightness: Brightness.light,
  ),
  StrataThemePreset(
    id: 'green_dark',
    schemeName: 'green',
    name: 'Green Dark',
    description: 'Deep dark with bright emerald accent.',
    brightness: Brightness.dark,
  ),
  StrataThemePreset(
    id: 'rose_light',
    schemeName: 'rose',
    name: 'Rose Light',
    description: 'Minimal light with warm rose accent.',
    brightness: Brightness.light,
  ),
  StrataThemePreset(
    id: 'rose_dark',
    schemeName: 'rose',
    name: 'Rose Dark',
    description: 'Sleek dark with vivid rose primary.',
    brightness: Brightness.dark,
  ),
  StrataThemePreset(
    id: 'flexdots_dark',
    schemeName: 'zinc',
    name: 'Flexdots Obsidian',
    description: 'Deep obsidian canvas with neon lime.',
    brightness: Brightness.dark,
    presetPrimary: Color(0xFF65E83A),
    presetBackground: Color(0xFF09090B),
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
