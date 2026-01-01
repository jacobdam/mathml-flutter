import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';

/// Parent data for math render objects.
///
/// Contains positioning information and metrics computed during layout.
class MathParentData extends ContainerBoxParentData<RenderBox> {
  /// Computed metrics for this child.
  MathMetrics? metrics;

  /// X offset from parent's origin (set during layout).
  double xOffset = 0;

  /// Y offset from parent's origin (set during layout).
  /// Positive Y is down, baseline is at y=0.
  double yOffset = 0;
}

/// Base class for all mathematical render objects.
///
/// Provides common functionality for mathematical layout including:
/// - Math metrics computation (ascent, descent, italic correction)
/// - Baseline handling
/// - Layout context propagation
abstract class RenderMathBox extends RenderBox {
  /// The layout context for this render object.
  MathLayoutContext? _context;

  MathLayoutContext? get context => _context;

  set context(MathLayoutContext? value) {
    if (_context != value) {
      _context = value;
      markNeedsLayout();
    }
  }

  /// Sets the context without marking needs layout.
  ///
  /// Use this only during performLayout of a parent render object,
  /// when the child will be laid out immediately after.
  void updateContextForLayout(MathLayoutContext? value) {
    _context = value;
  }

  /// Computed math metrics after layout.
  MathMetrics _metrics = MathMetrics.zero;

  MathMetrics get metrics => _metrics;

  /// Set metrics during layout.
  @protected
  set metrics(MathMetrics value) {
    _metrics = value;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! MathParentData) {
      child.parentData = MathParentData();
    }
  }

  /// Performs layout and computes math metrics.
  ///
  /// Subclasses should override [performMathLayout] instead of this method.
  @override
  void performLayout() {
    if (_context == null) {
      size = Size.zero;
      _metrics = MathMetrics.zero;
      return;
    }

    _metrics = performMathLayout(_context!);
    size = Size(_metrics.width, _metrics.height);
  }

  /// Performs mathematical layout and returns the computed metrics.
  ///
  /// Subclasses must implement this to compute their own metrics and
  /// lay out their children.
  @protected
  MathMetrics performMathLayout(MathLayoutContext context);

  @override
  double computeMinIntrinsicWidth(double height) {
    return metrics.width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return metrics.width;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return metrics.height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return metrics.height;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    // The baseline is at lineAscent from the top of the box
    return metrics.lineAscent;
  }

  /// Lays out a child with the given context and returns its metrics.
  @protected
  MathMetrics layoutChild(RenderMathBox child, MathLayoutContext childContext) {
    child.updateContextForLayout(childContext);
    child.layout(const BoxConstraints(), parentUsesSize: true);
    return child.metrics;
  }

  /// Positions a child at the given offset.
  ///
  /// The offset is relative to this box's origin, where:
  /// - x increases to the right
  /// - y=0 is at the alphabetic baseline
  /// - y increases downward
  @protected
  void positionChild(RenderBox child, double x, double y) {
    final parentData = child.parentData as MathParentData;
    parentData.xOffset = x;
    parentData.yOffset = y;
    // Convert from baseline-relative to top-relative coordinates
    parentData.offset = Offset(x, metrics.lineAscent + y);
  }
}

/// A render object that contains a single child.
abstract class RenderMathSingleChild extends RenderMathBox
    with RenderObjectWithChildMixin<RenderBox> {
  /// Gets the child as a MathRenderBox, or null if not set or not a math box.
  RenderMathBox? get mathChild => child is RenderMathBox ? child as RenderMathBox : null;
}

/// A render object that contains multiple children.
abstract class RenderMathMultiChild extends RenderMathBox
    with
        ContainerRenderObjectMixin<RenderBox, MathParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, MathParentData> {
  /// Gets all children as an iterable.
  Iterable<RenderBox> get mathChildren sync* {
    RenderBox? child = firstChild;
    while (child != null) {
      yield child;
      final parentData = child.parentData as MathParentData;
      child = parentData.nextSibling;
    }
  }

  /// Gets children that are MathRenderBox instances.
  Iterable<RenderMathBox> get mathBoxChildren sync* {
    for (final child in mathChildren) {
      if (child is RenderMathBox) {
        yield child;
      }
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    RenderBox? child = firstChild;
    while (child != null) {
      final parentData = child.parentData as MathParentData;
      context.paintChild(child, offset + parentData.offset);
      child = parentData.nextSibling;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}

/// A leaf render object with no children.
abstract class RenderMathLeaf extends RenderMathBox {
  // No child-related functionality needed
}
