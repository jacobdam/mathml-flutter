import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import '../layout/stretch_constraint.dart';
import '../operators/operator_dictionary.dart';
import '../parser/mathml_element.dart';
import 'math_render_object.dart';
import 'render_math_operator.dart';

/// Renders horizontal row layout (<mrow>, <math>, <mstyle>, <merror>, <mphantom>).
///
/// Handles:
/// - Baseline alignment of children
/// - Operator spacing from dictionary
/// - Stretch constraints for stretchy operators
class RenderMathRow extends RenderMathMultiChild {
  MathElementType _elementType;
  bool _isPhantom;
  bool _isError;
  final Color? _errorBackground;
  final Color? _errorBorder;

  RenderMathRow({
    required MathElementType elementType,
    bool isPhantom = false,
    bool isError = false,
    Color? errorBackground,
    Color? errorBorder,
  })  : _elementType = elementType,
        _isPhantom = isPhantom,
        _isError = isError,
        _errorBackground = errorBackground,
        _errorBorder = errorBorder;

  MathElementType get elementType => _elementType;

  set elementType(MathElementType value) {
    if (_elementType != value) {
      _elementType = value;
      markNeedsLayout();
    }
  }

  bool get isPhantom => _isPhantom;

  set isPhantom(bool value) {
    if (_isPhantom != value) {
      _isPhantom = value;
      markNeedsPaint();
    }
  }

  bool get isError => _isError;

  set isError(bool value) {
    if (_isError != value) {
      _isError = value;
      markNeedsPaint();
    }
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final children = mathChildren.toList();

    if (children.isEmpty) {
      return MathMetrics.zero;
    }

    // Phase 1: Identify stretchy operators and layout non-stretchy children
    final childMetrics = <RenderBox, MathMetrics>{};
    final stretchyChildren = <RenderMathOperator>[];
    double maxInkAscent = 0;
    double maxInkDescent = 0;

    for (final child in children) {
      if (child is RenderMathOperator && child.stretchy == true) {
        stretchyChildren.add(child);
      } else {
        final childContext = context.withStretchConstraint(null);
        final metrics = _layoutChild(child, childContext);
        childMetrics[child] = metrics;
        maxInkAscent = math.max(maxInkAscent, metrics.inkAscent);
        maxInkDescent = math.max(maxInkDescent, metrics.inkDescent);
      }
    }

    // Phase 2: Layout stretchy operators with stretch constraints
    if (stretchyChildren.isNotEmpty) {
      final stretchConstraint = StretchConstraint.block(
        targetAscent: maxInkAscent,
        targetDescent: maxInkDescent,
      );

      for (final child in stretchyChildren) {
        final childContext = context.withStretchConstraint(stretchConstraint);
        final metrics = _layoutChild(child, childContext);
        childMetrics[child] = metrics;
      }
    }

    // Phase 3: Calculate spacing and positions
    double x = 0;
    double maxAscent = 0;
    double maxDescent = 0;
    double maxItalicCorrection = 0;

    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      final metrics = childMetrics[child]!;

      // Add left spacing for operators
      if (i > 0) {
        final spacing = _getOperatorSpacing(children, i, context, isLeft: true);
        x += spacing;
      }

      // Store child position
      final parentData = child.parentData as MathParentData;
      parentData.xOffset = x;
      parentData.yOffset = 0; // Will be adjusted for baseline alignment
      parentData.metrics = metrics;

      x += metrics.width;

      // Add right spacing for operators
      if (i < children.length - 1) {
        final spacing = _getOperatorSpacing(children, i, context, isLeft: false);
        x += spacing;
      }

      maxAscent = math.max(maxAscent, metrics.lineAscent);
      maxDescent = math.max(maxDescent, metrics.lineDescent);

      // Track italic correction from last child
      if (i == children.length - 1) {
        maxItalicCorrection = metrics.italicCorrection;
      }
    }

    // Phase 4: Position children with baseline alignment
    for (final child in children) {
      final parentData = child.parentData as MathParentData;
      // Convert to top-relative coordinates (baseline at maxAscent from top)
      parentData.offset = Offset(parentData.xOffset, maxAscent - parentData.metrics!.lineAscent);
    }

    return MathMetrics(
      width: x,
      lineAscent: maxAscent,
      lineDescent: maxDescent,
      inkAscent: maxInkAscent > 0 ? maxInkAscent : maxAscent,
      inkDescent: maxInkDescent > 0 ? maxInkDescent : maxDescent,
      italicCorrection: maxItalicCorrection,
    );
  }

  MathMetrics _layoutChild(RenderBox child, MathLayoutContext context) {
    if (child is RenderMathBox) {
      child.updateContextForLayout(context);
      child.layout(const BoxConstraints(), parentUsesSize: true);
      return child.metrics;
    } else {
      child.layout(const BoxConstraints(), parentUsesSize: true);
      return MathMetrics.simple(
        width: child.size.width,
        ascent: child.size.height * 0.8,
        descent: child.size.height * 0.2,
      );
    }
  }

  double _getOperatorSpacing(
    List<RenderBox> children,
    int index,
    MathLayoutContext context, {
    required bool isLeft,
  }) {
    final child = children[index];

    // Only operators contribute spacing
    if (child is! RenderMathOperator) return 0;

    final text = child.text;

    // Get explicit spacing from attributes
    final explicitSpace = isLeft ? child.lspace : child.rspace;
    if (explicitSpace != null) {
      return _parseLength(explicitSpace, context) ?? 0;
    }

    // Determine form based on position
    final form = _determineOperatorForm(children, index);

    // Look up in dictionary
    final props = OperatorDictionary.getProperties(text, form);
    if (props != null) {
      final space = isLeft ? props.lspace : props.rspace;
      return space * context.fontSize;
    }

    return 0;
  }

  OperatorForm _determineOperatorForm(List<RenderBox> children, int index) {
    // Skip space-like elements for form determination
    var firstNonSpace = -1;
    var lastNonSpace = -1;

    for (var i = 0; i < children.length; i++) {
      if (!_isSpaceLike(children[i])) {
        if (firstNonSpace == -1) firstNonSpace = i;
        lastNonSpace = i;
      }
    }

    if (index == firstNonSpace) {
      return OperatorForm.prefix;
    }
    if (index == lastNonSpace) {
      return OperatorForm.postfix;
    }
    return OperatorForm.infix;
  }

  bool _isSpaceLike(RenderBox child) {
    // mspace and mtext are space-like
    // For now, just check if it's a math space
    return child is RenderMathBox && child.metrics.width == 0;
  }

  double? _parseLength(String value, MathLayoutContext context) {
    final match = RegExp(r'^(-?[\d.]+)(em|ex|px|pt|%)?$').firstMatch(value.trim());
    if (match == null) return null;

    final number = double.tryParse(match.group(1)!);
    if (number == null) return null;

    final unit = match.group(2) ?? 'em';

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
        return number / 100 * context.fontSize;
      default:
        return number * context.fontSize;
    }
  }

  @override
  void paint(PaintingContext paintContext, Offset offset) {
    // Don't paint if phantom
    if (_isPhantom) return;

    // Paint error background and border
    if (_isError) {
      final canvas = paintContext.canvas;
      final rect = offset & size;

      // Background
      if (_errorBackground != null) {
        canvas.drawRect(
          rect,
          Paint()
            ..color = _errorBackground!
            ..style = PaintingStyle.fill,
        );
      } else {
        canvas.drawRect(
          rect,
          Paint()
            ..color = const ui.Color(0xFFFFFFE0) // lightYellow
            ..style = PaintingStyle.fill,
        );
      }

      // Border
      canvas.drawRect(
        rect,
        Paint()
          ..color = _errorBorder ?? const ui.Color(0xFFFF0000) // red
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // Paint children
    super.paint(paintContext, offset);
  }
}
