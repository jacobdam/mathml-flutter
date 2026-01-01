import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import 'math_render_object.dart';

/// Type of radical element.
enum RadicalType {
  /// Square root (msqrt) - no index
  sqrt,

  /// Nth root (mroot) - has index
  root,
}

/// Renders radicals (<msqrt>, <mroot>).
///
/// Layout:
/// - Radical symbol (surd) stretched to cover the base
/// - Vinculum (overbar) drawn above the base
/// - Optional index positioned at upper left (for mroot)
class RenderMathRadical extends RenderMathBox {
  RenderMathBox? _base;
  RenderMathBox? _index;
  RadicalType _radicalType;

  // Computed values during layout
  double _radicalWidth = 0;
  double _radicalHeight = 0;
  double _vinculumY = 0;
  double _vinculumWidth = 0;
  double _ruleThickness = 0;

  RenderMathRadical({
    RenderMathBox? base,
    RenderMathBox? index,
    required RadicalType radicalType,
  }) : _radicalType = radicalType {
    if (base != null) {
      _base = base;
      adoptChild(_base!);
    }
    if (index != null && radicalType == RadicalType.root) {
      _index = index;
      adoptChild(_index!);
    }
  }

  RenderMathBox? get base => _base;

  set base(RenderMathBox? value) {
    if (_base != null) dropChild(_base!);
    _base = value;
    if (_base != null) adoptChild(_base!);
    markNeedsLayout();
  }

  RenderMathBox? get index => _index;

  set index(RenderMathBox? value) {
    if (_index != null) dropChild(_index!);
    _index = value;
    if (_index != null) adoptChild(_index!);
    markNeedsLayout();
  }

  RadicalType get radicalType => _radicalType;

  set radicalType(RadicalType value) {
    if (_radicalType != value) {
      _radicalType = value;
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _base?.attach(owner);
    _index?.attach(owner);
  }

  @override
  void detach() {
    _base?.detach();
    _index?.detach();
    super.detach();
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    if (_base != null) visitor(_base!);
    if (_index != null) visitor(_index!);
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final constants = context.font.constants;
    final fontSize = context.fontSize;

    // Layout base content
    MathMetrics baseMetrics = MathMetrics.zero;
    if (_base != null) {
      _base!.updateContextForLayout(context);
      _base!.layout(const BoxConstraints(), parentUsesSize: true);
      baseMetrics = _base!.metrics;
    }

    // Get radical constants
    final isDisplay = context.mathStyle == MathStyle.normal;
    final gap = isDisplay
        ? constants.radicalDisplayStyleVerticalGap * fontSize
        : constants.radicalVerticalGap * fontSize;
    _ruleThickness = constants.radicalRuleThickness * fontSize;
    final extraAscender = constants.radicalExtraAscender * fontSize;

    // Calculate target radical height
    // targetHeight = ruleThickness + gap + baseInkAscent + baseInkDescent
    final targetHeight = _ruleThickness + gap + baseMetrics.inkAscent + baseMetrics.inkDescent;

    // For now, use a fixed width for the radical symbol
    // TODO: Use stretched radical glyph from font
    _radicalWidth = fontSize * 0.8; // Approximate radical width
    _radicalHeight = targetHeight;

    // Calculate vinculum position (top of the base content + gap + ruleThickness)
    _vinculumY = baseMetrics.inkAscent + gap + _ruleThickness / 2;
    _vinculumWidth = baseMetrics.width;

    // Layout index for mroot
    MathMetrics indexMetrics = MathMetrics.zero;
    double indexX = 0;
    double indexY = 0;

    if (_radicalType == RadicalType.root && _index != null) {
      // Index is at scriptLevel + 2
      final indexContext = context
          .withIncreasedScriptLevel()
          .withIncreasedScriptLevel();

      _index!.updateContextForLayout(indexContext);
      _index!.layout(const BoxConstraints(), parentUsesSize: true);
      indexMetrics = _index!.metrics;

      // Position index using radical kerning
      final kernBefore = constants.radicalKernBeforeDegree * fontSize;
      // kernAfter is used implicitly in indexTotalWidth calculation below
      final degreeRaise = constants.radicalDegreeBottomRaisePercent;

      indexX = kernBefore;

      // Index bottom is raised by degreeRaise * (radicalHeight + ruleThickness)
      final raiseAmount = degreeRaise * (_radicalHeight + _ruleThickness);
      indexY = _radicalHeight - raiseAmount - indexMetrics.lineDescent;
    }

    // Calculate total dimensions
    double totalWidth;
    double xOffset = 0;

    if (_radicalType == RadicalType.root && _index != null) {
      final indexTotalWidth = indexMetrics.width +
          constants.radicalKernBeforeDegree * fontSize +
          constants.radicalKernAfterDegree * fontSize;

      // Index may extend past radical symbol
      if (indexTotalWidth > _radicalWidth) {
        xOffset = indexTotalWidth - _radicalWidth;
        totalWidth = xOffset + _radicalWidth + baseMetrics.width;
      } else {
        totalWidth = _radicalWidth + baseMetrics.width;
      }
    } else {
      totalWidth = _radicalWidth + baseMetrics.width;
    }

    // Ascent includes extra space above vinculum
    final ascent = baseMetrics.inkAscent + gap + _ruleThickness + extraAscender;
    final descent = baseMetrics.lineDescent;

    // Position children
    if (_base != null) {
      final parentData = _base!.parentData as MathParentData;
      parentData.offset = Offset(
        xOffset + _radicalWidth,
        ascent - baseMetrics.lineAscent,
      );
    }

    if (_radicalType == RadicalType.root && _index != null) {
      final parentData = _index!.parentData as MathParentData;
      parentData.offset = Offset(
        indexX,
        ascent - _radicalHeight + indexY,
      );
    }

    return MathMetrics(
      width: totalWidth,
      lineAscent: ascent,
      lineDescent: descent,
      inkAscent: ascent,
      inkDescent: descent,
    );
  }

  @override
  void paint(PaintingContext paintContext, Offset offset) {
    if (context == null) return;

    final canvas = paintContext.canvas;
    final color = context!.color;

    // Calculate radical symbol position
    double xOffset = 0;
    if (_radicalType == RadicalType.root && _index != null) {
      final indexMetrics = _index!.metrics;
      final constants = context!.font.constants;
      final fontSize = context!.fontSize;
      final indexTotalWidth = indexMetrics.width +
          constants.radicalKernBeforeDegree * fontSize +
          constants.radicalKernAfterDegree * fontSize;

      if (indexTotalWidth > _radicalWidth) {
        xOffset = indexTotalWidth - _radicalWidth;
      }
    }

    final radicalX = offset.dx + xOffset;
    final radicalY = offset.dy + metrics.lineAscent - _vinculumY + _ruleThickness / 2;

    // Draw radical symbol (simplified - just draw the shape)
    _drawRadicalSymbol(canvas, radicalX, radicalY, color);

    // Draw vinculum (overbar)
    final vinculumX = radicalX + _radicalWidth;
    final vinculumY = offset.dy + metrics.lineAscent - _vinculumY;

    canvas.drawLine(
      Offset(vinculumX, vinculumY),
      Offset(vinculumX + _vinculumWidth, vinculumY),
      Paint()
        ..color = color
        ..strokeWidth = _ruleThickness
        ..style = PaintingStyle.stroke,
    );

    // Paint children
    if (_base != null) {
      final parentData = _base!.parentData as MathParentData;
      paintContext.paintChild(_base!, offset + parentData.offset);
    }

    if (_index != null) {
      final parentData = _index!.parentData as MathParentData;
      paintContext.paintChild(_index!, offset + parentData.offset);
    }
  }

  void _drawRadicalSymbol(ui.Canvas canvas, double x, double y, ui.Color color) {
    // Draw a simplified radical symbol
    // In a full implementation, this would use the actual glyph from the font

    final paint = Paint()
      ..color = color
      ..strokeWidth = _ruleThickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    // Start from bottom left of the "V" part
    final bottomY = y + _radicalHeight;
    final hookWidth = _radicalWidth * 0.2;
    final vWidth = _radicalWidth * 0.4;

    // Small hook at the start
    path.moveTo(x, bottomY - _radicalHeight * 0.4);
    path.lineTo(x + hookWidth, bottomY - _radicalHeight * 0.3);

    // Down to the bottom point
    path.lineTo(x + hookWidth + vWidth * 0.3, bottomY);

    // Up to the top right
    path.lineTo(x + _radicalWidth, y);

    canvas.drawPath(path, paint);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_base != null && _base!.parentData is MathParentData) {
      final parentData = _base!.parentData as MathParentData;
      if (_base!.hitTest(result, position: position - parentData.offset)) {
        return true;
      }
    }

    if (_index != null && _index!.parentData is MathParentData) {
      final parentData = _index!.parentData as MathParentData;
      if (_index!.hitTest(result, position: position - parentData.offset)) {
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
