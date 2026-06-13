/// Result of parsing an expiry date from OCR or label text.
class ExpiryParseResult {
  const ExpiryParseResult({required this.date, required this.confidence});

  final DateTime date;
  final double confidence;
}

/// Minimum confidence to accept on-device OCR without AI fallback.
const kExpiryOcrConfidenceThreshold = 0.75;

final _expiryKeywordPattern = RegExp(
  r'best\s*before|use\s*by|exp(?:ir|\.)?|bb[:\s]|ub[:\s]|'
  r'годен|придatний|спожити\s*до|termin|datum|scad',
  caseSensitive: false,
  unicode: true,
);

final _datePatterns = <RegExp>[
  RegExp(r'(\d{1,2})[./\-](\d{1,2})[./\-](\d{4})'),
  RegExp(r'(\d{1,2})[./\-](\d{1,2})[./\-](\d{2})(?!\d)'),
  RegExp(r'(\d{4})[./\-](\d{1,2})[./\-](\d{1,2})'),
];

/// Parses the most likely expiry date from [text].
///
/// [preferDayFirst] — European (DD.MM) vs US (MM/DD) when ambiguous.
ExpiryParseResult? parseExpiryFromText(
  String text, {
  DateTime? reference,
  bool preferDayFirst = true,
}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;

  reference ??= DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);
  final lower = trimmed.toLowerCase();

  ExpiryParseResult? best;

  for (final pattern in _datePatterns) {
    for (final match in pattern.allMatches(trimmed)) {
      final parsed = _parseMatch(
        match,
        pattern,
        preferDayFirst: preferDayFirst,
        reference: today,
      );
      if (parsed == null) continue;

      var confidence = 0.55;
      if (pattern.pattern.contains(r'(\d{4})') &&
          pattern.pattern.startsWith(r'(\d{4})')) {
        confidence += 0.15;
      } else if (match.group(3)?.length == 4) {
        confidence += 0.15;
      } else {
        confidence += 0.05;
      }

      final windowStart = match.start - 40;
      final windowEnd = match.end + 40;
      final contextSlice = lower.substring(
        windowStart < 0 ? 0 : windowStart,
        windowEnd > lower.length ? lower.length : windowEnd,
      );
      if (_expiryKeywordPattern.hasMatch(contextSlice)) {
        confidence += 0.2;
      }

      final daysFromToday = parsed.difference(today).inDays;
      if (daysFromToday >= -7 && daysFromToday <= 365 * 3) {
        confidence += 0.1;
      } else if (daysFromToday < -60 || daysFromToday > 365 * 5) {
        confidence -= 0.35;
      }

      confidence = confidence.clamp(0.0, 1.0);
      final result = ExpiryParseResult(date: parsed, confidence: confidence);
      if (best == null || result.confidence > best.confidence) {
        best = result;
      }
    }
  }

  if (best != null && best.confidence >= 0.45) {
    return best;
  }
  return null;
}

DateTime? _parseMatch(
  RegExpMatch match,
  RegExp pattern, {
  required bool preferDayFirst,
  required DateTime reference,
}) {
  if (pattern.pattern.startsWith(r'(\d{4})')) {
    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);
    return _safeDate(year, month, day);
  }

  final a = int.tryParse(match.group(1)!);
  final b = int.tryParse(match.group(2)!);
  final yearRaw = match.group(3)!;
  var year = int.tryParse(yearRaw);
  if (year == null) return null;
  if (yearRaw.length == 2) {
    year = _expandTwoDigitYear(year, reference.year);
  }

  int day;
  int month;
  if (a != null && b != null) {
    if (a > 12 && b <= 12) {
      day = a;
      month = b;
    } else if (b > 12 && a <= 12) {
      day = b;
      month = a;
    } else if (preferDayFirst) {
      day = a;
      month = b;
    } else {
      month = a;
      day = b;
    }
  } else {
    return null;
  }

  return _safeDate(year, month, day);
}

int _expandTwoDigitYear(int yy, int referenceYear) {
  final century = referenceYear ~/ 100 * 100;
  final candidate = century + yy;
  if (candidate < referenceYear - 30) {
    return candidate + 100;
  }
  return candidate;
}

DateTime? _safeDate(int? year, int? month, int? day) {
  if (year == null || month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (year < 1990 || year > 2100) return null;
  try {
    return DateTime(year, month, day);
  } catch (_) {
    return null;
  }
}

bool preferDayFirstExpiryLocale(String locale) {
  final code = locale.toLowerCase();
  return code.startsWith('uk') ||
      code.startsWith('ua') ||
      code.startsWith('de') ||
      code.startsWith('fr') ||
      code.startsWith('pl');
}
