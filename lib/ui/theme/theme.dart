/// Design tokens and themes. Contrast is checked in test/unit/theme_test.dart.
library;

import 'package:material_ui/material_ui.dart';

/// Colours and shapes shared by all screens.
class Tokens extends ThemeExtension<Tokens> {
  const Tokens({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.onAccentFill,
    required this.accentFill,
    required this.shadow,
    required this.granulocytes,
    required this.monocytes,
    required this.lymphocytes,
    required this.otherCells,
  });

  final Color bg, surface, surface2, text, textMuted, border, primary, secondary, accent;

  /// Soft coral behind highlighted words, and the text drawn on it.
  final Color accentFill, onAccentFill;
  final Color shadow;

  /// Cell family colours, validated for colour-vision deficiency with every pair compared.
  final Color granulocytes, monocytes, lymphocytes, otherCells;

  static const double radius = 14;

  /// Header gradient. The teal end is darker than the brand teal so white text keeps 4.5:1.
  static const List<Color> header = [Color(0xFF3730A3), Color(0xFF0F766E)];

  static const Tokens light = Tokens(
    bg: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF1F5F9),
    text: Color(0xFF0F172A),
    textMuted: Color(0xFF475569),
    border: Color(0xFFCBD5E1),
    primary: Color(0xFF3730A3),
    secondary: Color(0xFF0D9488),
    accent: Color(0xFFF43F5E),
    accentFill: Color(0xFFFFE4E6),
    onAccentFill: Color(0xFF881337),
    shadow: Color(0x1A0F172A),
    granulocytes: Color(0xFF2A78D6),
    monocytes: Color(0xFFEB6834),
    lymphocytes: Color(0xFF1BAF7A),
    otherCells: Color(0xFF4A3AA7),
  );

  static const Tokens dark = Tokens(
    bg: Color(0xFF0B1120),
    surface: Color(0xFF131B2E),
    surface2: Color(0xFF1C2640),
    text: Color(0xFFE2E8F0),
    textMuted: Color(0xFFA5B4CB),
    border: Color(0xFF334155),
    primary: Color(0xFFA5B4FC),
    secondary: Color(0xFF2DD4BF),
    accent: Color(0xFFFB7185),
    accentFill: Color(0xFF4C0519),
    onAccentFill: Color(0xFFFECDD3),
    shadow: Color(0x66000000),
    granulocytes: Color(0xFF3987E5),
    monocytes: Color(0xFFD95926),
    lymphocytes: Color(0xFF199E70),
    otherCells: Color(0xFFB34FB0),
  );

  /// Tokens are fixed per brightness, so copying returns the same set.
  @override
  Tokens copyWith() => this;

  /// Switches at the halfway point of a theme animation.
  @override
  Tokens lerp(Tokens? other, double t) => t < 0.5 || other == null ? this : other;
}

/// The tokens of the current theme.
Tokens tokensOf(BuildContext context) => Theme.of(context).extension<Tokens>() ?? Tokens.light;

/// Builds the app theme from tokens. System fonts; 15px base text.
ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.dark ? Tokens.dark : Tokens.light;
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radius));
  final base = ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(seedColor: Tokens.light.primary, brightness: brightness).copyWith(
      primary: t.primary,
      surface: t.surface,
      onSurface: t.text,
      onSurfaceVariant: t.textMuted,
      outline: t.border,
    ),
    scaffoldBackgroundColor: t.bg,
    focusColor: t.accent.withValues(alpha: 0.3),
    extensions: [t],
  );
  final styles = base.textTheme.apply(bodyColor: t.text, displayColor: t.text);
  return base.copyWith(
    // copyWith on each style keeps the platform's system font.
    textTheme: styles.copyWith(
      bodyLarge: styles.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: styles.bodyMedium?.copyWith(fontSize: 15, height: 1.45),
      bodySmall: styles.bodySmall?.copyWith(fontSize: 13, height: 1.4, color: t.textMuted),
    ),
    cardTheme: CardThemeData(color: t.surface, shape: shape, elevation: 1, shadowColor: t.shadow),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        // A thick coral ring shows keyboard focus.
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused) ? BorderSide(color: t.accent, width: 3) : BorderSide(color: t.border),
        ),
      ),
    ),
  );
}
