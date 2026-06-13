package httpserver

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// authUserID reads the JWT subject from context and returns the user UUID.
// On failure it writes a JSON error and returns (uuid.Nil, false).
func authUserID(c *gin.Context) (uuid.UUID, bool) {
	idStr, ok := userIDFromCtx(c)
	if !ok {
		jsonErr(c, http.StatusUnauthorized, msgMissingUserScope)
		return uuid.Nil, false
	}
	uid, err := uuid.Parse(idStr)
	if err != nil || uid == uuid.Nil {
		jsonErr(c, http.StatusUnauthorized, msgInvalidUserScope)
		return uuid.Nil, false
	}
	return uid, true
}
