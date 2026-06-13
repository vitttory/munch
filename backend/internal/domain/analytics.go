package domain

type UserAnalytics struct {
	Summary             AnalyticsSummary
	ThisMonth           AnalyticsPeriodStats
	AllTime             AnalyticsSummary
	Monthly             []AnalyticsMonthPoint
	TopWastedCategories []CategoryWaste
	AtRisk              AtRiskInventory
	RecipeSavingsUsd    float64
	SavedRecipesCount   int
}

type AnalyticsSummary struct {
	MoneyWastedUsd     float64
	MoneySavedUsd      float64
	ProductsDisposed   int
	ProductsConsumed   int
	ExpiredDisposed    int
	Co2FromWasteKg     float64
	Co2AvoidedKg       float64
	SavingsRatePercent float64
	NetImpactUsd       float64
}

type AnalyticsPeriodStats struct {
	MoneyWastedUsd   float64
	MoneySavedUsd    float64
	ProductsDisposed int
	ProductsConsumed int
	Co2FromWasteKg   float64
	Co2AvoidedKg     float64
}

type AnalyticsMonthPoint struct {
	Month            string
	MoneyWastedUsd   float64
	MoneySavedUsd    float64
	Co2WasteKg       float64
	ProductsDisposed int
	ProductsConsumed int
}

type CategoryWaste struct {
	Category       string
	MoneyWastedUsd float64
	Count          int
}

type AtRiskInventory struct {
	ProductsCount int
	ValueUsd      float64
}

func SavingsRatePercent(savedUsd, wastedUsd float64) float64 {
	total := savedUsd + wastedUsd
	if total <= 0 {
		return 0
	}
	return round2(savedUsd / total * 100)
}

func Round2(v float64) float64 {
	return float64(int(v*100+0.5)) / 100
}

func round2(v float64) float64 {
	return Round2(v)
}

const AnalyticsPeriodMonths = 6
