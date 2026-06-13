import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/money/currency_provider.dart';
import '../../../shared/money/exchange_rate_provider.dart';
import '../../../shared/money/money_format.dart';
import '../data/recipes_data.dart';
import '../data/saved_recipes_controller.dart';

IconData _iconForRecipe(String name) {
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
    default:
      return Icons.restaurant_rounded;
  }
}

@RoutePage()
class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final RecipeItem recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedRecipesProvider);
    final currency = ref.watch(appCurrencyProvider);
    final fxRate = readUsdUahRate(ref);
    final canEdit = saved != null &&
        saved.any((item) => item.id == recipe.id);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: LocaleKeys.recipes_editRecipe.tr(),
              onPressed: () => context.router.push(
                AddRecipeRoute(recipe: recipe),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 200,
              color: Color(recipeCoverColor(recipe)),
              child: Center(
                child: Icon(
                  _iconForRecipe(recipe.iconName),
                  size: 80,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        recipe.prepTime,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 24),
                      _ComplexityChip(
                        complexity: normalizeRecipeComplexity(recipe.complexity),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (recipe.moneySaved > 0) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocaleKeys.recipes_saves.tr(
                              namedArgs: {
                                'amount': MoneyFormat.formatRecipeSavings(
                                  recipe.moneySaved,
                                  currency,
                                  usdToUahRate: fxRate,
                                ),
                              },
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            LocaleKeys.recipes_savesHint.tr(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ] else
                    const SizedBox(height: 16),
                  Text(
                    LocaleKeys.recipes_ingredients.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: recipe.ingredientBadges
                        .map(
                          (b) => Chip(
                            label: Text(b),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.15),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    LocaleKeys.recipes_steps.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...recipe.steps.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                '${e.key + 1}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              e.value,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplexityChip extends StatelessWidget {
  const _ComplexityChip({required this.complexity});

  final String complexity;

  Color _color(BuildContext context) {
    switch (normalizeRecipeComplexity(complexity)) {
      case 'easy':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'hard':
        return AppColors.danger;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  String _complexityText() {
    switch (normalizeRecipeComplexity(complexity)) {
      case 'easy':
        return LocaleKeys.recipes_easy.tr();
      case 'medium':
        return LocaleKeys.recipes_medium.tr();
      case 'hard':
        return LocaleKeys.recipes_hard.tr();
      default:
        return complexity;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _complexityText(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
