package apimodel

import (
	"time"

	"munch/backend/internal/domain"
)

type ShoppingListItemResponse struct {
	ID        string `json:"id"`
	Name      string `json:"name"`
	IsChecked bool   `json:"is_checked"`
}

type ShoppingListResponse struct {
	ID        string                     `json:"id"`
	Name      string                     `json:"name"`
	CreatedAt time.Time                  `json:"created_at"`
	UpdatedAt time.Time                  `json:"updated_at"`
	Items     []ShoppingListItemResponse `json:"items"`
}

type ShoppingListsResponse struct {
	Lists []ShoppingListResponse `json:"lists"`
}

type CreateShoppingListBody struct {
	Name string `json:"name"`
}

type PatchShoppingListBody struct {
	Name string `json:"name"`
}

type CreateShoppingListItemBody struct {
	Name string `json:"name" binding:"required"`
}

type PatchShoppingListItemBody struct {
	Name      *string `json:"name"`
	IsChecked *bool   `json:"is_checked"`
}

func ShoppingListItemResponseFromDomain(i domain.ShoppingListItem) ShoppingListItemResponse {
	return ShoppingListItemResponse{
		ID:        i.ID.String(),
		Name:      i.Name,
		IsChecked: i.IsChecked,
	}
}

func ShoppingListResponseFromDomain(l domain.ShoppingList) ShoppingListResponse {
	items := make([]ShoppingListItemResponse, 0, len(l.Items))
	for _, it := range l.Items {
		items = append(items, ShoppingListItemResponseFromDomain(it))
	}
	return ShoppingListResponse{
		ID:        l.ID.String(),
		Name:      l.Name,
		CreatedAt: l.CreatedAt.UTC(),
		UpdatedAt: l.UpdatedAt.UTC(),
		Items:     items,
	}
}

func ShoppingListsResponseFromDomain(lists []domain.ShoppingList) ShoppingListsResponse {
	out := make([]ShoppingListResponse, 0, len(lists))
	for _, l := range lists {
		out = append(out, ShoppingListResponseFromDomain(l))
	}
	return ShoppingListsResponse{Lists: out}
}
