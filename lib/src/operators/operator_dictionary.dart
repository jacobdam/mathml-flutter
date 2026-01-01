import '../parser/mathml_element.dart';

/// Properties of an operator from the dictionary.
class OperatorProperties {
  /// Operator form (prefix, infix, postfix).
  final OperatorForm form;

  /// Left space in em units.
  final double lspace;

  /// Right space in em units.
  final double rspace;

  /// Whether the operator can stretch.
  final bool stretchy;

  /// Whether stretching is symmetric around the axis.
  final bool symmetric;

  /// Whether this is a large operator.
  final bool largeop;

  /// Whether under/over scripts become sub/super in compact style.
  final bool movablelimits;

  /// Whether this is an accent operator.
  final bool accent;

  /// Whether this is a fence (like parentheses).
  final bool fence;

  /// Whether this is a separator (like comma).
  final bool separator;

  const OperatorProperties({
    required this.form,
    this.lspace = 0.2778, // 5/18 em default
    this.rspace = 0.2778,
    this.stretchy = false,
    this.symmetric = false,
    this.largeop = false,
    this.movablelimits = false,
    this.accent = false,
    this.fence = false,
    this.separator = false,
  });

  /// Creates a copy with overridden values.
  OperatorProperties copyWith({
    OperatorForm? form,
    double? lspace,
    double? rspace,
    bool? stretchy,
    bool? symmetric,
    bool? largeop,
    bool? movablelimits,
    bool? accent,
    bool? fence,
    bool? separator,
  }) {
    return OperatorProperties(
      form: form ?? this.form,
      lspace: lspace ?? this.lspace,
      rspace: rspace ?? this.rspace,
      stretchy: stretchy ?? this.stretchy,
      symmetric: symmetric ?? this.symmetric,
      largeop: largeop ?? this.largeop,
      movablelimits: movablelimits ?? this.movablelimits,
      accent: accent ?? this.accent,
      fence: fence ?? this.fence,
      separator: separator ?? this.separator,
    );
  }
}

/// Dictionary of operator properties.
///
/// Based on MathML Core operator dictionary.
/// Reference: https://www.w3.org/TR/mathml-core/#operator-dictionary
class OperatorDictionary {
  /// Gets properties for an operator.
  ///
  /// If [form] is specified, returns properties for that form.
  /// Otherwise, returns the infix form if available, then prefix, then postfix.
  static OperatorProperties? getProperties(String operator, [OperatorForm? form]) {
    final entries = _dictionary[operator];
    if (entries == null) return null;

    if (form != null) {
      return entries[form];
    }

    // Default priority: infix > prefix > postfix
    return entries[OperatorForm.infix] ??
        entries[OperatorForm.prefix] ??
        entries[OperatorForm.postfix];
  }

  /// Gets all forms available for an operator.
  static List<OperatorForm> getAvailableForms(String operator) {
    final entries = _dictionary[operator];
    if (entries == null) return [];
    return entries.keys.toList();
  }

  /// Determines the form of an operator based on context.
  ///
  /// - If it's the first non-space child, it's prefix
  /// - If it's the last non-space child, it's postfix
  /// - Otherwise, it's infix
  static OperatorForm determineForm({
    required int childIndex,
    required int childCount,
    required bool isFirst,
    required bool isLast,
  }) {
    if (childCount == 1) {
      // Single child uses infix if available, otherwise prefix
      return OperatorForm.infix;
    }
    if (isFirst) {
      return OperatorForm.prefix;
    }
    if (isLast) {
      return OperatorForm.postfix;
    }
    return OperatorForm.infix;
  }

  // Common spacing values in em
  static const double _sp0 = 0.0;
  static const double _sp1 = 0.0556; // 1/18 em ≈ very thin
  static const double _sp3 = 0.1667; // 3/18 em ≈ medium
  static const double _sp4 = 0.2222; // 4/18 em
  static const double _sp5 = 0.2778; // 5/18 em ≈ thick (default)

  /// The operator dictionary.
  static const Map<String, Map<OperatorForm, OperatorProperties>> _dictionary = {
    // Parentheses and brackets
    '(': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
    },
    ')': {
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
    },
    '[': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
    },
    ']': {
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
    },
    '{': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
    },
    '}': {
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
    },
    '|': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
        symmetric: true,
        fence: true,
      ),
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
        symmetric: true,
      ),
    },

    // Basic arithmetic operators
    '+': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    '-': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    '\u2212': {
      // Minus sign
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    '\u00B1': {
      // ±
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    '*': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp3,
        rspace: _sp3,
      ),
    },
    '\u00D7': {
      // ×
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp3,
        rspace: _sp3,
      ),
    },
    '\u22C5': {
      // ⋅
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp3,
        rspace: _sp3,
      ),
    },
    '/': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp3,
        rspace: _sp3,
      ),
    },
    '\u00F7': {
      // ÷
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
    },

    // Relations
    '=': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2260': {
      // ≠
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '<': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '>': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2264': {
      // ≤
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2265': {
      // ≥
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u226A': {
      // ≪
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u226B': {
      // ≫
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2248': {
      // ≈
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u223C': {
      // ∼
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2261': {
      // ≡
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },

    // Large operators
    '\u2211': {
      // ∑
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    '\u220F': {
      // ∏
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    '\u222B': {
      // ∫
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        symmetric: true,
        stretchy: true,
      ),
    },
    '\u222C': {
      // ∬
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        symmetric: true,
        stretchy: true,
      ),
    },
    '\u222D': {
      // ∭
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        symmetric: true,
        stretchy: true,
      ),
    },
    '\u222E': {
      // ∮
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        symmetric: true,
        stretchy: true,
      ),
    },
    '\u2210': {
      // ∐
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    '\u22C0': {
      // ⋀
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    '\u22C1': {
      // ⋁
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    '\u22C2': {
      // ⋂
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    '\u22C3': {
      // ⋃
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp3,
        rspace: _sp3,
        largeop: true,
        movablelimits: true,
        symmetric: true,
      ),
    },
    'lim': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp3,
        movablelimits: true,
      ),
    },
    'sin': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    'cos': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    'tan': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    'log': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    'ln': {
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },

    // Arrows
    '\u2190': {
      // ←
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
      ),
    },
    '\u2192': {
      // →
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
      ),
    },
    '\u2194': {
      // ↔
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
      ),
    },
    '\u21D0': {
      // ⇐
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
      ),
    },
    '\u21D2': {
      // ⇒
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
      ),
    },
    '\u21D4': {
      // ⇔
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
        stretchy: true,
      ),
    },

    // Punctuation and separators
    ',': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp0,
        rspace: _sp3,
        separator: true,
      ),
    },
    ';': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp0,
        rspace: _sp3,
        separator: true,
      ),
    },
    ':': {
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp3,
        rspace: _sp3,
      ),
    },

    // Set theory
    '\u2208': {
      // ∈
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2209': {
      // ∉
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2282': {
      // ⊂
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2283': {
      // ⊃
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2286': {
      // ⊆
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u2287': {
      // ⊇
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp5,
        rspace: _sp5,
      ),
    },
    '\u222A': {
      // ∪
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
    },
    '\u2229': {
      // ∩
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
    },

    // Logic
    '\u2227': {
      // ∧
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
    },
    '\u2228': {
      // ∨
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp4,
        rspace: _sp4,
      ),
    },
    '\u00AC': {
      // ¬
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp1,
        rspace: _sp0,
      ),
    },
    '\u2200': {
      // ∀
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp1,
        rspace: _sp0,
      ),
    },
    '\u2203': {
      // ∃
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp1,
        rspace: _sp0,
      ),
    },

    // Accents
    '^': {
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        accent: true,
        stretchy: true,
      ),
    },
    '\u02C6': {
      // ˆ
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        accent: true,
        stretchy: true,
      ),
    },
    '\u00AF': {
      // ¯ (macron/overline)
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        accent: true,
        stretchy: true,
      ),
    },
    '~': {
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        accent: true,
        stretchy: true,
      ),
    },
    '\u02DC': {
      // ˜
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
        accent: true,
        stretchy: true,
      ),
    },

    // Other common operators
    '!': {
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
      ),
    },
    '\u2032': {
      // ′ (prime)
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
      ),
    },
    '\u2033': {
      // ″ (double prime)
      OperatorForm.postfix: OperatorProperties(
        form: OperatorForm.postfix,
        lspace: _sp0,
        rspace: _sp0,
      ),
    },
    '\u221A': {
      // √
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp0,
        stretchy: true,
      ),
    },
    '\u221E': {
      // ∞
      OperatorForm.infix: OperatorProperties(
        form: OperatorForm.infix,
        lspace: _sp0,
        rspace: _sp0,
      ),
    },
    '\u2202': {
      // ∂
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
    '\u2207': {
      // ∇
      OperatorForm.prefix: OperatorProperties(
        form: OperatorForm.prefix,
        lspace: _sp0,
        rspace: _sp1,
      ),
    },
  };
}
