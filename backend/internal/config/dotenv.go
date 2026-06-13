package config

import "github.com/joho/godotenv"

func loadDotEnvOptional() {
	_ = godotenv.Load()
}
