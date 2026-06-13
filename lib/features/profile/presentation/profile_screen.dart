import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../shared/money/app_currency.dart';
import '../../../shared/money/currency_provider.dart';
import '../../../shared/money/exchange_rate_provider.dart';
import 'analytics_controller.dart';
import 'analytics_state.dart';
import 'widgets/profile_analytics_dashboard.dart';

@RoutePage()
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(analyticsControllerProvider);
    final currency = ref.watch(appCurrencyProvider);
    final fxRate = readUsdUahRate(ref);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          LocaleKeys.profile_title.tr(),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                letterSpacing: -0.5,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.router.push(const SettingsRoute()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(analyticsControllerProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  middleIndent,
                  belowLowIndent,
                  middleIndent,
                  0,
                ),
                child: Text(
                  LocaleKeys.profile_subtitle.tr(),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(middleIndent),
              sliver: SliverToBoxAdapter(
                child: _AnalyticsBody(
                  state: analyticsState,
                  currency: currency,
                  fxRate: fxRate,
                  onRetry: () =>
                      ref.read(analyticsControllerProvider.notifier).refresh(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody({
    required this.state,
    required this.currency,
    required this.fxRate,
    required this.onRetry,
  });

  final AnalyticsState state;
  final AppCurrency currency;
  final double fxRate;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.data == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.error != null && state.data == null) {
      return _AnalyticsError(
        message: state.error!.isEmpty
            ? LocaleKeys.profile_loadError.tr()
            : state.error!,
        onRetry: onRetry,
      );
    }

    final data = state.data;
    if (data == null) {
      return _AnalyticsError(
        message: LocaleKeys.profile_loadError.tr(),
        onRetry: onRetry,
      );
    }

    if (!data.hasActivity) {
      return _AnalyticsEmpty(onRetry: onRetry);
    }

    return ProfileAnalyticsDashboard(
      analytics: data,
      currency: currency,
      fxRate: fxRate,
    );
  }
}

class _AnalyticsEmpty extends StatelessWidget {
  const _AnalyticsEmpty({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.insights_rounded,
              size: 44,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: middleIndent),
          Text(
            LocaleKeys.profile_emptyTitle.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          Text(
            LocaleKeys.profile_emptyDesc.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsError extends StatelessWidget {
  const _AnalyticsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: lowIndent),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: lowIndent),
          FilledButton(
            onPressed: onRetry,
            child: Text(LocaleKeys.profile_retry.tr()),
          ),
        ],
      ),
    );
  }
}
