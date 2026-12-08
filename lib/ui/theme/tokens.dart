/// Named design values ("tokens"): colour roles, spacing, radius, elevation and motion.
/// The look is "Layers": a faintly lavender canvas with raised surfaces. Contrast is checked in
/// test/unit/theme_test.dart. There is no z-index scale: Flutter stacks in widget order and overlays.
library;

import 'package:material_ui/material_ui.dart';

/// Gaps and padding, on a 4px grid.
abstract final class Space {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 20, xxl = 24, xxxl = 32;
}

/// Corner rounding. Cards are the largest; chips and primary actions are pills.
abstract final class Radii {
  static const double small = 8, medium = 12, large = 16, pill = 999;
}

/// Shadow depth, lowest to highest: page, card, hover, menu, dialog.
abstract final class Elevations {
  static const double flat = 0, card = 2, raised = 4, menu = 8, dialog = 12;
}

/// How long movement takes and how it eases. Callers use zero when the system asks for less motion.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration panel = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 200);
  static const Curve ease = Curves.easeOutCubic;
}

/// Colour roles for one brightness.
class Tokens extends ThemeExtension<Tokens> {
  const Tokens({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.border,
    required this.control,
    required this.text,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.accent,
    required this.accentFill,
    required this.onAccentFill,
    required this.success,
    required this.warning,
    required this.danger,
    required this.shadow,
    required this.glow,
    required this.primarySoft,
    required this.secondarySoft,
    required this.granulocytes,
    required this.monocytes,
    required this.lymphocytes,
    required this.otherCells,
  });

  /// Page background, then three steps of surface for depth.
  final Color bg, surface, surface2, surface3;

  /// Quiet divider, and the stronger edge of a control (at least 3:1).
  final Color border, control;

  final Color text, textMuted, primary, onPrimary, secondary;

  /// Coral: keyboard focus rings and diagram highlights.
  final Color accent;

  /// Soft coral behind highlighted words, and the text drawn on it.
  final Color accentFill, onAccentFill;

  /// States. Always shown with words, never colour alone.
  final Color success, warning, danger;

  /// Card shadow, and the soft halo for a screen's main action.
  final Color shadow, glow;

  /// Pale fills for diagram shapes.
  final Color primarySoft, secondarySoft;

  /// Cell family colours, kept apart for colour-blind viewers. The family name is always written beside them.
  final Color granulocytes, monocytes, lymphocytes, otherCells;

  /// Header gradient, the same in both themes. White text keeps 4.5:1 on both ends.
  static const List<Color> header = [Color(0xFF3730A3), Color(0xFF0F766E)];

  /// Text and focus rings on the header gradient.
  static const Color onHeader = Color(0xFFFFFFFF);

  static const Tokens light = Tokens(
    bg: Color(0xFFF4F3FB),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFECEAF8),
    surface3: Color(0xFFE2DFF3),
    border: Color(0xFFDCD9EE),
    control: Color(0xFF7E7A9E),
    text: Color(0xFF17152E),
    textMuted: Color(0xFF524F6E),
    primary: Color(0xFF3F37B5),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF0F6B63),
    accent: Color(0xFFC4123F),
    accentFill: Color(0xFFFFE4E9),
    onAccentFill: Color(0xFF881337),
    success: Color(0xFF166534),
    warning: Color(0xFF8A4B00),
    danger: Color(0xFFA30F37),
    shadow: Color(0x3317152E),
    glow: Color(0x663F37B5),
    primarySoft: Color(0xFFE4E2FB),
    secondarySoft: Color(0xFFD3F5EE),
    granulocytes: Color(0xFF2485F0),
    monocytes: Color(0xFF851A16),
    lymphocytes: Color(0xFF148644),
    otherCells: Color(0xFF2621A1),
  );

  static const Tokens dark = Tokens(
    bg: Color(0xFF0F0E1A),
    surface: Color(0xFF1A1829),
    surface2: Color(0xFF25223A),
    surface3: Color(0xFF2F2B49),
    border: Color(0xFF34304F),
    control: Color(0xFF7A75A0),
    text: Color(0xFFEAE8F6),
    textMuted: Color(0xFFACA8C6),
    primary: Color(0xFFB0AEFF),
    onPrimary: Color(0xFF18163C),
    secondary: Color(0xFF4FD1C0),
    accent: Color(0xFFFB7185),
    accentFill: Color(0xFF4C0519),
    onAccentFill: Color(0xFFFECDD3),
    success: Color(0xFF6EDC9A),
    warning: Color(0xFFF2B866),
    danger: Color(0xFFFF8FA3),
    shadow: Color(0x99000000),
    glow: Color(0x66B0AEFF),
    primarySoft: Color(0xFF2B2964),
    secondarySoft: Color(0xFF10403C),
    granulocytes: Color(0xFF2FC1FF),
    monocytes: Color(0xFFF9B25B),
    lymphocytes: Color(0xFF2B7E4D),
    otherCells: Color(0xFFB52DCD),
  );

  /// Tokens are fixed per brightness, so copying returns the same set.
  @override
  Tokens copyWith() => this;

  /// Blends every colour, so switching theme crossfades instead of jumping.
  @override
  Tokens lerp(Tokens? other, double t) {
    if (other == null || t == 0) return this;
    if (t == 1) return other;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return Tokens(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      surface2: mix(surface2, other.surface2),
      surface3: mix(surface3, other.surface3),
      border: mix(border, other.border),
      control: mix(control, other.control),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      secondary: mix(secondary, other.secondary),
      accent: mix(accent, other.accent),
      accentFill: mix(accentFill, other.accentFill),
      onAccentFill: mix(onAccentFill, other.onAccentFill),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      danger: mix(danger, other.danger),
      shadow: mix(shadow, other.shadow),
      glow: mix(glow, other.glow),
      primarySoft: mix(primarySoft, other.primarySoft),
      secondarySoft: mix(secondarySoft, other.secondarySoft),
      granulocytes: mix(granulocytes, other.granulocytes),
      monocytes: mix(monocytes, other.monocytes),
      lymphocytes: mix(lymphocytes, other.lymphocytes),
      otherCells: mix(otherCells, other.otherCells),
    );
  }
}
