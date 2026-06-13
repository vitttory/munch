package httpserver

import (
	"errors"
	"log/slog"
	"net/http"
	"strings"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/repo/reciperepo"

	"github.com/gin-gonic/gin"
)

func (h *handlers) savedRecipesGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	recipes, err := h.savedRecipes.ListForUser(ctx, uid)
	if err != nil {
		slog.Error("list saved recipes", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load recipes")
		return
	}

	c.JSON(http.StatusOK, apimodel.SavedRecipesResponseFromDomain(recipes))
}

func (h *handlers) savedRecipeCreate(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.CreateSavedRecipeBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}

	recipe, err := h.savedRecipes.Create(ctx, uid, reciperepo.CreateInput{
		Title:            body.Title,
		PrepTime:         body.PrepTime,
		IngredientBadges: body.IngredientBadges,
		MoneySaved:       body.MoneySaved,
		ColorValue:       body.ColorValue,
		Complexity:       body.Complexity,
		IconName:         body.IconName,
		Steps:            body.Steps,
		Source:           strings.TrimSpace(body.Source),
	})
	if err != nil {
		if errors.Is(err, reciperepo.ErrTitleRequired) {
			jsonErr(c, http.StatusBadRequest, err.Error())
			return
		}
		slog.Error("create saved recipe", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not save recipe")
		return
	}

	c.JSON(http.StatusCreated, apimodel.SavedRecipeResponseFromDomain(*recipe))
}

func (h *handlers) savedRecipeGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	recipeID, ok := parseUUIDParam(c, "recipeId")
	if !ok {
		return
	}

	recipe, err := h.savedRecipes.GetByID(ctx, uid, recipeID)
	if err != nil {
		if errors.Is(err, reciperepo.ErrRecipeNotFound) {
			jsonErr(c, http.StatusNotFound, msgRecipeNotFound)
			return
		}
		slog.Error("get saved recipe", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load recipe")
		return
	}

	c.JSON(http.StatusOK, apimodel.SavedRecipeResponseFromDomain(*recipe))
}

func (h *handlers) savedRecipePatch(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	recipeID, ok := parseUUIDParam(c, "recipeId")
	if !ok {
		return
	}

	var body apimodel.PatchSavedRecipeBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}

	recipe, err := h.savedRecipes.Update(ctx, uid, recipeID, reciperepo.UpdateInput{
		Title:            body.Title,
		PrepTime:         body.PrepTime,
		IngredientBadges: body.IngredientBadges,
		MoneySaved:       body.MoneySaved,
		ColorValue:       body.ColorValue,
		Complexity:       body.Complexity,
		IconName:         body.IconName,
		Steps:            body.Steps,
	})
	if err != nil {
		switch {
		case errors.Is(err, reciperepo.ErrRecipeNotFound):
			jsonErr(c, http.StatusNotFound, msgRecipeNotFound)
		case errors.Is(err, reciperepo.ErrTitleRequired),
			errors.Is(err, reciperepo.ErrNoFieldsToUpdate):
			jsonErr(c, http.StatusBadRequest, err.Error())
		default:
			slog.Error("patch saved recipe", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not update recipe")
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.SavedRecipeResponseFromDomain(*recipe))
}

func (h *handlers) savedRecipeDelete(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	recipeID, ok := parseUUIDParam(c, "recipeId")
	if !ok {
		return
	}

	if err := h.savedRecipes.Delete(ctx, uid, recipeID); err != nil {
		if errors.Is(err, reciperepo.ErrRecipeNotFound) {
			jsonErr(c, http.StatusNotFound, msgRecipeNotFound)
			return
		}
		slog.Error("delete saved recipe", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not delete recipe")
		return
	}

	c.Status(http.StatusNoContent)
}
