package main

import (
	"context"
	"log/slog"
	"os"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"

	"munch/backend/internal/config"
	"munch/backend/internal/db"
	"munch/backend/internal/fx"
	"munch/backend/internal/httpserver"
	"munch/backend/internal/llm"
	"munch/backend/internal/productscan"
	"munch/backend/internal/recipegen"
	"munch/backend/internal/repo/allergenrepo"
	"munch/backend/internal/repo/analyticsrepo"
	"munch/backend/internal/repo/productrepo"
	"munch/backend/internal/repo/reciperepo"
	"munch/backend/internal/repo/shoppinglistrepo"
	"munch/backend/internal/repo/userrepo"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		slog.Error("config", "err", err)
		os.Exit(1)
	}

	migDir := os.Getenv("MIGRATIONS_PATH")
	if migDir == "" {
		migDir = "migrations"
	}
	if err := db.ApplyMigrations(cfg.DatabaseURL, migDir); err != nil {
		slog.Error("migrations", "err", err)
		os.Exit(1)
	}

	gormDB, err := db.OpenGORM(cfg.DatabaseURL)
	if err != nil {
		slog.Error("gorm", "err", err)
		os.Exit(1)
	}

	pingCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	err = gormDB.Ping(pingCtx)
	cancel()
	if err != nil {
		slog.Error("db ping", "err", err)
		os.Exit(1)
	}

	users := userrepo.New(gormDB.DB)
	allergens := allergenrepo.New(gormDB.DB)
	shoppingLists := shoppinglistrepo.New(gormDB.DB)
	products := productrepo.New(gormDB.DB)
	savedRecipes := reciperepo.New(gormDB.DB)
	analytics := analyticsrepo.New(gormDB.DB)

	llmProvider, err := llm.NewProvider(cfg)
	if err != nil {
		slog.Warn("llm provider disabled", "err", err)
	}
	recipeGen := recipegen.New(llmProvider, products, allergens, users)
	var productRecognizer llm.ProductRecognizer
	if llmProvider != nil {
		if r, ok := llmProvider.(llm.ProductRecognizer); ok {
			productRecognizer = r
		}
	}
	productScan := productscan.New(productRecognizer)
	fxRates := fx.New()

	gin.SetMode(gin.ReleaseMode)
	engine := gin.New()
	engine.Use(gin.Recovery())

	engine.Use(corsMiddleware(cfg))

	httpserver.RegisterRoutes(engine, cfg, gormDB, users, allergens, shoppingLists, products, savedRecipes, recipeGen, productScan, fxRates, analytics)

	slog.Info("listening", "addr", cfg.HTTPAddr)
	if err := engine.Run(cfg.HTTPAddr); err != nil {
		slog.Error("server", "err", err)
		os.Exit(1)
	}
}

func corsMiddleware(cfg *config.Config) gin.HandlerFunc {
	c := cors.Config{
		AllowMethods:     []string{"GET", "POST", "PATCH", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: true,
		MaxAge:           12 * time.Hour,
	}
	if len(cfg.CORSAllowedOrigins) == 0 {
		c.AllowOriginFunc = func(_ string) bool { return true }
	} else {
		c.AllowOrigins = cfg.CORSAllowedOrigins
	}
	return cors.New(c)
}
