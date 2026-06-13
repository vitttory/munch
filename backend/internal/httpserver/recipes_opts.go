package httpserver

func considerAllergens(v *bool) bool {
	if v == nil {
		return true
	}
	return *v
}
