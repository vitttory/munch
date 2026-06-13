package domain

import "strings"

// Co2KgFromEvent estimates kg CO₂e from wasted/consumed food mass and category.
func Co2KgFromEvent(quantity float64, quantityUnit, category string) float64 {
	massKg := massKgFromQuantity(quantity, quantityUnit, category)
	if massKg <= 0 {
		return 0
	}
	return Round2(massKg * co2KgPerKgFood(category))
}

func massKgFromQuantity(quantity float64, quantityUnit, category string) float64 {
	if quantity <= 0 {
		return 0
	}
	switch strings.ToLower(strings.TrimSpace(quantityUnit)) {
	case "g":
		return quantity / 1000
	case "ml":
		// ~1 kg per liter for beverages/dairy liquids.
		return quantity / 1000
	default:
		return (quantity * defaultGramsPerPiece(category)) / 1000
	}
}

// kg CO₂e per kg of food (cradle-to-gate + waste, category averages).
func co2KgPerKgFood(category string) float64 {
	switch strings.ToLower(strings.TrimSpace(category)) {
	case "meat":
		return 13.0
	case "fish":
		return 5.0
	case "dairy":
		return 6.0
	case "eggs":
		return 3.0
	case "produce", "berries":
		return 0.8
	case "bakery":
		return 1.4
	case "beverages":
		return 0.5
	case "frozen":
		return 2.5
	case "legumes", "grains", "nuts":
		return 1.2
	case "oils":
		return 2.0
	case "canned", "condiments", "spices", "sweets", "snacks":
		return 1.8
	default:
		return 2.5
	}
}

// Default piece weight when unit is pcs (grams).
func defaultGramsPerPiece(category string) float64 {
	switch strings.ToLower(strings.TrimSpace(category)) {
	case "meat":
		return 400
	case "fish":
		return 300
	case "dairy":
		return 250
	case "eggs":
		return 60
	case "produce", "berries":
		return 350
	case "bakery":
		return 150
	case "beverages":
		return 500
	case "frozen":
		return 300
	default:
		return 200
	}
}
