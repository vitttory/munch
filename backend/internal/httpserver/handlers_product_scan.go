package httpserver

import (
	"errors"
	"log/slog"
	"net/http"
	"strings"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/productscan"
	"munch/backend/internal/repo/productrepo"

	"github.com/gin-gonic/gin"
)

func (h *handlers) productsRecognize(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.RecognizeProductsBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}

	items, err := h.productScan.Recognize(
		ctx,
		body.ImageBase64,
		body.MimeType,
		body.Mode,
		strings.TrimSpace(body.Locale),
		strings.TrimSpace(body.Currency),
	)
	if err != nil {
		switch {
		case errors.Is(err, productscan.ErrNotConfigured):
			jsonErr(c, http.StatusServiceUnavailable, msgProductScanUnavailable)
		case errors.Is(err, productscan.ErrInvalidMode):
			jsonErr(c, http.StatusBadRequest, "mode must be photo, receipt, or expiry")
		default:
			slog.Error("recognize products", "err", err, "user", uid)
			jsonErr(c, http.StatusBadGateway, msgProductScanFailed)
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.RecognizeProductsResponseFromDomain(items))
}

func (h *handlers) productsBulkCreate(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.BulkCreateProductsBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, "invalid JSON body")
		return
	}

	created := make([]apimodel.ProductResponse, 0, len(body.Products))
	for _, item := range body.Products {
		expiry, err := parseExpiryDate(item.ExpiryDate)
		if err != nil {
			jsonErr(c, http.StatusBadRequest, err.Error())
			return
		}

		quantityUnit := "pcs"
		if item.QuantityUnit != nil {
			quantityUnit = *item.QuantityUnit
		}

		product, err := h.products.Create(
			ctx,
			uid,
			item.Name,
			item.Category,
			expiry,
			item.Price,
			defaultQuantity(item.Quantity),
			quantityUnit,
			item.AmountPerUnit,
			optionalStringTrimmed(item.AmountPerUnitUnit),
			optionalStringTrimmed(item.UnitLabel),
		)
		if err != nil {
			if errors.Is(err, productrepo.ErrNameRequired) ||
				errors.Is(err, productrepo.ErrCategoryRequired) ||
				errors.Is(err, productrepo.ErrInvalidQuantity) {
				jsonErr(c, http.StatusBadRequest, err.Error())
				return
			}
			slog.Error("bulk create product", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not create products")
			return
		}
		created = append(created, apimodel.ProductResponseFromDomain(*product))
	}

	c.JSON(http.StatusCreated, apimodel.ProductsResponse{Products: created})
}
