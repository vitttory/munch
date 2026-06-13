package httpserver

import (
	"net/http"
	"strings"

	"munch/backend/internal/auth"
	"munch/backend/internal/config"
	"munch/backend/internal/db"
	"munch/backend/internal/fx"
	"munch/backend/internal/productscan"
	"munch/backend/internal/recipegen"
	"munch/backend/internal/repo/allergenrepo"
	"munch/backend/internal/repo/analyticsrepo"
	"munch/backend/internal/repo/productrepo"
	"munch/backend/internal/repo/reciperepo"
	"munch/backend/internal/repo/shoppinglistrepo"
	"munch/backend/internal/repo/userrepo"

	"github.com/gin-gonic/gin"
)

const (
	ctxAuthUID = "auth_uid"

	routeShoppingLists        = "/user/shopping-lists"
	routeShoppingListByID     = routeShoppingLists + "/:listId"
	routeShoppingListItems    = routeShoppingListByID + "/items"
	routeShoppingListItemByID = routeShoppingListItems + "/:itemId"

	routeProducts           = "/user/products"
	routeProductByID        = routeProducts + "/:productId"
	routeProductsRecognize  = routeProducts + "/recognize"
	routeProductsBulk       = routeProducts + "/bulk"

	routeRecipes         = "/user/recipes"
	routeRecipeByID      = routeRecipes + "/:recipeId"
	routeRecipesGenerate = routeRecipes + "/generate"
)

// RegisterRoutes attaches public and JWT-protected handlers.
func RegisterRoutes(e *gin.Engine, cfg *config.Config, gormDB *db.GORM, users *userrepo.Repository, allergens *allergenrepo.Repository, shoppingLists *shoppinglistrepo.Repository, products *productrepo.Repository, savedRecipes *reciperepo.Repository, recipeGen *recipegen.Service, productScan *productscan.Service, fxRates *fx.Service, analytics *analyticsrepo.Repository) {
	h := &handlers{cfg: cfg, db: gormDB, repo: users, allergens: allergens, shoppingLists: shoppingLists, products: products, savedRecipes: savedRecipes, recipeGen: recipeGen, productScan: productScan, fx: fxRates, analytics: analytics}

	e.GET("/healthz", h.healthz)
	e.GET("/readyz", h.readyz)

	v1 := e.Group("/v1")
	v1.GET("/fx/usd-uah", h.fxUsdUah)
	v1.POST("/auth/google", h.authGoogle)

	authd := v1.Group("")
	authd.Use(bearerJWT(cfg))
	authd.GET("/user", h.userGet)
	authd.PATCH("/user", h.userPatch)
	authd.GET("/user/analytics", h.userAnalyticsGet)
	authd.GET("/user/allergens", h.userAllergensGet)
	authd.PATCH("/user/allergens", h.patchUserAllergen)
	authd.GET(routeShoppingLists, h.shoppingListsGet)
	authd.POST(routeShoppingLists, h.shoppingListCreate)
	authd.GET(routeShoppingListByID, h.shoppingListGet)
	authd.PATCH(routeShoppingListByID, h.shoppingListPatch)
	authd.DELETE(routeShoppingListByID, h.shoppingListDelete)
	authd.POST(routeShoppingListItems, h.shoppingListItemCreate)
	authd.PATCH(routeShoppingListItemByID, h.shoppingListItemPatch)
	authd.DELETE(routeShoppingListItemByID, h.shoppingListItemDelete)
	authd.GET(routeProducts, h.productsGet)
	authd.POST(routeProducts, h.productCreate)
	authd.POST(routeProductsRecognize, h.productsRecognize)
	authd.POST(routeProductsBulk, h.productsBulkCreate)
	authd.GET(routeProductByID, h.productGet)
	authd.PATCH(routeProductByID, h.productPatch)
	authd.DELETE(routeProductByID, h.productDelete)
	authd.POST(routeProductByID+"/consume", h.productConsume)
	authd.POST(routeProductByID+"/dispose", h.productDispose)
	authd.GET(routeRecipes, h.savedRecipesGet)
	authd.POST(routeRecipes, h.savedRecipeCreate)
	authd.GET(routeRecipeByID, h.savedRecipeGet)
	authd.PATCH(routeRecipeByID, h.savedRecipePatch)
	authd.DELETE(routeRecipeByID, h.savedRecipeDelete)
	authd.POST(routeRecipesGenerate, h.recipesGenerate)
	authd.DELETE("/user", h.userDelete)
}

func userIDFromCtx(c *gin.Context) (string, bool) {
	v, ok := c.Get(ctxAuthUID)
	if !ok {
		return "", false
	}
	s, ok := v.(string)
	if !ok || s == "" {
		return "", false
	}
	return s, true
}

func parseBearer(h string) (token string, ok bool) {
	const prefix = "Bearer "
	s := strings.TrimSpace(h)
	if len(s) < len(prefix) || !strings.EqualFold(s[:len(prefix)], prefix) {
		return "", false
	}
	token = strings.TrimSpace(s[len(prefix):])
	return token, token != ""
}

func bearerJWT(cfg *config.Config) gin.HandlerFunc {
	return func(c *gin.Context) {
		raw, ok := parseBearer(c.GetHeader("Authorization"))
		if !ok {
			jsonErr(c, http.StatusUnauthorized, "missing or invalid bearer token")
			c.Abort()
			return
		}
		id, err := auth.ParseAccessToken(cfg, raw)
		if err != nil {
			jsonErr(c, http.StatusUnauthorized, "invalid or expired access token")
			c.Abort()
			return
		}
		c.Set(ctxAuthUID, id.String())
		c.Next()
	}
}
