import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import 'math_render_object.dart';

/// Configuration for which scripts are present.
enum ScriptType {
  /// Only subscript (msub)
  subscript,

  /// Only superscript (msup)
  superscript,

  /// Both subscript and superscript (msubsup)
  both,
}

/// Renders scripts (<msub>, <msup>, <msubsup>).
///
/// Positions subscripts and superscripts at the corners of the base.
/// Uses OpenType MATH constants for precise positioning.
class RenderMathScripts extends RenderMathBox {
  RenderMathBox? _base;
  RenderMathBox? _subscript;
  RenderMathBox? _superscript;
  ScriptType _scriptType;

  // Computed values during layout
  double _subShift = 0;
  double _superShift = 0;

  RenderMathScripts({
    RenderMathBox? base,
    RenderMathBox? subscript,
    RenderMathBox? superscript,
    required ScriptType scriptType,
  }) : _scriptType = scriptType {
    if (base != null) {
      _base = base;
      adoptChild(_base!);
    }
    if (subscript != null) {
      _subscript = subscript;
      adoptChild(_subscript!);
    }
    if (superscript != null) {
      _superscript = superscript;
      adoptChild(_superscript!);
    }
  }

  RenderMathBox? get base => _base;

  set base(RenderMathBox? value) {
    if (_base != null) dropChild(_base!);
    _base = value;
    if (_base != null) adoptChild(_base!);
    markNeedsLayout();
  }

  RenderMathBox? get subscript => _subscript;

  set subscript(RenderMathBox? value) {
    if (_subscript != null) dropChild(_subscript!);
    _subscript = value;
    if (_subscript != null) adoptChild(_subscript!);
    markNeedsLayout();
  }

  RenderMathBox? get superscript => _superscript;

  set superscript(RenderMathBox? value) {
    if (_superscript != null) dropChild(_superscript!);
    _superscript = value;
    if (_superscript != null) adoptChild(_superscript!);
    markNeedsLayout();
  }

  ScriptType get scriptType => _scriptType;

  set scriptType(ScriptType value) {
    if (_scriptType != value) {
      _scriptType = value;
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _base?.attach(owner);
    _subscript?.attach(owner);
    _superscript?.attach(owner);
  }

  @override
  void detach() {
    _base?.detach();
    _subscript?.detach();
    _superscript?.detach();
    super.detach();
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    if (_base != null) visitor(_base!);
    if (_subscript != null) visitor(_subscript!);
    if (_superscript != null) visitor(_superscript!);
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final constants = context.font.constants;
    final fontSize = context.fontSize;

    // Layout base at current script level
    MathMetrics baseMetrics = MathMetrics.zero;
    if (_base != null) {
      _base!.updateContextForLayout(context);
      _base!.layout(const BoxConstraints(), parentUsesSize: true);
      baseMetrics = _base!.metrics;
    }

    // Layout scripts at increased script level
    final scriptContext = context.withIncreasedScriptLevel();
    MathMetrics subMetrics = MathMetrics.zero;
    MathMetrics supMetrics = MathMetrics.zero;

    if (_subscript != null) {
      _subscript!.updateContextForLayout(scriptContext);
      _subscript!.layout(const BoxConstraints(), parentUsesSize: true);
      subMetrics = _subscript!.metrics;
    }

    if (_superscript != null) {
      _superscript!.updateContextForLayout(scriptContext);
      _superscript!.layout(const BoxConstraints(), parentUsesSize: true);
      supMetrics = _superscript!.metrics;
    }

    // Get constants
    final subscriptShiftDown = constants.subscriptShiftDown * fontSize;
    final subscriptTopMax = constants.subscriptTopMax * fontSize;
    final subscriptBaselineDropMin = constants.subscriptBaselineDropMin * fontSize;

    final superscriptShiftUp = context.mathStyle == MathStyle.compact
        ? constants.superscriptShiftUpCramped * fontSize
        : constants.superscriptShiftUp * fontSize;
    final superscriptBottomMin = constants.superscriptBottomMin * fontSize;
    final superscriptBaselineDropMax = constants.superscriptBaselineDropMax * fontSize;

    final subSuperscriptGapMin = constants.subSuperscriptGapMin * fontSize;
    final spaceAfterScript = constants.spaceAfterScript * fontSize;

    // Calculate subscript shift
    if (_subscript != null) {
      _subShift = math.max(
        subscriptShiftDown,
        math.max(
          subMetrics.inkAscent - subscriptTopMax,
          subscriptBaselineDropMin + baseMetrics.inkDescent,
        ),
      );
    }

    // Calculate superscript shift
    if (_superscript != null) {
      _superShift = math.max(
        superscriptShiftUp,
        math.max(
          supMetrics.inkDescent + superscriptBottomMin,
          baseMetrics.inkAscent - superscriptBaselineDropMax,
        ),
      );
    }

    // If both scripts present, ensure minimum gap
    if (_subscript != null && _superscript != null) {
      final currentGap =
          _superShift - supMetrics.inkDescent + _subShift - subMetrics.inkAscent;

      if (currentGap < subSuperscriptGapMin) {
        final adjustment = subSuperscriptGapMin - currentGap;
        _superShift += adjustment;
      }

      // Also check superscript bottom max with subscript
      final superscriptBottomMaxWithSubscript =
          constants.superscriptBottomMaxWithSubscript * fontSize;
      final supBottom = _superShift - supMetrics.inkDescent;
      if (supBottom < superscriptBottomMaxWithSubscript) {
        final adjustment = superscriptBottomMaxWithSubscript - supBottom;
        _superShift += adjustment;
        // May need to push subscript down too
        final newGap =
            _superShift - supMetrics.inkDescent + _subShift - subMetrics.inkAscent;
        if (newGap < subSuperscriptGapMin) {
          _subShift += subSuperscriptGapMin - newGap;
        }
      }
    }

    // Calculate dimensions
    final italicCorrection = baseMetrics.italicCorrection;

    // Script X positions
    final subX = baseMetrics.width + spaceAfterScript;
    final supX = baseMetrics.width + italicCorrection + spaceAfterScript;

    // Calculate width
    double scriptsWidth = 0;
    if (_subscript != null && _superscript != null) {
      scriptsWidth = math.max(
        subMetrics.width,
        supMetrics.width + italicCorrection,
      );
    } else if (_subscript != null) {
      scriptsWidth = subMetrics.width;
    } else if (_superscript != null) {
      scriptsWidth = supMetrics.width + italicCorrection;
    }

    final totalWidth = baseMetrics.width + spaceAfterScript + scriptsWidth;

    // Calculate ascent and descent
    double ascent = baseMetrics.lineAscent;
    double descent = baseMetrics.lineDescent;

    if (_superscript != null) {
      ascent = math.max(ascent, _superShift + supMetrics.lineAscent);
    }

    if (_subscript != null) {
      descent = math.max(descent, _subShift + subMetrics.lineDescent);
    }

    // Position children
    if (_base != null) {
      final parentData = _base!.parentData as MathParentData;
      parentData.offset = Offset(0, ascent - baseMetrics.lineAscent);
    }

    if (_subscript != null) {
      final parentData = _subscript!.parentData as MathParentData;
      // Subscript baseline is shifted down by _subShift
      parentData.offset = Offset(
        subX,
        ascent + _subShift - subMetrics.lineAscent,
      );
    }

    if (_superscript != null) {
      final parentData = _superscript!.parentData as MathParentData;
      // Superscript baseline is shifted up by _superShift
      parentData.offset = Offset(
        supX,
        ascent - _superShift - supMetrics.lineAscent,
      );
    }

    return MathMetrics(
      width: totalWidth,
      lineAscent: ascent,
      lineDescent: descent,
      inkAscent: ascent,
      inkDescent: descent,
      italicCorrection: 0, // Scripts don't contribute italic correction
    );
  }

  @override
  void paint(PaintingContext paintContext, Offset offset) {
    if (_base != null) {
      final parentData = _base!.parentData as MathParentData;
      paintContext.paintChild(_base!, offset + parentData.offset);
    }

    if (_subscript != null) {
      final parentData = _subscript!.parentData as MathParentData;
      paintContext.paintChild(_subscript!, offset + parentData.offset);
    }

    if (_superscript != null) {
      final parentData = _superscript!.parentData as MathParentData;
      paintContext.paintChild(_superscript!, offset + parentData.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_superscript, _subscript, _base]) {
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
