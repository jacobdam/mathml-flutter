#!/usr/bin/env python3
"""
Extract glyph paths from STIX Two Math font for Flutter MathML rendering.

This script extracts:
1. Glyph paths (SVG format) for large operators and stretchy characters
2. Glyph variants from MathVariants table
3. Glyph assembly data for constructing very large glyphs

Requirements:
    pip install fonttools

Usage:
    python extract_glyph_paths.py ../assets/fonts/STIXTwoMath-Regular.otf

Output:
    Generates Dart code for lib/src/font/stix2_glyph_constructions.dart
"""

import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen


# Characters to extract - large operators and stretchy delimiters
STRETCHY_CHARS = {
    # Large operators
    0x2211: 'summation',        # N-ARY SUMMATION
    0x220F: 'product',          # N-ARY PRODUCT
    0x222B: 'integral',         # INTEGRAL
    0x222C: 'double_integral',  # DOUBLE INTEGRAL
    0x222D: 'triple_integral',  # TRIPLE INTEGRAL
    0x2210: 'coproduct',        # N-ARY COPRODUCT
    0x22C0: 'bigwedge',         # N-ARY LOGICAL AND
    0x22C1: 'bigvee',           # N-ARY LOGICAL OR
    0x22C2: 'bigcap',           # N-ARY INTERSECTION
    0x22C3: 'bigcup',           # N-ARY UNION

    # Delimiters - vertical stretching
    0x0028: 'left_paren',       # LEFT PARENTHESIS
    0x0029: 'right_paren',      # RIGHT PARENTHESIS
    0x005B: 'left_bracket',     # LEFT SQUARE BRACKET
    0x005D: 'right_bracket',    # RIGHT SQUARE BRACKET
    0x007B: 'left_brace',       # LEFT CURLY BRACKET
    0x007D: 'right_brace',      # RIGHT CURLY BRACKET
    0x007C: 'vertical_bar',     # VERTICAL LINE
    0x2308: 'left_ceiling',     # LEFT CEILING
    0x2309: 'right_ceiling',    # RIGHT CEILING
    0x230A: 'left_floor',       # LEFT FLOOR
    0x230B: 'right_floor',      # RIGHT FLOOR
    0x27E8: 'left_angle',       # MATHEMATICAL LEFT ANGLE BRACKET
    0x27E9: 'right_angle',      # MATHEMATICAL RIGHT ANGLE BRACKET
}


def extract_path(font, glyph_name):
    """Extract SVG path string for a glyph."""
    glyph_set = font.getGlyphSet()
    if glyph_name not in glyph_set:
        return None

    pen = SVGPathPen(glyph_set)
    glyph_set[glyph_name].draw(pen)
    return pen.getCommands()


def get_glyph_bounds(font, glyph_name):
    """Get glyph bounding box."""
    glyph_set = font.getGlyphSet()
    if glyph_name not in glyph_set:
        return None

    from fontTools.pens.boundsPen import BoundsPen
    pen = BoundsPen(glyph_set)
    glyph_set[glyph_name].draw(pen)
    bounds = pen.bounds
    if bounds is None:
        return (0, 0, 0, 0)
    return bounds  # (xMin, yMin, xMax, yMax)


def get_glyph_width(font, glyph_name):
    """Get glyph advance width."""
    glyph_set = font.getGlyphSet()
    if glyph_name not in glyph_set:
        return 0
    return glyph_set[glyph_name].width


def get_italic_correction(font, glyph_name):
    """Get italic correction from MATH table if available."""
    if 'MATH' not in font:
        return 0

    math = font['MATH'].table
    if not hasattr(math, 'MathGlyphInfo') or math.MathGlyphInfo is None:
        return 0

    glyph_info = math.MathGlyphInfo
    if not hasattr(glyph_info, 'ItalicsCorrectionInfo') or glyph_info.ItalicsCorrectionInfo is None:
        return 0

    ic_info = glyph_info.ItalicsCorrectionInfo
    if not hasattr(ic_info, 'Coverage') or ic_info.Coverage is None:
        return 0

    coverage = ic_info.Coverage.glyphs
    if glyph_name in coverage:
        idx = coverage.index(glyph_name)
        return ic_info.ItalicsCorrection[idx].Value

    return 0


def extract_glyph_construction(font, codepoint):
    """Extract MathGlyphConstruction data for a character."""
    if 'MATH' not in font:
        print(f"  Warning: No MATH table in font", file=sys.stderr)
        return None

    math = font['MATH'].table
    cmap = font.getBestCmap()

    if codepoint not in cmap:
        print(f"  Warning: Codepoint U+{codepoint:04X} not in cmap", file=sys.stderr)
        return None

    glyph_name = cmap[codepoint]

    # Check for vertical glyph construction
    if not hasattr(math, 'MathVariants') or math.MathVariants is None:
        print(f"  Warning: No MathVariants table", file=sys.stderr)
        return None

    variants = math.MathVariants

    # Get minConnectorOverlap
    min_connector_overlap = variants.MinConnectorOverlap if hasattr(variants, 'MinConnectorOverlap') else 50

    # Check vertical glyph coverage
    vert_coverage = None
    if hasattr(variants, 'VertGlyphCoverage') and variants.VertGlyphCoverage:
        vert_coverage = variants.VertGlyphCoverage.glyphs

    if vert_coverage is None or glyph_name not in vert_coverage:
        # No vertical construction for this glyph - just return base glyph
        path = extract_path(font, glyph_name)
        bounds = get_glyph_bounds(font, glyph_name)
        width = get_glyph_width(font, glyph_name)
        ic = get_italic_correction(font, glyph_name)

        if path is None:
            return None

        return {
            'base_glyph': glyph_name,
            'variants': [{
                'glyph_name': glyph_name,
                'path': path,
                'advance_measurement': bounds[3] - bounds[1] if bounds else 0,  # height
                'advance_width': width,
                'bounds': bounds,
                'italic_correction': ic,
            }],
            'assembly': None,
            'min_connector_overlap': min_connector_overlap,
        }

    # Get the construction
    idx = vert_coverage.index(glyph_name)
    construction = variants.VertGlyphConstruction[idx]

    result = {
        'base_glyph': glyph_name,
        'variants': [],
        'assembly': None,
        'min_connector_overlap': min_connector_overlap,
    }

    # Extract variant records
    if hasattr(construction, 'MathGlyphVariantRecord') and construction.MathGlyphVariantRecord:
        for variant in construction.MathGlyphVariantRecord:
            variant_glyph = variant.VariantGlyph
            path = extract_path(font, variant_glyph)
            bounds = get_glyph_bounds(font, variant_glyph)
            width = get_glyph_width(font, variant_glyph)
            ic = get_italic_correction(font, variant_glyph)

            if path:
                result['variants'].append({
                    'glyph_name': variant_glyph,
                    'path': path,
                    'advance_measurement': variant.AdvanceMeasurement,
                    'advance_width': width,
                    'bounds': bounds,
                    'italic_correction': ic,
                })

    # Extract assembly if present
    if hasattr(construction, 'GlyphAssembly') and construction.GlyphAssembly:
        assembly = construction.GlyphAssembly
        parts = []

        for part in assembly.PartRecords:
            part_glyph = part.glyph
            path = extract_path(font, part_glyph)
            bounds = get_glyph_bounds(font, part_glyph)
            width = get_glyph_width(font, part_glyph)

            if path:
                parts.append({
                    'glyph_name': part_glyph,
                    'path': path,
                    'start_connector': part.StartConnectorLength,
                    'end_connector': part.EndConnectorLength,
                    'full_advance': part.FullAdvance,
                    'is_extender': bool(part.PartFlags & 0x0001),
                    'bounds': bounds,
                    'advance_width': width,
                })

        if parts:
            result['assembly'] = {
                'parts': parts,
                'italic_correction': assembly.ItalicsCorrection.Value if hasattr(assembly, 'ItalicsCorrection') else 0,
            }

    return result


def escape_path(path):
    """Escape path string for Dart."""
    if path is None:
        return ''
    return path.replace('\\', '\\\\').replace("'", "\\'")


def generate_dart_code(all_data):
    """Generate Dart code from extracted data."""

    lines = [
        "/// Pre-extracted glyph path data from STIX Two Math font.",
        "///",
        "/// Generated by tools/extract_glyph_paths.py",
        "/// Do not edit manually.",
        "library;",
        "",
        "import 'dart:ui';",
        "",
        "/// Glyph variant data.",
        "class GlyphVariant {",
        "  final String pathData;",
        "  final double advanceMeasurement;  // Height for vertical variants",
        "  final double advanceWidth;",
        "  final double xMin;",
        "  final double yMin;",
        "  final double xMax;",
        "  final double yMax;",
        "  final double italicCorrection;",
        "",
        "  const GlyphVariant({",
        "    required this.pathData,",
        "    required this.advanceMeasurement,",
        "    required this.advanceWidth,",
        "    required this.xMin,",
        "    required this.yMin,",
        "    required this.xMax,",
        "    required this.yMax,",
        "    this.italicCorrection = 0,",
        "  });",
        "",
        "  double get width => xMax - xMin;",
        "  double get height => yMax - yMin;",
        "}",
        "",
        "/// Glyph assembly part.",
        "class GlyphPart {",
        "  final String pathData;",
        "  final double startConnectorLength;",
        "  final double endConnectorLength;",
        "  final double fullAdvance;",
        "  final bool isExtender;",
        "  final double advanceWidth;",
        "  final double xMin;",
        "  final double yMin;",
        "  final double xMax;",
        "  final double yMax;",
        "",
        "  const GlyphPart({",
        "    required this.pathData,",
        "    required this.startConnectorLength,",
        "    required this.endConnectorLength,",
        "    required this.fullAdvance,",
        "    required this.isExtender,",
        "    required this.advanceWidth,",
        "    required this.xMin,",
        "    required this.yMin,",
        "    required this.xMax,",
        "    required this.yMax,",
        "  });",
        "}",
        "",
        "/// Glyph assembly for constructing stretched glyphs.",
        "class GlyphAssembly {",
        "  final List<GlyphPart> parts;",
        "  final double italicCorrection;",
        "",
        "  const GlyphAssembly({",
        "    required this.parts,",
        "    this.italicCorrection = 0,",
        "  });",
        "}",
        "",
        "/// Glyph construction data (variants + optional assembly).",
        "class GlyphConstruction {",
        "  final List<GlyphVariant> variants;",
        "  final GlyphAssembly? assembly;",
        "  final double minConnectorOverlap;",
        "",
        "  const GlyphConstruction({",
        "    required this.variants,",
        "    this.assembly,",
        "    this.minConnectorOverlap = 50,",
        "  });",
        "}",
        "",
        "/// Static glyph construction data extracted from STIX Two Math.",
        "class Stix2GlyphConstructions {",
        "  Stix2GlyphConstructions._();",
        "",
        "  /// Get glyph construction for a codepoint.",
        "  static GlyphConstruction? getConstruction(int codePoint) {",
        "    return _constructions[codePoint];",
        "  }",
        "",
        "  /// Check if construction data is available for a codepoint.",
        "  static bool hasConstruction(int codePoint) {",
        "    return _constructions.containsKey(codePoint);",
        "  }",
        "",
        "  static const Map<int, GlyphConstruction> _constructions = {",
    ]

    for codepoint, data in sorted(all_data.items()):
        if data is None:
            continue

        char_name = STRETCHY_CHARS.get(codepoint, f'U+{codepoint:04X}')
        char = chr(codepoint)
        lines.append(f"    // {char_name} ({char})")
        lines.append(f"    0x{codepoint:04X}: GlyphConstruction(")

        # Variants
        lines.append("      variants: [")
        for variant in data['variants']:
            bounds = variant['bounds'] or (0, 0, 0, 0)
            lines.append("        GlyphVariant(")
            lines.append(f"          pathData: '{escape_path(variant['path'])}',")
            lines.append(f"          advanceMeasurement: {variant['advance_measurement']},")
            lines.append(f"          advanceWidth: {variant['advance_width']},")
            lines.append(f"          xMin: {bounds[0]},")
            lines.append(f"          yMin: {bounds[1]},")
            lines.append(f"          xMax: {bounds[2]},")
            lines.append(f"          yMax: {bounds[3]},")
            if variant['italic_correction'] != 0:
                lines.append(f"          italicCorrection: {variant['italic_correction']},")
            lines.append("        ),")
        lines.append("      ],")

        # Assembly
        if data['assembly']:
            assembly = data['assembly']
            lines.append("      assembly: GlyphAssembly(")
            lines.append("        parts: [")
            for part in assembly['parts']:
                bounds = part['bounds'] or (0, 0, 0, 0)
                lines.append("          GlyphPart(")
                lines.append(f"            pathData: '{escape_path(part['path'])}',")
                lines.append(f"            startConnectorLength: {part['start_connector']},")
                lines.append(f"            endConnectorLength: {part['end_connector']},")
                lines.append(f"            fullAdvance: {part['full_advance']},")
                lines.append(f"            isExtender: {str(part['is_extender']).lower()},")
                lines.append(f"            advanceWidth: {part['advance_width']},")
                lines.append(f"            xMin: {bounds[0]},")
                lines.append(f"            yMin: {bounds[1]},")
                lines.append(f"            xMax: {bounds[2]},")
                lines.append(f"            yMax: {bounds[3]},")
                lines.append("          ),")
            lines.append("        ],")
            if assembly['italic_correction'] != 0:
                lines.append(f"        italicCorrection: {assembly['italic_correction']},")
            lines.append("      ),")

        lines.append(f"      minConnectorOverlap: {data['min_connector_overlap']},")
        lines.append("    ),")
        lines.append("")

    lines.append("  };")
    lines.append("}")
    lines.append("")

    return '\n'.join(lines)


def extract_char_metrics(font):
    """Extract glyph metrics for common characters."""
    cmap = font.getBestCmap()
    metrics = {}

    # Characters to extract: a-z, A-Z, 0-9, common symbols
    chars_to_extract = []
    # Lowercase a-z
    chars_to_extract.extend(range(0x61, 0x7B))
    # Uppercase A-Z
    chars_to_extract.extend(range(0x41, 0x5B))
    # Digits 0-9
    chars_to_extract.extend(range(0x30, 0x3A))
    # Common math symbols: + - = < > ( ) [ ] { }
    chars_to_extract.extend([0x2B, 0x2D, 0x3D, 0x3C, 0x3E])
    # Greek lowercase α-ω (U+03B1 - U+03C9)
    chars_to_extract.extend(range(0x03B1, 0x03CA))
    # Greek uppercase Α-Ω (U+0391 - U+03A9)
    chars_to_extract.extend(range(0x0391, 0x03AA))
    # Math italic lowercase 𝑎-𝑧 (U+1D44E - U+1D467)
    chars_to_extract.extend(range(0x1D44E, 0x1D468))
    # Math italic uppercase 𝐴-𝑍 (U+1D434 - U+1D44D)
    chars_to_extract.extend(range(0x1D434, 0x1D44E))

    for codepoint in chars_to_extract:
        if codepoint not in cmap:
            continue
        glyph_name = cmap[codepoint]
        bounds = get_glyph_bounds(font, glyph_name)
        if bounds and bounds != (0, 0, 0, 0):
            metrics[codepoint] = {
                'yMin': bounds[1],
                'yMax': bounds[3],
            }

    return metrics


def generate_char_metrics_dart(metrics):
    """Generate Dart code for character metrics."""
    lines = [
        "",
        "/// Character glyph metrics (yMin, yMax in design units).",
        "/// Used for accurate text measurement.",
        "class Stix2CharMetrics {",
        "  Stix2CharMetrics._();",
        "",
        "  /// Get glyph bounds for a codepoint.",
        "  /// Returns (yMin, yMax) in design units, or null if not available.",
        "  static (double, double)? getBounds(int codePoint) {",
        "    return _metrics[codePoint];",
        "  }",
        "",
        "  static const Map<int, (double, double)> _metrics = {",
    ]

    for codepoint, data in sorted(metrics.items()):
        char = chr(codepoint) if codepoint < 0x10000 else f"U+{codepoint:04X}"
        lines.append(f"    0x{codepoint:04X}: ({data['yMin']}, {data['yMax']}),  // {char}")

    lines.append("  };")
    lines.append("}")

    return '\n'.join(lines)


def main():
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <font.otf>", file=sys.stderr)
        sys.exit(1)

    font_path = sys.argv[1]
    print(f"Loading font: {font_path}", file=sys.stderr)

    font = TTFont(font_path)

    # Extract data for all target characters
    all_data = {}
    for codepoint, name in STRETCHY_CHARS.items():
        print(f"Extracting U+{codepoint:04X} ({name})...", file=sys.stderr)
        data = extract_glyph_construction(font, codepoint)
        if data:
            num_variants = len(data['variants'])
            has_assembly = data['assembly'] is not None
            print(f"  Found {num_variants} variants, assembly: {has_assembly}", file=sys.stderr)
            all_data[codepoint] = data
        else:
            print(f"  No data found", file=sys.stderr)

    # Extract character metrics
    print("Extracting character metrics...", file=sys.stderr)
    char_metrics = extract_char_metrics(font)
    print(f"  Found metrics for {len(char_metrics)} characters", file=sys.stderr)

    # Generate Dart code
    dart_code = generate_dart_code(all_data)
    dart_code += generate_char_metrics_dart(char_metrics)
    print(dart_code)


if __name__ == '__main__':
    main()
