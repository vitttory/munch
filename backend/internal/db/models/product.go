package models

import (
	"time"

	"munch/backend/internal/domain"

	"github.com/google/uuid"
)

type Product struct {
	ID                uuid.UUID  `gorm:"column:id;type:uuid;primaryKey;default:gen_random_uuid()"`
	UserID            uuid.UUID  `gorm:"column:user_id;type:uuid;not null;index"`
	Name              string     `gorm:"column:name;not null"`
	Category          string     `gorm:"column:category;not null"`
	ExpiryDate        time.Time  `gorm:"column:expiry_date;type:date;not null"`
	Price             float64    `gorm:"column:price;type:numeric(12,2);not null"`
	Quantity          float64    `gorm:"column:quantity;type:numeric(12,3);not null"`
	QuantityUnit      string     `gorm:"column:quantity_unit;not null"`
	AmountPerUnit     *float64   `gorm:"column:amount_per_unit;type:numeric(12,3)"`
	AmountPerUnitUnit *string    `gorm:"column:amount_per_unit_unit"`
	UnitLabel         *string    `gorm:"column:unit_label"`
	IsOpened          bool       `gorm:"column:is_opened;not null;default:false"`
	OpenedAt          *time.Time `gorm:"column:opened_at"`
	CreatedAt         time.Time  `gorm:"column:created_at;not null"`
	UpdatedAt         time.Time  `gorm:"column:updated_at;not null"`
}

func (Product) TableName() string { return "products" }

func (p Product) ToDomain() domain.Product {
	return domain.Product{
		ID:                p.ID,
		UserID:            p.UserID,
		Name:              p.Name,
		Category:          p.Category,
		ExpiryDate:        p.ExpiryDate,
		Price:             p.Price,
		Quantity:          p.Quantity,
		QuantityUnit:      p.QuantityUnit,
		AmountPerUnit:     p.AmountPerUnit,
		AmountPerUnitUnit: p.AmountPerUnitUnit,
		UnitLabel:         p.UnitLabel,
		IsOpened:          p.IsOpened,
		OpenedAt:          p.OpenedAt,
		CreatedAt:         p.CreatedAt,
		UpdatedAt:         p.UpdatedAt,
	}
}

type ProductEvent struct {
	ID           uuid.UUID  `gorm:"column:id;type:uuid;primaryKey;default:gen_random_uuid()"`
	UserID       uuid.UUID  `gorm:"column:user_id;type:uuid;not null;index"`
	ProductID    *uuid.UUID `gorm:"column:product_id;type:uuid"`
	EventType    string     `gorm:"column:event_type;not null"`
	ProductName  string     `gorm:"column:product_name;not null"`
	Category     string     `gorm:"column:category;not null"`
	Quantity     float64    `gorm:"column:quantity;type:numeric(12,3);not null"`
	QuantityUnit string     `gorm:"column:quantity_unit;not null"`
	Price        float64    `gorm:"column:price;type:numeric(12,2);not null"`
	WasExpired   bool       `gorm:"column:was_expired;not null"`
	CreatedAt    time.Time  `gorm:"column:created_at;not null"`
}

func (ProductEvent) TableName() string { return "product_events" }
