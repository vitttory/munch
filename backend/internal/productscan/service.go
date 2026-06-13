package productscan

import (
	"context"
	"errors"
	"fmt"
	"strings"

	"munch/backend/internal/domain"
	"munch/backend/internal/llm"
)

var (
	ErrNotConfigured = errors.New("product scan not configured")
	ErrInvalidMode   = errors.New("invalid scan mode")
)

// Service runs vision-based product recognition.
type Service struct {
	recognizer llm.ProductRecognizer
}

func New(recognizer llm.ProductRecognizer) *Service {
	return &Service{recognizer: recognizer}
}

func (s *Service) Recognize(ctx context.Context, imageBase64, mimeType, mode, locale, currency string) ([]domain.RecognizedProduct, error) {
	if s == nil || s.recognizer == nil {
		return nil, ErrNotConfigured
	}

	m := llm.RecognizeProductsMode(strings.ToLower(strings.TrimSpace(mode)))
	if m != llm.RecognizeModePhoto && m != llm.RecognizeModeReceipt && m != llm.RecognizeModeExpiry {
		return nil, ErrInvalidMode
	}

	currency = strings.ToUpper(strings.TrimSpace(currency))
	if currency == "" {
		switch strings.ToLower(strings.TrimSpace(locale)) {
		case "uk", "ua":
			currency = "UAH"
		default:
			currency = "USD"
		}
	}

	items, err := s.recognizer.RecognizeProducts(ctx, llm.RecognizeProductsRequest{
		ImageBase64: strings.TrimSpace(imageBase64),
		MimeType:    strings.TrimSpace(mimeType),
		Mode:        m,
		Locale:      locale,
		Currency:    strings.ToUpper(strings.TrimSpace(currency)),
	})
	if err != nil {
		return nil, fmt.Errorf("recognize products: %w", err)
	}
	return items, nil
}
