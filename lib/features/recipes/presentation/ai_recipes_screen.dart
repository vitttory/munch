import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../inventory/presentation/providers.dart';
import '../../inventory/domain/product.dart';
import '../domain/pantry_products.dart';
import '../../../shared/network/app_exception.dart';
import '../data/providers.dart';
import '../data/recipes_data.dart';
import '../data/saved_recipes_controller.dart';
import '../../../shared/widgets/munch_animated_progress_loader.dart';
import 'widgets/recipe_swipe_card.dart';

enum _AiPhase { setup, generating, results, emptyPantry, error }

@RoutePage()
class AiRecipesScreen extends ConsumerStatefulWidget {
  const AiRecipesScreen({super.key});

  @override
  ConsumerState<AiRecipesScreen> createState() => _AiRecipesScreenState();
}

class _AiRecipesScreenState extends ConsumerState<AiRecipesScreen> {
  _AiPhase _phase = _AiPhase.setup;
  List<RecipeItem> _suggestions = [];
  final CardSwiperController _swiperController = CardSwiperController();
  bool _finished = false;
  String? _errorMessage;
  bool _considerAllergens = true;

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final allProducts = ref.read(inventoryProductsControllerProvider) ?? [];
    final pantry = freshPantryProducts(allProducts);
    if (pantry.isEmpty) {
      setState(() => _phase = _AiPhase.emptyPantry);
      return;
    }

    setState(() {
      _phase = _AiPhase.generating;
      _errorMessage = null;
    });

    try {
      final locale = context.locale.languageCode;
      final suggestions = await ref
          .read(recipeRepositoryProvider)
          .generateFromPantry(
            locale: locale,
            considerAllergens: _considerAllergens,
          );

      if (!mounted) return;

      setState(() {
        _suggestions = suggestions;
        _finished = false;
        _phase = suggestions.isEmpty ? _AiPhase.emptyPantry : _AiPhase.results;
      });
    } catch (e) {
      if (!mounted) return;
      final message = e is AppException ? e.message : e.toString();
      setState(() {
        _errorMessage = message;
        _phase = _AiPhase.error;
      });
    }
  }

  void _onSwipe(int index, CardSwiperDirection direction) {
    final recipe = _suggestions[index];
    if (direction == CardSwiperDirection.right) {
      ref.read(savedRecipesProvider.notifier).add(recipe);
    }
  }
  @override
  Widget build(BuildContext context) {
    final products = ref.watch(inventoryProductsControllerProvider);
    final allPantry = products ?? [];
    final pantry = freshPantryProducts(allPantry);
    final expiredCount = expiredPantryCount(allPantry);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Text(LocaleKeys.recipes_aiChef.tr()),
        centerTitle: true,
      ),
      body: switch (_phase) {
        _AiPhase.setup => _SetupBody(
            pantry: pantry,
            expiredCount: expiredCount,
            isLoading: products == null,
            considerAllergens: _considerAllergens,
            onConsiderAllergensChanged: (value) =>
                setState(() => _considerAllergens = value),
            onGenerate: _generate,
          ),
        _AiPhase.generating => MunchAnimatedProgressLoader(
            title: LocaleKeys.recipes_aiGenerating.tr(),
            subtitle: LocaleKeys.recipes_aiGeneratingDesc.tr(),
          ),
        _AiPhase.emptyPantry => _EmptyPantryBody(
            allExpired: allPantry.isNotEmpty && pantry.isEmpty,
            onBack: () => setState(() => _phase = _AiPhase.setup),
          ),
        _AiPhase.error => _ErrorBody(
            message: _errorMessage ?? LocaleKeys.recipes_generateFailed.tr(),
            onRetry: () => setState(() => _phase = _AiPhase.setup),
          ),
        _AiPhase.results => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  middleIndent,
                  belowLowIndent,
                  middleIndent,
                  0,
                ),
                child: Text(
                  LocaleKeys.recipes_swipeLeftRight.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: _finished || _suggestions.isEmpty
                    ? _ResultsDoneBody(
                        onBack: () => context.router.maybePop(),
                        onRegenerate: () {
                          setState(() {
                            _phase = _AiPhase.setup;
                            _suggestions = [];
                          });
                        },
                      )
                    : CardSwiper(
                        controller: _swiperController,
                        cards: _suggestions
                            .map(
                              (recipe) => RecipeSwipeCard(
                                recipe: recipe,
                                onTap: () => context.router.push(
                                  RecipeDetailRoute(recipe: recipe),
                                ),
                              ),
                            )
                            .toList(),
                        onSwipe: _onSwipe,
                        onEnd: () => setState(() => _finished = true),
                        isVerticalSwipingEnabled: false,
                        isLoop: false,
                        numberOfCardsDisplayed: _suggestions.length.clamp(1, 3),
                        padding: const EdgeInsets.symmetric(
                          horizontal: middleIndent,
                          vertical: lowIndent,
                        ),
                        threshold: 80,
                      ),
              ),
              if (!_finished && _suggestions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    highIndent,
                    0,
                    highIndent,
                    middleIndent,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SwipeActionButton(
                        icon: Icons.close_rounded,
                        color: AppColors.danger,
                        onPressed: () => _swiperController.swipeLeft(),
                      ),
                      const SizedBox(width: highIndent),
                      SwipeActionButton(
                        icon: Icons.bookmark_rounded,
                        color: AppColors.success,
                        onPressed: () => _swiperController.swipeRight(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      },
    );
  }
}

class _SetupBody extends StatelessWidget {
  const _SetupBody({
    required this.pantry,
    required this.expiredCount,
    required this.isLoading,
    required this.considerAllergens,
    required this.onConsiderAllergensChanged,
    required this.onGenerate,
  });

  final List<Product> pantry;
  final int expiredCount;
  final bool isLoading;
  final bool considerAllergens;
  final ValueChanged<bool> onConsiderAllergensChanged;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(middleIndent),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              LocaleKeys.recipes_aiSetupTitle.tr(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: belowLowIndent),
            Text(
              LocaleKeys.recipes_aiSetupDesc.tr(),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: belowHighIndent),
            if (expiredCount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: belowLowIndent),
                child: Text(
                  LocaleKeys.recipes_expiredExcluded.tr(
                    namedArgs: {'count': expiredCount.toString()},
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.warning,
                    height: 1.35,
                  ),
                ),
              ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(
                LocaleKeys.recipes_considerAllergens.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                LocaleKeys.recipes_considerAllergensDesc.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              value: considerAllergens,
              onChanged: isLoading ? null : onConsiderAllergensChanged,
            ),
            const SizedBox(height: belowLowIndent),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : pantry.isEmpty
                      ? _PantryHintCard(
                          icon: Icons.kitchen_outlined,
                          text: expiredCount > 0
                              ? LocaleKeys.recipes_noFreshProductsDesc.tr()
                              : LocaleKeys.recipes_pantryEmptyHint.tr(),
                        )
                      : SingleChildScrollView(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final product in pantry)
                                Chip(
                                  avatar: Icon(
                                    Icons.inventory_2_outlined,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                  label: Text(product.name),
                                  side: BorderSide(
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
            ),
            const SizedBox(height: lowIndent),
            FilledButton.icon(
              onPressed: isLoading || pantry.isEmpty ? null : onGenerate,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(LocaleKeys.recipes_generateFromPantry.tr()),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPantryBody extends StatelessWidget {
  const _EmptyPantryBody({required this.allExpired, required this.onBack});

  final bool allExpired;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
  final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(middleIndent),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.kitchen_outlined,
              size: 72,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: lowIndent),
            Text(
              allExpired
                  ? LocaleKeys.recipes_noFreshProductsTitle.tr()
                  : LocaleKeys.recipes_pantryEmptyTitle.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: belowLowIndent),
            Text(
              allExpired
                  ? LocaleKeys.recipes_noFreshProductsDesc.tr()
                  : LocaleKeys.recipes_pantryEmptyDesc.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: belowHighIndent),
            FilledButton(
              onPressed: onBack,
              child: Text(LocaleKeys.recipes_backToRecipes.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsDoneBody extends StatelessWidget {
  const _ResultsDoneBody({
    required this.onBack,
    required this.onRegenerate,
  });

  final VoidCallback onBack;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(middleIndent),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 64,
            color: AppColors.success.withValues(alpha: 0.85),
          ),
          const SizedBox(height: lowIndent),
          Text(
            LocaleKeys.recipes_noMoreRecipes.tr(),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: belowLowIndent),
          Text(
            LocaleKeys.recipes_addMoreIngredients.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: belowHighIndent),
          FilledButton(onPressed: onRegenerate, child: Text(LocaleKeys.recipes_generateAgain.tr())),
          const SizedBox(height: belowLowIndent),
          TextButton(onPressed: onBack, child: Text(LocaleKeys.recipes_backToRecipes.tr())),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(middleIndent),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: theme.colorScheme.error.withValues(alpha: 0.85),
            ),
            const SizedBox(height: lowIndent),
            Text(
              LocaleKeys.recipes_generateFailed.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: belowLowIndent),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: belowHighIndent),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onRetry,
                child: Text(LocaleKeys.recipes_generateAgain.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PantryHintCard extends StatelessWidget {
  const _PantryHintCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(middleIndent),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: AppStyles.cardBorderRadius,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: belowLowIndent),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
