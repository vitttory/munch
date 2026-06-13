package httpserver

import (
	"errors"
	"log/slog"
	"net/http"
	"strings"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/recipegen"

	"github.com/gin-gonic/gin"
)

func (h *handlers) recipesGenerate(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.GenerateRecipesBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}

	recipes, err := h.recipeGen.Generate(ctx, uid, strings.TrimSpace(body.Locale), body.Count, considerAllergens(body.ConsiderAllergens))
	if err != nil {
		switch {
		case errors.Is(err, recipegen.ErrNotConfigured):
			jsonErr(c, http.StatusServiceUnavailable, msgRecipeGenUnavailable)
		case errors.Is(err, recipegen.ErrEmptyPantry):
			jsonErr(c, http.StatusBadRequest, msgRecipeGenEmptyPantry)
		case errors.Is(err, recipegen.ErrNoFreshPantry):
			jsonErr(c, http.StatusBadRequest, msgRecipeGenNoFreshPantry)
		default:
			slog.Error("generate recipes", "err", err)
			jsonErr(c, http.StatusBadGateway, msgRecipeGenFailed)
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.GenerateRecipesResponseFromDomain(recipes))
}
