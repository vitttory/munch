package httpserver

import (
	"context"

	"munch/backend/internal/config"
	"munch/backend/internal/fx"
	"munch/backend/internal/productscan"
	"munch/backend/internal/recipegen"
	"munch/backend/internal/repo/allergenrepo"
	"munch/backend/internal/repo/analyticsrepo"
	"munch/backend/internal/repo/productrepo"
	"munch/backend/internal/repo/reciperepo"
	"munch/backend/internal/repo/shoppinglistrepo"
	"munch/backend/internal/repo/userrepo"
)

// dbPinger is satisfied by *db.GORM (and test doubles).
type dbPinger interface {
	Ping(ctx context.Context) error
}

type handlers struct {
	cfg           *config.Config
	db            dbPinger
	repo          *userrepo.Repository
	allergens     *allergenrepo.Repository
	shoppingLists *shoppinglistrepo.Repository
	products      *productrepo.Repository
	savedRecipes  *reciperepo.Repository
	recipeGen     *recipegen.Service
	productScan   *productscan.Service
	fx            *fx.Service
	analytics     *analyticsrepo.Repository
}
