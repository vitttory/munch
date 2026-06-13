package domain

import "time"

// RecognizedProduct is an AI-detected pantry item from a photo or receipt.
type RecognizedProduct struct {
	Name       string
	Category   string
	Quantity   float64
	ExpiryDate *time.Time
	Price      *float64
	Confidence float64
}
