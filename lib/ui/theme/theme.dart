/// Turns the tokens into the app theme: type scale, base component styles, focus rings and scrollbars.
library;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

/// The tokens of the current theme.
Tokens tokensOf(BuildContext context) => Theme.of(context).extension<Tokens>() ?? Tokens.light;

/// Builds the app theme from tokens. System fonts; 15px base text.
ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final t = dark ? Tokens.dark : Tokens.light;
  final base = ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(seedColor: Tokens.light.primary, brightness: brightness).copyWith(
      primary: t.primary,
      onPrimary: t.onPrimary,
      secondary: t.secondary,
      secondaryContainer: t.surface2,
      onSecondaryContainer: t.text,
      error: t.danger,
      surface: t.surface,
      onSurface: t.text,
      onSurfaceVariant: t.textMuted,
      surfaceContainerLow: t.surface,
      surfaceContainer: t.surface,
      surfaceContainerHigh: t.surface2,
      surfaceContainerHighest: t.surface3,
      surfaceTint: Colors.transparent,
      outline: t.control,
      outlineVariant: t.border,
    ),
    scaffoldBackgroundColor: t.bg,
    focusColor: t.accent.withValues(alpha: 0.2),
    extensions: [t],
  );

  final styles = base.textTheme.apply(bodyColor: t.text, displayColor: t.text);

  // A thick coral ring marks keyboard focus on every kind of button and chip.
  final ring = BorderSide(color: t.accent, width: 3);
  WidgetStateProperty<BorderSide?> edge(BorderSide? resting) =>
      WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.focused) ? ring : resting);
  const pill = ButtonStyle(
    shape: WidgetStatePropertyAll(StadiumBorder()),
    minimumSize: WidgetStatePropertyAll(Size(64, 40)),
  );
  final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.large));
  OutlineInputBorder field(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.medium),
    borderSide: BorderSide(color: color, width: width),
  );

  return base.copyWith(
    // copyWith on each style keeps the platform's system font.
    textTheme: styles.copyWith(
      headlineMedium: styles.headlineMedium?.copyWith(
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: styles.titleLarge?.copyWith(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700),
      titleMedium: styles.titleMedium?.copyWith(fontSize: 16.5, height: 1.35, fontWeight: FontWeight.w700),
      bodyLarge: styles.bodyLarge?.copyWith(fontSize: 16, height: 1.55),
      bodyMedium: styles.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
      bodySmall: styles.bodySmall?.copyWith(fontSize: 13, height: 1.4, color: t.textMuted),
      labelLarge: styles.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      elevation: Elevations.card,
      shadowColor: t.shadow,
      // Shadows barely show on a dark canvas, so dark cards also get an edge.
      shape: dark ? rounded.copyWith(side: BorderSide(color: t.border)) : rounded,
    ),
    // Primary: solid with a soft glow. Secondary: outlined. Ghost: text only. All are pills.
    filledButtonTheme: FilledButtonThemeData(
      style: pill.copyWith(
        // Outside the button, so the ring stands against the page, not against the indigo fill.
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused) ? ring.copyWith(strokeAlign: BorderSide.strokeAlignOutside) : null,
        ),
        shadowColor: WidgetStatePropertyAll(t.glow),
        elevation: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? Elevations.flat
              : s.contains(WidgetState.hovered)
              ? Elevations.menu
              : Elevations.raised,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: pill.copyWith(
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? ring
              : BorderSide(color: s.contains(WidgetState.disabled) ? t.border : t.control),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: pill.copyWith(side: edge(null))),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.medium)),
      selectedColor: t.primary,
      selectedTileColor: t.surface2,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.text,
      contentTextStyle: styles.bodyMedium?.copyWith(color: t.surface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.medium)),
    ),
    chipTheme: base.chipTheme.copyWith(
      selectedColor: t.surface2,
      shape: const StadiumBorder(),
      side: WidgetStateBorderSide.resolveWith(
        (s) => s.contains(WidgetState.focused)
            ? ring
            : BorderSide(color: s.contains(WidgetState.selected) ? t.primary : t.control),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: t.surface,
      border: field(t.control),
      enabledBorder: field(t.control),
      focusedBorder: field(t.accent, 3),
      errorMaxLines: 3,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(8),
      radius: const Radius.circular(Radii.pill),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => t.control.withValues(alpha: s.contains(WidgetState.hovered) ? 1 : 0.6),
      ),
    ),
    dividerTheme: DividerThemeData(color: t.border),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: t.primary,
      linearTrackColor: t.surface3,
      linearMinHeight: 8,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(Radii.small)),
      textStyle: styles.bodySmall?.copyWith(color: t.surface),
    ),
    dialogTheme: DialogThemeData(backgroundColor: t.surface, elevation: Elevations.dialog, shape: rounded),
    bannerTheme: MaterialBannerThemeData(backgroundColor: t.surface2),
  );
}
