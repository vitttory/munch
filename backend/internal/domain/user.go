package domain

import (
	"time"

	"github.com/google/uuid"
)

// User persisted row (PII minimized for MVP).
type User struct {
	ID            uuid.UUID
	GoogleSub     string
	Email         *string
	EmailVerified bool
	Name          *string
	PictureURL    *string
	Currency      string
	CreatedAt     time.Time
	UpdatedAt     time.Time
}
