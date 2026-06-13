package models

import (
	"encoding/json"
	"time"

	"munch/backend/internal/domain"

	"github.com/google/uuid"
)

type SavedRecipe struct {
	ID               uuid.UUID `gorm:"column:id;type:uuid;primaryKey;default:gen_random_uuid()"`
	UserID           uuid.UUID `gorm:"column:user_id;type:uuid;not null;index"`
	Title            string    `gorm:"column:title;not null"`
	PrepTime         string    `gorm:"column:prep_time;not null"`
	IngredientBadges string    `gorm:"column:ingredient_badges;type:jsonb;not null"`
	MoneySaved       float64   `gorm:"column:money_saved;type:numeric(12,2);not null"`
	ColorValue       int64     `gorm:"column:color_value;not null"`
	Complexity       string    `gorm:"column:complexity;not null"`
	IconName         string    `gorm:"column:icon_name;not null"`
	Steps            string    `gorm:"column:steps;type:jsonb;not null"`
	Source           string    `gorm:"column:source;not null"`
	CreatedAt        time.Time `gorm:"column:created_at;not null"`
	UpdatedAt        time.Time `gorm:"column:updated_at;not null"`
}

func (SavedRecipe) TableName() string { return "saved_recipes" }

func decodeStringList(raw string) []string {
	if raw == "" {
		return nil
	}
	var out []string
	if err := json.Unmarshal([]byte(raw), &out); err != nil {
		return nil
	}
	return out
}

func (r SavedRecipe) ToDomain() domain.SavedRecipe {
	return domain.SavedRecipe{
		ID:               r.ID.String(),
		UserID:           r.UserID.String(),
		Title:            r.Title,
		PrepTime:         r.PrepTime,
		IngredientBadges: decodeStringList(r.IngredientBadges),
		MoneySaved:       r.MoneySaved,
		ColorValue:       int(r.ColorValue),
		Complexity:       r.Complexity,
		IconName:         r.IconName,
		Steps:            decodeStringList(r.Steps),
		Source:           r.Source,
		CreatedAt:        r.CreatedAt,
		UpdatedAt:        r.UpdatedAt,
	}
}
