package models

import (
	"time"

	"munch/backend/internal/domain"

	"github.com/google/uuid"
)

type User struct {
	ID            uuid.UUID `gorm:"column:id;type:uuid;primaryKey;default:gen_random_uuid()"`
	GoogleSub     string    `gorm:"column:google_sub;uniqueIndex;not null"`
	Email         *string   `gorm:"column:email"`
	EmailVerified bool      `gorm:"column:email_verified;not null"`
	Name          *string   `gorm:"column:name"`
	PictureURL    *string   `gorm:"column:picture_url"`
	Currency      string    `gorm:"column:currency;not null;default:USD"`
	CreatedAt     time.Time `gorm:"column:created_at;not null"`
	UpdatedAt     time.Time `gorm:"column:updated_at;not null"`
}

func (User) TableName() string { return "users" }

func (u User) ToDomain() *domain.User {
	return &domain.User{
		ID:            u.ID,
		GoogleSub:     u.GoogleSub,
		Email:         u.Email,
		EmailVerified: u.EmailVerified,
		Name:          u.Name,
		PictureURL:    u.PictureURL,
		Currency:      u.Currency,
		CreatedAt:     u.CreatedAt,
		UpdatedAt:     u.UpdatedAt,
	}
}
