import 'package:easy_localization/easy_localization.dart';

import '../../../generated/locale_keys.g.dart';

/// Stable category ids stored on [Product.category].
const kProductCategoryIds = [
  'dairy',
  'meat',
  'produce',
  'fish',
  'bakery',
  'eggs',
  'beverages',
  'canned',
  'grains',
  'snacks',
  'condiments',
  'sweets',
  'nuts',
  'berries',
  'frozen',
  'oils',
  'spices',
  'legumes',
];

const _categoryToAsset = {
  'dairy': 'assets/categories/dairy.png',
  'meat': 'assets/categories/meat.png',
  'produce': 'assets/categories/produce.png',
  'fish': 'assets/categories/fish.png',
  'bakery': 'assets/categories/bakery.png',
  'eggs': 'assets/categories/eggs.png',
  'beverages': 'assets/categories/beverages.png',
  'canned': 'assets/categories/canned.png',
  'grains': 'assets/categories/grains.png',
  'snacks': 'assets/categories/snacks.png',
  'condiments': 'assets/categories/condiments.png',
  'sweets': 'assets/categories/sweets.png',
  'nuts': 'assets/categories/nuts.png',
  'berries': 'assets/categories/berries.png',
  'frozen': 'assets/categories/frozen.png',
  'oils': 'assets/categories/oils.png',
  'spices': 'assets/categories/spices.png',
  'legumes': 'assets/categories/legumes.png',
};

const _defaultAsset = 'assets/categories/default.png';

/// Maps legacy English labels and aliases to canonical ids.
const _legacyLabelToId = {
  'dairy': 'dairy',
  'meat': 'meat',
  'produce': 'produce',
  'vegetables': 'produce',
  'vegetable': 'produce',
  'fruits': 'produce',
  'fruit': 'produce',
  'fish': 'fish',
  'seafood': 'fish',
  'bakery': 'bakery',
  'bread': 'bakery',
  'eggs': 'eggs',
  'beverages': 'beverages',
  'drinks': 'beverages',
  'canned': 'canned',
  'grains': 'grains',
  'pasta': 'grains',
  'snacks': 'snacks',
  'condiments': 'condiments',
  'sweets': 'sweets',
  'nuts': 'nuts',
  'berries': 'berries',
  'frozen': 'frozen',
  'oils': 'oils',
  'spices': 'spices',
  'legumes': 'legumes',
};

/// Normalizes stored category to a canonical id when possible.
String normalizeProductCategoryId(String raw) {
  if (raw.trim().isEmpty) return '';
  final key = raw.trim().toLowerCase().replaceAll(' ', '_');
  if (kProductCategoryIds.contains(key)) return key;
  return _legacyLabelToId[key] ?? key;
}

/// Localized display label for a category id (or legacy value).
String productCategoryLabel(String categoryOrId) {
  final id = normalizeProductCategoryId(categoryOrId);
  if (id.isEmpty) return '';
  return switch (id) {
    'dairy' => LocaleKeys.product_categories_dairy.tr(),
    'meat' => LocaleKeys.product_categories_meat.tr(),
    'produce' => LocaleKeys.product_categories_produce.tr(),
    'fish' => LocaleKeys.product_categories_fish.tr(),
    'bakery' => LocaleKeys.product_categories_bakery.tr(),
    'eggs' => LocaleKeys.product_categories_eggs.tr(),
    'beverages' => LocaleKeys.product_categories_beverages.tr(),
    'canned' => LocaleKeys.product_categories_canned.tr(),
    'grains' => LocaleKeys.product_categories_grains.tr(),
    'snacks' => LocaleKeys.product_categories_snacks.tr(),
    'condiments' => LocaleKeys.product_categories_condiments.tr(),
    'sweets' => LocaleKeys.product_categories_sweets.tr(),
    'nuts' => LocaleKeys.product_categories_nuts.tr(),
    'berries' => LocaleKeys.product_categories_berries.tr(),
    'frozen' => LocaleKeys.product_categories_frozen.tr(),
    'oils' => LocaleKeys.product_categories_oils.tr(),
    'spices' => LocaleKeys.product_categories_spices.tr(),
    'legumes' => LocaleKeys.product_categories_legumes.tr(),
    _ => categoryOrId,
  };
}

/// Category ids sorted by localized label (current locale).
List<String> productCategoryIdsSortedByLabel() {
  final ids = List<String>.from(kProductCategoryIds);
  ids.sort(
    (a, b) => productCategoryLabel(a).compareTo(productCategoryLabel(b)),
  );
  return ids;
}

/// Asset path for category icon.
String productCategoryIconAsset(String categoryOrId) {
  final key = normalizeProductCategoryId(categoryOrId);
  return _categoryToAsset[key] ?? _defaultAsset;
}
