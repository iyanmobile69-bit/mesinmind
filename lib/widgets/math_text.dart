// ============================================================================
// MathText: perender rumus ringan untuk subset LaTeX, 100% offline.
// Mendukung: pecahan, akar, pangkat, indeks, huruf Yunani, simbol umum,
// teks tebal, garis atas (bar/vec), dan teks biasa di luar tanda $...$.
// Contoh: MathText(r'$\sigma = \frac{F}{A}$')
// ============================================================================
import 'package:flutter/material.dart';

// Karakter khusus dibuat lewat kode agar kode sumber mudah dibaca.
const int _kBackslash = 0x5C;
const int _kDollar = 0x24;
const int _kSpace = 0x20;

String _thin() => String.fromCharCode(0x2009);
String _em() => String.fromCharCode(0x2003);

/// Tabel perintah LaTeX -> karakter Unicode.
const Map<String, String> kTexSymbols = {
  'cdot': '·', 'times': '×', 'div': '÷', 'pm': '±', 'mp': '∓',
  'approx': '≈', 'neq': '≠', 'equiv': '≡', 'leq': '≤', 'le': '≤',
  'geq': '≥', 'ge': '≥', 'll': '≪', 'gg': '≫', 'propto': '∝',
  'rightarrow': '→', 'to': '→', 'Rightarrow': '⇒', 'leftrightarrow': '↔',
  'infty': '∞', 'partial': '∂', 'nabla': '∇', 'sum': '∑', 'int': '∫',
  'oint': '∮', 'prod': '∏', 'circ': '∘', 'degree': '°', 'prime': '′',
  'forall': '∀', 'exists': '∃', 'neg': '¬', 'in': '∈', 'notin': '∉',
  'subset': '⊂', 'cup': '∪', 'cap': '∩', 'emptyset': '∅', 'therefore': '∴',
  'alpha': 'α', 'beta': 'β', 'gamma': 'γ', 'delta': 'δ', 'epsilon': 'ε',
  'varepsilon': 'ε', 'zeta': 'ζ', 'eta': 'η', 'theta': 'θ', 'iota': 'ι',
  'kappa': 'κ', 'lambda': 'λ', 'mu': 'μ', 'nu': 'ν', 'xi': 'ξ', 'pi': 'π',
  'rho': 'ρ', 'sigma': 'σ', 'tau': 'τ', 'upsilon': 'υ', 'phi': 'φ',
  'varphi': 'φ', 'chi': 'χ', 'psi': 'ψ', 'omega': 'ω',
  'Gamma': 'Γ', 'Delta': 'Δ', 'Theta': 'Θ', 'Lambda': 'Λ', 'Xi': 'Ξ',
  'Pi': 'Π', 'Sigma': 'Σ', 'Phi': 'Φ', 'Psi': 'Ψ', 'Omega': 'Ω',
  'hbar': 'ℏ', 'ell': 'ℓ', 'angle': '∠', 'perp': '⊥', 'parallel': '∥',
  'ldots': '…', 'dots': '…', 'cdots': '⋯', 'bullet': '•', 'star': '⋆',
  'langle': '⟨', 'rangle': '⟩', 'lceil': '⌈', 'rceil': '⌉',
  'lfloor': '⌊', 'rfloor': '⌋', 'mid': '|', 'vert': '|',
  'sim': '∼', 'cong': '≅', 'celsius': '°C', 'ohm': 'Ω',
};

/// Widget teks yang bisa memuat rumus di antara `$...$`.
class MathText extends StatelessWidget {
  const MathText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.mathScale = 1.0,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  /// Pengali ukuran rumus relatif terhadap teks biasa.
  final double mathScale;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final color = base.color ?? Theme.of(context).colorScheme.onSurface;
    final parts = text.split(String.fromCharCode(_kDollar));
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      if (i.isOdd) {
        final size = (base.fontSize ?? 16) * mathScale;
        spans.addAll(_TexParser(part, size, color, false).parseAll());
      } else if (part.isNotEmpty) {
        spans.add(TextSpan(text: part));
      }
    }
    return Text.rich(
      TextSpan(style: base, children: spans),
      textAlign: textAlign,
    );
  }
}

/// Versi blok: rumus di tengah dengan ukuran lebih besar (lembar rumus).
class MathBlock extends StatelessWidget {
  const MathBlock(this.latex, {super.key, this.size = 20, this.color});

  final String latex;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Text.rich(
        TextSpan(
          style: TextStyle(fontSize: size, color: c),
          children: _TexParser(latex, size, c, false).parseAll(),
        ),
      ),
    );
  }
}

bool _isLetter(int code) =>
    (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A);

class _TexParser {
  _TexParser(this.src, this.size, this.color, this.bold);

  final String src;
  final double size;
  final Color color;
  final bool bold;
  int i = 0;

  TextStyle _style(double s, {bool? forceBold}) => TextStyle(
        fontSize: s,
        color: color,
        fontWeight: (forceBold ?? bold) ? FontWeight.w700 : FontWeight.w400,
        height: 1.25,
      );

  TextSpan _span(String t, {double? scale, bool? forceBold}) => TextSpan(
        text: t,
        style: _style(size * (scale ?? 1), forceBold: forceBold),
      );

  List<InlineSpan> parseAll() => _parse(stopAtBrace: false);

  List<InlineSpan> _parse({required bool stopAtBrace}) {
    final out = <InlineSpan>[];
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty) {
        out.add(_span(buf.toString()));
        buf.clear();
      }
    }

    while (i < src.length) {
      final code = src.codeUnitAt(i);
      final ch = src[i];
      if (code == _kBackslash) {
        flush();
        out.addAll(_command());
        continue;
      }
      if (ch == '}') {
        i++;
        if (stopAtBrace) break;
        continue;
      }
      if (ch == '{') {
        i++;
        flush();
        out.addAll(_parse(stopAtBrace: true));
        continue;
      }
      if (ch == '^' || ch == '_') {
        i++;
        flush();
        out.add(_script(superscript: ch == '^'));
        continue;
      }
      if (code == _kSpace) {
        buf.write(_thin());
        i++;
        continue;
      }
      buf.write(ch);
      i++;
    }
    flush();
    return out;
  }

  List<InlineSpan> _command() {
    i++; // lewati backslash
    if (i >= src.length) return [_span('/')];
    final start = i;
    while (i < src.length && _isLetter(src.codeUnitAt(i))) {
      i++;
    }
    final name = src.substring(start, i);
    if (name.isEmpty) {
      // Perintah satu karakter: , ; : ! { } % & _ #
      final c = src[i];
      i++;
      if (c == ',' || c == ';' || c == ':' || c == '!') return [_span(_thin())];
      if (c == ' ') return [_span(_thin())];
      return [_span(c)];
    }
    switch (name) {
      case 'frac':
      case 'dfrac':
      case 'tfrac':
        return [_fraction()];
      case 'sqrt':
        return [_sqrt()];
      case 'text':
      case 'mathrm':
      case 'operatorname':
        return [_groupText(boldGroup: false)];
      case 'mathbf':
      case 'textbf':
      case 'boldsymbol':
        return [_groupText(boldGroup: true)];
      case 'bar':
      case 'overline':
        return [_overline()];
      case 'vec':
        return [_vec()];
      case 'left':
      case 'right':
      case 'displaystyle':
      case 'limits':
        return const [];
      case 'quad':
        return [_span(_em())];
      case 'qquad':
        return [_span(_em() + _em())];
      default:
        final sym = kTexSymbols[name];
        if (sym != null) return [_span(sym)];
        return [_span(name)];
    }
  }

  /// Ambil isi grup `{...}` (atau satu token) sebagai string mentah.
  String _readRawGroup() {
    while (i < src.length && src.codeUnitAt(i) == _kSpace) {
      i++;
    }
    if (i >= src.length) return '';
    if (src[i] == '{') {
      final start = i + 1;
      var depth = 0;
      while (i < src.length) {
        final ch = src[i];
        if (ch == '{') {
          depth++;
        } else if (ch == '}') {
          depth--;
          if (depth == 0) {
            final s = src.substring(start, i);
            i++;
            return s;
          }
        }
        i++;
      }
      return src.substring(start);
    }
    if (src.codeUnitAt(i) == _kBackslash) {
      final st = i;
      i++;
      while (i < src.length && _isLetter(src.codeUnitAt(i))) {
        i++;
      }
      if (i == st + 1 && i < src.length) i++;
      return src.substring(st, i);
    }
    final c = src[i];
    i++;
    return c;
  }

  List<InlineSpan> _render(String tex, double sz) =>
      _TexParser(tex, sz, color, bold).parseAll();

  InlineSpan _fraction() {
    final a = _readRawGroup();
    final b = _readRawGroup();
    final sz = size * 0.94;
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text.rich(
              TextSpan(style: _style(sz), children: _render(a, sz)),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: color, width: 1.1)),
            ),
            child: Text.rich(
              TextSpan(style: _style(sz), children: _render(b, sz)),
            ),
          ),
        ],
      ),
    );
  }

  InlineSpan _sqrt() {
    final a = _readRawGroup();
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('√', style: _style(size * 1.15)),
          Container(
            padding: const EdgeInsets.only(left: 1),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: color, width: 1.0)),
            ),
            child: Text.rich(
              TextSpan(style: _style(size), children: _render(a, size)),
            ),
          ),
        ],
      ),
    );
  }

  InlineSpan _overline() {
    final a = _readRawGroup();
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: color, width: 1.0)),
        ),
        child: Text.rich(
          TextSpan(style: _style(size), children: _render(a, size)),
        ),
      ),
    );
  }

  InlineSpan _vec() {
    final a = _readRawGroup();
    return _span('$a${String.fromCharCode(0x20D7)}');
  }

  InlineSpan _groupText({required bool boldGroup}) {
    final a = _readRawGroup();
    return TextSpan(text: a, style: _style(size, forceBold: boldGroup));
  }

  InlineSpan _script({required bool superscript}) {
    final raw = _readRawGroup();
    final sz = size * 0.72;
    return WidgetSpan(
      alignment: superscript
          ? PlaceholderAlignment.top
          : PlaceholderAlignment.bottom,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0.3),
        child: Text.rich(
          TextSpan(style: _style(sz), children: _render(raw, sz)),
        ),
      ),
    );
  }
}


