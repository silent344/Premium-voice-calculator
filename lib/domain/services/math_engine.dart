import 'dart:math' as math;

/// Safe recursive-descent math expression evaluator supporting standard
/// operators, parentheses, `sqrt`/`√`, powers `^`, and natural percentage
/// addition/subtraction (`1250 + 18%` -> `1475`, `240 * 15% / 4` -> `9`).
class MathEngine {
  const MathEngine._();

  static String formatNumber(double value, {int maxDecimals = 6}) {
    if (!value.isFinite) return 'Error';
    if (value.abs() < 1e-12) return '0';

    final fixed = value.toStringAsFixed(maxDecimals);
    final trimmed = fixed.contains('.')
        ? fixed.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
        : fixed;

    final negative = trimmed.startsWith('-');
    final unsigned = negative ? trimmed.substring(1) : trimmed;
    final parts = unsigned.split('.');
    final intPart = _addCommas(parts[0]);
    final prefix = negative ? '−' : '';
    return parts.length > 1 ? '$prefix$intPart.${parts[1]}' : '$prefix$intPart';
  }

  static String formatCurrency(double value, {String symbol = r'$'}) {
    if (!value.isFinite) return 'Error';
    final negative = value < 0;
    final absVal = value.abs();
    final fixed = absVal.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = _addCommas(parts[0]);
    final prefix = negative ? '−' : '';
    return '$prefix$symbol$intPart.${parts[1]}';
  }

  static String _addCommas(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromRight = digits.length - i;
      if (i > 0 && fromRight % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String normalizeDisplayOperators(String expr) {
    return expr.replaceAll('*', '×').replaceAll('/', '÷').replaceAll('-', '−');
  }

  static double evaluate(String raw) {
    final tokens = _tokenize(raw);
    if (tokens.isEmpty) return 0;

    final parser = _Parser(tokens);
    final result = parser.parseAddSub();
    if (!result.isFinite) {
      throw const FormatException('Invalid numeric result');
    }
    return result;
  }

  static List<_Token> _tokenize(String raw) {
    final cleaned = raw
        .replaceAll(',', '')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('√', 'sqrt');

    final tokens = <_Token>[];
    var i = 0;

    while (i < cleaned.length) {
      final ch = cleaned[i];
      if (ch.trim().isEmpty) {
        i++;
        continue;
      }

      if (i + 4 <= cleaned.length &&
          cleaned.substring(i, i + 4).toLowerCase() == 'sqrt') {
        tokens.add(const _Token.func('sqrt'));
        i += 4;
        continue;
      }

      final prev = tokens.isEmpty ? null : tokens.last;
      final isUnaryMinus = ch == '-' &&
          (prev == null ||
              prev.type == _TokenType.op ||
              (prev.type == _TokenType.paren && prev.text == '(') ||
              prev.type == _TokenType.func);

      if (RegExp(r'[\d.]').hasMatch(ch) || isUnaryMinus) {
        final sb = StringBuffer();
        if (isUnaryMinus) {
          sb.write('-');
          i++;
        }
        while (i < cleaned.length && RegExp(r'[\d.]').hasMatch(cleaned[i])) {
          sb.write(cleaned[i]);
          i++;
        }
        final parsed = double.tryParse(sb.toString());
        if (parsed == null) {
          throw FormatException('Invalid number: ${sb.toString()}');
        }
        var isPercent = false;
        if (i < cleaned.length && cleaned[i] == '%') {
          isPercent = true;
          i++;
        }
        tokens.add(_Token.num(parsed, isPercent: isPercent));
        continue;
      }

      if (ch == '+' || ch == '-' || ch == '*' || ch == '/' || ch == '^') {
        tokens.add(_Token.op(ch));
        i++;
        continue;
      }

      if (ch == '(' || ch == ')') {
        tokens.add(_Token.paren(ch));
        i++;
        continue;
      }

      throw FormatException('Unexpected token: $ch');
    }

    return tokens;
  }
}

enum _TokenType { num, op, paren, func }

class _Token {
  const _Token.num(this.value, {this.isPercent = false})
      : type = _TokenType.num,
        text = '';

  const _Token.op(this.text)
      : type = _TokenType.op,
        value = 0,
        isPercent = false;

  const _Token.paren(this.text)
      : type = _TokenType.paren,
        value = 0,
        isPercent = false;

  const _Token.func(this.text)
      : type = _TokenType.func,
        value = 0,
        isPercent = false;

  final _TokenType type;
  final double value;
  final bool isPercent;
  final String text;
}

class _Parser {
  _Parser(this.tokens);

  final List<_Token> tokens;
  int pos = 0;

  _Token? get _peek => pos < tokens.length ? tokens[pos] : null;
  _Token _consume() => tokens[pos++];

  double parseAddSub() {
    var left = parseMulDiv();
    while (true) {
      final tok = _peek;
      if (tok != null &&
          tok.type == _TokenType.op &&
          (tok.text == '+' || tok.text == '-')) {
        _consume();
        final next = _peek;
        if (next != null && next.type == _TokenType.num && next.isPercent) {
          _consume();
          final delta = left * (next.value / 100);
          left = tok.text == '+' ? left + delta : left - delta;
        } else {
          final right = parseMulDiv();
          left = tok.text == '+' ? left + right : left - right;
        }
      } else {
        break;
      }
    }
    return left;
  }

  double parseMulDiv() {
    var left = parsePower();
    while (true) {
      final tok = _peek;
      if (tok != null &&
          tok.type == _TokenType.op &&
          (tok.text == '*' || tok.text == '/')) {
        _consume();
        final right = parsePower();
        if (tok.text == '*') {
          left *= right;
        } else {
          if (right == 0) throw const FormatException('Division by zero');
          left /= right;
        }
      } else {
        break;
      }
    }
    return left;
  }

  double parsePower() {
    var left = parsePrimary();
    final tok = _peek;
    if (tok != null && tok.type == _TokenType.op && tok.text == '^') {
      _consume();
      final right = parsePower();
      left = math.pow(left, right).toDouble();
    }
    return left;
  }

  double parsePrimary() {
    if (pos >= tokens.length) {
      throw const FormatException('Unexpected end of expression');
    }
    final tok = _consume();

    if (tok.type == _TokenType.num) {
      return tok.isPercent ? tok.value / 100 : tok.value;
    }

    if (tok.type == _TokenType.func && tok.text == 'sqrt') {
      final val = parsePrimary();
      if (val < 0) throw const FormatException('Square root of negative');
      return math.sqrt(val);
    }

    if (tok.type == _TokenType.paren && tok.text == '(') {
      final inner = parseAddSub();
      final close = _peek;
      if (close != null &&
          close.type == _TokenType.paren &&
          close.text == ')') {
        _consume();
      }
      return inner;
    }

    throw const FormatException('Invalid syntax');
  }
}
