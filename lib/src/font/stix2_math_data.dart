/// Pre-extracted data from STIX Two Math OpenType MATH table.
///
/// Generated from STIXTwoMath-Regular.otf using fonttools.
/// Units per Em: 1000
///
/// This data enables proper math rendering without runtime font parsing.
library;

/// MathConstants extracted from STIX Two Math MATH table.
/// Values are in design units (divide by 1000 for em-relative).
class Stix2MathData {
  Stix2MathData._();

  /// Units per em in STIX Two Math
  static const int unitsPerEm = 1000;

  // ============================================================
  // MathConstants
  // ============================================================

  // Script positioning
  static const int scriptPercentScaleDown = 70; // 70%
  static const int scriptScriptPercentScaleDown = 55; // 55%

  // Axis and general
  static const int axisHeight = 258;
  static const int accentBaseHeight = 480;
  static const int flattenedAccentBaseHeight = 656;
  static const int displayOperatorMinHeight = 1800;
  static const int mathLeading = 150;

  // Subscript
  static const int subscriptShiftDown = 210;
  static const int subscriptTopMax = 368;
  static const int subscriptBaselineDropMin = 160;

  // Superscript
  static const int superscriptShiftUp = 360;
  static const int superscriptShiftUpCramped = 252;
  static const int superscriptBottomMin = 120;
  static const int superscriptBaselineDropMax = 230;
  static const int superscriptBottomMaxWithSubscript = 380;

  // Sub+superscript
  static const int subSuperscriptGapMin = 150;
  static const int spaceAfterScript = 40;

  // Fraction - display style
  static const int fractionNumeratorDisplayStyleShiftUp = 640;
  static const int fractionDenominatorDisplayStyleShiftDown = 640;
  static const int fractionNumDisplayStyleGapMin = 150;
  static const int fractionDenomDisplayStyleGapMin = 150;

  // Fraction - text style
  static const int fractionNumeratorShiftUp = 585;
  static const int fractionDenominatorShiftDown = 585;
  static const int fractionNumeratorGapMin = 68;
  static const int fractionDenominatorGapMin = 68;
  static const int fractionRuleThickness = 68;

  // Stack (linethickness=0)
  static const int stackTopDisplayStyleShiftUp = 780;
  static const int stackBottomDisplayStyleShiftDown = 690;
  static const int stackDisplayStyleGapMin = 300;
  static const int stackTopShiftUp = 470;
  static const int stackBottomShiftDown = 385;
  static const int stackGapMin = 150;

  // Radical
  static const int radicalDisplayStyleVerticalGap = 170;
  static const int radicalVerticalGap = 85;
  static const int radicalRuleThickness = 68;
  static const int radicalExtraAscender = 78;
  static const int radicalKernBeforeDegree = 65;
  static const int radicalKernAfterDegree = -335;
  static const int radicalDegreeBottomRaisePercent = 55;

  // Limits (under/over)
  static const int upperLimitGapMin = 135;
  static const int upperLimitBaselineRiseMin = 300;
  static const int lowerLimitGapMin = 135;
  static const int lowerLimitBaselineDropMin = 670;

  // Stretch stack
  static const int stretchStackTopShiftUp = 800;
  static const int stretchStackBottomShiftDown = 590;
  static const int stretchStackGapAboveMin = 68;
  static const int stretchStackGapBelowMin = 68;

  // Over/underbar
  static const int overbarVerticalGap = 175;
  static const int overbarRuleThickness = 68;
  static const int overbarExtraAscender = 68;
  static const int underbarVerticalGap = 175;
  static const int underbarRuleThickness = 68;
  static const int underbarExtraDescender = 68;

  // ============================================================
  // Vertical Glyph Variants (for stretchy operators)
  // ============================================================
  // Heights in design units for each size variant.
  // Index 0 is base glyph, higher indices are larger variants.

  static const Map<int, List<int>> verticalVariants = {
    // Parentheses
    0x0028: [933, 1187, 1427, 1667, 1907, 2145, 2385, 2625, 2865, 3101, 3341, 3581, 3821], // (
    0x0029: [933, 1187, 1427, 1667, 1907, 2145, 2385, 2625, 2865, 3101, 3341, 3581, 3821], // )

    // Brackets
    0x005B: [933, 1187, 1427, 1667, 1907, 2146, 2386, 2626, 2866, 3102, 3342, 3582, 3822], // [
    0x005D: [933, 1187, 1427, 1667, 1907, 2146, 2386, 2626, 2866, 3102, 3342, 3582, 3822], // ]

    // Braces
    0x007B: [934, 1188, 1428, 1668, 1908, 2146, 2386, 2626, 2866, 3102, 3342, 3582, 3822], // {
    0x007D: [934, 1188, 1428, 1668, 1908, 2146, 2386, 2626, 2866, 3102, 3342, 3582, 3822], // }

    // Vertical bar
    0x007C: [927], // |

    // Ceiling/floor
    0x2308: [927, 1182, 1422, 1663, 1903, 2142, 2383, 2623, 2864, 3101, 3341, 3582, 3822], // ⌈
    0x2309: [927, 1182, 1422, 1663, 1903, 2142, 2383, 2623, 2864, 3101, 3341, 3582, 3822], // ⌉
    0x230A: [927, 1182, 1422, 1663, 1903, 2142, 2383, 2623, 2864, 3101, 3341, 3582, 3822], // ⌊
    0x230B: [927, 1182, 1422, 1663, 1903, 2142, 2383, 2623, 2864, 3101, 3341, 3582, 3822], // ⌋

    // Angle brackets
    0x27E8: [933, 1187, 1427, 1667, 1907, 2147, 2387, 2627, 2867, 3103, 3343, 3583, 3823], // ⟨
    0x27E9: [933, 1187, 1427, 1667, 1907, 2147, 2387, 2627, 2867, 3103, 3343, 3583, 3823], // ⟩

    // Large operators (2 variants each)
    0x2211: [1031, 1326], // ∑
    0x220F: [1031, 1331], // ∏
    0x222B: [954, 2347], // ∫
    0x222C: [954, 2347], // ∬
    0x222D: [954, 2347], // ∭
    0x2210: [1031, 1331], // ∐
    0x22C0: [1047, 1487], // ⋀
    0x22C1: [1047, 1487], // ⋁
    0x22C2: [1057, 1497], // ⋂
    0x22C3: [1058, 1497], // ⋃
  };

  /// Check if a character has vertical variants
  static bool hasVerticalVariants(int codePoint) {
    return verticalVariants.containsKey(codePoint);
  }

  /// Get the scale factor needed to reach a target height.
  /// Returns the ratio of targetHeight to the largest available variant.
  static double getStretchScale(int codePoint, double targetHeightEm) {
    final variants = verticalVariants[codePoint];
    if (variants == null || variants.isEmpty) return 1.0;

    final targetDesignUnits = (targetHeightEm * unitsPerEm).round();

    // Find the best fitting variant
    for (int i = 0; i < variants.length; i++) {
      if (variants[i] >= targetDesignUnits) {
        // This variant is big enough, use scale of 1
        return 1.0;
      }
    }

    // Need to scale beyond largest variant
    final largestVariant = variants.last;
    return targetDesignUnits / largestVariant;
  }

  /// Get display scale factor for a large operator using displayOperatorMinHeight threshold.
  ///
  /// Per MathML Core spec:
  /// 1. Browse the glyph variants for the operator
  /// 2. Find the first variant with height >= displayOperatorMinHeight
  /// 3. If found, use that variant (calculate scale = variant / base)
  /// 4. If not found, use the largest available variant
  ///
  /// This ensures operators are sized according to the font's design intent.
  static double getLargeOpScale(int codePoint) {
    final variants = verticalVariants[codePoint];
    if (variants == null || variants.length < 2) return 1.0;

    final baseHeight = variants.first.toDouble();

    // Find first variant >= displayOperatorMinHeight
    for (int i = 1; i < variants.length; i++) {
      if (variants[i] >= displayOperatorMinHeight) {
        // Found a variant that meets the threshold
        return variants[i] / baseHeight;
      }
    }

    // No variant meets threshold, use largest available
    return variants.last / baseHeight;
  }

  /// Check if a character is a large operator
  static bool isLargeOperator(int codePoint) {
    final variants = verticalVariants[codePoint];
    // A large operator has at least 2 variants (base + display)
    return variants != null && variants.length >= 2;
  }

  /// Get the target height in em for a large operator in display style.
  /// Returns the height of the appropriate glyph variant based on displayOperatorMinHeight.
  static double getDisplayOperatorTargetHeight(int codePoint) {
    final variants = verticalVariants[codePoint];
    if (variants == null || variants.length < 2) return 0;

    // Find first variant >= displayOperatorMinHeight
    for (int i = 1; i < variants.length; i++) {
      if (variants[i] >= displayOperatorMinHeight) {
        return variants[i] / unitsPerEm.toDouble();
      }
    }

    // No variant meets threshold, use largest
    return variants.last / unitsPerEm.toDouble();
  }

  /// Get the base glyph height in em for a large operator.
  static double getBaseOperatorHeight(int codePoint) {
    final variants = verticalVariants[codePoint];
    if (variants == null || variants.isEmpty) return 0;
    return variants.first / unitsPerEm.toDouble();
  }
}
