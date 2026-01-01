import 'dart:ui' show Color;

import 'package:xml/xml.dart';

import 'mathml_element.dart';

/// Parser for MathML XML strings.
class MathmlParser {
  /// Parses a MathML string and returns the root element.
  ///
  /// The input should be a valid MathML document or fragment starting
  /// with a <math> element.
  ///
  /// Throws [MathmlParseException] if the input is invalid.
  static MathMathElement parse(String mathml) {
    try {
      final document = XmlDocument.parse(mathml);
      final root = document.rootElement;

      if (root.name.local != 'math') {
        throw MathmlParseException(
          'Root element must be <math>, found <${root.name.local}>',
        );
      }

      return _parseMathElement(root) as MathMathElement;
    } on XmlException catch (e) {
      throw MathmlParseException('XML parsing error: ${e.message}');
    }
  }

  /// Parses a MathML fragment (without requiring a <math> root).
  static MathElement parseFragment(String mathml) {
    try {
      final document = XmlDocument.parse(mathml);
      return _parseMathElement(document.rootElement);
    } on XmlException catch (e) {
      throw MathmlParseException('XML parsing error: ${e.message}');
    }
  }

  static MathElement _parseMathElement(XmlElement element) {
    final name = element.name.local;

    switch (name) {
      case 'math':
        return _parseMath(element);
      case 'mi':
        return _parseMi(element);
      case 'mn':
        return _parseMn(element);
      case 'mo':
        return _parseMo(element);
      case 'mtext':
        return _parseMtext(element);
      case 'ms':
        return _parseMs(element);
      case 'mspace':
        return _parseMspace(element);
      case 'mrow':
        return _parseMrow(element);
      case 'mstyle':
        return _parseMstyle(element);
      case 'merror':
        return _parseMerror(element);
      case 'mphantom':
        return _parseMphantom(element);
      case 'mpadded':
        return _parseMpadded(element);
      case 'maction':
        return _parseMaction(element);
      case 'semantics':
        return _parseSemantics(element);
      case 'mfrac':
        return _parseMfrac(element);
      case 'msqrt':
        return _parseMsqrt(element);
      case 'mroot':
        return _parseMroot(element);
      case 'msub':
        return _parseMsub(element);
      case 'msup':
        return _parseMsup(element);
      case 'msubsup':
        return _parseMsubsup(element);
      case 'munder':
        return _parseMunder(element);
      case 'mover':
        return _parseMover(element);
      case 'munderover':
        return _parseMunderover(element);
      case 'mmultiscripts':
        return _parseMmultiscripts(element);
      case 'mprescripts':
        return _parseMprescripts(element);
      case 'mtable':
        return _parseMtable(element);
      case 'mtr':
        return _parseMtr(element);
      case 'mtd':
        return _parseMtd(element);
      case 'annotation':
        return _parseAnnotation(element);
      case 'annotation-xml':
        return _parseAnnotationXml(element);
      default:
        // Unknown elements are treated as mrow
        return _parseAsRow(element);
    }
  }

  static List<MathElement> _parseChildren(XmlElement element) {
    return element.children
        .whereType<XmlElement>()
        .map(_parseMathElement)
        .toList();
  }

  static String _getTextContent(XmlElement element) {
    return element.innerText;
  }

  // Attribute parsing helpers

  static String? _attr(XmlElement e, String name) => e.getAttribute(name);

  static bool? _boolAttr(XmlElement e, String name) {
    final value = e.getAttribute(name);
    if (value == null) return null;
    return value.toLowerCase() == 'true';
  }

  static int? _intAttr(XmlElement e, String name) {
    final value = e.getAttribute(name);
    if (value == null) return null;
    return int.tryParse(value);
  }

  static Color? _colorAttr(XmlElement e, String name) {
    final value = e.getAttribute(name);
    if (value == null) return null;
    return _parseColor(value);
  }

  static Color? _parseColor(String value) {
    // Handle named colors
    final named = _namedColors[value.toLowerCase()];
    if (named != null) return named;

    // Handle hex colors
    if (value.startsWith('#')) {
      final hex = value.substring(1);
      if (hex.length == 3) {
        // #RGB -> #RRGGBB
        final r = int.parse(hex[0] * 2, radix: 16);
        final g = int.parse(hex[1] * 2, radix: 16);
        final b = int.parse(hex[2] * 2, radix: 16);
        return Color.fromARGB(255, r, g, b);
      } else if (hex.length == 6) {
        final value = int.parse(hex, radix: 16);
        return Color(0xFF000000 | value);
      }
    }

    // Handle rgb() and rgba()
    final rgbMatch = RegExp(r'rgba?\((\d+),\s*(\d+),\s*(\d+)(?:,\s*([\d.]+))?\)')
        .firstMatch(value);
    if (rgbMatch != null) {
      final r = int.parse(rgbMatch.group(1)!);
      final g = int.parse(rgbMatch.group(2)!);
      final b = int.parse(rgbMatch.group(3)!);
      final a = rgbMatch.group(4) != null
          ? (double.parse(rgbMatch.group(4)!) * 255).round()
          : 255;
      return Color.fromARGB(a, r, g, b);
    }

    return null;
  }

  static TextDirection? _dirAttr(XmlElement e) {
    final value = e.getAttribute('dir');
    if (value == null) return null;
    return value.toLowerCase() == 'rtl' ? TextDirection.rtl : TextDirection.ltr;
  }

  static OperatorForm? _formAttr(XmlElement e) {
    final value = e.getAttribute('form');
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'prefix':
        return OperatorForm.prefix;
      case 'postfix':
        return OperatorForm.postfix;
      case 'infix':
      default:
        return OperatorForm.infix;
    }
  }

  // Element parsers

  static MathMathElement _parseMath(XmlElement e) {
    return MathMathElement(
      children: _parseChildren(e),
      display: _attr(e, 'display'),
      alttext: _attr(e, 'alttext'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMiElement _parseMi(XmlElement e) {
    return MathMiElement(
      text: _getTextContent(e),
      mathvariant: _attr(e, 'mathvariant'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMnElement _parseMn(XmlElement e) {
    return MathMnElement(
      text: _getTextContent(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMoElement _parseMo(XmlElement e) {
    return MathMoElement(
      text: _getTextContent(e),
      form: _formAttr(e),
      stretchy: _boolAttr(e, 'stretchy'),
      symmetric: _boolAttr(e, 'symmetric'),
      largeop: _boolAttr(e, 'largeop'),
      movablelimits: _boolAttr(e, 'movablelimits'),
      accent: _boolAttr(e, 'accent'),
      lspace: _attr(e, 'lspace'),
      rspace: _attr(e, 'rspace'),
      minsize: _attr(e, 'minsize'),
      maxsize: _attr(e, 'maxsize'),
      fence: _boolAttr(e, 'fence'),
      separator: _boolAttr(e, 'separator'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMtextElement _parseMtext(XmlElement e) {
    return MathMtextElement(
      text: _getTextContent(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMsElement _parseMs(XmlElement e) {
    return MathMsElement(
      text: _getTextContent(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMspaceElement _parseMspace(XmlElement e) {
    return MathMspaceElement(
      width: _attr(e, 'width'),
      height: _attr(e, 'height'),
      depth: _attr(e, 'depth'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMrowElement _parseMrow(XmlElement e) {
    return MathMrowElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMstyleElement _parseMstyle(XmlElement e) {
    return MathMstyleElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMerrorElement _parseMerror(XmlElement e) {
    return MathMerrorElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMphantomElement _parseMphantom(XmlElement e) {
    return MathMphantomElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMpaddedElement _parseMpadded(XmlElement e) {
    return MathMpaddedElement(
      children: _parseChildren(e),
      width: _attr(e, 'width'),
      height: _attr(e, 'height'),
      depth: _attr(e, 'depth'),
      lspace: _attr(e, 'lspace'),
      voffset: _attr(e, 'voffset'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMactionElement _parseMaction(XmlElement e) {
    return MathMactionElement(
      children: _parseChildren(e),
      actiontype: _attr(e, 'actiontype'),
      selection: _intAttr(e, 'selection'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathSemanticsElement _parseSemantics(XmlElement e) {
    return MathSemanticsElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMfracElement _parseMfrac(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 2) {
      throw MathmlParseException('<mfrac> requires exactly 2 children');
    }
    return MathMfracElement(
      numerator: children[0],
      denominator: children[1],
      linethickness: _attr(e, 'linethickness'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMsqrtElement _parseMsqrt(XmlElement e) {
    return MathMsqrtElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMrootElement _parseMroot(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 2) {
      throw MathmlParseException('<mroot> requires exactly 2 children');
    }
    return MathMrootElement(
      base: children[0],
      index: children[1],
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMsubElement _parseMsub(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 2) {
      throw MathmlParseException('<msub> requires exactly 2 children');
    }
    return MathMsubElement(
      base: children[0],
      subscript: children[1],
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMsupElement _parseMsup(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 2) {
      throw MathmlParseException('<msup> requires exactly 2 children');
    }
    return MathMsupElement(
      base: children[0],
      superscript: children[1],
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMsubsupElement _parseMsubsup(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 3) {
      throw MathmlParseException('<msubsup> requires exactly 3 children');
    }
    return MathMsubsupElement(
      base: children[0],
      subscript: children[1],
      superscript: children[2],
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMunderElement _parseMunder(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 2) {
      throw MathmlParseException('<munder> requires exactly 2 children');
    }
    return MathMunderElement(
      base: children[0],
      underscript: children[1],
      accentunder: _boolAttr(e, 'accentunder'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMoverElement _parseMover(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 2) {
      throw MathmlParseException('<mover> requires exactly 2 children');
    }
    return MathMoverElement(
      base: children[0],
      overscript: children[1],
      accent: _boolAttr(e, 'accent'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMunderoverElement _parseMunderover(XmlElement e) {
    final children = _parseChildren(e);
    if (children.length < 3) {
      throw MathmlParseException('<munderover> requires exactly 3 children');
    }
    return MathMunderoverElement(
      base: children[0],
      underscript: children[1],
      overscript: children[2],
      accent: _boolAttr(e, 'accent'),
      accentunder: _boolAttr(e, 'accentunder'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMmultiscriptsElement _parseMmultiscripts(XmlElement e) {
    return MathMmultiscriptsElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMprescriptsElement _parseMprescripts(XmlElement e) {
    return MathMprescriptsElement(
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
    );
  }

  static MathMtableElement _parseMtable(XmlElement e) {
    return MathMtableElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMtrElement _parseMtr(XmlElement e) {
    return MathMtrElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathMtdElement _parseMtd(XmlElement e) {
    return MathMtdElement(
      children: _parseChildren(e),
      columnspan: _intAttr(e, 'columnspan'),
      rowspan: _intAttr(e, 'rowspan'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  static MathAnnotationElement _parseAnnotation(XmlElement e) {
    return MathAnnotationElement(
      content: _getTextContent(e),
      encoding: _attr(e, 'encoding'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
    );
  }

  static MathAnnotationXmlElement _parseAnnotationXml(XmlElement e) {
    return MathAnnotationXmlElement(
      children: _parseChildren(e),
      encoding: _attr(e, 'encoding'),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
    );
  }

  static MathMrowElement _parseAsRow(XmlElement e) {
    return MathMrowElement(
      children: _parseChildren(e),
      id: _attr(e, 'id'),
      className: _attr(e, 'class'),
      style: _attr(e, 'style'),
      dir: _dirAttr(e),
      displaystyle: _boolAttr(e, 'displaystyle'),
      scriptlevel: _attr(e, 'scriptlevel'),
      mathcolor: _colorAttr(e, 'mathcolor'),
      mathbackground: _colorAttr(e, 'mathbackground'),
      mathsize: _attr(e, 'mathsize'),
    );
  }

  // Common named colors
  static const Map<String, Color> _namedColors = {
    'black': Color(0xFF000000),
    'white': Color(0xFFFFFFFF),
    'red': Color(0xFFFF0000),
    'green': Color(0xFF008000),
    'blue': Color(0xFF0000FF),
    'yellow': Color(0xFFFFFF00),
    'cyan': Color(0xFF00FFFF),
    'magenta': Color(0xFFFF00FF),
    'gray': Color(0xFF808080),
    'grey': Color(0xFF808080),
    'silver': Color(0xFFC0C0C0),
    'maroon': Color(0xFF800000),
    'olive': Color(0xFF808000),
    'lime': Color(0xFF00FF00),
    'aqua': Color(0xFF00FFFF),
    'teal': Color(0xFF008080),
    'navy': Color(0xFF000080),
    'fuchsia': Color(0xFFFF00FF),
    'purple': Color(0xFF800080),
    'orange': Color(0xFFFFA500),
    'transparent': Color(0x00000000),
  };
}

/// Exception thrown when parsing MathML fails.
class MathmlParseException implements Exception {
  final String message;

  MathmlParseException(this.message);

  @override
  String toString() => 'MathmlParseException: $message';
}
