package llm

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"

	"munch/backend/internal/domain"
)

const openAIBaseURL = "https://api.openai.com/v1"

// OpenAIClient calls the OpenAI Chat Completions API.
type OpenAIClient struct {
	apiKey string
	model  string
	base   string
	http   *http.Client
}

func NewOpenAIClient(apiKey, model string) *OpenAIClient {
	return &OpenAIClient{
		apiKey: apiKey,
		model:  model,
		base:   openAIBaseURL,
		http: &http.Client{
			Timeout: 90 * time.Second,
		},
	}
}

func (c *OpenAIClient) GenerateRecipes(ctx context.Context, req GenerateRequest) ([]domain.GeneratedRecipe, error) {
	body := openAIChatRequest{
		Model: c.model,
		Messages: []openAIMessage{
			{Role: "user", Content: buildRecipePrompt(req)},
		},
		Temperature: 0.65,
		ResponseFormat: &openAIResponseFormat{
			Type: "json_object",
		},
	}

	raw, err := json.Marshal(body)
	if err != nil {
		return nil, err
	}

	url := c.base + "/chat/completions"
	httpReq, err := http.NewRequestWithContext(ctx, http.MethodPost, url, bytes.NewReader(raw))
	if err != nil {
		return nil, err
	}
	httpReq.Header.Set("Content-Type", "application/json")
	httpReq.Header.Set("Authorization", "Bearer "+c.apiKey)

	resp, err := c.http.Do(httpReq)
	if err != nil {
		return nil, fmt.Errorf("openai request: %w", err)
	}
	defer resp.Body.Close()

	respBody, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("openai HTTP %d: %s", resp.StatusCode, truncateString(string(respBody), 512))
	}

	var parsed openAIChatResponse
	if err := json.Unmarshal(respBody, &parsed); err != nil {
		return nil, fmt.Errorf("openai response decode: %w", err)
	}
	if len(parsed.Choices) == 0 {
		return nil, fmt.Errorf("openai returned no choices")
	}

	text := openAIMessageText(parsed.Choices[0].Message.Content)
	return parseRecipesJSON(text)
}

func (c *OpenAIClient) RecognizeProducts(ctx context.Context, req RecognizeProductsRequest) ([]domain.RecognizedProduct, error) {
	mime := strings.TrimSpace(req.MimeType)
	if mime == "" {
		mime = "image/jpeg"
	}
	imageURL := fmt.Sprintf("data:%s;base64,%s", mime, strings.TrimSpace(req.ImageBase64))
	if strings.TrimSpace(req.ImageBase64) == "" {
		return nil, fmt.Errorf("image is required")
	}

	body := openAIChatRequest{
		Model: c.model,
		Messages: []openAIMessage{
			{
				Role: "user",
				Content: []openAIContentPart{
					{Type: "text", Text: buildRecognizePrompt(req.Mode, req.Locale, req.Currency)},
					{Type: "image_url", ImageURL: &openAIImageURL{URL: imageURL}},
				},
			},
		},
		Temperature: 0.2,
		ResponseFormat: &openAIResponseFormat{
			Type: "json_object",
		},
	}

	raw, err := json.Marshal(body)
	if err != nil {
		return nil, err
	}

	url := c.base + "/chat/completions"
	httpReq, err := http.NewRequestWithContext(ctx, http.MethodPost, url, bytes.NewReader(raw))
	if err != nil {
		return nil, err
	}
	httpReq.Header.Set("Content-Type", "application/json")
	httpReq.Header.Set("Authorization", "Bearer "+c.apiKey)

	resp, err := c.http.Do(httpReq)
	if err != nil {
		return nil, fmt.Errorf("openai request: %w", err)
	}
	defer resp.Body.Close()

	respBody, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("openai HTTP %d: %s", resp.StatusCode, truncateString(string(respBody), 512))
	}

	var parsed openAIChatResponse
	if err := json.Unmarshal(respBody, &parsed); err != nil {
		return nil, fmt.Errorf("openai response decode: %w", err)
	}
	if len(parsed.Choices) == 0 {
		return nil, fmt.Errorf("openai returned no choices")
	}

	text := openAIMessageText(parsed.Choices[0].Message.Content)
	return parseRecognizedProductsJSON(text, req.Currency, req.Mode)
}

func openAIMessageText(content any) string {
	switch v := content.(type) {
	case string:
		return strings.TrimSpace(v)
	default:
		return strings.TrimSpace(fmt.Sprintf("%v", v))
	}
}

type openAIChatRequest struct {
	Model          string               `json:"model"`
	Messages       []openAIMessage      `json:"messages"`
	Temperature    float64              `json:"temperature"`
	ResponseFormat *openAIResponseFormat `json:"response_format,omitempty"`
}

type openAIMessage struct {
	Role    string `json:"role"`
	Content any    `json:"content"`
}

type openAIContentPart struct {
	Type     string         `json:"type"`
	Text     string         `json:"text,omitempty"`
	ImageURL *openAIImageURL `json:"image_url,omitempty"`
}

type openAIImageURL struct {
	URL string `json:"url"`
}

type openAIResponseFormat struct {
	Type string `json:"type"`
}

type openAIChatResponse struct {
	Choices []struct {
		Message openAIMessage `json:"message"`
	} `json:"choices"`
}
