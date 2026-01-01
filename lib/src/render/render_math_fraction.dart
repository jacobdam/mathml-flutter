import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import 'math_render_object.dart';

/// Renders fractions (<mfrac>).
///
/// Layout:
/// - Numerator positioned above the fraction line
/// - Denominator positioned below the fraction line
/// - Fraction line at the math axis height
/// - linethickness=0 produces a stack without line (binomial style)
class RenderMathFraction extends RenderMathBox {
  RenderMathBox? _numerator;
  RenderMathBox? _denominator;
  String? _linethickness;

  // Computed values during layout
  double _numeratorShift = 0;
  double _denominatorShift = 0;
  double _lineThickness = 0;
  double _axisHeight = 0;

  RenderMathFraction({
    RenderMathBox? numerator,
    RenderMathBox? denominator,
    String? linethickness,
  })  : _linethickness = linethickness {
    if (numerator != null) {
      _numerator = numerator;
      adoptChild(_numerator!);
    }
    if (denominator != null) {
      _denominator = denominator;
      adoptChild(_denominator!);
    }
  }

  RenderMathBox? get numerator => _numerator;

  set numerator(RenderMathBox? value) {
    if (_numerator != null) {
      dropChild(_numerator!);
    }
    _numerator = value;
    if (_numerator != null) {
      adoptChild(_numerator!);
    }
    markNeedsLayout();
  }

  RenderMathBox? get denominator => _denominator;

  set denominator(RenderMathBox? value) {
    if (_denominator != null) {
      dropChild(_denominator!);
    }
    _denominator = value;
    if (_denominator != null) {
      adoptChild(_denominator!);
    }
    markNeedsLayout();
  }

  String? get linethickness => _linethickness;

  set linethickness(String? value) {
    if (_linethickness != value) {
      _linethickness = value;
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _numerator?.attach(owner);
    _denominator?.attach(owner);
  }

  @override
  void detach() {
    _numerator?.detach();
    _denominator?.detach();
    super.detach();
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    if (_numerator != null) visitor(_numerator!);
    if (_denominator != null) visitor(_denominator!);
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    // Get line thickness
    _lineThickness = _parseLineThickness(context);
    _axisHeight = context.font.getAxisHeight(context.fontSize);

    // Layout children according to MathML Core spec:
    // - Display style: children use compact style but SAME script level
    // - Inline style: children use compact style AND script level + 1
    final childContext = context.isDisplayStyle
        ? context.withCompactStyle()
        : context.withIncreasedScriptLevel().withCompactStyle();

    MathMetrics numMetrics = MathMetrics.zero;
    MathMetrics denomMetrics = MathMetrics.zero;

    if (_numerator != null) {
      _numerator!.updateContextForLayout(childContext);
      _numerator!.layout(const BoxConstraints(), parentUsesSize: true);
      numMetrics = _numerator!.metrics;
    }

    if (_denominator != null) {
      _denominator!.updateContextForLayout(childContext);
      _denominator!.layout(const BoxConstraints(), parentUsesSize: true);
      denomMetrics = _denominator!.metrics;
    }

    // Get constants based on math style
    final constants = context.font.constants;
    final isDisplay = context.mathStyle == MathStyle.normal;

    if (_lineThickness > 0) {
      // Fraction with line
      _computeShiftsWithLine(
        numMetrics,
        denomMetrics,
        constants,
        context.fontSize,
        isDisplay,
      );
    } else {
      // Stack without line (binomial)
      _computeShiftsWithoutLine(
        numMetrics,
        denomMetrics,
        constants,
        context.fontSize,
        isDisplay,
      );
    }

    // Calculate total dimensions
    // Per MathML Core spec: 1 pixel padding on each side to prevent
    // confusion with adjacent items (minus signs, other fraction bars)
    const double sidePadding = 1.0;
    final contentWidth = math.max(numMetrics.width, denomMetrics.width);
    final width = contentWidth + 2 * sidePadding;
    final ascent = _numeratorShift + numMetrics.lineAscent;
    final descent = _denominatorShift + denomMetrics.lineDescent;

    // Position children (centered within the padded width)
    final numX = sidePadding + (contentWidth - numMetrics.width) / 2;
    final denomX = sidePadding + (contentWidth - denomMetrics.width) / 2;

    if (_numerator != null) {
      final parentData = _numerator!.parentData as MathParentData;
      parentData.offset = Offset(numX, ascent - numMetrics.lineAscent - _numeratorShift);
    }

    if (_denominator != null) {
      final parentData = _denominator!.parentData as MathParentData;
      parentData.offset = Offset(denomX, ascent + _denominatorShift - denomMetrics.lineAscent);
    }

    return MathMetrics(
      width: width,
      lineAscent: ascent,
      lineDescent: descent,
      inkAscent: ascent,
      inkDescent: descent,
    );
  }

  void _computeShiftsWithLine(
    MathMetrics numMetrics,
    MathMetrics denomMetrics,
    dynamic constants,
    double fontSize,
    bool isDisplay,
  ) {
    // Get constants based on display style
    final numShiftUp = isDisplay
        ? constants.fractionNumeratorDisplayStyleShiftUp * fontSize
        : constants.fractionNumeratorShiftUp * fontSize;

    final denomShiftDown = isDisplay
        ? constants.fractionDenominatorDisplayStyleShiftDown * fontSize
        : constants.fractionDenominatorShiftDown * fontSize;

    final numGapMin = isDisplay
        ? constants.fractionNumDisplayStyleGapMin * fontSize
        : constants.fractionNumeratorGapMin * fontSize;

    final denomGapMin = isDisplay
        ? constants.fractionDenomDisplayStyleGapMin * fontSize
        : constants.fractionDenominatorGapMin * fontSize;

    // Calculate numerator shift
    // Must be at least: axisHeight + lineThickness/2 + gapMin + numDescent
    final numShiftMin =
        _axisHeight + _lineThickness / 2 + numGapMin + numMetrics.inkDescent;
    _numeratorShift = math.max(numShiftUp, numShiftMin);

    // Calculate denominator shift
    // Must be at least: lineThickness/2 + gapMin + denomAscent - axisHeight
    final denomShiftMin =
        _lineThickness / 2 + denomGapMin + denomMetrics.inkAscent - _axisHeight;
    _denominatorShift = math.max(denomShiftDown, denomShiftMin);
  }

  void _computeShiftsWithoutLine(
    MathMetrics numMetrics,
    MathMetrics denomMetrics,
    dynamic constants,
    double fontSize,
    bool isDisplay,
  ) {
    // Use stack constants for linethickness=0
    final topShiftUp = isDisplay
        ? constants.stackTopDisplayStyleShiftUp * fontSize
        : constants.stackTopShiftUp * fontSize;

    final bottomShiftDown = isDisplay
        ? constants.stackBottomDisplayStyleShiftDown * fontSize
        : constants.stackBottomShiftDown * fontSize;

    final gapMin = isDisplay
        ? constants.stackDisplayStyleGapMin * fontSize
        : constants.stackGapMin * fontSize;

    _numeratorShift = topShiftUp;
    _denominatorShift = bottomShiftDown;

    // Ensure minimum gap between numerator bottom and denominator top
    final currentGap = _numeratorShift - numMetrics.inkDescent +
        _denominatorShift - denomMetrics.inkAscent;

    if (currentGap < gapMin) {
      final adjustment = (gapMin - currentGap) / 2;
      _numeratorShift += adjustment;
      _denominatorShift += adjustment;
    }
  }

  double _parseLineThickness(MathLayoutContext context) {
    if (_linethickness == null) {
      return context.font.getRuleThickness(context.fontSize);
    }

    final value = _linethickness!.toLowerCase().trim();

    // Handle keywords
    if (value == 'thin') {
      return context.font.getRuleThickness(context.fontSize) * 0.5;
    }
    if (value == 'medium') {
      return context.font.getRuleThickness(context.fontSize);
    }
    if (value == 'thick') {
      return context.font.getRuleThickness(context.fontSize) * 2;
    }

    // Handle 0 or "0"
    if (value == '0') {
      return 0;
    }

    // Parse as length
    final match = RegExp(r'^(-?[\d.]+)(em|ex|px|pt|%)?$').firstMatch(value);
    if (match == null) {
      return context.font.getRuleThickness(context.fontSize);
    }

    final number = double.tryParse(match.group(1)!);
    if (number == null) {
      return context.font.getRuleThickness(context.fontSize);
    }

    final unit = match.group(2) ?? '';

    switch (unit) {
      case 'em':
        return number * context.fontSize;
      case 'ex':
        return number * context.font.getXHeight(context.fontSize);
      case 'px':
        return number;
      case 'pt':
        return number * 96 / 72;
      case '%':
        return number / 100 * context.font.getRuleThickness(context.fontSize);
      default:
        // Unitless number is multiplied by default thickness
        return number * context.font.getRuleThickness(context.fontSize);
    }
  }

  @override
  void paint(PaintingContext paintContext, Offset offset) {
    // Paint fraction line if thickness > 0
    if (_lineThickness > 0 && context != null) {
      final canvas = paintContext.canvas;
      // Bar spans the content width (excluding 1px padding on each side)
      const double sidePadding = 1.0;
      final barWidth = size.width - 2 * sidePadding;
      // The fraction bar is centered on the axis height
      final lineY = offset.dy + metrics.lineAscent - _axisHeight;

      // Draw as filled rectangle for better rendering at small sizes
      // The bar is centered vertically on the axis
      final halfThickness = _lineThickness / 2;
      canvas.drawRect(
        Rect.fromLTRB(
          offset.dx + sidePadding,
          lineY - halfThickness,
          offset.dx + sidePadding + barWidth,
          lineY + halfThickness,
        ),
        Paint()
          ..color = context!.color
          ..style = PaintingStyle.fill,
      );
    }

    // Paint children
    if (_numerator != null) {
      final parentData = _numerator!.parentData as MathParentData;
      paintContext.paintChild(_numerator!, offset + parentData.offset);
    }

    if (_denominator != null) {
      final parentData = _denominator!.parentData as MathParentData;
      paintContext.paintChild(_denominator!, offset + parentData.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_numerator != null && _numerator!.parentData is MathParentData) {
      final parentData = _numerator!.parentData as MathParentData;
      if (_numerator!.hitTest(result, position: position - parentData.offset)) {
        return true;
      }
    }

    if (_denominator != null && _denominator!.parentData is MathParentData) {
      final parentData = _denominator!.parentData as MathParentData;
      if (_denominator!.hitTest(result, position: position - parentData.offset)) {
        return true;
      }
    }

    return false;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! MathParentData) {
      child.parentData = MathParentData();
    }
  }
}
