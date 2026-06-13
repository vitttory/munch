package apimodel

import (
	"time"

	"munch/backend/internal/domain"
)

type ProductResponse struct {
	ID                string    `json:"id"`
	Name              string    `json:"name"`
	Category          string    `json:"category"`
	ExpiryDate        time.Time `json:"expiry_date"`
	Price             float64   `json:"price"`
	Quantity          float64   `json:"quantity"`
	QuantityUnit      string    `json:"quantity_unit"`
	AmountPerUnit     *float64  `json:"amount_per_unit,omitempty"`
	AmountPerUnitUnit *string   `json:"amount_per_unit_unit,omitempty"`
	UnitLabel         *string   `json:"unit_label,omitempty"`
	IsOpened          bool      `json:"is_opened"`
	OpenedAt          *time.Time `json:"opened_at,omitempty"`
	CreatedAt         time.Time `json:"created_at"`
	UpdatedAt         time.Time `json:"updated_at"`
}

type ProductsResponse struct {
	Products []ProductResponse `json:"products"`
}

type ProductActionResponse struct {
	Product *ProductResponse `json:"product,omitempty"`
	Deleted bool             `json:"deleted"`
}

type CreateProductBody struct {
	Name              string   `json:"name" binding:"required"`
	Category          string   `json:"category" binding:"required"`
	ExpiryDate        string   `json:"expiry_date" binding:"required"`
	Price             float64  `json:"price"`
	Quantity          *float64 `json:"quantity"`
	QuantityUnit      *string  `json:"quantity_unit"`
	AmountPerUnit     *float64 `json:"amount_per_unit"`
	AmountPerUnitUnit *string  `json:"amount_per_unit_unit"`
	UnitLabel         *string  `json:"unit_label"`
}

type PatchProductBody struct {
	Name              *string  `json:"name"`
	Category          *string  `json:"category"`
	ExpiryDate        *string  `json:"expiry_date"`
	Price             *float64 `json:"price"`
	Quantity          *float64 `json:"quantity"`
	QuantityUnit      *string  `json:"quantity_unit"`
	AmountPerUnit     *float64 `json:"amount_per_unit"`
	AmountPerUnitUnit *string  `json:"amount_per_unit_unit"`
	UnitLabel         *string  `json:"unit_label"`
	IsOpened          *bool    `json:"is_opened"`
}

func ProductResponseFromDomain(p domain.Product) ProductResponse {
	return ProductResponse{
		ID:                p.ID.String(),
		Name:              p.Name,
		Category:          p.Category,
		ExpiryDate:        p.ExpiryDate.UTC(),
		Price:             p.Price,
		Quantity:          p.Quantity,
		QuantityUnit:      p.QuantityUnit,
		AmountPerUnit:     p.AmountPerUnit,
		AmountPerUnitUnit: p.AmountPerUnitUnit,
		UnitLabel:         p.UnitLabel,
		IsOpened:          p.IsOpened,
		OpenedAt:          openedAtUTC(p.OpenedAt),
		CreatedAt:         p.CreatedAt.UTC(),
		UpdatedAt:         p.UpdatedAt.UTC(),
	}
}

func ProductsResponseFromDomain(products []domain.Product) ProductsResponse {
	out := make([]ProductResponse, 0, len(products))
	for _, p := range products {
		out = append(out, ProductResponseFromDomain(p))
	}
	return ProductsResponse{Products: out}
}

func ProductActionResponseFromDomain(result domain.ProductActionResult) ProductActionResponse {
	resp := ProductActionResponse{Deleted: result.Deleted}
	if result.Product != nil {
		p := ProductResponseFromDomain(*result.Product)
		resp.Product = &p
	}
	return resp
}

func openedAtUTC(t *time.Time) *time.Time {
	if t == nil {
		return nil
	}
	utc := t.UTC()
	return &utc
}
