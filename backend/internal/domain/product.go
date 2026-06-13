package domain

import (
	"time"

	"github.com/google/uuid"
)

const (
	ProductEventConsumed = "consumed"
	ProductEventDisposed = "disposed"
)

// Product is a user-owned pantry item.
type Product struct {
	ID                uuid.UUID
	UserID            uuid.UUID
	Name              string
	Category          string
	ExpiryDate        time.Time
	Price             float64
	Quantity          float64
	QuantityUnit      string
	AmountPerUnit     *float64
	AmountPerUnitUnit *string
	UnitLabel         *string
	IsOpened          bool
	OpenedAt          *time.Time
	CreatedAt         time.Time
	UpdatedAt         time.Time
}

type ProductEvent struct {
	ID           uuid.UUID
	UserID       uuid.UUID
	ProductID    *uuid.UUID
	EventType    string
	ProductName  string
	Category     string
	Quantity     float64
	QuantityUnit string
	Price        float64
	WasExpired   bool
	CreatedAt    time.Time
}

type ProductActionResult struct {
	Product *Product
	Deleted bool
}
