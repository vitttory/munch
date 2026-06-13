import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../inventory/presentation/providers.dart';
import '../data/saved_recipes_controller.dart';
import 'widgets/recipes_hub_hero.dart';

@RoutePage()
class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedRecipes = ref.watch(savedRecipesProvider);
    final savedCount = savedRecipes?.length ?? 0;
    final pantryCount = ref.watch(inventoryProductsControllerProvider)?.length ?? 0;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  middleIndent,
                  middleIndent,
                  middleIndent,
                  lowIndent,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const RecipesHubHero(),
                    const SizedBox(height: belowLowIndent),
                    Text(
                      LocaleKeys.recipes_title.tr(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: halfOfLowestIndent),
                    Text(
                      LocaleKeys.recipes_subtitle.tr(),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                middleIndent,
                belowLowIndent,
                middleIndent,
                extremelyHighIndent,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _PrimaryActionCard(
                    title: LocaleKeys.recipes_aiChef.tr(),
                    subtitle: LocaleKeys.recipes_aiChefDesc.tr(),
                    badge: pantryCount == 0
                        ? LocaleKeys.recipes_pantryEmptyBadge.tr()
                        : LocaleKeys.recipes_pantryItems.tr(
                            namedArgs: {'count': '$pantryCount'},
                          ),
                    icon: Icons.auto_awesome_rounded,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withValues(alpha: 0.78),
                      ],
                    ),
                    onTap: () => context.router.push(const AiRecipesRoute()),
                  ),
                  const SizedBox(height: lowIndent),
                  Row(
                    children: [
                      Expanded(
                        child: _SecondaryActionCard(
                          title: LocaleKeys.recipes_mySavedRecipes.tr(),
                          subtitle: savedCount == 0
                              ? LocaleKeys.recipes_savedEmptyShort.tr()
                              : _savedCountLabel(savedCount),
                          icon: Icons.menu_book_rounded,
                          color: AppColors.primary,
                          onTap: () =>
                              context.router.push(const SavedRecipesRoute()),
                        ),
                      ),
                      const SizedBox(width: lowIndent),
                      Expanded(
                        child: _SecondaryActionCard(
                          title: LocaleKeys.recipes_addYourRecipe.tr(),
                          subtitle: LocaleKeys.recipes_addYourRecipeShort.tr(),
                          icon: Icons.edit_note_rounded,
                          color: AppColors.success,
                          onTap: () => context.router.push(AddRecipeRoute()),
                        ),
                      ),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        ),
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

class _PrimaryActionCard extends StatelessWidget {
  const _PrimaryActionCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppStyles.cardBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: AppStyles.cardBorderRadius,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(middleIndent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: belowHighIndent),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: halfOfLowestIndent),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: belowLowIndent),
                Row(
                  children: [
                    Text(
                      LocaleKeys.recipes_generateFromPantry.tr(),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryActionCard extends StatelessWidget {
  const _SecondaryActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.colorScheme.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(lowIndent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: belowLowIndent),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
