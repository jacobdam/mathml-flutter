import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import '../parser/mathml_element.dart';
import 'math_render_object.dart';

/// Renders text tokens (mi, mn, mtext, ms).
///
/// This render object handles the basic text rendering for mathematical
/// identifiers, numbers, text, and string literals.
class RenderMathToken extends RenderMathLeaf {
  String _text;
  MathElementType _elementType;
  String? _mathvariant;
  ui.Paragraph? _paragraph;

  RenderMathToken({
    required String text,
    required MathElementType elementType,
    String? mathvariant,
  })  : _text = text,
        _elementType = elementType,
        _mathvariant = mathvariant;

  String get text => _text;

  set text(String value) {
    if (_text != value) {
      _text = value;
      _paragraph = null;
      markNeedsLayout();
    }
  }

  MathElementType get elementType => _elementType;

  set elementType(MathElementType value) {
    if (_elementType != value) {
      _elementType = value;
      _paragraph = null;
      markNeedsLayout();
    }
  }

  String? get mathvariant => _mathvariant;

  set mathvariant(String? value) {
    if (_mathvariant != value) {
      _mathvariant = value;
      _paragraph = null;
      markNeedsLayout();
    }
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    if (_text.isEmpty) {
      return MathMetrics.zero;
    }

    // Apply math-auto transform for single-character identifiers
    final displayText = _getDisplayText();

    // Build paragraph for measurement and painting
    _paragraph = context.font.buildParagraph(
      displayText,
      context.fontSize,
      context.color,
    );
    _paragraph!.layout(const ui.ParagraphConstraints(width: double.infinity));

    // Get metrics from font
    final fontMetrics = context.font.measureText(displayText, context.fontSize);

    return fontMetrics;
  }

  String _getDisplayText() {
    // For <mi> elements with single character and no mathvariant="normal",
    // apply mathematical italic transformation
    if (_elementType == MathElementType.mi &&
        _text.length == 1 &&
        _mathvariant?.toLowerCase() != 'normal') {
      return _applyMathAutoTransform(_text);
    }
    return _text;
  }

  /// Applies the math-auto text transform (italic mapping for single characters).
  String _applyMathAutoTransform(String text) {
    if (text.length != 1) return text;

    final codeUnit = text.codeUnitAt(0);

    // Latin lowercase letters (a-z) → Mathematical Italic Small Letters
    if (codeUnit >= 0x61 && codeUnit <= 0x7A) {
      // Special case: 'h' maps to ℎ (U+210E PLANCK CONSTANT)
      if (codeUnit == 0x68) {
        return '\u{210E}';
      }
      // a-z → 𝑎-𝑧 (U+1D44E - U+1D467, with gap for h)
      final offset = codeUnit - 0x61;
      if (offset < 7) {
        // a-g
        return String.fromCharCode(0x1D44E + offset);
      } else {
        // i-z (skip h)
        return String.fromCharCode(0x1D44E + offset);
      }
    }

    // Latin uppercase letters (A-Z) → Mathematical Italic Capital Letters
    if (codeUnit >= 0x41 && codeUnit <= 0x5A) {
      // A-Z → 𝐴-𝑍 (U+1D434 - U+1D44D)
      return String.fromCharCode(0x1D434 + (codeUnit - 0x41));
    }

    // Greek lowercase letters
    if (codeUnit >= 0x03B1 && codeUnit <= 0x03C9) {
      // α-ω → Mathematical Italic Small Greek Letters
      // U+1D6FC - U+1D714
      return String.fromCharCode(0x1D6FC + (codeUnit - 0x03B1));
    }

    // Greek uppercase letters
    if (codeUnit >= 0x0391 && codeUnit <= 0x03A9) {
      // Α-Ω → Mathematical Italic Capital Greek Letters
      // U+1D6E2 - U+1D6FA
      return String.fromCharCode(0x1D6E2 + (codeUnit - 0x0391));
    }

    return text;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_paragraph == null) return;

    // Paint at baseline position
    // The paragraph's baseline is at the top of the text, so we need to
    // offset by the ascent to align with our baseline
    final paintOffset = Offset(
      offset.dx,
      offset.dy, // Already adjusted in parent's positionChild
    );

    context.canvas.drawParagraph(_paragraph!, paintOffset);
  }

  @override
  bool hitTestSelf(Offset position) => true;
}
