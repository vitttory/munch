package auth

import (
	"context"
	"errors"
	"fmt"

	"google.golang.org/api/idtoken"
)

var ErrInvalidGoogleToken = errors.New("invalid Google ID token")

// ValidateGoogleIDToken verifies the JWT from Google Sign-In (mobile/Web).
// Audience must match one of the project's OAuth client IDs (Android/iOS/Web).
func ValidateGoogleIDToken(ctx context.Context, rawToken string, acceptedAudiences []string) (*idtoken.Payload, error) {
	if rawToken == "" {
		return nil, ErrInvalidGoogleToken
	}
	var lastErr error
	for _, aud := range acceptedAudiences {
		payload, err := idtoken.Validate(ctx, rawToken, aud)
		if err == nil {
			return payload, nil
		}
		lastErr = err
	}
	if lastErr != nil {
		return nil, fmt.Errorf("%w: %v", ErrInvalidGoogleToken, lastErr)
	}
	return nil, ErrInvalidGoogleToken
}
