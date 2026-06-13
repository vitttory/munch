package reciperepo

import (
	"context"
	"encoding/json"
	"errors"
	"strings"
	"time"

	"munch/backend/internal/db/models"
	"munch/backend/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

const whereRecipeOwnedByUser = "id = ? AND user_id = ?"

var (
	ErrRecipeNotFound   = errors.New("recipe not found")
	ErrTitleRequired    = errors.New("recipe title is required")
	ErrNoFieldsToUpdate = errors.New("no fields to update")
)

type Repository struct {
	db *gorm.DB
}

func New(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) ListForUser(ctx context.Context, userID uuid.UUID) ([]domain.SavedRecipe, error) {
	var rows []models.SavedRecipe
	if err := r.db.WithContext(ctx).
		Where("user_id = ?", userID).
		Order("updated_at DESC, title ASC").
		Find(&rows).Error; err != nil {
		return nil, err
	}
	out := make([]domain.SavedRecipe, 0, len(rows))
	for _, row := range rows {
		out = append(out, row.ToDomain())
	}
	return out, nil
}

func (r *Repository) GetByID(ctx context.Context, userID, recipeID uuid.UUID) (*domain.SavedRecipe, error) {
	row, err := r.findRecipe(ctx, userID, recipeID)
	if err != nil {
		return nil, err
	}
	d := row.ToDomain()
	return &d, nil
}

type CreateInput struct {
	Title            string
	PrepTime         string
	IngredientBadges []string
	MoneySaved       float64
	ColorValue       int
	Complexity       string
	IconName         string
	Steps            []string
	Source           string
}

func (r *Repository) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (*domain.SavedRecipe, error) {
	title := strings.TrimSpace(in.Title)
	if title == "" {
		return nil, ErrTitleRequired
	}

	badges, err := encodeStringList(in.IngredientBadges)
	if err != nil {
		return nil, err
	}
	steps, err := encodeStringList(in.Steps)
	if err != nil {
		return nil, err
	}

	source := strings.TrimSpace(in.Source)
	if source == "" {
		source = "ai"
	}

	now := time.Now().UTC()
	row := models.SavedRecipe{
		UserID:           userID,
		Title:            title,
		PrepTime:         defaultPrepTime(in.PrepTime),
		IngredientBadges: string(badges),
		MoneySaved:       in.MoneySaved,
		ColorValue:       int64(in.ColorValue),
		Complexity:       defaultComplexity(in.Complexity),
		IconName:         defaultIconName(in.IconName),
		Steps:            string(steps),
		Source:           source,
		CreatedAt:        now,
		UpdatedAt:        now,
	}
	if err := r.db.WithContext(ctx).Create(&row).Error; err != nil {
		return nil, err
	}
	d := row.ToDomain()
	return &d, nil
}

type UpdateInput struct {
	Title            *string
	PrepTime         *string
	IngredientBadges *[]string
	MoneySaved       *float64
	ColorValue       *int
	Complexity       *string
	IconName         *string
	Steps            *[]string
}

func (r *Repository) Update(
	ctx context.Context,
	userID, recipeID uuid.UUID,
	in UpdateInput,
) (*domain.SavedRecipe, error) {
	if _, err := r.findRecipe(ctx, userID, recipeID); err != nil {
		return nil, err
	}

	updates := map[string]interface{}{"updated_at": time.Now().UTC()}
	if in.Title != nil {
		trimmed := strings.TrimSpace(*in.Title)
		if trimmed == "" {
			return nil, ErrTitleRequired
		}
		updates["title"] = trimmed
	}
	if in.PrepTime != nil {
		updates["prep_time"] = defaultPrepTime(*in.PrepTime)
	}
	if in.IngredientBadges != nil {
		raw, err := encodeStringList(*in.IngredientBadges)
		if err != nil {
			return nil, err
		}
		updates["ingredient_badges"] = string(raw)
	}
	if in.MoneySaved != nil {
		updates["money_saved"] = *in.MoneySaved
	}
	if in.ColorValue != nil {
		updates["color_value"] = int64(*in.ColorValue)
	}
	if in.Complexity != nil {
		updates["complexity"] = defaultComplexity(*in.Complexity)
	}
	if in.IconName != nil {
		updates["icon_name"] = defaultIconName(*in.IconName)
	}
	if in.Steps != nil {
		raw, err := encodeStringList(*in.Steps)
		if err != nil {
			return nil, err
		}
		updates["steps"] = string(raw)
	}
	if len(updates) == 1 {
		return nil, ErrNoFieldsToUpdate
	}

	res := r.db.WithContext(ctx).Model(&models.SavedRecipe{}).
		Where(whereRecipeOwnedByUser, recipeID, userID).
		Updates(updates)
	if res.Error != nil {
		return nil, res.Error
	}
	if res.RowsAffected == 0 {
		return nil, ErrRecipeNotFound
	}
	return r.GetByID(ctx, userID, recipeID)
}

func (r *Repository) Delete(ctx context.Context, userID, recipeID uuid.UUID) error {
	res := r.db.WithContext(ctx).
		Where(whereRecipeOwnedByUser, recipeID, userID).
		Delete(&models.SavedRecipe{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return ErrRecipeNotFound
	}
	return nil
}

func (r *Repository) findRecipe(
	ctx context.Context,
	userID, recipeID uuid.UUID,
) (*models.SavedRecipe, error) {
	var row models.SavedRecipe
	err := r.db.WithContext(ctx).
		Where(whereRecipeOwnedByUser, recipeID, userID).
		First(&row).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, ErrRecipeNotFound
	}
	if err != nil {
		return nil, err
	}
	return &row, nil
}

func encodeStringList(items []string) ([]byte, error) {
	if items == nil {
		items = []string{}
	}
	return json.Marshal(items)
}

func defaultPrepTime(raw string) string {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return "30 min"
	}
	return raw
}

func defaultComplexity(raw string) string {
	raw = strings.ToLower(strings.TrimSpace(raw))
	switch raw {
	case "easy", "medium", "hard":
		return raw
	default:
		return "medium"
	}
}

func defaultIconName(raw string) string {
	raw = strings.ToLower(strings.TrimSpace(raw))
	switch raw {
	case "ramen", "rice", "salad", "taco", "soup", "manual":
		return raw
	default:
		return "manual"
	}
}
