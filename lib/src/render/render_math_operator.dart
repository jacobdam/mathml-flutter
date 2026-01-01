import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../font/glyph_shaper.dart';
import '../font/stix2_math_data.dart';
import '../font/stix2_glyph_constructions.dart';
import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import '../layout/stretch_constraint.dart';
import '../parser/mathml_element.dart';
import 'math_render_object.dart';

/// Renders operators (<mo>).
///
/// Operators can render in two modes:
/// 1. Text mode: Like a regular token
/// 2. Stretch mode: Stretched to match sibling content size
class RenderMathOperator extends RenderMathLeaf {
  String _text;
  OperatorForm? _form;
  bool? _stretchy;
  bool? _symmetric;
  bool? _largeop;
  bool? _movablelimits;
  bool? _accent;
  String? _lspace;
  String? _rspace;
  String? _minsize;
  String? _maxsize;

  ui.Paragraph? _paragraph;
  bool _isStretched = false;
  double _stretchedHeight = 0;
  double _stretchedWidth = 0;

  // Path-based rendering
  ShapedGlyph? _shapedGlyph;
  bool _usePathRendering = false;

  RenderMathOperator({
    required String text,
    OperatorForm? form,
    bool? stretchy,
    bool? symmetric,
    bool? largeop,
    bool? movablelimits,
    bool? accent,
    String? lspace,
    String? rspace,
    String? minsize,
    String? maxsize,
  })  : _text = text,
        _form = form,
        _stretchy = stretchy,
        _symmetric = symmetric,
        _largeop = largeop,
        _movablelimits = movablelimits,
        _accent = accent,
        _lspace = lspace,
        _rspace = rspace,
        _minsize = minsize,
        _maxsize = maxsize;

  String get text => _text;

  set text(String value) {
    if (_text != value) {
      _text = value;
      _paragraph = null;
      markNeedsLayout();
    }
  }

  OperatorForm? get form => _form;

  set form(OperatorForm? value) {
    if (_form != value) {
      _form = value;
      markNeedsLayout();
    }
  }

  bool? get stretchy => _stretchy;

  set stretchy(bool? value) {
    if (_stretchy != value) {
      _stretchy = value;
      markNeedsLayout();
    }
  }

  bool? get symmetric => _symmetric;

  set symmetric(bool? value) {
    if (_symmetric != value) {
      _symmetric = value;
      markNeedsLayout();
    }
  }

  bool? get largeop => _largeop;

  set largeop(bool? value) {
    if (_largeop != value) {
      _largeop = value;
      markNeedsLayout();
    }
  }

  bool? get movablelimits => _movablelimits;

  set movablelimits(bool? value) {
    if (_movablelimits != value) {
      _movablelimits = value;
      markNeedsLayout();
    }
  }

  bool? get accent => _accent;

  set accent(bool? value) {
    if (_accent != value) {
      _accent = value;
      markNeedsLayout();
    }
  }

  String? get lspace => _lspace;

  set lspace(String? value) {
    if (_lspace != value) {
      _lspace = value;
      markNeedsLayout();
    }
  }

  String? get rspace => _rspace;

  set rspace(String? value) {
    if (_rspace != value) {
      _rspace = value;
      markNeedsLayout();
    }
  }

  String? get minsize => _minsize;

  set minsize(String? value) {
    if (_minsize != value) {
      _minsize = value;
      markNeedsLayout();
    }
  }

  String? get maxsize => _maxsize;

  set maxsize(String? value) {
    if (_maxsize != value) {
      _maxsize = value;
      markNeedsLayout();
    }
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    if (_text.isEmpty) {
      return MathMetrics.zero;
    }

    // Check if we should stretch
    final stretchConstraint = context.stretchConstraint;
    final shouldStretch = _stretchy == true && stretchConstraint != null;

    if (shouldStretch) {
      return _layoutStretched(context, stretchConstraint);
    } else if (_largeop == true && context.isDisplayStyle) {
      return _layoutLargeOperator(context);
    } else {
      return _layoutText(context);
    }
  }

  MathMetrics _layoutText(MathLayoutContext context) {
    _isStretched = false;
    _usePathRendering = false;
    _shapedGlyph = null;

    // Build paragraph for measurement and painting
    _paragraph = context.font.buildParagraph(
      _text,
      context.fontSize,
      context.color,
    );
    _paragraph!.layout(const ui.ParagraphConstraints(width: double.infinity));

    // Get metrics from font
    final fontMetrics = context.font.measureText(_text, context.fontSize);

    // Get italic correction if available
    final codePoint = _text.codeUnits.isNotEmpty ? _text.codeUnits.first : 0;
    final italicCorrection =
        context.font.getItalicCorrection(codePoint, context.fontSize);

    // NOTE: Per MathML Core spec, binary operators are NOT automatically
    // centered on the math axis by the layout engine. Instead, proper math
    // fonts (with OpenType MATH tables) are designed with operator glyphs
    // already centered at the axis height. The layout engine just uses
    // the font metrics as-is.
    //
    // See: https://learn.microsoft.com/en-us/typography/opentype/spec/math
    // "binary and relational operators are not vertically centered by the
    // layout engine and are kept in their default positions"

    return fontMetrics.copyWith(italicCorrection: italicCorrection);
  }

  double _largeOpScale = 1.0;
  bool _isLargeOp = false;

  /// Layout a large operator in display style.
  ///
  /// Per MathML Core spec:
  /// "a non-stretchy largeop glyph is treated as stretchy with target
  /// dimension displayOperatorMinHeight"
  ///
  /// The algorithm:
  /// 1. Check if MathGlyphConstruction exists for the glyph
  /// 2. If base glyph >= displayOperatorMinHeight, use it
  /// 3. Browse variants, find first with advanceMeasurement >= target
  /// 4. If no variant sufficient, use GlyphAssembly
  /// 5. Return shaped glyph with metrics
  MathMetrics _layoutLargeOperator(MathLayoutContext context) {
    final codePoint = _text.codeUnits.isNotEmpty ? _text.codeUnits.first : 0;

    // Try path-based rendering first (spec-compliant)
    if (Stix2GlyphConstructions.hasConstruction(codePoint)) {
      _shapedGlyph = GlyphShaper.shapeForLargeOp(codePoint, context.fontSize);

      if (_shapedGlyph != null) {
        _usePathRendering = true;
        _isLargeOp = true;
        _largeOpScale = 1.0; // Not needed for path rendering

        return MathMetrics(
          width: _shapedGlyph!.width,
          lineAscent: _shapedGlyph!.ascent,
          lineDescent: _shapedGlyph!.descent,
          inkAscent: _shapedGlyph!.ascent,
          inkDescent: _shapedGlyph!.descent,
          italicCorrection: _shapedGlyph!.italicCorrection,
        );
      }
    }

    // Fall back to text-based scaling
    _usePathRendering = false;
    _largeOpScale = Stix2MathData.getLargeOpScale(codePoint);
    _isLargeOp = _largeOpScale > 1.0;

    if (!_isLargeOp) {
      return _layoutText(context);
    }

    // Build paragraph at base size for measurement
    _paragraph = context.font.buildParagraph(
      _text,
      context.fontSize,
      context.color,
    );
    _paragraph!.layout(const ui.ParagraphConstraints(width: double.infinity));

    // Get base metrics
    final baseMetrics = context.font.measureText(_text, context.fontSize);

    // Scale the height to match the selected display variant
    final scaledAscent = baseMetrics.lineAscent * _largeOpScale;
    final scaledDescent = baseMetrics.lineDescent * _largeOpScale;

    // Get italic correction
    final italicCorrection =
        context.font.getItalicCorrection(codePoint, context.fontSize);

    return MathMetrics(
      width: baseMetrics.width,
      lineAscent: scaledAscent,
      lineDescent: scaledDescent,
      inkAscent: scaledAscent,
      inkDescent: scaledDescent,
      italicCorrection: italicCorrection,
    );
  }

  MathMetrics _layoutStretched(
    MathLayoutContext context,
    StretchConstraint constraint,
  ) {
    _isStretched = true;

    final codePoint = _text.codeUnits.isNotEmpty ? _text.codeUnits.first : 0;

    if (constraint.axis == StretchAxis.block) {
      // Vertical stretching
      var targetAscent = constraint.targetAscent ?? 0;
      var targetDescent = constraint.targetDescent ?? 0;

      // Apply symmetric adjustment if needed
      if (_symmetric == true) {
        final axisHeight = context.font.getAxisHeight(context.fontSize);
        final maxExtent =
            (targetAscent - axisHeight).abs().clamp(0, double.infinity);
        final minExtent =
            (targetDescent + axisHeight).abs().clamp(0, double.infinity);
        final extent = maxExtent > minExtent ? maxExtent : minExtent;
        targetAscent = axisHeight + extent;
        targetDescent = extent - axisHeight;
      }

      // Apply min/max constraints
      var targetHeight = targetAscent + targetDescent;
      targetHeight = _applyMinMaxConstraints(targetHeight, context);

      // Recalculate ascent/descent after constraints
      if (_symmetric == true) {
        final axisHeight = context.font.getAxisHeight(context.fontSize);
        targetAscent = targetHeight / 2 + axisHeight;
        targetDescent = targetHeight / 2 - axisHeight;
      }

      _stretchedHeight = targetHeight;

      // Get base glyph height from construction data (accurate) or fall back to font metrics
      final baseVariantSize = Stix2GlyphConstructions.getBaseVariantSize(codePoint);
      double baseHeight;
      if (baseVariantSize != null) {
        // Use actual glyph height from OpenType MATH table (design units → pixels)
        baseHeight = baseVariantSize * context.fontSize / GlyphShaper.unitsPerEm;
      } else {
        // Fall back to font metrics (less accurate, uses paragraph line height)
        final baseMetrics = context.font.measureGlyph(codePoint, context.fontSize);
        baseHeight = baseMetrics.lineAscent + baseMetrics.lineDescent;
      }

      // If target is smaller than the base glyph, just use normal text rendering
      // (no stretching needed - the glyph is already big enough)
      if (targetHeight <= baseHeight * 1.1) {
        _isStretched = false;
        _usePathRendering = false;
        return _layoutText(context);
      }

      // Try path-based rendering (spec-compliant glyph shaping)
      final targetDesignUnits = targetHeight * GlyphShaper.unitsPerEm / context.fontSize;

      // Use path rendering if we have construction data and target is large enough
      final shouldUsePath = baseVariantSize != null && targetDesignUnits >= baseVariantSize;

      if (shouldUsePath) {
        _shapedGlyph = GlyphShaper.shapeToBlockSize(
          codePoint,
          targetDesignUnits,
          context.fontSize,
        );

        if (_shapedGlyph != null) {
          _usePathRendering = true;
          _stretchedWidth = _shapedGlyph!.width;

          // Use actual glyph metrics - the delimiter may be larger than target
          // (e.g., base parenthesis is 933 units, can't be smaller)
          // For symmetric delimiters, center on the math axis
          double glyphAscent = _shapedGlyph!.ascent;
          double glyphDescent = _shapedGlyph!.descent;

          if (_symmetric == true) {
            // Center the glyph on the math axis
            final axisHeight = context.font.getAxisHeight(context.fontSize);
            final glyphHeight = glyphAscent + glyphDescent;
            glyphAscent = glyphHeight / 2 + axisHeight;
            glyphDescent = glyphHeight / 2 - axisHeight;
          }

          return MathMetrics(
            width: _shapedGlyph!.width,
            lineAscent: glyphAscent,
            lineDescent: glyphDescent,
            inkAscent: glyphAscent,
            inkDescent: glyphDescent,
            italicCorrection: _shapedGlyph!.italicCorrection,
          );
        }
      }

      // Fall back to text-based stretching
      _usePathRendering = false;

      // Get glyph metrics for width
      final glyphMetrics = context.font.measureGlyph(codePoint, context.fontSize);
      _stretchedWidth = glyphMetrics.width;

      // Build paragraph for painting (will be scaled)
      _paragraph = context.font.buildParagraph(
        _text,
        context.fontSize,
        context.color,
      );
      _paragraph!.layout(const ui.ParagraphConstraints(width: double.infinity));

      return MathMetrics(
        width: _stretchedWidth,
        lineAscent: targetAscent,
        lineDescent: targetDescent,
        inkAscent: targetAscent,
        inkDescent: targetDescent,
        italicCorrection:
            context.font.getItalicCorrection(codePoint, context.fontSize),
      );
    } else {
      // Horizontal stretching (not yet path-based)
      _usePathRendering = false;
      var targetWidth = constraint.targetWidth ?? 0;
      targetWidth = _applyMinMaxConstraints(targetWidth, context);
      _stretchedWidth = targetWidth;

      // Get base glyph metrics for height
      final baseMetrics = context.font.measureGlyph(codePoint, context.fontSize);
      _stretchedHeight = baseMetrics.height;

      _paragraph = context.font.buildParagraph(
        _text,
        context.fontSize,
        context.color,
      );
      _paragraph!.layout(const ui.ParagraphConstraints(width: double.infinity));

      return MathMetrics(
        width: targetWidth,
        lineAscent: baseMetrics.lineAscent,
        lineDescent: baseMetrics.lineDescent,
        inkAscent: baseMetrics.inkAscent,
        inkDescent: baseMetrics.inkDescent,
      );
    }
  }

  double _applyMinMaxConstraints(double value, MathLayoutContext context) {
    var result = value;

    if (_minsize != null) {
      final min = _parseLength(_minsize!, context);
      if (min != null && result < min) {
        result = min;
      }
    }

    if (_maxsize != null) {
      final max = _parseLength(_maxsize!, context);
      if (max != null && result > max) {
        result = max;
      }
    }

    return result;
  }

  double? _parseLength(String value, MathLayoutContext context) {
    // Handle 'infinity'
    if (value.toLowerCase() == 'infinity') {
      return double.infinity;
    }

    // Try to parse as number with unit
    final match = RegExp(r'^([\d.]+)(em|ex|px|pt|%)?$').firstMatch(value);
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
      case '%':
        return number / 100 * context.fontSize;
      default:
        return number * context.fontSize;
    }
  }

  @override
  void paint(PaintingContext paintContext, Offset offset) {
    // Use path-based rendering if available
    if (_usePathRendering && _shapedGlyph != null) {
      _paintPath(paintContext, offset);
      return;
    }

    // Fall back to text-based rendering
    if (_paragraph == null) return;

    if (_isStretched) {
      _paintStretchedText(paintContext, offset);
    } else if (_isLargeOp && _largeOpScale > 1.0) {
      _paintLargeOperatorText(paintContext, offset);
    } else {
      paintContext.canvas.drawParagraph(_paragraph!, offset);
    }
  }

  /// Paint using path-based rendering (spec-compliant).
  void _paintPath(PaintingContext paintContext, Offset offset) {
    final canvas = paintContext.canvas;
    final path = _shapedGlyph!.path;
    final color = context?.color ?? const ui.Color(0xFF000000);

    final paint = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.fill;

    canvas.save();
    // The path is already transformed: font Y-up → Flutter Y-down with
    // translation so that path top is at y=0, baseline at y=ascent.
    // Just translate to the box position.
    canvas.translate(offset.dx, offset.dy);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _paintLargeOperatorText(PaintingContext paintContext, Offset offset) {
    final canvas = paintContext.canvas;

    canvas.save();

    // Get original size
    final originalHeight = _paragraph!.height;

    if (originalHeight > 0) {
      // Scale vertically to display size
      canvas.translate(offset.dx, offset.dy);
      canvas.scale(1.0, _largeOpScale);
      canvas.drawParagraph(_paragraph!, Offset.zero);
    } else {
      canvas.drawParagraph(_paragraph!, offset);
    }

    canvas.restore();
  }

  void _paintStretchedText(PaintingContext paintContext, Offset offset) {
    final canvas = paintContext.canvas;

    canvas.save();

    // Get original size
    final originalWidth = _paragraph!.maxIntrinsicWidth;
    final originalHeight = _paragraph!.height;

    if (originalWidth > 0 && originalHeight > 0) {
      // Calculate scale factors
      final scaleX = _stretchedWidth / originalWidth;
      final scaleY = _stretchedHeight / originalHeight;

      canvas.translate(offset.dx, offset.dy);

      // For vertical stretching, we want to maintain width but scale height
      if (context?.stretchConstraint?.axis == StretchAxis.block) {
        canvas.scale(1, scaleY);
      } else {
        canvas.scale(scaleX, 1);
      }

      canvas.drawParagraph(_paragraph!, Offset.zero);
    } else {
      canvas.drawParagraph(_paragraph!, offset);
    }

    canvas.restore();
  }

  @override
  bool hitTestSelf(Offset position) => true;
}
