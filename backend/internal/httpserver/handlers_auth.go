package httpserver

import (
	"errors"
	"net/http"

	"log/slog"
	"strings"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/auth"

	"github.com/gin-gonic/gin"
)

func (h *handlers) authGoogle(c *gin.Context) {
	ctx := c.Request.Context()

	var req apimodel.AuthGoogleBody
	if err := c.ShouldBindJSON(&req); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}

	token := strings.TrimSpace(req.IDToken)
	payload, err := auth.ValidateGoogleIDToken(ctx, token, h.cfg.GoogleClientIDs)
	if err != nil {
		st := http.StatusUnauthorized
		if !errors.Is(err, auth.ErrInvalidGoogleToken) {
			slog.Error("google validate", "err", err)
			st = http.StatusBadGateway
		}
		jsonErr(c, st, "google sign-in failed")
		return
	}

	sub, email, emailVerified, name, picture, err := googleProfileFromPayload(payload)
	if err != nil {
		jsonErr(c, http.StatusUnauthorized, "google token missing required claims")
		return
	}

	u, err := h.repo.UpsertGoogleUser(ctx, sub, email, emailVerified, name, picture)
	if err != nil {
		slog.Error("upsert user", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not persist user")
		return
	}

	access, err := auth.MintAccessToken(h.cfg, u.ID)
	if err != nil {
		slog.Error("mint jwt", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not mint session")
		return
	}

	c.JSON(http.StatusOK, apimodel.AuthResponse{
		AccessToken: access,
		TokenType:   "Bearer",
		ExpiresIn:   int64(h.cfg.JWTTTL.Seconds()),
		User:        apimodel.UserResponseFromDomain(u),
	})
}
