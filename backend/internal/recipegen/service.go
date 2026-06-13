package recipegen

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"

	"munch/backend/internal/domain"
	"munch/backend/internal/llm"
	"munch/backend/internal/repo/allergenrepo"
	"munch/backend/internal/repo/productrepo"
	"munch/backend/internal/repo/userrepo"
)

var ErrNotConfigured = errors.New("recipe generation is not configured")
var ErrEmptyPantry = errors.New("pantry is empty")
var ErrNoFreshPantry = errors.New("no fresh pantry items")

const defaultCount = 5
const maxCount = 8

type Service struct {
	provider  llm.Provider
	products  *productrepo.Repository
	allergens *allergenrepo.Repository
	users     *userrepo.Repository
}

func New(
	provider llm.Provider,
	products *productrepo.Repository,
	allergens *allergenrepo.Repository,
	users *userrepo.Repository,
) *Service {
	return &Service{
		provider:  provider,
		products:  products,
		allergens: allergens,
		users:     users,
	}
}

func (s *Service) Generate(
	ctx context.Context,
	userID uuid.UUID,
	locale string,
	count int,
	considerAllergens bool,
) ([]domain.GeneratedRecipe, error) {
	if s.provider == nil {
		return nil, ErrNotConfigured
	}

	products, err := s.products.ListForUser(ctx, userID)
	if err != nil {
		return nil, err
	}
	if len(products) == 0 {
		return nil, ErrEmptyPantry
	}

	today := time.Now().UTC().Truncate(24 * time.Hour)
	pantry := make([]llm.PantryItem, 0, len(products))
	for _, p := range products {
		expiry := p.ExpiryDate.UTC().Truncate(24 * time.Hour)
		if expiry.Before(today) {
			continue
		}
		pantry = append(pantry, llm.PantryItem{
			Name:       p.Name,
			Category:   p.Category,
			ExpiryDate: p.ExpiryDate,
		})
	}
	if len(pantry) == 0 {
		return nil, ErrNoFreshPantry
	}

	currency := "USD"
	if s.users != nil {
		if user, err := s.users.ByID(ctx, userID); err == nil && strings.TrimSpace(user.Currency) != "" {
			currency = strings.ToUpper(strings.TrimSpace(user.Currency))
		}
	}

	var avoid []string
	if considerAllergens {
		allergens, err := s.allergens.ListForUser(ctx, userID)
		if err != nil {
			return nil, err
		}
		for _, a := range allergens {
			if a.Selected {
				avoid = append(avoid, a.Label)
			}
		}
	}

	if count <= 0 {
		count = defaultCount
	}
	if count > maxCount {
		count = maxCount
	}

	locale = strings.TrimSpace(locale)
	if locale == "" {
		locale = "en"
	}

	recipes, err := s.provider.GenerateRecipes(ctx, llm.GenerateRequest{
		Locale:           locale,
		Count:            count,
		Pantry:           pantry,
		AllergensToAvoid: avoid,
		Currency:         currency,
	})
	if err != nil {
		return nil, fmt.Errorf("llm generate: %w", err)
	}

	return recipes, nil
}
