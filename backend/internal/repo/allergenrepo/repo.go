package allergenrepo

import (
	"context"
	"errors"

	"munch/backend/internal/db/models"
	"munch/backend/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

var (
	ErrNotFound     = errors.New("allergen not found")
	ErrUserNotFound = errors.New("user not found")
)

type Repository struct {
	db *gorm.DB
}

func New(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) ListForUser(ctx context.Context, userID uuid.UUID) ([]domain.Allergen, error) {
	const q = `
SELECT a.id, a.slug, a.label, (ua.user_id IS NOT NULL) AS selected
FROM allergens a
LEFT JOIN user_allergens ua ON ua.allergen_id = a.id AND ua.user_id = ?
ORDER BY a.sort_order, a.id
`
	var rows []models.AllergenRow
	if err := r.db.WithContext(ctx).Raw(q, userID).Scan(&rows).Error; err != nil {
		return nil, err
	}

	out := make([]domain.Allergen, 0, len(rows))
	for _, row := range rows {
		out = append(out, models.AllergenRowToDomain(row))
	}
	return out, nil
}

func (r *Repository) SetSelected(ctx context.Context, userID uuid.UUID, allergenID int16, selected bool) error {
	var userCount int64
	if err := r.db.WithContext(ctx).Model(&models.User{}).Where("id = ?", userID).Count(&userCount).Error; err != nil {
		return err
	}
	if userCount == 0 {
		return ErrUserNotFound
	}

	var allergenCount int64
	if err := r.db.WithContext(ctx).Model(&models.Allergen{}).Where("id = ?", allergenID).Count(&allergenCount).Error; err != nil {
		return err
	}
	if allergenCount == 0 {
		return ErrNotFound
	}

	if selected {
		link := models.UserAllergen{UserID: userID, AllergenID: allergenID}
		return r.db.WithContext(ctx).Clauses(clause.OnConflict{DoNothing: true}).Create(&link).Error
	}

	res := r.db.WithContext(ctx).Delete(&models.UserAllergen{}, "user_id = ? AND allergen_id = ?", userID, allergenID)
	return res.Error
}
