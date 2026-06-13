package httpserver

import (
	"errors"
	"net/http"

	"log/slog"

	"munch/backend/internal/apimodel"
	"munch/backend/internal/repo/shoppinglistrepo"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

func (h *handlers) shoppingListsGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	lists, err := h.shoppingLists.ListForUser(ctx, uid)
	if err != nil {
		slog.Error("list shopping lists", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load shopping lists")
		return
	}

	c.JSON(http.StatusOK, apimodel.ShoppingListsResponseFromDomain(lists))
}

func (h *handlers) shoppingListCreate(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	var body apimodel.CreateShoppingListBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body; expected {"name":""}`)
		return
	}

	list, err := h.shoppingLists.Create(ctx, uid, body.Name)
	if err != nil {
		slog.Error("create shopping list", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not create shopping list")
		return
	}

	c.JSON(http.StatusCreated, apimodel.ShoppingListResponseFromDomain(*list))
}

func (h *handlers) shoppingListGet(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	listID, ok := parseUUIDParam(c, "listId")
	if !ok {
		return
	}

	list, err := h.shoppingLists.GetByID(ctx, uid, listID)
	if err != nil {
		if errors.Is(err, shoppinglistrepo.ErrListNotFound) {
			jsonErr(c, http.StatusNotFound, msgShoppingListNotFound)
			return
		}
		slog.Error("get shopping list", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not load shopping list")
		return
	}

	c.JSON(http.StatusOK, apimodel.ShoppingListResponseFromDomain(*list))
}

func (h *handlers) shoppingListPatch(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	listID, ok := parseUUIDParam(c, "listId")
	if !ok {
		return
	}

	var body apimodel.PatchShoppingListBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body; expected {"name":"..."}`)
		return
	}

	list, err := h.shoppingLists.UpdateName(ctx, uid, listID, body.Name)
	if err != nil {
		if errors.Is(err, shoppinglistrepo.ErrListNotFound) {
			jsonErr(c, http.StatusNotFound, msgShoppingListNotFound)
			return
		}
		slog.Error("patch shopping list", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not update shopping list")
		return
	}

	c.JSON(http.StatusOK, apimodel.ShoppingListResponseFromDomain(*list))
}

func (h *handlers) shoppingListDelete(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	listID, ok := parseUUIDParam(c, "listId")
	if !ok {
		return
	}

	if err := h.shoppingLists.Delete(ctx, uid, listID); err != nil {
		if errors.Is(err, shoppinglistrepo.ErrListNotFound) {
			jsonErr(c, http.StatusNotFound, msgShoppingListNotFound)
			return
		}
		slog.Error("delete shopping list", "err", err)
		jsonErr(c, http.StatusInternalServerError, "could not delete shopping list")
		return
	}

	c.Status(http.StatusNoContent)
}

func (h *handlers) shoppingListItemCreate(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	listID, ok := parseUUIDParam(c, "listId")
	if !ok {
		return
	}

	var body apimodel.CreateShoppingListItemBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body; expected {"name":"milk"}`)
		return
	}

	list, err := h.shoppingLists.AddItem(ctx, uid, listID, body.Name)
	if err != nil {
		switch {
		case errors.Is(err, shoppinglistrepo.ErrListNotFound):
			jsonErr(c, http.StatusNotFound, msgShoppingListNotFound)
		case errors.Is(err, shoppinglistrepo.ErrItemNameRequired):
			jsonErr(c, http.StatusBadRequest, err.Error())
		default:
			slog.Error("add shopping list item", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not add item")
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.ShoppingListResponseFromDomain(*list))
}

func (h *handlers) shoppingListItemPatch(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	listID, ok := parseUUIDParam(c, "listId")
	if !ok {
		return
	}

	itemID, ok := parseUUIDParam(c, "itemId")
	if !ok {
		return
	}

	var body apimodel.PatchShoppingListItemBody
	if err := c.ShouldBindJSON(&body); err != nil {
		jsonErr(c, http.StatusBadRequest, `invalid JSON body; expected {"name":"...","is_checked":true}`)
		return
	}
	if body.Name == nil && body.IsChecked == nil {
		jsonErr(c, http.StatusBadRequest, "at least one of name or is_checked is required")
		return
	}

	list, err := h.shoppingLists.UpdateItem(ctx, uid, listID, itemID, body.Name, body.IsChecked)
	if err != nil {
		switch {
		case errors.Is(err, shoppinglistrepo.ErrListNotFound):
			jsonErr(c, http.StatusNotFound, msgShoppingListNotFound)
		case errors.Is(err, shoppinglistrepo.ErrItemNotFound):
			jsonErr(c, http.StatusNotFound, msgShoppingListItemNotFound)
		case errors.Is(err, shoppinglistrepo.ErrItemNameRequired),
			errors.Is(err, shoppinglistrepo.ErrNoFieldsToUpdate):
			jsonErr(c, http.StatusBadRequest, err.Error())
		default:
			slog.Error("patch shopping list item", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not update item")
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.ShoppingListResponseFromDomain(*list))
}

func (h *handlers) shoppingListItemDelete(c *gin.Context) {
	ctx := c.Request.Context()

	uid, ok := authUserID(c)
	if !ok {
		return
	}

	listID, ok := parseUUIDParam(c, "listId")
	if !ok {
		return
	}

	itemID, ok := parseUUIDParam(c, "itemId")
	if !ok {
		return
	}

	list, err := h.shoppingLists.DeleteItem(ctx, uid, listID, itemID)
	if err != nil {
		switch {
		case errors.Is(err, shoppinglistrepo.ErrListNotFound):
			jsonErr(c, http.StatusNotFound, msgShoppingListNotFound)
		case errors.Is(err, shoppinglistrepo.ErrItemNotFound):
			jsonErr(c, http.StatusNotFound, msgShoppingListItemNotFound)
		default:
			slog.Error("delete shopping list item", "err", err)
			jsonErr(c, http.StatusInternalServerError, "could not delete item")
		}
		return
	}

	c.JSON(http.StatusOK, apimodel.ShoppingListResponseFromDomain(*list))
}

func parseUUIDParam(c *gin.Context, name string) (uuid.UUID, bool) {
	raw := c.Param(name)
	id, err := uuid.Parse(raw)
	if err != nil || id == uuid.Nil {
		jsonErr(c, http.StatusBadRequest, "invalid "+name)
		return uuid.Nil, false
	}
	return id, true
}
