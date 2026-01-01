import 'dart:ui' as ui;

import '../layout/math_metrics.dart';
import 'math_constants.dart';
import 'math_font.dart';
import 'stix2_glyph_constructions.dart' show Stix2CharMetrics, Stix2GlyphConstructions;
import 'stix2_math_data.dart';

/// STIX Two Math font implementation with pre-extracted OpenType MATH table values.
///
/// STIX Two Math is an open-source math font with full OpenType MATH table support.
/// The constants are extracted from the font's MATH table using fonttools.
///
/// Font specifications:
/// - Units per Em: 1000
/// - License: SIL Open Font License 1.1
/// - Source: https://github.com/stipub/stixfonts
class Stix2MathFont implements MathFont {
  /// The font family name to use for rendering.
  static const String fontFamily = 'STIXTwoMath';

  Stix2MathFont();

  /// Pre-computed constants from STIX Two Math OpenType MATH table.
  @override
  MathConstants get constants => _stix2Constants;

  @override
  double get scriptPercentScaleDown => constants.scriptPercentScaleDown;

  @override
  double get scriptScriptPercentScaleDown =>
      constants.scriptScriptPercentScaleDown;

  @override
  double getAxisHeight(double fontSize) => constants.axisHeight * fontSize;

  @override
  double getXHeight(double fontSize) => 0.480 * fontSize; // AccentBaseHeight

  @override
  double getRuleThickness(double fontSize) =>
      constants.fractionRuleThickness * fontSize;

  /// Units per em for STIX2 font.
  static const double _unitsPerEm = 1000;

  @override
  MathMetrics measureText(String text, double fontSize) {
    final paragraph = buildParagraph(text, fontSize, const ui.Color(0xFF000000));
    paragraph.layout(const ui.ParagraphConstraints(width: double.infinity));

    final width = paragraph.maxIntrinsicWidth;

    // Calculate ascent and descent from actual glyph bounds
    double maxAscent = 0;
    double maxDescent = 0;

    for (final codeUnit in text.codeUnits) {
      final bounds = Stix2CharMetrics.getBounds(codeUnit);
      if (bounds != null) {
        // bounds = (yMin, yMax) in design units
        // yMax is ascent (above baseline), -yMin is descent (below baseline)
        final glyphAscent = bounds.$2 * fontSize / _unitsPerEm;
        final glyphDescent = -bounds.$1 * fontSize / _unitsPerEm;
        if (glyphAscent > maxAscent) maxAscent = glyphAscent;
        if (glyphDescent > maxDescent) maxDescent = glyphDescent;
      }
    }

    // If no glyph data found, use font constants as fallback
    if (maxAscent == 0) {
      maxAscent = constants.accentBaseHeight * fontSize; // x-height
    }

    return MathMetrics.simple(
      width: width,
      ascent: maxAscent,
      descent: maxDescent,
    );
  }

  @override
  MathMetrics measureGlyph(int codePoint, double fontSize) {
    return measureText(String.fromCharCode(codePoint), fontSize);
  }

  @override
  double getItalicCorrection(int codePoint, double fontSize) {
    if (_italicCorrections.containsKey(codePoint)) {
      return _italicCorrections[codePoint]! * fontSize;
    }
    return 0.0;
  }

  @override
  double getTopAccentAttachment(int codePoint, double fontSize) {
    final metrics = measureGlyph(codePoint, fontSize);
    return metrics.width / 2;
  }

  @override
  List<GlyphVariant> getVerticalVariants(int codePoint) {
    final variants = Stix2MathData.verticalVariants[codePoint];
    if (variants == null) return const [];

    return variants
        .map((height) => GlyphVariant(
              glyphId: codePoint,
              advanceMeasurement: height / Stix2MathData.unitsPerEm,
            ))
        .toList();
  }

  @override
  List<GlyphVariant> getHorizontalVariants(int codePoint) {
    return const [];
  }

  @override
  GlyphAssembly? getVerticalAssembly(int codePoint) => null;

  @override
  GlyphAssembly? getHorizontalAssembly(int codePoint) => null;

  @override
  bool canStretch(int codePoint, GlyphStretchAxis axis) {
    if (axis == GlyphStretchAxis.vertical) {
      return Stix2MathData.hasVerticalVariants(codePoint);
    }
    return _stretchyCharacters.containsKey(codePoint) &&
        _stretchyCharacters[codePoint] == axis;
  }

  @override
  GlyphStretchAxis? getIntrinsicStretchAxis(int codePoint) {
    return _stretchyCharacters[codePoint];
  }

  /// Get the scale factor for large operators in display style.
  double getLargeOpDisplayScale(int codePoint) {
    return Stix2MathData.getLargeOpScale(codePoint);
  }

  /// Check if a character is a large operator.
  bool isLargeOperator(int codePoint) {
    return Stix2MathData.isLargeOperator(codePoint);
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

  // Italic corrections for common math italic characters (in em)
  static const Map<int, double> _italicCorrections = {
    0x1D44E: 0.0, // 𝑎
    0x1D44F: 0.0, // 𝑏
    0x1D450: 0.0, // 𝑐
    0x1D451: 0.0, // 𝑑
    0x1D452: 0.0, // 𝑒
    0x1D453: 0.12, // 𝑓
  };

  // Stretchy characters and their preferred axis
  static const Map<int, GlyphStretchAxis> _stretchyCharacters = {
    // Vertical stretchy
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
    0x2211: GlyphStretchAxis.vertical, // ∑
    0x220F: GlyphStretchAxis.vertical, // ∏

    // Horizontal stretchy
    0x2190: GlyphStretchAxis.horizontal, // ←
    0x2192: GlyphStretchAxis.horizontal, // →
    0x2194: GlyphStretchAxis.horizontal, // ↔
    0x21D0: GlyphStretchAxis.horizontal, // ⇐
    0x21D2: GlyphStretchAxis.horizontal, // ⇒
    0x21D4: GlyphStretchAxis.horizontal, // ⇔
    0x23DE: GlyphStretchAxis.horizontal, // ⏞
    0x23DF: GlyphStretchAxis.horizontal, // ⏟
  };
}

/// Pre-extracted constants from STIX Two Math OpenType MATH table.
/// Values are in em units (design units / 1000).
const MathConstants _stix2Constants = MathConstants(
  // Script positioning
  scriptPercentScaleDown: 0.70, // 70%
  scriptScriptPercentScaleDown: 0.55, // 55%

  // Subscript positioning (actual STIX2 values)
  subscriptShiftDown: 0.210, // 210/1000
  subscriptTopMax: 0.368, // 368/1000
  subscriptBaselineDropMin: 0.160, // 160/1000

  // Superscript positioning
  superscriptShiftUp: 0.360, // 360/1000
  superscriptShiftUpCramped: 0.252, // 252/1000
  superscriptBottomMin: 0.120, // 120/1000
  superscriptBaselineDropMax: 0.230, // 230/1000

  // Sub+superscript gap
  subSuperscriptGapMin: 0.150, // 150/1000
  superscriptBottomMaxWithSubscript: 0.380, // 380/1000
  spaceAfterScript: 0.040, // 40/1000

  // Fraction - display style
  fractionNumeratorDisplayStyleShiftUp: 0.640, // 640/1000
  fractionDenominatorDisplayStyleShiftDown: 0.640, // 640/1000
  fractionNumDisplayStyleGapMin: 0.150, // 150/1000
  fractionDenomDisplayStyleGapMin: 0.150, // 150/1000

  // Fraction - text style
  fractionNumeratorShiftUp: 0.585, // 585/1000
  fractionDenominatorShiftDown: 0.585, // 585/1000
  fractionNumeratorGapMin: 0.068, // 68/1000
  fractionDenominatorGapMin: 0.068, // 68/1000
  fractionRuleThickness: 0.068, // 68/1000

  // Stack (for linethickness=0)
  stackTopDisplayStyleShiftUp: 0.780, // 780/1000
  stackBottomDisplayStyleShiftDown: 0.690, // 690/1000
  stackDisplayStyleGapMin: 0.300, // 300/1000
  stackTopShiftUp: 0.470, // 470/1000
  stackBottomShiftDown: 0.385, // 385/1000
  stackGapMin: 0.150, // 150/1000

  // Radical
  radicalDisplayStyleVerticalGap: 0.170, // 170/1000
  radicalVerticalGap: 0.085, // 85/1000
  radicalRuleThickness: 0.068, // 68/1000
  radicalExtraAscender: 0.078, // 78/1000
  radicalKernBeforeDegree: 0.065, // 65/1000
  radicalKernAfterDegree: -0.335, // -335/1000
  radicalDegreeBottomRaisePercent: 0.55, // 55%

  // Limits (under/over)
  upperLimitGapMin: 0.135, // 135/1000
  upperLimitBaselineRiseMin: 0.300, // 300/1000
  lowerLimitGapMin: 0.135, // 135/1000
  lowerLimitBaselineDropMin: 0.670, // 670/1000

  // Stretch stack
  stretchStackTopShiftUp: 0.800, // 800/1000
  stretchStackBottomShiftDown: 0.590, // 590/1000
  stretchStackGapAboveMin: 0.068, // 68/1000
  stretchStackGapBelowMin: 0.068, // 68/1000

  // Accent
  accentBaseHeight: 0.480, // 480/1000
  flattenedAccentBaseHeight: 0.656, // 656/1000

  // Overbar/underbar
  overbarVerticalGap: 0.175, // 175/1000
  overbarRuleThickness: 0.068, // 68/1000
  overbarExtraAscender: 0.068, // 68/1000
  underbarVerticalGap: 0.175, // 175/1000
  underbarRuleThickness: 0.068, // 68/1000
  underbarExtraDescender: 0.068, // 68/1000

  // General
  axisHeight: 0.258, // 258/1000
  displayOperatorMinHeight: 1.800, // 1800/1000
  minConnectorOverlap: 0.050, // 50/1000 (approximate)
);
