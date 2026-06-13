package domain

import (
	"time"

	"github.com/google/uuid"
)

// ShoppingList is a user-owned grocery list.
type ShoppingList struct {
	ID        uuid.UUID
	UserID    uuid.UUID
	Name      string
	CreatedAt time.Time
	UpdatedAt time.Time
	Items     []ShoppingListItem
}

// ShoppingListItem is a single row on a shopping list.
type ShoppingListItem struct {
	ID        uuid.UUID
	ListID    uuid.UUID
	Name      string
	IsChecked bool
	SortOrder int
	CreatedAt time.Time
	UpdatedAt time.Time
}
