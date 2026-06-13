package apimodel

import "munch/backend/internal/domain"

type AnalyticsResponse struct {
	PeriodMonths        int                        `json:"period_months"`
	Summary             AnalyticsSummaryResponse   `json:"summary"`
	ThisMonth           AnalyticsPeriodResponse    `json:"this_month"`
	AllTime             AnalyticsSummaryResponse   `json:"all_time"`
	Monthly             []AnalyticsMonthResponse   `json:"monthly"`
	TopWastedCategories []CategoryWasteResponse    `json:"top_wasted_categories"`
	AtRisk              AtRiskInventoryResponse    `json:"at_risk"`
	RecipeSavingsUsd    float64                    `json:"recipe_savings_usd"`
	SavedRecipesCount   int                        `json:"saved_recipes_count"`
}

type AnalyticsSummaryResponse struct {
	MoneyWastedUsd     float64 `json:"money_wasted_usd"`
	MoneySavedUsd      float64 `json:"money_saved_usd"`
	ProductsDisposed   int     `json:"products_disposed"`
	ProductsConsumed   int     `json:"products_consumed"`
	ExpiredDisposed    int     `json:"expired_disposed"`
	Co2FromWasteKg     float64 `json:"co2_from_waste_kg"`
	Co2AvoidedKg       float64 `json:"co2_avoided_kg"`
	SavingsRatePercent float64 `json:"savings_rate_percent"`
	NetImpactUsd       float64 `json:"net_impact_usd"`
}

type AnalyticsPeriodResponse struct {
	MoneyWastedUsd   float64 `json:"money_wasted_usd"`
	MoneySavedUsd    float64 `json:"money_saved_usd"`
	ProductsDisposed int     `json:"products_disposed"`
	ProductsConsumed int     `json:"products_consumed"`
	Co2FromWasteKg   float64 `json:"co2_from_waste_kg"`
	Co2AvoidedKg     float64 `json:"co2_avoided_kg"`
}

type AnalyticsMonthResponse struct {
	Month            string  `json:"month"`
	MoneyWastedUsd   float64 `json:"money_wasted_usd"`
	MoneySavedUsd    float64 `json:"money_saved_usd"`
	Co2WasteKg       float64 `json:"co2_waste_kg"`
	ProductsDisposed int     `json:"products_disposed"`
	ProductsConsumed int     `json:"products_consumed"`
}

type CategoryWasteResponse struct {
	Category       string  `json:"category"`
	MoneyWastedUsd float64 `json:"money_wasted_usd"`
	Count          int     `json:"count"`
}

type AtRiskInventoryResponse struct {
	ProductsCount int     `json:"products_count"`
	ValueUsd      float64 `json:"value_usd"`
}

func AnalyticsResponseFromDomain(a domain.UserAnalytics) AnalyticsResponse {
	monthly := make([]AnalyticsMonthResponse, 0, len(a.Monthly))
	for _, m := range a.Monthly {
		monthly = append(monthly, AnalyticsMonthResponse{
			Month:            m.Month,
			MoneyWastedUsd:   m.MoneyWastedUsd,
			MoneySavedUsd:    m.MoneySavedUsd,
			Co2WasteKg:       m.Co2WasteKg,
			ProductsDisposed: m.ProductsDisposed,
			ProductsConsumed: m.ProductsConsumed,
		})
	}
	cats := make([]CategoryWasteResponse, 0, len(a.TopWastedCategories))
	for _, c := range a.TopWastedCategories {
		cats = append(cats, CategoryWasteResponse{
			Category:       c.Category,
			MoneyWastedUsd: c.MoneyWastedUsd,
			Count:          c.Count,
		})
	}
	return AnalyticsResponse{
		PeriodMonths: domain.AnalyticsPeriodMonths,
		Summary:      summaryResponse(a.Summary),
		ThisMonth: periodResponse(a.ThisMonth),
		AllTime: summaryResponse(a.AllTime),
		Monthly:             monthly,
		TopWastedCategories: cats,
		AtRisk: AtRiskInventoryResponse{
			ProductsCount: a.AtRisk.ProductsCount,
			ValueUsd:      a.AtRisk.ValueUsd,
		},
		RecipeSavingsUsd:  a.RecipeSavingsUsd,
		SavedRecipesCount: a.SavedRecipesCount,
	}
}

func periodResponse(p domain.AnalyticsPeriodStats) AnalyticsPeriodResponse {
	return AnalyticsPeriodResponse{
		MoneyWastedUsd:   p.MoneyWastedUsd,
		MoneySavedUsd:    p.MoneySavedUsd,
		ProductsDisposed: p.ProductsDisposed,
		ProductsConsumed: p.ProductsConsumed,
		Co2FromWasteKg:   p.Co2FromWasteKg,
		Co2AvoidedKg:     p.Co2AvoidedKg,
	}
}

func summaryResponse(s domain.AnalyticsSummary) AnalyticsSummaryResponse {
	return AnalyticsSummaryResponse{
		MoneyWastedUsd:     s.MoneyWastedUsd,
		MoneySavedUsd:      s.MoneySavedUsd,
		ProductsDisposed:   s.ProductsDisposed,
		ProductsConsumed:   s.ProductsConsumed,
		ExpiredDisposed:    s.ExpiredDisposed,
		Co2FromWasteKg:     s.Co2FromWasteKg,
		Co2AvoidedKg:       s.Co2AvoidedKg,
		SavingsRatePercent: s.SavingsRatePercent,
		NetImpactUsd:       s.NetImpactUsd,
	}
}
