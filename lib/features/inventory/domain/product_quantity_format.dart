import 'package:easy_localization/easy_localization.dart';

import '../../../generated/locale_keys.g.dart';
import 'product.dart';

/// Formats product quantity for list cards and detail summaries.
String formatProductQuantity(Product product) {
  final unit = product.quantityUnit?.toLowerCase() ?? 'pcs';
  final qty = product.quantity;

  if (unit == 'g' || unit == 'ml') {
    return '${_formatNumber(qty)} $unit';
  }

  final label = product.unitLabel?.trim();
  if (label != null && label.isNotEmpty) {
    final count = _formatNumber(qty);
    if (product.amountPerUnit != null &&
        product.amountPerUnit! > 0 &&
        (product.amountPerUnitUnit == 'g' ||
            product.amountPerUnitUnit == 'ml')) {
      final perUnit = product.amountPerUnit!;
      final perUnitUnit = product.amountPerUnitUnit!;
      final total = perUnit * qty;
      return '$count $label · ${_formatNumber(total)} $perUnitUnit';
    }
    return qty == 1 ? '1 $label' : '$count $label';
  }

  if (qty == 1) {
    return LocaleKeys.product_onePiece.tr();
  }
  return LocaleKeys.product_piecesCount.tr(
    namedArgs: {'count': _formatNumber(qty)},
  );
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toStringAsFixed(value >= 10 ? 0 : 1);
}

/// Expiry badge for list tiles — no overdue day count (see detail screen).
String formatExpiryBadge(int daysLeft) {
  if (daysLeft <= 0) return LocaleKeys.inventory_expired.tr();
  if (daysLeft == 1) return LocaleKeys.inventory_oneDayLeft.tr();
  return LocaleKeys.inventory_daysLeft.tr(
    namedArgs: {'count': daysLeft.toString()},
  );
}

/// Expiry line on product detail — includes days overdue when spoiled.
String formatExpiryDetail(int days) {
  if (days <= 0) {
    final ago = days == 0 ? 0 : -days;
    return '${LocaleKeys.inventory_expired.tr()} · ${LocaleKeys.inventory_expiredDaysAgo.tr(namedArgs: {'count': '$ago'})}';
  }
  return LocaleKeys.inventory_daysShort.tr(
    namedArgs: {'count': days.toString()},
  );
}

/// Compact expiry label for meta rows (non-detail contexts).
String formatExpiryCompact(int days) {
  if (days < 0) return LocaleKeys.inventory_expired.tr();
  if (days == 0) return LocaleKeys.product_today.tr();
  return LocaleKeys.inventory_daysShort.tr(
    namedArgs: {'count': days.toString()},
  );
}
