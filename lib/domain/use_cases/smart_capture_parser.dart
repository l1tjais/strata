class ParsedCapture {
  const ParsedCapture({
    required this.pillarId,
    required this.pillarLabel,
    required this.category,
    required this.title,
    required this.detail,
    required this.rawText,
  });

  final String pillarId; // 'mind' | 'body' | 'money' | 'relationships'
  final String pillarLabel;
  final String category;
  final String title;
  final String detail;
  final String rawText;
}

final RegExp _weightPattern = RegExp(
  r'\b(\d+(?:[.,]\d+)?)\s*(kg|lb|lbs)\b',
  caseSensitive: false,
);
final RegExp _moneyPattern = RegExp(
  r'\b(\d+(?:[.,]\d+)?)\s*(lei|ron|eur|usd)\b',
  caseSensitive: false,
);
final RegExp _kcalPattern = RegExp(
  r'\b(\d{2,5})\s*(?:kcal|cal)\b',
  caseSensitive: false,
);
final RegExp _proteinPattern = RegExp(
  r'\b(\d{1,3})\s*(?:g\s*)?p\b',
  caseSensitive: false,
);

/// 100% on-device local parser for Quick Capture inputs.
ParsedCapture? parseSmartCapture(String input, {String defaultCurrency = 'RON'}) {
  final raw = input.trim();
  if (raw.isEmpty) return null;
  final lower = raw.toLowerCase();

  final weightMatch = _weightPattern.firstMatch(lower);
  if (weightMatch != null) {
    final value = weightMatch.group(1)!.replaceAll(',', '.');
    final unit = weightMatch.group(2)!.toLowerCase();
    return ParsedCapture(
      pillarId: 'body',
      pillarLabel: 'Body · Weight',
      category: 'weight',
      title: 'Log scale weight: $value $unit',
      detail: 'Updates your smoothed trend line & Adaptive TDEE',
      rawText: raw,
    );
  }

  final moneyMatch = _moneyPattern.firstMatch(lower);
  if (moneyMatch != null) {
    final amount = moneyMatch.group(1)!.replaceAll(',', '.');
    final rawCurrency = moneyMatch.group(2)!.toUpperCase();
    final currency = rawCurrency == 'LEI' ? defaultCurrency : rawCurrency;

    String category = 'General';
    String ruleHint = 'Saved locally to Cash / Revolut';
    if (_containsAny(lower, ['lidl', 'mega', 'kaufland', 'carrefour', 'profi', 'auchan'])) {
      category = 'Groceries';
      ruleHint = 'Rule matched → Groceries';
    } else if (_containsAny(lower, ['bolt food', 'glovo', 'tazz', 'wolt', 'delivery'])) {
      category = 'Delivery';
      ruleHint = 'Rule matched → Delivery';
    } else if (_containsAny(lower, ['coffee', 'cafea', 'starbucks', '5 to go', 'espresso'])) {
      category = 'Coffee';
      ruleHint = 'Rule matched → Coffee';
    }

    return ParsedCapture(
      pillarId: 'money',
      pillarLabel: 'Money · $category',
      category: 'expense',
      title: '-$amount $currency · $category',
      detail: ruleHint,
      rawText: raw,
    );
  }

  final kcalMatch = _kcalPattern.firstMatch(lower);
  if (kcalMatch != null) {
    final kcal = kcalMatch.group(1)!;
    final proteinMatch = _proteinPattern.firstMatch(lower);
    final proteinSuffix = proteinMatch != null ? ' · ${proteinMatch.group(1)}g P' : '';
    return ParsedCapture(
      pillarId: 'body',
      pillarLabel: 'Body · Food',
      category: 'food',
      title: 'Quick add $kcal kcal$proteinSuffix',
      detail: 'Logged directly without searching',
      rawText: raw,
    );
  }

  if (_containsAny(lower, ['pc', 'tv', 'gaming', 'youtube', 'netflix', 'twitch', 'reels', 'tiktok', 'shorts'])) {
    return ParsedCapture(
      pillarId: 'mind',
      pillarLabel: 'Mind · Screen Check-in',
      category: 'screen',
      title: 'Cross-screen log: "$raw"',
      detail: 'Tracked separately from Android phone usage',
      rawText: raw,
    );
  }

  return ParsedCapture(
    pillarId: 'mind',
    pillarLabel: 'Mind · Brain Dump',
    category: 'note',
    title: 'Save note: "$raw"',
    detail: 'Stored privately in your offline Journal',
    rawText: raw,
  );
}

bool _containsAny(String text, List<String> terms) {
  for (final term in terms) {
    if (text.contains(term)) return true;
  }
  return false;
}
