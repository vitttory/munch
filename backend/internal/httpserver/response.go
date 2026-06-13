package httpserver

import (
	"munch/backend/internal/apimodel"

	"github.com/gin-gonic/gin"
)

func jsonErr(c *gin.Context, code int, msg string) {
	c.JSON(code, apimodel.ErrorBody{Error: msg})
}
