package domain

import "strings"

// ProductCategoryIDs are valid pantry category slugs (must match Flutter kProductCategoryIds).
var ProductCategoryIDs = []string{
	"dairy", "meat", "produce", "fish", "bakery", "eggs", "beverages",
	"canned", "grains", "snacks", "condiments", "sweets", "nuts", "berries",
	"frozen", "oils", "spices", "legumes",
}

// NormalizeProductCategory maps aliases to a valid id or returns trimmed input.
func NormalizeProductCategory(raw string) string {
	key := strings.ToLower(strings.TrimSpace(raw))
	key = strings.ReplaceAll(key, " ", "_")
	for _, id := range ProductCategoryIDs {
		if id == key {
			return id
		}
	}
	aliases := map[string]string{
		"vegetables": "produce", "vegetable": "produce", "fruits": "produce",
		"fruit": "produce", "seafood": "fish", "bread": "bakery", "drinks": "beverages",
		"pasta": "grains",
	}
	if id, ok := aliases[key]; ok {
		return id
	}
	return key
}

// IsValidProductCategory reports whether id is in the allowed list.
func IsValidProductCategory(id string) bool {
	id = NormalizeProductCategory(id)
	for _, c := range ProductCategoryIDs {
		if c == id {
			return true
		}
	}
	return false
}
