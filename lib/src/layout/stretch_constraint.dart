/// Axis along which an operator can stretch.
enum StretchAxis {
  /// Stretch horizontally (inline direction).
  /// Used for operators like arrows, overbars.
  inline,

  /// Stretch vertically (block direction).
  /// Used for operators like parentheses, braces, integrals.
  block,
}

/// Constraint for stretchy operator sizing.
///
/// Passed from parent to stretchy operators during layout to specify
/// the target size they should stretch to match.
class StretchConstraint {
  /// The axis along which to stretch.
  final StretchAxis axis;

  /// Target ascent for block axis stretching.
  /// Measured from the alphabetic baseline.
  final double? targetAscent;

  /// Target descent for block axis stretching.
  /// Measured from the alphabetic baseline.
  final double? targetDescent;

  /// Target width for inline axis stretching.
  final double? targetWidth;

  const StretchConstraint.block({
    required double this.targetAscent,
    required double this.targetDescent,
  })  : axis = StretchAxis.block,
        targetWidth = null;

  const StretchConstraint.inline({
    required double this.targetWidth,
  })  : axis = StretchAxis.inline,
        targetAscent = null,
        targetDescent = null;

  /// Total target height for block axis (ascent + descent).
  double? get targetHeight {
    if (axis == StretchAxis.block && targetAscent != null && targetDescent != null) {
      return targetAscent! + targetDescent!;
    }
    return null;
  }

  @override
  String toString() {
    if (axis == StretchAxis.block) {
      return 'StretchConstraint.block(ascent: $targetAscent, descent: $targetDescent)';
    }
    return 'StretchConstraint.inline(width: $targetWidth)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StretchConstraint &&
        other.axis == axis &&
        other.targetAscent == targetAscent &&
        other.targetDescent == targetDescent &&
        other.targetWidth == targetWidth;
  }

  @override
  int get hashCode => Object.hash(axis, targetAscent, targetDescent, targetWidth);
}
