package llm

import (
	"regexp"
	"strings"

	"munch/backend/internal/domain"
)

var (
	quantitySuffixPattern = regexp.MustCompile(`(?i)\s*[x×]\s*\d+\s*$`)
	parenQtyPattern       = regexp.MustCompile(`\s*\(\d+\)\s*$`)
)

func normalizeRecognizedNameKey(name string) string {
	s := strings.ToLower(strings.TrimSpace(name))
	s = quantitySuffixPattern.ReplaceAllString(s, "")
	s = parenQtyPattern.ReplaceAllString(s, "")
	return strings.Join(strings.Fields(s), " ")
}

func mergeRecognizedProducts(items []domain.RecognizedProduct) []domain.RecognizedProduct {
	if len(items) <= 1 {
		return items
	}

	type mergeKey struct {
		name     string
		category string
		expiry   string
	}

	merged := make(map[mergeKey]*domain.RecognizedProduct, len(items))
	order := make([]mergeKey, 0, len(items))

	for _, item := range items {
		qty := item.Quantity
		if qty <= 0 {
			qty = 1
		}

		expiryKey := ""
		if item.ExpiryDate != nil {
			expiryKey = item.ExpiryDate.UTC().Format("2006-01-02")
		}

		key := mergeKey{
			name:     normalizeRecognizedNameKey(item.Name),
			category: item.Category,
			expiry:   expiryKey,
		}

		if existing, ok := merged[key]; ok {
			existing.Quantity += qty
			if item.Price != nil {
				if existing.Price == nil {
					v := *item.Price
					existing.Price = &v
				} else {
					sum := *existing.Price + *item.Price
					existing.Price = &sum
				}
			}
			if item.Confidence < existing.Confidence {
				existing.Confidence = item.Confidence
			}
			continue
		}

		copy := item
		copy.Quantity = qty
		merged[key] = &copy
		order = append(order, key)
	}

	out := make([]domain.RecognizedProduct, 0, len(order))
	for _, key := range order {
		out = append(out, *merged[key])
	}
	return out
}
