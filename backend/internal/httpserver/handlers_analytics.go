package httpserver

import (
	"log/slog"
	"net/http"

	"munch/backend/internal/apimodel"

	"github.com/gin-gonic/gin"
)

func (h *handlers) userAnalyticsGet(c *gin.Context) {
	ctx := c.Request.Context()

	userID, ok := authUserID(c)
	if !ok {
		return
	}

	data, err := h.analytics.GetForUser(ctx, userID)
	if err != nil {
		slog.Error("user analytics", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load analytics")
		return
	}

	c.JSON(http.StatusOK, apimodel.AnalyticsResponseFromDomain(*data))
}
