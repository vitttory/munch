package llm

import (
	"encoding/json"
	"fmt"
	"strings"
	"time"

	"munch/backend/internal/domain"
)

func buildRecognizePrompt(mode RecognizeProductsMode, locale, currency string) string {
	if mode == RecognizeModeExpiry {
		return buildRecognizeExpiryPrompt(locale)
	}

	cats := strings.Join(domain.ProductCategoryIDs, ", ")
	lang := recognizeOutputLanguage(locale)
	curHint := recognizeCurrencyHint(currency)

	nameExamples := `Examples (English): "Chobani Greek yogurt", "Flint crackers", "Morshynska water", "Organic bananas"`
	if lang == "Ukrainian" {
		nameExamples = `Examples (Ukrainian): "Сухарики Flint", "Вода Morshynska", "Молоко Простоквашино 2%", "Банани", "Сир Galbani"`
	}

	base := fmt.Sprintf(`You analyze food images for a pantry app. Respond with JSON only.

User language for product names: %s
User currency for prices: %s

Allowed category values (use exactly one per item): %s

Output schema:
{"items":[{"name":"string","category":"category_id","quantity":number,"expiry_date":"YYYY-MM-DD or null","price":number or null,"confidence":0.0-1.0}]}

Naming rules:
- Write every "name" in %s.
- Include brand/manufacturer when visible on packaging or receipt (Latin brands OK: Flint, Morshynska, Coca-Cola).
- Format: brand + product type, natural for the user language.
%s
- Do NOT put counts in the name (no "x2", "×3", "(2)") — use quantity instead.

Quantity rules:
- quantity is an integer >= 1 (how many identical items).
- Merge identical products into ONE row with combined quantity.
- Do NOT list the same product twice.
- Receipts: same SKU on multiple lines → one item, quantity = total count, price = sum of line totals.
- Photos: count identical visible items (e.g. four apples → quantity 4).

General rules:
- category MUST be from the allowed list.
- expiry_date ONLY if clearly visible on packaging; otherwise null. Never guess.
- confidence reflects name + category certainty.
- Maximum 30 items.`, lang, curHint, cats, lang, nameExamples)

	priceRules := `
Price rules:
- price is a JSON number only (no currency symbols), or null.
- For photos: price only if a shelf tag or printed price is clearly visible; otherwise null.
- For receipts: use the line TOTAL (rightmost amount paid for that food line after qty/discounts on the same row).
- Do NOT use per-kg/per-liter unit price when a line total exists.
- Do NOT invent prices. Do NOT use subtotal/tax/payment rows as item prices.
- Match receipt currency (%s).`

	base += fmt.Sprintf(priceRules, curHint)

	switch mode {
	case RecognizeModeReceipt:
		return base + `

This image is a store receipt. Extract ONLY edible grocery/food items.
EXCLUDE: tax, VAT, subtotal, payment, change, bags, cleaning, paper goods, pet food, alcohol if unsure, loyalty, discounts summary lines.
Include: produce, dairy, meat, fish, bakery, frozen food, beverages, snacks, canned goods.`
	default:
		return base + `

This image shows food in a fridge, pantry, counter, or grocery bag. List every distinct food item you can identify.`
	}
}

func buildRecognizeExpiryPrompt(locale string) string {
	lang := recognizeOutputLanguage(locale)
	return fmt.Sprintf(`You read expiry / best-before dates printed on food packaging labels. Respond with JSON only.

Output schema:
{"expiry_date":"YYYY-MM-DD or null","confidence":0.0-1.0}

Rules:
- Read ONLY the printed expiry, best-before, or use-by date on the label.
- Recognize labels such as: Best before, Use by, Exp, BB, UB, Придатний до, Годен до, Спожити до.
- Parse visible formats: DD.MM.YYYY, DD/MM/YY, MM/DD/YYYY, YYYY-MM-DD, dot-matrix stamps.
- expiry_date must be ISO YYYY-MM-DD, or null if no date is clearly visible.
- Never guess from product type or shelf life.
- confidence reflects how clearly the date text is visible and unambiguous.
- User context language: %s`, lang)
}

type recognizeExpiryJSON struct {
	ExpiryDate *string  `json:"expiry_date"`
	Confidence *float64 `json:"confidence"`
}

func parseRecognizedExpiryJSON(text string) ([]domain.RecognizedProduct, error) {
	text = strings.TrimSpace(text)
	if text == "" {
		return nil, fmt.Errorf("empty model response")
	}

	var payload recognizeExpiryJSON
	if err := json.Unmarshal([]byte(text), &payload); err != nil {
		return nil, fmt.Errorf("parse expiry JSON: %w", err)
	}

	var expiry *time.Time
	if payload.ExpiryDate != nil {
		raw := strings.TrimSpace(*payload.ExpiryDate)
		if raw != "" && !strings.EqualFold(raw, "null") {
			t, err := time.Parse("2006-01-02", raw)
			if err == nil {
				expiry = &t
			}
		}
	}
	if expiry == nil {
		return nil, fmt.Errorf("no expiry date detected")
	}

	conf := 0.75
	if payload.Confidence != nil && *payload.Confidence >= 0 && *payload.Confidence <= 1 {
		conf = *payload.Confidence
	}

	return []domain.RecognizedProduct{{
		Name:       "expiry",
		Category:   "produce",
		Quantity:   1,
		ExpiryDate: expiry,
		Confidence: conf,
	}}, nil
}

type recognizeItemsJSON struct {
	Items []recognizedItemJSON `json:"items"`
}

type recognizedItemJSON struct {
	Name       string   `json:"name"`
	Category   string   `json:"category"`
	Quantity   *float64 `json:"quantity"`
	ExpiryDate *string  `json:"expiry_date"`
	Price      *float64 `json:"price"`
	Confidence *float64 `json:"confidence"`
}

func parseRecognizedProductsJSON(text, currency string, mode RecognizeProductsMode) ([]domain.RecognizedProduct, error) {
	if mode == RecognizeModeExpiry {
		return parseRecognizedExpiryJSON(text)
	}

	text = strings.TrimSpace(text)
	if text == "" {
		return nil, fmt.Errorf("empty model response")
	}

	var payload recognizeItemsJSON
	if err := json.Unmarshal([]byte(text), &payload); err != nil {
		return nil, fmt.Errorf("parse recognize JSON: %w", err)
	}

	out := make([]domain.RecognizedProduct, 0, len(payload.Items))
	for _, item := range payload.Items {
		name := strings.TrimSpace(item.Name)
		if name == "" {
			continue
		}
		category := domain.NormalizeProductCategory(item.Category)
		if !domain.IsValidProductCategory(category) {
			category = "produce"
		}

		var expiry *time.Time
		if item.ExpiryDate != nil {
			raw := strings.TrimSpace(*item.ExpiryDate)
			if raw != "" && !strings.EqualFold(raw, "null") {
				t, err := time.Parse("2006-01-02", raw)
				if err == nil {
					expiry = &t
				}
			}
		}

		conf := 0.75
		if item.Confidence != nil && *item.Confidence >= 0 && *item.Confidence <= 1 {
			conf = *item.Confidence
		}

		qty := 1.0
		if item.Quantity != nil && *item.Quantity >= 1 {
			qty = *item.Quantity
		}

		price := normalizeRecognizedPrice(item.Price, currency, mode)

		out = append(out, domain.RecognizedProduct{
			Name:       name,
			Category:   category,
			Quantity:   qty,
			ExpiryDate: expiry,
			Price:      price,
			Confidence: conf,
		})
	}

	if len(out) == 0 {
		return nil, fmt.Errorf("no products detected")
	}
	return mergeRecognizedProducts(out), nil
}
