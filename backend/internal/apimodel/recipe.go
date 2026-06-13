package apimodel

import "munch/backend/internal/domain"

type GenerateRecipesBody struct {
	Locale            string `json:"locale"`
	Count             int    `json:"count"`
	ConsiderAllergens *bool  `json:"consider_allergens"`
}

type GeneratedRecipeResponse struct {
	ID               string   `json:"id"`
	Title            string   `json:"title"`
	PrepTime         string   `json:"prep_time"`
	IngredientBadges []string `json:"ingredient_badges"`
	MoneySaved       float64  `json:"money_saved"`
	ColorValue       int      `json:"color_value"`
	Complexity       string   `json:"complexity"`
	IconName         string   `json:"icon_name"`
	Steps            []string `json:"steps"`
}

type GenerateRecipesResponse struct {
	Recipes []GeneratedRecipeResponse `json:"recipes"`
}

func GenerateRecipesResponseFromDomain(recipes []domain.GeneratedRecipe) GenerateRecipesResponse {
	out := make([]GeneratedRecipeResponse, 0, len(recipes))
	for _, r := range recipes {
		out = append(out, GeneratedRecipeResponse{
			ID:               r.ID,
			Title:            r.Title,
			PrepTime:         r.PrepTime,
			IngredientBadges: r.IngredientBadges,
			MoneySaved:       r.MoneySaved,
			ColorValue:       r.ColorValue,
			Complexity:       r.Complexity,
			IconName:         r.IconName,
			Steps:            r.Steps,
		})
	}
	return GenerateRecipesResponse{Recipes: out}
}
