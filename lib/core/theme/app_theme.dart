// lib/core/theme/app_theme.dart
//
// Identidade CARTADA — Grafite & Vermelho carta (ver docs/cartada-identidade-para-mete-marcha.md).
// Fonte única de tokens: cor, tipografia, raio. Nenhuma tela deve declarar cor fora daqui.
//
// Regra de contraste (WCAG, já calculada — não rederive sem recalcular):
// - #A3231F sobre grafite #17191C = 2.36 — REPROVADO. O vermelho profundo nunca é
//   texto/ícone sobre fundo escuro; é fundo de botão com texto #F6F4EF (6.78)
//   ou texto sobre branco quente (6.78).
// - No tema escuro, o acento de ícone/texto grande é #D9443A (4.06 sobre grafite).
// - Texto normal sempre AA (>= 4.5): usar os getters context.* (aware de tema)
//   em vez das constantes cruas quando o texto pode aparecer nos dois temas.

import 'package:flutter/material.dart';

class AppColors {
  // ── Base CARTADA ───────────────────────────────────────────────────
  static const graphite = Color(0xFF17191C);
  static const warmWhite = Color(0xFFF6F4EF);
  static const warmSurface = Color(0xFFECE9E2);

  // ── Dark ───────────────────────────────────────────────────────────
  static const background = graphite;
  static const surface = Color(0xFF1E2023);
  static const card = Color(0xFF26282C);
  static const divider = Color(0xFF414449);
  static const onBackground = warmWhite;
  static const onSurface = Color(0xFFB8B2A7);

  // ── Light ──────────────────────────────────────────────────────────
  static const lightBackground = warmWhite;
  static const lightSurface = warmSurface;
  static const lightCard = Color(0xFFFFFFFF);
  static const lightDivider = Color(0xFFD9D2C3);
  static const lightOnBackground = graphite;
  static const lightOnSurface = Color(0xFF5C5A54);

  // ── Vermelho carta ─────────────────────────────────────────────────
  static const primary = Color(0xFFA3231F); // fundo de ação (texto warmWhite)
  static const primaryLight =
      Color(0xFFD9443A); // acento no escuro (ícone/texto grande)
  static const primaryDark = Color(0xFF7E1B18);
  static const onPrimary = warmWhite;
  static const lightOnPrimary = warmWhite;

  // ── Semânticas dessaturadas ────────────────────────────────────────
  // Constantes cruas servem para gráficos/ícones grandes nos dois temas.
  // Para texto corrido, preferir context.success/warning/info/error (aware).
  static const success = Color(0xFF4A7C59);
  static const successOnDark = Color(0xFF7FB08A);
  static const successOnLight = Color(0xFF2F6B3C);
  static const warning = Color(0xFFB7791F);
  static const warningOnDark = Color(0xFFD9A441);
  static const warningOnLight = Color(0xFF8A5E14);
  static const info = Color(0xFF4A6FA5);
  static const infoOnDark = Color(0xFF7FA3C7);
  static const infoOnLight = Color(0xFF2F4E73);
  static const error = Color(0xFFA3231F);
  static const errorOnDark = Color(0xFFE0705F);
  static const errorOnLight = Color(0xFFA3231F);

  // ── Neutros quentes / mídia ────────────────────────────────────────
  static const warmGray = Color(0xFF8A8578);
  static const skip = warmGray;
  static const scrim = graphite; // fundos de foto/vídeo em tela cheia
  static const onScrim = warmWhite;

  // ── Medalhas (somente dentro do card de conquistas, dessaturadas) ──
  static const medalBronze = Color(0xFF9A6B4F);
  static const medalBronzeLight = Color(0xFFB08A67);
  static const medalSilver = Color(0xFF8E9396);
  static const medalSilverLight = Color(0xFFC9CCCE);
  static const medalGold = Color(0xFFA98F4E);
  static const medalGoldLight = Color(0xFFCBB877);

  // ── Paleta de gráfico de pizza (tons terrosos, distinguíveis) ──────
  static const musclePalette = <Color>[
    Color(0xFFA3231F),
    Color(0xFFB07D3C),
    Color(0xFF6B7F5E),
    Color(0xFF54677F),
    Color(0xFF77688C),
    Color(0xFF8A5A44),
    Color(0xFF5F7470),
    Color(0xFF9A6B4F),
    Color(0xFF4A6FA5),
    Color(0xFF7A6A53),
  ];

  // ── Cores dos Treinos (A, B, C…) — terrosas/monos, nunca arco-íris ─
  static Color getWorkoutColor(String letter) {
    switch (letter.toUpperCase()) {
      case 'A':
        return const Color(0xFFC0503C);
      case 'B':
        return const Color(0xFF6B7F5E);
      case 'C':
        return const Color(0xFF5F7690);
      case 'D':
        return const Color(0xFFB07D3C);
      case 'E':
        return const Color(0xFF77688C);
      default:
        return warmGray;
    }
  }
}

class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

/// Estilos IBM Plex Mono: série/reps/carga/tempo, metadados e descritores.
class AppTextStyles {
  static const monoFamily = 'IBM Plex Mono';
  static const uiFamily = 'Archivo';

  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
    double? height,
  }) =>
      TextStyle(
        fontFamily: monoFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  /// Descritor em caixa alta com espaçamento (ex.: "SÉRIE 3 · 10 REPS").
  static TextStyle descriptor(Color color, {double fontSize = 11}) => mono(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 1.2,
      );
}

class AppTheme {
  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        background: AppColors.background,
        surface: AppColors.surface,
        card: AppColors.card,
        divider: AppColors.divider,
        onBackground: AppColors.onBackground,
        onSurface: AppColors.onSurface,
        accent: AppColors.primaryLight,
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        background: AppColors.lightBackground,
        surface: AppColors.lightSurface,
        card: AppColors.lightCard,
        divider: AppColors.lightDivider,
        onBackground: AppColors.lightOnBackground,
        onSurface: AppColors.lightOnSurface,
        accent: AppColors.primary,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color card,
    required Color divider,
    required Color onBackground,
    required Color onSurface,
    required Color accent,
  }) {
    final isDark = brightness == Brightness.dark;
    TextStyle t(double size, FontWeight w, Color c, {double? ls, double? h}) =>
        TextStyle(
          fontFamily: AppTextStyles.uiFamily,
          fontSize: size,
          fontWeight: w,
          color: c,
          letterSpacing: ls,
          height: h,
        );

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: AppTextStyles.uiFamily,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: isDark ? AppColors.primaryDark : AppColors.primary,
        onPrimaryContainer: AppColors.warmWhite,
        secondary: AppColors.warmGray,
        onSecondary: AppColors.warmWhite,
        tertiary: isDark ? AppColors.infoOnDark : AppColors.infoOnLight,
        onTertiary: AppColors.warmWhite,
        error: AppColors.error,
        onError: AppColors.warmWhite,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurface,
        surfaceContainerLowest: card,
        surfaceContainerLow: surface,
        surfaceContainer: card,
        surfaceContainerHigh: isDark ? AppColors.card : AppColors.lightCard,
        surfaceContainerHighest:
            isDark ? const Color(0xFF2E3036) : AppColors.warmWhite,
        outline: divider,
        outlineVariant: divider,
        shadow: AppColors.graphite,
        scrim: AppColors.scrim,
        inverseSurface: onBackground,
        onInverseSurface: background,
        inversePrimary: accent,
      ),
      scaffoldBackgroundColor: background,
      cardColor: card,
      dividerColor: divider,

      // ── AppBar ──────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: t(18, FontWeight.w700, onBackground, ls: 0.3),
      ),

      // ── Buttons (alvo mínimo de 48dp) ───────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: surface,
          disabledForegroundColor: onSurface,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: t(15, FontWeight.w700, AppColors.onPrimary, ls: 0.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: surface,
          disabledForegroundColor: onSurface,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: t(15, FontWeight.w700, AppColors.onPrimary, ls: 0.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onBackground,
          side: BorderSide(color: divider),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: t(15, FontWeight.w600, onBackground),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          minimumSize: const Size(48, 48),
          textStyle: t(15, FontWeight.w600, accent),
        ),
      ),

      // ── Inputs ──────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        labelStyle: t(14, FontWeight.w500, onSurface),
        hintStyle: t(14, FontWeight.w400, onSurface.withValues(alpha: 0.75)),
      ),

      // ── Card (raio único lg=16) ─────────────────────────────────
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: divider),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      ),

      // ── Chip único ──────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: AppColors.primary,
        disabledColor: surface,
        labelStyle: t(13, FontWeight.w600, onBackground),
        secondaryLabelStyle: t(13, FontWeight.w600, onBackground),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          side: BorderSide(color: divider),
        ),
        showCheckmark: false,
      ),

      // ── Dialog / BottomSheet ────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: divider),
        ),
        titleTextStyle: t(18, FontWeight.w700, onBackground),
        contentTextStyle: t(14, FontWeight.w400, onSurface),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: card,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
        ),
      ),

      // ── TabBar ──────────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        indicatorColor: accent,
        dividerColor: divider,
        labelColor: onBackground,
        unselectedLabelColor: onSurface,
        labelStyle: t(13, FontWeight.w700, onBackground),
        unselectedLabelStyle: t(13, FontWeight.w500, onSurface),
      ),

      // ── Switch / Slider ─────────────────────────────────────────
      switchTheme: SwitchThemeData(
        // Ligado = sucesso dessaturado (vermelho leria como alerta).
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.onPrimary
                : onSurface),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? (isDark ? AppColors.successOnDark : AppColors.successOnLight)
                : surface),
        trackOutlineColor: WidgetStateProperty.all(divider),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: divider,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.15),
      ),

      // ── ListTile ────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        iconColor: onSurface,
        textColor: onBackground,
      ),

      // ── BottomNav ───────────────────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: onSurface,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: t(11, FontWeight.w600, accent),
        unselectedLabelStyle: t(11, FontWeight.w400, onSurface),
      ),

      // ── SnackBar ────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: card,
        contentTextStyle: t(14, FontWeight.w500, onBackground),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(color: divider),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      // ── ProgressIndicator ───────────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: divider,
      ),

      // ── Segmented Button ────────────────────────────────────────
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : surface),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.onPrimary
                  : onSurface),
          side: WidgetStateProperty.all(BorderSide(color: divider)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.md)),
          ),
        ),
      ),

      // ── Typography (Archivo; mono fica nos estilos de número) ───
      textTheme: TextTheme(
        displayLarge: t(40, FontWeight.w800, onBackground, h: 1.1),
        displayMedium: t(32, FontWeight.w800, onBackground, h: 1.15),
        headlineLarge: t(28, FontWeight.w800, onBackground, h: 1.15),
        headlineMedium: t(24, FontWeight.w700, onBackground, h: 1.2),
        titleLarge: t(20, FontWeight.w700, onBackground),
        titleMedium: t(16, FontWeight.w600, onBackground),
        titleSmall: t(14, FontWeight.w600, onBackground),
        bodyLarge: t(16, FontWeight.w400, onBackground),
        bodyMedium: t(14, FontWeight.w400, onSurface),
        bodySmall: t(12, FontWeight.w400, onSurface),
        labelLarge: t(14, FontWeight.w700, AppColors.onPrimary),
        labelMedium: t(12, FontWeight.w600, onSurface),
        labelSmall: t(11, FontWeight.w600, onSurface, ls: 0.8),
      ),
    );
  }
}

extension ThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get onBackground =>
      isDark ? AppColors.onBackground : AppColors.lightOnBackground;
  Color get onSurface =>
      isDark ? AppColors.onSurface : AppColors.lightOnSurface;
  Color get divider => isDark ? AppColors.divider : AppColors.lightDivider;
  Color get cardColor => isDark ? AppColors.card : AppColors.lightCard;
  Color get surfaceColor => isDark ? AppColors.surface : AppColors.lightSurface;

  /// Acento de ação aware de tema: #D9443A no escuro, #A3231F no claro.
  /// Nunca usar o vermelho profundo como cor sobre fundo escuro.
  Color get accent => isDark ? AppColors.primaryLight : AppColors.primary;

  Color get success =>
      isDark ? AppColors.successOnDark : AppColors.successOnLight;
  Color get warning =>
      isDark ? AppColors.warningOnDark : AppColors.warningOnLight;
  Color get info => isDark ? AppColors.infoOnDark : AppColors.infoOnLight;
  Color get error => isDark ? AppColors.errorOnDark : AppColors.errorOnLight;
}
