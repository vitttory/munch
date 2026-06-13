import 'package:flutter/material.dart';

/// Builds [TextSpan]s with user-allergen matches highlighted.
List<TextSpan> buildAllergenHighlightedSpans({
  required String text,
  required Set<String> userAllergens,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  if (text.isEmpty || userAllergens.isEmpty) {
    return [TextSpan(text: text, style: baseStyle)];
  }

  final lower = text.toLowerCase();
  final matches = <({int start, int end})>[];

  for (final token in userAllergens) {
    final t = token.trim().toLowerCase();
    if (t.length < 2) continue;
    var index = 0;
    while (true) {
      final found = lower.indexOf(t, index);
      if (found < 0) break;
      matches.add((start: found, end: found + t.length));
      index = found + 1;
    }
  }

  if (matches.isEmpty) {
    return [TextSpan(text: text, style: baseStyle)];
  }

  matches.sort((a, b) => a.start.compareTo(b.start));
  final merged = <({int start, int end})>[];
  for (final match in matches) {
    if (merged.isEmpty || match.start > merged.last.end) {
      merged.add(match);
      continue;
    }
    final last = merged.last;
    if (match.end > last.end) {
      merged[merged.length - 1] = (start: last.start, end: match.end);
    }
  }

  final spans = <TextSpan>[];
  var cursor = 0;
  for (final match in merged) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: text.substring(cursor, match.start), style: baseStyle));
    }
    spans.add(TextSpan(text: text.substring(match.start, match.end), style: highlightStyle));
    cursor = match.end;
  }
  if (cursor < text.length) {
    spans.add(TextSpan(text: text.substring(cursor), style: baseStyle));
  }
  return spans;
}

bool textContainsUserAllergens(String text, Set<String> userAllergens) {
  if (text.isEmpty || userAllergens.isEmpty) return false;
  final lower = text.toLowerCase();
  return userAllergens.any((token) {
    final t = token.trim().toLowerCase();
    return t.length >= 2 && lower.contains(t);
  });
}
