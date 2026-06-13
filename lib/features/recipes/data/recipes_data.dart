import 'package:flutter/material.dart';

import '../domain/recipe_source.dart';

/// Shared icon mapping for recipe types.
IconData iconForRecipe(String name) {
  switch (name) {
    case 'ramen':
      return Icons.ramen_dining_rounded;
    case 'rice':
      return Icons.rice_bowl_rounded;
    case 'salad':
      return Icons.food_bank_rounded;
    case 'taco':
      return Icons.lunch_dining_rounded;
    case 'soup':
      return Icons.soup_kitchen_rounded;
    case 'manual':
      return Icons.menu_book_rounded;
    default:
      return Icons.restaurant_rounded;
  }
}

const _recipeCoverPalette = [
  0xFFFF8A65,
  0xFF81C784,
  0xFF4DD0E1,
  0xFFFFB74D,
  0xFFBA68C8,
  0xFF64B5F6,
  0xFF4DB6AC,
  0xFFA1887F,
];

/// Stable cover color per recipe (avoids all-purple when icon is unknown).
int recipeCoverColor(RecipeItem recipe) =>
    recipeCoverColorFromSeed(recipe.id, recipe.iconName);

int recipeCoverColorFromSeed(String id, String iconName) {
  final icon = iconName.toLowerCase();
  switch (icon) {
    case 'ramen':
      return 0xFFFF8A65;
    case 'rice':
      return 0xFF81C784;
    case 'salad':
      return 0xFF4DD0E1;
    case 'taco':
      return 0xFFFFB74D;
    case 'soup':
      return 0xFFBA68C8;
    default:
      final index = id.hashCode.abs() % _recipeCoverPalette.length;
      return _recipeCoverPalette[index];
  }
}

/// LLM may return localized complexity; normalize to easy/medium/hard.
String normalizeRecipeComplexity(String raw) {
  switch (raw.toLowerCase().trim()) {
    case 'easy':
    case 'легко':
    case 'легка':
      return 'easy';
    case 'medium':
    case 'середньо':
    case 'середня':
      return 'medium';
    case 'hard':
    case 'складно':
    case 'важко':
      return 'hard';
    default:
      return 'medium';
  }
}

class RecipeItem {
  const RecipeItem({
    required this.id,
    required this.title,
    required this.prepTime,
    required this.ingredientBadges,
    required this.moneySaved,
    required this.colorValue,
    required this.complexity,
    required this.iconName,
    required this.steps,
    this.source = RecipeSource.ai,
  });

  final String id;
  final String title;
  final String prepTime;
  final List<String> ingredientBadges;
  final double moneySaved;
  final int colorValue;
  final String complexity;
  final String iconName;
  final List<String> steps;
  final RecipeSource source;

  factory RecipeItem.manual({
    required String title,
    required List<String> ingredientBadges,
    required List<String> steps,
    String prepTime = '30 min',
    String complexity = 'easy',
  }) {
    final id = 'manual_${DateTime.now().millisecondsSinceEpoch}';
    return RecipeItem(
      id: id,
      title: title,
      prepTime: prepTime,
      ingredientBadges: ingredientBadges,
      moneySaved: 0,
      colorValue: recipeCoverColorFromSeed(id, 'manual'),
      complexity: complexity,
      iconName: 'manual',
      steps: steps,
      source: RecipeSource.manual,
    );
  }
}

const mockRecipes = [
  RecipeItem(
    id: '1',
    title: 'Carbonara Pasta',
    prepTime: '25 min',
    ingredientBadges: ['Eggs', 'Bacon', 'Cheese'],
    moneySaved: 12,
    colorValue: 0xFFFF8A65,
    complexity: 'easy',
    iconName: 'ramen',
    steps: ['Boil pasta', 'Fry bacon', 'Mix egg & cheese', 'Combine all'],
  ),
  RecipeItem(
    id: '2',
    title: 'Chicken Stir Fry',
    prepTime: '20 min',
    ingredientBadges: ['Chicken', 'Bell Pepper', 'Rice'],
    moneySaved: 18,
    colorValue: 0xFF81C784,
    complexity: 'easy',
    iconName: 'rice',
    steps: [
      'Slice chicken & veggies',
      'Stir-fry chicken',
      'Add vegetables',
      'Serve with rice',
    ],
  ),
  RecipeItem(
    id: '3',
    title: 'Greek Salad',
    prepTime: '15 min',
    ingredientBadges: ['Tomatoes', 'Cucumber', 'Feta'],
    moneySaved: 8,
    colorValue: 0xFF4DD0E1,
    complexity: 'easy',
    iconName: 'salad',
    steps: ['Chop vegetables', 'Add olives & feta', 'Dress with olive oil'],
  ),
  RecipeItem(
    id: '4',
    title: 'Beef Tacos',
    prepTime: '30 min',
    ingredientBadges: ['Ground Beef', 'Tortillas', 'Salsa'],
    moneySaved: 15,
    colorValue: 0xFFFFB74D,
    complexity: 'medium',
    iconName: 'taco',
    steps: [
      'Brown ground beef',
      'Season with spices',
      'Warm tortillas',
      'Assemble tacos',
    ],
  ),
  RecipeItem(
    id: '5',
    title: 'Mushroom Risotto',
    prepTime: '40 min',
    ingredientBadges: ['Rice', 'Mushrooms', 'Parmesan'],
    moneySaved: 22,
    colorValue: 0xFFBA68C8,
    complexity: 'hard',
    iconName: 'soup',
    steps: [
      'Sauté mushrooms',
      'Toast rice',
      'Add broth gradually',
      'Stir until creamy',
      'Finish with parmesan',
    ],
  ),
];
