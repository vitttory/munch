package httpserver

import (
	"errors"
	"net/http"

	"log/slog"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/repo/allergenrepo"
	"munch/backend/internal/repo/userrepo"

	"github.com/gin-gonic/gin"
)

func (h *handlers) userAllergensGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	items, err := h.allergens.ListForUser(ctx, uid)
	if err != nil {
		slog.Error("list allergens", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load allergens")
		return
	}

	c.JSON(http.StatusOK, apimodel.AllergensListFromDomain(items))
}

func (h *handlers) patchUserAllergen(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.PatchAllergenBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body; expected {"id":1,"selected":true}`)
		return
	}

	if err := h.allergens.SetSelected(ctx, uid, body.ID, body.Selected); err != nil {
		switch {
		case errors.Is(err, allergenrepo.ErrNotFound):
			jsonErr(c, http.StatusNotFound, msgAllergenNotFound)
		case errors.Is(err, userrepo.ErrNotFound), errors.Is(err, allergenrepo.ErrUserNotFound):
			jsonErr(c, http.StatusNotFound, msgUserNotFound)
		default:
			slog.Error("patch allergen", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not save allergen")
		}
		return
	}

	items, err := h.allergens.ListForUser(ctx, uid)
	if err != nil {
		slog.Error("list allergens after patch", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load allergens")
		return
	}

	c.JSON(http.StatusOK, apimodel.AllergensListFromDomain(items))
}
