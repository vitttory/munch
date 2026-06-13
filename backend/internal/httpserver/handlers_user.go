package httpserver

import (
	"errors"
	"net/http"

	"log/slog"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/repo/userrepo"

	"github.com/gin-gonic/gin"
)

func (h *handlers) userGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	u, err := h.repo.ByID(ctx, uid)
	if err != nil {
		if errors.Is(err, userrepo.ErrNotFound) {
			jsonErr(c, http.StatusNotFound, msgUserNotFound)
			return
		}
		slog.Error("load user", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load user")
		return
	}

	c.JSON(http.StatusOK, apimodel.UserResponseFromDomain(u))
}

func (h *handlers) userPatch(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.PatchUserBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}
	if body.Currency == nil {
		jsonErr(c, http.StatusBadRequest, "currency is required")
		return
	}

	u, err := h.repo.UpdateCurrency(ctx, uid, *body.Currency)
	if err != nil {
		switch {
		case errors.Is(err, userrepo.ErrNotFound):
			jsonErr(c, http.StatusNotFound, msgUserNotFound)
		case errors.Is(err, userrepo.ErrInvalidCurrency):
			jsonErr(c, http.StatusBadRequest, err.Error())
		default:
			slog.Error("patch user", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not update user")
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.UserResponseFromDomain(u))
}

func (h *handlers) userDelete(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	if err := h.repo.DeleteByID(ctx, uid); err != nil {
		if errors.Is(err, userrepo.ErrNotFound) {
			jsonErr(c, http.StatusNotFound, msgUserNotFound)
			return
		}
		slog.Error("delete user", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not delete account")
		return
	}

	c.Status(http.StatusNoContent)
}
