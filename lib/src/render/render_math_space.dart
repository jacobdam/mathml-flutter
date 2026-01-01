import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import 'math_render_object.dart';

/// Renders empty space (<mspace>).
///
/// Creates a blank space with specified width, height (ascent), and depth (descent).
class RenderMathSpace extends RenderMathLeaf {
  String? _spaceWidth;
  String? _spaceHeight;
  String? _spaceDepth;

  RenderMathSpace({
    String? width,
    String? height,
    String? depth,
  })  : _spaceWidth = width,
        _spaceHeight = height,
        _spaceDepth = depth;

  String? get spaceWidth => _spaceWidth;

  set spaceWidth(String? value) {
    if (_spaceWidth != value) {
      _spaceWidth = value;
      markNeedsLayout();
    }
  }

  String? get spaceHeight => _spaceHeight;

  set spaceHeight(String? value) {
    if (_spaceHeight != value) {
      _spaceHeight = value;
      markNeedsLayout();
    }
  }

  String? get spaceDepth => _spaceDepth;

  set spaceDepth(String? value) {
    if (_spaceDepth != value) {
      _spaceDepth = value;
      markNeedsLayout();
    }
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final parsedWidth = _parseLength(_spaceWidth, context) ?? 0;
    final parsedHeight = _parseLength(_spaceHeight, context) ?? 0;
    final parsedDepth = _parseLength(_spaceDepth, context) ?? 0;

    return MathMetrics.simple(
      width: parsedWidth,
      ascent: parsedHeight,
      descent: parsedDepth,
    );
  }

  double? _parseLength(String? value, MathLayoutContext context) {
    if (value == null || value.isEmpty) return null;

    // Try to parse as number with unit
    final match = RegExp(r'^(-?[\d.]+)(em|ex|px|pt|cm|mm|in|%)?$')
        .firstMatch(value.trim());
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
        return number * 96 / 72; // 1pt = 96/72 px
      case 'cm':
        return number * 96 / 2.54; // 96 dpi
      case 'mm':
        return number * 96 / 25.4;
      case 'in':
        return number * 96;
      case '%':
        return number / 100 * context.fontSize;
      default:
        return number * context.fontSize;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // Space is invisible, nothing to paint
  }

  @override
  bool hitTestSelf(Offset position) => false;
}
