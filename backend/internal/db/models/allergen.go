package models

import (
	"time"

	"github.com/google/uuid"
)

type Allergen struct {
	ID        int16  `gorm:"column:id;primaryKey"`
	Slug      string `gorm:"column:slug;uniqueIndex;not null"`
	Label     string `gorm:"column:label;not null"`
	SortOrder int16  `gorm:"column:sort_order;not null"`
}

func (Allergen) TableName() string { return "allergens" }

type UserAllergen struct {
	UserID     uuid.UUID `gorm:"column:user_id;type:uuid;primaryKey"`
	AllergenID int16     `gorm:"column:allergen_id;primaryKey"`
	CreatedAt  time.Time `gorm:"column:created_at;not null"`
}

func (UserAllergen) TableName() string { return "user_allergens" }

// AllergenRow is a scan target for list queries with selection state.
type AllergenRow struct {
	ID       int16  `gorm:"column:id"`
	Slug     string `gorm:"column:slug"`
	Label    string `gorm:"column:label"`
	Selected bool   `gorm:"column:selected"`
}
