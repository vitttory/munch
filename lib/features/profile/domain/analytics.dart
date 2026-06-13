class UserAnalytics {
  const UserAnalytics({
    required this.periodMonths,
    required this.summary,
    required this.thisMonth,
    required this.allTime,
    required this.monthly,
    required this.topWastedCategories,
    required this.atRisk,
    required this.recipeSavingsUsd,
    required this.savedRecipesCount,
  });

  final int periodMonths;
  final AnalyticsSummary summary;
  final AnalyticsPeriodStats thisMonth;
  final AnalyticsSummary allTime;
  final List<AnalyticsMonthPoint> monthly;
  final List<CategoryWaste> topWastedCategories;
  final AtRiskInventory atRisk;
  final double recipeSavingsUsd;
  final int savedRecipesCount;

  bool get hasActivity =>
      allTime.productsConsumed > 0 ||
      allTime.productsDisposed > 0 ||
      savedRecipesCount > 0 ||
      atRisk.productsCount > 0;
}

double analyticsSavingsRate(double saved, double wasted) {
  final total = saved + wasted;
  if (total <= 0) return 0;
  return ((saved / total) * 1000).round() / 10;
}

class AnalyticsSummary {
  const AnalyticsSummary({
    required this.moneyWastedUsd,
    required this.moneySavedUsd,
    required this.productsDisposed,
    required this.productsConsumed,
    required this.expiredDisposed,
    required this.co2FromWasteKg,
    required this.co2AvoidedKg,
    required this.savingsRatePercent,
    required this.netImpactUsd,
  });

  final double moneyWastedUsd;
  final double moneySavedUsd;
  final int productsDisposed;
  final int productsConsumed;
  final int expiredDisposed;
  final double co2FromWasteKg;
  final double co2AvoidedKg;
  final double savingsRatePercent;
  final double netImpactUsd;
}

class AnalyticsPeriodStats {
  const AnalyticsPeriodStats({
    required this.moneyWastedUsd,
    required this.moneySavedUsd,
    required this.productsDisposed,
    required this.productsConsumed,
    required this.co2FromWasteKg,
    required this.co2AvoidedKg,
  });

  final double moneyWastedUsd;
  final double moneySavedUsd;
  final int productsDisposed;
  final int productsConsumed;
  final double co2FromWasteKg;
  final double co2AvoidedKg;
}

class AnalyticsMonthPoint {
  const AnalyticsMonthPoint({
    required this.month,
    required this.moneyWastedUsd,
    required this.moneySavedUsd,
    required this.co2WasteKg,
    required this.productsDisposed,
    required this.productsConsumed,
  });

  final String month;
  final double moneyWastedUsd;
  final double moneySavedUsd;
  final double co2WasteKg;
  final int productsDisposed;
  final int productsConsumed;
}

class CategoryWaste {
  const CategoryWaste({
    required this.category,
    required this.moneyWastedUsd,
    required this.count,
  });

  final String category;
  final double moneyWastedUsd;
  final int count;
}

class AtRiskInventory {
  const AtRiskInventory({
    required this.productsCount,
    required this.valueUsd,
  });

  final int productsCount;
  final double valueUsd;
}
