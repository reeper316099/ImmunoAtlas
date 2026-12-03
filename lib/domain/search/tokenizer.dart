/// Turns text into comparable search terms.
library;

/// Accented letters seen in scientific names, and Greek letters spelled out ("IFN-γ" matches "ifn gamma").
const Map<String, String> _folds = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'æ': 'ae',
  'œ': 'oe',
  'ß': 'ss',
  'α': 'alpha',
  'β': 'beta',
  'γ': 'gamma',
  'δ': 'delta',
  'ε': 'epsilon',
  'κ': 'kappa',
  'λ': 'lambda',
  'μ': 'mu',
};

/// Combining accents left over when text arrives in decomposed form.
final RegExp _combining = RegExp('[̀-ͯ]');

/// "+" is kept because "CD4+" is meaningful; hyphens join the parts of one word.
final RegExp _word = RegExp(r'[a-z0-9+]+(?:[-‐‑][a-z0-9+]+)*');
final RegExp _hyphen = RegExp(r'[-‐‑]');

/// Lower-cases and removes accents.
String fold(String text) {
  final lower = text.toLowerCase().replaceAll(_combining, '');
  return [for (final rune in lower.runes) String.fromCharCode(rune)].map((c) => _folds[c] ?? c).join();
}

/// A key that ignores spacing and punctuation, so "T-cell", "T cell" and "tcell" are equal.
String compactKey(String text) => fold(text).replaceAll(RegExp(r'[^a-z0-9+]'), '');

/// The words of [text], split at spaces, punctuation and hyphens.
List<String> words(String text) => [
  for (final match in _word.allMatches(fold(text))) ...(match.group(0) ?? '').split(_hyphen),
];

/// Extra joined forms: "T-cell" gives "tcell", and so does "T cell" (single letter followed by a word).
List<String> joinedForms(String text) {
  final out = <String>[
    for (final match in _word.allMatches(fold(text)))
      if ((match.group(0) ?? '').contains(_hyphen)) (match.group(0) ?? '').replaceAll(_hyphen, ''),
  ];
  final parts = words(text);
  for (var i = 0; i + 1 < parts.length; i++) {
    if (parts[i].length == 1 && parts[i + 1].length > 1) out.add('${parts[i]}${parts[i + 1]}');
  }
  return out.toSet().toList();
}
