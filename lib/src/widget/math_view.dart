import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../font/math_font.dart';
import '../font/stix2_math_font.dart';
import '../layout/math_layout_context.dart';
import '../parser/mathml_element.dart';
import '../parser/mathml_parser.dart';
import '../render/math_render_object.dart';
import '../render/render_math_row.dart';
import '../render/render_math_token.dart';
import '../render/render_math_operator.dart';
import '../render/render_math_space.dart';
import '../render/render_math_fraction.dart';
import '../render/render_math_scripts.dart';
import '../render/render_math_under_over.dart';
import '../render/render_math_radical.dart';
import '../render/render_math_table.dart';
import '../operators/operator_dictionary.dart';

/// Style configuration for math rendering.
class MathViewStyle {
  /// Base font size in logical pixels.
  final double fontSize;

  /// Text color.
  final Color color;

  /// Whether to use display style (block) layout.
  /// Display style uses larger operators and more spacing.
  final bool displayStyle;

  /// Custom math font (optional).
  /// If not provided, a fallback font will be used.
  final MathFont? font;

  const MathViewStyle({
    this.fontSize = 20,
    this.color = const Color(0xFF000000),
    this.displayStyle = false,
    this.font,
  });

  MathViewStyle copyWith({
    double? fontSize,
    Color? color,
    bool? displayStyle,
    MathFont? font,
  }) {
    return MathViewStyle(
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      displayStyle: displayStyle ?? this.displayStyle,
      font: font ?? this.font,
    );
  }
}

/// Widget for rendering MathML content.
///
/// ```dart
/// MathView(
///   mathml: '<math><mfrac><mn>1</mn><mn>2</mn></mfrac></math>',
///   style: MathViewStyle(fontSize: 24),
/// )
/// ```
class MathView extends StatefulWidget {
  /// The MathML string to render.
  final String mathml;

  /// Style configuration.
  final MathViewStyle style;

  /// Callback when parsing fails.
  final void Function(MathmlParseException error)? onError;

  const MathView({
    super.key,
    required this.mathml,
    this.style = const MathViewStyle(),
    this.onError,
  });

  @override
  State<MathView> createState() => _MathViewState();
}

class _MathViewState extends State<MathView> {
  MathMathElement? _element;
  MathmlParseException? _error;

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(MathView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mathml != widget.mathml) {
      _parse();
    }
  }

  void _parse() {
    try {
      _element = MathmlParser.parse(widget.mathml);
      _error = null;
    } on MathmlParseException catch (e) {
      _element = null;
      _error = e;
      widget.onError?.call(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Text(
        'Error: ${_error!.message}',
        style: TextStyle(color: const Color(0xFFFF0000), fontSize: widget.style.fontSize),
      );
    }

    if (_element == null) {
      return const SizedBox.shrink();
    }

    return _MathWidget(
      element: _element!,
      style: widget.style,
    );
  }
}

/// Internal widget that creates the render object tree.
class _MathWidget extends LeafRenderObjectWidget {
  final MathMathElement element;
  final MathViewStyle style;

  const _MathWidget({
    required this.element,
    required this.style,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    final font = style.font ?? Stix2MathFont();
    final mathStyle = style.displayStyle || element.isBlock
        ? MathStyle.normal
        : MathStyle.compact;

    final layoutContext = MathLayoutContext(
      mathStyle: mathStyle,
      scriptLevel: 0,
      fontSize: style.fontSize,
      color: style.color,
      font: font,
    );

    return _MathRootRenderObject(
      element: element,
      layoutContext: layoutContext,
    );
  }

  @override
  void updateRenderObject(BuildContext context, covariant _MathRootRenderObject renderObject) {
    final font = style.font ?? Stix2MathFont();
    final mathStyle = style.displayStyle || element.isBlock
        ? MathStyle.normal
        : MathStyle.compact;

    final layoutContext = MathLayoutContext(
      mathStyle: mathStyle,
      scriptLevel: 0,
      fontSize: style.fontSize,
      color: style.color,
      font: font,
    );

    renderObject
      ..element = element
      ..layoutContext = layoutContext;
  }
}

/// Root render object that builds the math render tree.
class _MathRootRenderObject extends RenderBox {
  MathMathElement _element;
  MathLayoutContext _layoutContext;
  RenderMathBox? _child;

  _MathRootRenderObject({
    required MathMathElement element,
    required MathLayoutContext layoutContext,
  })  : _element = element,
        _layoutContext = layoutContext {
    _buildRenderTree();
  }

  MathMathElement get element => _element;

  set element(MathMathElement value) {
    if (_element != value) {
      _element = value;
      _buildRenderTree();
      markNeedsLayout();
    }
  }

  MathLayoutContext get layoutContext => _layoutContext;

  set layoutContext(MathLayoutContext value) {
    if (_layoutContext != value) {
      _layoutContext = value;
      markNeedsLayout();
    }
  }

  void _buildRenderTree() {
    if (_child != null) {
      dropChild(_child!);
    }
    _child = _buildRenderObject(_element);
    if (_child != null) {
      adoptChild(_child!);
    }
  }

  RenderMathBox? _buildRenderObject(MathElement element) {
    switch (element.type) {
      case MathElementType.math:
        return _buildRow(element as MathMathElement);
      case MathElementType.mrow:
        return _buildRow(element as MathMrowElement);
      case MathElementType.mstyle:
        return _buildRow(element as MathMstyleElement);
      case MathElementType.merror:
        return _buildMerror(element as MathMerrorElement);
      case MathElementType.mphantom:
        return _buildMphantom(element as MathMphantomElement);
      case MathElementType.mi:
        return _buildMi(element as MathMiElement);
      case MathElementType.mn:
        return _buildMn(element as MathMnElement);
      case MathElementType.mo:
        return _buildMo(element as MathMoElement);
      case MathElementType.mtext:
        return _buildMtext(element as MathMtextElement);
      case MathElementType.ms:
        return _buildMs(element as MathMsElement);
      case MathElementType.mspace:
        return _buildMspace(element as MathMspaceElement);
      case MathElementType.mfrac:
        return _buildMfrac(element as MathMfracElement);
      case MathElementType.msub:
        return _buildMsub(element as MathMsubElement);
      case MathElementType.msup:
        return _buildMsup(element as MathMsupElement);
      case MathElementType.msubsup:
        return _buildMsubsup(element as MathMsubsupElement);
      case MathElementType.munder:
        return _buildMunder(element as MathMunderElement);
      case MathElementType.mover:
        return _buildMover(element as MathMoverElement);
      case MathElementType.munderover:
        return _buildMunderover(element as MathMunderoverElement);
      case MathElementType.msqrt:
        return _buildMsqrt(element as MathMsqrtElement);
      case MathElementType.mroot:
        return _buildMroot(element as MathMrootElement);
      case MathElementType.mtable:
        return _buildMtable(element as MathMtableElement);
      case MathElementType.mtr:
        return _buildMtr(element as MathMtrElement);
      case MathElementType.mtd:
        return _buildMtd(element as MathMtdElement);
      default:
        // Treat unknown elements as mrow
        if (element.children.isNotEmpty) {
          return _buildGenericRow(element);
        }
        return null;
    }
  }

  RenderMathRow _buildRow(MathElement element) {
    final row = RenderMathRow(elementType: element.type);
    for (final child in element.children) {
      final childRender = _buildRenderObject(child);
      if (childRender != null) {
        row.add(childRender);
      }
    }
    return row;
  }

  RenderMathRow _buildGenericRow(MathElement element) {
    final row = RenderMathRow(elementType: MathElementType.mrow);
    for (final child in element.children) {
      final childRender = _buildRenderObject(child);
      if (childRender != null) {
        row.add(childRender);
      }
    }
    return row;
  }

  RenderMathRow _buildMerror(MathMerrorElement element) {
    final row = RenderMathRow(
      elementType: MathElementType.merror,
      isError: true,
    );
    for (final child in element.children) {
      final childRender = _buildRenderObject(child);
      if (childRender != null) {
        row.add(childRender);
      }
    }
    return row;
  }

  RenderMathRow _buildMphantom(MathMphantomElement element) {
    final row = RenderMathRow(
      elementType: MathElementType.mphantom,
      isPhantom: true,
    );
    for (final child in element.children) {
      final childRender = _buildRenderObject(child);
      if (childRender != null) {
        row.add(childRender);
      }
    }
    return row;
  }

  RenderMathToken _buildMi(MathMiElement element) {
    return RenderMathToken(
      text: element.text,
      elementType: MathElementType.mi,
      mathvariant: element.mathvariant,
    );
  }

  RenderMathToken _buildMn(MathMnElement element) {
    return RenderMathToken(
      text: element.text,
      elementType: MathElementType.mn,
    );
  }

  RenderMathOperator _buildMo(MathMoElement element) {
    // Get defaults from operator dictionary
    final dictProps = OperatorDictionary.getProperties(element.text, element.form);

    return RenderMathOperator(
      text: element.text,
      form: element.form ?? dictProps?.form,
      stretchy: element.stretchy ?? dictProps?.stretchy,
      symmetric: element.symmetric ?? dictProps?.symmetric,
      largeop: element.largeop ?? dictProps?.largeop,
      movablelimits: element.movablelimits ?? dictProps?.movablelimits,
      accent: element.accent ?? dictProps?.accent,
      lspace: element.lspace,
      rspace: element.rspace,
      minsize: element.minsize,
      maxsize: element.maxsize,
    );
  }

  RenderMathToken _buildMtext(MathMtextElement element) {
    return RenderMathToken(
      text: element.text,
      elementType: MathElementType.mtext,
    );
  }

  RenderMathToken _buildMs(MathMsElement element) {
    return RenderMathToken(
      text: element.text,
      elementType: MathElementType.ms,
    );
  }

  RenderMathSpace _buildMspace(MathMspaceElement element) {
    return RenderMathSpace(
      width: element.width,
      height: element.height,
      depth: element.depth,
    );
  }

  RenderMathFraction _buildMfrac(MathMfracElement element) {
    return RenderMathFraction(
      numerator: _buildRenderObject(element.numerator),
      denominator: _buildRenderObject(element.denominator),
      linethickness: element.linethickness,
    );
  }

  RenderMathScripts _buildMsub(MathMsubElement element) {
    return RenderMathScripts(
      base: _buildRenderObject(element.base),
      subscript: _buildRenderObject(element.subscript),
      scriptType: ScriptType.subscript,
    );
  }

  RenderMathScripts _buildMsup(MathMsupElement element) {
    return RenderMathScripts(
      base: _buildRenderObject(element.base),
      superscript: _buildRenderObject(element.superscript),
      scriptType: ScriptType.superscript,
    );
  }

  RenderMathScripts _buildMsubsup(MathMsubsupElement element) {
    return RenderMathScripts(
      base: _buildRenderObject(element.base),
      subscript: _buildRenderObject(element.subscript),
      superscript: _buildRenderObject(element.superscript),
      scriptType: ScriptType.both,
    );
  }

  RenderMathUnderOver _buildMunder(MathMunderElement element) {
    return RenderMathUnderOver(
      base: _buildRenderObject(element.base),
      underscript: _buildRenderObject(element.underscript),
      underOverType: UnderOverType.under,
      accentunder: element.accentunder,
    );
  }

  RenderMathUnderOver _buildMover(MathMoverElement element) {
    return RenderMathUnderOver(
      base: _buildRenderObject(element.base),
      overscript: _buildRenderObject(element.overscript),
      underOverType: UnderOverType.over,
      accent: element.accent,
    );
  }

  RenderMathUnderOver _buildMunderover(MathMunderoverElement element) {
    return RenderMathUnderOver(
      base: _buildRenderObject(element.base),
      underscript: _buildRenderObject(element.underscript),
      overscript: _buildRenderObject(element.overscript),
      underOverType: UnderOverType.both,
      accent: element.accent,
      accentunder: element.accentunder,
    );
  }

  RenderMathRadical _buildMsqrt(MathMsqrtElement element) {
    // For msqrt, wrap all children in a row as the base
    RenderMathBox? base;
    if (element.children.length == 1) {
      base = _buildRenderObject(element.children.first);
    } else if (element.children.isNotEmpty) {
      base = _buildGenericRow(element);
    }

    return RenderMathRadical(
      base: base,
      radicalType: RadicalType.sqrt,
    );
  }

  RenderMathRadical _buildMroot(MathMrootElement element) {
    return RenderMathRadical(
      base: _buildRenderObject(element.base),
      index: _buildRenderObject(element.index),
      radicalType: RadicalType.root,
    );
  }

  RenderMathTable _buildMtable(MathMtableElement element) {
    final table = RenderMathTable();
    for (final child in element.children) {
      if (child is MathMtrElement) {
        table.add(_buildMtr(child));
      }
    }
    return table;
  }

  RenderMathTableRow _buildMtr(MathMtrElement element) {
    final row = RenderMathTableRow();
    for (final child in element.children) {
      if (child is MathMtdElement) {
        row.add(_buildMtd(child));
      } else {
        // Wrap non-mtd children in a cell
        final cell = RenderMathTableCell();
        final childRender = _buildRenderObject(child);
        if (childRender != null) {
          cell.add(childRender);
        }
        row.add(cell);
      }
    }
    return row;
  }

  RenderMathTableCell _buildMtd(MathMtdElement element) {
    final cell = RenderMathTableCell();
    for (final child in element.children) {
      final childRender = _buildRenderObject(child);
      if (childRender != null) {
        cell.add(childRender);
      }
    }
    return cell;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _child?.attach(owner);
  }

  @override
  void detach() {
    _child?.detach();
    super.detach();
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    if (_child != null) {
      visitor(_child!);
    }
  }

  @override
  void performLayout() {
    if (_child != null) {
      _child!.updateContextForLayout(_layoutContext);
      _child!.layout(constraints, parentUsesSize: true);
      size = _child!.size;
    } else {
      size = constraints.smallest;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_child != null) {
      context.paintChild(_child!, offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_child == null) return false;
    return result.addWithPaintOffset(
      offset: Offset.zero,
      position: position,
      hitTest: (BoxHitTestResult result, Offset position) {
        return _child!.hitTest(result, position: position);
      },
    );
  }
}
