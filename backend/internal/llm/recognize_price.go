package llm

import (
	"math"
	"strings"
)

func recognizeOutputLanguage(locale string) string {
	switch strings.ToLower(strings.TrimSpace(locale)) {
	case "uk", "ua":
		return "Ukrainian"
	default:
		return "English"
	}
}

func recognizeCurrencyHint(currency string) string {
	switch strings.ToUpper(strings.TrimSpace(currency)) {
	case "UAH":
		return "UAH (₴). Prices must be in hryvnia as printed on the receipt."
	case "USD":
		return "USD ($). Prices must be in dollars as printed on the receipt."
	default:
		return "Use the currency shown on the image."
	}
}

// normalizeRecognizedPrice fixes common receipt OCR/model mistakes.
func normalizeRecognizedPrice(price *float64, currency string, mode RecognizeProductsMode) *float64 {
	if price == nil {
		return nil
	}
	p := *price
	if p <= 0 {
		return nil
	}

	cur := strings.ToUpper(strings.TrimSpace(currency))

	if mode == RecognizeModeReceipt && cur == "UAH" && p == math.Floor(p) {
		if p >= 1000 {
			p = p / 100
		} else if p >= 300 && p <= 9999 {
			scaled := p / 10
			if scaled >= 1 && scaled <= 500 {
				p = scaled
			}
		}
	}

	if mode == RecognizeModeReceipt {
		if cur == "UAH" && p > 3500 {
			return nil
		}
		if cur == "USD" && p > 350 {
			return nil
		}
	}

	rounded := math.Round(p*100) / 100
	return &rounded
}
