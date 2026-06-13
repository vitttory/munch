package shoppinglistrepo

import (
	"context"
	"errors"
	"strings"
	"time"

	"munch/backend/internal/db/models"
	"munch/backend/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

const (
	whereListOwnedByUser = "id = ? AND user_id = ?"
	whereItemInList      = "id = ? AND list_id = ?"
)

var (
	ErrListNotFound     = errors.New("shopping list not found")
	ErrItemNotFound     = errors.New("shopping list item not found")
	ErrItemNameRequired = errors.New("item name is required")
	ErrNoFieldsToUpdate = errors.New("no fields to update")
)

type Repository struct {
	db *gorm.DB
}

func New(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func itemsPreload(db *gorm.DB) *gorm.DB {
	return db.Order("sort_order ASC, created_at ASC")
}

func (r *Repository) ListForUser(ctx context.Context, userID uuid.UUID) ([]domain.ShoppingList, error) {
	var rows []models.ShoppingList
	if err := r.db.WithContext(ctx).
		Preload("Items", itemsPreload).
		Where("user_id = ?", userID).
		Order("updated_at DESC, created_at DESC").
		Find(&rows).Error; err != nil {
		return nil, err
	}

	out := make([]domain.ShoppingList, 0, len(rows))
	for _, row := range rows {
		out = append(out, row.ToDomain())
	}
	return out, nil
}

func (r *Repository) GetByID(ctx context.Context, userID, listID uuid.UUID) (*domain.ShoppingList, error) {
	row, err := r.findList(ctx, userID, listID)
	if err != nil {
		return nil, err
	}
	d := row.ToDomain()
	return &d, nil
}

func (r *Repository) Create(ctx context.Context, userID uuid.UUID, name string) (*domain.ShoppingList, error) {
	now := time.Now().UTC()
	row := models.ShoppingList{
		UserID:    userID,
		Name:      strings.TrimSpace(name),
		CreatedAt: now,
		UpdatedAt: now,
		Items:     []models.ShoppingListItem{},
	}
	if err := r.db.WithContext(ctx).Create(&row).Error; err != nil {
		return nil, err
	}
	d := row.ToDomain()
	return &d, nil
}

func (r *Repository) UpdateName(ctx context.Context, userID, listID uuid.UUID, name string) (*domain.ShoppingList, error) {
	if _, err := r.findList(ctx, userID, listID); err != nil {
		return nil, err
	}

	now := time.Now().UTC()
	res := r.db.WithContext(ctx).Model(&models.ShoppingList{}).
		Where(whereListOwnedByUser, listID, userID).
		Updates(map[string]interface{}{
			"name":       strings.TrimSpace(name),
			"updated_at": now,
		})
	if res.Error != nil {
		return nil, res.Error
	}
	if res.RowsAffected == 0 {
		return nil, ErrListNotFound
	}
	return r.GetByID(ctx, userID, listID)
}

func (r *Repository) Delete(ctx context.Context, userID, listID uuid.UUID) error {
	res := r.db.WithContext(ctx).
		Where(whereListOwnedByUser, listID, userID).
		Delete(&models.ShoppingList{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return ErrListNotFound
	}
	return nil
}

func (r *Repository) AddItem(ctx context.Context, userID, listID uuid.UUID, name string) (*domain.ShoppingList, error) {
	if _, err := r.findList(ctx, userID, listID); err != nil {
		return nil, err
	}

	trimmed := strings.TrimSpace(name)
	if trimmed == "" {
		return nil, ErrItemNameRequired
	}

	var nextOrder int
	if err := r.db.WithContext(ctx).Model(&models.ShoppingListItem{}).
		Where("list_id = ?", listID).
		Select("COALESCE(MAX(sort_order), -1)").
		Scan(&nextOrder).Error; err != nil {
		return nil, err
	}

	now := time.Now().UTC()
	item := models.ShoppingListItem{
		ListID:    listID,
		Name:      trimmed,
		IsChecked: false,
		SortOrder: nextOrder + 1,
		CreatedAt: now,
		UpdatedAt: now,
	}
	if err := r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := tx.Create(&item).Error; err != nil {
			return err
		}
		return tx.Model(&models.ShoppingList{}).
			Where(whereListOwnedByUser, listID, userID).
			Update("updated_at", now).Error
	}); err != nil {
		return nil, err
	}

	return r.GetByID(ctx, userID, listID)
}

func (r *Repository) UpdateItem(
	ctx context.Context,
	userID, listID, itemID uuid.UUID,
	name *string,
	isChecked *bool,
) (*domain.ShoppingList, error) {
	if _, err := r.findList(ctx, userID, listID); err != nil {
		return nil, err
	}

	updates := map[string]interface{}{
		"updated_at": time.Now().UTC(),
	}
	if name != nil {
		trimmed := strings.TrimSpace(*name)
		if trimmed == "" {
			return nil, ErrItemNameRequired
		}
		updates["name"] = trimmed
	}
	if isChecked != nil {
		updates["is_checked"] = *isChecked
	}
	if len(updates) == 1 {
		return nil, ErrNoFieldsToUpdate
	}

	res := r.db.WithContext(ctx).Model(&models.ShoppingListItem{}).
		Where(whereItemInList, itemID, listID).
		Updates(updates)
	if res.Error != nil {
		return nil, res.Error
	}
	if res.RowsAffected == 0 {
		return nil, ErrItemNotFound
	}

	now := time.Now().UTC()
	if err := r.db.WithContext(ctx).Model(&models.ShoppingList{}).
		Where(whereListOwnedByUser, listID, userID).
		Update("updated_at", now).Error; err != nil {
		return nil, err
	}

	return r.GetByID(ctx, userID, listID)
}

func (r *Repository) DeleteItem(ctx context.Context, userID, listID, itemID uuid.UUID) (*domain.ShoppingList, error) {
	if _, err := r.findList(ctx, userID, listID); err != nil {
		return nil, err
	}

	now := time.Now().UTC()
	err := r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		res := tx.Where(whereItemInList, itemID, listID).
			Delete(&models.ShoppingListItem{})
		if res.Error != nil {
			return res.Error
		}
		if res.RowsAffected == 0 {
			return ErrItemNotFound
		}
		return tx.Model(&models.ShoppingList{}).
			Where(whereListOwnedByUser, listID, userID).
			Update("updated_at", now).Error
	})
	if err != nil {
		return nil, err
	}
	return r.GetByID(ctx, userID, listID)
}

func (r *Repository) findList(ctx context.Context, userID, listID uuid.UUID) (*models.ShoppingList, error) {
	var row models.ShoppingList
	err := r.db.WithContext(ctx).
		Preload("Items", itemsPreload).
		Where(whereListOwnedByUser, listID, userID).
		First(&row).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, ErrListNotFound
	}
	if err != nil {
		return nil, err
	}
	return &row, nil
}
