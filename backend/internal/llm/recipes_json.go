package llm

import (
	"encoding/json"
	"fmt"
	"strings"

	"github.com/google/uuid"

	"munch/backend/internal/domain"
)

type recipesPayload struct {
	Recipes []recipeJSON `json:"recipes"`
}

type recipeJSON struct {
	Title            string   `json:"title"`
	PrepTime         string   `json:"prep_time"`
	Complexity       string   `json:"complexity"`
	IconName         string   `json:"icon_name"`
	IngredientBadges []string `json:"ingredient_badges"`
	Steps            []string `json:"steps"`
	MoneySaved       float64  `json:"money_saved"`
}

func parseRecipesJSON(raw string) ([]domain.GeneratedRecipe, error) {
	raw = strings.TrimSpace(raw)
	var payload recipesPayload
	if err := json.Unmarshal([]byte(raw), &payload); err != nil {
		return nil, fmt.Errorf("invalid JSON payload: %w", err)
	}
	return mapRecipes(payload.Recipes), nil
}

func mapRecipes(items []recipeJSON) []domain.GeneratedRecipe {
	out := make([]domain.GeneratedRecipe, 0, len(items))
	for i, item := range items {
		complexity := normalizeComplexity(item.Complexity)
		icon := normalizeIcon(item.IconName)
		title := strings.TrimSpace(item.Title)
		out = append(out, domain.GeneratedRecipe{
			ID:               fmt.Sprintf("ai_%s_%d", uuid.NewString(), i),
			Title:            title,
			PrepTime:         strings.TrimSpace(item.PrepTime),
			IngredientBadges: item.IngredientBadges,
			MoneySaved:       item.MoneySaved,
			ColorValue:       recipeColor(icon, title),
			Complexity:       complexity,
			IconName:         icon,
			Steps:            item.Steps,
		})
	}
	return out
}

func colorForIcon(icon string) int {
	switch icon {
	case "ramen":
		return 0xFFFF8A65
	case "rice":
		return 0xFF81C784
	case "salad":
		return 0xFF4DD0E1
	case "taco":
		return 0xFFFFB74D
	case "soup":
		return 0xFFBA68C8
	default:
		return 0xFF7E57C2
	}
}

func normalizeComplexity(raw string) string {
	switch strings.ToLower(strings.TrimSpace(raw)) {
	case "easy", "легко", "легка":
		return "easy"
	case "medium", "середньо", "середня":
		return "medium"
	case "hard", "складно", "важко":
		return "hard"
	default:
		return "medium"
	}
}

func normalizeIcon(raw string) string {
	icon := strings.ToLower(strings.TrimSpace(raw))
	switch icon {
	case "ramen", "rice", "salad", "taco", "soup", "manual":
		return icon
	default:
		return "manual"
	}
}

var recipeColorPalette = []int{
	0xFFFF8A65, 0xFF81C784, 0xFF4DD0E1, 0xFFFFB74D,
	0xFFBA68C8, 0xFF64B5F6, 0xFF4DB6AC, 0xFFA1887F,
}

func recipeColor(icon, title string) int {
	if icon != "manual" {
		return colorForIcon(icon)
	}
	var h uint32
	for _, c := range title {
		h = h*31 + uint32(c)
	}
	return recipeColorPalette[h%uint32(len(recipeColorPalette))]
}

func truncateString(s string, max int) string {
	if len(s) <= max {
		return s
	}
	return s[:max] + "…"
}
