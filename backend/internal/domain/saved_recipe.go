package domain

import "time"

// SavedRecipe is a user-persisted recipe (AI-saved or manual).
type SavedRecipe struct {
	ID               string
	UserID           string
	Title            string
	PrepTime         string
	IngredientBadges []string
	MoneySaved       float64
	ColorValue       int
	Complexity       string
	IconName         string
	Steps            []string
	Source           string
	CreatedAt        time.Time
	UpdatedAt        time.Time
}
