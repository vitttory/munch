package httpserver

import (
	"context"
	"net/http"
	"time"

	"munch/backend/internal/apimodel"

	"github.com/gin-gonic/gin"
)

const healthPingTimeout = 2 * time.Second

func (h *handlers) healthz(c *gin.Context) {
	c.JSON(http.StatusOK, apimodel.HealthResponse{Status: "ok"})
}

// readyz reports readiness (DB reachable). Use for orchestrators / compose healthcheck.
func (h *handlers) readyz(c *gin.Context) {
	ctx, cancel := context.WithTimeout(c.Request.Context(), healthPingTimeout)
	defer cancel()

	if err := h.db.Ping(ctx); err != nil {
		c.JSON(http.StatusServiceUnavailable, apimodel.ReadyResponse{
			Status: "unavailable",
			DB:     "down",
		})
		return
	}

	c.JSON(http.StatusOK, apimodel.ReadyResponse{
		Status: "ready",
		DB:     "up",
	})
}
