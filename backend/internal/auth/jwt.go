package auth

import (
	"errors"
	"fmt"
	"time"

	"munch/backend/internal/config"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/uuid"
)

var ErrJWTInvalid = errors.New("invalid access token")

func MintAccessToken(cfg *config.Config, userID uuid.UUID) (string, error) {
	now := time.Now()
	claims := jwt.RegisteredClaims{
		Issuer:    "munch",
		IssuedAt:  jwt.NewNumericDate(now),
		ExpiresAt: jwt.NewNumericDate(now.Add(cfg.JWTTTL)),
		Subject:   userID.String(),
	}
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return token.SignedString(cfg.JWTSecret)
}

func ParseAccessToken(cfg *config.Config, raw string) (uuid.UUID, error) {
	if raw == "" {
		return uuid.Nil, ErrJWTInvalid
	}
	parsed, err := jwt.ParseWithClaims(raw, &jwt.RegisteredClaims{}, func(token *jwt.Token) (any, error) {
		if token.Method != jwt.SigningMethodHS256 {
			return nil, fmt.Errorf("unexpected alg %v", token.Header["alg"])
		}
		return cfg.JWTSecret, nil
	})
	if err != nil || !parsed.Valid {
		return uuid.Nil, ErrJWTInvalid
	}
	c, ok := parsed.Claims.(*jwt.RegisteredClaims)
	if !ok || c.Subject == "" {
		return uuid.Nil, ErrJWTInvalid
	}
	id, err := uuid.Parse(c.Subject)
	if err != nil || id == uuid.Nil {
		return uuid.Nil, ErrJWTInvalid
	}
	return id, nil
}
