package httpserver

import (
	"errors"
	"net/http"
	"strings"
	"time"

	"log/slog"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/domain"
	"munch/backend/internal/repo/productrepo"

	"github.com/gin-gonic/gin"
)

func parseExpiryDate(raw string) (time.Time, error) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return time.Time{}, errors.New("expiry_date is required")
	}
	layouts := []string{
		time.RFC3339,
		"2006-01-02T15:04:05Z07:00",
		"2006-01-02T15:04:05.000Z07:00",
		"2006-01-02T15:04:05.000",
		"2006-01-02T15:04:05",
		"2006-01-02",
	}
	for _, layout := range layouts {
		if t, err := time.Parse(layout, raw); err == nil {
			return t, nil
		}
	}
	return time.Time{}, errors.New("invalid expiry_date format")
}

func defaultQuantity(q *float64) float64 {
	if q == nil || *q <= 0 {
		return 1
	}
	return *q
}

func optionalStringTrimmed(s *string) *string {
	if s == nil {
		return nil
	}
	trimmed := strings.TrimSpace(*s)
	return &trimmed
}

func (h *handlers) productsGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	products, err := h.products.ListForUser(ctx, uid)
	if err != nil {
		slog.Error("list products", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load products")
		return
	}

	c.JSON(http.StatusOK, apimodel.ProductsResponseFromDomain(products))
}

func (h *handlers) productCreate(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.CreateProductBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body`)
		return
	}

	expiry, err := parseExpiryDate(body.ExpiryDate)
	if err != nil {
		jsonErr(c, http.StatusBadRequest, err.Error())
		return
	}

	quantityUnit := "pcs"
	if body.QuantityUnit != nil {
		quantityUnit = *body.QuantityUnit
	}

	product, err := h.products.Create(
		ctx,
		uid,
		body.Name,
		body.Category,
		expiry,
		body.Price,
		defaultQuantity(body.Quantity),
		quantityUnit,
		body.AmountPerUnit,
		optionalStringTrimmed(body.AmountPerUnitUnit),
		optionalStringTrimmed(body.UnitLabel),
	)
	if err != nil {
		if errors.Is(err, productrepo.ErrNameRequired) ||
			errors.Is(err, productrepo.ErrCategoryRequired) ||
			errors.Is(err, productrepo.ErrInvalidQuantity) {
			jsonErr(c, http.StatusBadRequest, err.Error())
			return
		}
		slog.Error("create product", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not create product")
		return
	}

	c.JSON(http.StatusCreated, apimodel.ProductResponseFromDomain(*product))
}

func (h *handlers) productGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	productID, ok := parseUUIDParam(c, "productId")
	if !ok {
		return
	}

	product, err := h.products.GetByID(ctx, uid, productID)
	if err != nil {
		if errors.Is(err, productrepo.ErrProductNotFound) {
			jsonErr(c, http.StatusNotFound, msgProductNotFound)
			return
		}
		slog.Error("get product", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load product")
		return
	}

	c.JSON(http.StatusOK, apimodel.ProductResponseFromDomain(*product))
}

func (h *handlers) productPatch(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	productID, ok := parseUUIDParam(c, "productId")
	if !ok {
		return
	}

	var body apimodel.PatchProductBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body`)
		return
	}

	var expiry *time.Time
	if body.ExpiryDate != nil {
		t, err := parseExpiryDate(*body.ExpiryDate)
		if err != nil {
			jsonErr(c, http.StatusBadRequest, err.Error())
			return
		}
		expiry = &t
	}

	var amountPerUnitUnit **string
	if body.AmountPerUnitUnit != nil {
		v := optionalStringTrimmed(body.AmountPerUnitUnit)
		amountPerUnitUnit = &v
	}
	var unitLabel **string
	if body.UnitLabel != nil {
		v := optionalStringTrimmed(body.UnitLabel)
		unitLabel = &v
	}
	var amountPerUnit **float64
	if body.AmountPerUnit != nil {
		amountPerUnit = &body.AmountPerUnit
	}

	product, err := h.products.Update(
		ctx,
		uid,
		productID,
		body.Name,
		body.Category,
		expiry,
		body.Price,
		body.Quantity,
		body.QuantityUnit,
		amountPerUnit,
		amountPerUnitUnit,
		unitLabel,
		body.IsOpened,
	)
	if err != nil {
		if errors.Is(err, productrepo.ErrProductNotFound) {
			jsonErr(c, http.StatusNotFound, msgProductNotFound)
			return
		}
		if errors.Is(err, productrepo.ErrNoFieldsToUpdate) {
			jsonErr(c, http.StatusBadRequest, err.Error())
			return
		}
		if errors.Is(err, productrepo.ErrNameRequired) ||
			errors.Is(err, productrepo.ErrCategoryRequired) ||
			errors.Is(err, productrepo.ErrInvalidQuantity) {
			jsonErr(c, http.StatusBadRequest, err.Error())
			return
		}
		slog.Error("patch product", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not update product")
		return
	}

	c.JSON(http.StatusOK, apimodel.ProductResponseFromDomain(*product))
}

func (h *handlers) productDelete(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	productID, ok := parseUUIDParam(c, "productId")
	if !ok {
		return
	}

	if err := h.products.Delete(ctx, uid, productID); err != nil {
		if errors.Is(err, productrepo.ErrProductNotFound) {
			jsonErr(c, http.StatusNotFound, msgProductNotFound)
			return
		}
		slog.Error("delete product", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not delete product")
		return
	}

	c.Status(http.StatusNoContent)
}

func (h *handlers) productConsume(c *gin.Context) {
	h.productAction(c, true)
}

func (h *handlers) productDispose(c *gin.Context) {
	h.productAction(c, false)
}

func (h *handlers) productAction(c *gin.Context, consume bool) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	productID, ok := parseUUIDParam(c, "productId")
	if !ok {
		return
	}

	var (
		result *domain.ProductActionResult
		err    error
	)
	if consume {
		result, err = h.products.Consume(ctx, uid, productID)
	} else {
		result, err = h.products.Dispose(ctx, uid, productID)
	}
	if err != nil {
		if errors.Is(err, productrepo.ErrProductNotFound) {
			jsonErr(c, http.StatusNotFound, msgProductNotFound)
			return
		}
		action := "dispose product"
		if consume {
			action = "consume product"
		}
		slog.Error(action, "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not update product")
		return
	}

	c.JSON(http.StatusOK, apimodel.ProductActionResponseFromDomain(*result))
}
