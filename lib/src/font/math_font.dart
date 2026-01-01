import 'dart:ui' as ui;

import '../layout/math_metrics.dart';
import 'math_constants.dart';

/// Variant of a glyph at a specific size.
class GlyphVariant {
  /// The glyph ID or character code for this variant.
  final int glyphId;

  /// The advance measurement (height for vertical, width for horizontal).
  final double advanceMeasurement;

  const GlyphVariant({
    required this.glyphId,
    required this.advanceMeasurement,
  });
}

/// A part of a glyph assembly (for building stretched glyphs).
class GlyphPart {
  /// The glyph ID for this part.
  final int glyphId;

  /// Length of the connector at the start (overlap region).
  final double startConnectorLength;

  /// Length of the connector at the end (overlap region).
  final double endConnectorLength;

  /// Full advance of this part.
  final double fullAdvance;

  /// Whether this part is an extender (can be repeated).
  final bool isExtender;

  const GlyphPart({
    required this.glyphId,
    required this.startConnectorLength,
    required this.endConnectorLength,
    required this.fullAdvance,
    required this.isExtender,
  });
}

/// Assembly recipe for constructing a stretched glyph from parts.
class GlyphAssembly {
  /// The parts that make up this assembly.
  final List<GlyphPart> parts;

  /// Italic correction for the assembled glyph.
  final double italicCorrection;

  const GlyphAssembly({
    required this.parts,
    this.italicCorrection = 0,
  });
}

/// Axis direction for glyph stretching.
enum GlyphStretchAxis {
  vertical,
  horizontal,
}

/// Abstract interface for mathematical font metrics and glyph data.
///
/// Implementations should provide access to OpenType MATH table data
/// or suitable fallback values.
abstract class MathFont {
  /// Mathematical constants from the font.
  MathConstants get constants;

  // Convenience accessors for commonly used constants

  /// Percentage scale for first-level scripts.
  double get scriptPercentScaleDown => constants.scriptPercentScaleDown;

  /// Percentage scale for second-level scripts.
  double get scriptScriptPercentScaleDown => constants.scriptScriptPercentScaleDown;

  /// Height of the math axis above baseline (scaled by fontSize).
  double getAxisHeight(double fontSize);

  /// Get the x-height for a given font size.
  double getXHeight(double fontSize);

  /// Get the default rule thickness (for fraction bars, etc.).
  double getRuleThickness(double fontSize);

  /// Measure a text string and return its metrics.
  MathMetrics measureText(String text, double fontSize);

  /// Measure a single glyph by its character code.
  MathMetrics measureGlyph(int codePoint, double fontSize);

  /// Get the italic correction for a glyph.
  double getItalicCorrection(int codePoint, double fontSize);

  /// Get the top accent attachment point for a glyph.
  double getTopAccentAttachment(int codePoint, double fontSize);

  /// Get vertical size variants for a glyph.
  List<GlyphVariant> getVerticalVariants(int codePoint);

  /// Get horizontal size variants for a glyph.
  List<GlyphVariant> getHorizontalVariants(int codePoint);

  /// Get the vertical glyph assembly for a character.
  GlyphAssembly? getVerticalAssembly(int codePoint);

  /// Get the horizontal glyph assembly for a character.
  GlyphAssembly? getHorizontalAssembly(int codePoint);

  /// Check if a character can stretch in the given direction.
  bool canStretch(int codePoint, GlyphStretchAxis axis);

  /// Get the intrinsic stretch axis for an operator character.
  /// Returns null if the character doesn't have a preferred stretch direction.
  GlyphStretchAxis? getIntrinsicStretchAxis(int codePoint);

  /// Create a paragraph for painting text.
  ui.Paragraph buildParagraph(String text, double fontSize, ui.Color color);
}

/// Fallback math font using basic text metrics when no MATH table is available.
class FallbackMathFont implements MathFont {
  final String fontFamily;

  FallbackMathFont({
    this.fontFamily = 'serif',
  });

  @override
  MathConstants get constants => _buildFallbackConstants();

  @override
  double get scriptPercentScaleDown => constants.scriptPercentScaleDown;

  @override
  double get scriptScriptPercentScaleDown => constants.scriptScriptPercentScaleDown;

  MathConstants _buildFallbackConstants() {
    // MathML Core spec fallback values
    // Most values are relative to default rule thickness or x-height
    const defaultRuleThickness = 0.04; // em
    const xHeightFactor = 0.5; // Approximate x-height as 0.5em

    return const MathConstants(
      scriptPercentScaleDown: 0.71,
      scriptScriptPercentScaleDown: 0.5041,

      // Subscript - fallback to OS/2 ySubscriptYOffset equivalent
      subscriptShiftDown: 0.25, // em
      subscriptTopMax: xHeightFactor * 0.8, // 4/5 of x-height
      subscriptBaselineDropMin: 0.0,

      // Superscript - fallback to OS/2 ySuperscriptYOffset equivalent
      superscriptShiftUp: 0.35, // em
      superscriptShiftUpCramped: 0.29, // em
      superscriptBottomMin: xHeightFactor * 0.25, // 1/4 of x-height
      superscriptBaselineDropMax: 0.0,

      // Sub+superscript gap
      subSuperscriptGapMin: defaultRuleThickness * 4,
      superscriptBottomMaxWithSubscript: xHeightFactor * 0.8,

      spaceAfterScript: 0.05, // em (1/20 em as per spec)

      // Fraction - display style
      fractionNumeratorDisplayStyleShiftUp: 0.68,
      fractionDenominatorDisplayStyleShiftDown: 0.68,
      fractionNumDisplayStyleGapMin: defaultRuleThickness * 3,
      fractionDenomDisplayStyleGapMin: defaultRuleThickness * 3,

      // Fraction - compact style
      fractionNumeratorShiftUp: 0.4,
      fractionDenominatorShiftDown: 0.4,
      fractionNumeratorGapMin: defaultRuleThickness,
      fractionDenominatorGapMin: defaultRuleThickness,

      fractionRuleThickness: defaultRuleThickness,

      // Stack (for linethickness=0)
      stackTopDisplayStyleShiftUp: 0.68,
      stackBottomDisplayStyleShiftDown: 0.68,
      stackDisplayStyleGapMin: defaultRuleThickness * 7,
      stackTopShiftUp: 0.4,
      stackBottomShiftDown: 0.4,
      stackGapMin: defaultRuleThickness * 3,

      // Radical
      radicalDisplayStyleVerticalGap: defaultRuleThickness + xHeightFactor * 0.25,
      radicalVerticalGap: defaultRuleThickness * 1.25,
      radicalRuleThickness: defaultRuleThickness,
      radicalExtraAscender: defaultRuleThickness,
      radicalKernBeforeDegree: 5 / 18, // 5/18 em
      radicalKernAfterDegree: -10 / 18, // -10/18 em
      radicalDegreeBottomRaisePercent: 0.6,

      // Limits
      upperLimitGapMin: 0.0,
      upperLimitBaselineRiseMin: 0.0,
      lowerLimitGapMin: 0.0,
      lowerLimitBaselineDropMin: 0.0,

      // Stretch stack
      stretchStackTopShiftUp: 0.0,
      stretchStackBottomShiftDown: 0.0,
      stretchStackGapAboveMin: 0.0,
      stretchStackGapBelowMin: 0.0,

      // Accent
      accentBaseHeight: xHeightFactor,
      flattenedAccentBaseHeight: xHeightFactor,

      // Over/underbar
      overbarVerticalGap: defaultRuleThickness * 3,
      overbarRuleThickness: defaultRuleThickness,
      overbarExtraAscender: defaultRuleThickness,
      underbarVerticalGap: defaultRuleThickness * 3,
      underbarRuleThickness: defaultRuleThickness,
      underbarExtraDescender: defaultRuleThickness,

      // General
      axisHeight: xHeightFactor * 0.5, // Half of x-height
      displayOperatorMinHeight: 1.0, // 1em minimum for display operators
      minConnectorOverlap: 0.0,
    );
  }

  @override
  double getAxisHeight(double fontSize) => constants.axisHeight * fontSize;

  @override
  double getXHeight(double fontSize) => 0.5 * fontSize; // Approximate

  @override
  double getRuleThickness(double fontSize) =>
      constants.fractionRuleThickness * fontSize;

  @override
  MathMetrics measureText(String text, double fontSize) {
    final paragraph = buildParagraph(text, fontSize, const ui.Color(0xFF000000));
    paragraph.layout(const ui.ParagraphConstraints(width: double.infinity));

    final width = paragraph.maxIntrinsicWidth;
    // Use font metrics for ascent/descent
    final ascent = fontSize * 0.8; // Approximate
    final descent = fontSize * 0.2; // Approximate

    return MathMetrics.simple(
      width: width,
      ascent: ascent,
      descent: descent,
    );
  }

  @override
  MathMetrics measureGlyph(int codePoint, double fontSize) {
    return measureText(String.fromCharCode(codePoint), fontSize);
  }

  @override
  double getItalicCorrection(int codePoint, double fontSize) {
    // Fallback: no italic correction
    return 0.0;
  }

  @override
  double getTopAccentAttachment(int codePoint, double fontSize) {
    // Fallback: center of the glyph
    final metrics = measureGlyph(codePoint, fontSize);
    return metrics.width / 2;
  }

  @override
  List<GlyphVariant> getVerticalVariants(int codePoint) {
    // No variants available in fallback
    return const [];
  }

  @override
  List<GlyphVariant> getHorizontalVariants(int codePoint) {
    // No variants available in fallback
    return const [];
  }

  @override
  GlyphAssembly? getVerticalAssembly(int codePoint) => null;

  @override
  GlyphAssembly? getHorizontalAssembly(int codePoint) => null;

  @override
  bool canStretch(int codePoint, GlyphStretchAxis axis) {
    // Check if this is a known stretchy character
    return _stretchyCharacters.containsKey(codePoint) &&
        _stretchyCharacters[codePoint] == axis;
  }

  @override
  GlyphStretchAxis? getIntrinsicStretchAxis(int codePoint) {
    return _stretchyCharacters[codePoint];
  }

  @override
  ui.Paragraph buildParagraph(String text, double fontSize, ui.Color color) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
    ));
    builder.pushStyle(ui.TextStyle(
      color: color,
      fontSize: fontSize,
      fontFamily: fontFamily,
    ));
    builder.addText(text);
    builder.pop();
    return builder.build();
  }

  // Common stretchy characters and their preferred axis
  static const Map<int, GlyphStretchAxis> _stretchyCharacters = {
    // Vertical stretchy (parentheses, brackets, braces, etc.)
    0x0028: GlyphStretchAxis.vertical, // (
    0x0029: GlyphStretchAxis.vertical, // )
    0x005B: GlyphStretchAxis.vertical, // [
    0x005D: GlyphStretchAxis.vertical, // ]
    0x007B: GlyphStretchAxis.vertical, // {
    0x007D: GlyphStretchAxis.vertical, // }
    0x007C: GlyphStretchAxis.vertical, // |
    0x2016: GlyphStretchAxis.vertical, // ‖
    0x2308: GlyphStretchAxis.vertical, // ⌈
    0x2309: GlyphStretchAxis.vertical, // ⌉
    0x230A: GlyphStretchAxis.vertical, // ⌊
    0x230B: GlyphStretchAxis.vertical, // ⌋
    0x27E8: GlyphStretchAxis.vertical, // ⟨
    0x27E9: GlyphStretchAxis.vertical, // ⟩
    0x222B: GlyphStretchAxis.vertical, // ∫
    0x222C: GlyphStretchAxis.vertical, // ∬
    0x222D: GlyphStretchAxis.vertical, // ∭
    0x2211: GlyphStretchAxis.vertical, // ∑
    0x220F: GlyphStretchAxis.vertical, // ∏
    0x2210: GlyphStretchAxis.vertical, // ∐

    // Horizontal stretchy (arrows, bars, etc.)
    0x2190: GlyphStretchAxis.horizontal, // ←
    0x2192: GlyphStretchAxis.horizontal, // →
    0x2194: GlyphStretchAxis.horizontal, // ↔
    0x21D0: GlyphStretchAxis.horizontal, // ⇐
    0x21D2: GlyphStretchAxis.horizontal, // ⇒
    0x21D4: GlyphStretchAxis.horizontal, // ⇔
    0x23DE: GlyphStretchAxis.horizontal, // ⏞ (overbrace)
    0x23DF: GlyphStretchAxis.horizontal, // ⏟ (underbrace)
    0x00AF: GlyphStretchAxis.horizontal, // ¯ (macron/overline)
    0x0332: GlyphStretchAxis.horizontal, // ̲ (combining low line)
  };
}
