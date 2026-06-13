import 'package:easy_localization/easy_localization.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'shopping_list.freezed.dart';

@freezed
class ShoppingListItem with _$ShoppingListItem {
  const factory ShoppingListItem({
    required String id,
    required String name,
    @Default(false) bool isChecked,
  }) = _ShoppingListItem;
}

@freezed
class ShoppingList with _$ShoppingList {
  const ShoppingList._();

  const factory ShoppingList({
    required String id,
    required String name,
    @Default([]) List<ShoppingListItem> items,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ShoppingList;

  bool get hasCustomName => name.trim().isNotEmpty;

  String resolvedName(String locale) {
    if (hasCustomName) return name.trim();
    return formatDefaultListName(createdAt, locale);
  }

  static String formatDefaultListName(DateTime date, String locale) {
    return DateFormat('EEE d MMM', locale).format(date);
  }

  /// Local calendar date for list metadata (e.g. "Mar 12, 2025").
  static String formatListDate(DateTime date, String locale) {
    return DateFormat.yMMMd(locale).format(date.toLocal());
  }

  /// Local time for list metadata (e.g. "3:45 PM").
  static String formatListTime(DateTime date, String locale) {
    return DateFormat.jm(locale).format(date.toLocal());
  }

  String toShareableText([String locale = 'en']) {
    final buf = StringBuffer('${resolvedName(locale)}\n');
    for (final item in items) {
      buf.writeln('${item.isChecked ? '☑' : '☐'} ${item.name}');
    }
    buf.writeln();
    buf.writeln('Created with MUNCH');
    return buf.toString();
  }
}
