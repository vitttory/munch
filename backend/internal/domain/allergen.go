package domain

// Allergen catalog row with per-user selection state.
type Allergen struct {
	ID       int16
	Slug     string
	Label    string
	Selected bool
}
