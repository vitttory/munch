import 'package:easy_localization/easy_localization.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'allergen.freezed.dart';

@freezed
class Allergen with _$Allergen {
  const Allergen._();

  const factory Allergen({
    required int id,
    required String slug,
    @Default(false) bool selected,
  }) = _Allergen;

  /// Localized chip label (`settings.allergens.<slug>`).
  String get localizedLabel {
    final key = 'settings.allergens.$slug';
    final translated = key.tr();
    return translated == key ? slug.replaceAll('_', ' ') : translated;
  }

  /// Tokens for matching Open Food Facts allergen strings.
  Set<String> get matchTokens {
    final base = slug.toLowerCase();
    return {base, base.replaceAll('_', ' '), base.replaceAll('_', '-')};
  }

  /// Slug + EN/UK labels for ingredient and allergen highlighting.
  Set<String> get allMatchTokens {
    final tokens = <String>{...matchTokens, localizedLabel.toLowerCase()};
    final en = _enMatchLabels[slug];
    if (en != null) tokens.add(en.toLowerCase());
    final uk = _ukMatchLabels[slug];
    if (uk != null) tokens.add(uk.toLowerCase());
    return tokens;
  }
}

const _enMatchLabels = {
  'milk': 'Milk',
  'gluten': 'Gluten',
  'soybeans': 'Soybeans',
  'eggs': 'Eggs',
  'tree_nuts': 'Tree nuts',
  'peanuts': 'Peanuts',
  'mustard': 'Mustard',
  'fish': 'Fish',
  'celery': 'Celery',
  'sesame_seeds': 'Sesame seeds',
  'crustaceans': 'Crustaceans',
  'molluscs': 'Molluscs',
  'lupin': 'Lupin',
  'sulfites': 'Sulfites',
};

const _ukMatchLabels = {
  'milk': 'Молоко',
  'gluten': 'Глютен',
  'soybeans': 'Соя',
  'eggs': 'Яйця',
  'tree_nuts': 'Горіхи',
  'peanuts': 'Арахіс',
  'mustard': 'Гірчиця',
  'fish': 'Риба',
  'celery': 'Селера',
  'sesame_seeds': 'Кунжут',
  'crustaceans': 'Ракоподібні',
  'molluscs': 'Молюски',
  'lupin': 'Люпин',
  'sulfites': 'Сульфіти',
};
