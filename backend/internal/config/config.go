package config

import (
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"
)

type Config struct {
	HTTPAddr           string
	DatabaseURL        string
	JWTSecret          []byte
	JWTTTL             time.Duration
	GoogleClientIDs    []string
	CORSAllowedOrigins []string
	LLMProvider        string
	GeminiAPIKey       string
	GeminiModel        string
	OpenAIAPIKey       string
	OpenAIModel        string
}

func Load() (*Config, error) {
	loadDotEnvOptional()

	addr := getenv("HTTP_ADDR", ":8080")
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		return nil, fmt.Errorf("DATABASE_URL is required")
	}

	secret := getenv("JWT_SECRET", "")
	if len(secret) < 32 {
		return nil, fmt.Errorf("JWT_SECRET must be at least 32 characters")
	}

	hours := getenvIntDefault("JWT_TTL_HOURS", 24*7)
	if hours <= 0 {
		hours = 168
	}

	googleRaw := getenv("GOOGLE_CLIENT_IDS", "")
	if strings.TrimSpace(googleRaw) == "" {
		return nil, fmt.Errorf("GOOGLE_CLIENT_IDS is required (comma-separated OAuth client IDs)")
	}
	var googleIDs []string
	for _, p := range strings.Split(googleRaw, ",") {
		s := strings.TrimSpace(p)
		if s != "" {
			googleIDs = append(googleIDs, s)
		}
	}

	corsRaw := os.Getenv("CORS_ALLOWED_ORIGINS")
	var cors []string
	if strings.TrimSpace(corsRaw) != "" {
		for _, p := range strings.Split(corsRaw, ",") {
			s := strings.TrimSpace(p)
			if s != "" {
				cors = append(cors, s)
			}
		}
	}

	return &Config{
		HTTPAddr:           addr,
		DatabaseURL:        dbURL,
		JWTSecret:          []byte(secret),
		JWTTTL:             time.Duration(hours) * time.Hour,
		GoogleClientIDs:    googleIDs,
		CORSAllowedOrigins: cors,
		LLMProvider:        getenv("LLM_PROVIDER", ""),
		GeminiAPIKey:       os.Getenv("GEMINI_API_KEY"),
		GeminiModel:        getenv("GEMINI_MODEL", "gemini-2.0-flash"),
		OpenAIAPIKey:       os.Getenv("OPENAI_API_KEY"),
		OpenAIModel:        getenv("OPENAI_MODEL", "gpt-4o-mini"),
	}, nil
}

func getenv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func getenvIntDefault(key string, def int) int {
	v := strings.TrimSpace(os.Getenv(key))
	if v == "" {
		return def
	}
	n, err := strconv.Atoi(v)
	if err != nil {
		return def
	}
	return n
}
