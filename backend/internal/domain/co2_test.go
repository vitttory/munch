package domain

import "testing"

func TestCo2KgFromEvent_gramsAndCategory(t *testing.T) {
	// 500 g meat → 0.5 kg × 13 ≈ 6.5 kg CO₂
	got := Co2KgFromEvent(500, "g", "meat")
	if got != 6.5 {
		t.Fatalf("meat 500g: got %v want 6.5", got)
	}

	// 1 L milk → 1 kg × 6 = 6 kg CO₂
	got = Co2KgFromEvent(1000, "ml", "dairy")
	if got != 6 {
		t.Fatalf("dairy 1L: got %v want 6", got)
	}

	// 1 pcs produce (~350 g) → 0.35 × 0.8 = 0.28
	got = Co2KgFromEvent(1, "pcs", "produce")
	if got != 0.28 {
		t.Fatalf("produce 1 pcs: got %v want 0.28", got)
	}
}
