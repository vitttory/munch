package apimodel

import "munch/backend/internal/domain"

type SavedRecipeResponse struct {
	ID               string   `json:"id"`
	Title            string   `json:"title"`
	PrepTime         string   `json:"prep_time"`
	IngredientBadges []string `json:"ingredient_badges"`
	MoneySaved       float64  `json:"money_saved"`
	ColorValue       int      `json:"color_value"`
	Complexity       string   `json:"complexity"`
	IconName         string   `json:"icon_name"`
	Steps            []string `json:"steps"`
	Source           string   `json:"source"`
}

type SavedRecipesResponse struct {
	Recipes []SavedRecipeResponse `json:"recipes"`
}

type CreateSavedRecipeBody struct {
	Title            string   `json:"title"`
	PrepTime         string   `json:"prep_time"`
	IngredientBadges []string `json:"ingredient_badges"`
	MoneySaved       float64  `json:"money_saved"`
	ColorValue       int      `json:"color_value"`
	Complexity       string   `json:"complexity"`
	IconName         string   `json:"icon_name"`
	Steps            []string `json:"steps"`
	Source           string   `json:"source"`
}

type PatchSavedRecipeBody struct {
	Title            *string   `json:"title"`
	PrepTime         *string   `json:"prep_time"`
	IngredientBadges *[]string `json:"ingredient_badges"`
	MoneySaved       *float64  `json:"money_saved"`
	ColorValue       *int      `json:"color_value"`
	Complexity       *string   `json:"complexity"`
	IconName         *string   `json:"icon_name"`
	Steps            *[]string `json:"steps"`
}

func SavedRecipeResponseFromDomain(r domain.SavedRecipe) SavedRecipeResponse {
	return SavedRecipeResponse{
		ID:               r.ID,
		Title:            r.Title,
		PrepTime:         r.PrepTime,
		IngredientBadges: r.IngredientBadges,
		MoneySaved:       r.MoneySaved,
		ColorValue:       r.ColorValue,
		Complexity:       r.Complexity,
		IconName:         r.IconName,
		Steps:            r.Steps,
		Source:           r.Source,
	}
}

func SavedRecipesResponseFromDomain(recipes []domain.SavedRecipe) SavedRecipesResponse {
	out := make([]SavedRecipeResponse, 0, len(recipes))
	for _, r := range recipes {
		out = append(out, SavedRecipeResponseFromDomain(r))
	}
	return SavedRecipesResponse{Recipes: out}
}
