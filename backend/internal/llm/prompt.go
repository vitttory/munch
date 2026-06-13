package llm

import (
	"fmt"
	"strings"
)

func buildRecipePrompt(req GenerateRequest) string {
	var b strings.Builder

	b.WriteString("You are a professional chef assistant for the Munch pantry app.\n")
	b.WriteString(fmt.Sprintf("Generate exactly %d distinct recipes using PRIMARILY the user's available ingredients.\n", req.Count))
	b.WriteString("Prioritize ingredients that expire soon. All listed ingredients are fresh — do not use spoiled or expired food.\n\n")

	b.WriteString("Available ingredients (name, category, expiry_date YYYY-MM-DD):\n")
	if len(req.Pantry) == 0 {
		b.WriteString("- (none)\n")
	} else {
		for _, item := range req.Pantry {
			b.WriteString(fmt.Sprintf("- %s (%s, %s)\n", item.Name, item.Category, item.ExpiryDate.Format("2006-01-02")))
		}
	}

	if len(req.AllergensToAvoid) > 0 {
		b.WriteString("\nUser allergens — NEVER include these ingredients or derivatives:\n")
		for _, a := range req.AllergensToAvoid {
			b.WriteString(fmt.Sprintf("- %s\n", a))
		}
	} else {
		b.WriteString("\nDo not filter for allergens — user opted out for this generation.\n")
	}

	lang := localeLanguage(req.Locale)
	b.WriteString(fmt.Sprintf("\nWrite ALL recipe text in %s (locale code: %s).\n", lang, req.Locale))
	b.WriteString("Each step must be detailed: action, equipment (pan, pot, oven, blender, etc.), heat level, temperature (°C and °F), and timing.\n")
	b.WriteString("You may add basic staples (salt, pepper, oil, water) if needed.\n\n")
	b.WriteString(`Return ONLY valid JSON with this exact shape:
{
  "recipes": [
    {
      "title": "string",
      "prep_time": "35 min",
      "complexity": "easy",
      "icon_name": "ramen",
      "ingredient_badges": ["ingredient 1", "ingredient 2"],
      "steps": [
        "Step 1: detailed instruction with equipment, temperature, and time",
        "Step 2: ..."
      ],
      "money_saved": 8
    }
  ]
}
`)
	b.WriteString("\ncomplexity must be one of: easy, medium, hard (English only in this field).\n")
	b.WriteString("icon_name must be one of: ramen, rice, salad, taco, soup, manual.\n")
	b.WriteString(
		"money_saved MUST be estimated savings in US DOLLARS (USD) only — a plain number, no currency symbol. ",
	)
	b.WriteString(
		"Compare vs ordering a similar single serving via delivery/takeout in the user's region. ",
	)
	b.WriteString("Typical range: 5–35 USD. The app converts USD to the user's currency for display.\n",
	)
	if currency := strings.ToUpper(strings.TrimSpace(req.Currency)); currency == "UAH" {
		b.WriteString(
			"User region: Ukraine — think in local delivery prices (often ₴200–₴400 per dish), but still output money_saved as the USD equivalent (roughly ₴250 ≈ 6 USD).\n",
		)
	} else {
		b.WriteString("User region: US — typical delivery $12–$25 per dish.\n")
	}

	return b.String()
}

func localeLanguage(locale string) string {
	switch strings.ToLower(strings.TrimSpace(locale)) {
	case "uk", "uk-ua":
		return "Ukrainian"
	case "en", "en-us", "en-gb":
		return "English"
	default:
		return "the user's language (" + locale + ")"
	}
}
