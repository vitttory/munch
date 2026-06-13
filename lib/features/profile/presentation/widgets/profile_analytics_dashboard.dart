import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_styles.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../../shared/money/app_currency.dart';
import '../../../../shared/money/money_format.dart';
import '../../../inventory/domain/product_category.dart';
import 'analytics_chart_scale.dart';
import '../../domain/analytics.dart';

enum AnalyticsViewPeriod { month, allTime }

String _formatKg(double kg) {
  if (kg == kg.roundToDouble()) return kg.round().toString();
  return kg.toStringAsFixed(1);
}

DateTime _parseMonth(String key) {
  final parts = key.split('-');
  if (parts.length != 2) return DateTime.now();
  return DateTime(int.parse(parts[0]), int.parse(parts[1]));
}

class ProfileAnalyticsDashboard extends StatefulWidget {
  const ProfileAnalyticsDashboard({
    required this.analytics,
    required this.currency,
    required this.fxRate,
    super.key,
  });

  final UserAnalytics analytics;
  final AppCurrency currency;
  final double fxRate;

  @override
  State<ProfileAnalyticsDashboard> createState() =>
      _ProfileAnalyticsDashboardState();
}

class _ProfileAnalyticsDashboardState extends State<ProfileAnalyticsDashboard> {
  AnalyticsViewPeriod _period = AnalyticsViewPeriod.month;

  UserAnalytics get analytics => widget.analytics;
  AppCurrency get currency => widget.currency;
  double get fxRate => widget.fxRate;

  /// Product/event totals from API — already in the user's currency.
  String _productMoney(double amount) => MoneyFormat.formatProductCompact(
        amount,
        currency,
        usdToUahRate: fxRate,
      );

  String _co2(double kg) => LocaleKeys.profile_co2Kg.tr(
        namedArgs: {'amount': _formatKg(kg)},
      );

  double get _wasted => _period == AnalyticsViewPeriod.month
      ? analytics.thisMonth.moneyWastedUsd
      : analytics.allTime.moneyWastedUsd;

  double get _saved => _period == AnalyticsViewPeriod.month
      ? analytics.thisMonth.moneySavedUsd
      : analytics.allTime.moneySavedUsd;

  double get _co2Waste => _period == AnalyticsViewPeriod.month
      ? analytics.thisMonth.co2FromWasteKg
      : analytics.allTime.co2FromWasteKg;

  double get _co2Avoided => _period == AnalyticsViewPeriod.month
      ? analytics.thisMonth.co2AvoidedKg
      : analytics.allTime.co2AvoidedKg;

  double get _savingsRate => analyticsSavingsRate(_saved, _wasted);

  String get _netImpact => _productMoney(_saved - _wasted);

  String get _netSubtitle => _period == AnalyticsViewPeriod.month
      ? LocaleKeys.profile_netImpactMonthDesc.tr()
      : LocaleKeys.profile_netImpactDesc.tr();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showAllTimeExtras = _period == AnalyticsViewPeriod.allTime;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PeriodToggle(
          period: _period,
          onChanged: (p) => setState(() => _period = p),
        ),
        const SizedBox(height: belowMediumIndent),
        _HeroImpactCard(
          netImpact: _netImpact,
          savingsRate: _savingsRate,
          subtitle: _netSubtitle,
        ),
        const SizedBox(height: belowMediumIndent),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.delete_outline_rounded,
                color: AppColors.danger,
                label: LocaleKeys.profile_moneyWasted.tr(),
                value: _productMoney(_wasted),
              ),
            ),
            const SizedBox(width: belowLowIndent),
            Expanded(
              child: _MetricTile(
                icon: Icons.savings_outlined,
                color: AppColors.success,
                label: LocaleKeys.profile_moneySaved.tr(),
                value: _productMoney(_saved),
              ),
            ),
          ],
        ),
        const SizedBox(height: belowLowIndent),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.cloud_outlined,
                color: AppColors.warning,
                label: LocaleKeys.profile_co2FromWaste.tr(),
                value: _co2(_co2Waste),
              ),
            ),
            const SizedBox(width: belowLowIndent),
            Expanded(
              child: _MetricTile(
                icon: Icons.eco_outlined,
                color: AppColors.primary,
                label: LocaleKeys.profile_co2Avoided.tr(),
                value: _co2(_co2Avoided),
              ),
            ),
          ],
        ),
        if (analytics.atRisk.productsCount > 0) ...[
          const SizedBox(height: belowMediumIndent),
          _AtRiskCard(
            count: analytics.atRisk.productsCount,
            value: _productMoney(analytics.atRisk.valueUsd),
          ),
        ],
        const SizedBox(height: highIndent),
        _SectionTitle(
          LocaleKeys.profile_wasteVsSaved.tr(
            namedArgs: {'months': '${analytics.periodMonths}'},
          ),
        ),
        const SizedBox(height: belowLowIndent),
        _ChartLegendRow(),
        const SizedBox(height: belowLowIndent),
        SizedBox(
          height: 220,
          child: _WasteSavedTrendChart(
            monthly: analytics.monthly,
            currency: currency,
            fxRate: fxRate,
          ),
        ),
        const SizedBox(height: highIndent),
        Text(
          LocaleKeys.profile_co2ImpactOverTime.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: belowLowIndent),
        SizedBox(
          height: 200,
          child: _Co2TrendChart(monthly: analytics.monthly),
        ),
        if (showAllTimeExtras && analytics.topWastedCategories.isNotEmpty) ...[
          const SizedBox(height: highIndent),
          _SectionTitle(LocaleKeys.profile_topWasteCategories.tr()),
          const SizedBox(height: belowLowIndent),
          _CategoryWasteChart(
            categories: analytics.topWastedCategories,
            currency: currency,
            fxRate: fxRate,
          ),
        ],
        const SizedBox(height: extremelyHighIndent),
      ],
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({
    required this.period,
    required this.onChanged,
  });

  final AnalyticsViewPeriod period;
  final ValueChanged<AnalyticsViewPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PeriodChip(
              label: LocaleKeys.profile_periodMonth.tr(),
              selected: period == AnalyticsViewPeriod.month,
              onTap: () => onChanged(AnalyticsViewPeriod.month),
            ),
          ),
          Expanded(
            child: _PeriodChip(
              label: LocaleKeys.profile_periodAllTime.tr(),
              selected: period == AnalyticsViewPeriod.allTime,
              onTap: () => onChanged(AnalyticsViewPeriod.allTime),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primary
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroImpactCard extends StatelessWidget {
  const _HeroImpactCard({
    required this.netImpact,
    required this.savingsRate,
    required this.subtitle,
  });

  final String netImpact;
  final double savingsRate;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(middleIndent),
      decoration: BoxDecoration(
        borderRadius: AppStyles.cardBorderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.92),
            AppColors.primaryDark.withValues(alpha: 0.98),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.profile_netImpact.tr(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  netImpact,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: lowIndent),
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 30,
                    startDegreeOffset: -90,
                    sections: [
                      PieChartSectionData(
                        value: savingsRate.clamp(0, 100),
                        color: Colors.white,
                        radius: 10,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: (100 - savingsRate).clamp(0, 100),
                        color: Colors.white.withValues(alpha: 0.22),
                        radius: 10,
                        showTitle: false,
                      ),
                    ],
                  ),
                  duration: const Duration(milliseconds: 600),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${savingsRate.round()}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      LocaleKeys.profile_savingsRate.tr(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(lowIndent),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _AtRiskCard extends StatelessWidget {
  const _AtRiskCard({required this.count, required this.value});

  final int count;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(lowIndent),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.profile_atRisk.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  LocaleKeys.profile_atRiskDesc.tr(
                    namedArgs: {'count': '$count', 'value': value},
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
    );
  }
}

class _ChartLegendRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _LegendDot(color: AppColors.danger, label: LocaleKeys.profile_wasted.tr()),
        const SizedBox(width: 16),
        _LegendDot(color: AppColors.success, label: LocaleKeys.profile_saved.tr()),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _WasteSavedTrendChart extends StatelessWidget {
  const _WasteSavedTrendChart({
    required this.monthly,
    required this.currency,
    required this.fxRate,
  });

  final List<AnalyticsMonthPoint> monthly;
  final AppCurrency currency;
  final double fxRate;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final outline = Theme.of(context).colorScheme.outlineVariant;

    final wasted = <FlSpot>[];
    final saved = <FlSpot>[];

    for (var i = 0; i < monthly.length; i++) {
      wasted.add(FlSpot(i.toDouble(), monthly[i].moneyWastedUsd));
      saved.add(FlSpot(i.toDouble(), monthly[i].moneySavedUsd));
    }

    final scale = AnalyticsChartScale.forValues([
      ...wasted.map((s) => s.y),
      ...saved.map((s) => s.y),
    ]);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (monthly.length - 1).toDouble().clamp(0, 5),
        minY: 0,
        maxY: scale.maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: outline.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 52,
              interval: scale.interval,
              getTitlesWidget: (value, meta) {
                if (!scale.shouldShowLabel(value)) {
                  return const SizedBox.shrink();
                }
                return Text(
                  MoneyFormat.formatProductCompact(
                    value,
                    currency,
                    usdToUahRate: fxRate,
                  ),
                  style: TextStyle(color: muted, fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= monthly.length) return const SizedBox.shrink();
                final label = DateFormat.MMM(
                  context.locale.toString(),
                ).format(_parseMonth(monthly[i].month));
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    label,
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: wasted,
            isCurved: false,
            preventCurveOverShooting: true,
            color: AppColors.danger,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.danger.withValues(alpha: 0.12),
            ),
          ),
          LineChartBarData(
            spots: saved,
            isCurved: false,
            preventCurveOverShooting: true,
            color: AppColors.success,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.success.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 450),
    );
  }
}

class _Co2TrendChart extends StatelessWidget {
  const _Co2TrendChart({required this.monthly});

  final List<AnalyticsMonthPoint> monthly;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final outline = Theme.of(context).colorScheme.outlineVariant;

    final spots = <FlSpot>[];
    for (var i = 0; i < monthly.length; i++) {
      spots.add(FlSpot(i.toDouble(), monthly[i].co2WasteKg));
    }

    final scale = AnalyticsChartScale.forValues(spots.map((s) => s.y));

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (monthly.length - 1).toDouble().clamp(0, 5),
        minY: 0,
        maxY: scale.maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: outline.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: scale.interval,
              getTitlesWidget: (value, meta) {
                if (!scale.shouldShowLabel(value)) {
                  return const SizedBox.shrink();
                }
                return Text(
                  _formatKg(value),
                  style: TextStyle(color: muted, fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= monthly.length) return const SizedBox.shrink();
                final label = DateFormat.MMM(
                  context.locale.toString(),
                ).format(_parseMonth(monthly[i].month));
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(label, style: TextStyle(color: muted, fontSize: 11)),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            preventCurveOverShooting: true,
            color: AppColors.warning,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.warning.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 450),
    );
  }
}

class _CategoryWasteChart extends StatelessWidget {
  const _CategoryWasteChart({
    required this.categories,
    required this.currency,
    required this.fxRate,
  });

  final List<CategoryWaste> categories;
  final AppCurrency currency;
  final double fxRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxUsd = categories
        .map((c) => c.moneyWastedUsd)
        .fold(0.0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(lowIndent),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var i = 0; i < categories.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _CategoryBar(
              label: productCategoryLabel(categories[i].category),
              amount: MoneyFormat.formatProductCompact(
                categories[i].moneyWastedUsd,
                currency,
                usdToUahRate: fxRate,
              ),
              fraction: maxUsd <= 0 ? 0 : categories[i].moneyWastedUsd / maxUsd,
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.label,
    required this.amount,
    required this.fraction,
  });

  final String label;
  final String amount;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              amount,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.05, 1),
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: AppColors.danger.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }
}
