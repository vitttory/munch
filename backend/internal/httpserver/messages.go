package httpserver

const (
	msgMissingUserScope = "missing user scope"
	msgInvalidUserScope = "invalid user scope"
	msgUserNotFound     = "user not found"
	msgAllergenNotFound         = "allergen not found"
	msgShoppingListNotFound     = "shopping list not found"
	msgShoppingListItemNotFound = "shopping list item not found"
	msgProductNotFound          = "product not found"
	msgRecipeGenUnavailable     = "recipe generation is not configured"
	msgRecipeGenEmptyPantry      = "add products to your storage first"
	msgRecipeGenNoFreshPantry    = "all products in storage are expired — remove or replace them first"
	msgRecipeGenFailed          = "could not generate recipes"
	msgProductScanUnavailable   = "product scan is not configured"
	msgProductScanFailed        = "could not analyze image"
	msgRecipeNotFound           = "recipe not found"
)
