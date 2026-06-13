package userrepo

import (
	"context"
	"errors"
	"strings"
	"time"

	"munch/backend/internal/db/models"
	"munch/backend/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

var ErrNotFound = errors.New("user not found")
var ErrInvalidCurrency = errors.New("currency must be USD or UAH")

type Repository struct {
	db *gorm.DB
}

func New(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) UpsertGoogleUser(ctx context.Context, googleSub string, email *string, emailVerified bool, name, pictureURL *string) (*domain.User, error) {
	row := models.User{
		GoogleSub:     googleSub,
		Email:         email,
		EmailVerified: emailVerified,
		Name:          name,
		PictureURL:    pictureURL,
	}

	err := r.db.WithContext(ctx).Clauses(clause.OnConflict{
		Columns: []clause.Column{{Name: "google_sub"}},
		DoUpdates: clause.Assignments(map[string]interface{}{
			"email":          gorm.Expr("COALESCE(EXCLUDED.email, users.email)"),
			"email_verified": gorm.Expr("CASE WHEN EXCLUDED.email IS NOT NULL THEN EXCLUDED.email_verified ELSE users.email_verified END"),
			"name":           gorm.Expr("COALESCE(EXCLUDED.name, users.name)"),
			"picture_url":    gorm.Expr("COALESCE(EXCLUDED.picture_url, users.picture_url)"),
			"updated_at":     gorm.Expr("now()"),
		}),
	}).Create(&row).Error
	if err != nil {
		return nil, err
	}

	// Reload full row (timestamps, id on insert).
	var saved models.User
	if err := r.db.WithContext(ctx).Where("google_sub = ?", googleSub).First(&saved).Error; err != nil {
		return nil, err
	}
	return saved.ToDomain(), nil
}

func (r *Repository) ByID(ctx context.Context, id uuid.UUID) (*domain.User, error) {
	var row models.User
	err := r.db.WithContext(ctx).Where("id = ?", id).First(&row).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	return row.ToDomain(), nil
}

func (r *Repository) DeleteByID(ctx context.Context, id uuid.UUID) error {
	res := r.db.WithContext(ctx).Delete(&models.User{}, "id = ?", id)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return ErrNotFound
	}
	return nil
}

func normalizeCurrency(raw string) (string, error) {
	switch strings.ToUpper(strings.TrimSpace(raw)) {
	case "USD", "UAH":
		return strings.ToUpper(strings.TrimSpace(raw)), nil
	default:
		return "", ErrInvalidCurrency
	}
}

func (r *Repository) UpdateCurrency(ctx context.Context, id uuid.UUID, currency string) (*domain.User, error) {
	normalized, err := normalizeCurrency(currency)
	if err != nil {
		return nil, err
	}

	res := r.db.WithContext(ctx).Model(&models.User{}).
		Where("id = ?", id).
		Updates(map[string]interface{}{
			"currency":   normalized,
			"updated_at": time.Now().UTC(),
		})
	if res.Error != nil {
		return nil, res.Error
	}
	if res.RowsAffected == 0 {
		return nil, ErrNotFound
	}
	return r.ByID(ctx, id)
}
