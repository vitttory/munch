package llm

import (
	"testing"

	"munch/backend/internal/domain"
)

func TestMergeRecognizedProducts(t *testing.T) {
	t.Parallel()

	items := []domain.RecognizedProduct{
		{Name: "Bananas", Category: "produce", Quantity: 1, Confidence: 0.9},
		{Name: "bananas", Category: "produce", Quantity: 2, Confidence: 0.8},
		{Name: "Milk", Category: "dairy", Quantity: 1, Confidence: 0.95},
	}

	merged := mergeRecognizedProducts(items)
	if len(merged) != 2 {
		t.Fatalf("expected 2 items, got %d", len(merged))
	}

	var bananasQty float64
	for _, item := range merged {
		if normalizeRecognizedNameKey(item.Name) == "bananas" {
			bananasQty = item.Quantity
			if item.Confidence != 0.8 {
				t.Fatalf("expected min confidence 0.8, got %v", item.Confidence)
			}
		}
	}
	if bananasQty != 3 {
		t.Fatalf("expected bananas quantity 3, got %v", bananasQty)
	}
}

func TestNormalizeRecognizedNameKey(t *testing.T) {
	t.Parallel()

	if got := normalizeRecognizedNameKey("Сухарики Flint x3"); got != "сухарики flint" {
		t.Fatalf("unexpected key: %q", got)
	}
}
