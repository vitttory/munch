package httpserver

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"

	"munch/backend/internal/apimodel"

	"github.com/gin-gonic/gin"
)

type stubDB struct {
	err error
}

func (s stubDB) Ping(context.Context) error {
	return s.err
}

func TestHealthz_OK(t *testing.T) {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	h := &handlers{db: stubDB{}}
	r.GET("/healthz", h.healthz)

	w := httptest.NewRecorder()
	r.ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/healthz", nil))

	if w.Code != http.StatusOK {
		t.Fatalf("status %d, body %s", w.Code, w.Body.String())
	}
	var body apimodel.HealthResponse
	if err := json.Unmarshal(w.Body.Bytes(), &body); err != nil {
		t.Fatal(err)
	}
	if body.Status != "ok" {
		t.Fatalf("got status %q", body.Status)
	}
}

func TestReadyz_DBUp(t *testing.T) {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	h := &handlers{db: stubDB{}}
	r.GET("/readyz", h.readyz)

	w := httptest.NewRecorder()
	r.ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/readyz", nil))

	if w.Code != http.StatusOK {
		t.Fatalf("status %d, body %s", w.Code, w.Body.String())
	}
	var body apimodel.ReadyResponse
	if err := json.Unmarshal(w.Body.Bytes(), &body); err != nil {
		t.Fatal(err)
	}
	if body.Status != "ready" || body.DB != "up" {
		t.Fatalf("got %+v", body)
	}
}

func TestReadyz_DBDown(t *testing.T) {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	h := &handlers{db: stubDB{err: errors.New("connection refused")}}
	r.GET("/readyz", h.readyz)

	w := httptest.NewRecorder()
	r.ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/readyz", nil))

	if w.Code != http.StatusServiceUnavailable {
		t.Fatalf("status %d, body %s", w.Code, w.Body.String())
	}
	var body apimodel.ReadyResponse
	if err := json.Unmarshal(w.Body.Bytes(), &body); err != nil {
		t.Fatal(err)
	}
	if body.Status != "unavailable" || body.DB != "down" {
		t.Fatalf("got %+v", body)
	}
}
