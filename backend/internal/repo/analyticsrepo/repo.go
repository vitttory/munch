package analyticsrepo

import (
	"context"
	"time"

	"munch/backend/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type Repository struct {
	db *gorm.DB
}

func New(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

type eventAggRow struct {
	Month         time.Time
	EventType     string
	WasExpired    bool
	Category      string
	QuantityUnit  string
	TotalQuantity float64
	TotalPrice    float64
	Count         int64
}

type categoryAggRow struct {
	Category   string
	TotalPrice float64
	Count      int64
}

type atRiskRow struct {
	ProductsCount int64
	ValueUsd      float64
}

type recipeAggRow struct {
	TotalSavings float64
	Count        int64
}

func (r *Repository) queryEventRows(
	ctx context.Context,
	userID uuid.UUID,
	since *time.Time,
) ([]eventAggRow, error) {
	var rows []eventAggRow
	q := `
SELECT date_trunc('month', created_at AT TIME ZONE 'UTC') AS month,
       event_type,
       was_expired,
       category,
       quantity_unit,
       COALESCE(SUM(quantity), 0) AS total_quantity,
       COALESCE(SUM(price), 0) AS total_price,
       COUNT(*) AS cnt
FROM product_events
WHERE user_id = ?`
	args := []any{userID}
	if since != nil {
		q += ` AND created_at >= ?`
		args = append(args, *since)
	}
	q += `
GROUP BY 1, 2, 3, 4, 5
ORDER BY 1`
	err := r.db.WithContext(ctx).Raw(q, args...).Scan(&rows).Error
	return rows, err
}

func applyEventRow(
	row eventAggRow,
	summary *domain.AnalyticsSummary,
	thisMonth *domain.AnalyticsPeriodStats,
	point *domain.AnalyticsMonthPoint,
	thisMonthStart time.Time,
) {
	co2 := domain.Co2KgFromEvent(row.TotalQuantity, row.QuantityUnit, row.Category)
	inThisMonth := !row.Month.Before(thisMonthStart)

	switch row.EventType {
	case domain.ProductEventDisposed:
		summary.MoneyWastedUsd = domain.Round2(summary.MoneyWastedUsd + row.TotalPrice)
		summary.ProductsDisposed += int(row.Count)
		summary.Co2FromWasteKg = domain.Round2(summary.Co2FromWasteKg + co2)
		if row.WasExpired {
			summary.ExpiredDisposed += int(row.Count)
		}
		if inThisMonth {
			thisMonth.MoneyWastedUsd = domain.Round2(thisMonth.MoneyWastedUsd + row.TotalPrice)
			thisMonth.ProductsDisposed += int(row.Count)
			thisMonth.Co2FromWasteKg = domain.Round2(thisMonth.Co2FromWasteKg + co2)
		}
		if point != nil {
			point.MoneyWastedUsd = domain.Round2(point.MoneyWastedUsd + row.TotalPrice)
			point.Co2WasteKg = domain.Round2(point.Co2WasteKg + co2)
			point.ProductsDisposed += int(row.Count)
		}
	case domain.ProductEventConsumed:
		if !row.WasExpired {
			summary.MoneySavedUsd = domain.Round2(summary.MoneySavedUsd + row.TotalPrice)
			summary.Co2AvoidedKg = domain.Round2(summary.Co2AvoidedKg + co2)
			if inThisMonth {
				thisMonth.MoneySavedUsd = domain.Round2(thisMonth.MoneySavedUsd + row.TotalPrice)
				thisMonth.Co2AvoidedKg = domain.Round2(thisMonth.Co2AvoidedKg + co2)
			}
			if point != nil {
				point.MoneySavedUsd = domain.Round2(point.MoneySavedUsd + row.TotalPrice)
			}
		}
		summary.ProductsConsumed += int(row.Count)
		if inThisMonth {
			thisMonth.ProductsConsumed += int(row.Count)
		}
		if point != nil {
			point.ProductsConsumed += int(row.Count)
		}
	}
}

func buildAllTimeSummary(rows []eventAggRow) domain.AnalyticsSummary {
	summary := domain.AnalyticsSummary{}
	thisMonth := domain.AnalyticsPeriodStats{}
	zero := time.Time{}

	for _, row := range rows {
		applyEventRow(row, &summary, &thisMonth, nil, zero)
	}

	summary.SavingsRatePercent = domain.SavingsRatePercent(
		summary.MoneySavedUsd,
		summary.MoneyWastedUsd,
	)
	summary.NetImpactUsd = domain.Round2(
		summary.MoneySavedUsd - summary.MoneyWastedUsd,
	)
	return summary
}

func (r *Repository) GetForUser(
	ctx context.Context,
	userID uuid.UUID,
) (*domain.UserAnalytics, error) {
	now := time.Now().UTC()
	since := monthStart(now).AddDate(0, -(domain.AnalyticsPeriodMonths-1), 0)
	thisMonthStart := monthStart(now)

	rows, err := r.queryEventRows(ctx, userID, &since)
	if err != nil {
		return nil, err
	}

	summary := domain.AnalyticsSummary{}
	thisMonth := domain.AnalyticsPeriodStats{}
	monthlyMap := make(map[string]*domain.AnalyticsMonthPoint)

	for i := 0; i < domain.AnalyticsPeriodMonths; i++ {
		m := monthStart(now).AddDate(0, -(domain.AnalyticsPeriodMonths-1-i), 0)
		key := monthKey(m)
		monthlyMap[key] = &domain.AnalyticsMonthPoint{Month: key}
	}

	for _, row := range rows {
		key := monthKey(row.Month)
		applyEventRow(row, &summary, &thisMonth, monthlyMap[key], thisMonthStart)
	}

	monthly := make([]domain.AnalyticsMonthPoint, 0, domain.AnalyticsPeriodMonths)
	for i := 0; i < domain.AnalyticsPeriodMonths; i++ {
		m := monthStart(now).AddDate(0, -(domain.AnalyticsPeriodMonths-1-i), 0)
		key := monthKey(m)
		if p, ok := monthlyMap[key]; ok {
			monthly = append(monthly, *p)
		}
	}

	summary.SavingsRatePercent = domain.SavingsRatePercent(
		summary.MoneySavedUsd,
		summary.MoneyWastedUsd,
	)

	var cats []categoryAggRow
	if err := r.db.WithContext(ctx).Raw(`
SELECT category,
       COALESCE(SUM(price), 0) AS total_price,
       COUNT(*) AS cnt
FROM product_events
WHERE user_id = ? AND event_type = ? AND created_at >= ?
GROUP BY category
ORDER BY total_price DESC
LIMIT 5
`, userID, domain.ProductEventDisposed, since).Scan(&cats).Error; err != nil {
		return nil, err
	}

	topCats := make([]domain.CategoryWaste, 0, len(cats))
	for _, c := range cats {
		topCats = append(topCats, domain.CategoryWaste{
			Category:       c.Category,
			MoneyWastedUsd: domain.Round2(c.TotalPrice),
			Count:          int(c.Count),
		})
	}

	var atRisk atRiskRow
	if err := r.db.WithContext(ctx).Raw(`
SELECT COUNT(*) AS products_count,
       COALESCE(SUM(price), 0) AS value_usd
FROM products
WHERE user_id = ? AND expiry_date <= (CURRENT_DATE + INTERVAL '7 days')
`, userID).Scan(&atRisk).Error; err != nil {
		return nil, err
	}

	var recipes recipeAggRow
	if err := r.db.WithContext(ctx).Raw(`
SELECT COALESCE(SUM(money_saved), 0) AS total_savings,
       COUNT(*) AS cnt
FROM saved_recipes
WHERE user_id = ?
`, userID).Scan(&recipes).Error; err != nil {
		return nil, err
	}

	recipeSavingsUsd := domain.Round2(recipes.TotalSavings)
	summary.NetImpactUsd = domain.Round2(
		summary.MoneySavedUsd - summary.MoneyWastedUsd,
	)

	allTimeRows, err := r.queryEventRows(ctx, userID, nil)
	if err != nil {
		return nil, err
	}
	allTime := buildAllTimeSummary(allTimeRows)

	return &domain.UserAnalytics{
		Summary:             summary,
		ThisMonth:           thisMonth,
		AllTime:             allTime,
		Monthly:             monthly,
		TopWastedCategories: topCats,
		AtRisk: domain.AtRiskInventory{
			ProductsCount: int(atRisk.ProductsCount),
			ValueUsd:      domain.Round2(atRisk.ValueUsd),
		},
		RecipeSavingsUsd:  recipeSavingsUsd,
		SavedRecipesCount: int(recipes.Count),
	}, nil
}

func monthStart(t time.Time) time.Time {
	y, m, _ := t.Date()
	return time.Date(y, m, 1, 0, 0, 0, 0, time.UTC)
}

func monthKey(t time.Time) string {
	y, m, _ := t.Date()
	return time.Date(y, m, 1, 0, 0, 0, 0, time.UTC).Format("2006-01")
}
