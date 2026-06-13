import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/analytics.dart';

part 'analytics_dto.freezed.dart';
part 'analytics_dto.g.dart';

@freezed
class AnalyticsDto with _$AnalyticsDto {
  const AnalyticsDto._();

  const factory AnalyticsDto({
    @JsonKey(name: 'period_months') @Default(6) int periodMonths,
    required AnalyticsSummaryDto summary,
    @JsonKey(name: 'this_month') required AnalyticsPeriodDto thisMonth,
    @JsonKey(name: 'all_time') required AnalyticsSummaryDto allTime,
    @Default([]) List<AnalyticsMonthDto> monthly,
    @JsonKey(name: 'top_wasted_categories')
    @Default([])
    List<CategoryWasteDto> topWastedCategories,
    @JsonKey(name: 'at_risk') required AtRiskInventoryDto atRisk,
    @JsonKey(name: 'recipe_savings_usd') @Default(0) double recipeSavingsUsd,
    @JsonKey(name: 'saved_recipes_count') @Default(0) int savedRecipesCount,
  }) = _AnalyticsDto;

  factory AnalyticsDto.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsDtoFromJson(json);

  UserAnalytics toDomain() => UserAnalytics(
        periodMonths: periodMonths,
        summary: summary.toDomain(),
        thisMonth: thisMonth.toDomain(),
        allTime: allTime.toDomain(),
        monthly: monthly.map((m) => m.toDomain()).toList(),
        topWastedCategories:
            topWastedCategories.map((c) => c.toDomain()).toList(),
        atRisk: atRisk.toDomain(),
        recipeSavingsUsd: recipeSavingsUsd,
        savedRecipesCount: savedRecipesCount,
      );
}

@freezed
class AnalyticsSummaryDto with _$AnalyticsSummaryDto {
  const AnalyticsSummaryDto._();

  const factory AnalyticsSummaryDto({
    @JsonKey(name: 'money_wasted_usd') @Default(0) double moneyWastedUsd,
    @JsonKey(name: 'money_saved_usd') @Default(0) double moneySavedUsd,
    @JsonKey(name: 'products_disposed') @Default(0) int productsDisposed,
    @JsonKey(name: 'products_consumed') @Default(0) int productsConsumed,
    @JsonKey(name: 'expired_disposed') @Default(0) int expiredDisposed,
    @JsonKey(name: 'co2_from_waste_kg') @Default(0) double co2FromWasteKg,
    @JsonKey(name: 'co2_avoided_kg') @Default(0) double co2AvoidedKg,
    @JsonKey(name: 'savings_rate_percent') @Default(0) double savingsRatePercent,
    @JsonKey(name: 'net_impact_usd') @Default(0) double netImpactUsd,
  }) = _AnalyticsSummaryDto;

  factory AnalyticsSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsSummaryDtoFromJson(json);

  AnalyticsSummary toDomain() => AnalyticsSummary(
        moneyWastedUsd: moneyWastedUsd,
        moneySavedUsd: moneySavedUsd,
        productsDisposed: productsDisposed,
        productsConsumed: productsConsumed,
        expiredDisposed: expiredDisposed,
        co2FromWasteKg: co2FromWasteKg,
        co2AvoidedKg: co2AvoidedKg,
        savingsRatePercent: savingsRatePercent,
        netImpactUsd: netImpactUsd,
      );
}

@freezed
class AnalyticsPeriodDto with _$AnalyticsPeriodDto {
  const AnalyticsPeriodDto._();

  const factory AnalyticsPeriodDto({
    @JsonKey(name: 'money_wasted_usd') @Default(0) double moneyWastedUsd,
    @JsonKey(name: 'money_saved_usd') @Default(0) double moneySavedUsd,
    @JsonKey(name: 'products_disposed') @Default(0) int productsDisposed,
    @JsonKey(name: 'products_consumed') @Default(0) int productsConsumed,
    @JsonKey(name: 'co2_from_waste_kg') @Default(0) double co2FromWasteKg,
    @JsonKey(name: 'co2_avoided_kg') @Default(0) double co2AvoidedKg,
  }) = _AnalyticsPeriodDto;

  factory AnalyticsPeriodDto.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsPeriodDtoFromJson(json);

  AnalyticsPeriodStats toDomain() => AnalyticsPeriodStats(
        moneyWastedUsd: moneyWastedUsd,
        moneySavedUsd: moneySavedUsd,
        productsDisposed: productsDisposed,
        productsConsumed: productsConsumed,
        co2FromWasteKg: co2FromWasteKg,
        co2AvoidedKg: co2AvoidedKg,
      );
}

@freezed
class AnalyticsMonthDto with _$AnalyticsMonthDto {
  const AnalyticsMonthDto._();

  const factory AnalyticsMonthDto({
    @Default('') String month,
    @JsonKey(name: 'money_wasted_usd') @Default(0) double moneyWastedUsd,
    @JsonKey(name: 'money_saved_usd') @Default(0) double moneySavedUsd,
    @JsonKey(name: 'co2_waste_kg') @Default(0) double co2WasteKg,
    @JsonKey(name: 'products_disposed') @Default(0) int productsDisposed,
    @JsonKey(name: 'products_consumed') @Default(0) int productsConsumed,
  }) = _AnalyticsMonthDto;

  factory AnalyticsMonthDto.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsMonthDtoFromJson(json);

  AnalyticsMonthPoint toDomain() => AnalyticsMonthPoint(
        month: month,
        moneyWastedUsd: moneyWastedUsd,
        moneySavedUsd: moneySavedUsd,
        co2WasteKg: co2WasteKg,
        productsDisposed: productsDisposed,
        productsConsumed: productsConsumed,
      );
}

@freezed
class CategoryWasteDto with _$CategoryWasteDto {
  const CategoryWasteDto._();

  const factory CategoryWasteDto({
    @Default('') String category,
    @JsonKey(name: 'money_wasted_usd') @Default(0) double moneyWastedUsd,
    @Default(0) int count,
  }) = _CategoryWasteDto;

  factory CategoryWasteDto.fromJson(Map<String, dynamic> json) =>
      _$CategoryWasteDtoFromJson(json);

  CategoryWaste toDomain() => CategoryWaste(
        category: category,
        moneyWastedUsd: moneyWastedUsd,
        count: count,
      );
}

@freezed
class AtRiskInventoryDto with _$AtRiskInventoryDto {
  const AtRiskInventoryDto._();

  const factory AtRiskInventoryDto({
    @JsonKey(name: 'products_count') @Default(0) int productsCount,
    @JsonKey(name: 'value_usd') @Default(0) double valueUsd,
  }) = _AtRiskInventoryDto;

  factory AtRiskInventoryDto.fromJson(Map<String, dynamic> json) =>
      _$AtRiskInventoryDtoFromJson(json);

  AtRiskInventory toDomain() => AtRiskInventory(
        productsCount: productsCount,
        valueUsd: valueUsd,
      );
}
