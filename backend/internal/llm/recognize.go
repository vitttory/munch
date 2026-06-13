package llm

import (
	"context"

	"munch/backend/internal/domain"
)

// RecognizeProductsMode is "photo" (pantry/shelf), "receipt", or "expiry" (label date only).
type RecognizeProductsMode string

const (
	RecognizeModePhoto   RecognizeProductsMode = "photo"
	RecognizeModeReceipt RecognizeProductsMode = "receipt"
	RecognizeModeExpiry  RecognizeProductsMode = "expiry"
)

// RecognizeProductsRequest is input for vision-based product detection.
type RecognizeProductsRequest struct {
	ImageBase64 string
	MimeType    string
	Mode        RecognizeProductsMode
	Locale      string
	Currency    string
}

// ProductRecognizer detects food products in images.
type ProductRecognizer interface {
	RecognizeProducts(ctx context.Context, req RecognizeProductsRequest) ([]domain.RecognizedProduct, error)
}
