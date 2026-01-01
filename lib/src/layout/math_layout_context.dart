import 'dart:ui' show Color;

import 'stretch_constraint.dart';
import '../font/math_font.dart';

/// Mathematical style affecting layout spacing and operator sizing.
enum MathStyle {
  /// Normal (display) style.
  /// Uses full spacing, large operators display at full size.
  normal,

  /// Compact (inline/script) style.
  /// Uses reduced spacing, large operators display smaller.
  compact,
}

/// Context propagated during mathematical layout.
///
/// Contains style information, font metrics, and stretch constraints
/// that affect how child elements are laid out.
class MathLayoutContext {
  /// Current mathematical style (normal or compact).
  final MathStyle mathStyle;

  /// Current script nesting level.
  /// 0 = base level, 1 = first script level, 2 = second script level, etc.
  /// Affects font size scaling.
  final int scriptLevel;

  /// Current font size in logical pixels.
  final double fontSize;

  /// Text color for mathematical content.
  final Color color;

  /// Mathematical font providing metrics and glyphs.
  final MathFont font;

  /// Stretch constraint for stretchy operators.
  /// Null if no stretching is requested.
  final StretchConstraint? stretchConstraint;

  const MathLayoutContext({
    required this.mathStyle,
    required this.scriptLevel,
    required this.fontSize,
    required this.color,
    required this.font,
    this.stretchConstraint,
  });

  /// Whether this is display style (mathStyle == normal && scriptLevel == 0).
  bool get isDisplayStyle => mathStyle == MathStyle.normal && scriptLevel == 0;

  /// Creates a context for layout at the next script level.
  ///
  /// Font size is scaled according to script scaling percentages from the font.
  MathLayoutContext withIncreasedScriptLevel() {
    final newScriptLevel = scriptLevel + 1;
    final scaleFactor = _getScaleFactor(newScriptLevel);
    return MathLayoutContext(
      mathStyle: mathStyle,
      scriptLevel: newScriptLevel,
      fontSize: fontSize * scaleFactor,
      color: color,
      font: font,
      stretchConstraint: null, // Stretch constraints don't propagate to scripts
    );
  }

  /// Creates a context with compact math style.
  MathLayoutContext withCompactStyle() {
    if (mathStyle == MathStyle.compact) return this;
    return MathLayoutContext(
      mathStyle: MathStyle.compact,
      scriptLevel: scriptLevel,
      fontSize: fontSize,
      color: color,
      font: font,
      stretchConstraint: stretchConstraint,
    );
  }

  /// Creates a context with normal math style.
  MathLayoutContext withNormalStyle() {
    if (mathStyle == MathStyle.normal) return this;
    return MathLayoutContext(
      mathStyle: MathStyle.normal,
      scriptLevel: scriptLevel,
      fontSize: fontSize,
      color: color,
      font: font,
      stretchConstraint: stretchConstraint,
    );
  }

  /// Creates a context with a stretch constraint.
  MathLayoutContext withStretchConstraint(StretchConstraint? constraint) {
    if (stretchConstraint == constraint) return this;
    return MathLayoutContext(
      mathStyle: mathStyle,
      scriptLevel: scriptLevel,
      fontSize: fontSize,
      color: color,
      font: font,
      stretchConstraint: constraint,
    );
  }

  /// Creates a context with updated color.
  MathLayoutContext withColor(Color newColor) {
    if (color == newColor) return this;
    return MathLayoutContext(
      mathStyle: mathStyle,
      scriptLevel: scriptLevel,
      fontSize: fontSize,
      color: newColor,
      font: font,
      stretchConstraint: stretchConstraint,
    );
  }

  /// Creates a context with updated font size.
  MathLayoutContext withFontSize(double newFontSize) {
    if (fontSize == newFontSize) return this;
    return MathLayoutContext(
      mathStyle: mathStyle,
      scriptLevel: scriptLevel,
      fontSize: newFontSize,
      color: color,
      font: font,
      stretchConstraint: stretchConstraint,
    );
  }

  /// Gets the scale factor for a given script level relative to base.
  double _getScaleFactor(int level) {
    if (level <= 0) return 1.0;
    if (level == 1) return font.scriptPercentScaleDown;
    // For level 2+, use scriptScriptPercentScaleDown
    return font.scriptScriptPercentScaleDown;
  }

  /// Converts a length in em units to logical pixels.
  double emToPixels(double em) => em * fontSize;

  /// Converts a length in ex units to logical pixels.
  double exToPixels(double ex) => ex * font.getXHeight(fontSize);

  @override
  String toString() {
    return 'MathLayoutContext(mathStyle: $mathStyle, scriptLevel: $scriptLevel, '
        'fontSize: $fontSize, color: $color)';
  }
}
