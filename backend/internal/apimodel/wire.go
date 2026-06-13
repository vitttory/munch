package apimodel

import (
	"time"

	"munch/backend/internal/domain"
)

// Wire types for Gin/JSON stay here so transports don’t swell with model noise.

type ErrorBody struct {
	Error string `json:"error"`
}

type AuthGoogleBody struct {
	IDToken string `json:"id_token" binding:"required"`
}

type AuthResponse struct {
	AccessToken string       `json:"access_token"`
	TokenType   string       `json:"token_type"`
	ExpiresIn   int64        `json:"expires_in"`
	User        UserResponse `json:"user"`
}

type UserResponse struct {
	ID            string    `json:"id"`
	Email         *string   `json:"email,omitempty"`
	EmailVerified bool      `json:"email_verified"`
	Name          *string   `json:"name,omitempty"`
	PictureURL    *string   `json:"picture_url,omitempty"`
	Currency      string    `json:"currency"`
	CreatedAt     time.Time `json:"created_at"`
	UpdatedAt     time.Time `json:"updated_at"`
}

type PatchUserBody struct {
	Currency *string `json:"currency"`
}

type AllergenResponse struct {
	ID       int16  `json:"id"`
	Slug     string `json:"slug"`
	Selected bool   `json:"selected"`
}

type AllergensListResponse struct {
	Allergens []AllergenResponse `json:"allergens"`
}

type PatchAllergenBody struct {
	ID       int16 `json:"id" binding:"required"`
	Selected bool  `json:"selected"`
}

func UserResponseFromDomain(u *domain.User) UserResponse {
	if u == nil {
		return UserResponse{}
	}
	return UserResponse{
		ID:            u.ID.String(),
		Email:         cloneStrPtr(u.Email),
		EmailVerified: u.EmailVerified,
		Name:          cloneStrPtr(u.Name),
		PictureURL:    cloneStrPtr(u.PictureURL),
		Currency:      u.Currency,
		CreatedAt:     u.CreatedAt.UTC(),
		UpdatedAt:     u.UpdatedAt.UTC(),
	}
}

func AllergenResponseFromDomain(a domain.Allergen) AllergenResponse {
	return AllergenResponse{
		ID:       a.ID,
		Slug:     a.Slug,
		Selected: a.Selected,
	}
}

func AllergensListFromDomain(items []domain.Allergen) AllergensListResponse {
	out := make([]AllergenResponse, 0, len(items))
	for _, a := range items {
		out = append(out, AllergenResponseFromDomain(a))
	}
	return AllergensListResponse{Allergens: out}
}

func cloneStrPtr(p *string) *string {
	if p == nil {
		return nil
	}
	cp := *p
	return &cp
}
