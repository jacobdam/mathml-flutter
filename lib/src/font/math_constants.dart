/// OpenType MATH table constants.
///
/// These constants control the precise positioning of mathematical elements.
/// Values are in font design units and must be scaled by fontSize/unitsPerEm.
///
/// Reference: https://docs.microsoft.com/en-us/typography/opentype/spec/math
class MathConstants {
  // Script positioning
  /// Percentage scale for first-level scripts (default: 0.71 = 71%).
  final double scriptPercentScaleDown;

  /// Percentage scale for second-level scripts (default: 0.5041 ≈ 50%).
  final double scriptScriptPercentScaleDown;

  /// Minimum gap between superscript bottom and subscript top.
  final double subSuperscriptGapMin;

  /// Maximum superscript bottom when subscript present.
  final double superscriptBottomMaxWithSubscript;

  // Subscript positioning
  /// Vertical shift for subscripts.
  final double subscriptShiftDown;

  /// Maximum top of subscript relative to baseline.
  final double subscriptTopMax;

  /// Minimum drop from base descender.
  final double subscriptBaselineDropMin;

  // Superscript positioning
  /// Vertical shift for superscripts (normal style).
  final double superscriptShiftUp;

  /// Vertical shift for superscripts (cramped/compact style).
  final double superscriptShiftUpCramped;

  /// Minimum bottom of superscript above baseline.
  final double superscriptBottomMin;

  /// Maximum drop from base ascender.
  final double superscriptBaselineDropMax;

  /// Space after script.
  final double spaceAfterScript;

  // Fraction positioning
  /// Numerator shift up (display style).
  final double fractionNumeratorDisplayStyleShiftUp;

  /// Numerator shift up (compact style).
  final double fractionNumeratorShiftUp;

  /// Denominator shift down (display style).
  final double fractionDenominatorDisplayStyleShiftDown;

  /// Denominator shift down (compact style).
  final double fractionDenominatorShiftDown;

  /// Minimum gap above fraction bar (display style).
  final double fractionNumDisplayStyleGapMin;

  /// Minimum gap above fraction bar (compact style).
  final double fractionNumeratorGapMin;

  /// Minimum gap below fraction bar (display style).
  final double fractionDenomDisplayStyleGapMin;

  /// Minimum gap below fraction bar (compact style).
  final double fractionDenominatorGapMin;

  /// Default fraction bar thickness.
  final double fractionRuleThickness;

  // Stack (atop) positioning - for linethickness=0
  /// Top shift for stacked elements (display style).
  final double stackTopDisplayStyleShiftUp;

  /// Top shift for stacked elements (compact style).
  final double stackTopShiftUp;

  /// Bottom shift for stacked elements (display style).
  final double stackBottomDisplayStyleShiftDown;

  /// Bottom shift for stacked elements (compact style).
  final double stackBottomShiftDown;

  /// Minimum gap for stacked elements (display style).
  final double stackDisplayStyleGapMin;

  /// Minimum gap for stacked elements (compact style).
  final double stackGapMin;

  // Radical positioning
  /// Gap above base content (display style).
  final double radicalDisplayStyleVerticalGap;

  /// Gap above base content (compact style).
  final double radicalVerticalGap;

  /// Thickness of the vinculum (overbar).
  final double radicalRuleThickness;

  /// Extra space above vinculum.
  final double radicalExtraAscender;

  /// Horizontal space before degree index.
  final double radicalKernBeforeDegree;

  /// Horizontal space after degree index (typically negative).
  final double radicalKernAfterDegree;

  /// Percentage of radical height for degree position.
  final double radicalDegreeBottomRaisePercent;

  // Upper/lower limit positioning
  /// Minimum gap above lower limit (display style).
  final double upperLimitGapMin;

  /// Minimum baseline rise for upper limit.
  final double upperLimitBaselineRiseMin;

  /// Minimum gap below lower limit.
  final double lowerLimitGapMin;

  /// Minimum baseline drop for lower limit.
  final double lowerLimitBaselineDropMin;

  // Stretch stack positioning (for stretchy bases)
  /// Shift up for top element in stretch stack.
  final double stretchStackTopShiftUp;

  /// Shift down for bottom element in stretch stack.
  final double stretchStackBottomShiftDown;

  /// Minimum gap above in stretch stack.
  final double stretchStackGapAboveMin;

  /// Minimum gap below in stretch stack.
  final double stretchStackGapBelowMin;

  // Accent positioning
  /// Maximum base height for accent attachment.
  final double accentBaseHeight;

  /// Minimum superscript shift when accent is present.
  final double flattenedAccentBaseHeight;

  // Overbar/underbar positioning
  /// Gap above base for overbar.
  final double overbarVerticalGap;

  /// Thickness of overbar.
  final double overbarRuleThickness;

  /// Extra space above overbar.
  final double overbarExtraAscender;

  /// Gap below base for underbar.
  final double underbarVerticalGap;

  /// Thickness of underbar.
  final double underbarRuleThickness;

  /// Extra space below underbar.
  final double underbarExtraDescender;

  // General
  /// Height of the math axis above baseline.
  final double axisHeight;

  /// Minimum height for large operators (display style).
  final double displayOperatorMinHeight;

  /// Minimum overlap for glyph assembly connectors.
  final double minConnectorOverlap;

  const MathConstants({
    this.scriptPercentScaleDown = 0.71,
    this.scriptScriptPercentScaleDown = 0.5041,
    this.subSuperscriptGapMin = 0.0,
    this.superscriptBottomMaxWithSubscript = 0.0,
    this.subscriptShiftDown = 0.0,
    this.subscriptTopMax = 0.0,
    this.subscriptBaselineDropMin = 0.0,
    this.superscriptShiftUp = 0.0,
    this.superscriptShiftUpCramped = 0.0,
    this.superscriptBottomMin = 0.0,
    this.superscriptBaselineDropMax = 0.0,
    this.spaceAfterScript = 0.0,
    this.fractionNumeratorDisplayStyleShiftUp = 0.0,
    this.fractionNumeratorShiftUp = 0.0,
    this.fractionDenominatorDisplayStyleShiftDown = 0.0,
    this.fractionDenominatorShiftDown = 0.0,
    this.fractionNumDisplayStyleGapMin = 0.0,
    this.fractionNumeratorGapMin = 0.0,
    this.fractionDenomDisplayStyleGapMin = 0.0,
    this.fractionDenominatorGapMin = 0.0,
    this.fractionRuleThickness = 0.0,
    this.stackTopDisplayStyleShiftUp = 0.0,
    this.stackTopShiftUp = 0.0,
    this.stackBottomDisplayStyleShiftDown = 0.0,
    this.stackBottomShiftDown = 0.0,
    this.stackDisplayStyleGapMin = 0.0,
    this.stackGapMin = 0.0,
    this.radicalDisplayStyleVerticalGap = 0.0,
    this.radicalVerticalGap = 0.0,
    this.radicalRuleThickness = 0.0,
    this.radicalExtraAscender = 0.0,
    this.radicalKernBeforeDegree = 0.0,
    this.radicalKernAfterDegree = 0.0,
    this.radicalDegreeBottomRaisePercent = 0.6,
    this.upperLimitGapMin = 0.0,
    this.upperLimitBaselineRiseMin = 0.0,
    this.lowerLimitGapMin = 0.0,
    this.lowerLimitBaselineDropMin = 0.0,
    this.stretchStackTopShiftUp = 0.0,
    this.stretchStackBottomShiftDown = 0.0,
    this.stretchStackGapAboveMin = 0.0,
    this.stretchStackGapBelowMin = 0.0,
    this.accentBaseHeight = 0.0,
    this.flattenedAccentBaseHeight = 0.0,
    this.overbarVerticalGap = 0.0,
    this.overbarRuleThickness = 0.0,
    this.overbarExtraAscender = 0.0,
    this.underbarVerticalGap = 0.0,
    this.underbarRuleThickness = 0.0,
    this.underbarExtraDescender = 0.0,
    this.axisHeight = 0.0,
    this.displayOperatorMinHeight = 0.0,
    this.minConnectorOverlap = 0.0,
  });
}
