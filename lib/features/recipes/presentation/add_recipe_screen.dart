import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../data/recipes_data.dart';
import '../data/saved_recipes_controller.dart';
import '../../../shared/notifications/app_notification_controller.dart';

@RoutePage()
class AddRecipeScreen extends ConsumerStatefulWidget {
  const AddRecipeScreen({super.key, this.recipe});

  final RecipeItem? recipe;

  bool get isEditing => recipe != null;

  @override
  ConsumerState<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends ConsumerState<AddRecipeScreen> {
  final _titleController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    if (recipe != null) {
      _titleController.text = recipe.title;
      _ingredientsController.text = recipe.ingredientBadges.join('\n');
      _stepsController.text = recipe.steps.join('\n');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final ingredients = _ingredientsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final steps = _stepsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (ingredients.isEmpty || steps.isEmpty) {
      ref.notify.error(LocaleKeys.recipes_addRecipeValidation.tr());
      return;
    }

    setState(() => _submitting = true);
    try {
      final existing = widget.recipe;
      if (existing != null) {
        final updated = RecipeItem(
          id: existing.id,
          title: title,
          prepTime: existing.prepTime,
          ingredientBadges: ingredients,
          moneySaved: existing.moneySaved,
          colorValue: existing.colorValue,
          complexity: existing.complexity,
          iconName: existing.iconName,
          steps: steps,
          source: existing.source,
        );
        final saved =
            await ref.read(savedRecipesProvider.notifier).update(updated);
        if (!mounted) return;
        await context.router.replace(RecipeDetailRoute(recipe: saved));
        return;
      }

      final recipe = RecipeItem.manual(
        title: title,
        ingredientBadges: ingredients,
        steps: steps,
      );
      final saved = await ref.read(savedRecipesProvider.notifier).add(recipe);
      if (!mounted) return;
      await context.router.replace(RecipeDetailRoute(recipe: saved));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.isEditing;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Text(
          isEditing
              ? LocaleKeys.recipes_editRecipe.tr()
              : LocaleKeys.recipes_addYourRecipe.tr(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(middleIndent),
          children: [
            Text(
              isEditing
                  ? LocaleKeys.recipes_editRecipeDesc.tr()
                  : LocaleKeys.recipes_addRecipeDesc.tr(),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: belowHighIndent),
            if (!isEditing)
              _ComingSoonRow(
                items: [
                  _ComingSoonChip(
                    icon: Icons.link_rounded,
                    label: LocaleKeys.recipes_importUrl.tr(),
                  ),
                  _ComingSoonChip(
                    icon: Icons.play_circle_outline_rounded,
                    label: LocaleKeys.recipes_importVideo.tr(),
                  ),
                ],
              ),
            if (!isEditing) const SizedBox(height: belowHighIndent),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: LocaleKeys.recipes_recipeTitle.tr(),
                hintText: LocaleKeys.recipes_recipeTitleHint.tr(),
              ),
            ),
            const SizedBox(height: lowIndent),
            TextField(
              controller: _ingredientsController,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: LocaleKeys.recipes_ingredients.tr(),
                hintText: LocaleKeys.recipes_ingredientsHint.tr(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: lowIndent),
            TextField(
              controller: _stepsController,
              minLines: 5,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: LocaleKeys.recipes_steps.tr(),
                hintText: LocaleKeys.recipes_stepsHint.tr(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: belowHighIndent),
            FilledButton(
              onPressed: _submitting ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      isEditing
                          ? LocaleKeys.recipes_saveChanges.tr()
                          : LocaleKeys.recipes_saveRecipe.tr(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComingSoonRow extends StatelessWidget {
  const _ComingSoonRow({required this.items});

  final List<_ComingSoonChip> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items,
    );
  }
}

class _ComingSoonChip extends StatelessWidget {
  const _ComingSoonChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InputChip(
      avatar: Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
      label: Text(label),
      onPressed: null,
      side: BorderSide(color: theme.colorScheme.outlineVariant),
      backgroundColor: theme.colorScheme.surfaceContainerLow,
    );
  }
}
