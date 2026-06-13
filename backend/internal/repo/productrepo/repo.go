package productrepo

import (
	"context"
	"errors"
	"math"
	"strings"
	"time"

	"munch/backend/internal/db/models"
	"munch/backend/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

const whereProductOwnedByUser = "id = ? AND user_id = ?"

var (
	ErrProductNotFound  = errors.New("product not found")
	ErrNameRequired     = errors.New("product name is required")
	ErrCategoryRequired = errors.New("product category is required")
	ErrNoFieldsToUpdate = errors.New("no fields to update")
	ErrInvalidQuantity  = errors.New("quantity must be greater than zero")
)

type Repository struct {
	db *gorm.DB
}

func New(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) ListForUser(ctx context.Context, userID uuid.UUID) ([]domain.Product, error) {
	var rows []models.Product
	if err := r.db.WithContext(ctx).
		Where("user_id = ?", userID).
		Order("expiry_date ASC, name ASC").
		Find(&rows).Error; err != nil {
		return nil, err
	}
	out := make([]domain.Product, 0, len(rows))
	for _, row := range rows {
		out = append(out, row.ToDomain())
	}
	return out, nil
}

func (r *Repository) GetByID(ctx context.Context, userID, productID uuid.UUID) (*domain.Product, error) {
	row, err := r.findProduct(ctx, userID, productID)
	if err != nil {
		return nil, err
	}
	d := row.ToDomain()
	return &d, nil
}

func (r *Repository) Create(
	ctx context.Context,
	userID uuid.UUID,
	name, category string,
	expiryDate time.Time,
	price float64,
	quantity float64,
	quantityUnit string,
	amountPerUnit *float64,
	amountPerUnitUnit *string,
	unitLabel *string,
) (*domain.Product, error) {
	name = strings.TrimSpace(name)
	category = strings.TrimSpace(category)
	if name == "" {
		return nil, ErrNameRequired
	}
	if category == "" {
		return nil, ErrCategoryRequired
	}
	if quantity <= 0 {
		return nil, ErrInvalidQuantity
	}
	quantityUnit = normalizeQuantityUnit(quantityUnit)

	now := time.Now().UTC()
	row := models.Product{
		UserID:            userID,
		Name:              name,
		Category:          category,
		ExpiryDate:        expiryDate.UTC().Truncate(24 * time.Hour),
		Price:             price,
		Quantity:          quantity,
		QuantityUnit:      quantityUnit,
		AmountPerUnit:     amountPerUnit,
		AmountPerUnitUnit: amountPerUnitUnit,
		UnitLabel:         unitLabel,
		CreatedAt:         now,
		UpdatedAt:         now,
	}
	if err := r.db.WithContext(ctx).Create(&row).Error; err != nil {
		return nil, err
	}
	d := row.ToDomain()
	return &d, nil
}

func (r *Repository) Update(
	ctx context.Context,
	userID, productID uuid.UUID,
	name, category *string,
	expiryDate *time.Time,
	price *float64,
	quantity *float64,
	quantityUnit *string,
	amountPerUnit **float64,
	amountPerUnitUnit **string,
	unitLabel **string,
	isOpened *bool,
) (*domain.Product, error) {
	if _, err := r.findProduct(ctx, userID, productID); err != nil {
		return nil, err
	}

	updates := map[string]interface{}{"updated_at": time.Now().UTC()}
	if name != nil {
		trimmed := strings.TrimSpace(*name)
		if trimmed == "" {
			return nil, ErrNameRequired
		}
		updates["name"] = trimmed
	}
	if category != nil {
		trimmed := strings.TrimSpace(*category)
		if trimmed == "" {
			return nil, ErrCategoryRequired
		}
		updates["category"] = trimmed
	}
	if expiryDate != nil {
		updates["expiry_date"] = expiryDate.UTC().Truncate(24 * time.Hour)
	}
	if price != nil {
		updates["price"] = *price
	}
	if quantity != nil {
		if *quantity <= 0 {
			return nil, ErrInvalidQuantity
		}
		updates["quantity"] = *quantity
	}
	if quantityUnit != nil {
		updates["quantity_unit"] = normalizeQuantityUnit(*quantityUnit)
	}
	if amountPerUnit != nil {
		updates["amount_per_unit"] = *amountPerUnit
	}
	if amountPerUnitUnit != nil {
		updates["amount_per_unit_unit"] = *amountPerUnitUnit
	}
	if unitLabel != nil {
		updates["unit_label"] = *unitLabel
	}
	if isOpened != nil {
		updates["is_opened"] = *isOpened
		if *isOpened {
			now := time.Now().UTC()
			updates["opened_at"] = now
		} else {
			updates["opened_at"] = nil
		}
	}
	if len(updates) == 1 {
		return nil, ErrNoFieldsToUpdate
	}

	res := r.db.WithContext(ctx).Model(&models.Product{}).
		Where(whereProductOwnedByUser, productID, userID).
		Updates(updates)
	if res.Error != nil {
		return nil, res.Error
	}
	if res.RowsAffected == 0 {
		return nil, ErrProductNotFound
	}
	return r.GetByID(ctx, userID, productID)
}

func (r *Repository) Consume(ctx context.Context, userID, productID uuid.UUID) (*domain.ProductActionResult, error) {
	return r.applyAction(ctx, userID, productID, domain.ProductEventConsumed)
}

func (r *Repository) Dispose(ctx context.Context, userID, productID uuid.UUID) (*domain.ProductActionResult, error) {
	return r.applyAction(ctx, userID, productID, domain.ProductEventDisposed)
}

func (r *Repository) applyAction(
	ctx context.Context,
	userID, productID uuid.UUID,
	eventType string,
) (*domain.ProductActionResult, error) {
	var result domain.ProductActionResult

	err := r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		row, err := r.findProductTx(tx, userID, productID)
		if err != nil {
			return err
		}

		product := row.ToDomain()
		wasExpired := isExpired(product.ExpiryDate)
		pid := product.ID

		switch eventType {
		case domain.ProductEventConsumed:
			consumedQty := consumeAmount(product)
			eventPrice := proportionalPrice(product.Price, product.Quantity, consumedQty)
			if err := r.logEventTx(tx, userID, &pid, domain.ProductEventConsumed, product, consumedQty, eventPrice, wasExpired); err != nil {
				return err
			}
			remaining := roundQty(product.Quantity - consumedQty)
			if remaining <= 0 {
				if err := tx.Where(whereProductOwnedByUser, productID, userID).Delete(&models.Product{}).Error; err != nil {
					return err
				}
				result.Deleted = true
				return nil
			}
			if err := tx.Model(&models.Product{}).
				Where(whereProductOwnedByUser, productID, userID).
				Updates(map[string]interface{}{
					"quantity":   remaining,
					"updated_at": time.Now().UTC(),
				}).Error; err != nil {
				return err
			}
			updated, err := r.findProductTx(tx, userID, productID)
			if err != nil {
				return err
			}
			d := updated.ToDomain()
			result.Product = &d
			return nil

		case domain.ProductEventDisposed:
			if err := r.logEventTx(tx, userID, &pid, domain.ProductEventDisposed, product, product.Quantity, product.Price, wasExpired); err != nil {
				return err
			}
			if err := tx.Where(whereProductOwnedByUser, productID, userID).Delete(&models.Product{}).Error; err != nil {
				return err
			}
			result.Deleted = true
			return nil

		default:
			return errors.New("unknown product event type")
		}
	})
	if err != nil {
		return nil, err
	}
	return &result, nil
}

func (r *Repository) Delete(ctx context.Context, userID, productID uuid.UUID) error {
	res := r.db.WithContext(ctx).
		Where(whereProductOwnedByUser, productID, userID).
		Delete(&models.Product{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return ErrProductNotFound
	}
	return nil
}

func (r *Repository) logEventTx(
	tx *gorm.DB,
	userID uuid.UUID,
	productID *uuid.UUID,
	eventType string,
	product domain.Product,
	quantity, price float64,
	wasExpired bool,
) error {
	event := models.ProductEvent{
		UserID:       userID,
		ProductID:    productID,
		EventType:    eventType,
		ProductName:  product.Name,
		Category:     product.Category,
		Quantity:     quantity,
		QuantityUnit: product.QuantityUnit,
		Price:        price,
		WasExpired:   wasExpired,
		CreatedAt:    time.Now().UTC(),
	}
	return tx.Create(&event).Error
}

func (r *Repository) findProduct(
	ctx context.Context,
	userID, productID uuid.UUID,
) (*models.Product, error) {
	return r.findProductTx(r.db.WithContext(ctx), userID, productID)
}

func (r *Repository) findProductTx(
	tx *gorm.DB,
	userID, productID uuid.UUID,
) (*models.Product, error) {
	var row models.Product
	err := tx.Where(whereProductOwnedByUser, productID, userID).First(&row).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, ErrProductNotFound
	}
	if err != nil {
		return nil, err
	}
	return &row, nil
}

func normalizeQuantityUnit(unit string) string {
	unit = strings.ToLower(strings.TrimSpace(unit))
	switch unit {
	case "g", "ml":
		return unit
	default:
		return "pcs"
	}
}

func isExpired(expiryDate time.Time) bool {
	today := time.Now().UTC().Truncate(24 * time.Hour)
	expiry := expiryDate.UTC().Truncate(24 * time.Hour)
	return expiry.Before(today)
}

func consumeAmount(product domain.Product) float64 {
	return roundQty(product.Quantity)
}

func proportionalPrice(totalPrice, totalQty, portionQty float64) float64 {
	if totalQty <= 0 {
		return totalPrice
	}
	return roundMoney(totalPrice * (portionQty / totalQty))
}

func roundQty(v float64) float64 {
	return math.Round(v*1000) / 1000
}

func roundMoney(v float64) float64 {
	return math.Round(v*100) / 100
}
