/// Product info from Open Food Facts API (by barcode).
/// Parses all commonly available fields from the API response.
import '../../inventory/domain/product_category.dart';

class BarcodeProduct {
  const BarcodeProduct({
    required this.barcode,
    required this.name,
    this.brands,
    this.imageUrl,
    this.nutriscoreGrade,
    this.quantity,
    this.categories,
    this.allergens,
    this.genericName,
    this.productUrl,
    this.ingredientsText,
    this.traces,
    this.additives,
    this.labels,
    this.packaging,
    this.origins,
    this.manufacturingPlaces,
    this.countries,
    this.stores,
    this.purchasePlaces,
    this.cities,
    this.servingSize,
    this.mainCategory,
    this.novaGroup,
    this.ecoscoreGrade,
    this.palmOilStatus,
    this.nutriments,
  });

  final String barcode;
  final String name;
  final String? brands;
  final String? imageUrl;
  final String? nutriscoreGrade; // a, b, c, d, e
  final String? quantity;
  final String? categories;
  final List<String>? allergens;

  // General
  final String? genericName;
  final String? productUrl;

  // Ingredients & additives
  final String? ingredientsText;
  final List<String>? traces;
  final List<String>? additives;

  // Tags
  final String? labels;
  final String? packaging;
  final String? origins;
  final String? manufacturingPlaces;
  final String? countries;
  final String? stores;
  final String? purchasePlaces;
  final String? cities;

  // Serving & category
  final String? servingSize;
  final String? mainCategory;

  // Scores
  final String? novaGroup; // 1-4
  final String? ecoscoreGrade; // a-e
  final String? palmOilStatus;

  // Nutriments per 100g (key -> value string for display)
  final Map<String, String>? nutriments;

  /// Returns product allergens that match the user's saved list.
  List<String> matchingAllergens(Set<String> userAllergens) {
    if (allergens == null || allergens!.isEmpty || userAllergens.isEmpty) {
      return [];
    }
    final userLower = userAllergens.map((a) => a.toLowerCase()).toSet();
    return allergens!.where((a) {
      final al = a.toLowerCase();
      return userLower.any((u) => al.contains(u) || u.contains(al));
    }).toList();
  }

  /// Best-effort pantry category from Open Food Facts metadata.
  String inferredCategoryId() {
    final blob = '${mainCategory ?? ''} ${categories ?? ''}'.toLowerCase();
    if (blob.trim().isEmpty) return 'produce';

    for (final part in blob.split(RegExp(r'[,>/|]'))) {
      final id = normalizeProductCategoryId(part.trim());
      if (kProductCategoryIds.contains(id)) return id;
    }

    for (final id in kProductCategoryIds) {
      if (blob.contains(id.replaceAll('_', ' ')) || blob.contains(id)) {
        return id;
      }
      final label = productCategoryLabel(id).toLowerCase();
      if (label.isNotEmpty && blob.contains(label)) return id;
    }

    return 'produce';
  }

  static List<String>? _parseList(dynamic value) {
    if (value == null) return null;
    if (value is List) {
      final list = value
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
      return list.isEmpty ? null : list;
    }
    if (value is String) {
      final list = value
          .split(RegExp(r'[,;]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      return list.isEmpty ? null : list;
    }
    return null;
  }

  static List<String>? _parseTags(dynamic value) {
    if (value == null) return null;
    if (value is List) {
      final list = value
          .map((e) {
            final s = e.toString().replaceFirst(RegExp(r'^en:'), '');
            return s.replaceAll('-', ' ').trim();
          })
          .where((s) => s.isNotEmpty)
          .map(
            (s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : s,
          )
          .where((s) => s.isNotEmpty)
          .toList();
      return list.isEmpty ? null : list;
    }
    return null;
  }

  static String? _str(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static Map<String, String>? _parseNutriments(dynamic nutriments) {
    if (nutriments is! Map) return null;
    final result = <String, String>{};
    const displayKeys = {
      'energy-kcal_100g': 'Energy (kcal)',
      'energy-kj_100g': 'Energy (kJ)',
      'energy_100g': 'Energy',
      'proteins_100g': 'Proteins',
      'carbohydrates_100g': 'Carbs',
      'sugars_100g': 'Sugars',
      'fat_100g': 'Fat',
      'saturated-fat_100g': 'Saturated fat',
      'fiber_100g': 'Fiber',
      'sodium_100g': 'Sodium',
      'salt_100g': 'Salt',
      'cholesterol_100g': 'Cholesterol',
      'alcohol_100g': 'Alcohol',
      'calcium_100g': 'Calcium',
      'iron_100g': 'Iron',
      'potassium_100g': 'Potassium',
      'vitamin-c_100g': 'Vitamin C',
      'vitamin-d_100g': 'Vitamin D',
    };
    for (final key in displayKeys.keys) {
      final v = nutriments[key];
      if (v != null) {
        final num val = v is num ? v : (double.tryParse(v.toString()) ?? 0);
        String unit = 'g';
        if (key.contains('energy') ||
            key.contains('kcal') ||
            key.contains('kj')) {
          unit = key.contains('kcal') ? 'kcal' : 'kJ';
        } else if (key == 'alcohol_100g')
          unit = '%';
        result[displayKeys[key]!] =
            '${val.toStringAsFixed(val == val.roundToDouble() ? 0 : 1)}$unit';
      }
    }
    return result.isEmpty ? null : result;
  }

  factory BarcodeProduct.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    if (product == null) throw Exception('Invalid response');

    final allergensRaw =
        product['allergens']?.toString() ??
        product['allergens_from_ingredients']?.toString();
    List<String>? allergens = _parseList(allergensRaw);
    allergens ??= _parseTags(product['allergens_tags']);

    final nutrimentsRaw = product['nutriments'];
    final nutriments = _parseNutriments(nutrimentsRaw);

    return BarcodeProduct(
      barcode: (json['code'] ?? product['code'] ?? '').toString(),
      name: (product['product_name'] ?? product['product_name_en'] ?? 'Unknown')
          .toString(),
      brands: _str(product['brands']),
      imageUrl: _str(product['image_url'] ?? product['image_small_url']),
      nutriscoreGrade: _str(
        product['nutriscore_grade'] ?? product['nutrition_grade_fr'],
      ),
      quantity: _str(product['quantity']),
      categories: _str(product['categories']),
      allergens: allergens,
      genericName: _str(product['generic_name']),
      productUrl: _str(product['url']),
      ingredientsText: _str(product['ingredients_text']),
      traces:
          _parseList(product['traces']) ?? _parseTags(product['traces_tags']),
      additives:
          _parseList(product['additives']) ??
          _parseTags(product['additives_tags']),
      labels: _str(product['labels']),
      packaging: _str(product['packaging']),
      origins: _str(product['origins']),
      manufacturingPlaces: _str(product['manufacturing_places']),
      countries: _str(product['countries']),
      stores: _str(product['stores']),
      purchasePlaces: _str(product['purchase_places']),
      cities: _str(product['cities']),
      servingSize: _str(product['serving_size']),
      mainCategory: _str(product['main_category']),
      novaGroup: _str(product['nova_group']),
      ecoscoreGrade: _str(product['ecoscore_grade']),
      palmOilStatus: () {
        final fromPoil =
            product['ingredients_from_palm_oil'] ??
            product['ingredients_from_palm_oil_tags'];
        final mayPoil =
            product['ingredients_that_may_be_from_palm_oil'] ??
            product['ingredients_that_may_be_from_palm_oil_tags'];
        if (fromPoil != null &&
            (fromPoil is List
                ? fromPoil.isNotEmpty
                : fromPoil.toString().trim().isNotEmpty)) {
          return 'Contains palm oil';
        }
        if (mayPoil != null &&
            (mayPoil is List
                ? mayPoil.isNotEmpty
                : mayPoil.toString().trim().isNotEmpty)) {
          return 'May contain palm oil';
        }
        return null;
      }(),
      nutriments: nutriments,
    );
  }
}
