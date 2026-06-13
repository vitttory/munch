package models

import (
	"time"

	"munch/backend/internal/domain"

	"github.com/google/uuid"
)

type ShoppingList struct {
	ID        uuid.UUID `gorm:"column:id;type:uuid;primaryKey;default:gen_random_uuid()"`
	UserID    uuid.UUID `gorm:"column:user_id;type:uuid;not null;index"`
	Name      string    `gorm:"column:name;not null"`
	CreatedAt time.Time `gorm:"column:created_at;not null"`
	UpdatedAt time.Time `gorm:"column:updated_at;not null"`
	Items     []ShoppingListItem `gorm:"foreignKey:ListID"`
}

func (ShoppingList) TableName() string { return "shopping_lists" }

func (l ShoppingList) ToDomain() domain.ShoppingList {
	items := make([]domain.ShoppingListItem, 0, len(l.Items))
	for _, it := range l.Items {
		items = append(items, it.ToDomain())
	}
	return domain.ShoppingList{
		ID:        l.ID,
		UserID:    l.UserID,
		Name:      l.Name,
		CreatedAt: l.CreatedAt,
		UpdatedAt: l.UpdatedAt,
		Items:     items,
	}
}

type ShoppingListItem struct {
	ID        uuid.UUID `gorm:"column:id;type:uuid;primaryKey;default:gen_random_uuid()"`
	ListID    uuid.UUID `gorm:"column:list_id;type:uuid;not null;index"`
	Name      string    `gorm:"column:name;not null"`
	IsChecked bool      `gorm:"column:is_checked;not null"`
	SortOrder int       `gorm:"column:sort_order;not null"`
	CreatedAt time.Time `gorm:"column:created_at;not null"`
	UpdatedAt time.Time `gorm:"column:updated_at;not null"`
}

func (ShoppingListItem) TableName() string { return "shopping_list_items" }

func (i ShoppingListItem) ToDomain() domain.ShoppingListItem {
	return domain.ShoppingListItem{
		ID:        i.ID,
		ListID:    i.ListID,
		Name:      i.Name,
		IsChecked: i.IsChecked,
		SortOrder: i.SortOrder,
		CreatedAt: i.CreatedAt,
		UpdatedAt: i.UpdatedAt,
	}
}
