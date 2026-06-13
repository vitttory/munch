package httpserver

import (
	"log/slog"
	"net/http"

	"munch/backend/internal/apimodel"

	"github.com/gin-gonic/gin"
)

func (h *handlers) fxUsdUah(c *gin.Context) {
	if h.fx == nil {
		jsonErr(c, http.StatusServiceUnavailable, "exchange rate unavailable")
		return
	}

	quote, err := h.fx.USDToUAH(c.Request.Context())
	if err != nil {
		slog.Error("fx usd-uah", "err", err)
		jsonErr(c, http.StatusBadGateway, "could not load exchange rate")
		return
	}

	c.JSON(http.StatusOK, apimodel.ExchangeRateResponse{
		From:      "USD",
		To:        "UAH",
		Rate:      quote.Rate,
		UpdatedAt: quote.UpdatedAt.UTC(),
	})
}
