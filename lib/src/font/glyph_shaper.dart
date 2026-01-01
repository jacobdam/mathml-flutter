/// Glyph shaping algorithm per MathML Core spec.
///
/// Implements the "shape a stretchy glyph" algorithm from:
/// https://w3c.github.io/mathml-core/
///
/// For large operators, the spec says:
/// "a non-stretchy largeop glyph is treated as stretchy with target
/// dimension displayOperatorMinHeight"
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:path_parsing/path_parsing.dart';

import 'stix2_glyph_constructions.dart';
import 'stix2_math_data.dart';

/// Result of shaping a stretchy glyph.
class ShapedGlyph {
  /// The Flutter path to render.
  final Path path;

  /// Width in pixels.
  final double width;

  /// Ascent (above baseline) in pixels.
  final double ascent;

  /// Descent (below baseline) in pixels.
  final double descent;

  /// Italic correction in pixels.
  final double italicCorrection;

  const ShapedGlyph({
    required this.path,
    required this.width,
    required this.ascent,
    required this.descent,
    this.italicCorrection = 0,
  });

  double get height => ascent + descent;
}

/// Shapes stretchy glyphs according to MathML Core spec.
class GlyphShaper {
  GlyphShaper._();

  /// Units per em in STIX Two Math font.
  static const double unitsPerEm = 1000;

  /// Shape a stretchy glyph to a target block (vertical) dimension.
  ///
  /// Implements the algorithm from MathML Core spec section 5.3.2:
  /// 1. Check if MathGlyphConstruction exists for glyph
  /// 2. If base glyph >= target, use it
  /// 3. Browse variants, find first with advanceMeasurement >= target
  /// 4. If no variant sufficient, use GlyphAssembly
  /// 5. Return shaped glyph with metrics
  ///
  /// [codePoint] - Unicode codepoint of the character
  /// [targetSize] - Target height in design units (e.g., 1800 for displayOperatorMinHeight)
  /// [fontSize] - Font size in pixels
  static ShapedGlyph? shapeToBlockSize(
    int codePoint,
    double targetSize,
    double fontSize,
  ) {
    final construction = Stix2GlyphConstructions.getConstruction(codePoint);
    if (construction == null) {
      return null;
    }

    final variants = construction.variants;
    if (variants.isEmpty) {
      return null;
    }

    // Step 1: Check if base glyph already meets target
    // Step 2-3: Browse variants, find first with advanceMeasurement >= target
    GlyphVariant? selectedVariant;
    for (final variant in variants) {
      if (variant.advanceMeasurement >= targetSize) {
        selectedVariant = variant;
        break;
      }
    }

    // If no variant found, use largest variant
    selectedVariant ??= variants.last;

    // Check if we need glyph assembly (target larger than all variants)
    if (targetSize > selectedVariant.advanceMeasurement &&
        construction.assembly != null) {
      // Step 4: Use GlyphAssembly
      return _assembleGlyph(
        construction.assembly!,
        targetSize,
        fontSize,
        construction.minConnectorOverlap,
      );
    }

    // Use the selected variant
    return _createFromVariant(selectedVariant, fontSize);
  }

  /// Shape a glyph for large operator in display style.
  ///
  /// Per MathML Core: largeop is treated as stretchy with target = displayOperatorMinHeight
  static ShapedGlyph? shapeForLargeOp(int codePoint, double fontSize) {
    return shapeToBlockSize(
      codePoint,
      Stix2MathData.displayOperatorMinHeight.toDouble(),
      fontSize,
    );
  }

  /// Create shaped glyph from a variant.
  static ShapedGlyph _createFromVariant(GlyphVariant variant, double fontSize) {
    final scale = fontSize / unitsPerEm;

    // Calculate metrics first
    // In font coordinates: yMin is bottom, yMax is top (Y-up coordinate system)
    // Ascent = height above baseline = yMax
    // Descent = depth below baseline = -yMin (positive value)
    final ascent = variant.yMax * scale;
    final descent = -variant.yMin * scale;
    final width = variant.advanceWidth * scale;

    // Parse and transform path
    // After Y-flip, we need to translate by yMax to position correctly
    final path = _parseSvgPathWithBounds(
      variant.pathData,
      scale,
      variant.yMax,
    );

    return ShapedGlyph(
      path: path,
      width: width,
      ascent: ascent,
      descent: descent,
      italicCorrection: variant.italicCorrection * scale,
    );
  }

  /// Assemble a glyph from parts per OpenType MATH spec.
  ///
  /// Algorithm:
  /// 1. Remove all extenders, maximize overlaps → minimum size
  /// 2. Reduce overlaps to minConnectorOverlap → intermediate size
  /// 3. If still < target, add extenders and repeat
  static ShapedGlyph _assembleGlyph(
    GlyphAssembly assembly,
    double targetSize,
    double fontSize,
    double minConnectorOverlap,
  ) {
    final scale = fontSize / unitsPerEm;
    final parts = assembly.parts;

    // Calculate how many extender repetitions we need
    final extenderCount = _calculateExtenderCount(
      parts,
      targetSize,
      minConnectorOverlap,
    );

    // Build the assembly with calculated overlaps
    final assemblyResult = _buildAssembly(
      parts,
      targetSize,
      minConnectorOverlap,
      extenderCount,
      scale,
    );

    return ShapedGlyph(
      path: assemblyResult.path,
      width: assemblyResult.width,
      ascent: assemblyResult.ascent,
      descent: assemblyResult.descent,
      italicCorrection: assembly.italicCorrection * scale,
    );
  }

  /// Calculate how many times extenders need to be repeated.
  static int _calculateExtenderCount(
    List<GlyphPart> parts,
    double targetSize,
    double minConnectorOverlap,
  ) {
    // Calculate minimum size (no extenders, max overlap)
    double minSize = 0;
    int numConnections = 0;

    for (int i = 0; i < parts.length; i++) {
      final part = parts[i];
      if (part.isExtender) continue; // Skip extenders initially

      minSize += part.fullAdvance;
      if (i > 0) numConnections++;
    }

    // Subtract maximum possible overlap
    double maxOverlap = 0;
    for (int i = 1; i < parts.length; i++) {
      if (parts[i].isExtender || parts[i - 1].isExtender) continue;
      maxOverlap += math.min(
        parts[i - 1].endConnectorLength,
        parts[i].startConnectorLength,
      );
    }
    minSize -= maxOverlap;

    if (minSize >= targetSize) {
      return 0; // No extenders needed
    }

    // Calculate size with minimum overlap (no extenders)
    double minOverlap = numConnections * minConnectorOverlap;
    double sizeWithMinOverlap = minSize + (maxOverlap - minOverlap);

    if (sizeWithMinOverlap >= targetSize) {
      return 0; // Can reach target by reducing overlap
    }

    // Need to add extenders
    // Calculate extender contribution
    final extenders = parts.where((p) => p.isExtender).toList();
    if (extenders.isEmpty) {
      return 0; // No extenders available
    }

    double extenderAdvance = 0;
    for (final e in extenders) {
      extenderAdvance += e.fullAdvance - minConnectorOverlap;
    }

    if (extenderAdvance <= 0) {
      return 1; // At least one repetition
    }

    double deficit = targetSize - sizeWithMinOverlap;
    return (deficit / extenderAdvance).ceil();
  }

  /// Build the assembled glyph path.
  ///
  /// Assembly algorithm:
  /// 1. Build combined path in font coordinates (Y-up)
  /// 2. Parts stack from bottom to top
  /// 3. Apply final transformation (scale, Y-flip, translate)
  static _AssemblyResult _buildAssembly(
    List<GlyphPart> parts,
    double targetSize,
    double minConnectorOverlap,
    int extenderCount,
    double scale,
  ) {
    // Build list of parts to render (with extender repetitions)
    final partsToRender = <GlyphPart>[];
    for (final part in parts) {
      if (part.isExtender) {
        for (int i = 0; i < extenderCount + 1; i++) {
          partsToRender.add(part);
        }
      } else {
        partsToRender.add(part);
      }
    }

    if (partsToRender.isEmpty) {
      return _AssemblyResult(
        path: Path(),
        width: 0,
        ascent: 0,
        descent: 0,
      );
    }

    // Calculate total size and overlaps
    double totalAdvance = 0;
    for (final part in partsToRender) {
      totalAdvance += part.fullAdvance;
    }

    // Calculate available overlap range
    double maxTotalOverlap = 0;
    for (int i = 1; i < partsToRender.length; i++) {
      maxTotalOverlap += math.min(
        partsToRender[i - 1].endConnectorLength,
        partsToRender[i].startConnectorLength,
      );
    }

    double minTotalOverlap = (partsToRender.length - 1) * minConnectorOverlap;

    // Calculate actual overlap to use
    double sizeWithMaxOverlap = totalAdvance - maxTotalOverlap;
    double sizeWithMinOverlap = totalAdvance - minTotalOverlap;

    double actualOverlapPerConnection;
    if (targetSize <= sizeWithMaxOverlap) {
      // Use max overlap
      actualOverlapPerConnection =
          maxTotalOverlap / math.max(1, partsToRender.length - 1);
    } else if (targetSize >= sizeWithMinOverlap) {
      // Use min overlap
      actualOverlapPerConnection = minConnectorOverlap;
    } else {
      // Interpolate
      double t = (targetSize - sizeWithMaxOverlap) /
          (sizeWithMinOverlap - sizeWithMaxOverlap);
      actualOverlapPerConnection = maxTotalOverlap / (partsToRender.length - 1);
      actualOverlapPerConnection = actualOverlapPerConnection +
          t * (minConnectorOverlap - actualOverlapPerConnection);
    }

    // Build the combined path in font coordinates (no transformation yet)
    // Parts are stacked from bottom (y=0) upward
    final combinedPath = Path();
    double yOffset = 0;
    double maxWidth = 0;

    for (int i = 0; i < partsToRender.length; i++) {
      final part = partsToRender[i];

      // Parse part path without transformation
      final partPath = _parseSvgPathRaw(part.pathData);

      // Position this part in the assembly (font coordinates: Y-up)
      final matrix = Float64List.fromList([
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, yOffset, 0, 1,
      ]);
      combinedPath.addPath(partPath, Offset.zero, matrix4: matrix);

      maxWidth = math.max(maxWidth, part.advanceWidth);

      // Calculate offset for next part
      if (i < partsToRender.length - 1) {
        yOffset += part.fullAdvance - actualOverlapPerConnection;
      } else {
        yOffset += part.fullAdvance;
      }
    }

    final totalHeight = yOffset;

    // Now apply final transformation: scale, flip Y, and translate
    // After Y-flip, the top of assembly (at y=totalHeight) becomes y=-totalHeight*scale
    // Translate by totalHeight*scale to bring top to y=0
    final finalMatrix = Float64List.fromList([
      scale, 0, 0, 0,
      0, -scale, 0, 0, // Flip Y
      0, 0, 1, 0,
      0, totalHeight * scale, 0, 1, // Translate to position correctly
    ]);
    final transformedPath = combinedPath.transform(finalMatrix);

    return _AssemblyResult(
      path: transformedPath,
      width: maxWidth * scale,
      ascent: totalHeight * scale,
      descent: 0,
    );
  }

  /// Parse SVG path data without any transformation.
  static Path _parseSvgPathRaw(String pathData) {
    final path = Path();
    writeSvgPathDataToPath(pathData, _PathProxy(path));
    return path;
  }

  /// Parse SVG path data with proper bounds handling for Y-flip.
  ///
  /// When flipping Y coordinates (font Y-up to Flutter Y-down), the glyph's
  /// top (yMax) becomes negative. We translate by yMax * scale to position
  /// the path correctly so that the baseline aligns properly.
  static Path _parseSvgPathWithBounds(
    String pathData,
    double scale,
    double yMax,
  ) {
    final path = Path();

    // Use path_parsing package to parse SVG path
    writeSvgPathDataToPath(pathData, _PathProxy(path));

    // Apply scale, flip Y coordinate, and translate to compensate for flip
    // After Y-flip around origin, a point at y becomes -y
    // To position correctly: translate by yMax * scale
    final matrix = Float64List.fromList([
      scale, 0, 0, 0,
      0, -scale, 0, 0, // Flip Y
      0, 0, 1, 0,
      0, yMax * scale, 0, 1, // Translate to compensate for flip
    ]);

    return path.transform(matrix);
  }
}

/// Helper class for path_parsing.
class _PathProxy implements PathProxy {
  final Path path;

  _PathProxy(this.path);

  @override
  void close() => path.close();

  @override
  void cubicTo(
      double x1, double y1, double x2, double y2, double x3, double y3) {
    path.cubicTo(x1, y1, x2, y2, x3, y3);
  }

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}

/// Result of building an assembly.
class _AssemblyResult {
  final Path path;
  final double width;
  final double ascent;
  final double descent;

  _AssemblyResult({
    required this.path,
    required this.width,
    required this.ascent,
    required this.descent,
  });
}
