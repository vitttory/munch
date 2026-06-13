import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../data/recipes_data.dart';
import '../data/saved_recipes_controller.dart';
import 'widgets/recipe_swipe_card.dart';

@RoutePage()
class RecipeSwipeScreen extends ConsumerStatefulWidget {
  const RecipeSwipeScreen({super.key});

  @override
  ConsumerState<RecipeSwipeScreen> createState() => _RecipeSwipeScreenState();
}

class _RecipeSwipeScreenState extends ConsumerState<RecipeSwipeScreen> {
  final CardSwiperController _controller = CardSwiperController();
  late List<RecipeItem> _recipes;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _recipes = List.from(mockRecipes);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSwipe(int index, CardSwiperDirection direction) {
    final recipe = _recipes[index];
    if (direction == CardSwiperDirection.right) {
      ref.read(savedRecipesProvider.notifier).add(recipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Text(LocaleKeys.recipes_discover.tr()),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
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
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            Expanded(
              child: _isFinished || _recipes.isEmpty
                  ? _EmptyBody(onBack: () => context.router.maybePop())
                  : CardSwiper(
                      controller: _controller,
                      cards: _recipes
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
                      onEnd: () => setState(() => _isFinished = true),
                      isVerticalSwipingEnabled: false,
                      isLoop: false,
                      numberOfCardsDisplayed: _recipes.length.clamp(1, 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: middleIndent,
                        vertical: lowIndent,
                      ),
                      threshold: 80,
                    ),
            ),
            if (!_isFinished && _recipes.isNotEmpty)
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
                      onPressed: () => _controller.swipeLeft(),
                    ),
                    const SizedBox(width: highIndent),
                    SwipeActionButton(
                      icon: Icons.bookmark_rounded,
                      color: AppColors.success,
                      onPressed: () => _controller.swipeRight(),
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

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(highIndent),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu_rounded,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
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
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: belowHighIndent),
            FilledButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(LocaleKeys.recipes_backToRecipes.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
