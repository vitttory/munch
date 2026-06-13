import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../shared/money/app_currency.dart';
import '../../../shared/money/currency_provider.dart';
import 'providers.dart';
import '../../../generated/locale_keys.g.dart';
import '../domain/allergen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../../../shared/widgets/munch_loader.dart';

@RoutePage()
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appThemeModeProvider);
    final account = ref.watch(settingsControllerProvider);
    final allergens = ref.watch(allergensControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocaleKeys.settings_title.tr(),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(middleIndent),
        children: [
          Text(
            LocaleKeys.settings_language.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: AppStyles.cardBorderRadius,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                _ThemeOption(
                  label: LocaleKeys.settings_english.tr(),
                  icon: Icons.language_rounded,
                  isSelected: context.locale.languageCode == 'en',
                  onTap: () => context.setLocale(const Locale('en')),
                ),
                Divider(
                  height: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                _ThemeOption(
                  label: LocaleKeys.settings_ukrainian.tr(),
                  icon: Icons.language_rounded,
                  isSelected: context.locale.languageCode == 'uk',
                  onTap: () => context.setLocale(const Locale('uk')),
                ),
              ],
            ),
          ),
          const SizedBox(height: highIndent),
          Text(
            LocaleKeys.settings_appearance.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: AppStyles.cardBorderRadius,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                _ThemeOption(
                  label: LocaleKeys.settings_light.tr(),
                  icon: Icons.light_mode_rounded,
                  isSelected: themeMode == AppThemeMode.light,
                  onTap: () => ref
                      .read(appThemeModeProvider.notifier)
                      .setThemeMode(AppThemeMode.light),
                ),
                Divider(
                  height: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                _ThemeOption(
                  label: LocaleKeys.settings_dark.tr(),
                  icon: Icons.dark_mode_rounded,
                  isSelected: themeMode == AppThemeMode.dark,
                  onTap: () => ref
                      .read(appThemeModeProvider.notifier)
                      .setThemeMode(AppThemeMode.dark),
                ),
                Divider(
                  height: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                _ThemeOption(
                  label: LocaleKeys.settings_system.tr(),
                  icon: Icons.settings_brightness_rounded,
                  isSelected: themeMode == AppThemeMode.system,
                  onTap: () => ref
                      .read(appThemeModeProvider.notifier)
                      .setThemeMode(AppThemeMode.system),
                ),
              ],
            ),
          ),
          const SizedBox(height: highIndent),
          Text(
            LocaleKeys.settings_currency.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: AppStyles.cardBorderRadius,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                _ThemeOption(
                  label: LocaleKeys.settings_currencyUsd.tr(),
                  icon: Icons.attach_money_rounded,
                  isSelected: ref.watch(appCurrencyProvider) == AppCurrency.usd,
                  onTap: () async {
                    try {
                      await ref
                          .read(appCurrencyProvider.notifier)
                          .setCurrency(AppCurrency.usd);
                    } catch (_) {}
                  },
                ),
                Divider(
                  height: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                _ThemeOption(
                  label: LocaleKeys.settings_currencyUah.tr(),
                  icon: Icons.currency_exchange_rounded,
                  isSelected: ref.watch(appCurrencyProvider) == AppCurrency.uah,
                  onTap: () async {
                    try {
                      await ref
                          .read(appCurrencyProvider.notifier)
                          .setCurrency(AppCurrency.uah);
                    } catch (_) {}
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: highIndent),
          Text(
            LocaleKeys.settings_myAllergens.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: lowestIndent),
          Text(
            LocaleKeys.settings_allergensDescription.tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          if (allergens.items == null)
            const Center(child: MunchLoader())
          else
            _AllergenChips(
              allergens: allergens.items!,
              onToggle: (id) =>
                  ref.read(allergensControllerProvider.notifier).toggle(id),
            ),
          const SizedBox(height: highIndent),
          Text(
            LocaleKeys.settings_account.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: account.isLoading
                  ? null
                  : () =>
                        ref.read(settingsControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout_rounded),
              label: Text(LocaleKeys.settings_logOut.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: belowLowIndent),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: account.isLoading
                  ? null
                  : () => _confirmDeleteAccount(context, ref),
              icon: const Icon(Icons.delete_forever_rounded),
              label: Text(LocaleKeys.settings_deleteAccount.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: BorderSide(
                  color: AppColors.danger.withValues(alpha: 0.6),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          if (account.error != null) ...[
            const SizedBox(height: belowLowIndent),
            Text(
              account.error!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(LocaleKeys.settings_deleteAccountTitle.tr()),
        content: Text(LocaleKeys.settings_deleteAccountMessage.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(LocaleKeys.common_cancel.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(LocaleKeys.settings_deleteAccount.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(settingsControllerProvider.notifier).deleteAccount();
  }
}

class _AllergenChips extends StatelessWidget {
  const _AllergenChips({required this.allergens, required this.onToggle});

  final List<Allergen> allergens;
  final void Function(int id) onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Wrap(
      spacing: lowIndent,
      runSpacing: lowestIndent,
      children: allergens.map((allergen) {
        final isSelected = allergen.selected;
        return Material(
          color: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          child: InkWell(
            onTap: () => onToggle(allergen.id),
            borderRadius: BorderRadius.circular(18),
            splashColor: colorScheme.error.withValues(alpha: 0.25),
            highlightColor: colorScheme.error.withValues(alpha: 0.12),
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: lowIndent,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.errorContainer
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? colorScheme.error
                      : colorScheme.outlineVariant,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    allergen.localizedLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? colorScheme.onErrorContainer
                          : colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: isSelected
          ? Icon(
              Icons.check_rounded,
              color: Theme.of(context).colorScheme.primary,
            )
          : null,
      onTap: onTap,
    );
  }
}
