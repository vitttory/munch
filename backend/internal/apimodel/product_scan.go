package apimodel

import (
	"munch/backend/internal/domain"
)

type RecognizeProductsBody struct {
	ImageBase64 string `json:"image_base64" binding:"required"`
	MimeType    string `json:"image_mime_type"`
	Mode        string `json:"mode" binding:"required"`
	Locale      string `json:"locale"`
	Currency    string `json:"currency"`
}

type RecognizedProductResponse struct {
	Name       string   `json:"name"`
	Category   string   `json:"category"`
	Quantity   float64  `json:"quantity"`
	ExpiryDate *string  `json:"expiry_date,omitempty"`
	Price      *float64 `json:"price,omitempty"`
	Confidence float64  `json:"confidence"`
}

type RecognizeProductsResponse struct {
	Items []RecognizedProductResponse `json:"items"`
}

type BulkCreateProductsBody struct {
	Products []CreateProductBody `json:"products" binding:"required,min=1,max=50"`
}

func RecognizeProductsResponseFromDomain(items []domain.RecognizedProduct) RecognizeProductsResponse {
	out := make([]RecognizedProductResponse, 0, len(items))
	for _, item := range items {
		var expiry *string
		if item.ExpiryDate != nil {
			s := item.ExpiryDate.UTC().Format("2006-01-02")
			expiry = &s
		}
		qty := item.Quantity
		if qty <= 0 {
			qty = 1
		}
		out = append(out, RecognizedProductResponse{
			Name:       item.Name,
			Category:   item.Category,
			Quantity:   qty,
			ExpiryDate: expiry,
			Price:      item.Price,
			Confidence: item.Confidence,
		})
	}
	return RecognizeProductsResponse{Items: out}
}
