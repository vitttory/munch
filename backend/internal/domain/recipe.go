package domain

// GeneratedRecipe is an AI-created recipe suggestion (not persisted yet).
type GeneratedRecipe struct {
	ID                string
	Title             string
	PrepTime          string
	IngredientBadges  []string
	MoneySaved        float64
	ColorValue        int
	Complexity        string
	IconName          string
	Steps             []string
}
