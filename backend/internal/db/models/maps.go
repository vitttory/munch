package models

import "munch/backend/internal/domain"

func AllergenRowToDomain(r AllergenRow) domain.Allergen {
	return domain.Allergen{
		ID:       r.ID,
		Slug:     r.Slug,
		Label:    r.Label,
		Selected: r.Selected,
	}
}
