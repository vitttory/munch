import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../data/recipes_data.dart';
import '../../domain/recipe_source.dart';

class RecipeCoverCard extends StatelessWidget {
  const RecipeCoverCard({
    required this.recipe,
    required this.onTap,
    this.onRemove,
    super.key,
  });

  final RecipeItem recipe;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final complexity = normalizeRecipeComplexity(recipe.complexity);
    final complexityColor = _complexityColor(context, complexity);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: Color(recipeCoverColor(recipe))),
                    Center(
                      child: Icon(
                        iconForRecipe(recipe.iconName),
                        size: 40,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _SourceChip(
                        label: recipe.source == RecipeSource.manual
                            ? LocaleKeys.recipes_yours.tr()
                            : LocaleKeys.recipes_aiBadge.tr(),
                        isManual: recipe.source == RecipeSource.manual,
                      ),
                    ),
                    if (onRemove != null)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          onPressed: onRemove,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          recipe.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              recipe.prepTime,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          _ComplexityChip(
                            label: _complexityLabel(complexity),
                            color: complexityColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _complexityLabel(String complexity) {
    switch (complexity) {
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

  Color _complexityColor(BuildContext context, String complexity) {
    switch (complexity) {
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
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({
    required this.label,
    required this.isManual,
  });

  final String label;
  final bool isManual;

  @override
  Widget build(BuildContext context) {
    final bg = isManual
        ? Colors.black.withValues(alpha: 0.55)
        : AppColors.primary.withValues(alpha: 0.92);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ComplexityChip extends StatelessWidget {
  const _ComplexityChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
      ),
    );
  }
}
