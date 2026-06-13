import '../domain/recognized_product.dart';

String normalizeScanMergeNameKey(String name) {
  var s = name.trim().toLowerCase();
  s = s.replaceAll(RegExp(r'\s*[x×]\s*\d+\s*$', caseSensitive: false), '');
  s = s.replaceAll(RegExp(r'\s*\(\d+\)\s*$'), '');
  return s.replaceAll(RegExp(r'\s+'), ' ');
}

String scanReviewMergeKey(ScanReviewItem item) {
  final expiry = DateTime(
    item.expiryDate.year,
    item.expiryDate.month,
    item.expiryDate.day,
  );
  return '${normalizeScanMergeNameKey(item.name)}|${item.category}|${expiry.toIso8601String()}';
}

List<ScanReviewItem> mergeScanReviewItems(List<ScanReviewItem> items) {
  if (items.length <= 1) return items;

  final merged = <String, ScanReviewItem>{};
  final order = <String>[];

  for (final item in items) {
    final key = scanReviewMergeKey(item);
    final existing = merged[key];
    if (existing != null) {
      existing.quantity += item.quantity;
      existing.price += item.price;
      if (item.confidence < existing.confidence) {
        existing.confidence = item.confidence;
      }
      continue;
    }

    merged[key] = ScanReviewItem(
      name: item.name,
      category: item.category,
      expiryDate: item.expiryDate,
      price: item.price,
      quantity: item.quantity,
      confidence: item.confidence,
      selected: item.selected,
    );
    order.add(key);
  }

  return [for (final key in order) merged[key]!];
}
