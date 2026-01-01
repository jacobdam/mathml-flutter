import 'dart:ui' show Color;

/// The type of a MathML element.
enum MathElementType {
  // Root
  math,

  // Token elements
  mi, // identifier
  mn, // number
  mo, // operator
  mtext, // text
  ms, // string literal
  mspace, // space

  // Grouping elements
  mrow,
  mstyle,
  merror,
  mphantom,
  mpadded,
  maction,
  semantics,

  // Script elements
  msub,
  msup,
  msubsup,
  munder,
  mover,
  munderover,
  mmultiscripts,
  mprescripts, // marker for prescripts in mmultiscripts

  // Radical elements
  msqrt,
  mroot,

  // Fraction
  mfrac,

  // Table elements
  mtable,
  mtr,
  mtd,

  // Annotation elements
  annotation,
  annotationXml,
}

/// Direction for text layout.
enum TextDirection {
  ltr,
  rtl,
}

/// Form of an operator (affects spacing).
enum OperatorForm {
  prefix,
  infix,
  postfix,
}

/// Base class for all MathML elements.
abstract class MathElement {
  /// The type of this element.
  MathElementType get type;

  /// Child elements.
  List<MathElement> get children;

  /// Element ID attribute.
  final String? id;

  /// CSS class attribute.
  final String? className;

  /// Inline style attribute.
  final String? style;

  /// Text direction.
  final TextDirection? dir;

  /// Display style attribute (affects layout sizing).
  final bool? displaystyle;

  /// Script level adjustment.
  final String? scriptlevel;

  /// Math color (foreground).
  final Color? mathcolor;

  /// Math background color.
  final Color? mathbackground;

  /// Math size (font size).
  final String? mathsize;

  MathElement({
    this.id,
    this.className,
    this.style,
    this.dir,
    this.displaystyle,
    this.scriptlevel,
    this.mathcolor,
    this.mathbackground,
    this.mathsize,
  });
}

/// Root <math> element.
class MathMathElement extends MathElement {
  @override
  MathElementType get type => MathElementType.math;

  @override
  final List<MathElement> children;

  /// Display mode: 'block' or 'inline'.
  final String? display;

  /// Alternative text for accessibility.
  final String? alttext;

  MathMathElement({
    required this.children,
    this.display,
    this.alttext,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });

  /// Whether this is block display mode.
  bool get isBlock => display?.toLowerCase() == 'block';
}

/// Base class for token elements (mi, mn, mo, mtext, ms).
abstract class MathTokenElement extends MathElement {
  /// Text content of this token.
  final String text;

  MathTokenElement({
    required this.text,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });

  @override
  List<MathElement> get children => const [];
}

/// Identifier element <mi>.
class MathMiElement extends MathTokenElement {
  @override
  MathElementType get type => MathElementType.mi;

  /// Math variant (controls font style).
  /// 'normal' cancels automatic italic for single-char identifiers.
  final String? mathvariant;

  MathMiElement({
    required super.text,
    this.mathvariant,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });

  /// Whether to apply automatic italic (math-auto transform).
  /// Applied to single-character identifiers without mathvariant="normal".
  bool get shouldAutoItalic =>
      text.length == 1 && mathvariant?.toLowerCase() != 'normal';
}

/// Number element <mn>.
class MathMnElement extends MathTokenElement {
  @override
  MathElementType get type => MathElementType.mn;

  MathMnElement({
    required super.text,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Operator element <mo>.
class MathMoElement extends MathTokenElement {
  @override
  MathElementType get type => MathElementType.mo;

  /// Operator form (prefix, infix, postfix).
  final OperatorForm? form;

  /// Whether the operator can stretch.
  final bool? stretchy;

  /// Whether stretching is symmetric around the axis.
  final bool? symmetric;

  /// Whether this is a large operator (like sum, integral).
  final bool? largeop;

  /// Whether under/over scripts become sub/super in compact style.
  final bool? movablelimits;

  /// Whether this is an accent operator.
  final bool? accent;

  /// Left spacing around operator.
  final String? lspace;

  /// Right spacing around operator.
  final String? rspace;

  /// Minimum stretch size.
  final String? minsize;

  /// Maximum stretch size.
  final String? maxsize;

  /// Whether this is a fence (like parentheses).
  final bool? fence;

  /// Whether this is a separator (like comma).
  final bool? separator;

  MathMoElement({
    required super.text,
    this.form,
    this.stretchy,
    this.symmetric,
    this.largeop,
    this.movablelimits,
    this.accent,
    this.lspace,
    this.rspace,
    this.minsize,
    this.maxsize,
    this.fence,
    this.separator,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Text element <mtext>.
class MathMtextElement extends MathTokenElement {
  @override
  MathElementType get type => MathElementType.mtext;

  MathMtextElement({
    required super.text,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// String literal element <ms>.
class MathMsElement extends MathTokenElement {
  @override
  MathElementType get type => MathElementType.ms;

  MathMsElement({
    required super.text,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Space element <mspace>.
class MathMspaceElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mspace;

  @override
  List<MathElement> get children => const [];

  /// Width of the space.
  final String? width;

  /// Height (ascent) of the space.
  final String? height;

  /// Depth (descent) of the space.
  final String? depth;

  MathMspaceElement({
    this.width,
    this.height,
    this.depth,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Row element <mrow>.
class MathMrowElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mrow;

  @override
  final List<MathElement> children;

  MathMrowElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Style element <mstyle>.
class MathMstyleElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mstyle;

  @override
  final List<MathElement> children;

  MathMstyleElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Error element <merror>.
class MathMerrorElement extends MathElement {
  @override
  MathElementType get type => MathElementType.merror;

  @override
  final List<MathElement> children;

  MathMerrorElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Phantom element <mphantom>.
class MathMphantomElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mphantom;

  @override
  final List<MathElement> children;

  MathMphantomElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Padded element <mpadded>.
class MathMpaddedElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mpadded;

  @override
  final List<MathElement> children;

  /// Width adjustment.
  final String? width;

  /// Height (ascent) adjustment.
  final String? height;

  /// Depth (descent) adjustment.
  final String? depth;

  /// Horizontal offset.
  final String? lspace;

  /// Vertical offset.
  final String? voffset;

  MathMpaddedElement({
    required this.children,
    this.width,
    this.height,
    this.depth,
    this.lspace,
    this.voffset,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Action element <maction>.
class MathMactionElement extends MathElement {
  @override
  MathElementType get type => MathElementType.maction;

  @override
  final List<MathElement> children;

  /// Action type (legacy, not used in MathML Core).
  final String? actiontype;

  /// Selection index (legacy).
  final int? selection;

  MathMactionElement({
    required this.children,
    this.actiontype,
    this.selection,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Semantics element <semantics>.
class MathSemanticsElement extends MathElement {
  @override
  MathElementType get type => MathElementType.semantics;

  @override
  final List<MathElement> children;

  MathSemanticsElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Fraction element <mfrac>.
class MathMfracElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mfrac;

  /// Numerator element.
  final MathElement numerator;

  /// Denominator element.
  final MathElement denominator;

  @override
  List<MathElement> get children => [numerator, denominator];

  /// Fraction bar thickness.
  final String? linethickness;

  MathMfracElement({
    required this.numerator,
    required this.denominator,
    this.linethickness,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Square root element <msqrt>.
class MathMsqrtElement extends MathElement {
  @override
  MathElementType get type => MathElementType.msqrt;

  @override
  final List<MathElement> children;

  MathMsqrtElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Root element <mroot>.
class MathMrootElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mroot;

  /// Base content.
  final MathElement base;

  /// Index (degree) of the root.
  final MathElement index;

  @override
  List<MathElement> get children => [base, index];

  MathMrootElement({
    required this.base,
    required this.index,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Subscript element <msub>.
class MathMsubElement extends MathElement {
  @override
  MathElementType get type => MathElementType.msub;

  /// Base element.
  final MathElement base;

  /// Subscript element.
  final MathElement subscript;

  @override
  List<MathElement> get children => [base, subscript];

  MathMsubElement({
    required this.base,
    required this.subscript,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Superscript element <msup>.
class MathMsupElement extends MathElement {
  @override
  MathElementType get type => MathElementType.msup;

  /// Base element.
  final MathElement base;

  /// Superscript element.
  final MathElement superscript;

  @override
  List<MathElement> get children => [base, superscript];

  MathMsupElement({
    required this.base,
    required this.superscript,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Subscript-superscript element <msubsup>.
class MathMsubsupElement extends MathElement {
  @override
  MathElementType get type => MathElementType.msubsup;

  /// Base element.
  final MathElement base;

  /// Subscript element.
  final MathElement subscript;

  /// Superscript element.
  final MathElement superscript;

  @override
  List<MathElement> get children => [base, subscript, superscript];

  MathMsubsupElement({
    required this.base,
    required this.subscript,
    required this.superscript,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Underscript element <munder>.
class MathMunderElement extends MathElement {
  @override
  MathElementType get type => MathElementType.munder;

  /// Base element.
  final MathElement base;

  /// Underscript element.
  final MathElement underscript;

  @override
  List<MathElement> get children => [base, underscript];

  /// Whether the underscript is an accent.
  final bool? accentunder;

  MathMunderElement({
    required this.base,
    required this.underscript,
    this.accentunder,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Overscript element <mover>.
class MathMoverElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mover;

  /// Base element.
  final MathElement base;

  /// Overscript element.
  final MathElement overscript;

  @override
  List<MathElement> get children => [base, overscript];

  /// Whether the overscript is an accent.
  final bool? accent;

  MathMoverElement({
    required this.base,
    required this.overscript,
    this.accent,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Under-over script element <munderover>.
class MathMunderoverElement extends MathElement {
  @override
  MathElementType get type => MathElementType.munderover;

  /// Base element.
  final MathElement base;

  /// Underscript element.
  final MathElement underscript;

  /// Overscript element.
  final MathElement overscript;

  @override
  List<MathElement> get children => [base, underscript, overscript];

  /// Whether the overscript is an accent.
  final bool? accent;

  /// Whether the underscript is an accent.
  final bool? accentunder;

  MathMunderoverElement({
    required this.base,
    required this.underscript,
    required this.overscript,
    this.accent,
    this.accentunder,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Multiscripts element <mmultiscripts>.
class MathMmultiscriptsElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mmultiscripts;

  @override
  final List<MathElement> children;

  MathMmultiscriptsElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });

  /// Parses children into base, postscripts, and prescripts.
  MmultiscriptsParsed parse() {
    if (children.isEmpty) {
      return MmultiscriptsParsed(
        base: null,
        postscripts: const [],
        prescripts: const [],
      );
    }

    final base = children.first;
    final postscripts = <(MathElement?, MathElement?)>[];
    final prescripts = <(MathElement?, MathElement?)>[];

    var inPrescripts = false;
    var i = 1;

    while (i < children.length) {
      final child = children[i];

      if (child.type == MathElementType.mprescripts) {
        inPrescripts = true;
        i++;
        continue;
      }

      final sub = child;
      final sup = (i + 1 < children.length) ? children[i + 1] : null;

      if (inPrescripts) {
        prescripts.add((sub, sup));
      } else {
        postscripts.add((sub, sup));
      }

      i += 2;
    }

    return MmultiscriptsParsed(
      base: base,
      postscripts: postscripts,
      prescripts: prescripts,
    );
  }
}

/// Parsed structure of mmultiscripts children.
class MmultiscriptsParsed {
  final MathElement? base;
  final List<(MathElement?, MathElement?)> postscripts;
  final List<(MathElement?, MathElement?)> prescripts;

  MmultiscriptsParsed({
    required this.base,
    required this.postscripts,
    required this.prescripts,
  });
}

/// Prescripts marker <mprescripts>.
class MathMprescriptsElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mprescripts;

  @override
  List<MathElement> get children => const [];

  MathMprescriptsElement({
    super.id,
    super.className,
    super.style,
  });
}

/// Table element <mtable>.
class MathMtableElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mtable;

  @override
  final List<MathElement> children; // Should be MathMtrElement

  MathMtableElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Table row element <mtr>.
class MathMtrElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mtr;

  @override
  final List<MathElement> children; // Should be MathMtdElement

  MathMtrElement({
    required this.children,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Table cell element <mtd>.
class MathMtdElement extends MathElement {
  @override
  MathElementType get type => MathElementType.mtd;

  @override
  final List<MathElement> children;

  /// Number of columns to span.
  final int? columnspan;

  /// Number of rows to span.
  final int? rowspan;

  MathMtdElement({
    required this.children,
    this.columnspan,
    this.rowspan,
    super.id,
    super.className,
    super.style,
    super.dir,
    super.displaystyle,
    super.scriptlevel,
    super.mathcolor,
    super.mathbackground,
    super.mathsize,
  });
}

/// Annotation element <annotation>.
class MathAnnotationElement extends MathElement {
  @override
  MathElementType get type => MathElementType.annotation;

  @override
  List<MathElement> get children => const [];

  /// The annotation content (text).
  final String content;

  /// Encoding type.
  final String? encoding;

  MathAnnotationElement({
    required this.content,
    this.encoding,
    super.id,
    super.className,
    super.style,
  });
}

/// XML annotation element <annotation-xml>.
class MathAnnotationXmlElement extends MathElement {
  @override
  MathElementType get type => MathElementType.annotationXml;

  @override
  final List<MathElement> children;

  /// Encoding type.
  final String? encoding;

  MathAnnotationXmlElement({
    required this.children,
    this.encoding,
    super.id,
    super.className,
    super.style,
  });
}
