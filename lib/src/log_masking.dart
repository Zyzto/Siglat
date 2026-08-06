/// A rule that redacts sensitive substrings from log messages.
class MaskingRule {
  /// Literal string or regex pattern source.
  final String pattern;

  /// When true, [pattern] is treated as a regular expression.
  final bool isRegExp;

  /// Case-sensitive match (literals and regex).
  final bool caseSensitive;

  /// Replacement text.
  final String replacement;

  final RegExp _regex;

  MaskingRule(
    this.pattern, {
    this.isRegExp = false,
    this.caseSensitive = true,
    this.replacement = '[REDACTED]',
  }) : _regex = isRegExp
            ? RegExp(pattern, caseSensitive: caseSensitive)
            : RegExp(RegExp.escape(pattern), caseSensitive: caseSensitive);

  /// Apply this rule to [input].
  String apply(String input) => input.replaceAll(_regex, replacement);
}

/// Applies a list of [MaskingRule]s to strings.
class LogMasker {
  final List<MaskingRule> _rules = [];

  List<MaskingRule> get rules => List.unmodifiable(_rules);

  void addRule(MaskingRule rule) => _rules.add(rule);

  void addRules(Iterable<MaskingRule> rules) => _rules.addAll(rules);

  void clear() => _rules.clear();

  String mask(String input) {
    var result = input;
    for (final rule in _rules) {
      result = rule.apply(result);
    }
    return result;
  }

  String? maskNullable(String? input) =>
      input == null ? null : mask(input);

  /// Built-in patterns for common secrets (opt-in via config).
  static List<MaskingRule> defaultRules() => [
        MaskingRule(
          r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
          isRegExp: true,
          replacement: '[EMAIL]',
        ),
        MaskingRule(
          r'bearer\s+[A-Za-z0-9\-._~+/]+=*',
          isRegExp: true,
          caseSensitive: false,
          replacement: 'Bearer [TOKEN]',
        ),
        MaskingRule(
          r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
          isRegExp: true,
          replacement: '[JWT]',
        ),
        MaskingRule(
          r'(password|passwd|pwd)\s*[=:]\s*\S+',
          isRegExp: true,
          caseSensitive: false,
          replacement: 'password=[REDACTED]',
        ),
        MaskingRule(
          r'(api[_-]?key|secret|token)\s*[=:]\s*\S+',
          isRegExp: true,
          caseSensitive: false,
          replacement: 'secret=[REDACTED]',
        ),
      ];
}
