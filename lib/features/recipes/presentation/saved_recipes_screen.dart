import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../data/saved_recipes_controller.dart';
import 'widgets/recipe_cover_card.dart';
import 'widgets/saved_recipes_empty_state.dart';

@RoutePage()
class SavedRecipesScreen extends ConsumerStatefulWidget {
  const SavedRecipesScreen({super.key});

  @override
  ConsumerState<SavedRecipesScreen> createState() => _SavedRecipesScreenState();
}

class _SavedRecipesScreenState extends ConsumerState<SavedRecipesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedRecipes = ref.watch(savedRecipesProvider);

    if (savedRecipes == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.router.maybePop(),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: savedRecipes.isEmpty
          ? CustomScrollView(
              slivers: [
                _buildAppBar(context, count: 0),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: SavedRecipesEmptyState(
                    onGenerate: () =>
                        context.router.replace(const AiRecipesRoute()),
                  ),
                ),
              ],
            )
          : CustomScrollView(
              slivers: [
                _buildAppBar(context, count: savedRecipes.length),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    middleIndent,
                    0,
                    middleIndent,
                    extremelyHighIndent,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: lowIndent,
                          crossAxisSpacing: lowIndent,
                          childAspectRatio: 0.72,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final recipe = savedRecipes[index];
                      final delay = (index * 0.08).clamp(0.0, 0.6);
                      final animation = CurvedAnimation(
                        parent: _enter,
                        curve: Interval(
                          delay,
                          (delay + 0.35).clamp(0.0, 1.0),
                          curve: Curves.easeOutCubic,
                        ),
                      );

                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.08),
                            end: Offset.zero,
                          ).animate(animation),
                          child: RecipeCoverCard(
                            recipe: recipe,
                            onTap: () => context.router.push(
                              RecipeDetailRoute(recipe: recipe),
                            ),
                            onRemove: () {
                              ref
                                  .read(savedRecipesProvider.notifier)
                                  .remove(recipe.id);
                            },
                          ),
                        ),
                      );
                    }, childCount: savedRecipes.length),
                  ),
                ),
              ],
            ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, {required int count}) {
    final theme = Theme.of(context);
    final title = LocaleKeys.recipes_mySavedRecipes.tr();
    final subtitle = count == 0
        ? LocaleKeys.recipes_savedEmptySubtitle.tr()
        : _savedCountLabel(count);

    return SliverAppBar(
      pinned: true,
      expandedHeight: kToolbarHeight * 2,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.router.maybePop(),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          const expandedHeight = 168.0;
          final expandRatio =
              ((constraints.maxHeight - kToolbarHeight) /
                      (expandedHeight - kToolbarHeight))
                  .clamp(0.0, 1.0);

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.18),
                  theme.colorScheme.surface,
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  middleIndent,
                  kToolbarHeight,
                  middleIndent,
                  20,
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Opacity(
                    opacity: expandRatio,
                    child: Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _savedCountLabel(int count) {
    if (count == 1) {
      return LocaleKeys.recipes_recipesSaved.tr(
        namedArgs: {'count': count.toString()},
      );
    }
    return LocaleKeys.recipes_recipesSavedPlural.tr(
      namedArgs: {'count': count.toString()},
    );
  }
}
