import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../layout/math_layout_context.dart';
import '../layout/math_metrics.dart';
import 'math_render_object.dart';

/// Renders table layout for <mtable>.
///
/// Handles:
/// - Grid layout with rows and columns
/// - Column width calculation (max of all cells in column)
/// - Row height calculation (max ascent + descent of cells in row)
/// - Baseline alignment within rows
class RenderMathTable extends RenderMathMultiChild {
  /// Horizontal spacing between columns in em units.
  double _columnSpacing;

  /// Vertical spacing between rows in em units.
  double _rowSpacing;

  RenderMathTable({
    double columnSpacing = 0.4,
    double rowSpacing = 0.2,
  })  : _columnSpacing = columnSpacing,
        _rowSpacing = rowSpacing;

  double get columnSpacing => _columnSpacing;

  set columnSpacing(double value) {
    if (_columnSpacing != value) {
      _columnSpacing = value;
      markNeedsLayout();
    }
  }

  double get rowSpacing => _rowSpacing;

  set rowSpacing(double value) {
    if (_rowSpacing != value) {
      _rowSpacing = value;
      markNeedsLayout();
    }
  }

  /// Gets the rows as a list.
  List<RenderMathTableRow> get rows {
    final result = <RenderMathTableRow>[];
    for (final child in mathChildren) {
      if (child is RenderMathTableRow) {
        result.add(child);
      }
    }
    return result;
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final rowList = rows;
    if (rowList.isEmpty) {
      return MathMetrics.zero;
    }

    // Calculate spacing in pixels
    final colSpacingPx = _columnSpacing * context.fontSize;
    final rowSpacingPx = _rowSpacing * context.fontSize;

    // Step 1: Determine grid dimensions
    final numRows = rowList.length;
    var numCols = 0;
    for (final row in rowList) {
      numCols = math.max(numCols, row.cellCount);
    }

    if (numCols == 0) {
      return MathMetrics.zero;
    }

    // Step 2: Layout all cells and collect metrics
    // Cell metrics: [row][col]
    final cellMetrics = List<List<MathMetrics?>>.generate(
      numRows,
      (r) => List<MathMetrics?>.filled(numCols, null),
    );

    for (var r = 0; r < numRows; r++) {
      final row = rowList[r];
      final cells = row.cellsList;
      for (var c = 0; c < cells.length; c++) {
        final cell = cells[c];
        cell.updateContextForLayout(context);
        cell.layout(const BoxConstraints(), parentUsesSize: true);
        cellMetrics[r][c] = cell.metrics;
      }
    }

    // Step 3: Calculate column widths (max width of cells in each column)
    final columnWidths = List<double>.filled(numCols, 0);
    for (var c = 0; c < numCols; c++) {
      for (var r = 0; r < numRows; r++) {
        final metrics = cellMetrics[r][c];
        if (metrics != null) {
          columnWidths[c] = math.max(columnWidths[c], metrics.width);
        }
      }
    }

    // Step 4: Calculate row heights (max ascent and descent in each row)
    final rowAscents = List<double>.filled(numRows, 0);
    final rowDescents = List<double>.filled(numRows, 0);
    for (var r = 0; r < numRows; r++) {
      for (var c = 0; c < numCols; c++) {
        final metrics = cellMetrics[r][c];
        if (metrics != null) {
          rowAscents[r] = math.max(rowAscents[r], metrics.lineAscent);
          rowDescents[r] = math.max(rowDescents[r], metrics.lineDescent);
        }
      }
    }

    // Step 5: Calculate total dimensions
    double totalWidth = 0;
    for (var c = 0; c < numCols; c++) {
      totalWidth += columnWidths[c];
      if (c < numCols - 1) {
        totalWidth += colSpacingPx;
      }
    }

    double totalHeight = 0;
    for (var r = 0; r < numRows; r++) {
      totalHeight += rowAscents[r] + rowDescents[r];
      if (r < numRows - 1) {
        totalHeight += rowSpacingPx;
      }
    }

    // Step 6: Calculate column X positions
    final columnX = List<double>.filled(numCols, 0);
    double x = 0;
    for (var c = 0; c < numCols; c++) {
      columnX[c] = x;
      x += columnWidths[c];
      if (c < numCols - 1) {
        x += colSpacingPx;
      }
    }

    // Step 7: Calculate row Y positions (top of each row)
    final rowTops = List<double>.filled(numRows, 0);
    double y = 0;
    for (var r = 0; r < numRows; r++) {
      rowTops[r] = y;
      y += rowAscents[r] + rowDescents[r];
      if (r < numRows - 1) {
        y += rowSpacingPx;
      }
    }

    // Step 8: Position cells within rows and rows within table
    for (var r = 0; r < numRows; r++) {
      final row = rowList[r];
      final rowTop = rowTops[r];
      final rowAscent = rowAscents[r];
      final rowHeight = rowAscents[r] + rowDescents[r];

      // Tell the row how to position its cells and what size to be
      row.setLayoutInfo(
        columnX: columnX,
        columnWidths: columnWidths,
        rowAscent: rowAscent,
        cellMetrics: cellMetrics[r],
        rowWidth: totalWidth,
        rowHeight: rowHeight,
      );

      // Now layout the row (it will use the info we just set)
      row.updateContextForLayout(context);
      row.layout(const BoxConstraints(), parentUsesSize: true);

      // Position the row
      final rowParentData = row.parentData as MathParentData;
      rowParentData.offset = Offset(0, rowTop);
    }

    // Calculate table baseline: center vertically on math axis
    final tableAscent = totalHeight / 2 + context.font.getAxisHeight(context.fontSize);
    final tableDescent = totalHeight - tableAscent;

    return MathMetrics(
      width: totalWidth,
      lineAscent: tableAscent,
      lineDescent: tableDescent,
      inkAscent: tableAscent,
      inkDescent: tableDescent,
    );
  }
}

/// Renders a table row for <mtr>.
///
/// Contains table cells as children.
class RenderMathTableRow extends RenderMathMultiChild {
  RenderMathTableRow();

  // Layout info set by parent table
  List<double>? _columnX;
  List<double>? _columnWidths;
  double? _rowAscent;
  List<MathMetrics?>? _cellMetrics;
  double? _rowWidth;
  double? _rowHeight;

  /// Gets the number of cells.
  int get cellCount {
    var count = 0;
    for (final child in mathChildren) {
      if (child is RenderMathTableCell) {
        count++;
      }
    }
    return count;
  }

  /// Gets the cells as a list.
  List<RenderMathTableCell> get cellsList {
    final result = <RenderMathTableCell>[];
    for (final child in mathChildren) {
      if (child is RenderMathTableCell) {
        result.add(child);
      }
    }
    return result;
  }

  /// Sets layout info from parent table.
  /// Called before layout() so performMathLayout can use this info.
  void setLayoutInfo({
    required List<double> columnX,
    required List<double> columnWidths,
    required double rowAscent,
    required List<MathMetrics?> cellMetrics,
    required double rowWidth,
    required double rowHeight,
  }) {
    _columnX = columnX;
    _columnWidths = columnWidths;
    _rowAscent = rowAscent;
    _cellMetrics = cellMetrics;
    _rowWidth = rowWidth;
    _rowHeight = rowHeight;
  }

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    // If layout info was set by parent table, use it
    if (_columnX != null && _rowWidth != null && _rowHeight != null) {
      final cells = cellsList;

      // Position cells based on table-computed layout
      for (var c = 0; c < cells.length && c < _columnX!.length; c++) {
        final cell = cells[c];
        final metrics = _cellMetrics?[c];
        if (metrics != null) {
          // Center cell horizontally in column
          final cellX = _columnX![c] + (_columnWidths![c] - metrics.width) / 2;
          // Align cell baseline to row baseline
          final cellY = _rowAscent! - metrics.lineAscent;

          final parentData = cell.parentData as MathParentData;
          parentData.offset = Offset(cellX, cellY);
        }
      }

      // Return metrics based on table-computed size
      return MathMetrics(
        width: _rowWidth!,
        lineAscent: _rowAscent!,
        lineDescent: _rowHeight! - _rowAscent!,
        inkAscent: _rowAscent!,
        inkDescent: _rowHeight! - _rowAscent!,
      );
    }

    // Fallback: calculate from cells (shouldn't normally be reached)
    final cells = cellsList;
    double maxWidth = 0;
    double maxAscent = 0;
    double maxDescent = 0;

    for (final cell in cells) {
      maxWidth = math.max(maxWidth, cell.metrics.width);
      maxAscent = math.max(maxAscent, cell.metrics.lineAscent);
      maxDescent = math.max(maxDescent, cell.metrics.lineDescent);
    }

    return MathMetrics(
      width: maxWidth,
      lineAscent: maxAscent,
      lineDescent: maxDescent,
      inkAscent: maxAscent,
      inkDescent: maxDescent,
    );
  }
}

/// Renders a table cell for <mtd>.
///
/// Wraps cell content and behaves like an mrow.
class RenderMathTableCell extends RenderMathMultiChild {
  RenderMathTableCell();

  @override
  MathMetrics performMathLayout(MathLayoutContext context) {
    final children = mathChildren.toList();

    if (children.isEmpty) {
      // Empty cell still needs some minimum size
      final emSize = context.fontSize;
      return MathMetrics.simple(
        width: emSize * 0.5,
        ascent: emSize * 0.5,
        descent: emSize * 0.2,
      );
    }

    // Layout children horizontally like mrow
    double x = 0;
    double maxAscent = 0;
    double maxDescent = 0;

    for (final child in children) {
      MathMetrics childMetrics;
      if (child is RenderMathBox) {
        child.updateContextForLayout(context);
        child.layout(const BoxConstraints(), parentUsesSize: true);
        childMetrics = child.metrics;
      } else {
        child.layout(const BoxConstraints(), parentUsesSize: true);
        childMetrics = MathMetrics.simple(
          width: child.size.width,
          ascent: child.size.height * 0.8,
          descent: child.size.height * 0.2,
        );
      }

      final parentData = child.parentData as MathParentData;
      parentData.xOffset = x;
      parentData.metrics = childMetrics;

      x += childMetrics.width;
      maxAscent = math.max(maxAscent, childMetrics.lineAscent);
      maxDescent = math.max(maxDescent, childMetrics.lineDescent);
    }

    // Position children with baseline alignment
    for (final child in children) {
      final parentData = child.parentData as MathParentData;
      parentData.offset = Offset(parentData.xOffset, maxAscent - parentData.metrics!.lineAscent);
    }

    return MathMetrics(
      width: x,
      lineAscent: maxAscent,
      lineDescent: maxDescent,
      inkAscent: maxAscent,
      inkDescent: maxDescent,
    );
  }
}
