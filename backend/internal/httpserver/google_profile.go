package httpserver

import (
	"fmt"
	"strings"

	"google.golang.org/api/idtoken"
)

func googleProfileFromPayload(p *idtoken.Payload) (googleSub string, email *string, emailVerified bool, name, picture *string, err error) {
	if p == nil {
		return "", nil, false, nil, nil, fmt.Errorf("empty payload")
	}
	sub := strings.TrimSpace(p.Subject)
	if sub == "" {
		return "", nil, false, nil, nil, fmt.Errorf("missing sub")
	}
	email = stringClaim(p, "email")
	emailVerified = boolClaim(p, "email_verified")
	name = stringClaim(p, "name")
	picture = stringClaim(p, "picture")
	return sub, email, emailVerified, name, picture, nil
}

func stringClaim(p *idtoken.Payload, key string) *string {
	if p.Claims == nil {
		return nil
	}
	raw, ok := p.Claims[key]
	if !ok || raw == nil {
		return nil
	}
	s, ok := raw.(string)
	if !ok {
		return nil
	}
	s = strings.TrimSpace(s)
	if s == "" {
		return nil
	}
	return &s
}

func boolClaim(p *idtoken.Payload, key string) bool {
	if p.Claims == nil {
		return false
	}
	raw, ok := p.Claims[key]
	if !ok || raw == nil {
		return false
	}
	switch v := raw.(type) {
	case bool:
		return v
	case string:
		return strings.EqualFold(strings.TrimSpace(v), "true")
	default:
		return false
	}
}
