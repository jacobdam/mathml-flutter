/// Box metrics for mathematical layout.
///
/// MathML uses a specialized box model with distinct ink and line metrics,
/// plus additional values for proper script and accent positioning.
class MathMetrics {
  /// Horizontal size of the box.
  final double width;

  /// Total height above the alphabetic baseline.
  /// Includes any extra spacing for proper line layout.
  final double lineAscent;

  /// Total depth below the alphabetic baseline.
  /// Includes any extra spacing for proper line layout.
  final double lineDescent;

  /// Visual extent above the alphabetic baseline.
  /// Represents the actual painted content boundary.
  final double inkAscent;

  /// Visual extent below the alphabetic baseline.
  /// Represents the actual painted content boundary.
  final double inkDescent;

  /// Slant adjustment for superscript positioning.
  /// Used to shift superscripts right to avoid collision with italic text.
  final double italicCorrection;

  /// X position for accent alignment.
  /// Defaults to width/2 if not specified by the font.
  final double topAccentAttachment;

  const MathMetrics({
    required this.width,
    required this.lineAscent,
    required this.lineDescent,
    required this.inkAscent,
    required this.inkDescent,
    this.italicCorrection = 0,
    double? topAccentAttachment,
  }) : topAccentAttachment = topAccentAttachment ?? width / 2;

  /// Creates metrics with ink metrics equal to line metrics.
  const MathMetrics.simple({
    required this.width,
    required double ascent,
    required double descent,
    this.italicCorrection = 0,
    double? topAccentAttachment,
  })  : lineAscent = ascent,
        lineDescent = descent,
        inkAscent = ascent,
        inkDescent = descent,
        topAccentAttachment = topAccentAttachment ?? width / 2;

  /// Creates empty metrics (zero size).
  static const MathMetrics zero = MathMetrics(
    width: 0,
    lineAscent: 0,
    lineDescent: 0,
    inkAscent: 0,
    inkDescent: 0,
  );

  /// Total height (lineAscent + lineDescent).
  double get height => lineAscent + lineDescent;

  /// Total ink height (inkAscent + inkDescent).
  double get inkHeight => inkAscent + inkDescent;

  /// Creates a copy with modified values.
  MathMetrics copyWith({
    double? width,
    double? lineAscent,
    double? lineDescent,
    double? inkAscent,
    double? inkDescent,
    double? italicCorrection,
    double? topAccentAttachment,
  }) {
    return MathMetrics(
      width: width ?? this.width,
      lineAscent: lineAscent ?? this.lineAscent,
      lineDescent: lineDescent ?? this.lineDescent,
      inkAscent: inkAscent ?? this.inkAscent,
      inkDescent: inkDescent ?? this.inkDescent,
      italicCorrection: italicCorrection ?? this.italicCorrection,
      topAccentAttachment: topAccentAttachment ?? this.topAccentAttachment,
    );
  }

  @override
  String toString() {
    return 'MathMetrics(width: $width, lineAscent: $lineAscent, '
        'lineDescent: $lineDescent, inkAscent: $inkAscent, '
        'inkDescent: $inkDescent, italicCorrection: $italicCorrection, '
        'topAccentAttachment: $topAccentAttachment)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MathMetrics &&
        other.width == width &&
        other.lineAscent == lineAscent &&
        other.lineDescent == lineDescent &&
        other.inkAscent == inkAscent &&
        other.inkDescent == inkDescent &&
        other.italicCorrection == italicCorrection &&
        other.topAccentAttachment == topAccentAttachment;
  }

  @override
  int get hashCode => Object.hash(
        width,
        lineAscent,
        lineDescent,
        inkAscent,
        inkDescent,
        italicCorrection,
        topAccentAttachment,
      );
}
