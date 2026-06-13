package llm

import (
	"context"
	"time"

	"munch/backend/internal/domain"
)

// PantryItem is a product available for recipe generation.
type PantryItem struct {
	Name       string
	Category   string
	ExpiryDate time.Time
}

// GenerateRequest is input for an LLM recipe generation call.
type GenerateRequest struct {
	Locale           string
	Count            int
	Pantry           []PantryItem
	AllergensToAvoid []string
	Currency         string
}

// Provider generates recipe suggestions from pantry context.
type Provider interface {
	GenerateRecipes(ctx context.Context, req GenerateRequest) ([]domain.GeneratedRecipe, error)
}
