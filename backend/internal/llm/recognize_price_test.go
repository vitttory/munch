package llm

import "testing"

func TestNormalizeRecognizedPrice_UAHReceipt(t *testing.T) {
	t.Parallel()

	cases := []struct {
		name     string
		in       float64
		want     *float64
	}{
		{"line total ok", 45.9, fp(45.9)},
		{"kopiyky as int", 4590, fp(45.9)},
		{"times ten", 459, fp(45.9)},
		{"real price unchanged", 150, fp(150)},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			got := normalizeRecognizedPrice(&tc.in, "UAH", RecognizeModeReceipt)
			if !floatPtrEq(got, tc.want) {
				t.Fatalf("got %v want %v", got, tc.want)
			}
		})
	}
}

func fp(v float64) *float64 { return &v }

func floatPtrEq(a, b *float64) bool {
	if a == nil && b == nil {
		return true
	}
	if a == nil || b == nil {
		return false
	}
	return *a == *b
}
