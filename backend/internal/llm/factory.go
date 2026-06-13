package llm

import (
	"fmt"
	"strings"

	"munch/backend/internal/config"
)

// NewProvider returns an LLM provider from config, or nil when disabled.
func NewProvider(cfg *config.Config) (Provider, error) {
	provider := strings.ToLower(strings.TrimSpace(cfg.LLMProvider))
	switch provider {
	case "", "none", "off":
		return nil, nil
	case "gemini":
		if strings.TrimSpace(cfg.GeminiAPIKey) == "" {
			return nil, fmt.Errorf("GEMINI_API_KEY is required when LLM_PROVIDER=gemini")
		}
		model := cfg.GeminiModel
		if model == "" {
			model = "gemini-2.0-flash"
		}
		return NewGeminiClient(cfg.GeminiAPIKey, model), nil
	case "openai":
		if strings.TrimSpace(cfg.OpenAIAPIKey) == "" {
			return nil, fmt.Errorf("OPENAI_API_KEY is required when LLM_PROVIDER=openai")
		}
		model := cfg.OpenAIModel
		if model == "" {
			model = "gpt-4o-mini"
		}
		return NewOpenAIClient(cfg.OpenAIAPIKey, model), nil
	default:
		return nil, fmt.Errorf("unsupported LLM_PROVIDER %q", cfg.LLMProvider)
	}
}
