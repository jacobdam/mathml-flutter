import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import '../layout/stretch_constraint.dart';
import 'math_render_object.dart';

/// Configuration for which under/over scripts are present.
enum UnderOverType {
  /// Only underscript (munder)
  under,

  /// Only overscript (mover)
  over,

  /// Both under and overscript (munderover)
  both,
}

/// Renders under/over scripts (<munder>, <mover>, <munderover>).
///
/// Positions scripts centered above/below the base.
/// Handles:
/// - Accent positioning (tighter spacing, no size change)
/// - Large operator limits
/// - Stretchy horizontal scripts
/// - movablelimits behavior (converts to subscript/superscript in compact style)
class RenderMathUnderOver extends RenderMathBox {
  RenderMathBox? _base;
  RenderMathBox? _underscript;
  RenderMathBox? _overscript;
  UnderOverType _underOverType;
  bool? _accent;
  bool? _accentunder;

  // Computed values during layout
  double _underShift = 0;
  double _overShift = 0;

  RenderMathUnderOver({
    RenderMathBox? base,
    RenderMathBox? underscript,
    RenderMathBox? overscript,
    required UnderOverType underOverType,
    bool? accent,
    bool? accentunder,
  })  : _underOverType = underOverType,
        _accent = accent,
        _accentunder = accentunder {
    if (base != null) {
      _base = base;
      adoptChild(_base!);
    }
    if (underscript != null) {
      _underscript = underscript;
      adoptChild(_underscript!);
    }
    if (overscript != null) {
      _overscript = overscript;
      adoptChild(_overscript!);
    }
  }

  RenderMathBox? get base => _base;

  set base(RenderMathBox? value) {
    if (_base != null) dropChild(_base!);
    _base = value;
    if (_base != null) adoptChild(_base!);
    markNeedsLayout();
  }

  RenderMathBox? get underscript => _underscript;

  set underscript(RenderMathBox? value) {
    if (_underscript != null) dropChild(_underscript!);
    _underscript = value;
    if (_underscript != null) adoptChild(_underscript!);
    markNeedsLayout();
  }

  RenderMathBox? get overscript => _overscript;

  set overscript(RenderMathBox? value) {
    if (_overscript != null) dropChild(_overscript!);
    _overscript = value;
    if (_overscript != null) adoptChild(_overscript!);
    markNeedsLayout();
  }

  UnderOverType get underOverType => _underOverType;

  set underOverType(UnderOverType value) {
    if (_underOverType != value) {
      _underOverType = value;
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

  bool? get accentunder => _accentunder;

  set accentunder(bool? value) {
    if (_accentunder != value) {
      _accentunder = value;
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _base?.attach(owner);
    _underscript?.attach(owner);
    _overscript?.attach(owner);
  }

  @override
  void detach() {
    _base?.detach();
    _underscript?.detach();
    _overscript?.detach();
    super.detach();
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    if (_base != null) visitor(_base!);
    if (_underscript != null) visitor(_underscript!);
    if (_overscript != null) visitor(_overscript!);
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final constants = context.font.constants;
    final fontSize = context.fontSize;

    // TODO: Handle movablelimits - if base is embellished operator with
    // movablelimits=true and mathStyle=compact, render as scripts instead

    // Layout base
    MathMetrics baseMetrics = MathMetrics.zero;
    if (_base != null) {
      _base!.updateContextForLayout(context);
      _base!.layout(const BoxConstraints(), parentUsesSize: true);
      baseMetrics = _base!.metrics;
    }

    // Determine if scripts are accents
    final isOverAccent = _accent == true;
    final isUnderAccent = _accentunder == true;

    // Layout scripts
    MathMetrics underMetrics = MathMetrics.zero;
    MathMetrics overMetrics = MathMetrics.zero;

    if (_underscript != null) {
      // Accents don't change script level
      final underContext = isUnderAccent
          ? context
          : context.withIncreasedScriptLevel();

      // Check if underscript should stretch horizontally
      if (_shouldStretchHorizontally(_underscript!)) {
        final stretchContext = underContext.withStretchConstraint(
          StretchConstraint.inline(targetWidth: baseMetrics.width),
        );
        _underscript!.updateContextForLayout(stretchContext);
      } else {
        _underscript!.updateContextForLayout(underContext);
      }

      _underscript!.layout(const BoxConstraints(), parentUsesSize: true);
      underMetrics = _underscript!.metrics;
    }

    if (_overscript != null) {
      final overContext = isOverAccent
          ? context
          : context.withIncreasedScriptLevel();

      if (_shouldStretchHorizontally(_overscript!)) {
        final stretchContext = overContext.withStretchConstraint(
          StretchConstraint.inline(targetWidth: baseMetrics.width),
        );
        _overscript!.updateContextForLayout(stretchContext);
      } else {
        _overscript!.updateContextForLayout(overContext);
      }

      _overscript!.layout(const BoxConstraints(), parentUsesSize: true);
      overMetrics = _overscript!.metrics;
    }

    // Calculate shifts using appropriate constants
    _underShift = 0;
    _overShift = 0;

    if (_underscript != null) {
      if (isUnderAccent) {
        // Use accent spacing
        final gap = constants.underbarVerticalGap * fontSize;
        _underShift = baseMetrics.inkDescent + gap + underMetrics.inkAscent;
      } else {
        // Use limit spacing
        final gapMin = constants.lowerLimitGapMin * fontSize;
        final baselineDrop = constants.lowerLimitBaselineDropMin * fontSize;
        _underShift = math.max(
          baseMetrics.inkDescent + gapMin + underMetrics.inkAscent,
          baselineDrop + underMetrics.lineAscent,
        );
      }
    }

    if (_overscript != null) {
      if (isOverAccent) {
        // Use accent spacing - position relative to accent base height
        final accentBaseHeight = constants.accentBaseHeight * fontSize;
        final gap = constants.overbarVerticalGap * fontSize;

        // Accent is positioned at minimum distance from top of base
        final baseTop = math.min(baseMetrics.inkAscent, accentBaseHeight);
        _overShift = baseTop + gap + overMetrics.inkDescent;
      } else {
        // Use limit spacing
        final gapMin = constants.upperLimitGapMin * fontSize;
        final baselineRise = constants.upperLimitBaselineRiseMin * fontSize;
        _overShift = math.max(
          baseMetrics.inkAscent + gapMin + overMetrics.inkDescent,
          baselineRise + overMetrics.lineDescent,
        );
      }
    }

    // Calculate dimensions
    final width = math.max(
      baseMetrics.width,
      math.max(underMetrics.width, overMetrics.width),
    );

    double ascent = baseMetrics.lineAscent;
    double descent = baseMetrics.lineDescent;

    if (_overscript != null) {
      ascent = _overShift + overMetrics.lineAscent;
    }

    if (_underscript != null) {
      descent = _underShift + underMetrics.lineDescent;
    }

    // Position children (all centered horizontally)
    final baseX = (width - baseMetrics.width) / 2;
    final underX = (width - underMetrics.width) / 2;
    final overX = (width - overMetrics.width) / 2;

    if (_base != null) {
      final parentData = _base!.parentData as MathParentData;
      parentData.offset = Offset(baseX, ascent - baseMetrics.lineAscent);
    }

    if (_underscript != null) {
      final parentData = _underscript!.parentData as MathParentData;
      // Underscript is below base
      parentData.offset = Offset(
        underX,
        ascent + _underShift - underMetrics.lineAscent,
      );
    }

    if (_overscript != null) {
      final parentData = _overscript!.parentData as MathParentData;
      // Overscript is above base
      parentData.offset = Offset(
        overX,
        ascent - _overShift - overMetrics.lineAscent,
      );
    }

    return MathMetrics(
      width: width,
      lineAscent: ascent,
      lineDescent: descent,
      inkAscent: ascent,
      inkDescent: descent,
    );
  }

  bool _shouldStretchHorizontally(RenderMathBox child) {
    // TODO: Check if child is a stretchy operator with horizontal stretch axis
    return false;
  }

  @override
  void paint(PaintingContext paintContext, Offset offset) {
    if (_base != null) {
      final parentData = _base!.parentData as MathParentData;
      paintContext.paintChild(_base!, offset + parentData.offset);
    }

    if (_underscript != null) {
      final parentData = _underscript!.parentData as MathParentData;
      paintContext.paintChild(_underscript!, offset + parentData.offset);
    }

    if (_overscript != null) {
      final parentData = _overscript!.parentData as MathParentData;
      paintContext.paintChild(_overscript!, offset + parentData.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_overscript, _base, _underscript]) {
      if (child != null && child.parentData is MathParentData) {
        final parentData = child.parentData as MathParentData;
        if (child.hitTest(result, position: position - parentData.offset)) {
          return true;
        }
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
